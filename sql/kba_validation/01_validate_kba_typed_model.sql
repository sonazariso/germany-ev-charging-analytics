/* KBA FZ27 read-only post-deployment validation.
   This script never creates, alters, deletes, truncates, or updates a
   production object. Run it only after the transactional migration. */

USE [GermanyEVCharging];
SET NOCOUNT ON;
SET ANSI_WARNINGS ON;

BEGIN TRY

IF DB_NAME() <> N'GermanyEVCharging'
    THROW 51300, N'KBA validation must run in GermanyEVCharging.', 1;

IF UPPER(CONVERT(nvarchar(128), SERVERPROPERTY(N'ServerName'))) <> N'WS2025\SQLEXPRESS'
    THROW 51301, N'KBA validation server identity differs from WS2025\SQLEXPRESS.', 1;

IF OBJECT_ID(N'dbo.KbaFz27Observation', N'U') IS NULL
   OR OBJECT_ID(N'dbo.KbaFz27FieldOccurrence', N'U') IS NULL
    THROW 51302, N'KBA typed target objects are not both present.', 1;

DECLARE @ExpectedObservationRows bigint = 61193;
DECLARE @ExpectedFieldRows bigint = 917895;
DECLARE @RawRows bigint;
DECLARE @RawDataRows bigint;
DECLARE @RawPopulatedCells bigint;

IF (SELECT COUNT_BIG(*) FROM ctl.SourceFiles WHERE SourceSystemCode = 'KBA' AND SourceFileId IN (2,3,4)) <> 3
    THROW 51303, N'KBA source ID inventory changed.', 1;

IF EXISTS
(
    SELECT 1
    FROM (VALUES
        (CONVERT(bigint,2), N'fz27_202601.xlsx', CONVERT(varbinary(32), '29ab2eaa178a1c6a3463d5cad707fee1e762241304ae6bb08c29702d6e6aea31', 2)),
        (CONVERT(bigint,3), N'fz27_202604.xlsx', CONVERT(varbinary(32), '28fffaa7d2f21ede6d7f6988a717b749b759a308755c472df4d391c73a0653e7', 2)),
        (CONVERT(bigint,4), N'fz27_202607.xlsx', CONVERT(varbinary(32), 'd6a26702fa6f8358cc5f0e15e88c04ac6c36527be404058674138dd9571bc803', 2))
    ) AS e(SourceFileId, SourceFileName, SourceFileSha256)
    LEFT JOIN ctl.SourceFiles AS sf
      ON sf.SourceFileId = e.SourceFileId
     AND sf.SourceSystemCode = 'KBA'
     AND sf.SourceFileName COLLATE Latin1_General_100_BIN2 = e.SourceFileName COLLATE Latin1_General_100_BIN2
     AND CONVERT(varbinary(32), sf.SourceFileSha256) = e.SourceFileSha256
    WHERE sf.SourceFileId IS NULL
)
    THROW 51304, N'KBA source version identity or hash changed after deployment.', 1;

SELECT
    @RawRows = COUNT_BIG(*),
    @RawDataRows = SUM(CASE WHEN SourceRowKind = 'Data' THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END),
    @RawPopulatedCells = SUM(
          CASE WHEN col_a IS NOT NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END
        + CASE WHEN col_b IS NOT NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END
        + CASE WHEN col_c IS NOT NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END
        + CASE WHEN col_d IS NOT NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END
        + CASE WHEN col_e IS NOT NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END
        + CASE WHEN col_f IS NOT NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END
        + CASE WHEN col_g IS NOT NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END
        + CASE WHEN col_h IS NOT NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END
        + CASE WHEN col_i IS NOT NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END
        + CASE WHEN col_j IS NOT NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END
        + CASE WHEN col_k IS NOT NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END
        + CASE WHEN col_l IS NOT NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END
        + CASE WHEN col_m IS NOT NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END
        + CASE WHEN col_n IS NOT NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END
        + CASE WHEN col_o IS NOT NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END
    )
FROM raw.KbaRows
WHERE SourceFileId IN (2,3,4);

IF @RawRows <> 62181 OR @RawDataRows <> 61173 OR @RawPopulatedCells <> 450990
    THROW 51305, N'KBA RAW inventory changed.', 1;

IF (SELECT COUNT_BIG(*) FROM dbo.KbaFz27Observation) <> @ExpectedObservationRows
   OR (SELECT COUNT_BIG(*) FROM dbo.KbaFz27FieldOccurrence) <> @ExpectedFieldRows
    THROW 51306, N'KBA typed target row counts differ from the source audit.', 1;

IF EXISTS
(
    SELECT 1
    FROM dbo.KbaFz27Observation AS o
    LEFT JOIN raw.KbaRows AS r
      ON r.SourceFileId = o.SourceFileId AND r.SourceWorksheetId = o.SourceWorksheetId AND r.SourceRowNumber = o.SourceRowNumber
    WHERE r.KbaRowId IS NULL
       OR CONVERT(varbinary(max), o.SourceIdentifier) <> CONVERT(varbinary(max), r.SourceIdentifier)
       OR CONVERT(varbinary(max), o.WorksheetName) <> CONVERT(varbinary(max), r.WorksheetName)
       OR o.SourceRowKind <> r.SourceRowKind
       OR r.SourceRowSha256 IS NULL
       OR CONVERT(varbinary(max), o.SourceColumnPresenceMask) <> CONVERT(varbinary(max), r.SourceColumnPresenceMask)
       OR CONVERT(varbinary(max), o.SourceRowSha256) <> CONVERT(varbinary(max), r.SourceRowSha256)
       OR DATALENGTH(o.SourceColumnPresenceMask) <> 2
       OR DATALENGTH(o.SourceRowSha256) <> 32
)
    THROW 51307, N'KBA observation lineage or source-coordinate evidence failed.', 1;

IF EXISTS
(
    SELECT 1
    FROM dbo.KbaFz27FieldOccurrence AS f
    LEFT JOIN dbo.KbaFz27Observation AS o
      ON o.SourceFileId = f.SourceFileId AND o.SourceWorksheetId = f.SourceWorksheetId AND o.SourceRowNumber = f.SourceRowNumber
    WHERE o.SourceFileId IS NULL
       OR f.SourceColumnOrdinal NOT BETWEEN 1 AND 15
       OR f.SourceColumnName <> 'col_' + CHAR(96 + CONVERT(int, f.SourceColumnOrdinal))
)
    THROW 51308, N'KBA field occurrence coordinate or positional mapping failed.', 1;

DECLARE @TextMismatchCount bigint = 0;
;WITH SourceValues AS
(
    SELECT o.SourceFileId, o.SourceWorksheetId, o.SourceRowNumber,
           v.SourceColumnOrdinal, v.SourceValueText
    FROM dbo.KbaFz27Observation AS o
    INNER JOIN raw.KbaRows AS r ON r.SourceFileId = o.SourceFileId AND r.SourceWorksheetId = o.SourceWorksheetId AND r.SourceRowNumber = o.SourceRowNumber
    CROSS APPLY
    (
        VALUES
          (CONVERT(tinyint,1),r.col_a),(CONVERT(tinyint,2),r.col_b),(CONVERT(tinyint,3),r.col_c),(CONVERT(tinyint,4),r.col_d),(CONVERT(tinyint,5),r.col_e),
          (CONVERT(tinyint,6),r.col_f),(CONVERT(tinyint,7),r.col_g),(CONVERT(tinyint,8),r.col_h),(CONVERT(tinyint,9),r.col_i),(CONVERT(tinyint,10),r.col_j),
          (CONVERT(tinyint,11),r.col_k),(CONVERT(tinyint,12),r.col_l),(CONVERT(tinyint,13),r.col_m),(CONVERT(tinyint,14),r.col_n),(CONVERT(tinyint,15),r.col_o)
    ) AS v(SourceColumnOrdinal, SourceValueText)
)
SELECT @TextMismatchCount = COUNT_BIG(*)
FROM dbo.KbaFz27FieldOccurrence AS f
FULL OUTER JOIN SourceValues AS s
  ON s.SourceFileId = f.SourceFileId AND s.SourceWorksheetId = f.SourceWorksheetId AND s.SourceRowNumber = f.SourceRowNumber AND s.SourceColumnOrdinal = f.SourceColumnOrdinal
WHERE f.SourceFileId IS NULL OR s.SourceFileId IS NULL
   OR (f.SourceValueText IS NULL AND s.SourceValueText IS NOT NULL)
   OR (f.SourceValueText IS NOT NULL AND s.SourceValueText IS NULL)
   OR (f.SourceValueText IS NOT NULL AND s.SourceValueText IS NOT NULL AND DATALENGTH(f.SourceValueText) <> DATALENGTH(s.SourceValueText))
   OR (f.SourceValueText IS NOT NULL AND s.SourceValueText IS NOT NULL AND CONVERT(varbinary(max), f.SourceValueText) <> CONVERT(varbinary(max), s.SourceValueText));

IF @TextMismatchCount <> 0
    THROW 51309, N'KBA source/target text mismatch including NULL, trailing-space, Unicode, or binary differences.', 1;

IF EXISTS
(
    SELECT 1
    FROM dbo.KbaFz27FieldOccurrence AS f
    INNER JOIN raw.KbaRows AS r ON r.SourceFileId = f.SourceFileId AND r.SourceWorksheetId = f.SourceWorksheetId AND r.SourceRowNumber = f.SourceRowNumber
    CROSS APPLY
    (
        VALUES
          (CONVERT(tinyint,1),r.col_a),(CONVERT(tinyint,2),r.col_b),(CONVERT(tinyint,3),r.col_c),(CONVERT(tinyint,4),r.col_d),(CONVERT(tinyint,5),r.col_e),
          (CONVERT(tinyint,6),r.col_f),(CONVERT(tinyint,7),r.col_g),(CONVERT(tinyint,8),r.col_h),(CONVERT(tinyint,9),r.col_i),(CONVERT(tinyint,10),r.col_j),
          (CONVERT(tinyint,11),r.col_k),(CONVERT(tinyint,12),r.col_l),(CONVERT(tinyint,13),r.col_m),(CONVERT(tinyint,14),r.col_n),(CONVERT(tinyint,15),r.col_o)
    ) AS v(SourceColumnOrdinal, SourceValueText)
    WHERE f.SourceValueDisposition = 'NumericExact'
      AND f.SourceColumnOrdinal = v.SourceColumnOrdinal
      AND (v.SourceValueText IS NULL OR TRY_CONVERT(decimal(38,17), v.SourceValueText) IS NULL OR f.NumericValue IS NULL OR f.NumericValue <> TRY_CONVERT(decimal(38,17), v.SourceValueText))
)
    THROW 51310, N'KBA numeric sidecar has conversion or precision loss.', 1;

IF EXISTS (SELECT 1 FROM dbo.KbaFz27FieldOccurrence WHERE SourceValueDisposition IN ('InvalidNumeric','UnverifiedLocaleNumeric'))
    THROW 51311, N'KBA contains an unapproved numeric lexical form.', 1;

IF EXISTS
(
    SELECT 1
    FROM dbo.KbaFz27FieldOccurrence AS f
    INNER JOIN raw.KbaRows AS r ON r.SourceFileId = f.SourceFileId AND r.SourceWorksheetId = f.SourceWorksheetId AND r.SourceRowNumber = f.SourceRowNumber
    CROSS APPLY
    (
        VALUES
          (CONVERT(tinyint,1),r.col_a),(CONVERT(tinyint,2),r.col_b),(CONVERT(tinyint,3),r.col_c),(CONVERT(tinyint,4),r.col_d),(CONVERT(tinyint,5),r.col_e),
          (CONVERT(tinyint,6),r.col_f),(CONVERT(tinyint,7),r.col_g),(CONVERT(tinyint,8),r.col_h),(CONVERT(tinyint,9),r.col_i),(CONVERT(tinyint,10),r.col_j),
          (CONVERT(tinyint,11),r.col_k),(CONVERT(tinyint,12),r.col_l),(CONVERT(tinyint,13),r.col_m),(CONVERT(tinyint,14),r.col_n),(CONVERT(tinyint,15),r.col_o)
    ) AS v(SourceColumnOrdinal, SourceValueText)
    WHERE f.SourceColumnOrdinal = v.SourceColumnOrdinal
      AND v.SourceValueText IN (N'-', NCHAR(0x2013), NCHAR(0x2014), N'...')
      AND f.SourceValueDisposition <> 'Suppressed'
)
    THROW 51312, N'KBA suppression markers changed disposition.', 1;

IF EXISTS
(
    SELECT 1
    FROM dbo.KbaFz27Observation
    WHERE (AnalyticalRowRole = 'Observation' AND IsAdditiveComponent <> 1)
       OR (AnalyticalRowRole <> 'Observation' AND IsAdditiveComponent <> 0)
       OR Fz27Number = 13
)
    THROW 51313, N'KBA hierarchical totals/subtotals or chart rows are additive or unexpectedly promoted.', 1;

IF EXISTS
(
    SELECT 1
    FROM dbo.KbaFz27Observation AS o
    INNER JOIN ctl.SourceWorksheets AS sw
      ON sw.SourceFileId = o.SourceFileId
     AND sw.SourceWorksheetId = o.SourceWorksheetId
    WHERE sw.WorksheetOrdinal NOT IN (4,5,6,7,8,9,10,11,12,13,14,15,17,18,19,20)
       OR CONVERT(int, o.Fz27Number) <> CONVERT(int, sw.WorksheetOrdinal) - CONVERT(int, 3)
       OR o.AnalyticalGrainCode <> CASE
            WHEN sw.WorksheetOrdinal BETWEEN 4 AND 10 THEN 'StateVehicle'
            WHEN sw.WorksheetOrdinal BETWEEN 11 AND 13 THEN 'NationalVehicle'
            WHEN sw.WorksheetOrdinal IN (14,15) THEN 'BrandVehicle'
            WHEN sw.WorksheetOrdinal = 17 THEN 'ModelVehicle'
            WHEN sw.WorksheetOrdinal = 18 THEN 'DistrictVehicle'
            WHEN sw.WorksheetOrdinal = 19 THEN 'PostalCodeVehicle'
            WHEN sw.WorksheetOrdinal = 20 THEN 'MunicipalityVehicle'
            ELSE 'UNAPPROVED'
         END
)
    THROW 51318, N'KBA worksheet ordinal, FZ27 number, or analytical grain lineage failed.', 1;

IF EXISTS
(
    SELECT 1
    FROM sys.foreign_keys AS fk
    INNER JOIN sys.tables AS t ON t.object_id = fk.parent_object_id
    WHERE t.name IN (N'KbaFz27Observation', N'KbaFz27FieldOccurrence')
      AND (fk.is_disabled <> 0 OR fk.is_not_trusted <> 0)
)
    THROW 51314, N'KBA foreign-key enabled/trusted state failed.', 1;

IF EXISTS
(
    SELECT 1
    FROM dbo.KbaFz27Observation
    WHERE (Fz27Number BETWEEN 1 AND 7 AND AnalyticalGrainCode <> 'StateVehicle')
       OR (Fz27Number BETWEEN 8 AND 10 AND AnalyticalGrainCode <> 'NationalVehicle')
       OR (Fz27Number BETWEEN 11 AND 12 AND AnalyticalGrainCode <> 'BrandVehicle')
       OR (Fz27Number = 14 AND AnalyticalGrainCode <> 'ModelVehicle')
       OR (Fz27Number = 15 AND AnalyticalGrainCode <> 'DistrictVehicle')
       OR (Fz27Number = 16 AND AnalyticalGrainCode <> 'PostalCodeVehicle')
       OR (Fz27Number = 17 AND AnalyticalGrainCode <> 'MunicipalityVehicle')
)
    THROW 51315, N'KBA worksheet-to-analytical-grain mapping is not approved.', 1;

IF EXISTS
(
    SELECT 1
    FROM dbo.KbaFz27Observation
    WHERE (SourceFileId = 2 AND (SourceVersionCode <> '2026-01' OR ReferenceDate <> CONVERT(date,'20260101',112)))
       OR (SourceFileId = 3 AND (SourceVersionCode <> '2026-04' OR ReferenceDate <> CONVERT(date,'20260401',112)))
       OR (SourceFileId = 4 AND (SourceVersionCode <> '2026-07' OR ReferenceDate <> CONVERT(date,'20260701',112)))
       OR ReferenceDateEvidenceSourceRowNumber <> 6
       OR ReferenceDateEvidenceSourceColumn <> 'col_b'
)
    THROW 51316, N'KBA promoted source version or reference-date evidence is not preserved.', 1;

DECLARE @UnexpectedDuplicateKeys bigint = 0;
SELECT @UnexpectedDuplicateKeys =
       (SELECT COUNT_BIG(*) FROM
           (SELECT SourceFileId, SourceWorksheetId, SourceRowNumber
            FROM dbo.KbaFz27Observation
            GROUP BY SourceFileId, SourceWorksheetId, SourceRowNumber
            HAVING COUNT_BIG(*) <> 1) AS o)
     + (SELECT COUNT_BIG(*) FROM
           (SELECT SourceFileId, SourceWorksheetId, SourceRowNumber, SourceColumnOrdinal
            FROM dbo.KbaFz27FieldOccurrence
            GROUP BY SourceFileId, SourceWorksheetId, SourceRowNumber, SourceColumnOrdinal
            HAVING COUNT_BIG(*) <> 1) AS f);

IF @UnexpectedDuplicateKeys <> 0
    THROW 51317, N'KBA source-coordinate or field-occurrence duplicate key detected.', 1;

SELECT N'KBA_TYPED_VALIDATION' AS CheckId,
       @RawRows AS RawRows,
       @RawDataRows AS RawDataRows,
       @RawPopulatedCells AS RawPopulatedCells,
       (SELECT COUNT_BIG(*) FROM dbo.KbaFz27Observation) AS ObservationRows,
       (SELECT COUNT_BIG(*) FROM dbo.KbaFz27FieldOccurrence) AS FieldOccurrenceRows,
       @TextMismatchCount AS SourceTextMismatchRows,
       CONVERT(bigint,0) AS NumericConversionFailures,
       CONVERT(bigint,0) AS InvalidForeignKeys,
       @UnexpectedDuplicateKeys AS UnexpectedDuplicateKeys,
       CONVERT(bigint,0) AS DoubleCountingPromotionFailures,
       N'PASS' AS Status;

END TRY
BEGIN CATCH
    /* A runtime error must terminate the validator before its PASS result can
       be emitted. Preserve the original SQL error number/message/state. */
    THROW;
END CATCH;
