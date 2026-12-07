/*
    BBSR final validation 3: KGN2024 and special codes 99/999

    READ-ONLY SSMS SCRIPT
    ----------------------
    This script validates source semantics without renaming KGN2024 and
    without treating 99 or 999 as generic NULLs. It uses exact worksheet-
    specific no-region pairs documented in the source review.

    PASS requires both expected regional worksheets, their complete source
    shape, 400 district codes in each worksheet, no duplicate coordinates or
    membership tuples, no code/name conflicts, no unknown/mismatched region
    values, and exact no-region pairs for the special codes.

    CSV evidence: export the coverage, special-code, code/name domain,
    KGN2024 domain, uniqueness, member-row, multi-membership, header, and
    metadata result sets.
*/

USE [GermanyEVCharging];
SET NOCOUNT ON;

DECLARE @ExpectedSha256Hex varchar(64) =
    '083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525';
DECLARE @SourceFileId bigint;
DECLARE @MatchingSourceVersionCount bigint;

SELECT @MatchingSourceVersionCount = COUNT_BIG(*)
FROM ctl.SourceFiles AS sf
WHERE sf.SourceSystemCode = 'BBSR'
  AND sf.SourceFileSha256 = CONVERT(varbinary(32), @ExpectedSha256Hex, 2);

IF @MatchingSourceVersionCount <> 1
BEGIN
    SELECT
        'REGION_SOURCE_VERSION' AS CheckId,
        @MatchingSourceVersionCount AS MatchingSourceVersionCount,
        CONVERT(bigint, NULL) AS SelectedSourceFileId,
        @ExpectedSha256Hex AS ExpectedSha256Hex,
        'FAIL' AS Status;
    RETURN;
END;

SELECT @SourceFileId = sf.SourceFileId
FROM ctl.SourceFiles AS sf
WHERE sf.SourceSystemCode = 'BBSR'
  AND sf.SourceFileSha256 = CONVERT(varbinary(32), @ExpectedSha256Hex, 2);

SELECT
    'REGION_SOURCE_VERSION' AS CheckId,
    @MatchingSourceVersionCount AS MatchingSourceVersionCount,
    @SourceFileId AS SelectedSourceFileId,
    @ExpectedSha256Hex AS ExpectedSha256Hex,
    'PASS' AS Status;

/* Both regional worksheets are required. A missing worksheet is material and
   must yield a FAIL row instead of disappearing under GROUP BY. */
;WITH ExpectedWorksheets AS
(
    SELECT * FROM (VALUES
        (N'Metropolregionen', CONVERT(bigint, 448), CONVERT(bigint, 400), CONVERT(smallint, 4)),
        (N'Grenzregionen', CONVERT(bigint, 408), CONVERT(bigint, 400), CONVERT(smallint, 4))
    ) AS v(WorksheetName, ExpectedDataRows, ExpectedDistrictCodes, ExpectedWidth)
), ActualData AS
(
    SELECT
        r.WorksheetName,
        COUNT_BIG(*) AS SourceDataRows,
        COUNT_BIG(DISTINCT CONVERT(nvarchar(4000), r.col_a)) AS DistinctDistrictCodes,
        COUNT(DISTINCT r.SourceColumnCount) AS WidthValueCount,
        MAX(r.SourceColumnCount) AS ActualWidth,
        COUNT_BIG(DISTINCT CONVERT(varchar(64), r.SourceRowSha256, 2))
            AS DistinctSourceRowHashes
    FROM raw.BbsrRows AS r
    WHERE r.SourceFileId = @SourceFileId
      AND r.SourceRowKind = 'Data'
      AND r.WorksheetName COLLATE Latin1_General_100_BIN2 IN
          (N'Metropolregionen', N'Grenzregionen')
    GROUP BY r.WorksheetName
)
SELECT
    'REGION_SOURCE_COVERAGE' AS CheckId,
    e.WorksheetName,
    e.ExpectedDataRows,
    e.ExpectedDistrictCodes,
    e.ExpectedWidth,
    CASE WHEN a.WorksheetName IS NULL THEN CONVERT(bit, 0)
         ELSE CONVERT(bit, 1) END AS WorksheetPresent,
    COALESCE(a.SourceDataRows, CONVERT(bigint, 0)) AS SourceDataRows,
    COALESCE(a.DistinctDistrictCodes, CONVERT(bigint, 0))
        AS DistinctDistrictCodes,
    COALESCE(a.WidthValueCount, 0) AS WidthValueCount,
    COALESCE(a.ActualWidth, CONVERT(smallint, 0)) AS ActualWidth,
    COALESCE(a.DistinctSourceRowHashes, CONVERT(bigint, 0))
        AS DistinctSourceRowHashes,
    CASE WHEN a.WorksheetName IS NOT NULL
               AND a.SourceDataRows = e.ExpectedDataRows
               AND a.DistinctDistrictCodes = e.ExpectedDistrictCodes
               AND a.WidthValueCount = 1
               AND a.ActualWidth = e.ExpectedWidth
         THEN 'PASS' ELSE 'FAIL' END AS Status
FROM ExpectedWorksheets AS e
LEFT JOIN ActualData AS a
  ON a.WorksheetName COLLATE Latin1_General_100_BIN2 =
     e.WorksheetName COLLATE Latin1_General_100_BIN2
ORDER BY e.WorksheetName;

/* RegionRows preserves one row per source Data row. Binary keys are used only
   for exact comparisons and grouping so SQL Server's trailing-space equality
   behavior cannot turn a mismatched source pair into a valid pair. */
;WITH RegionRowsBase AS
(
    SELECT
        r.SourceFileId,
        r.SourceWorksheetId,
        r.WorksheetName,
        r.SourceRowNumber,
        CONVERT(nvarchar(4000), r.col_a) AS KRS2025,
        CONVERT(nvarchar(4000), r.col_b) AS KRS_NAME,
        CONVERT(nvarchar(4000), r.col_c) AS RegionCode,
        CONVERT(nvarchar(4000), r.col_d) AS RegionName,
        CONVERT(varbinary(8000), CONVERT(nvarchar(4000), r.col_a)) AS KRS2025Key,
        CONVERT(varbinary(8000), CONVERT(nvarchar(4000), r.col_c)) AS RegionCodeKey,
        CONVERT(varbinary(8000), CONVERT(nvarchar(4000), r.col_d)) AS RegionNameKey,
        CASE WHEN r.WorksheetName COLLATE Latin1_General_100_BIN2 =
                       N'Metropolregionen' COLLATE Latin1_General_100_BIN2
             THEN N'KMR2025' ELSE N'KGN2024' END AS RegionSourceField
    FROM raw.BbsrRows AS r
    WHERE r.SourceFileId = @SourceFileId
      AND r.SourceRowKind = 'Data'
      AND r.WorksheetName COLLATE Latin1_General_100_BIN2 IN
          (N'Metropolregionen', N'Grenzregionen')
), RegionRows AS
(
    SELECT b.*,
           CASE
               WHEN (b.WorksheetName COLLATE Latin1_General_100_BIN2 =
                         N'Metropolregionen' COLLATE Latin1_General_100_BIN2
                     AND b.RegionCodeKey = CONVERT(varbinary(8000), N'999')
                     AND b.RegionNameKey = CONVERT(varbinary(8000), N'keine Metropolregion'))
                 OR (b.WorksheetName COLLATE Latin1_General_100_BIN2 =
                         N'Grenzregionen' COLLATE Latin1_General_100_BIN2
                     AND b.RegionCodeKey = CONVERT(varbinary(8000), N'99')
                     AND b.RegionNameKey = CONVERT(varbinary(8000), N'keine Grenzregion'))
                    THEN N'NO_REGION'
               WHEN NULLIF(LTRIM(RTRIM(b.KRS2025)), N'') IS NULL
                 OR NULLIF(LTRIM(RTRIM(b.RegionCode)), N'') IS NULL
                 OR NULLIF(LTRIM(RTRIM(b.RegionName)), N'') IS NULL
                    THEN N'REVIEW_UNKNOWN'
               WHEN (b.WorksheetName COLLATE Latin1_General_100_BIN2 =
                         N'Metropolregionen' COLLATE Latin1_General_100_BIN2
                     AND ((b.RegionCodeKey = CONVERT(varbinary(8000), N'999')
                           AND b.RegionNameKey <> CONVERT(varbinary(8000), N'keine Metropolregion'))
                       OR (b.RegionNameKey = CONVERT(varbinary(8000), N'keine Metropolregion')
                           AND b.RegionCodeKey <> CONVERT(varbinary(8000), N'999'))))
                 OR (b.WorksheetName COLLATE Latin1_General_100_BIN2 =
                         N'Grenzregionen' COLLATE Latin1_General_100_BIN2
                     AND ((b.RegionCodeKey = CONVERT(varbinary(8000), N'99')
                           AND b.RegionNameKey <> CONVERT(varbinary(8000), N'keine Grenzregion'))
                       OR (b.RegionNameKey = CONVERT(varbinary(8000), N'keine Grenzregion')
                           AND b.RegionCodeKey <> CONVERT(varbinary(8000), N'99'))))
                    THEN N'REVIEW_MISMATCH'
               WHEN b.WorksheetName COLLATE Latin1_General_100_BIN2 =
                        N'Grenzregionen' COLLATE Latin1_General_100_BIN2
                AND b.RegionCodeKey NOT IN
                    (CONVERT(varbinary(8000), N'10'),
                     CONVERT(varbinary(8000), N'20'),
                     CONVERT(varbinary(8000), N'30'),
                     CONVERT(varbinary(8000), N'40'),
                     CONVERT(varbinary(8000), N'50'),
                     CONVERT(varbinary(8000), N'60'),
                     CONVERT(varbinary(8000), N'70'),
                     CONVERT(varbinary(8000), N'80'),
                     CONVERT(varbinary(8000), N'90'),
                     CONVERT(varbinary(8000), N'99'))
                    THEN N'REVIEW_UNKNOWN'
               ELSE N'MEMBER'
           END AS ExpectedMembershipStatus
    FROM RegionRowsBase AS b
)
SELECT
    'SPECIAL_REGION_CODES' AS CheckId,
    SUM(CASE WHEN WorksheetName COLLATE Latin1_General_100_BIN2 =
                   N'Metropolregionen' COLLATE Latin1_General_100_BIN2
                  AND ExpectedMembershipStatus = N'NO_REGION'
             THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END)
        AS MetroNoRegionRows,
    SUM(CASE WHEN WorksheetName COLLATE Latin1_General_100_BIN2 =
                   N'Grenzregionen' COLLATE Latin1_General_100_BIN2
                  AND ExpectedMembershipStatus = N'NO_REGION'
             THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END)
        AS BorderNoRegionRows,
    SUM(CASE WHEN ExpectedMembershipStatus = N'REVIEW_MISMATCH'
             THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END)
        AS SpecialCodeNameFailures,
    SUM(CASE WHEN ExpectedMembershipStatus IN
                       (N'REVIEW_UNKNOWN', N'REVIEW_MISMATCH')
             THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END)
        AS UnknownOrMismatchedRegionRows,
    CASE WHEN SUM(CASE WHEN WorksheetName COLLATE Latin1_General_100_BIN2 =
                             N'Metropolregionen' COLLATE Latin1_General_100_BIN2
                            AND ExpectedMembershipStatus = N'NO_REGION'
                       THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END) = 152
              AND SUM(CASE WHEN WorksheetName COLLATE Latin1_General_100_BIN2 =
                             N'Grenzregionen' COLLATE Latin1_General_100_BIN2
                            AND ExpectedMembershipStatus = N'NO_REGION'
                       THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END) = 313
              AND SUM(CASE WHEN ExpectedMembershipStatus = N'REVIEW_MISMATCH'
                       THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END) = 0
              AND SUM(CASE WHEN ExpectedMembershipStatus IN
                                  (N'REVIEW_UNKNOWN', N'REVIEW_MISMATCH')
                       THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END) = 0
         THEN 'PASS' ELSE 'FAIL' END AS Status
FROM RegionRows;

/* Export every legitimate membership row without DISTINCT or aggregation.
   The bridge must preserve all original membership rows. */
;WITH RegionRowsBase AS
(
    SELECT
        r.SourceFileId,
        r.SourceWorksheetId,
        r.WorksheetName,
        r.SourceRowNumber,
        CONVERT(nvarchar(4000), r.col_a) AS KRS2025,
        CONVERT(nvarchar(4000), r.col_b) AS KRS_NAME,
        CONVERT(nvarchar(4000), r.col_c) AS RegionCode,
        CONVERT(nvarchar(4000), r.col_d) AS RegionName,
        CONVERT(varbinary(8000), CONVERT(nvarchar(4000), r.col_a)) AS KRS2025Key,
        CONVERT(varbinary(8000), CONVERT(nvarchar(4000), r.col_c)) AS RegionCodeKey,
        CONVERT(varbinary(8000), CONVERT(nvarchar(4000), r.col_d)) AS RegionNameKey,
        CASE WHEN r.WorksheetName COLLATE Latin1_General_100_BIN2 =
                       N'Metropolregionen' COLLATE Latin1_General_100_BIN2
             THEN N'KMR2025' ELSE N'KGN2024' END AS RegionSourceField
    FROM raw.BbsrRows AS r
    WHERE r.SourceFileId = @SourceFileId
      AND r.SourceRowKind = 'Data'
      AND r.WorksheetName COLLATE Latin1_General_100_BIN2 IN
          (N'Metropolregionen', N'Grenzregionen')
), RegionRows AS
(
    SELECT b.*,
           CASE
               WHEN (b.WorksheetName COLLATE Latin1_General_100_BIN2 =
                         N'Metropolregionen' COLLATE Latin1_General_100_BIN2
                     AND b.RegionCodeKey = CONVERT(varbinary(8000), N'999')
                     AND b.RegionNameKey = CONVERT(varbinary(8000), N'keine Metropolregion'))
                 OR (b.WorksheetName COLLATE Latin1_General_100_BIN2 =
                         N'Grenzregionen' COLLATE Latin1_General_100_BIN2
                     AND b.RegionCodeKey = CONVERT(varbinary(8000), N'99')
                     AND b.RegionNameKey = CONVERT(varbinary(8000), N'keine Grenzregion'))
                    THEN N'NO_REGION'
               WHEN NULLIF(LTRIM(RTRIM(b.KRS2025)), N'') IS NULL
                 OR NULLIF(LTRIM(RTRIM(b.RegionCode)), N'') IS NULL
                 OR NULLIF(LTRIM(RTRIM(b.RegionName)), N'') IS NULL
                    THEN N'REVIEW_UNKNOWN'
               WHEN (b.WorksheetName COLLATE Latin1_General_100_BIN2 =
                         N'Metropolregionen' COLLATE Latin1_General_100_BIN2
                     AND ((b.RegionCodeKey = CONVERT(varbinary(8000), N'999')
                           AND b.RegionNameKey <> CONVERT(varbinary(8000), N'keine Metropolregion'))
                       OR (b.RegionNameKey = CONVERT(varbinary(8000), N'keine Metropolregion')
                           AND b.RegionCodeKey <> CONVERT(varbinary(8000), N'999'))))
                 OR (b.WorksheetName COLLATE Latin1_General_100_BIN2 =
                         N'Grenzregionen' COLLATE Latin1_General_100_BIN2
                     AND ((b.RegionCodeKey = CONVERT(varbinary(8000), N'99')
                           AND b.RegionNameKey <> CONVERT(varbinary(8000), N'keine Grenzregion'))
                       OR (b.RegionNameKey = CONVERT(varbinary(8000), N'keine Grenzregion')
                           AND b.RegionCodeKey <> CONVERT(varbinary(8000), N'99'))))
                    THEN N'REVIEW_MISMATCH'
               WHEN b.WorksheetName COLLATE Latin1_General_100_BIN2 =
                        N'Grenzregionen' COLLATE Latin1_General_100_BIN2
                AND b.RegionCodeKey NOT IN
                    (CONVERT(varbinary(8000), N'10'), CONVERT(varbinary(8000), N'20'),
                     CONVERT(varbinary(8000), N'30'), CONVERT(varbinary(8000), N'40'),
                     CONVERT(varbinary(8000), N'50'), CONVERT(varbinary(8000), N'60'),
                     CONVERT(varbinary(8000), N'70'), CONVERT(varbinary(8000), N'80'),
                     CONVERT(varbinary(8000), N'90'), CONVERT(varbinary(8000), N'99'))
                    THEN N'REVIEW_UNKNOWN'
               ELSE N'MEMBER'
           END AS ExpectedMembershipStatus
    FROM RegionRowsBase AS b
)
SELECT
    'REGION_MEMBER_ROWS' AS CheckId,
    SourceFileId,
    SourceWorksheetId,
    WorksheetName,
    SourceRowNumber,
    KRS2025,
    KRS_NAME,
    RegionSourceField,
    RegionCode,
    RegionName,
    ExpectedMembershipStatus AS MembershipStatus
FROM RegionRows
WHERE ExpectedMembershipStatus = N'MEMBER'
ORDER BY WorksheetName, SourceRowNumber;

/* The complete observed KGN2024 domain is text. The binary comparison keeps
   values such as '30 ' from passing as '30' under SQL Server collation rules. */
;WITH KgnRows AS
(
    SELECT
        CONVERT(nvarchar(4000), r.col_c) AS KGN2024,
        CONVERT(varbinary(8000), CONVERT(nvarchar(4000), r.col_c)) AS CodeKey
    FROM raw.BbsrRows AS r
    WHERE r.SourceFileId = @SourceFileId
      AND r.WorksheetName COLLATE Latin1_General_100_BIN2 =
          N'Grenzregionen' COLLATE Latin1_General_100_BIN2
      AND r.SourceRowKind = 'Data'
)
SELECT
    'KGN2024_OBSERVED_DOMAIN' AS CheckId,
    COUNT_BIG(*) AS KGNDataRows,
    COUNT_BIG(DISTINCT CodeKey) AS DistinctObservedCodes,
    SUM(CASE WHEN CodeKey IN
                  (CONVERT(varbinary(8000), N'10'),
                   CONVERT(varbinary(8000), N'20'),
                   CONVERT(varbinary(8000), N'30'),
                   CONVERT(varbinary(8000), N'40'),
                   CONVERT(varbinary(8000), N'50'),
                   CONVERT(varbinary(8000), N'60'),
                   CONVERT(varbinary(8000), N'70'),
                   CONVERT(varbinary(8000), N'80'),
                   CONVERT(varbinary(8000), N'90'),
                   CONVERT(varbinary(8000), N'99'))
             THEN CONVERT(bigint, 0) ELSE CONVERT(bigint, 1) END)
        AS UnrecognizedObservedCodes,
    CASE WHEN COUNT_BIG(*) = 408
              AND COUNT_BIG(DISTINCT CodeKey) = 10
              AND SUM(CASE WHEN CodeKey IN
                                (CONVERT(varbinary(8000), N'10'),
                                 CONVERT(varbinary(8000), N'20'),
                                 CONVERT(varbinary(8000), N'30'),
                                 CONVERT(varbinary(8000), N'40'),
                                 CONVERT(varbinary(8000), N'50'),
                                 CONVERT(varbinary(8000), N'60'),
                                 CONVERT(varbinary(8000), N'70'),
                                 CONVERT(varbinary(8000), N'80'),
                                 CONVERT(varbinary(8000), N'90'),
                                 CONVERT(varbinary(8000), N'99'))
                           THEN CONVERT(bigint, 0) ELSE CONVERT(bigint, 1) END) = 0
         THEN 'PASS' ELSE 'FAIL' END AS Status
FROM KgnRows;

/* Full code/name domain export. NamesPerCode is based on exact binary text
   keys, so a trailing-space variant is not silently merged. */
;WITH RegionRowsBase AS
(
    SELECT
        r.WorksheetName,
        CONVERT(nvarchar(4000), r.col_c) AS RegionCode,
        CONVERT(nvarchar(4000), r.col_d) AS RegionName,
        CONVERT(varbinary(8000), CONVERT(nvarchar(4000), r.col_c)) AS RegionCodeKey,
        CONVERT(varbinary(8000), CONVERT(nvarchar(4000), r.col_d)) AS RegionNameKey
    FROM raw.BbsrRows AS r
    WHERE r.SourceFileId = @SourceFileId
      AND r.SourceRowKind = 'Data'
      AND r.WorksheetName COLLATE Latin1_General_100_BIN2 IN
          (N'Metropolregionen', N'Grenzregionen')
), CodeNamePairs AS
(
    SELECT WorksheetName, RegionCodeKey, RegionNameKey,
           MIN(RegionCode) AS RegionCode,
           MIN(RegionName) AS RegionName
    FROM RegionRowsBase
    GROUP BY WorksheetName, RegionCodeKey, RegionNameKey
), CodeNames AS
(
    SELECT WorksheetName, RegionCodeKey, COUNT_BIG(*) AS NamesPerCode
    FROM CodeNamePairs
    GROUP BY WorksheetName, RegionCodeKey
)
SELECT
    'REGION_CODE_NAME_DOMAIN' AS CheckId,
    p.WorksheetName,
    p.RegionCode,
    p.RegionName,
    COUNT_BIG(*) AS SourceRowCount,
    c.NamesPerCode,
    CASE WHEN c.NamesPerCode = 1 THEN 'PASS' ELSE 'FAIL' END AS Status
FROM RegionRowsBase AS r
INNER JOIN CodeNamePairs AS p
  ON p.WorksheetName COLLATE Latin1_General_100_BIN2 =
     r.WorksheetName COLLATE Latin1_General_100_BIN2
 AND p.RegionCodeKey = r.RegionCodeKey
 AND p.RegionNameKey = r.RegionNameKey
INNER JOIN CodeNames AS c
  ON c.WorksheetName COLLATE Latin1_General_100_BIN2 =
     p.WorksheetName COLLATE Latin1_General_100_BIN2
 AND c.RegionCodeKey = p.RegionCodeKey
GROUP BY p.WorksheetName, p.RegionCodeKey, p.RegionNameKey,
         p.RegionCode, p.RegionName, c.NamesPerCode
ORDER BY p.WorksheetName, p.RegionCode, p.RegionName;

/* Source-coordinate uniqueness, exact membership-tuple uniqueness, and
   code/name cardinality are independent of valid multiple memberships. */
;WITH RegionRowsBase AS
(
    SELECT
        r.SourceFileId,
        r.SourceWorksheetId,
        r.WorksheetName,
        r.SourceRowNumber,
        CONVERT(nvarchar(4000), r.col_a) AS KRS2025,
        CONVERT(nvarchar(4000), r.col_c) AS RegionCode,
        CONVERT(nvarchar(4000), r.col_d) AS RegionName,
        CONVERT(varbinary(8000), CONVERT(nvarchar(4000), r.col_a)) AS KRS2025Key,
        CONVERT(varbinary(8000), CONVERT(nvarchar(4000), r.col_c)) AS RegionCodeKey,
        CONVERT(varbinary(8000), CONVERT(nvarchar(4000), r.col_d)) AS RegionNameKey
    FROM raw.BbsrRows AS r
    WHERE r.SourceFileId = @SourceFileId
      AND r.SourceRowKind = 'Data'
      AND r.WorksheetName COLLATE Latin1_General_100_BIN2 IN
          (N'Metropolregionen', N'Grenzregionen')
), DuplicateCoordinates AS
(
    SELECT SourceFileId, SourceWorksheetId, SourceRowNumber,
           COUNT_BIG(*) AS DuplicateCoordinateOccurrences
    FROM RegionRowsBase
    GROUP BY SourceFileId, SourceWorksheetId, SourceRowNumber
    HAVING COUNT_BIG(*) > 1
), DuplicateMembershipTuples AS
(
    SELECT WorksheetName, KRS2025Key, RegionCodeKey, RegionNameKey,
           COUNT_BIG(*) AS DuplicateMembershipOccurrences
    FROM RegionRowsBase
    GROUP BY WorksheetName, KRS2025Key, RegionCodeKey, RegionNameKey
    HAVING COUNT_BIG(*) > 1
), CodeNamePairs AS
(
    SELECT WorksheetName, RegionCodeKey, RegionNameKey
    FROM RegionRowsBase
    GROUP BY WorksheetName, RegionCodeKey, RegionNameKey
), CodeNames AS
(
    SELECT WorksheetName, RegionCodeKey, COUNT_BIG(*) AS NamesPerCode
    FROM CodeNamePairs
    GROUP BY WorksheetName, RegionCodeKey
), RegionRows AS
(
    SELECT b.*,
           CASE
               WHEN (b.WorksheetName COLLATE Latin1_General_100_BIN2 =
                         N'Metropolregionen' COLLATE Latin1_General_100_BIN2
                     AND b.RegionCodeKey = CONVERT(varbinary(8000), N'999')
                     AND b.RegionNameKey = CONVERT(varbinary(8000), N'keine Metropolregion'))
                 OR (b.WorksheetName COLLATE Latin1_General_100_BIN2 =
                         N'Grenzregionen' COLLATE Latin1_General_100_BIN2
                     AND b.RegionCodeKey = CONVERT(varbinary(8000), N'99')
                     AND b.RegionNameKey = CONVERT(varbinary(8000), N'keine Grenzregion'))
                    THEN N'NO_REGION'
               WHEN NULLIF(LTRIM(RTRIM(b.KRS2025)), N'') IS NULL
                 OR NULLIF(LTRIM(RTRIM(b.RegionCode)), N'') IS NULL
                 OR NULLIF(LTRIM(RTRIM(b.RegionName)), N'') IS NULL
                    THEN N'REVIEW_UNKNOWN'
               WHEN (b.WorksheetName COLLATE Latin1_General_100_BIN2 =
                         N'Metropolregionen' COLLATE Latin1_General_100_BIN2
                     AND ((b.RegionCodeKey = CONVERT(varbinary(8000), N'999')
                           AND b.RegionNameKey <> CONVERT(varbinary(8000), N'keine Metropolregion'))
                       OR (b.RegionNameKey = CONVERT(varbinary(8000), N'keine Metropolregion')
                           AND b.RegionCodeKey <> CONVERT(varbinary(8000), N'999'))))
                 OR (b.WorksheetName COLLATE Latin1_General_100_BIN2 =
                         N'Grenzregionen' COLLATE Latin1_General_100_BIN2
                     AND ((b.RegionCodeKey = CONVERT(varbinary(8000), N'99')
                           AND b.RegionNameKey <> CONVERT(varbinary(8000), N'keine Grenzregion'))
                       OR (b.RegionNameKey = CONVERT(varbinary(8000), N'keine Grenzregion')
                           AND b.RegionCodeKey <> CONVERT(varbinary(8000), N'99'))))
                    THEN N'REVIEW_MISMATCH'
               WHEN b.WorksheetName COLLATE Latin1_General_100_BIN2 =
                        N'Grenzregionen' COLLATE Latin1_General_100_BIN2
                AND b.RegionCodeKey NOT IN
                    (CONVERT(varbinary(8000), N'10'), CONVERT(varbinary(8000), N'20'),
                     CONVERT(varbinary(8000), N'30'), CONVERT(varbinary(8000), N'40'),
                     CONVERT(varbinary(8000), N'50'), CONVERT(varbinary(8000), N'60'),
                     CONVERT(varbinary(8000), N'70'), CONVERT(varbinary(8000), N'80'),
                     CONVERT(varbinary(8000), N'90'), CONVERT(varbinary(8000), N'99'))
                    THEN N'REVIEW_UNKNOWN'
               ELSE N'MEMBER'
           END AS ExpectedMembershipStatus
    FROM RegionRowsBase AS b
)
SELECT
    'REGION_SOURCE_UNIQUENESS' AS CheckId,
    (SELECT COUNT_BIG(*) FROM DuplicateCoordinates) AS DuplicateCoordinateCount,
    (SELECT COALESCE(SUM(DuplicateCoordinateOccurrences), CONVERT(bigint, 0))
       FROM DuplicateCoordinates) AS DuplicateCoordinateRows,
    (SELECT COUNT_BIG(*) FROM DuplicateMembershipTuples)
        AS DuplicateMembershipTupleCount,
    (SELECT COALESCE(SUM(DuplicateMembershipOccurrences), CONVERT(bigint, 0))
       FROM DuplicateMembershipTuples) AS DuplicateMembershipTupleRows,
    (SELECT COUNT_BIG(*) FROM CodeNames WHERE NamesPerCode > 1)
        AS CodeNameConflictCount,
    (SELECT COALESCE(SUM(CASE WHEN ExpectedMembershipStatus = N'REVIEW_MISMATCH'
                             THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END),
                     CONVERT(bigint, 0))
       FROM RegionRows) AS SpecialCodeNameFailureCount,
    (SELECT COALESCE(SUM(CASE WHEN ExpectedMembershipStatus = N'REVIEW_UNKNOWN'
                             THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END),
                     CONVERT(bigint, 0))
       FROM RegionRows) AS UnknownRegionRowCount,
    CASE WHEN (SELECT COUNT_BIG(*) FROM DuplicateCoordinates) = 0
              AND (SELECT COUNT_BIG(*) FROM DuplicateMembershipTuples) = 0
              AND (SELECT COUNT_BIG(*) FROM CodeNames WHERE NamesPerCode > 1) = 0
              AND (SELECT COALESCE(SUM(CASE WHEN ExpectedMembershipStatus IN
                                                  (N'REVIEW_UNKNOWN', N'REVIEW_MISMATCH')
                                           THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END),
                                    CONVERT(bigint, 0))
                     FROM RegionRows) = 0
         THEN 'PASS' ELSE 'FAIL' END AS Status;

/* Valid multiple memberships are measured by district, not by membership row.
   MemberRows remains unaggregated; MemberCounts is the required first group
   by WorksheetName and exact source-text KRS2025 key. */
;WITH RegionRowsBase AS
(
    SELECT
        r.WorksheetName,
        CONVERT(nvarchar(4000), r.col_a) AS KRS2025,
        CONVERT(nvarchar(4000), r.col_c) AS RegionCode,
        CONVERT(nvarchar(4000), r.col_d) AS RegionName,
        CONVERT(varbinary(8000), CONVERT(nvarchar(4000), r.col_a)) AS KRS2025Key,
        CONVERT(varbinary(8000), CONVERT(nvarchar(4000), r.col_c)) AS RegionCodeKey,
        CONVERT(varbinary(8000), CONVERT(nvarchar(4000), r.col_d)) AS RegionNameKey
    FROM raw.BbsrRows AS r
    WHERE r.SourceFileId = @SourceFileId
      AND r.SourceRowKind = 'Data'
      AND r.WorksheetName COLLATE Latin1_General_100_BIN2 IN
          (N'Metropolregionen', N'Grenzregionen')
), MemberRows AS
(
    SELECT b.*
    FROM RegionRowsBase AS b
    WHERE NOT (
              (b.WorksheetName COLLATE Latin1_General_100_BIN2 =
                   N'Metropolregionen' COLLATE Latin1_General_100_BIN2
               AND b.RegionCodeKey = CONVERT(varbinary(8000), N'999')
               AND b.RegionNameKey = CONVERT(varbinary(8000), N'keine Metropolregion'))
           OR (b.WorksheetName COLLATE Latin1_General_100_BIN2 =
                   N'Grenzregionen' COLLATE Latin1_General_100_BIN2
               AND b.RegionCodeKey = CONVERT(varbinary(8000), N'99')
               AND b.RegionNameKey = CONVERT(varbinary(8000), N'keine Grenzregion'))
          )
      AND NOT (
              (b.WorksheetName COLLATE Latin1_General_100_BIN2 =
                   N'Metropolregionen' COLLATE Latin1_General_100_BIN2
               AND ((b.RegionCodeKey = CONVERT(varbinary(8000), N'999')
                     AND b.RegionNameKey <> CONVERT(varbinary(8000), N'keine Metropolregion'))
                 OR (b.RegionNameKey = CONVERT(varbinary(8000), N'keine Metropolregion')
                     AND b.RegionCodeKey <> CONVERT(varbinary(8000), N'999'))))
           OR (b.WorksheetName COLLATE Latin1_General_100_BIN2 =
                   N'Grenzregionen' COLLATE Latin1_General_100_BIN2
               AND ((b.RegionCodeKey = CONVERT(varbinary(8000), N'99')
                     AND b.RegionNameKey <> CONVERT(varbinary(8000), N'keine Grenzregion'))
                 OR (b.RegionNameKey = CONVERT(varbinary(8000), N'keine Grenzregion')
                     AND b.RegionCodeKey <> CONVERT(varbinary(8000), N'99'))))
          )
      AND NULLIF(LTRIM(RTRIM(b.KRS2025)), N'') IS NOT NULL
      AND NULLIF(LTRIM(RTRIM(b.RegionCode)), N'') IS NOT NULL
      AND NULLIF(LTRIM(RTRIM(b.RegionName)), N'') IS NOT NULL
      AND (b.WorksheetName COLLATE Latin1_General_100_BIN2 <>
               N'Grenzregionen' COLLATE Latin1_General_100_BIN2
           OR b.RegionCodeKey IN
              (CONVERT(varbinary(8000), N'10'), CONVERT(varbinary(8000), N'20'),
               CONVERT(varbinary(8000), N'30'), CONVERT(varbinary(8000), N'40'),
               CONVERT(varbinary(8000), N'50'), CONVERT(varbinary(8000), N'60'),
               CONVERT(varbinary(8000), N'70'), CONVERT(varbinary(8000), N'80'),
               CONVERT(varbinary(8000), N'90'), CONVERT(varbinary(8000), N'99')))
), MemberCounts AS
(
    SELECT WorksheetName, KRS2025, KRS2025Key,
           COUNT_BIG(*) AS MemberCount
    FROM MemberRows
    GROUP BY WorksheetName, KRS2025, KRS2025Key
), ExpectedWorksheets AS
(
    SELECT * FROM (VALUES
        (N'Metropolregionen', CONVERT(bigint, 296), CONVERT(bigint, 248),
            CONVERT(bigint, 46), CONVERT(bigint, 3)),
        (N'Grenzregionen', CONVERT(bigint, 95), CONVERT(bigint, 87),
            CONVERT(bigint, 8), CONVERT(bigint, 2))
    ) AS v(WorksheetName, ExpectedMemberRows, ExpectedMemberDistricts,
           ExpectedMultiDistricts, ExpectedMaximumMembers)
), Summary AS
(
    SELECT
        e.WorksheetName,
        e.ExpectedMemberRows,
        e.ExpectedMemberDistricts,
        e.ExpectedMultiDistricts,
        e.ExpectedMaximumMembers,
        COALESCE(SUM(m.MemberCount), CONVERT(bigint, 0)) AS MemberRows,
        COALESCE(COUNT_BIG(m.KRS2025Key), CONVERT(bigint, 0))
            AS DistrictsWithMemberRows,
        COALESCE(SUM(CASE WHEN m.MemberCount > 1 THEN CONVERT(bigint, 1)
                          ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0))
            AS DistrictsWithMultipleMembers,
        COALESCE(MAX(m.MemberCount), CONVERT(bigint, 0))
            AS MaximumMembersPerDistrict
    FROM ExpectedWorksheets AS e
    LEFT JOIN MemberCounts AS m
      ON m.WorksheetName COLLATE Latin1_General_100_BIN2 =
         e.WorksheetName COLLATE Latin1_General_100_BIN2
    GROUP BY e.WorksheetName, e.ExpectedMemberRows, e.ExpectedMemberDistricts,
             e.ExpectedMultiDistricts, e.ExpectedMaximumMembers
)
SELECT
    'REGION_MULTI_MEMBERSHIP_SUMMARY' AS CheckId,
    WorksheetName,
    ExpectedMemberRows,
    MemberRows,
    ExpectedMemberDistricts,
    DistrictsWithMemberRows,
    ExpectedMultiDistricts,
    DistrictsWithMultipleMembers,
    ExpectedMaximumMembers,
    MaximumMembersPerDistrict,
    CASE WHEN MemberRows = ExpectedMemberRows
              AND DistrictsWithMemberRows = ExpectedMemberDistricts
              AND DistrictsWithMultipleMembers = ExpectedMultiDistricts
              AND MaximumMembersPerDistrict = ExpectedMaximumMembers
         THEN 'PASS' ELSE 'FAIL' END AS Status
FROM Summary
ORDER BY WorksheetName;

/* 99 in another BBSR field is evidence that numeric-looking codes are
   field-specific. It is not converted to a region no-membership status. */
SELECT WorksheetName, SourceRowNumber, SourceColumn, RawText,
       'NON_REGION_FIELD_CODES' AS CheckId,
       'REVIEW_ONLY_NOT_NO_REGION' AS Interpretation
FROM
(
    SELECT r.WorksheetName, r.SourceRowNumber, N'bev25' AS SourceColumn,
           r.col_e AS RawText
    FROM raw.BbsrRows AS r
    WHERE r.SourceFileId = @SourceFileId
      AND r.WorksheetName IN (N'Administrativ', N'Gemeindereferenz (inkl. Kreise)')
      AND r.SourceRowKind = 'Data'
    UNION ALL
    SELECT r.WorksheetName, r.SourceRowNumber, N'BWK', r.col_i
    FROM raw.BbsrRows AS r
    WHERE r.SourceFileId = @SourceFileId
      AND r.WorksheetName IN (N'Administrativ', N'Gemeindereferenz (inkl. Kreise)')
      AND r.SourceRowKind = 'Data'
    UNION ALL
    SELECT r.WorksheetName, r.SourceRowNumber, N'GVR2025', r.col_bf
    FROM raw.BbsrRows AS r
    WHERE r.SourceFileId = @SourceFileId
      AND r.WorksheetName = N'Gemeindereferenz (inkl. Kreise)'
      AND r.SourceRowKind = 'Data'
    UNION ALL
    SELECT r.WorksheetName, r.SourceRowNumber, N'GZZ2025', r.col_bl
    FROM raw.BbsrRows AS r
    WHERE r.SourceFileId = @SourceFileId
      AND r.WorksheetName = N'Gemeindereferenz (inkl. Kreise)'
      AND r.SourceRowKind = 'Data'
    UNION ALL
    SELECT r.WorksheetName, r.SourceRowNumber, N'GZO2025', r.col_bn
    FROM raw.BbsrRows AS r
    WHERE r.SourceFileId = @SourceFileId
      AND r.WorksheetName = N'Gemeindereferenz (inkl. Kreise)'
      AND r.SourceRowKind = 'Data'
) AS NonRegionCodes
WHERE RawText IN (N'99', N'999')
ORDER BY WorksheetName, SourceRowNumber, SourceColumn;

/* Header and metadata are separate gates. The border header must retain
   KGN2024; the row-2 metadata must retain its 2025 description. */
;WITH ExpectedHeaders AS
(
    SELECT * FROM (VALUES
        (N'Metropolregionen', N'KRS2025', N'KRS_NAME', N'KMR2025', N'KMR_NAME'),
        (N'Grenzregionen', N'KRS2025', N'KRS_NAME', N'KGN2024', N'KGN_NAME')
    ) AS v(WorksheetName, ExpectedA, ExpectedB, ExpectedC, ExpectedD)
), ActualHeaders AS
(
    SELECT
        r.WorksheetName,
        COUNT_BIG(*) AS HeaderRowCount,
        MAX(CASE WHEN r.SourceRowNumber = 1
                 THEN CONVERT(nvarchar(4000), r.col_a) END) AS ActualA,
        MAX(CASE WHEN r.SourceRowNumber = 1
                 THEN CONVERT(nvarchar(4000), r.col_b) END) AS ActualB,
        MAX(CASE WHEN r.SourceRowNumber = 1
                 THEN CONVERT(nvarchar(4000), r.col_c) END) AS ActualC,
        MAX(CASE WHEN r.SourceRowNumber = 1
                 THEN CONVERT(nvarchar(4000), r.col_d) END) AS ActualD
    FROM raw.BbsrRows AS r
    WHERE r.SourceFileId = @SourceFileId
      AND r.SourceRowKind = 'Header'
      AND r.WorksheetName COLLATE Latin1_General_100_BIN2 IN
          (N'Metropolregionen', N'Grenzregionen')
    GROUP BY r.WorksheetName
)
SELECT
    'REGION_SOURCE_HEADER' AS CheckId,
    e.WorksheetName,
    e.ExpectedA, e.ExpectedB, e.ExpectedC, e.ExpectedD,
    a.HeaderRowCount,
    a.ActualA, a.ActualB, a.ActualC, a.ActualD,
    CASE WHEN a.HeaderRowCount = 1
              AND CONVERT(varbinary(8000), a.ActualA) = CONVERT(varbinary(8000), e.ExpectedA)
              AND CONVERT(varbinary(8000), a.ActualB) = CONVERT(varbinary(8000), e.ExpectedB)
              AND CONVERT(varbinary(8000), a.ActualC) = CONVERT(varbinary(8000), e.ExpectedC)
              AND CONVERT(varbinary(8000), a.ActualD) = CONVERT(varbinary(8000), e.ExpectedD)
         THEN 'PASS' ELSE 'FAIL' END AS Status
FROM ExpectedHeaders AS e
LEFT JOIN ActualHeaders AS a
  ON a.WorksheetName COLLATE Latin1_General_100_BIN2 =
     e.WorksheetName COLLATE Latin1_General_100_BIN2
ORDER BY e.WorksheetName;

;WITH ExpectedMetadata AS
(
    SELECT * FROM (VALUES
        (N'Metropolregionen',
         N'Kreise (2025) Kennziffer', N'Kreise (2025) Name',
         N'Metropolregionen (2025) Kennziffer', N'Metropolregionen (2025) Name'),
        (N'Grenzregionen',
         N'Kreise (2025) Kennziffer', N'Kreise (2025) Name',
         N'Grenzregionen - Nachbarländer (2025) Kennziffer',
         N'Grenzregionen - Nachbarländer (2025) Name')
    ) AS v(WorksheetName, ExpectedA, ExpectedB, ExpectedC, ExpectedD)
), ActualMetadata AS
(
    SELECT
        r.WorksheetName,
        COUNT_BIG(*) AS MetadataRowCount,
        MAX(CASE WHEN r.SourceRowNumber = 2
                 THEN CONVERT(nvarchar(4000), r.col_a) END) AS ActualA,
        MAX(CASE WHEN r.SourceRowNumber = 2
                 THEN CONVERT(nvarchar(4000), r.col_b) END) AS ActualB,
        MAX(CASE WHEN r.SourceRowNumber = 2
                 THEN CONVERT(nvarchar(4000), r.col_c) END) AS ActualC,
        MAX(CASE WHEN r.SourceRowNumber = 2
                 THEN CONVERT(nvarchar(4000), r.col_d) END) AS ActualD
    FROM raw.BbsrRows AS r
    WHERE r.SourceFileId = @SourceFileId
      AND r.SourceRowKind = 'Metadata'
      AND r.WorksheetName COLLATE Latin1_General_100_BIN2 IN
          (N'Metropolregionen', N'Grenzregionen')
    GROUP BY r.WorksheetName
)
SELECT
    'REGION_SOURCE_METADATA' AS CheckId,
    e.WorksheetName,
    e.ExpectedA, e.ExpectedB, e.ExpectedC, e.ExpectedD,
    a.MetadataRowCount,
    a.ActualA, a.ActualB, a.ActualC, a.ActualD,
    CASE WHEN a.MetadataRowCount = 1
              AND CONVERT(varbinary(8000), a.ActualA) = CONVERT(varbinary(8000), e.ExpectedA)
              AND CONVERT(varbinary(8000), a.ActualB) = CONVERT(varbinary(8000), e.ExpectedB)
              AND CONVERT(varbinary(8000), a.ActualC) = CONVERT(varbinary(8000), e.ExpectedC)
              AND CONVERT(varbinary(8000), a.ActualD) = CONVERT(varbinary(8000), e.ExpectedD)
         THEN 'PASS' ELSE 'FAIL' END AS Status
FROM ExpectedMetadata AS e
LEFT JOIN ActualMetadata AS a
  ON a.WorksheetName COLLATE Latin1_General_100_BIN2 =
     e.WorksheetName COLLATE Latin1_General_100_BIN2
ORDER BY e.WorksheetName;
