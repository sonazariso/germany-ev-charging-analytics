/*
    KBA numeric lexical and precision diagnostic

    This is a READ-ONLY reproduction of the numeric classifier and the
    historical Msg 51221 predicate in
    sql/migrations/20261201_02_create_kba_typed_model.sql.

    It reads only ctl.SourceFiles, ctl.SourceWorksheets, and raw.KbaRows.
    It does not read the typed target tables, create objects, or execute the
    migration. No source text is trimmed, replaced, rounded, or converted
    through a binary floating-point type.

    Historical51221Predicate reproduces the failed pre-correction classifier:
      SourceValueDisposition IN ('InvalidNumeric','UnverifiedLocaleNumeric')

    CorrectedValueDisposition models the smallest proven correction: a literal
    period is source text, and the approved FZ 27.9 col_b date labels are source
    text. The original source value remains unchanged in every case.

    ResultKind values are SUMMARY_TOTAL, SUMMARY_BY_CATEGORY,
    SUMMARY_BY_SOURCE_VERSION, SUMMARY_BY_WORKSHEET, and DETAIL. Summary
    counts are complete; only DETAIL rows are limited by @RepresentativeLimit.
*/

USE [GermanyEVCharging];
SET NOCOUNT ON;
SET ANSI_WARNINGS ON;

DECLARE @RepresentativeLimit int = 2000;

IF DB_NAME() <> N'GermanyEVCharging'
    THROW 51250, N'KBA lexical diagnostic must run in GermanyEVCharging.', 1;

IF UPPER(CONVERT(nvarchar(128), SERVERPROPERTY(N'ServerName'))) <> N'WS2025\SQLEXPRESS'
    THROW 51251, N'KBA lexical diagnostic must run on WS2025\SQLEXPRESS.', 1;

IF OBJECT_ID(N'ctl.SourceFiles', N'U') IS NULL
    OR OBJECT_ID(N'ctl.SourceWorksheets', N'U') IS NULL
    OR OBJECT_ID(N'raw.KbaRows', N'U') IS NULL
    THROW 51252, N'Required KBA source or metadata table is missing.', 1;

;WITH ExpectedSources AS
(
    SELECT v.SourceFileId, v.SourceFileName, v.SourceVersionCode
    FROM (VALUES
        (CONVERT(bigint,2),N'fz27_202601.xlsx','2026-01'),
        (CONVERT(bigint,3),N'fz27_202604.xlsx','2026-04'),
        (CONVERT(bigint,4),N'fz27_202607.xlsx','2026-07')
    ) AS v(SourceFileId, SourceFileName, SourceVersionCode)
), ExpectedWorksheets AS
(
    SELECT v.SourceFileId, v.WorksheetOrdinal, v.WorksheetName,
           v.SemanticStartRow, v.SemanticLastRow
    FROM (VALUES
        (2,1,N'Deckblatt',NULL,NULL),(2,2,N'Impressum',NULL,NULL),(2,3,N'Inhaltsverzeichnis',NULL,NULL),
        (2,4,N'FZ 27.1',9,26),(2,5,N'FZ 27.2',9,152),(2,6,N'FZ 27.3',9,206),(2,7,N'FZ 27.4',9,152),
        (2,8,N'FZ 27.5',9,62),(2,9,N'FZ 27.6',9,98),(2,10,N'FZ 27.7',9,72),(2,11,N'FZ 27.8',13,20),
        (2,12,N'FZ 27.9',13,43),(2,13,N'FZ 27.10',13,42),(2,14,N'FZ 27.11',13,98),(2,15,N'FZ 27.12',12,85),
        (2,16,N'FZ 27.13',NULL,NULL),(2,17,N'FZ 27.14',10,92),(2,18,N'FZ 27.15',13,430),
        (2,19,N'FZ 27.16',12,8208),(2,20,N'FZ 27.17',12,10756),
        (3,1,N'Deckblatt',NULL,NULL),(3,2,N'Impressum',NULL,NULL),(3,3,N'Inhaltsverzeichnis',NULL,NULL),
        (3,4,N'FZ 27.1',9,26),(3,5,N'FZ 27.2',9,152),(3,6,N'FZ 27.3',9,206),(3,7,N'FZ 27.4',9,152),
        (3,8,N'FZ 27.5',9,62),(3,9,N'FZ 27.6',9,98),(3,10,N'FZ 27.7',9,72),(3,11,N'FZ 27.8',13,28),
        (3,12,N'FZ 27.9',13,44),(3,13,N'FZ 27.10',13,42),(3,14,N'FZ 27.11',13,99),(3,15,N'FZ 27.12',12,87),
        (3,16,N'FZ 27.13',NULL,NULL),(3,17,N'FZ 27.14',10,93),(3,18,N'FZ 27.15',13,430),
        (3,19,N'FZ 27.16',12,8208),(3,20,N'FZ 27.17',12,10756),
        (4,1,N'Deckblatt',NULL,NULL),(4,2,N'Impressum',NULL,NULL),(4,3,N'Inhaltsverzeichnis',NULL,NULL),
        (4,4,N'FZ 27.1',9,26),(4,5,N'FZ 27.2',9,152),(4,6,N'FZ 27.3',9,206),(4,7,N'FZ 27.4',9,152),
        (4,8,N'FZ 27.5',9,62),(4,9,N'FZ 27.6',9,98),(4,10,N'FZ 27.7',9,72),(4,11,N'FZ 27.8',13,36),
        (4,12,N'FZ 27.9',13,45),(4,13,N'FZ 27.10',13,42),(4,14,N'FZ 27.11',13,101),(4,15,N'FZ 27.12',12,90),
        (4,16,N'FZ 27.13',NULL,NULL),(4,17,N'FZ 27.14',10,93),(4,18,N'FZ 27.15',13,430),
        (4,19,N'FZ 27.16',12,8209),(4,20,N'FZ 27.17',12,10756)
    ) AS v(SourceFileId, WorksheetOrdinal, WorksheetName, SemanticStartRow, SemanticLastRow)
), RawCells AS
(
    SELECT r.SourceFileId, r.SourceWorksheetId, r.WorksheetName,
           sw.WorksheetOrdinal, es.SourceVersionCode, r.SourceRowNumber,
           r.SourceRowKind, v.SourceColumnOrdinal, v.SourceColumnName,
           v.SourceValueText, v.SourceColumnPresent,
           CASE WHEN r.WorksheetName COLLATE Latin1_General_100_BIN2 = sw.WorksheetName COLLATE Latin1_General_100_BIN2
                      AND sw.WorksheetName COLLATE Latin1_General_100_BIN2 = ew.WorksheetName COLLATE Latin1_General_100_BIN2
                THEN CONVERT(bit,0) ELSE CONVERT(bit,1) END AS WorksheetMappingMismatch,
           CASE WHEN sf.SourceSystemCode = 'KBA'
                      AND sf.SourceFileName COLLATE Latin1_General_100_BIN2 = es.SourceFileName COLLATE Latin1_General_100_BIN2
                THEN CONVERT(bit,0) ELSE CONVERT(bit,1) END AS SourceVersionMappingMismatch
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
          (CONVERT(tinyint,1),CONVERT(varchar(5),'col_a'),r.col_a,CONVERT(bit,CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,1,1)) & 1) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,2),CONVERT(varchar(5),'col_b'),r.col_b,CONVERT(bit,CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,1,1)) & 2) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,3),CONVERT(varchar(5),'col_c'),r.col_c,CONVERT(bit,CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,1,1)) & 4) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,4),CONVERT(varchar(5),'col_d'),r.col_d,CONVERT(bit,CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,1,1)) & 8) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,5),CONVERT(varchar(5),'col_e'),r.col_e,CONVERT(bit,CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,1,1)) & 16) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,6),CONVERT(varchar(5),'col_f'),r.col_f,CONVERT(bit,CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,1,1)) & 32) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,7),CONVERT(varchar(5),'col_g'),r.col_g,CONVERT(bit,CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,1,1)) & 64) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,8),CONVERT(varchar(5),'col_h'),r.col_h,CONVERT(bit,CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,1,1)) & 128) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,9),CONVERT(varchar(5),'col_i'),r.col_i,CONVERT(bit,CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,2,1)) & 1) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,10),CONVERT(varchar(5),'col_j'),r.col_j,CONVERT(bit,CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,2,1)) & 2) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,11),CONVERT(varchar(5),'col_k'),r.col_k,CONVERT(bit,CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,2,1)) & 4) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,12),CONVERT(varchar(5),'col_l'),r.col_l,CONVERT(bit,CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,2,1)) & 8) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,13),CONVERT(varchar(5),'col_m'),r.col_m,CONVERT(bit,CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,2,1)) & 16) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,14),CONVERT(varchar(5),'col_n'),r.col_n,CONVERT(bit,CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,2,1)) & 32) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,15),CONVERT(varchar(5),'col_o'),r.col_o,CONVERT(bit,CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,2,1)) & 64) <> 0 THEN 1 ELSE 0 END))
    ) AS v(SourceColumnOrdinal, SourceColumnName, SourceValueText, SourceColumnPresent)
    WHERE ew.SemanticStartRow IS NOT NULL
      AND r.SourceRowNumber BETWEEN ew.SemanticStartRow AND ew.SemanticLastRow
      AND r.SourceRowKind IN ('Data','Subtotal')
      AND (r.col_a IS NOT NULL OR r.col_b IS NOT NULL OR r.col_c IS NOT NULL OR r.col_d IS NOT NULL
        OR r.col_e IS NOT NULL OR r.col_f IS NOT NULL OR r.col_g IS NOT NULL OR r.col_h IS NOT NULL
        OR r.col_i IS NOT NULL OR r.col_j IS NOT NULL OR r.col_k IS NOT NULL OR r.col_l IS NOT NULL
        OR r.col_m IS NOT NULL OR r.col_n IS NOT NULL OR r.col_o IS NOT NULL)
), Classified AS
(
    SELECT c.*,
           CASE
             WHEN c.SourceValueText IS NULL THEN 'NULL'
             WHEN c.SourceValueText = N'' THEN 'EmptyString'
             WHEN CONVERT(varbinary(max), c.SourceValueText) IN
                  (CONVERT(varbinary(max), N'-'), CONVERT(varbinary(max), NCHAR(0x2013)),
                   CONVERT(varbinary(max), NCHAR(0x2014)), CONVERT(varbinary(max), N'...')) THEN 'Suppressed'
             WHEN c.SourceValueText LIKE N'%,%' AND c.SourceValueText NOT LIKE N'%[^0-9,+-]%' THEN 'UnverifiedLocaleNumeric'
             WHEN c.SourceValueText NOT LIKE N'%[^0-9.+-]%'
              AND c.SourceValueText NOT LIKE N'%[0-9][+-]%'
              AND c.SourceValueText NOT LIKE N'%[.][+-]%'
              AND c.SourceValueText NOT LIKE N'%[+-][+-]%'
              AND c.SourceValueText NOT LIKE N'%[.][.]%'
              AND c.SourceValueText NOT LIKE N'%.'
              AND c.SourceValueText NOT LIKE N'.%'
              AND TRY_CONVERT(decimal(38,17), c.SourceValueText) IS NOT NULL THEN 'NumericExact'
             WHEN c.SourceValueText NOT LIKE N'%[^0-9.+-]%' THEN 'InvalidNumeric'
             ELSE 'Text'
           END AS HistoricalValueDisposition,
           TRY_CONVERT(decimal(38,17), c.SourceValueText) AS ParsedNumericValue
    FROM RawCells AS c
), Evaluated AS
(
    SELECT c.*,
           CASE
             WHEN c.SourceValueText = N'.'
              AND ((c.WorksheetOrdinal = 19 AND c.SourceColumnOrdinal IN (3,4,5,6,7,8))
                OR (c.WorksheetOrdinal = 20 AND c.SourceColumnOrdinal IN (5,6,7,9,10))) THEN 'Text'
             WHEN c.WorksheetOrdinal = 12
              AND c.SourceColumnOrdinal = 2
              AND c.SourceValueText LIKE N'[0-9][0-9].[0-9][0-9].[0-9][0-9][0-9][0-9]'
              AND c.SourceValueText NOT LIKE N'%[^0-9.]%'
              AND TRY_CONVERT(date, c.SourceValueText, 104) IS NOT NULL THEN 'Text'
             ELSE c.HistoricalValueDisposition
           END AS ValueDisposition,
           CASE WHEN c.HistoricalValueDisposition IN ('InvalidNumeric','UnverifiedLocaleNumeric')
                THEN CONVERT(bit,1) ELSE CONVERT(bit,0) END AS Historical51221Predicate,
           CASE WHEN c.HistoricalValueDisposition = 'NumericExact'
                  AND (CASE WHEN CHARINDEX(N'.', c.SourceValueText) > 0
                            THEN LEN(SUBSTRING(c.SourceValueText, CHARINDEX(N'.', c.SourceValueText) + 1, 4000))
                            ELSE 0 END > 17
                       OR CASE WHEN (CASE WHEN CHARINDEX(N'.', c.SourceValueText) > 0
                                          THEN LEFT(c.SourceValueText, CHARINDEX(N'.', c.SourceValueText) - 1)
                                          ELSE c.SourceValueText END) NOT LIKE N'%[1-9]%'
                               THEN 0
                               ELSE LEN(CASE WHEN CHARINDEX(N'.', c.SourceValueText) > 0
                                             THEN LEFT(c.SourceValueText, CHARINDEX(N'.', c.SourceValueText) - 1)
                                             ELSE c.SourceValueText END)
                                    - PATINDEX(N'%[1-9]%', CASE WHEN CHARINDEX(N'.', c.SourceValueText) > 0
                                                               THEN LEFT(c.SourceValueText, CHARINDEX(N'.', c.SourceValueText) - 1)
                                                               ELSE c.SourceValueText END) + 1
                          END > 21)
                THEN CONVERT(bit,1) ELSE CONVERT(bit,0) END AS PrecisionGuard51225,
           CASE WHEN c.HistoricalValueDisposition = 'NumericExact'
                THEN CONVERT(nvarchar(100), c.ParsedNumericValue) ELSE NULL END AS NormalizedCandidate
    FROM Classified AS c
), FailureRows AS
(
    SELECT e.*,
           CASE WHEN e.Historical51221Predicate = 1 THEN '51221'
                WHEN e.PrecisionGuard51225 = 1 THEN '51225' END AS GuardId,
           CASE
             WHEN e.HistoricalValueDisposition = 'UnverifiedLocaleNumeric' THEN 'UnapprovedLocaleInterpretation'
             WHEN e.SourceValueText = N'.'
              AND ((e.WorksheetOrdinal = 19 AND e.SourceColumnOrdinal IN (3,4,5,6,7,8))
                OR (e.WorksheetOrdinal = 20 AND e.SourceColumnOrdinal IN (5,6,7,9,10))) THEN 'FalsePositiveSqlValidation_SourcePlaceholder'
             WHEN e.WorksheetOrdinal = 12 AND e.SourceColumnOrdinal = 2
              AND e.SourceValueText LIKE N'[0-9][0-9].[0-9][0-9].[0-9][0-9][0-9][0-9]' THEN 'FalsePositiveSqlValidation_DateLabel'
             WHEN e.HistoricalValueDisposition = 'InvalidNumeric' THEN 'GenuineLexicalError'
             WHEN e.PrecisionGuard51225 = 1 THEN 'GenuineConversionLimitation'
             ELSE 'ReviewRequired'
           END AS FailureCategory,
           CASE
             WHEN e.SourceValueText = N'.'
              AND ((e.WorksheetOrdinal = 19 AND e.SourceColumnOrdinal IN (3,4,5,6,7,8))
                OR (e.WorksheetOrdinal = 20 AND e.SourceColumnOrdinal IN (5,6,7,9,10))) THEN 'Historical classifier treats a source placeholder as InvalidNumeric; corrected disposition is Text and original text is retained.'
             WHEN e.WorksheetOrdinal = 12 AND e.SourceColumnOrdinal = 2
              AND e.SourceValueText LIKE N'[0-9][0-9].[0-9][0-9].[0-9][0-9][0-9][0-9]' THEN 'Historical classifier treats a German date label as InvalidNumeric; corrected disposition is Text and no numeric conversion is approved.'
             WHEN e.HistoricalValueDisposition = 'UnverifiedLocaleNumeric' THEN 'Comma-bearing numeric-looking text has no approved decimal/thousands interpretation.'
             WHEN e.PrecisionGuard51225 = 1 THEN 'The source numeric lexeme exceeds DECIMAL(38,17); rounding or truncation is prohibited.'
             ELSE 'Numeric-looking source text fails the approved lexical grammar.'
           END AS FailureReason,
           CASE WHEN e.HistoricalValueDisposition = 'NumericExact' AND e.ParsedNumericValue IS NULL THEN 'FailedParse'
                WHEN e.PrecisionGuard51225 = 1 THEN 'PrecisionOrScaleExceeded'
                WHEN e.HistoricalValueDisposition = 'NumericExact' THEN 'ParsedDecimal'
                ELSE 'NotNumeric' END AS LexicalRoundTripResult,
           CASE WHEN e.HistoricalValueDisposition = 'NumericExact' AND e.ParsedNumericValue IS NULL THEN 'Unrepresentable'
                WHEN e.PrecisionGuard51225 = 1 THEN 'NotRepresentableWithoutRounding'
                WHEN e.HistoricalValueDisposition = 'NumericExact' THEN 'Exact'
                ELSE 'NotApplicable' END AS ExactnessResult
    FROM Evaluated AS e
    WHERE e.Historical51221Predicate = 1 OR e.PrecisionGuard51225 = 1
), SummaryTotal AS
(
    SELECT (SELECT COUNT_BIG(*) FROM Evaluated) AS CompleteEvaluatedCount,
           ISNULL(SUM(CONVERT(bigint,Historical51221Predicate)),0) AS Complete51221FailureCount,
           ISNULL(SUM(CONVERT(bigint,PrecisionGuard51225)),0) AS Complete51225FailureCount,
           COUNT_BIG(*) AS CompleteFailureCount
    FROM FailureRows
), SummaryCategory AS
(
    SELECT FailureCategory, GuardId, COUNT_BIG(*) AS FailureCount
    FROM FailureRows
    GROUP BY FailureCategory, GuardId
), SummaryVersion AS
(
    SELECT SourceVersionCode, COUNT_BIG(*) AS FailureCount
    FROM FailureRows
    GROUP BY SourceVersionCode
), SummaryWorksheet AS
(
    SELECT SourceVersionCode, WorksheetName, COUNT_BIG(*) AS FailureCount
    FROM FailureRows
    GROUP BY SourceVersionCode, WorksheetName
), DetailRows AS
(
    SELECT TOP (@RepresentativeLimit) f.*
    FROM FailureRows AS f
    ORDER BY f.SourceFileId, f.SourceWorksheetId, f.SourceRowNumber,
             f.SourceColumnOrdinal, f.GuardId
)
SELECT
    x.ResultKind, x.GuardId, x.FailureCategory,
    x.CompleteEvaluatedCount, x.Complete51221FailureCount,
    x.Complete51225FailureCount, x.CompleteFailureCount, x.FailureCount,
    x.SourceFileId, x.SourceWorksheetId, x.SourceVersionCode, x.WorksheetName,
    x.SourceRowNumber, x.SourceColumnOrdinal, x.SourceColumnNumber,
    x.FieldOrdinal, x.OriginalText, x.OriginalTextUtf16Bytes, x.OriginalTextHex,
    x.ValueDisposition, x.HistoricalValueDisposition, x.CorrectedValueDisposition,
    x.NormalizedCandidate, x.ParsedNumericValue, x.TargetDecimalType,
    x.LexicalRoundTripResult, x.ExactnessResult, x.FailureReason,
    x.GuardPredicateResult, x.TargetPrecision, x.TargetScale
FROM
(
    SELECT CONVERT(varchar(32),N'SUMMARY_TOTAL') AS ResultKind,
           CONVERT(varchar(10),N'ALL') AS GuardId,
           CONVERT(varchar(120),N'ALL') AS FailureCategory,
           s.CompleteEvaluatedCount,
           s.Complete51221FailureCount,
           s.Complete51225FailureCount,
           s.CompleteFailureCount, s.CompleteFailureCount AS FailureCount,
           CONVERT(bigint,NULL) AS SourceFileId, CONVERT(bigint,NULL) AS SourceWorksheetId,
           CONVERT(varchar(7),NULL) AS SourceVersionCode, CONVERT(nvarchar(255),NULL) AS WorksheetName,
           CONVERT(int,NULL) AS SourceRowNumber, CONVERT(tinyint,NULL) AS SourceColumnOrdinal,
           CONVERT(tinyint,NULL) AS SourceColumnNumber, CONVERT(tinyint,NULL) AS FieldOrdinal,
           CONVERT(nvarchar(max),NULL) AS OriginalText, CONVERT(int,NULL) AS OriginalTextUtf16Bytes,
           CONVERT(varchar(max),NULL) AS OriginalTextHex, CONVERT(varchar(32),NULL) AS ValueDisposition,
           CONVERT(varchar(32),NULL) AS HistoricalValueDisposition, CONVERT(varchar(32),NULL) AS CorrectedValueDisposition,
           CONVERT(nvarchar(100),NULL) AS NormalizedCandidate, CONVERT(decimal(38,17),NULL) AS ParsedNumericValue,
           CONVERT(nvarchar(20),N'DECIMAL(38,17)') AS TargetDecimalType,
           CONVERT(varchar(40),NULL) AS LexicalRoundTripResult, CONVERT(varchar(60),NULL) AS ExactnessResult,
           CONVERT(varchar(400),N'Complete counts; DETAIL rows are limited only for representative review.') AS FailureReason,
           CONVERT(bit,NULL) AS GuardPredicateResult, CONVERT(tinyint,38) AS TargetPrecision,
           CONVERT(tinyint,17) AS TargetScale
    FROM SummaryTotal AS s

    UNION ALL

    SELECT CONVERT(varchar(32),N'SUMMARY_BY_CATEGORY'), c.GuardId, c.FailureCategory,
           (SELECT CompleteEvaluatedCount FROM SummaryTotal),
           (SELECT Complete51221FailureCount FROM SummaryTotal),
           (SELECT Complete51225FailureCount FROM SummaryTotal),
           (SELECT CompleteFailureCount FROM SummaryTotal), c.FailureCount,
           CONVERT(bigint,NULL),CONVERT(bigint,NULL),CONVERT(varchar(7),NULL),CONVERT(nvarchar(255),NULL),
           CONVERT(int,NULL),CONVERT(tinyint,NULL),CONVERT(tinyint,NULL),CONVERT(tinyint,NULL),
           CONVERT(nvarchar(max),NULL),CONVERT(int,NULL),CONVERT(varchar(max),NULL),CONVERT(varchar(32),NULL),
           CONVERT(varchar(32),NULL),CONVERT(varchar(32),NULL),CONVERT(nvarchar(100),NULL),CONVERT(decimal(38,17),NULL),
           CONVERT(nvarchar(20),N'DECIMAL(38,17)'),CONVERT(varchar(40),NULL),CONVERT(varchar(60),NULL),
           CONVERT(varchar(400),N'Complete count for this category across all source versions and worksheets.'),
           CONVERT(bit,NULL),CONVERT(tinyint,38),CONVERT(tinyint,17)
    FROM SummaryCategory AS c

    UNION ALL

    SELECT CONVERT(varchar(32),N'SUMMARY_BY_SOURCE_VERSION'),CONVERT(varchar(10),N'51221_OR_51225'),
           CONVERT(varchar(120),N'ALL'),(SELECT CompleteEvaluatedCount FROM SummaryTotal),
           (SELECT Complete51221FailureCount FROM SummaryTotal),
           (SELECT Complete51225FailureCount FROM SummaryTotal),
           (SELECT CompleteFailureCount FROM SummaryTotal), v.FailureCount,
           CONVERT(bigint,NULL),CONVERT(bigint,NULL),v.SourceVersionCode,CONVERT(nvarchar(255),NULL),
           CONVERT(int,NULL),CONVERT(tinyint,NULL),CONVERT(tinyint,NULL),CONVERT(tinyint,NULL),
           CONVERT(nvarchar(max),NULL),CONVERT(int,NULL),CONVERT(varchar(max),NULL),CONVERT(varchar(32),NULL),
           CONVERT(varchar(32),NULL),CONVERT(varchar(32),NULL),CONVERT(nvarchar(100),NULL),CONVERT(decimal(38,17),NULL),
           CONVERT(nvarchar(20),N'DECIMAL(38,17)'),CONVERT(varchar(40),NULL),CONVERT(varchar(60),NULL),
           CONVERT(varchar(400),N'Complete failure count for this source version.'),CONVERT(bit,NULL),CONVERT(tinyint,38),CONVERT(tinyint,17)
    FROM SummaryVersion AS v

    UNION ALL

    SELECT CONVERT(varchar(32),N'SUMMARY_BY_WORKSHEET'),CONVERT(varchar(10),N'51221_OR_51225'),
           CONVERT(varchar(120),N'ALL'),(SELECT CompleteEvaluatedCount FROM SummaryTotal),
           (SELECT Complete51221FailureCount FROM SummaryTotal),
           (SELECT Complete51225FailureCount FROM SummaryTotal),
           (SELECT CompleteFailureCount FROM SummaryTotal), w.FailureCount,
           CONVERT(bigint,NULL),CONVERT(bigint,NULL),w.SourceVersionCode,w.WorksheetName,
           CONVERT(int,NULL),CONVERT(tinyint,NULL),CONVERT(tinyint,NULL),CONVERT(tinyint,NULL),
           CONVERT(nvarchar(max),NULL),CONVERT(int,NULL),CONVERT(varchar(max),NULL),CONVERT(varchar(32),NULL),
           CONVERT(varchar(32),NULL),CONVERT(varchar(32),NULL),CONVERT(nvarchar(100),NULL),CONVERT(decimal(38,17),NULL),
           CONVERT(nvarchar(20),N'DECIMAL(38,17)'),CONVERT(varchar(40),NULL),CONVERT(varchar(60),NULL),
           CONVERT(varchar(400),N'Complete failure count for this source version and worksheet.'),CONVERT(bit,NULL),CONVERT(tinyint,38),CONVERT(tinyint,17)
    FROM SummaryWorksheet AS w

    UNION ALL

    SELECT CONVERT(varchar(32),N'DETAIL'),f.GuardId,f.FailureCategory,
           (SELECT CompleteEvaluatedCount FROM SummaryTotal),
           (SELECT Complete51221FailureCount FROM SummaryTotal),
           (SELECT Complete51225FailureCount FROM SummaryTotal),
           (SELECT CompleteFailureCount FROM SummaryTotal),CONVERT(bigint,NULL),
           f.SourceFileId,f.SourceWorksheetId,f.SourceVersionCode,f.WorksheetName,
           f.SourceRowNumber,f.SourceColumnOrdinal,f.SourceColumnOrdinal,f.SourceColumnOrdinal,
           f.SourceValueText,DATALENGTH(f.SourceValueText),CONVERT(varchar(max),CONVERT(varbinary(max),f.SourceValueText),2),
           f.ValueDisposition,f.HistoricalValueDisposition,f.ValueDisposition,f.NormalizedCandidate,f.ParsedNumericValue,
           CONVERT(nvarchar(20),N'DECIMAL(38,17)'),f.LexicalRoundTripResult,f.ExactnessResult,f.FailureReason,
           f.Historical51221Predicate,CONVERT(tinyint,38),CONVERT(tinyint,17)
    FROM DetailRows AS f
) AS x
ORDER BY CASE x.ResultKind WHEN 'SUMMARY_TOTAL' THEN 1 WHEN 'SUMMARY_BY_CATEGORY' THEN 2
                           WHEN 'SUMMARY_BY_SOURCE_VERSION' THEN 3 WHEN 'SUMMARY_BY_WORKSHEET' THEN 4 ELSE 5 END,
         x.GuardId, x.FailureCategory, x.SourceVersionCode, x.WorksheetName,
         x.SourceFileId, x.SourceWorksheetId, x.SourceRowNumber, x.SourceColumnOrdinal;
