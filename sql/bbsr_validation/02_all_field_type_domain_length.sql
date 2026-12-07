/*
    BBSR final validation 2: all-field type, domain, and length profiling

    READ-ONLY SSMS SCRIPT
    ----------------------
    The positional map is the approved mapping in docs/bbsr-field-mapping.md.
    This script profiles every retained positional field in every tabular
    worksheet. It deliberately reports domains for review; it does not invent
    or approve a source domain.

    PASS for the safety profile means the expected Data-row coverage is
    present, the observed Unicode length fits the conservative candidate
    contract, and the two candidate numeric fields have no parse failure.
    DomainStatus remains PENDING_REVIEW until each field's domain is approved.

    CSV evidence: export the profile result set and the complete distinct-value
    result set. Do not export only the first page of domain values.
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
        'ALL_FIELD_SOURCE_VERSION' AS CheckId,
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
    'ALL_FIELD_SOURCE_VERSION' AS CheckId,
    @MatchingSourceVersionCount AS MatchingSourceVersionCount,
    @SourceFileId AS SelectedSourceFileId,
    @ExpectedSha256Hex AS ExpectedSha256Hex,
    'PASS' AS Status;

/* Build a read-only positional unpivot from the physical RAW columns. The
   source position is derived from col_a..col_et order, not from a guessed
   business key. Narrow worksheets are limited by SourceColumnCount. */
DECLARE @PositionValues nvarchar(max);

;WITH PositionColumns AS
(
    SELECT c.name,
           ROW_NUMBER() OVER (ORDER BY c.column_id) AS SourcePosition
    FROM sys.columns AS c
    WHERE c.object_id = OBJECT_ID(N'raw.BbsrRows', N'U')
      AND c.name LIKE N'col[_]%'
)
SELECT @PositionValues = STRING_AGG
(
    CONVERT(nvarchar(max),
        CONCAT(N'(', SourcePosition, N',N''', name, N''',r.', QUOTENAME(name),
               N',CASE WHEN (CONVERT(int,SUBSTRING(r.SourceColumnPresenceMask,',
               CONVERT(varchar(10), ((SourcePosition - 1) / 8) + 1),
               N',1)) & ',
               CONVERT(varchar(10), CONVERT(int, POWER(2, ((SourcePosition - 1) % 8)))),
               N') <> 0 THEN 1 ELSE 0 END)')),
    N','
) WITHIN GROUP (ORDER BY SourcePosition)
FROM PositionColumns;

IF @PositionValues IS NULL
BEGIN
    SELECT
        'ALL_FIELD_PHYSICAL_COLUMNS' AS CheckId,
        CONVERT(bigint, 0) AS PositionalColumnCount,
        'FAIL' AS Status;
    RETURN;
END;

DECLARE @ProfileSql nvarchar(max) = N'
;WITH FieldRows AS
(
    SELECT r.WorksheetName,
           r.SourceColumnCount,
           r.SourceRowNumber,
           v.SourcePosition,
           v.RawColumn,
           v.RawText,
           v.PresenceBit
    FROM raw.BbsrRows AS r
    CROSS APPLY (VALUES ' + @PositionValues + N')
        AS v(SourcePosition, RawColumn, RawText, PresenceBit)
    WHERE r.SourceFileId = @SourceFileId
      AND r.SourceRowKind = ''Data''
      AND v.SourcePosition <= r.SourceColumnCount
), Classified AS
(
    SELECT f.*,
           CASE
               WHEN (f.WorksheetName IN
                         (N''Administrativ'', N''Gemeindereferenz (inkl. Kreise)'')
                     AND f.SourcePosition = 5)
                 OR (f.WorksheetName = N''Kreisreferenz''
                     AND f.SourcePosition = 3)
                   THEN N''bev25''
               WHEN (f.WorksheetName IN
                         (N''Administrativ'', N''Gemeindereferenz (inkl. Kreise)'')
                     AND f.SourcePosition = 6)
                 OR (f.WorksheetName = N''Kreisreferenz''
                     AND f.SourcePosition = 4)
                   THEN N''fl25''
               ELSE N''other''
           END AS FieldRole
    FROM FieldRows AS f
), Profile AS
(
    SELECT
        c.WorksheetName,
        c.SourcePosition,
        c.RawColumn,
        c.FieldRole,
        COUNT_BIG(*) AS DataRowCount,
        SUM(CASE WHEN c.RawText IS NULL THEN 1 ELSE 0 END) AS NullCount,
        SUM(CASE WHEN c.RawText = N'''' THEN 1 ELSE 0 END) AS ExplicitBlankCount,
        SUM(CASE WHEN c.RawText IS NOT NULL
                   AND LTRIM(RTRIM(c.RawText)) = N'''' THEN 1 ELSE 0 END)
            AS WhitespaceOnlyCount,
        SUM(CASE WHEN (c.PresenceBit = 1 AND c.RawText IS NULL)
                       OR (c.PresenceBit = 0 AND c.RawText IS NOT NULL)
                 THEN 1 ELSE 0 END) AS PresenceMismatchCount,
        COUNT(DISTINCT CONVERT(nvarchar(4000), c.RawText)) AS DistinctValueCount,
        MAX(CASE WHEN c.RawText IS NULL THEN 0 ELSE LEN(c.RawText) END)
            AS MaxUnicodeLength,
        MAX(CASE WHEN c.RawText IS NULL THEN 0 ELSE DATALENGTH(c.RawText) / 2 END)
            AS MaxUnicodeCodeUnitLength,
        SUM(CASE WHEN c.FieldRole IN (N''bev25'', N''fl25'')
                   AND c.RawText IS NOT NULL
                   AND LTRIM(RTRIM(c.RawText)) <> N''''
                   AND ((c.FieldRole = N''bev25''
                         AND TRY_CONVERT(bigint, c.RawText) IS NULL)
                     OR (c.FieldRole = N''fl25''
                         AND TRY_CONVERT(decimal(21,17), c.RawText) IS NULL))
                 THEN 1 ELSE 0 END) AS CandidateNumericParseFailures
    FROM Classified AS c
    GROUP BY c.WorksheetName, c.SourcePosition, c.RawColumn, c.FieldRole
)
SELECT
    p.WorksheetName,
    p.SourcePosition,
    p.RawColumn,
    p.FieldRole,
    p.DataRowCount,
    CASE p.WorksheetName
        WHEN N''Administrativ'' THEN CONVERT(bigint, 10949)
        WHEN N''Gemeindereferenz (inkl. Kreise)'' THEN CONVERT(bigint, 10949)
        WHEN N''Kreisreferenz'' THEN CONVERT(bigint, 400)
        WHEN N''Metropolregionen'' THEN CONVERT(bigint, 448)
        WHEN N''Grenzregionen'' THEN CONVERT(bigint, 408)
    END AS ExpectedDataRowCount,
    p.NullCount,
    p.ExplicitBlankCount,
    p.WhitespaceOnlyCount,
    p.PresenceMismatchCount,
    p.DistinctValueCount,
    p.MaxUnicodeLength,
    p.MaxUnicodeCodeUnitLength,
    CASE p.FieldRole
        WHEN N''bev25'' THEN N''bigint''
        WHEN N''fl25'' THEN N''decimal(21,17)''
        ELSE N''nvarchar(2000)''
    END AS CandidateType,
    CASE p.FieldRole WHEN N''bev25'' THEN NULL WHEN N''fl25'' THEN NULL ELSE 2000 END
        AS CandidateMaxUnicodeLength,
    p.CandidateNumericParseFailures,
    CASE WHEN p.DataRowCount =
                  CASE p.WorksheetName
                      WHEN N''Administrativ'' THEN 10949
                      WHEN N''Gemeindereferenz (inkl. Kreise)'' THEN 10949
                      WHEN N''Kreisreferenz'' THEN 400
                      WHEN N''Metropolregionen'' THEN 448
                      WHEN N''Grenzregionen'' THEN 408
                  END
              AND (p.FieldRole IN (N''bev25'', N''fl25'')
                   AND p.CandidateNumericParseFailures = 0
                   OR p.FieldRole = N''other'')
              AND p.PresenceMismatchCount = 0
              AND (p.FieldRole IN (N''bev25'', N''fl25'')
                   OR p.MaxUnicodeCodeUnitLength <= 2000)
         THEN ''PASS'' ELSE ''FAIL'' END AS SafetyStatus,
    ''PENDING_REVIEW'' AS DomainStatus,
    N''docs/bbsr-field-mapping.md: worksheet + source position''
        AS MappingEvidence
FROM Profile AS p
ORDER BY p.WorksheetName, p.SourcePosition;

/* Domain evidence. This is intentionally a complete result set. A code or
   text value is not declared valid merely because it occurs in the source. */
;WITH FieldRows AS
(
    SELECT r.WorksheetName,
           r.SourceColumnCount,
           r.SourceRowNumber,
           v.SourcePosition,
           v.RawColumn,
           v.RawText,
           v.PresenceBit
    FROM raw.BbsrRows AS r
    CROSS APPLY (VALUES ' + @PositionValues + N')
        AS v(SourcePosition, RawColumn, RawText, PresenceBit)
    WHERE r.SourceFileId = @SourceFileId
      AND r.SourceRowKind = ''Data''
      AND v.SourcePosition <= r.SourceColumnCount
), Classified AS
(
    SELECT f.*,
           CASE
               WHEN (f.WorksheetName IN
                         (N''Administrativ'', N''Gemeindereferenz (inkl. Kreise)'')
                     AND f.SourcePosition = 5)
                 OR (f.WorksheetName = N''Kreisreferenz''
                     AND f.SourcePosition = 3)
                   THEN N''bev25''
               WHEN (f.WorksheetName IN
                         (N''Administrativ'', N''Gemeindereferenz (inkl. Kreise)'')
                     AND f.SourcePosition = 6)
                 OR (f.WorksheetName = N''Kreisreferenz''
                     AND f.SourcePosition = 4)
                   THEN N''fl25''
               ELSE N''other''
           END AS FieldRole
    FROM FieldRows AS f
)
SELECT
    c.WorksheetName,
    c.SourcePosition,
    c.RawColumn,
    c.FieldRole,
    CONVERT(nvarchar(4000), c.RawText) AS RawText,
    COUNT_BIG(*) AS ValueCount
FROM Classified AS c
GROUP BY c.WorksheetName, c.SourcePosition, c.RawColumn, c.FieldRole,
         CONVERT(nvarchar(4000), c.RawText)
ORDER BY c.WorksheetName, c.SourcePosition,
         CONVERT(nvarchar(4000), c.RawText);
';

EXEC sys.sp_executesql @ProfileSql, N'@SourceFileId bigint', @SourceFileId;
