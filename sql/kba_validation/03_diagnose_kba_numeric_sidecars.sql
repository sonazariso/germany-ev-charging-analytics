/*
    KBA numeric-sidecar diagnostic

    Purpose:
      Reproduce the numeric eligibility, conversion, target DECIMAL(38,17)
      sidecar, and exact Msg 51220 predicate from
      sql/migrations/20261201_02_create_kba_typed_model.sql.

    Safety:
      READ ONLY. This batch reads only ctl.SourceFiles,
      ctl.SourceWorksheets, and raw.KbaRows after validating their existence.
      It does not read the dbo target tables, create objects, or execute the
      migration. Table-value constructors and CTEs are statement-local only.

    Result:
      One result set contains a complete mismatch total, grouped mismatch
      counts, and at most @DetailLimit individual records. The total is not
      sampled. The ResultKind column distinguishes summary rows from details.
      Historical51220Predicate deliberately reproduces the failed predicate
      before the ordinal-correlation correction; ComparedFieldOrdinal shows
      the unrelated RAW field that could have triggered the rollback.

    Approved source contract copied from the migration:
      SourceFileId 2 = 2026-01, 3 = 2026-04, 4 = 2026-07.
      Semantic worksheet boundaries are the migration's exact boundaries.
      No text normalization is applied. OriginalText is the RAW value.
*/

USE [GermanyEVCharging];
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_WARNINGS ON;

DECLARE @DetailLimit int = 2000;

IF DB_NAME() <> N'GermanyEVCharging'
    THROW 51230, N'KBA numeric diagnostic must run in GermanyEVCharging.', 1;

IF UPPER(CONVERT(nvarchar(128), SERVERPROPERTY(N'ServerName'))) <> N'WS2025\SQLEXPRESS'
    THROW 51231, N'KBA numeric diagnostic must run on WS2025\SQLEXPRESS.', 1;

IF OBJECT_ID(N'ctl.SourceFiles', N'U') IS NULL
    OR OBJECT_ID(N'ctl.SourceWorksheets', N'U') IS NULL
    OR OBJECT_ID(N'raw.KbaRows', N'U') IS NULL
    THROW 51232, N'Required KBA ctl/raw schema object is missing.', 1;

IF COL_LENGTH(N'ctl.SourceFiles', N'SourceFileId') IS NULL
    OR COL_LENGTH(N'ctl.SourceFiles', N'SourceSystemCode') IS NULL
    OR COL_LENGTH(N'ctl.SourceFiles', N'SourceFileName') IS NULL
    OR COL_LENGTH(N'ctl.SourceWorksheets', N'SourceFileId') IS NULL
    OR COL_LENGTH(N'ctl.SourceWorksheets', N'SourceWorksheetId') IS NULL
    OR COL_LENGTH(N'ctl.SourceWorksheets', N'WorksheetName') IS NULL
    OR COL_LENGTH(N'ctl.SourceWorksheets', N'WorksheetOrdinal') IS NULL
    OR COL_LENGTH(N'raw.KbaRows', N'SourceFileId') IS NULL
    OR COL_LENGTH(N'raw.KbaRows', N'SourceWorksheetId') IS NULL
    OR COL_LENGTH(N'raw.KbaRows', N'WorksheetName') IS NULL
    OR COL_LENGTH(N'raw.KbaRows', N'SourceRowNumber') IS NULL
    OR COL_LENGTH(N'raw.KbaRows', N'SourceRowKind') IS NULL
    OR COL_LENGTH(N'raw.KbaRows', N'SourceColumnPresenceMask') IS NULL
    OR COL_LENGTH(N'raw.KbaRows', N'col_a') IS NULL
    OR COL_LENGTH(N'raw.KbaRows', N'col_b') IS NULL
    OR COL_LENGTH(N'raw.KbaRows', N'col_c') IS NULL
    OR COL_LENGTH(N'raw.KbaRows', N'col_d') IS NULL
    OR COL_LENGTH(N'raw.KbaRows', N'col_e') IS NULL
    OR COL_LENGTH(N'raw.KbaRows', N'col_f') IS NULL
    OR COL_LENGTH(N'raw.KbaRows', N'col_g') IS NULL
    OR COL_LENGTH(N'raw.KbaRows', N'col_h') IS NULL
    OR COL_LENGTH(N'raw.KbaRows', N'col_i') IS NULL
    OR COL_LENGTH(N'raw.KbaRows', N'col_j') IS NULL
    OR COL_LENGTH(N'raw.KbaRows', N'col_k') IS NULL
    OR COL_LENGTH(N'raw.KbaRows', N'col_l') IS NULL
    OR COL_LENGTH(N'raw.KbaRows', N'col_m') IS NULL
    OR COL_LENGTH(N'raw.KbaRows', N'col_n') IS NULL
    OR COL_LENGTH(N'raw.KbaRows', N'col_o') IS NULL
    THROW 51233, N'Required KBA ctl/raw column is missing.', 1;

;WITH ExpectedSources AS
(
    SELECT v.SourceFileId, v.ExpectedSourceFileName, v.ExpectedSourceVersionCode
    FROM (VALUES
        (CONVERT(bigint,2), N'fz27_202601.xlsx', '2026-01'),
        (CONVERT(bigint,3), N'fz27_202604.xlsx', '2026-04'),
        (CONVERT(bigint,4), N'fz27_202607.xlsx', '2026-07')
    ) AS v(SourceFileId, ExpectedSourceFileName, ExpectedSourceVersionCode)
), ExpectedWorksheets AS
(
    SELECT v.SourceFileId, v.WorksheetOrdinal, v.ExpectedWorksheetName,
           v.SemanticStartRow, v.SemanticLastRow
    FROM (VALUES
        (CONVERT(bigint,2),CONVERT(smallint,1),N'Deckblatt',NULL,NULL),
        (2,2,N'Impressum',NULL,NULL),
        (2,3,N'Inhaltsverzeichnis',NULL,NULL),
        (2,4,N'FZ 27.1',9,26),
        (2,5,N'FZ 27.2',9,152),
        (2,6,N'FZ 27.3',9,206),
        (2,7,N'FZ 27.4',9,152),
        (2,8,N'FZ 27.5',9,62),
        (2,9,N'FZ 27.6',9,98),
        (2,10,N'FZ 27.7',9,72),
        (2,11,N'FZ 27.8',13,20),
        (2,12,N'FZ 27.9',13,43),
        (2,13,N'FZ 27.10',13,42),
        (2,14,N'FZ 27.11',13,98),
        (2,15,N'FZ 27.12',12,85),
        (2,16,N'FZ 27.13',NULL,NULL),
        (2,17,N'FZ 27.14',10,92),
        (2,18,N'FZ 27.15',13,430),
        (2,19,N'FZ 27.16',12,8208),
        (2,20,N'FZ 27.17',12,10756),

        (3,1,N'Deckblatt',NULL,NULL),
        (3,2,N'Impressum',NULL,NULL),
        (3,3,N'Inhaltsverzeichnis',NULL,NULL),
        (3,4,N'FZ 27.1',9,26),
        (3,5,N'FZ 27.2',9,152),
        (3,6,N'FZ 27.3',9,206),
        (3,7,N'FZ 27.4',9,152),
        (3,8,N'FZ 27.5',9,62),
        (3,9,N'FZ 27.6',9,98),
        (3,10,N'FZ 27.7',9,72),
        (3,11,N'FZ 27.8',13,28),
        (3,12,N'FZ 27.9',13,44),
        (3,13,N'FZ 27.10',13,42),
        (3,14,N'FZ 27.11',13,99),
        (3,15,N'FZ 27.12',12,87),
        (3,16,N'FZ 27.13',NULL,NULL),
        (3,17,N'FZ 27.14',10,93),
        (3,18,N'FZ 27.15',13,430),
        (3,19,N'FZ 27.16',12,8208),
        (3,20,N'FZ 27.17',12,10756),

        (4,1,N'Deckblatt',NULL,NULL),
        (4,2,N'Impressum',NULL,NULL),
        (4,3,N'Inhaltsverzeichnis',NULL,NULL),
        (4,4,N'FZ 27.1',9,26),
        (4,5,N'FZ 27.2',9,152),
        (4,6,N'FZ 27.3',9,206),
        (4,7,N'FZ 27.4',9,152),
        (4,8,N'FZ 27.5',9,62),
        (4,9,N'FZ 27.6',9,98),
        (4,10,N'FZ 27.7',9,72),
        (4,11,N'FZ 27.8',13,36),
        (4,12,N'FZ 27.9',13,45),
        (4,13,N'FZ 27.10',13,42),
        (4,14,N'FZ 27.11',13,101),
        (4,15,N'FZ 27.12',12,90),
        (4,16,N'FZ 27.13',NULL,NULL),
        (4,17,N'FZ 27.14',10,93),
        (4,18,N'FZ 27.15',13,430),
        (4,19,N'FZ 27.16',12,8209),
        (4,20,N'FZ 27.17',12,10756)
    ) AS v(SourceFileId, WorksheetOrdinal, ExpectedWorksheetName, SemanticStartRow, SemanticLastRow)
), RawCells AS
(
    SELECT
        r.SourceFileId,
        r.SourceWorksheetId,
        r.WorksheetName,
        sw.WorksheetName AS ControlWorksheetName,
        ew.ExpectedWorksheetName,
        es.ExpectedSourceFileName,
        sf.SourceFileName AS ActualSourceFileName,
        es.ExpectedSourceVersionCode AS SourceVersionCode,
        r.SourceRowNumber,
        r.SourceRowKind,
        v.FieldOrdinal,
        v.FieldName,
        v.OriginalText,
        v.SourceColumnPresent,
        CASE WHEN r.WorksheetName COLLATE Latin1_General_100_BIN2 = sw.WorksheetName COLLATE Latin1_General_100_BIN2
                  AND sw.WorksheetName COLLATE Latin1_General_100_BIN2 = ew.ExpectedWorksheetName COLLATE Latin1_General_100_BIN2
             THEN CONVERT(bit,0) ELSE CONVERT(bit,1) END AS WorksheetMappingMismatch,
        CASE WHEN sf.SourceSystemCode = 'KBA'
                  AND sf.SourceFileName COLLATE Latin1_General_100_BIN2 = es.ExpectedSourceFileName COLLATE Latin1_General_100_BIN2
             THEN CONVERT(bit,0) ELSE CONVERT(bit,1) END AS SourceVersionMappingMismatch,
        CASE WHEN (v.SourceColumnPresent = 1 AND v.OriginalText IS NULL)
                  OR (v.SourceColumnPresent = 0 AND v.OriginalText IS NOT NULL)
             THEN CONVERT(bit,1) ELSE CONVERT(bit,0) END AS PresenceMismatch,
        CONVERT(nvarchar(39), v.OriginalText) AS TargetStoredText,
        ew.SemanticStartRow,
        ew.SemanticLastRow
    FROM raw.KbaRows AS r
    INNER JOIN ctl.SourceFiles AS sf
      ON sf.SourceFileId = r.SourceFileId
    INNER JOIN ctl.SourceWorksheets AS sw
      ON sw.SourceFileId = r.SourceFileId
     AND sw.SourceWorksheetId = r.SourceWorksheetId
    INNER JOIN ExpectedSources AS es
      ON es.SourceFileId = r.SourceFileId
    INNER JOIN ExpectedWorksheets AS ew
      ON ew.SourceFileId = sw.SourceFileId
     AND ew.WorksheetOrdinal = sw.WorksheetOrdinal
    CROSS APPLY
    (
        VALUES
          (CONVERT(tinyint,1), 'col_a', r.col_a, CONVERT(bit, CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,1,1)) & 1) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,2), 'col_b', r.col_b, CONVERT(bit, CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,1,1)) & 2) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,3), 'col_c', r.col_c, CONVERT(bit, CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,1,1)) & 4) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,4), 'col_d', r.col_d, CONVERT(bit, CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,1,1)) & 8) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,5), 'col_e', r.col_e, CONVERT(bit, CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,1,1)) & 16) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,6), 'col_f', r.col_f, CONVERT(bit, CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,1,1)) & 32) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,7), 'col_g', r.col_g, CONVERT(bit, CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,1,1)) & 64) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,8), 'col_h', r.col_h, CONVERT(bit, CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,1,1)) & 128) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,9), 'col_i', r.col_i, CONVERT(bit, CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,2,1)) & 1) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,10), 'col_j', r.col_j, CONVERT(bit, CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,2,1)) & 2) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,11), 'col_k', r.col_k, CONVERT(bit, CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,2,1)) & 4) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,12), 'col_l', r.col_l, CONVERT(bit, CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,2,1)) & 8) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,13), 'col_m', r.col_m, CONVERT(bit, CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,2,1)) & 16) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,14), 'col_n', r.col_n, CONVERT(bit, CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,2,1)) & 32) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,15), 'col_o', r.col_o, CONVERT(bit, CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,2,1)) & 64) <> 0 THEN 1 ELSE 0 END))
    ) AS v(FieldOrdinal, FieldName, OriginalText, SourceColumnPresent)
    WHERE ew.SemanticStartRow IS NOT NULL
      AND r.SourceRowNumber BETWEEN ew.SemanticStartRow AND ew.SemanticLastRow
      AND r.SourceRowKind IN ('Data','Subtotal')
      AND (r.col_a IS NOT NULL OR r.col_b IS NOT NULL OR r.col_c IS NOT NULL OR r.col_d IS NOT NULL
        OR r.col_e IS NOT NULL OR r.col_f IS NOT NULL OR r.col_g IS NOT NULL OR r.col_h IS NOT NULL
        OR r.col_i IS NOT NULL OR r.col_j IS NOT NULL OR r.col_k IS NOT NULL OR r.col_l IS NOT NULL
        OR r.col_m IS NOT NULL OR r.col_n IS NOT NULL OR r.col_o IS NOT NULL)
), Lexical AS
(
    SELECT c.*,
           CASE WHEN c.OriginalText IS NOT NULL
                  AND c.OriginalText <> N''
                  AND CONVERT(varbinary(max), c.OriginalText) NOT IN
                      (CONVERT(varbinary(max), N'-'), CONVERT(varbinary(max), NCHAR(0x2013)),
                       CONVERT(varbinary(max), NCHAR(0x2014)), CONVERT(varbinary(max), N'...'))
                  AND c.OriginalText NOT LIKE N'%,%'
                  AND c.OriginalText NOT LIKE N'%[^0-9.+-]%'
                  AND c.OriginalText NOT LIKE N'%[0-9][+-]%'
                  AND c.OriginalText NOT LIKE N'%[.][+-]%'
                  AND c.OriginalText NOT LIKE N'%[+-][+-]%'
                  AND c.OriginalText NOT LIKE N'%[.][.]%'
                  AND c.OriginalText NOT LIKE N'%.'
                  AND c.OriginalText NOT LIKE N'.%'
                  AND TRY_CONVERT(decimal(38,17), c.OriginalText) IS NOT NULL
                THEN CONVERT(bit,1) ELSE CONVERT(bit,0) END AS IsExpectedNumeric
    FROM RawCells AS c
), Classified AS
(
    SELECT l.*,
           CASE WHEN l.IsExpectedNumeric = 1 THEN 'NumericExact' ELSE 'NotNumeric' END AS ExpectedNumericEligibility,
           CASE
             WHEN l.OriginalText IS NULL THEN 'NULL'
             WHEN l.OriginalText = N'' THEN 'EmptyString'
             WHEN CONVERT(varbinary(max), l.OriginalText) IN
                  (CONVERT(varbinary(max), N'-'), CONVERT(varbinary(max), NCHAR(0x2013)),
                   CONVERT(varbinary(max), NCHAR(0x2014)), CONVERT(varbinary(max), N'...')) THEN 'Suppressed'
             WHEN l.OriginalText LIKE N'%,%' AND l.OriginalText NOT LIKE N'%[^0-9,+-]%' THEN 'UnverifiedLocaleNumeric'
             WHEN l.OriginalText NOT LIKE N'%[^0-9.+-]%'
              AND l.OriginalText NOT LIKE N'%[0-9][+-]%'
              AND l.OriginalText NOT LIKE N'%[.][+-]%'
              AND l.OriginalText NOT LIKE N'%[+-][+-]%'
              AND l.OriginalText NOT LIKE N'%[.][.]%'
              AND l.OriginalText NOT LIKE N'%.'
              AND l.OriginalText NOT LIKE N'.%'
              AND TRY_CONVERT(decimal(38,17), l.OriginalText) IS NOT NULL THEN 'NumericExact'
             WHEN l.OriginalText NOT LIKE N'%[^0-9.+-]%' THEN 'InvalidNumeric'
             ELSE 'Text'
           END AS ActualNumericEligibility,
           TRY_CONVERT(decimal(38,17), l.OriginalText) AS ParsedNumericValue
    FROM Lexical AS l
), Pipeline AS
(
    SELECT c.*,
           CASE WHEN c.ActualNumericEligibility = 'NumericExact'
                THEN c.ParsedNumericValue ELSE NULL END AS NumericValueFromInsert,
           CONVERT(varchar(max), CONVERT(varbinary(max), c.OriginalText), 2) AS OriginalTextHex,
           CASE WHEN CHARINDEX(N'.', c.TargetStoredText) > 0
                THEN SUBSTRING(c.TargetStoredText, CHARINDEX(N'.', c.TargetStoredText) + 1, 4000)
                ELSE N'' END AS FractionPart,
           CASE WHEN CHARINDEX(N'.', c.TargetStoredText) > 0
                THEN LEFT(c.TargetStoredText, CHARINDEX(N'.', c.TargetStoredText) - 1)
                ELSE c.TargetStoredText END AS IntegerPart
    FROM Classified AS c
), Correlated AS
(
    SELECT p.*,
           h.ComparedFieldOrdinal AS HistoricalComparedFieldOrdinal,
           h.ComparedFieldName AS HistoricalComparedFieldName,
           h.ComparedText AS HistoricalComparedText,
           CASE WHEN h.ComparedFieldOrdinal IS NULL THEN CONVERT(bit,0) ELSE CONVERT(bit,1) END AS Historical51220Predicate
    FROM Pipeline AS p
    OUTER APPLY
    (
        SELECT TOP (1)
               q.FieldOrdinal AS ComparedFieldOrdinal,
               q.FieldName AS ComparedFieldName,
               q.OriginalText AS ComparedText
        FROM Pipeline AS q
        WHERE q.SourceFileId = p.SourceFileId
          AND q.SourceWorksheetId = p.SourceWorksheetId
          AND q.SourceRowNumber = p.SourceRowNumber
          AND p.ActualNumericEligibility = 'NumericExact'
          AND (q.OriginalText IS NULL
               OR q.ParsedNumericValue IS NULL
               OR p.NumericValueFromInsert <> q.ParsedNumericValue)
        ORDER BY CASE WHEN q.FieldOrdinal <> p.FieldOrdinal THEN 0 ELSE 1 END,
                 q.FieldOrdinal
    ) AS h
), Violations AS
(
    SELECT p.SourceFileId, p.SourceWorksheetId, p.WorksheetName,
           p.SourceVersionCode, p.SourceRowNumber, p.FieldOrdinal,
           p.FieldName, p.SourceRowKind, p.OriginalText,
           DATALENGTH(p.OriginalText) AS OriginalTextUtf16Bytes,
           p.OriginalTextHex, p.HistoricalComparedFieldOrdinal,
           p.HistoricalComparedFieldName, p.HistoricalComparedText,
           p.ExpectedNumericEligibility,
           p.ActualNumericEligibility, p.ParsedNumericValue,
           CONVERT(decimal(38,17), p.NumericValueFromInsert) AS NumericValueFromInsert,
           CONVERT(nvarchar(20), N'DECIMAL(38,17)') AS TargetDecimalType,
           CONVERT(tinyint,38) AS RelevantPrecision,
           CONVERT(tinyint,17) AS RelevantScale,
           v.ViolationType, v.Explanation
    FROM Correlated AS p
    CROSS APPLY
    (
        VALUES
        (
            CONVERT(varchar(80),'EligibilityMismatch'),
            CASE WHEN (p.ExpectedNumericEligibility = 'NumericExact' AND p.ActualNumericEligibility <> 'NumericExact')
                       OR (p.ExpectedNumericEligibility <> 'NumericExact' AND p.ActualNumericEligibility = 'NumericExact')
                 THEN CONVERT(bit,1) ELSE CONVERT(bit,0) END,
            CONVERT(nvarchar(4000), N'Expected numeric eligibility and the migration classifier differ.')
        ),
        (
            CONVERT(varchar(80),'51220_ExactPredicate'),
            p.Historical51220Predicate,
            CONVERT(nvarchar(4000), N'Exact reproduction of the failed migration 51220 predicate before correction: f.SourceValueDisposition = NumericExact, but v was not correlated to f.SourceColumnOrdinal.')
        ),
        (
            CONVERT(varchar(80),'51220_UncorrelatedFieldJoin'),
            CASE WHEN p.Historical51220Predicate = 1
                       AND p.HistoricalComparedFieldOrdinal <> p.FieldOrdinal
                 THEN CONVERT(bit,1) ELSE CONVERT(bit,0) END,
            CONVERT(nvarchar(4000), N'The historical 51220 predicate compared this numeric field with an unrelated RAW field because f.SourceColumnOrdinal = v.SourceColumnOrdinal was missing.')
        ),
        (
            CONVERT(varchar(80),'51220_NumericSidecarUnexpectedlyNULL'),
            CASE WHEN p.ActualNumericEligibility = 'NumericExact'
                       AND p.NumericValueFromInsert IS NULL
                 THEN CONVERT(bit,1) ELSE CONVERT(bit,0) END,
            CONVERT(nvarchar(4000), N'The migration labels the RAW text NumericExact but its inserted DECIMAL(38,17) sidecar is NULL; this is the first 51220 OR term.')
        ),
        (
            CONVERT(varchar(80),'51220_InvalidConversion'),
            CASE WHEN p.ActualNumericEligibility = 'NumericExact'
                       AND p.OriginalText IS NOT NULL
                       AND p.ParsedNumericValue IS NULL
                 THEN CONVERT(bit,1) ELSE CONVERT(bit,0) END,
            CONVERT(nvarchar(4000), N'TRY_CONVERT(decimal(38,17), OriginalText) is NULL for a value classified NumericExact; this is the second 51220 OR term.')
        ),
        (
            CONVERT(varchar(80),'51220_NumericValueMismatch'),
            CASE WHEN p.ActualNumericEligibility = 'NumericExact'
                       AND p.ParsedNumericValue IS NOT NULL
                       AND p.NumericValueFromInsert <> p.ParsedNumericValue
                 THEN CONVERT(bit,1) ELSE CONVERT(bit,0) END,
            CONVERT(nvarchar(4000), N'The inserted sidecar differs from the same TRY_CONVERT expression re-evaluated by 51220; this is the third 51220 OR term.')
        ),
        (
            CONVERT(varchar(80),'51221_LocaleSeparator'),
            CASE WHEN p.ActualNumericEligibility = 'UnverifiedLocaleNumeric' THEN CONVERT(bit,1) ELSE CONVERT(bit,0) END,
            CASE WHEN p.OriginalText LIKE N'%,%.%'
                 THEN CONVERT(nvarchar(4000), N'Comma and dot are both present; decimal/thousands meaning is not verified by the migration.')
                 ELSE CONVERT(nvarchar(4000), N'Comma is present; decimal or thousands-separator meaning is not verified by the migration.') END
        ),
        (
            CONVERT(varchar(80),'51225_PrecisionOrScaleExceeded'),
            CASE WHEN p.ActualNumericEligibility = 'NumericExact'
                       AND (LEN(p.FractionPart) > 17
                            OR CASE WHEN p.IntegerPart NOT LIKE N'%[1-9]%'
                                    THEN 0
                                    ELSE LEN(p.IntegerPart) - PATINDEX(N'%[1-9]%', p.IntegerPart) + 1
                               END > 21)
                 THEN CONVERT(bit,1) ELSE CONVERT(bit,0) END,
            CONVERT(nvarchar(4000), N'The target lexical value exceeds DECIMAL(38,17): more than 17 fractional digits or more than 21 significant integer digits. The migration later raises 51225; no rounding is permitted.')
        ),
        (
            CONVERT(varchar(80),'51219_SourceTextLossOrTruncation'),
            CASE WHEN (p.OriginalText IS NULL AND p.TargetStoredText IS NOT NULL)
                       OR (p.OriginalText IS NOT NULL AND p.TargetStoredText IS NULL)
                       OR (p.OriginalText IS NOT NULL AND p.TargetStoredText IS NOT NULL
                           AND (DATALENGTH(p.OriginalText) <> DATALENGTH(p.TargetStoredText)
                                OR CONVERT(varbinary(max), p.OriginalText) <> CONVERT(varbinary(max), p.TargetStoredText)))
                 THEN CONVERT(bit,1) ELSE CONVERT(bit,0) END,
            CONVERT(nvarchar(4000), N'The target SourceValueText nvarchar(39) is not binary-identical to the RAW OriginalText; this is a source-text loss condition checked by 51219, not by 51220.')
        ),
        (
            CONVERT(varchar(80),'SourceColumnPresenceMismatch'),
            p.PresenceMismatch,
            CONVERT(nvarchar(4000), N'The RAW presence mask disagrees with NULL/non-NULL source text. Empty string remains present and is not treated as NULL.')
        ),
        (
            CONVERT(varchar(80),'SourceWorksheetMappingMismatch'),
            p.WorksheetMappingMismatch,
            CONVERT(nvarchar(4000), N'RAW WorksheetName, ctl worksheet name, and the migration worksheet contract do not match by exact binary comparison.')
        ),
        (
            CONVERT(varchar(80),'SourceVersionMappingMismatch'),
            p.SourceVersionMappingMismatch,
            CONVERT(nvarchar(4000), N'The RAW source file is not the expected KBA file for the source ID/version mapping used by the migration.')
        )
    ) AS v(ViolationType, IsViolation, Explanation)
    WHERE v.IsViolation = 1
), SummaryTotal AS
(
    SELECT COUNT_BIG(*) AS CompleteMismatchCount
    FROM Violations
), SummaryByType AS
(
    SELECT v.ViolationType, COUNT_BIG(*) AS MismatchCount
    FROM Violations AS v
    GROUP BY v.ViolationType
), DetailRows AS
(
    SELECT TOP (@DetailLimit) v.*
    FROM Violations AS v
    ORDER BY v.SourceFileId, v.SourceWorksheetId, v.SourceRowNumber, v.FieldOrdinal, v.ViolationType
)
SELECT
    r.ResultKind,
    r.CompleteMismatchCount,
    r.MismatchCount,
    r.SourceFileId,
    r.SourceWorksheetId,
    r.WorksheetName,
    r.SourceVersionCode,
    r.SourceRowNumber,
    r.FieldOrdinal,
    r.FieldName,
    r.SourceRowKind,
    r.OriginalText,
    r.OriginalTextUtf16Bytes,
    r.OriginalTextHex,
    r.HistoricalComparedFieldOrdinal,
    r.HistoricalComparedFieldName,
    r.HistoricalComparedText,
    r.ExpectedNumericEligibility,
    r.ActualNumericEligibility,
    r.ParsedNumericValue,
    r.NumericValueFromInsert,
    r.TargetDecimalType,
    r.RelevantPrecision,
    r.RelevantScale,
    r.ViolationType,
    r.Explanation
FROM
(
    SELECT
        CONVERT(varchar(20),'SUMMARY_TOTAL') AS ResultKind,
        s.CompleteMismatchCount,
        s.CompleteMismatchCount AS MismatchCount,
        CONVERT(bigint,NULL) AS SourceFileId,
        CONVERT(bigint,NULL) AS SourceWorksheetId,
        CONVERT(nvarchar(255),NULL) AS WorksheetName,
        CONVERT(varchar(7),NULL) AS SourceVersionCode,
        CONVERT(int,NULL) AS SourceRowNumber,
        CONVERT(tinyint,NULL) AS FieldOrdinal,
        CONVERT(varchar(5),NULL) AS FieldName,
        CONVERT(varchar(20),NULL) AS SourceRowKind,
        CONVERT(nvarchar(max),NULL) AS OriginalText,
        CONVERT(int,NULL) AS OriginalTextUtf16Bytes,
        CONVERT(varchar(max),NULL) AS OriginalTextHex,
        CONVERT(tinyint,NULL) AS HistoricalComparedFieldOrdinal,
        CONVERT(varchar(5),NULL) AS HistoricalComparedFieldName,
        CONVERT(nvarchar(max),NULL) AS HistoricalComparedText,
        CONVERT(varchar(24),NULL) AS ExpectedNumericEligibility,
        CONVERT(varchar(24),NULL) AS ActualNumericEligibility,
        CONVERT(decimal(38,17),NULL) AS ParsedNumericValue,
        CONVERT(decimal(38,17),NULL) AS NumericValueFromInsert,
        CONVERT(nvarchar(20),NULL) AS TargetDecimalType,
        CONVERT(tinyint,NULL) AS RelevantPrecision,
        CONVERT(tinyint,NULL) AS RelevantScale,
        CONVERT(varchar(80),'ALL') AS ViolationType,
        CONVERT(nvarchar(4000),N'Complete mismatch count across all selected semantic RAW fields; individual details are sampled only.') AS Explanation
    FROM SummaryTotal AS s

    UNION ALL

    SELECT
        CONVERT(varchar(20),'SUMMARY_BY_TYPE'),
        s.CompleteMismatchCount,
        b.MismatchCount,
        CONVERT(bigint,NULL), CONVERT(bigint,NULL), CONVERT(nvarchar(255),NULL),
        CONVERT(varchar(7),NULL), CONVERT(int,NULL), CONVERT(tinyint,NULL),
        CONVERT(varchar(5),NULL), CONVERT(varchar(20),NULL), CONVERT(nvarchar(max),NULL),
        CONVERT(int,NULL), CONVERT(varchar(max),NULL), CONVERT(tinyint,NULL),
        CONVERT(varchar(5),NULL), CONVERT(nvarchar(max),NULL), CONVERT(varchar(24),NULL),
        CONVERT(varchar(24),NULL), CONVERT(decimal(38,17),NULL), CONVERT(decimal(38,17),NULL),
        CONVERT(nvarchar(20),N'DECIMAL(38,17)'), CONVERT(tinyint,38), CONVERT(tinyint,17),
        b.ViolationType,
        CONVERT(nvarchar(4000),N'Complete count is in the SUMMARY_TOTAL row; this row groups every matching violation, before detail sampling.')
    FROM SummaryByType AS b
    CROSS JOIN SummaryTotal AS s

    UNION ALL

    SELECT
        CONVERT(varchar(20),'DETAIL'),
        s.CompleteMismatchCount,
        CONVERT(bigint,NULL),
        d.SourceFileId, d.SourceWorksheetId, d.WorksheetName, d.SourceVersionCode,
        d.SourceRowNumber, d.FieldOrdinal, d.FieldName, d.SourceRowKind, d.OriginalText,
        d.OriginalTextUtf16Bytes, d.OriginalTextHex, d.HistoricalComparedFieldOrdinal,
        d.HistoricalComparedFieldName, d.HistoricalComparedText, d.ExpectedNumericEligibility,
        d.ActualNumericEligibility, d.ParsedNumericValue, d.NumericValueFromInsert,
        d.TargetDecimalType, d.RelevantPrecision, d.RelevantScale, d.ViolationType, d.Explanation
    FROM DetailRows AS d
    CROSS JOIN SummaryTotal AS s
) AS r
ORDER BY CASE r.ResultKind WHEN 'SUMMARY_TOTAL' THEN 1 WHEN 'SUMMARY_BY_TYPE' THEN 2 ELSE 3 END,
         r.ViolationType, r.SourceFileId, r.SourceWorksheetId, r.SourceRowNumber,
         r.FieldOrdinal;
