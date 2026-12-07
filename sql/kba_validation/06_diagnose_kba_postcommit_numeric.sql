/*
    KBA post-commit independent numeric validation diagnostic

    This batch is SELECT-only. It reads the committed typed tables together
    with the authoritative RAW and control rows. It creates no permanent or
    temporary objects and never changes data.

    The RAW field set is independently reconstructed from the approved source
    coordinates and semantic row boundaries. A FULL OUTER JOIN then checks
    both directions:

      1. every expected RAW field occurrence has exactly one typed occurrence;
      2. every typed field occurrence resolves to the same RAW coordinate and
         source value.

    ResultKind values are SUMMARY_TOTAL, SUMMARY_BY_CATEGORY,
    SUMMARY_BY_SOURCE_VERSION, SUMMARY_BY_WORKSHEET, and DETAIL. Counts are
    complete. DETAIL returns at most 25 representative rows per category.
    Historical51310UncorrelatedJoinFalsePositive is evidence of the old
    validator predicate only; it is not an actual committed-data mismatch.
*/

USE [GermanyEVCharging];
SET NOCOUNT ON;
SET ANSI_WARNINGS ON;

;WITH ExpectedSources AS
(
    SELECT v.SourceFileId, v.SourceFileName, v.SourceVersionCode,
           v.SourceFileSha256, v.ReferenceDate
    FROM (VALUES
        (CONVERT(bigint,2),N'fz27_202601.xlsx','2026-01',CONVERT(varbinary(32),'29ab2eaa178a1c6a3463d5cad707fee1e762241304ae6bb08c29702d6e6aea31',2),CONVERT(date,'20260101',112)),
        (CONVERT(bigint,3),N'fz27_202604.xlsx','2026-04',CONVERT(varbinary(32),'28fffaa7d2f21ede6d7f6988a717b749b759a308755c472df4d391c73a0653e7',2),CONVERT(date,'20260401',112)),
        (CONVERT(bigint,4),N'fz27_202607.xlsx','2026-07',CONVERT(varbinary(32),'d6a26702fa6f8358cc5f0e15e88c04ac6c36527be404058674138dd9571bc803',2),CONVERT(date,'20260701',112))
    ) AS v(SourceFileId, SourceFileName, SourceVersionCode, SourceFileSha256, ReferenceDate)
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
    SELECT r.SourceFileId, r.SourceWorksheetId, r.SourceRowNumber,
           r.SourceRowKind, r.WorksheetName AS RawWorksheetName,
           r.SourceIdentifier AS RawSourceIdentifier,
           r.SourceColumnPresenceMask AS RawPresenceMask,
           r.SourceRowSha256 AS RawRowSha256,
           sf.SourceSystemCode, sf.SourceFileName AS RawSourceFileName,
           sf.SourceFileSha256 AS RawSourceFileSha256,
           sw.WorksheetOrdinal, sw.WorksheetName AS CatalogWorksheetName,
           es.SourceFileName AS ExpectedSourceFileName,
           es.SourceVersionCode AS SourceVersionCode,
           es.SourceFileSha256 AS ExpectedSourceFileSha256,
           es.ReferenceDate AS ExpectedReferenceDate,
           ew.WorksheetName AS ExpectedWorksheetName,
           v.SourceColumnOrdinal, v.SourceColumnName, v.SourceValueText,
           v.SourceColumnPresent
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
), ClassifiedRaw AS
(
    SELECT c.*,
           CASE
             WHEN c.SourceValueText IS NULL THEN 'NULL'
             WHEN c.SourceValueText = N'' THEN 'EmptyString'
             WHEN CONVERT(varbinary(max), c.SourceValueText) IN
                  (CONVERT(varbinary(max), N'-'), CONVERT(varbinary(max), NCHAR(0x2013)),
                   CONVERT(varbinary(max), NCHAR(0x2014)), CONVERT(varbinary(max), N'...')) THEN 'Suppressed'
             WHEN c.WorksheetOrdinal = 19 AND c.SourceColumnOrdinal IN (3,4,5,6,7,8)
              AND c.SourceValueText = N'.' THEN 'Text'
             WHEN c.WorksheetOrdinal = 20 AND c.SourceColumnOrdinal IN (5,6,7,9,10)
              AND c.SourceValueText = N'.' THEN 'Text'
             WHEN c.WorksheetOrdinal = 12
              AND c.SourceColumnOrdinal = 2
              AND c.SourceValueText LIKE N'[0-9][0-9].[0-9][0-9].[0-9][0-9][0-9][0-9]'
              AND c.SourceValueText NOT LIKE N'%[^0-9.]%'
              AND TRY_CONVERT(date, c.SourceValueText, 104) IS NOT NULL THEN 'Text'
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
           END AS IndependentSourceDisposition
    FROM RawCells AS c
), ParsedRaw AS
(
    SELECT c.*,
           CASE WHEN c.IndependentSourceDisposition = 'NumericExact'
                THEN TRY_CONVERT(decimal(38,17), c.SourceValueText)
                ELSE NULL END AS IndependentlyParsedNumeric
    FROM ClassifiedRaw AS c
), TypedFields AS
(
    SELECT f.SourceFileId, f.SourceWorksheetId, f.SourceRowNumber,
           f.SourceColumnOrdinal, f.SourceColumnName AS TypedSourceColumnName,
           f.SourceColumnPresent AS TypedSourceColumnPresent,
           f.SourceValueText AS TypedSourceValueText,
           f.SourceValueDisposition AS TypedSourceValueDisposition,
           f.NumericValue AS StoredNumericSidecar,
           o.SourceFileName AS TypedSourceFileName,
           o.SourceVersionCode AS TypedSourceVersionCode,
           o.SourceFileSha256 AS TypedSourceFileSha256,
           o.WorksheetName AS TypedWorksheetName,
           o.Fz27Number AS TypedFz27Number,
           o.SourceIdentifier AS TypedSourceIdentifier,
           o.SourceRowKind AS TypedSourceRowKind,
           o.SourceColumnPresenceMask AS TypedPresenceMask,
           o.SourceRowSha256 AS TypedRowSha256,
           o.ReferenceDate AS TypedReferenceDate,
           o.ReferenceDateEvidenceSourceRowNumber AS TypedReferenceDateEvidenceRow,
           o.ReferenceDateEvidenceSourceColumn AS TypedReferenceDateEvidenceColumn
    FROM dbo.KbaFz27FieldOccurrence AS f
    LEFT JOIN dbo.KbaFz27Observation AS o
      ON o.SourceFileId = f.SourceFileId
     AND o.SourceWorksheetId = f.SourceWorksheetId
     AND o.SourceRowNumber = f.SourceRowNumber
), FieldEvidence AS
(
    SELECT
        COALESCE(r.SourceFileId,t.SourceFileId) AS SourceFileId,
        COALESCE(r.SourceWorksheetId,t.SourceWorksheetId) AS SourceWorksheetId,
        COALESCE(r.SourceRowNumber,t.SourceRowNumber) AS SourceRowNumber,
        COALESCE(r.SourceColumnOrdinal,t.SourceColumnOrdinal) AS SourceColumnOrdinal,
        r.SourceColumnName AS ExpectedSourceColumnName,
        t.TypedSourceColumnName,
        r.SourceColumnPresent AS ExpectedSourceColumnPresent,
        t.TypedSourceColumnPresent,
        r.SourceValueText AS OriginalRawText,
        t.TypedSourceValueText AS TypedOriginalText,
        r.IndependentSourceDisposition,
        r.IndependentlyParsedNumeric,
        t.TypedSourceValueDisposition AS SourceValueDisposition,
        t.StoredNumericSidecar,
        r.SourceVersionCode AS RawSourceVersionCode,
        t.TypedSourceVersionCode,
        r.RawSourceFileName,
        r.SourceSystemCode,
        r.ExpectedSourceFileName,
        t.TypedSourceFileName,
        r.RawSourceFileSha256,
        r.ExpectedSourceFileSha256,
        t.TypedSourceFileSha256,
        r.RawWorksheetName,
        r.CatalogWorksheetName,
        r.ExpectedWorksheetName,
        t.TypedWorksheetName,
        r.WorksheetOrdinal,
        r.SourceRowKind AS RawSourceRowKind,
        t.TypedSourceRowKind,
        r.RawSourceIdentifier,
        t.TypedSourceIdentifier,
        r.RawPresenceMask,
        t.TypedPresenceMask,
        r.RawRowSha256,
        t.TypedRowSha256,
        r.ExpectedReferenceDate,
        t.TypedReferenceDate,
        t.TypedFz27Number,
        t.TypedReferenceDateEvidenceRow,
        t.TypedReferenceDateEvidenceColumn,
        nt.TargetPrecision,
        nt.TargetScale,
        CASE WHEN r.SourceFileId IS NOT NULL THEN CONVERT(bit,1) ELSE CONVERT(bit,0) END AS HasExpectedRawField,
        CASE WHEN t.SourceFileId IS NOT NULL THEN CONVERT(bit,1) ELSE CONVERT(bit,0) END AS HasTypedField
    FROM ParsedRaw AS r
    FULL OUTER JOIN TypedFields AS t
      ON t.SourceFileId = r.SourceFileId
     AND t.SourceWorksheetId = r.SourceWorksheetId
     AND t.SourceRowNumber = r.SourceRowNumber
     AND t.SourceColumnOrdinal = r.SourceColumnOrdinal
    OUTER APPLY
    (
        SELECT TOP (1) c.precision AS TargetPrecision, c.scale AS TargetScale
        FROM sys.columns AS c
        WHERE c.object_id = OBJECT_ID(N'dbo.KbaFz27FieldOccurrence', N'U')
          AND c.name = N'NumericValue'
    ) AS nt
), EvidenceFlags AS
(
    SELECT e.*,
           CASE WHEN e.HasExpectedRawField = 1 AND e.HasTypedField = 1 THEN CONVERT(bit,1) ELSE CONVERT(bit,0) END AS IsCompared,
           CASE WHEN e.IndependentSourceDisposition = 'NumericExact' THEN CONVERT(bit,1) ELSE CONVERT(bit,0) END AS IsNumericEligible,
           CASE WHEN e.HasExpectedRawField = 1 AND e.HasTypedField = 1
                  AND e.IndependentSourceDisposition = 'NumericExact'
                  AND (e.IndependentlyParsedNumeric IS NULL
                    OR (e.StoredNumericSidecar IS NOT NULL
                        AND e.StoredNumericSidecar <> e.IndependentlyParsedNumeric))
                THEN CONVERT(bit,1) ELSE CONVERT(bit,0) END AS IsActualPrecisionMismatch,
           CASE WHEN e.HasExpectedRawField = 1 AND e.HasTypedField = 1
                  AND e.SourceValueDisposition <> e.IndependentSourceDisposition
                THEN CONVERT(bit,1) ELSE CONVERT(bit,0) END AS IsClassificationMismatch,
           CASE WHEN e.HasExpectedRawField = 1 AND e.HasTypedField = 1
                  AND ((e.IndependentSourceDisposition = 'NumericExact' AND e.StoredNumericSidecar IS NULL)
                    OR (e.IndependentSourceDisposition <> 'NumericExact' AND e.StoredNumericSidecar IS NOT NULL))
                THEN CONVERT(bit,1) ELSE CONVERT(bit,0) END AS IsNullOrSidecarMismatch,
           CASE WHEN e.HasExpectedRawField = 1 AND e.HasTypedField = 1
                  AND ((e.OriginalRawText IS NULL AND e.TypedOriginalText IS NOT NULL)
                    OR (e.OriginalRawText IS NOT NULL AND e.TypedOriginalText IS NULL)
                    OR (e.OriginalRawText IS NOT NULL AND e.TypedOriginalText IS NOT NULL
                        AND (DATALENGTH(e.OriginalRawText) <> DATALENGTH(e.TypedOriginalText)
                          OR CONVERT(varbinary(max),e.OriginalRawText) <> CONVERT(varbinary(max),e.TypedOriginalText))))
                THEN CONVERT(bit,1) ELSE CONVERT(bit,0) END AS IsSourceTextMismatch,
           CASE WHEN e.HasExpectedRawField = 1 AND e.HasTypedField = 1
                  AND (e.TypedSourceColumnName <> e.ExpectedSourceColumnName
                    OR e.TypedSourceColumnPresent <> e.ExpectedSourceColumnPresent)
                THEN CONVERT(bit,1) ELSE CONVERT(bit,0) END AS IsPositionMismatch,
           CASE WHEN e.HasExpectedRawField = 1 AND e.HasTypedField = 1
                  AND e.TypedSourceColumnPresent <> e.ExpectedSourceColumnPresent
                THEN CONVERT(bit,1) ELSE CONVERT(bit,0) END AS IsSourcePresenceMismatch,
           CASE WHEN e.HasExpectedRawField = 1 AND e.HasTypedField = 1
                  AND (e.TypedSourceVersionCode <> e.RawSourceVersionCode)
                THEN CONVERT(bit,1) ELSE CONVERT(bit,0) END AS IsSourceVersionMismatch,
           CASE WHEN e.HasExpectedRawField = 1
                  AND (e.SourceSystemCode IS NULL
                    OR e.SourceSystemCode <> 'KBA'
                    OR e.RawSourceFileName COLLATE Latin1_General_100_BIN2 <> e.ExpectedSourceFileName COLLATE Latin1_General_100_BIN2
                    OR e.RawSourceFileSha256 <> e.ExpectedSourceFileSha256)
                THEN CONVERT(bit,1) ELSE CONVERT(bit,0) END AS IsRawSourceVersionMismatch,
           CASE WHEN e.HasExpectedRawField = 1 AND e.HasTypedField = 1
                  AND (e.RawWorksheetName COLLATE Latin1_General_100_BIN2 <> e.ExpectedWorksheetName COLLATE Latin1_General_100_BIN2
                    OR e.CatalogWorksheetName COLLATE Latin1_General_100_BIN2 <> e.ExpectedWorksheetName COLLATE Latin1_General_100_BIN2
                    OR e.TypedWorksheetName COLLATE Latin1_General_100_BIN2 <> e.ExpectedWorksheetName COLLATE Latin1_General_100_BIN2)
                THEN CONVERT(bit,1) ELSE CONVERT(bit,0) END AS IsRawWorksheetMappingMismatch,
           CASE WHEN e.HasExpectedRawField = 1 AND e.HasTypedField = 1
                  AND (e.TypedSourceFileName COLLATE Latin1_General_100_BIN2 <> e.ExpectedSourceFileName COLLATE Latin1_General_100_BIN2
                    OR e.TypedSourceFileSha256 <> e.ExpectedSourceFileSha256
                    OR e.TypedSourceIdentifier COLLATE Latin1_General_100_BIN2 <> e.RawSourceIdentifier COLLATE Latin1_General_100_BIN2
                    OR e.TypedSourceRowKind <> e.RawSourceRowKind
                    OR e.TypedPresenceMask <> e.RawPresenceMask
                    OR e.TypedRowSha256 <> e.RawRowSha256
                     OR CONVERT(int,e.TypedFz27Number) <> CONVERT(int,e.WorksheetOrdinal) - CONVERT(int,3)
                    OR e.TypedReferenceDate <> e.ExpectedReferenceDate
                    OR e.TypedReferenceDateEvidenceRow <> 6
                    OR e.TypedReferenceDateEvidenceColumn <> 'col_b')
                THEN CONVERT(bit,1) ELSE CONVERT(bit,0) END AS IsRowLineageMismatch,
           CASE WHEN e.TargetPrecision IS NULL OR e.TargetScale IS NULL
                  OR e.TargetPrecision <> 38 OR e.TargetScale <> 17
                THEN CONVERT(bit,1) ELSE CONVERT(bit,0) END AS IsNumericTargetMetadataMismatch,
           CASE WHEN e.HasExpectedRawField = 1 AND e.HasTypedField = 1
                  AND e.IndependentSourceDisposition = 'NumericExact'
                  AND e.IndependentlyParsedNumeric IS NULL
                THEN CONVERT(bit,1) ELSE CONVERT(bit,0) END AS IsIndependentNumericParseFailure
    FROM FieldEvidence AS e
), ComputedEvidence AS
(
    SELECT e.*,
           CASE WHEN e.HasExpectedRawField = 1 AND e.HasTypedField = 1
                  AND e.SourceValueDisposition = 'NumericExact'
                  AND e.IndependentSourceDisposition = 'NumericExact'
                   AND e.IsActualPrecisionMismatch = 0
                  AND EXISTS
                  (
                      SELECT 1
                      FROM ClassifiedRaw AS other
                      WHERE other.SourceFileId = e.SourceFileId
                        AND other.SourceWorksheetId = e.SourceWorksheetId
                        AND other.SourceRowNumber = e.SourceRowNumber
                        AND other.SourceColumnOrdinal <> e.SourceColumnOrdinal
                        AND (other.SourceValueText IS NULL
                          OR TRY_CONVERT(decimal(38,17),other.SourceValueText) IS NULL
                          OR e.StoredNumericSidecar IS NULL
                          OR e.StoredNumericSidecar <> TRY_CONVERT(decimal(38,17),other.SourceValueText))
                  )
                THEN CONVERT(bit,1) ELSE CONVERT(bit,0) END AS IsHistorical51310FalsePositive
    FROM EvidenceFlags AS e
), FailureCandidates AS
(
    SELECT e.*, c.FailureCategory, c.FailureReason
    FROM ComputedEvidence AS e
    CROSS APPLY
    (
        VALUES
          (CONVERT(varchar(80),'MissingTypedFieldOccurrence'), CASE WHEN e.HasExpectedRawField = 1 AND e.HasTypedField = 0 THEN 1 ELSE 0 END, CONVERT(nvarchar(400),N'Expected RAW field coordinate has no committed typed field occurrence.')),
          (CONVERT(varchar(80),'UnexpectedTypedFieldOccurrence'), CASE WHEN e.HasExpectedRawField = 0 AND e.HasTypedField = 1 THEN 1 ELSE 0 END, CONVERT(nvarchar(400),N'Committed typed field occurrence has no matching expected RAW coordinate.')),
          (CONVERT(varchar(80),'SourceTextMismatch'), CONVERT(int,e.IsSourceTextMismatch), CONVERT(nvarchar(400),N'Original Unicode source text differs by NULL state, UTF-16 length, or binary representation.')),
          (CONVERT(varchar(80),'SourceColumnPresenceMismatch'), CASE WHEN e.HasExpectedRawField = 1 AND e.HasTypedField = 1 AND e.TypedSourceColumnPresent <> e.ExpectedSourceColumnPresent THEN 1 ELSE 0 END, CONVERT(nvarchar(400),N'Source-column presence bit differs from the authoritative RAW presence mask.')),
          (CONVERT(varchar(80),'SourceColumnPositionMismatch'), CONVERT(int,e.IsPositionMismatch), CONVERT(nvarchar(400),N'Typed source-column name or presence mapping does not match the exact source ordinal.')),
          (CONVERT(varchar(80),'SourceVersionMismatch'), CASE WHEN e.IsSourceVersionMismatch = 1 OR e.IsRawSourceVersionMismatch = 1 THEN 1 ELSE 0 END, CONVERT(nvarchar(400),N'RAW or typed source version identity does not match the independent SourceFileId version contract.')),
          (CONVERT(varchar(80),'RawWorksheetMappingMismatch'), CONVERT(int,e.IsRawWorksheetMappingMismatch), CONVERT(nvarchar(400),N'RAW, control-catalog, typed, and independently expected worksheet names do not agree.')),
          (CONVERT(varchar(80),'RowLineageMismatch'), CONVERT(int,e.IsRowLineageMismatch), CONVERT(nvarchar(400),N'Committed observation lineage differs from the RAW source coordinate, row hash, presence mask, version, or reference-date evidence.')),
          (CONVERT(varchar(80),'ClassificationMismatch'), CONVERT(int,e.IsClassificationMismatch), CONVERT(nvarchar(400),N'Typed SourceValueDisposition differs from the independent RAW lexical classification.')),
          (CONVERT(varchar(80),'SuppressionDispositionMismatch'), CASE WHEN e.HasExpectedRawField = 1 AND e.HasTypedField = 1 AND e.IndependentSourceDisposition = 'Suppressed' AND e.SourceValueDisposition <> 'Suppressed' THEN 1 ELSE 0 END, CONVERT(nvarchar(400),N'Suppression marker is not preserved with Suppressed disposition at the same source ordinal.')),
          (CONVERT(varchar(80),'NullOrSidecarMismatch'), CONVERT(int,e.IsNullOrSidecarMismatch), CONVERT(nvarchar(400),N'Numeric sidecar presence does not agree with independently eligible versus NULL, empty, text, or suppressed RAW semantics.')),
          (CONVERT(varchar(80),'ActualNumericPrecisionMismatch'), CONVERT(int,e.IsActualPrecisionMismatch), CONVERT(nvarchar(400),N'Committed NumericValue differs from the independently parsed DECIMAL(38,17) value for the same source field; NULL sidecars are reported separately.')),
          (CONVERT(varchar(80),'NumericTargetMetadataMismatch'), CONVERT(int,e.IsNumericTargetMetadataMismatch), CONVERT(nvarchar(400),N'Committed NumericValue metadata is not DECIMAL(38,17).')),
          (CONVERT(varchar(80),'IndependentNumericParseFailure'), CONVERT(int,e.IsIndependentNumericParseFailure), CONVERT(nvarchar(400),N'An independently eligible numeric RAW lexeme could not be represented by DECIMAL(38,17).')),
          (CONVERT(varchar(80),'Historical51310UncorrelatedJoinFalsePositive'), CONVERT(int,e.IsHistorical51310FalsePositive), CONVERT(nvarchar(400),N'Historical 51310 would compare this field with an unrelated RAW ordinal; corrected ordinal correlation has no mismatch.'))
    ) AS c(FailureCategory, IsFailure, FailureReason)
    WHERE c.IsFailure = 1
), FailureCategoryList AS
(
    SELECT CONVERT(varchar(80),v.FailureCategory) AS FailureCategory
    FROM (VALUES
        ('MissingTypedFieldOccurrence'),('UnexpectedTypedFieldOccurrence'),
        ('SourceTextMismatch'),('SourceColumnPresenceMismatch'),('SourceColumnPositionMismatch'),
        ('SourceVersionMismatch'),('RawWorksheetMappingMismatch'),('RowLineageMismatch'),
        ('ClassificationMismatch'),('SuppressionDispositionMismatch'),('NullOrSidecarMismatch'),
        ('ActualNumericPrecisionMismatch'),('NumericTargetMetadataMismatch'),
        ('IndependentNumericParseFailure'),('Historical51310UncorrelatedJoinFalsePositive')
    ) AS v(FailureCategory)
), SummaryTotal AS
(
    SELECT
        COUNT_BIG(CASE WHEN e.HasExpectedRawField = 1 THEN 1 END) AS ExpectedRawFieldCount,
        COUNT_BIG(CASE WHEN e.HasTypedField = 1 THEN 1 END) AS TypedFieldCount,
        COUNT_BIG(CASE WHEN e.IsCompared = 1 THEN 1 END) AS ComparedFieldCount,
        COUNT_BIG(CASE WHEN e.IsNumericEligible = 1 THEN 1 END) AS NumericEligibleFieldCount,
        COUNT_BIG(CASE WHEN e.IsActualPrecisionMismatch = 1 THEN 1 END) AS ActualPrecisionMismatchCount,
        COUNT_BIG(CASE WHEN e.IsClassificationMismatch = 1 THEN 1 END) AS ClassificationMismatchCount,
        COUNT_BIG(CASE WHEN e.IsNullOrSidecarMismatch = 1 THEN 1 END) AS NullOrSidecarMismatchCount,
        COUNT_BIG(CASE WHEN e.IsSourceTextMismatch = 1 THEN 1 END) AS SourceTextMismatchCount,
        COUNT_BIG(CASE WHEN e.IsPositionMismatch = 1 THEN 1 END) AS PositionMismatchCount,
        COUNT_BIG(CASE WHEN e.IsRawWorksheetMappingMismatch = 1 OR e.IsSourceVersionMismatch = 1 OR e.IsRawSourceVersionMismatch = 1 OR e.IsRowLineageMismatch = 1 THEN 1 END) AS LineageMismatchCount,
        COUNT_BIG(CASE WHEN e.IsSourcePresenceMismatch = 1 THEN 1 END) AS SourcePresenceMismatchCount,
        COUNT_BIG(CASE WHEN e.IsHistorical51310FalsePositive = 1 THEN 1 END) AS Historical51310FalsePositiveCount,
        (SELECT COUNT_BIG(*) FROM FailureCandidates) AS FailureCategoryRowCount
    FROM ComputedEvidence AS e
), SummaryCategory AS
(
    SELECT c.FailureCategory, COUNT_BIG(f.FailureCategory) AS FailureCount
    FROM FailureCategoryList AS c
    LEFT JOIN FailureCandidates AS f
      ON f.FailureCategory = c.FailureCategory
    GROUP BY c.FailureCategory
), SummaryVersion AS
(
    SELECT COALESCE(e.RawSourceVersionCode,e.TypedSourceVersionCode) AS SourceVersionCode,
           COUNT_BIG(CASE WHEN e.HasExpectedRawField = 1 THEN 1 END) AS ExpectedRawFieldCount,
           COUNT_BIG(CASE WHEN e.HasTypedField = 1 THEN 1 END) AS TypedFieldCount,
           COUNT_BIG(CASE WHEN e.IsCompared = 1 THEN 1 END) AS ComparedFieldCount,
           COUNT_BIG(CASE WHEN e.IsNumericEligible = 1 THEN 1 END) AS NumericEligibleFieldCount,
           COUNT_BIG(CASE WHEN e.IsActualPrecisionMismatch = 1 THEN 1 END) AS ActualPrecisionMismatchCount,
           COUNT_BIG(CASE WHEN e.IsClassificationMismatch = 1 THEN 1 END) AS ClassificationMismatchCount,
           COUNT_BIG(CASE WHEN e.IsNullOrSidecarMismatch = 1 THEN 1 END) AS NullOrSidecarMismatchCount,
           COUNT_BIG(CASE WHEN e.IsSourceTextMismatch = 1 THEN 1 END) AS SourceTextMismatchCount,
           COUNT_BIG(CASE WHEN e.IsRawWorksheetMappingMismatch = 1 OR e.IsSourceVersionMismatch = 1 OR e.IsRawSourceVersionMismatch = 1 OR e.IsRowLineageMismatch = 1 THEN 1 END) AS LineageMismatchCount,
           COUNT_BIG(CASE WHEN e.IsSourcePresenceMismatch = 1 THEN 1 END) AS SourcePresenceMismatchCount,
           COUNT_BIG(CASE WHEN e.IsHistorical51310FalsePositive = 1 THEN 1 END) AS Historical51310FalsePositiveCount,
           (SELECT COUNT_BIG(*) FROM FailureCandidates AS f WHERE COALESCE(f.RawSourceVersionCode,f.TypedSourceVersionCode) = COALESCE(e.RawSourceVersionCode,e.TypedSourceVersionCode)) AS FailureCount
    FROM ComputedEvidence AS e
    GROUP BY COALESCE(e.RawSourceVersionCode,e.TypedSourceVersionCode)
), SummaryWorksheet AS
(
    SELECT COALESCE(e.RawSourceVersionCode,e.TypedSourceVersionCode) AS SourceVersionCode,
           COALESCE(e.ExpectedWorksheetName,e.TypedWorksheetName) AS WorksheetName,
           COUNT_BIG(CASE WHEN e.HasExpectedRawField = 1 THEN 1 END) AS ExpectedRawFieldCount,
           COUNT_BIG(CASE WHEN e.HasTypedField = 1 THEN 1 END) AS TypedFieldCount,
           COUNT_BIG(CASE WHEN e.IsCompared = 1 THEN 1 END) AS ComparedFieldCount,
           COUNT_BIG(CASE WHEN e.IsNumericEligible = 1 THEN 1 END) AS NumericEligibleFieldCount,
           COUNT_BIG(CASE WHEN e.IsActualPrecisionMismatch = 1 THEN 1 END) AS ActualPrecisionMismatchCount,
           COUNT_BIG(CASE WHEN e.IsClassificationMismatch = 1 THEN 1 END) AS ClassificationMismatchCount,
           COUNT_BIG(CASE WHEN e.IsNullOrSidecarMismatch = 1 THEN 1 END) AS NullOrSidecarMismatchCount,
           COUNT_BIG(CASE WHEN e.IsSourceTextMismatch = 1 THEN 1 END) AS SourceTextMismatchCount,
           COUNT_BIG(CASE WHEN e.IsRawWorksheetMappingMismatch = 1 OR e.IsSourceVersionMismatch = 1 OR e.IsRawSourceVersionMismatch = 1 OR e.IsRowLineageMismatch = 1 THEN 1 END) AS LineageMismatchCount,
           COUNT_BIG(CASE WHEN e.IsSourcePresenceMismatch = 1 THEN 1 END) AS SourcePresenceMismatchCount,
           COUNT_BIG(CASE WHEN e.IsHistorical51310FalsePositive = 1 THEN 1 END) AS Historical51310FalsePositiveCount,
           (SELECT COUNT_BIG(*) FROM FailureCandidates AS f WHERE COALESCE(f.RawSourceVersionCode,f.TypedSourceVersionCode) = COALESCE(e.RawSourceVersionCode,e.TypedSourceVersionCode) AND COALESCE(f.ExpectedWorksheetName,f.TypedWorksheetName) = COALESCE(e.ExpectedWorksheetName,e.TypedWorksheetName)) AS FailureCount
    FROM ComputedEvidence AS e
    GROUP BY COALESCE(e.RawSourceVersionCode,e.TypedSourceVersionCode),
             COALESCE(e.ExpectedWorksheetName,e.TypedWorksheetName)
), RepresentativeFailures AS
(
    SELECT f.*,
           ROW_NUMBER() OVER
           (
             PARTITION BY f.FailureCategory
             ORDER BY f.SourceFileId, f.SourceWorksheetId, f.SourceRowNumber, f.SourceColumnOrdinal
           ) AS RepresentativeOrdinal
    FROM FailureCandidates AS f
)
SELECT x.ResultKind, x.FailureCategory, x.FailureCount,
       x.ExpectedRawFieldCount, x.TypedFieldCount, x.ComparedFieldCount,
       x.NumericEligibleFieldCount, x.ActualPrecisionMismatchCount,
       x.ClassificationMismatchCount, x.NullOrSidecarMismatchCount,
       x.SourceTextMismatchCount, x.SourcePresenceMismatchCount,
       x.PositionMismatchCount, x.LineageMismatchCount,
       x.Historical51310FalsePositiveCount,
       x.SourceFileId, x.SourceWorksheetId, x.SourceVersionCode,
       x.WorksheetName, x.SourceRowNumber, x.SourceColumnOrdinal,
       x.OriginalRawText, x.TypedOriginalText, x.SourceValueDisposition,
       x.IndependentSourceDisposition, x.StoredNumericSidecar,
       x.IndependentlyParsedNumeric, x.NumericTargetType, x.FailureReason
FROM
(
    SELECT CONVERT(varchar(32),N'SUMMARY_TOTAL') AS ResultKind,
           CONVERT(varchar(80),N'ALL') AS FailureCategory,
           s.FailureCategoryRowCount AS FailureCount,
           s.ExpectedRawFieldCount, s.TypedFieldCount, s.ComparedFieldCount,
           s.NumericEligibleFieldCount, s.ActualPrecisionMismatchCount,
           s.ClassificationMismatchCount, s.NullOrSidecarMismatchCount,
           s.SourceTextMismatchCount,
            s.SourcePresenceMismatchCount AS SourcePresenceMismatchCount,
           s.PositionMismatchCount, s.LineageMismatchCount,
           s.Historical51310FalsePositiveCount,
           CONVERT(bigint,NULL) AS SourceFileId, CONVERT(bigint,NULL) AS SourceWorksheetId,
           CONVERT(varchar(7),NULL) AS SourceVersionCode,
           CONVERT(nvarchar(255),NULL) AS WorksheetName,
           CONVERT(int,NULL) AS SourceRowNumber, CONVERT(tinyint,NULL) AS SourceColumnOrdinal,
           CONVERT(nvarchar(max),NULL) AS OriginalRawText,
           CONVERT(nvarchar(max),NULL) AS TypedOriginalText,
           CONVERT(varchar(24),NULL) AS SourceValueDisposition,
           CONVERT(varchar(24),NULL) AS IndependentSourceDisposition,
           CONVERT(decimal(38,17),NULL) AS StoredNumericSidecar,
           CONVERT(decimal(38,17),NULL) AS IndependentlyParsedNumeric,
           CONVERT(nvarchar(32),N'decimal(38,17)') AS NumericTargetType,
           CONVERT(nvarchar(400),N'Complete counts; DETAIL rows are limited to 25 representative rows per failure category.') AS FailureReason
    FROM SummaryTotal AS s

    UNION ALL

    SELECT CONVERT(varchar(32),N'SUMMARY_BY_CATEGORY'), c.FailureCategory, c.FailureCount,
           CONVERT(bigint,NULL),CONVERT(bigint,NULL),CONVERT(bigint,NULL),CONVERT(bigint,NULL),
           CONVERT(bigint,NULL),CONVERT(bigint,NULL),CONVERT(bigint,NULL),CONVERT(bigint,NULL),
           CONVERT(bigint,NULL),CONVERT(bigint,NULL),CONVERT(bigint,NULL),CONVERT(bigint,NULL),
           CONVERT(bigint,NULL),CONVERT(bigint,NULL),CONVERT(varchar(7),NULL),CONVERT(nvarchar(255),NULL),
           CONVERT(int,NULL),CONVERT(tinyint,NULL),CONVERT(nvarchar(max),NULL),CONVERT(nvarchar(max),NULL),
           CONVERT(varchar(24),NULL),CONVERT(varchar(24),NULL),CONVERT(decimal(38,17),NULL),CONVERT(decimal(38,17),NULL),
           CONVERT(nvarchar(32),N'decimal(38,17)'),CONVERT(nvarchar(400),N'Complete count for this category; zero is reported explicitly when no violation exists.')
    FROM SummaryCategory AS c

    UNION ALL

    SELECT CONVERT(varchar(32),N'SUMMARY_BY_SOURCE_VERSION'),CONVERT(varchar(80),N'ALL'),v.FailureCount,
           v.ExpectedRawFieldCount,v.TypedFieldCount,v.ComparedFieldCount,v.NumericEligibleFieldCount,
           v.ActualPrecisionMismatchCount,v.ClassificationMismatchCount,v.NullOrSidecarMismatchCount,
           v.SourceTextMismatchCount,v.SourcePresenceMismatchCount,CONVERT(bigint,NULL),v.LineageMismatchCount,
           v.Historical51310FalsePositiveCount,
           CONVERT(bigint,NULL),CONVERT(bigint,NULL),v.SourceVersionCode,CONVERT(nvarchar(255),NULL),
           CONVERT(int,NULL),CONVERT(tinyint,NULL),CONVERT(nvarchar(max),NULL),CONVERT(nvarchar(max),NULL),
           CONVERT(varchar(24),NULL),CONVERT(varchar(24),NULL),CONVERT(decimal(38,17),NULL),CONVERT(decimal(38,17),NULL),
           CONVERT(nvarchar(32),N'decimal(38,17)'),CONVERT(nvarchar(400),N'Complete counts for this source version.')
    FROM SummaryVersion AS v

    UNION ALL

    SELECT CONVERT(varchar(32),N'SUMMARY_BY_WORKSHEET'),CONVERT(varchar(80),N'ALL'),w.FailureCount,
           w.ExpectedRawFieldCount,w.TypedFieldCount,w.ComparedFieldCount,w.NumericEligibleFieldCount,
           w.ActualPrecisionMismatchCount,w.ClassificationMismatchCount,w.NullOrSidecarMismatchCount,
           w.SourceTextMismatchCount,w.SourcePresenceMismatchCount,CONVERT(bigint,NULL),w.LineageMismatchCount,
           w.Historical51310FalsePositiveCount,
           CONVERT(bigint,NULL),CONVERT(bigint,NULL),w.SourceVersionCode,w.WorksheetName,
           CONVERT(int,NULL),CONVERT(tinyint,NULL),CONVERT(nvarchar(max),NULL),CONVERT(nvarchar(max),NULL),
           CONVERT(varchar(24),NULL),CONVERT(varchar(24),NULL),CONVERT(decimal(38,17),NULL),CONVERT(decimal(38,17),NULL),
           CONVERT(nvarchar(32),N'decimal(38,17)'),CONVERT(nvarchar(400),N'Complete counts for this source version and worksheet.')
    FROM SummaryWorksheet AS w

    UNION ALL

    SELECT CONVERT(varchar(32),N'DETAIL'),f.FailureCategory,CONVERT(bigint,NULL),
           CONVERT(bigint,NULL),CONVERT(bigint,NULL),CONVERT(bigint,NULL),CONVERT(bigint,NULL),
           CONVERT(bigint,NULL),CONVERT(bigint,NULL),CONVERT(bigint,NULL),CONVERT(bigint,NULL),
           CONVERT(bigint,NULL),CONVERT(bigint,NULL),CONVERT(bigint,NULL),CONVERT(bigint,NULL),
           f.SourceFileId,f.SourceWorksheetId,COALESCE(f.RawSourceVersionCode,f.TypedSourceVersionCode),
           COALESCE(f.ExpectedWorksheetName,f.TypedWorksheetName),f.SourceRowNumber,f.SourceColumnOrdinal,
           CONVERT(nvarchar(max),f.OriginalRawText),CONVERT(nvarchar(max),f.TypedOriginalText),
           f.SourceValueDisposition,f.IndependentSourceDisposition,f.StoredNumericSidecar,
           f.IndependentlyParsedNumeric,
           CASE WHEN f.TargetPrecision IS NULL OR f.TargetScale IS NULL THEN N'MISSING'
                ELSE N'decimal(' + CONVERT(nvarchar(3),f.TargetPrecision) + N',' + CONVERT(nvarchar(3),f.TargetScale) + N')' END,
           f.FailureReason
    FROM RepresentativeFailures AS f
    WHERE f.RepresentativeOrdinal <= 25
) AS x
ORDER BY CASE x.ResultKind WHEN 'SUMMARY_TOTAL' THEN 1 WHEN 'SUMMARY_BY_CATEGORY' THEN 2
                           WHEN 'SUMMARY_BY_SOURCE_VERSION' THEN 3 WHEN 'SUMMARY_BY_WORKSHEET' THEN 4 ELSE 5 END,
         x.FailureCategory, x.SourceVersionCode, x.WorksheetName,
         x.SourceFileId, x.SourceWorksheetId, x.SourceRowNumber, x.SourceColumnOrdinal;
