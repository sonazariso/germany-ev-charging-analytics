/*
    BBSR final validation 4: source lineage, worksheet shape, and dates

    READ-ONLY SSMS SCRIPT
    ----------------------
    This is the RAW-side portion of the pending pack previously embedded in
    docs/bbsr-model-final-audit.md. It keeps the approved source hash, all six
    worksheet names, all 250 tabular positions, source coordinates, worksheet
    catalog identity, and ReferenceDate semantics in one executable unit.

    PASS requires no missing control-lineage links, no coordinate duplicates,
    exact worksheet widths/retained-row counts for the verified workbook,
    exact RAW/Data row coverage, valid source masks and widths, NULL
    ReferenceDate on the five tabular worksheets, the exact territorial
    reference date on Nutzungshinweise, and the documented workbook status
    text in the source metadata evidence.

    The source-file SHA-256 check compares the registered control value with
    the approved hexadecimal value. This script does not recompute a workbook
    hash. It never fills NULL ReferenceDate values on tabular Data rows.

    CSV evidence: export every result set, including the zero-row diagnostics
    by saving a summary row with Status=PASS.
*/

USE [GermanyEVCharging];
SET NOCOUNT ON;

DECLARE @ExpectedSha256Hex varchar(64) =
    '083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525';
DECLARE @ExpectedTerritorialReferenceDate date = CONVERT(date, '2025-12-31', 23);
DECLARE @ExpectedWorkbookStatusDate date = CONVERT(date, '2026-09-11', 23);
DECLARE @ExpectedTerritorialMetadataPattern nvarchar(100) =
    N'%Gebietsstand 31.12.2025%';
DECLARE @ExpectedWorkbookStatusText nvarchar(40) = N'Stand 11.09.2026';
DECLARE @SourceFileId bigint;
DECLARE @MatchingSourceVersionCount bigint;

SELECT
    'EXECUTION_CONTEXT' AS CheckId,
    DB_NAME() AS DatabaseName,
    SUSER_SNAME() AS LoginName,
    CASE WHEN DB_NAME() = N'GermanyEVCharging' THEN 'PASS' ELSE 'FAIL' END AS Status;

SELECT @MatchingSourceVersionCount = COUNT_BIG(*)
FROM ctl.SourceFiles AS sf
WHERE sf.SourceSystemCode = 'BBSR'
  AND sf.SourceFileSha256 = CONVERT(varbinary(32), @ExpectedSha256Hex, 2);

IF @MatchingSourceVersionCount <> 1
BEGIN
    SELECT
        'SOURCE_VERSION' AS CheckId,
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
    'SOURCE_VERSION' AS CheckId,
    @MatchingSourceVersionCount AS MatchingSourceVersionCount,
    @SourceFileId AS SelectedSourceFileId,
    sf.SourceFileName,
    sf.SourceVersionNote,
    @ExpectedSha256Hex AS ExpectedSha256Hex,
    CONVERT(varchar(64), sf.SourceFileSha256, 2) AS ActualSha256Hex,
    'Registered SHA-256 equality; workbook hash is not recomputed by this script.'
        AS HashCheckMethod,
    CASE WHEN sf.SourceFileId = @SourceFileId
              AND DATALENGTH(sf.SourceFileSha256) = 32
              AND sf.SourceFileSha256 = CONVERT(varbinary(32), @ExpectedSha256Hex, 2)
         THEN 'PASS' ELSE 'FAIL' END AS Status
FROM ctl.SourceFiles AS sf
WHERE sf.SourceFileId = @SourceFileId;

/* The documented workbook order is the six ordinal/name pairs below. */
;WITH ExpectedWorksheets AS
(
    SELECT * FROM (VALUES
        (CONVERT(smallint, 1), N'Nutzungshinweise'),
        (CONVERT(smallint, 2), N'Administrativ'),
        (CONVERT(smallint, 3), N'Gemeindereferenz (inkl. Kreise)'),
        (CONVERT(smallint, 4), N'Kreisreferenz'),
        (CONVERT(smallint, 5), N'Metropolregionen'),
        (CONVERT(smallint, 6), N'Grenzregionen')
    ) AS v(WorksheetOrdinal, WorksheetName)
), SourceCatalog AS
(
    SELECT
        sw.SourceWorksheetId,
        sw.SourceFileId,
        sw.WorksheetName,
        sw.WorksheetOrdinal,
        sw.ReferenceDate
    FROM ctl.SourceWorksheets AS sw
    WHERE sw.SourceFileId = @SourceFileId
), DistinctCatalogNames AS
(
    SELECT DISTINCT
        c.WorksheetName COLLATE Latin1_General_100_BIN2 AS WorksheetName
    FROM SourceCatalog AS c
), DuplicateCatalogIds AS
(
    SELECT
        c.SourceWorksheetId,
        COUNT_BIG(*) AS DuplicateOccurrences
    FROM SourceCatalog AS c
    GROUP BY c.SourceWorksheetId
    HAVING COUNT_BIG(*) > 1
), DuplicateCatalogOrdinals AS
(
    SELECT
        c.WorksheetOrdinal,
        COUNT_BIG(*) AS DuplicateOccurrences
    FROM SourceCatalog AS c
    GROUP BY c.WorksheetOrdinal
    HAVING COUNT_BIG(*) > 1
), DuplicateCatalogNames AS
(
    SELECT
        c.WorksheetName COLLATE Latin1_General_100_BIN2 AS WorksheetName,
        COUNT_BIG(*) AS DuplicateOccurrences
    FROM SourceCatalog AS c
    GROUP BY c.WorksheetName COLLATE Latin1_General_100_BIN2
    HAVING COUNT_BIG(*) > 1
), CatalogMeasures AS
(
    SELECT
        CONVERT(bigint, 6) AS ExpectedWorksheetCount,
        (SELECT COUNT_BIG(*) FROM SourceCatalog)
            AS ActualCatalogWorksheetCount,
        (SELECT COUNT_BIG(*) FROM ExpectedWorksheets AS e
         WHERE EXISTS
         (
             SELECT 1
             FROM SourceCatalog AS c
             WHERE c.WorksheetName COLLATE Latin1_General_100_BIN2
                   = e.WorksheetName COLLATE Latin1_General_100_BIN2
         )) AS ExpectedWorksheetNamesFound,
        (SELECT COUNT_BIG(*) FROM ExpectedWorksheets AS e
         WHERE NOT EXISTS
         (
             SELECT 1
             FROM SourceCatalog AS c
             WHERE c.WorksheetName COLLATE Latin1_General_100_BIN2
                   = e.WorksheetName COLLATE Latin1_General_100_BIN2
         )) AS MissingExpectedWorksheetNames,
        (SELECT COUNT_BIG(*)
         FROM ExpectedWorksheets AS e
         WHERE EXISTS
         (
             SELECT 1
             FROM SourceCatalog AS c
             WHERE c.WorksheetOrdinal = e.WorksheetOrdinal
               AND (
                    c.WorksheetName IS NULL
                    OR c.WorksheetName COLLATE Latin1_General_100_BIN2
                       <> e.WorksheetName COLLATE Latin1_General_100_BIN2
               )
         )) AS CatalogWorksheetNameMismatches,
        (SELECT COUNT_BIG(*)
         FROM ExpectedWorksheets AS e
         WHERE EXISTS
         (
             SELECT 1
             FROM SourceCatalog AS c
             WHERE c.WorksheetName COLLATE Latin1_General_100_BIN2
                       = e.WorksheetName COLLATE Latin1_General_100_BIN2
               AND (
                    c.WorksheetOrdinal IS NULL
                    OR c.WorksheetOrdinal <> e.WorksheetOrdinal
               )
         )) AS CatalogWorksheetOrdinalMismatches,
        (SELECT COUNT_BIG(*)
         FROM ExpectedWorksheets AS e
         WHERE EXISTS
         (
             SELECT 1
             FROM SourceCatalog AS c
             WHERE c.WorksheetOrdinal = e.WorksheetOrdinal
               AND c.WorksheetName COLLATE Latin1_General_100_BIN2
                   = e.WorksheetName COLLATE Latin1_General_100_BIN2
         )) AS CorrectOrdinalNamePairs,
        (SELECT COUNT_BIG(*)
         FROM SourceCatalog AS c
         WHERE NOT EXISTS
         (
             SELECT 1
             FROM ExpectedWorksheets AS e
             WHERE e.WorksheetOrdinal = c.WorksheetOrdinal
               AND e.WorksheetName COLLATE Latin1_General_100_BIN2
                   = c.WorksheetName COLLATE Latin1_General_100_BIN2
         )) AS UnexpectedCatalogWorksheets,
        (SELECT COUNT_BIG(*)
         FROM SourceCatalog AS c
         WHERE NOT EXISTS
         (
             SELECT 1
             FROM ExpectedWorksheets AS e
             WHERE e.WorksheetName COLLATE Latin1_General_100_BIN2
                   = c.WorksheetName COLLATE Latin1_General_100_BIN2
         )) AS UnexpectedCatalogWorksheetNames,
        (SELECT COUNT_BIG(*) FROM DistinctCatalogNames)
            AS DistinctCatalogWorksheetNames,
        (SELECT COUNT_BIG(DISTINCT c.SourceWorksheetId)
         FROM SourceCatalog AS c) AS DistinctCatalogSourceWorksheetIds,
        (SELECT COUNT_BIG(DISTINCT c.WorksheetOrdinal)
         FROM SourceCatalog AS c) AS DistinctCatalogWorksheetOrdinals,
        (SELECT COUNT_BIG(*) FROM DuplicateCatalogIds)
            AS DuplicateSourceWorksheetIdGroups,
        (SELECT COALESCE(SUM(d.DuplicateOccurrences - CONVERT(bigint, 1)), CONVERT(bigint, 0))
         FROM DuplicateCatalogIds AS d) AS DuplicateSourceWorksheetIdRows,
        (SELECT COUNT_BIG(*) FROM DuplicateCatalogOrdinals)
            AS DuplicateWorksheetOrdinalGroups,
        (SELECT COALESCE(SUM(d.DuplicateOccurrences - CONVERT(bigint, 1)), CONVERT(bigint, 0))
         FROM DuplicateCatalogOrdinals AS d) AS DuplicateWorksheetOrdinalRows,
        (SELECT COUNT_BIG(*) FROM DuplicateCatalogNames)
            AS DuplicateWorksheetNameGroups,
        (SELECT COALESCE(SUM(d.DuplicateOccurrences - CONVERT(bigint, 1)), CONVERT(bigint, 0))
         FROM DuplicateCatalogNames AS d) AS DuplicateWorksheetNameRows,
        (SELECT COUNT_BIG(*) FROM SourceCatalog AS c
         WHERE c.SourceFileId = @SourceFileId)
            AS CatalogRowsForSelectedSourceFile
)
SELECT
    'SOURCE_WORKSHEET_CATALOG' AS CheckId,
    ExpectedWorksheetCount,
    ActualCatalogWorksheetCount,
    ExpectedWorksheetNamesFound,
    MissingExpectedWorksheetNames,
    CorrectOrdinalNamePairs,
    CatalogWorksheetNameMismatches,
    CatalogWorksheetOrdinalMismatches,
    UnexpectedCatalogWorksheets,
    UnexpectedCatalogWorksheetNames,
    DistinctCatalogSourceWorksheetIds,
    DistinctCatalogWorksheetOrdinals,
    DistinctCatalogWorksheetNames,
    DuplicateSourceWorksheetIdGroups,
    DuplicateSourceWorksheetIdRows,
    DuplicateWorksheetOrdinalGroups,
    DuplicateWorksheetOrdinalRows,
    DuplicateWorksheetNameGroups,
    DuplicateWorksheetNameRows,
    CatalogRowsForSelectedSourceFile,
    CASE WHEN ExpectedWorksheetCount = 6
              AND ActualCatalogWorksheetCount = 6
              AND ExpectedWorksheetNamesFound = 6
              AND MissingExpectedWorksheetNames = 0
              AND CorrectOrdinalNamePairs = 6
              AND CatalogWorksheetNameMismatches = 0
              AND CatalogWorksheetOrdinalMismatches = 0
              AND UnexpectedCatalogWorksheets = 0
              AND UnexpectedCatalogWorksheetNames = 0
              AND DistinctCatalogSourceWorksheetIds = 6
              AND DistinctCatalogWorksheetOrdinals = 6
              AND DistinctCatalogWorksheetNames = 6
              AND DuplicateSourceWorksheetIdGroups = 0
              AND DuplicateSourceWorksheetIdRows = 0
              AND DuplicateWorksheetOrdinalGroups = 0
              AND DuplicateWorksheetOrdinalRows = 0
              AND DuplicateWorksheetNameGroups = 0
              AND DuplicateWorksheetNameRows = 0
              AND CatalogRowsForSelectedSourceFile = 6
         THEN 'PASS' ELSE 'FAIL' END AS Status
FROM CatalogMeasures;

/* Each detail status uses only the expected worksheet's own identity. */
;WITH ExpectedWorksheets AS
(
    SELECT * FROM (VALUES
        (CONVERT(smallint, 1), N'Nutzungshinweise'),
        (CONVERT(smallint, 2), N'Administrativ'),
        (CONVERT(smallint, 3), N'Gemeindereferenz (inkl. Kreise)'),
        (CONVERT(smallint, 4), N'Kreisreferenz'),
        (CONVERT(smallint, 5), N'Metropolregionen'),
        (CONVERT(smallint, 6), N'Grenzregionen')
    ) AS v(WorksheetOrdinal, WorksheetName)
), SourceCatalog AS
(
    SELECT
        sw.SourceWorksheetId,
        sw.WorksheetName,
        sw.WorksheetOrdinal
    FROM ctl.SourceWorksheets AS sw
    WHERE sw.SourceFileId = @SourceFileId
), CatalogByOrdinal AS
(
    SELECT
        c.WorksheetOrdinal,
        COUNT_BIG(*) AS ActualCatalogRowsAtOrdinal,
        COALESCE(SUM(CASE WHEN c.SourceWorksheetId IS NULL THEN 1 ELSE 0 END), 0)
            AS NullSourceWorksheetIdsAtOrdinal,
        MIN(c.SourceWorksheetId) AS ActualSourceWorksheetIdMin,
        MAX(c.SourceWorksheetId) AS ActualSourceWorksheetIdMax,
        MIN(c.WorksheetName COLLATE Latin1_General_100_BIN2)
            AS ActualWorksheetNameMin,
        MAX(c.WorksheetName COLLATE Latin1_General_100_BIN2)
            AS ActualWorksheetNameMax,
        MIN(c.WorksheetOrdinal) AS ActualWorksheetOrdinalMin,
        MAX(c.WorksheetOrdinal) AS ActualWorksheetOrdinalMax
    FROM SourceCatalog AS c
    GROUP BY c.WorksheetOrdinal
), CatalogByName AS
(
    SELECT
        c.WorksheetName COLLATE Latin1_General_100_BIN2 AS WorksheetName,
        COUNT_BIG(*) AS ActualCatalogRowsAtName,
        COALESCE(SUM(CASE WHEN c.WorksheetOrdinal IS NULL THEN 1 ELSE 0 END), 0)
            AS NullWorksheetOrdinalsAtName,
        MIN(c.WorksheetOrdinal) AS ActualWorksheetOrdinalMin,
        MAX(c.WorksheetOrdinal) AS ActualWorksheetOrdinalMax
    FROM SourceCatalog AS c
    GROUP BY c.WorksheetName COLLATE Latin1_General_100_BIN2
)
SELECT
    'SOURCE_WORKSHEET_CATALOG_DETAIL' AS CheckId,
    e.WorksheetOrdinal AS ExpectedWorksheetOrdinal,
    e.WorksheetName AS ExpectedWorksheetName,
    COALESCE(o.ActualCatalogRowsAtOrdinal, CONVERT(bigint, 0))
        AS ActualCatalogRowsAtOrdinal,
    CASE WHEN o.ActualCatalogRowsAtOrdinal = 1
         THEN o.ActualSourceWorksheetIdMin END AS ActualSourceWorksheetId,
    CASE WHEN o.ActualCatalogRowsAtOrdinal = 1
         THEN o.ActualWorksheetNameMin END AS ActualWorksheetName,
    CASE WHEN o.ActualCatalogRowsAtOrdinal = 1
         THEN o.ActualWorksheetOrdinalMin END AS ActualWorksheetOrdinal,
    COALESCE(n.ActualCatalogRowsAtName, CONVERT(bigint, 0))
        AS ActualCatalogRowsAtName,
    COALESCE(o.NullSourceWorksheetIdsAtOrdinal, CONVERT(bigint, 0))
        AS NullSourceWorksheetIdsAtOrdinal,
    COALESCE(n.NullWorksheetOrdinalsAtName, CONVERT(bigint, 0))
        AS NullWorksheetOrdinalsAtName,
    CASE WHEN o.ActualCatalogRowsAtOrdinal = 1
              AND o.NullSourceWorksheetIdsAtOrdinal = 0
              AND o.ActualWorksheetNameMin COLLATE Latin1_General_100_BIN2
                  = e.WorksheetName COLLATE Latin1_General_100_BIN2
              AND o.ActualWorksheetNameMax COLLATE Latin1_General_100_BIN2
                  = e.WorksheetName COLLATE Latin1_General_100_BIN2
              AND o.ActualWorksheetOrdinalMin = e.WorksheetOrdinal
              AND o.ActualWorksheetOrdinalMax = e.WorksheetOrdinal
              AND n.ActualCatalogRowsAtName = 1
              AND n.NullWorksheetOrdinalsAtName = 0
              AND n.ActualWorksheetOrdinalMin = e.WorksheetOrdinal
              AND n.ActualWorksheetOrdinalMax = e.WorksheetOrdinal
         THEN 'PASS' ELSE 'FAIL' END AS Status
FROM ExpectedWorksheets AS e
LEFT JOIN CatalogByOrdinal AS o
  ON o.WorksheetOrdinal = e.WorksheetOrdinal
LEFT JOIN CatalogByName AS n
  ON n.WorksheetName COLLATE Latin1_General_100_BIN2
     = e.WorksheetName COLLATE Latin1_General_100_BIN2
ORDER BY e.WorksheetOrdinal;

;WITH ExpectedWorksheets AS
(
    SELECT * FROM (VALUES
        (CONVERT(smallint, 1), N'Nutzungshinweise', CONVERT(smallint, 1), CONVERT(bigint, 14), CONVERT(bigint, 0), CONVERT(bigint, 0), CONVERT(bigint, 10), CONVERT(bigint, 4), @ExpectedTerritorialReferenceDate),
        (CONVERT(smallint, 2), N'Administrativ', CONVERT(smallint, 16), CONVERT(bigint, 10951), CONVERT(bigint, 10949), CONVERT(bigint, 1), CONVERT(bigint, 1), CONVERT(bigint, 0), CONVERT(date, NULL)),
        (CONVERT(smallint, 3), N'Gemeindereferenz (inkl. Kreise)', CONVERT(smallint, 150), CONVERT(bigint, 10951), CONVERT(bigint, 10949), CONVERT(bigint, 1), CONVERT(bigint, 1), CONVERT(bigint, 0), CONVERT(date, NULL)),
        (CONVERT(smallint, 4), N'Kreisreferenz', CONVERT(smallint, 76), CONVERT(bigint, 402), CONVERT(bigint, 400), CONVERT(bigint, 1), CONVERT(bigint, 1), CONVERT(bigint, 0), CONVERT(date, NULL)),
        (CONVERT(smallint, 5), N'Metropolregionen', CONVERT(smallint, 4), CONVERT(bigint, 450), CONVERT(bigint, 448), CONVERT(bigint, 1), CONVERT(bigint, 1), CONVERT(bigint, 0), CONVERT(date, NULL)),
        (CONVERT(smallint, 6), N'Grenzregionen', CONVERT(smallint, 4), CONVERT(bigint, 410), CONVERT(bigint, 408), CONVERT(bigint, 1), CONVERT(bigint, 1), CONVERT(bigint, 0), CONVERT(date, NULL))
    ) AS v
    (
        WorksheetOrdinal,
        WorksheetName,
        ExpectedWidth,
        ExpectedRetainedRows,
        ExpectedDataRows,
        ExpectedHeaderRows,
        ExpectedMetadataRows,
        ExpectedBlankRows,
        ExpectedReferenceDate
    )
), ActualWorksheets AS
(
    SELECT
        r.WorksheetName,
        MAX(r.SourceColumnCount) AS ActualWidth,
        COUNT_BIG(*) AS ActualRetainedRows,
        COUNT(DISTINCT r.SourceColumnCount) AS WidthValueCount,
        SUM(CASE WHEN r.SourceColumnCount IS NULL THEN 1 ELSE 0 END)
            AS NullSourceColumnCountRows,
        SUM(CASE WHEN r.SourceColumnCount IS NOT NULL
                       AND (r.SourceColumnCount < 1 OR r.SourceColumnCount > 150)
                 THEN 1 ELSE 0 END) AS InvalidSourceWidthRows,
        MIN(r.SourceRowNumber) AS MinSourceRowNumber,
        MAX(r.SourceRowNumber) AS MaxSourceRowNumber,
        SUM(CASE WHEN r.SourceRowKind = 'Data' THEN 1 ELSE 0 END)
            AS DataRows,
        SUM(CASE WHEN r.SourceRowKind = 'Header' THEN 1 ELSE 0 END)
            AS HeaderRows,
        SUM(CASE WHEN r.SourceRowKind = 'Metadata' THEN 1 ELSE 0 END)
            AS MetadataRows,
        SUM(CASE WHEN r.SourceRowKind = 'Blank' THEN 1 ELSE 0 END)
            AS BlankRows,
        SUM(CASE WHEN r.SourceRowKind NOT IN ('Data', 'Header', 'Metadata', 'Blank')
                 THEN 1 ELSE 0 END) AS OtherRowKindRows,
        SUM(CASE WHEN r.SourceRowKind = 'Data'
                      AND r.ReferenceDate IS NOT NULL
                 THEN 1 ELSE 0 END) AS DataRowsWithReferenceDate,
        COUNT(DISTINCT r.ReferenceDate) AS ReferenceDateValueCount,
        SUM(CASE WHEN r.ReferenceDate IS NULL THEN 1 ELSE 0 END)
            AS NullReferenceDateRows,
        MAX(r.ReferenceDate) AS ActualReferenceDate
    FROM raw.BbsrRows AS r
    WHERE r.SourceFileId = @SourceFileId
    GROUP BY r.WorksheetName
)
SELECT
    e.WorksheetOrdinal,
    e.WorksheetName,
    e.ExpectedWidth,
    a.ActualWidth,
    e.ExpectedRetainedRows,
    a.ActualRetainedRows,
    e.ExpectedDataRows,
    a.DataRows,
    e.ExpectedHeaderRows,
    a.HeaderRows,
    e.ExpectedMetadataRows,
    a.MetadataRows,
    e.ExpectedBlankRows,
    a.BlankRows,
    a.OtherRowKindRows,
    a.WidthValueCount,
    a.NullSourceColumnCountRows,
    a.InvalidSourceWidthRows,
    a.MinSourceRowNumber,
    a.MaxSourceRowNumber,
    e.ExpectedReferenceDate,
    a.ActualReferenceDate,
    a.ReferenceDateValueCount,
    a.NullReferenceDateRows,
    a.DataRowsWithReferenceDate,
    CASE WHEN c.SourceWorksheetId IS NOT NULL
              AND c.WorksheetName COLLATE Latin1_General_100_BIN2
                  = e.WorksheetName COLLATE Latin1_General_100_BIN2
              AND c.WorksheetOrdinal = e.WorksheetOrdinal
              AND a.ActualWidth = e.ExpectedWidth
              AND a.ActualRetainedRows = e.ExpectedRetainedRows
              AND a.DataRows = e.ExpectedDataRows
              AND a.HeaderRows = e.ExpectedHeaderRows
              AND a.MetadataRows = e.ExpectedMetadataRows
              AND a.BlankRows = e.ExpectedBlankRows
              AND a.OtherRowKindRows = 0
              AND a.WidthValueCount = 1
              AND a.NullSourceColumnCountRows = 0
              AND a.InvalidSourceWidthRows = 0
              AND a.MinSourceRowNumber = 1
              AND a.MaxSourceRowNumber = e.ExpectedRetainedRows
              AND a.DataRowsWithReferenceDate = 0
              AND (
                    (e.WorksheetName = N'Nutzungshinweise'
                     AND a.ReferenceDateValueCount = 1
                     AND a.NullReferenceDateRows = 0
                     AND a.ActualReferenceDate = @ExpectedTerritorialReferenceDate
                     AND c.ReferenceDate = @ExpectedTerritorialReferenceDate)
                    OR
                    (e.WorksheetName <> N'Nutzungshinweise'
                     AND a.ReferenceDateValueCount = 0
                     AND a.NullReferenceDateRows = a.ActualRetainedRows
                     AND c.ReferenceDate IS NULL)
                  )
         THEN 'PASS' ELSE 'FAIL' END AS Status
FROM ExpectedWorksheets AS e
LEFT JOIN ActualWorksheets AS a
  ON a.WorksheetName COLLATE Latin1_General_100_BIN2
     = e.WorksheetName COLLATE Latin1_General_100_BIN2
LEFT JOIN ctl.SourceWorksheets AS c
  ON c.SourceFileId = @SourceFileId
 AND c.WorksheetOrdinal = e.WorksheetOrdinal
ORDER BY e.WorksheetOrdinal;

/* All five tabular worksheet widths sum to 250 positional fields. */
;WITH ExpectedTabularWidths AS
(
    SELECT * FROM (VALUES
        (N'Administrativ', CONVERT(smallint, 16)),
        (N'Gemeindereferenz (inkl. Kreise)', CONVERT(smallint, 150)),
        (N'Kreisreferenz', CONVERT(smallint, 76)),
        (N'Metropolregionen', CONVERT(smallint, 4)),
        (N'Grenzregionen', CONVERT(smallint, 4))
    ) AS v(WorksheetName, ExpectedWidth)
), ActualTabularWidths AS
(
    SELECT r.WorksheetName, MAX(r.SourceColumnCount) AS ActualWidth
    FROM raw.BbsrRows AS r
    WHERE r.SourceFileId = @SourceFileId
      AND r.WorksheetName <> N'Nutzungshinweise'
    GROUP BY r.WorksheetName
)
SELECT
    'TABULAR_POSITION_COVERAGE' AS CheckId,
    (SELECT COUNT_BIG(*) FROM ExpectedTabularWidths) AS ExpectedTabularWorksheetCount,
    (SELECT COUNT_BIG(*) FROM ActualTabularWidths) AS ActualTabularWorksheetCount,
    (SELECT COALESCE(SUM(CONVERT(bigint, ActualWidth)), CONVERT(bigint, 0))
     FROM ActualTabularWidths) AS ObservedTabularSourcePositions,
    CONVERT(bigint, 5) AS ExpectedTabularSourcePositionsWorksheetCount,
    CONVERT(bigint, 250) AS ExpectedTabularSourcePositions,
    SUM(CASE WHEN a.WorksheetName IS NULL
                  OR a.ActualWidth <> e.ExpectedWidth
             THEN 1 ELSE 0 END) AS WidthMismatches,
    CASE WHEN (SELECT COUNT_BIG(*) FROM ExpectedTabularWidths) = 5
              AND (SELECT COUNT_BIG(*) FROM ActualTabularWidths) = 5
              AND (SELECT COALESCE(SUM(CONVERT(bigint, ActualWidth)), CONVERT(bigint, 0))
                   FROM ActualTabularWidths) = 250
              AND SUM(CASE WHEN a.WorksheetName IS NULL
                                OR a.ActualWidth <> e.ExpectedWidth
                           THEN 1 ELSE 0 END) = 0
         THEN 'PASS' ELSE 'FAIL' END AS Status
FROM ExpectedTabularWidths AS e
LEFT JOIN ActualTabularWidths AS a
  ON a.WorksheetName COLLATE Latin1_General_100_BIN2
     = e.WorksheetName COLLATE Latin1_General_100_BIN2;

SELECT
    'PHYSICAL_POSITION_COLUMNS' AS CheckId,
    COUNT(*) AS PositionalColumnCount,
    SUM(CASE WHEN name = N'col_a' THEN 1 ELSE 0 END) AS HasColA,
    SUM(CASE WHEN name = N'col_et' THEN 1 ELSE 0 END) AS HasColEt,
    CASE WHEN COUNT(*) = 150
              AND SUM(CASE WHEN name = N'col_a' THEN 1 ELSE 0 END) = 1
              AND SUM(CASE WHEN name = N'col_et' THEN 1 ELSE 0 END) = 1
         THEN 'PASS' ELSE 'FAIL' END AS Status
FROM sys.columns
WHERE object_id = OBJECT_ID(N'raw.BbsrRows', N'U')
  AND name LIKE N'col[_]%';

/* Exact workbook-wide RAW and Data row coverage, including unexpected sheets. */
;WITH ExpectedWorksheets AS
(
    SELECT * FROM (VALUES
        (CONVERT(smallint, 1), N'Nutzungshinweise'),
        (CONVERT(smallint, 2), N'Administrativ'),
        (CONVERT(smallint, 3), N'Gemeindereferenz (inkl. Kreise)'),
        (CONVERT(smallint, 4), N'Kreisreferenz'),
        (CONVERT(smallint, 5), N'Metropolregionen'),
        (CONVERT(smallint, 6), N'Grenzregionen')
    ) AS v(WorksheetOrdinal, WorksheetName)
), SourceCatalog AS
(
    SELECT sw.SourceWorksheetId, sw.WorksheetName, sw.WorksheetOrdinal
    FROM ctl.SourceWorksheets AS sw
    WHERE sw.SourceFileId = @SourceFileId
), RawCoverage AS
(
    SELECT
        COUNT_BIG(*) AS TotalRawRows,
        COALESCE(SUM(CASE WHEN r.SourceRowKind = 'Data' THEN 1 ELSE 0 END), 0)
            AS TotalDataRows,
        COUNT_BIG(DISTINCT r.WorksheetName) AS RawWorksheetNameCount,
        COALESCE(SUM(CASE WHEN e.WorksheetName IS NULL THEN 1 ELSE 0 END), 0)
            AS UnexpectedWorksheetRows
    FROM raw.BbsrRows AS r
    LEFT JOIN ExpectedWorksheets AS e
      ON e.WorksheetName COLLATE Latin1_General_100_BIN2
         = r.WorksheetName COLLATE Latin1_General_100_BIN2
    WHERE r.SourceFileId = @SourceFileId
)
SELECT
    'SOURCE_ROW_COVERAGE' AS CheckId,
    rc.TotalRawRows,
    CONVERT(bigint, 23178) AS ExpectedTotalRawRows,
    rc.TotalDataRows,
    CONVERT(bigint, 23154) AS ExpectedTotalDataRows,
    rc.RawWorksheetNameCount,
    CONVERT(bigint, 6) AS ExpectedWorksheetCount,
    rc.UnexpectedWorksheetRows,
    (SELECT COUNT_BIG(*) FROM SourceCatalog) AS CatalogWorksheetCount,
    (SELECT COUNT_BIG(*)
     FROM ExpectedWorksheets AS e
     WHERE NOT EXISTS
     (
         SELECT 1
         FROM SourceCatalog AS c
         WHERE c.WorksheetOrdinal = e.WorksheetOrdinal
           AND c.WorksheetName COLLATE Latin1_General_100_BIN2
               = e.WorksheetName COLLATE Latin1_General_100_BIN2
     )) AS MissingExpectedCatalogWorksheets,
    (SELECT COUNT_BIG(*)
     FROM SourceCatalog AS c
     WHERE NOT EXISTS
     (
         SELECT 1
         FROM ExpectedWorksheets AS e
         WHERE e.WorksheetOrdinal = c.WorksheetOrdinal
           AND e.WorksheetName COLLATE Latin1_General_100_BIN2
               = c.WorksheetName COLLATE Latin1_General_100_BIN2
     )) AS UnexpectedCatalogWorksheets,
    CASE WHEN rc.TotalRawRows = 23178
              AND rc.TotalDataRows = 23154
              AND rc.RawWorksheetNameCount = 6
              AND rc.UnexpectedWorksheetRows = 0
              AND (SELECT COUNT_BIG(*) FROM SourceCatalog) = 6
              AND (SELECT COUNT_BIG(*)
                   FROM ExpectedWorksheets AS e
                   WHERE NOT EXISTS
                   (
                       SELECT 1
                       FROM SourceCatalog AS c
                       WHERE c.WorksheetOrdinal = e.WorksheetOrdinal
                         AND c.WorksheetName COLLATE Latin1_General_100_BIN2
                             = e.WorksheetName COLLATE Latin1_General_100_BIN2
                   )) = 0
              AND (SELECT COUNT_BIG(*)
                   FROM SourceCatalog AS c
                   WHERE NOT EXISTS
                   (
                       SELECT 1
                       FROM ExpectedWorksheets AS e
                       WHERE e.WorksheetOrdinal = c.WorksheetOrdinal
                         AND e.WorksheetName COLLATE Latin1_General_100_BIN2
                             = c.WorksheetName COLLATE Latin1_General_100_BIN2
                   )) = 0
         THEN 'PASS' ELSE 'FAIL' END AS Status
FROM RawCoverage AS rc;

;WITH DuplicateCoordinates AS
(
    SELECT
        SourceWorksheetId,
        SourceRowNumber,
        COUNT_BIG(*) AS DuplicateCoordinateOccurrences
    FROM raw.BbsrRows
    WHERE SourceFileId = @SourceFileId
    GROUP BY SourceWorksheetId, SourceRowNumber
    HAVING COUNT_BIG(*) > 1
)
SELECT
    'RAW_SOURCE_COORDINATES' AS CheckId,
    COUNT_BIG(*) AS DuplicateCoordinateGroups,
    CASE WHEN COUNT_BIG(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS Status
FROM DuplicateCoordinates;

;WITH ExpectedWorksheets AS
(
    SELECT * FROM (VALUES
        (N'Nutzungshinweise', CONVERT(smallint, 1), CONVERT(smallint, 1)),
        (N'Administrativ', CONVERT(smallint, 2), CONVERT(smallint, 16)),
        (N'Gemeindereferenz (inkl. Kreise)', CONVERT(smallint, 3), CONVERT(smallint, 150)),
        (N'Kreisreferenz', CONVERT(smallint, 4), CONVERT(smallint, 76)),
        (N'Metropolregionen', CONVERT(smallint, 5), CONVERT(smallint, 4)),
        (N'Grenzregionen', CONVERT(smallint, 6), CONVERT(smallint, 4))
    ) AS v(WorksheetName, ExpectedWorksheetOrdinal, ExpectedWidth)
), LineageMeasures AS
(
    SELECT
        COUNT_BIG(*) AS RawRowCount,
        SUM(CASE WHEN r.SourceFileId IS NULL
                       OR sf.SourceFileId IS NULL
                       OR sf.SourceFileId <> @SourceFileId
                 THEN 1 ELSE 0 END) AS InvalidSourceFileIds,
        SUM(CASE WHEN sf.SourceFileId IS NULL
                       OR sf.SourceFileSha256 IS NULL
                       OR DATALENGTH(sf.SourceFileSha256) <> 32
                       OR sf.SourceFileSha256 <> CONVERT(varbinary(32), @ExpectedSha256Hex, 2)
                 THEN 1 ELSE 0 END) AS SourceFileSha256Mismatches,
        SUM(CASE WHEN r.SourceWorksheetId IS NULL
                       OR sw.SourceWorksheetId IS NULL
                       OR sw.SourceWorksheetId <> r.SourceWorksheetId
                 THEN 1 ELSE 0 END) AS InvalidSourceWorksheetIds,
        SUM(CASE WHEN sw.SourceWorksheetId IS NULL
                       OR sw.WorksheetName IS NULL
                       OR r.WorksheetName IS NULL
                       OR sw.WorksheetName COLLATE Latin1_General_100_BIN2
                          <> r.WorksheetName COLLATE Latin1_General_100_BIN2
                 THEN 1 ELSE 0 END) AS WorksheetNameMismatches,
        SUM(CASE WHEN sw.SourceWorksheetId IS NULL
                       OR e.ExpectedWorksheetOrdinal IS NULL
                       OR sw.WorksheetOrdinal IS NULL
                       OR sw.WorksheetOrdinal <> e.ExpectedWorksheetOrdinal
                 THEN 1 ELSE 0 END) AS WorksheetOrdinalMismatches,
        SUM(CASE WHEN r.SourceRowSha256 IS NULL THEN 1 ELSE 0 END)
            AS NullSourceRowHashes,
        SUM(CASE WHEN r.SourceRowSha256 IS NOT NULL
                       AND DATALENGTH(r.SourceRowSha256) <> 32
                 THEN 1 ELSE 0 END) AS InvalidSourceRowHashLengths,
        SUM(CASE WHEN r.SourceIdentifier IS NULL
                       OR sw.WorksheetOrdinal IS NULL
                       OR r.SourceIdentifier COLLATE Latin1_General_100_BIN2
                          <> CONCAT(
                               N'BBSR|worksheet=', sw.WorksheetOrdinal,
                               N'|row=', r.SourceRowNumber
                             ) COLLATE Latin1_General_100_BIN2
                 THEN 1 ELSE 0 END) AS InvalidSourceIdentifiers,
        SUM(CASE WHEN r.SourceRowNumber IS NULL OR r.SourceRowNumber < 1
                 THEN 1 ELSE 0 END) AS InvalidSourceRowNumbers,
        SUM(CASE WHEN sw.SourceWorksheetId IS NULL THEN 1
                 WHEN r.ReferenceDate = sw.ReferenceDate THEN 0
                 WHEN r.ReferenceDate IS NULL AND sw.ReferenceDate IS NULL THEN 0
                 ELSE 1 END) AS ReferenceDateCatalogMismatches,
        SUM(CASE WHEN r.SourceColumnCount IS NULL THEN 1 ELSE 0 END)
            AS NullSourceColumnCounts,
        SUM(CASE WHEN r.SourceColumnCount IS NOT NULL
                       AND (r.SourceColumnCount < 1 OR r.SourceColumnCount > 150)
                 THEN 1 ELSE 0 END) AS InvalidSourceWidths,
        SUM(CASE WHEN e.ExpectedWidth IS NULL
                       OR r.SourceColumnCount IS NULL
                       OR r.SourceColumnCount <> e.ExpectedWidth
                 THEN 1 ELSE 0 END) AS SourceWidthWorksheetMismatches,
        SUM(CASE WHEN r.SourceColumnPresenceMask IS NULL THEN 1 ELSE 0 END)
            AS NullSourceColumnPresenceMasks,
        SUM(CASE WHEN r.SourceColumnPresenceMask IS NOT NULL
                       AND (
                           r.SourceColumnCount IS NULL
                           OR r.SourceColumnCount NOT BETWEEN 1 AND 150
                           OR DATALENGTH(r.SourceColumnPresenceMask)
                              <> ((CONVERT(int, r.SourceColumnCount) + 7) / 8)
                       )
                 THEN 1 ELSE 0 END) AS InvalidPresenceMaskLengths
    FROM raw.BbsrRows AS r
    LEFT JOIN ctl.SourceFiles AS sf
      ON sf.SourceFileId = r.SourceFileId
    LEFT JOIN ctl.SourceWorksheets AS sw
      ON sw.SourceFileId = r.SourceFileId
     AND sw.SourceWorksheetId = r.SourceWorksheetId
    LEFT JOIN ExpectedWorksheets AS e
      ON e.WorksheetName COLLATE Latin1_General_100_BIN2
         = r.WorksheetName COLLATE Latin1_General_100_BIN2
    WHERE r.SourceFileId = @SourceFileId
)
SELECT
    'RAW_LINEAGE' AS CheckId,
    RawRowCount,
    InvalidSourceFileIds,
    SourceFileSha256Mismatches,
    InvalidSourceWorksheetIds,
    WorksheetNameMismatches,
    WorksheetOrdinalMismatches,
    NullSourceRowHashes,
    InvalidSourceRowHashLengths,
    InvalidSourceIdentifiers,
    InvalidSourceRowNumbers,
    ReferenceDateCatalogMismatches,
    NullSourceColumnCounts,
    InvalidSourceWidths,
    SourceWidthWorksheetMismatches,
    NullSourceColumnPresenceMasks,
    InvalidPresenceMaskLengths,
    CASE WHEN InvalidSourceFileIds = 0
              AND SourceFileSha256Mismatches = 0
              AND InvalidSourceWorksheetIds = 0
              AND WorksheetNameMismatches = 0
              AND WorksheetOrdinalMismatches = 0
              AND NullSourceRowHashes = 0
              AND InvalidSourceRowHashLengths = 0
              AND InvalidSourceIdentifiers = 0
              AND InvalidSourceRowNumbers = 0
              AND ReferenceDateCatalogMismatches = 0
              AND NullSourceColumnCounts = 0
              AND InvalidSourceWidths = 0
              AND SourceWidthWorksheetMismatches = 0
              AND NullSourceColumnPresenceMasks = 0
              AND InvalidPresenceMaskLengths = 0
         THEN 'PASS' ELSE 'FAIL' END AS Status
FROM LineageMeasures;

/* The source ReferenceDate is checked as a date value, not merely for presence. */
;WITH UsageReferenceDateMeasures AS
(
    SELECT
        COUNT_BIG(*) AS RawUsageRows,
        COUNT_BIG(DISTINCT r.ReferenceDate) AS RawReferenceDateValueCount,
        MAX(r.ReferenceDate) AS ActualRawReferenceDate,
        COALESCE(SUM(CASE WHEN r.ReferenceDate IS NULL THEN 1 ELSE 0 END), 0)
            AS RawRowsWithNullReferenceDate,
        COALESCE(SUM(CASE WHEN r.ReferenceDate IS NOT NULL
                               AND r.ReferenceDate <> @ExpectedTerritorialReferenceDate
                          THEN 1 ELSE 0 END), 0)
            AS RawRowsWithOtherReferenceDate
    FROM raw.BbsrRows AS r
    WHERE r.SourceFileId = @SourceFileId
      AND r.WorksheetName = N'Nutzungshinweise'
)
SELECT
    'BBSR_TERRITORIAL_REFERENCE_DATE' AS CheckId,
    @ExpectedTerritorialReferenceDate AS ExpectedTerritorialReferenceDate,
    sw.ReferenceDate AS CatalogReferenceDate,
    u.RawUsageRows,
    u.RawReferenceDateValueCount,
    u.ActualRawReferenceDate,
    u.RawRowsWithNullReferenceDate,
    u.RawRowsWithOtherReferenceDate,
    'Source territorial reference date; distinct from workbook status date.'
        AS DateMeaning,
    CASE WHEN sw.ReferenceDate = @ExpectedTerritorialReferenceDate
              AND u.RawUsageRows = 14
              AND u.RawReferenceDateValueCount = 1
              AND u.ActualRawReferenceDate = @ExpectedTerritorialReferenceDate
              AND u.RawRowsWithNullReferenceDate = 0
              AND u.RawRowsWithOtherReferenceDate = 0
         THEN 'PASS' ELSE 'FAIL' END AS Status
FROM UsageReferenceDateMeasures AS u
LEFT JOIN ctl.SourceWorksheets AS sw
  ON sw.SourceFileId = @SourceFileId
 AND sw.WorksheetName = N'Nutzungshinweise';

/*
   Scan all Metadata rows in the documented one-column Nutzungshinweise sheet.
   No source row number is assumed. The source text evidence is retained in
   the result, including the actual row number and physical column count.
*/
;WITH MetadataEvidence AS
(
    SELECT
        r.SourceRowNumber,
        r.SourceColumnCount,
        r.SourceColumnPresenceMask,
        r.SourceRowSha256,
        r.col_a AS MetadataText
    FROM raw.BbsrRows AS r
    WHERE r.SourceFileId = @SourceFileId
      AND r.WorksheetName = N'Nutzungshinweise'
      AND r.SourceRowKind = 'Metadata'
)
SELECT
    'BBSR_METADATA_EVIDENCE' AS CheckId,
    SourceRowNumber,
    SourceColumnCount,
    CONVERT(varchar(38), SourceColumnPresenceMask, 2)
        AS SourceColumnPresenceMaskHex,
    CONVERT(varchar(64), SourceRowSha256, 2) AS SourceRowSha256Hex,
    MetadataText,
    CASE WHEN MetadataText COLLATE Latin1_General_100_BIN2
                   LIKE @ExpectedTerritorialMetadataPattern COLLATE Latin1_General_100_BIN2
              THEN 'TERRITORIAL_REFERENCE_DATE'
         WHEN MetadataText COLLATE Latin1_General_100_BIN2
                   = @ExpectedWorkbookStatusText COLLATE Latin1_General_100_BIN2
              THEN 'WORKBOOK_STATUS_DATE'
         ELSE 'OTHER_METADATA' END AS EvidenceClass,
    CASE WHEN MetadataText COLLATE Latin1_General_100_BIN2
                   LIKE @ExpectedTerritorialMetadataPattern COLLATE Latin1_General_100_BIN2
              OR MetadataText COLLATE Latin1_General_100_BIN2
                   = @ExpectedWorkbookStatusText COLLATE Latin1_General_100_BIN2
         THEN 'PASS' ELSE 'REVIEW' END AS Status
FROM MetadataEvidence
ORDER BY SourceRowNumber;

;WITH MetadataEvidence AS
(
    SELECT
        r.SourceColumnCount,
        r.SourceColumnPresenceMask,
        r.col_a AS MetadataText
    FROM raw.BbsrRows AS r
    WHERE r.SourceFileId = @SourceFileId
      AND r.WorksheetName = N'Nutzungshinweise'
      AND r.SourceRowKind = 'Metadata'
), MetadataMeasures AS
(
    SELECT
        COUNT_BIG(*) AS MetadataRowCount,
        COUNT(DISTINCT SourceColumnCount) AS MetadataWidthValueCount,
        COALESCE(SUM(CASE WHEN SourceColumnCount IS NULL THEN 1 ELSE 0 END), 0)
            AS NullMetadataSourceColumnCounts,
        COALESCE(SUM(CASE WHEN SourceColumnCount <> 1 THEN 1 ELSE 0 END), 0)
            AS InvalidMetadataSourceWidths,
        COALESCE(SUM(CASE WHEN SourceColumnPresenceMask IS NULL THEN 1 ELSE 0 END), 0)
            AS NullMetadataPresenceMasks,
        COALESCE(SUM(CASE WHEN SourceColumnPresenceMask IS NOT NULL
                               AND (
                                   SourceColumnCount IS NULL
                                   OR SourceColumnCount <> 1
                                   OR DATALENGTH(SourceColumnPresenceMask)
                                      <> ((CONVERT(int, SourceColumnCount) + 7) / 8)
                               )
                          THEN 1 ELSE 0 END), 0)
            AS InvalidMetadataPresenceMaskLengths,
        COALESCE(SUM(CASE WHEN MetadataText COLLATE Latin1_General_100_BIN2
                               LIKE @ExpectedTerritorialMetadataPattern COLLATE Latin1_General_100_BIN2
                          THEN 1 ELSE 0 END), 0)
            AS TerritorialReferenceEvidenceRows,
        COALESCE(SUM(CASE WHEN MetadataText COLLATE Latin1_General_100_BIN2
                               = @ExpectedWorkbookStatusText COLLATE Latin1_General_100_BIN2
                          THEN 1 ELSE 0 END), 0)
            AS WorkbookStatusEvidenceRows
    FROM MetadataEvidence
)
SELECT
    'BBSR_METADATA_DATE_EVIDENCE' AS CheckId,
    @ExpectedTerritorialReferenceDate AS ExpectedTerritorialReferenceDate,
    @ExpectedWorkbookStatusDate AS ExpectedWorkbookStatusDate,
    @ExpectedTerritorialMetadataPattern AS ExpectedTerritorialMetadataPattern,
    @ExpectedWorkbookStatusText AS ExpectedWorkbookStatusText,
    MetadataRowCount,
    CONVERT(bigint, 10) AS ExpectedMetadataRowCount,
    MetadataWidthValueCount,
    NullMetadataSourceColumnCounts,
    InvalidMetadataSourceWidths,
    NullMetadataPresenceMasks,
    InvalidMetadataPresenceMaskLengths,
    TerritorialReferenceEvidenceRows,
    WorkbookStatusEvidenceRows,
    CASE WHEN MetadataRowCount = 10
              AND MetadataWidthValueCount = 1
              AND NullMetadataSourceColumnCounts = 0
              AND InvalidMetadataSourceWidths = 0
              AND NullMetadataPresenceMasks = 0
              AND InvalidMetadataPresenceMaskLengths = 0
              AND TerritorialReferenceEvidenceRows = 1
              AND WorkbookStatusEvidenceRows = 1
         THEN 'PASS' ELSE 'FAIL' END AS Status
FROM MetadataMeasures;

/*
   Worksheet-specific date rules:
   - Nutzungshinweise: every retained row carries the exact source date.
   - The five tabular worksheets: ReferenceDate is expected to remain NULL,
     including their Metadata rows; no date is inferred or filled.
   - Unsupported structural row kinds remain REVIEW unless their date value
     violates the applicable worksheet rule, which is a FAIL.
*/
;WITH ExpectedWorksheetNames AS
(
    SELECT * FROM (VALUES
        (N'Nutzungshinweise'),
        (N'Administrativ'),
        (N'Gemeindereferenz (inkl. Kreise)'),
        (N'Kreisreferenz'),
        (N'Metropolregionen'),
        (N'Grenzregionen')
    ) AS v(WorksheetName)
), WorksheetRowKindMeasures AS
(
    SELECT
        r.WorksheetName,
        r.SourceRowKind,
        COUNT_BIG(*) AS WorksheetRowCount,
        SUM(CASE WHEN r.ReferenceDate IS NOT NULL THEN 1 ELSE 0 END)
            AS RowsWithReferenceDate,
        SUM(CASE WHEN (
                         r.WorksheetName = N'Nutzungshinweise'
                         AND r.ReferenceDate = @ExpectedTerritorialReferenceDate
                     ) OR (
                         r.WorksheetName <> N'Nutzungshinweise'
                         AND r.ReferenceDate IS NULL
                     ) THEN 1 ELSE 0 END) AS RowsWithExpectedReferenceDate,
        SUM(CASE WHEN (
                         r.WorksheetName = N'Nutzungshinweise'
                         AND (r.ReferenceDate IS NULL
                              OR r.ReferenceDate <> @ExpectedTerritorialReferenceDate)
                     ) OR (
                         r.WorksheetName <> N'Nutzungshinweise'
                         AND r.ReferenceDate IS NOT NULL
                     ) THEN 1 ELSE 0 END) AS RowsWithUnexpectedReferenceDate
    FROM raw.BbsrRows AS r
    WHERE r.SourceFileId = @SourceFileId
    GROUP BY r.WorksheetName, r.SourceRowKind
)
SELECT
    m.WorksheetName,
    m.SourceRowKind,
    m.WorksheetRowCount,
    m.RowsWithReferenceDate,
    m.RowsWithExpectedReferenceDate,
    m.RowsWithUnexpectedReferenceDate,
    CASE WHEN e.WorksheetName IS NULL THEN 'REVIEW'
         WHEN m.WorksheetName = N'Nutzungshinweise'
              AND m.SourceRowKind IN ('Metadata', 'Blank')
              AND m.RowsWithUnexpectedReferenceDate = 0
              AND m.RowsWithExpectedReferenceDate = m.WorksheetRowCount
              THEN 'PASS'
         WHEN m.WorksheetName <> N'Nutzungshinweise'
              AND m.SourceRowKind IN ('Data', 'Header', 'Metadata', 'Blank')
              AND m.RowsWithUnexpectedReferenceDate = 0
              AND m.RowsWithExpectedReferenceDate = m.WorksheetRowCount
              THEN 'PASS'
         WHEN m.SourceRowKind IN ('Footnote', 'Subtotal', 'Unknown')
              AND m.RowsWithUnexpectedReferenceDate = 0
              THEN 'REVIEW'
         ELSE 'FAIL' END AS Status
FROM WorksheetRowKindMeasures AS m
LEFT JOIN ExpectedWorksheetNames AS e
  ON e.WorksheetName COLLATE Latin1_General_100_BIN2
     = m.WorksheetName COLLATE Latin1_General_100_BIN2
ORDER BY m.WorksheetName, m.SourceRowKind;
