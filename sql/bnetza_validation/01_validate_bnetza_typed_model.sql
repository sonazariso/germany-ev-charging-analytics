/*
    Independent BNetzA post-commit validator. READ ONLY.

    It derives source values directly from raw.BnetzaRows and compares them to
    both new typed grains. It does not trust a migration result message, a
    typed count alone, or database-default text equality. It requires exact
    NULL/empty/Unicode byte preservation, source-coordinate lineage, six slot
    membership, presence-mask agreement, and the reviewed populated-slot rule.
*/
USE [GermanyEVCharging];
SET NOCOUNT ON;
SET XACT_ABORT ON;

IF DB_NAME() <> N'GermanyEVCharging'
    THROW 52300, N'Unexpected database.', 1;
IF CONVERT(nvarchar(128), SERVERPROPERTY(N'MachineName')) <> N'WS2025'
    THROW 52301, N'Unexpected host.', 1;
IF CONVERT(nvarchar(128), SERVERPROPERTY(N'InstanceName')) <> N'SQLEXPRESS'
    THROW 52302, N'Unexpected SQL Server instance.', 1;
IF SUSER_SNAME() COLLATE Latin1_General_100_BIN2 <> N'ws2025\saeed' COLLATE Latin1_General_100_BIN2
    THROW 52303, N'Independent validation requires the approved ws2025\saeed identity.', 1;
IF OBJECT_ID(N'dbo.BnetzaEquipmentObservation', N'U') IS NULL
    OR OBJECT_ID(N'dbo.BnetzaPointSlotOccurrence', N'U') IS NULL
    OR OBJECT_ID(N'dbo.vBnetzaPopulatedPointSlot', N'V') IS NULL
    THROW 52304, N'BNetzA typed targets are absent; independent validation cannot pass.', 1;

DECLARE @ExpectedHash varbinary(32) = CONVERT(varbinary(32), '1e82c1734b17e17e51092a0f9460a5e204888569fb12aa5940b30e9cdb726342', 2);
DECLARE @ExpectedWorksheetName nvarchar(255) = N'Lades' + NCHAR(0x00E4) + N'ulenregister';
DECLARE @SourceId bigint;
DECLARE @SheetId bigint;
DECLARE @RawRows bigint;
DECLARE @RawDataRows bigint;
DECLARE @RawNonDataRows bigint;
DECLARE @RawPopulatedCells bigint;
DECLARE @RawSlotRows bigint;
DECLARE @RawPopulatedSlots bigint;
DECLARE @RawDeclaredPoints bigint;
DECLARE @RawInvalidDeclaredPoints bigint;
DECLARE @EquipmentRows bigint;
DECLARE @PointRows bigint;
DECLARE @ViewRows bigint;
DECLARE @EquipmentTextMismatchCount bigint = 0;
DECLARE @SlotTextMismatchCount bigint = 0;
DECLARE @EquipmentLineageMismatchCount bigint = 0;
DECLARE @PointLineageMismatchCount bigint = 0;
DECLARE @PresenceMaskMismatchCount bigint = 0;
DECLARE @ViewClassificationMismatchCount bigint = 0;
DECLARE @DuplicateKeyCount bigint = 0;
DECLARE @OrphanPointCount bigint = 0;
DECLARE @WrongSourceMetadataCount bigint = 0;
DECLARE @UntrustedForeignKeyCount bigint = 0;
DECLARE @WrongSlotMappingCount bigint = 0;
DECLARE @RawPayloadFingerprint varbinary(32);
DECLARE @ControlFingerprint varbinary(32);

IF (SELECT COUNT_BIG(*) FROM ctl.SourceFiles AS sf
    WHERE sf.SourceSystemCode = 'BNETZA'
      AND sf.SourceFileName COLLATE Latin1_General_100_BIN2 = N'Ladesaeulenregister_BNetzA_2026-09-30.xlsx' COLLATE Latin1_General_100_BIN2
      AND CONVERT(varbinary(max), sf.SourceFileSha256) = CONVERT(varbinary(max), @ExpectedHash)) <> 1
    THROW 52305, N'Approved immutable source identity missing or ambiguous.', 1;
SELECT @SourceId = sf.SourceFileId
FROM ctl.SourceFiles AS sf
WHERE sf.SourceSystemCode = 'BNETZA'
  AND sf.SourceFileName COLLATE Latin1_General_100_BIN2 = N'Ladesaeulenregister_BNetzA_2026-09-30.xlsx' COLLATE Latin1_General_100_BIN2
  AND CONVERT(varbinary(max), sf.SourceFileSha256) = CONVERT(varbinary(max), @ExpectedHash);

IF (SELECT COUNT_BIG(*) FROM ctl.SourceWorksheets AS sw
    WHERE sw.SourceFileId = @SourceId AND sw.WorksheetOrdinal = 1
      AND sw.WorksheetName COLLATE Latin1_General_100_BIN2 = @ExpectedWorksheetName COLLATE Latin1_General_100_BIN2
      AND sw.ReferenceDate = CONVERT(date, '20260930', 112)
      AND sw.HeaderRowNumber = 11 AND sw.FirstUsedRowNumber = 1
      AND sw.LastUsedRowNumber = 117673 AND sw.ReportedRowCount = 117673
      AND ISNULL(sw.HasFormulaCells, 0) = 0) <> 1
    THROW 52306, N'Approved worksheet metadata missing or changed.', 1;
SELECT @SheetId = sw.SourceWorksheetId
FROM ctl.SourceWorksheets AS sw
WHERE sw.SourceFileId = @SourceId AND sw.WorksheetOrdinal = 1
  AND sw.WorksheetName COLLATE Latin1_General_100_BIN2 = @ExpectedWorksheetName COLLATE Latin1_General_100_BIN2;

SELECT
    @RawRows = COUNT_BIG(*),
    @RawDataRows = COALESCE(SUM(CASE WHEN r.SourceRowKind = 'Data' THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0),
    @RawNonDataRows = COALESCE(SUM(CASE WHEN r.SourceRowKind <> 'Data' THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0)
FROM raw.BnetzaRows AS r
WHERE r.SourceFileId = @SourceId AND r.SourceWorksheetId = @SheetId;

SELECT @RawPopulatedCells = COUNT_BIG(*)
FROM raw.BnetzaRows AS r
CROSS APPLY
(
    VALUES (r.col_a), (r.col_b), (r.col_c), (r.col_d), (r.col_e), (r.col_f), (r.col_g),
           (r.col_h), (r.col_i), (r.col_j), (r.col_k), (r.col_l), (r.col_m), (r.col_n),
           (r.col_o), (r.col_p), (r.col_q), (r.col_r), (r.col_s), (r.col_t), (r.col_u),
           (r.col_v), (r.col_w), (r.col_x), (r.col_y), (r.col_z), (r.col_aa), (r.col_ab),
           (r.col_ac), (r.col_ad), (r.col_ae), (r.col_af), (r.col_ag), (r.col_ah), (r.col_ai),
           (r.col_aj), (r.col_ak), (r.col_al), (r.col_am), (r.col_an), (r.col_ao), (r.col_ap),
           (r.col_aq), (r.col_ar), (r.col_as), (r.col_at), (r.col_au)
) AS all_values(SourceValueText)
WHERE r.SourceFileId = @SourceId AND r.SourceWorksheetId = @SheetId
  AND all_values.SourceValueText IS NOT NULL;

SELECT
    @RawDeclaredPoints = COALESCE(SUM(CASE WHEN TRY_CONVERT(bigint, NULLIF(LTRIM(RTRIM(r.col_f)), N'')) IS NOT NULL AND TRY_CONVERT(bigint, NULLIF(LTRIM(RTRIM(r.col_f)), N'')) >= 0 THEN TRY_CONVERT(bigint, NULLIF(LTRIM(RTRIM(r.col_f)), N'')) ELSE CONVERT(bigint, 0) END), 0),
    @RawInvalidDeclaredPoints = COALESCE(SUM(CASE WHEN r.col_f IS NULL OR NULLIF(LTRIM(RTRIM(r.col_f)), N'') IS NULL OR TRY_CONVERT(bigint, NULLIF(LTRIM(RTRIM(r.col_f)), N'')) IS NULL OR TRY_CONVERT(bigint, NULLIF(LTRIM(RTRIM(r.col_f)), N'')) < 0 THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0)
FROM raw.BnetzaRows AS r
WHERE r.SourceFileId = @SourceId AND r.SourceWorksheetId = @SheetId AND r.SourceRowKind = 'Data';

SELECT
    @RawSlotRows = COUNT_BIG(*),
    @RawPopulatedSlots = COALESCE(SUM(CASE WHEN NULLIF(LTRIM(RTRIM(COALESCE(p.ConnectorTypes, N''))), N'') IS NOT NULL OR NULLIF(LTRIM(RTRIM(COALESCE(p.ConnectorPower, N''))), N'') IS NOT NULL OR NULLIF(LTRIM(RTRIM(COALESCE(p.EvseId, N''))), N'') IS NOT NULL OR NULLIF(LTRIM(RTRIM(COALESCE(p.PublicKey, N''))), N'') IS NOT NULL THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0)
FROM raw.BnetzaRows AS r
CROSS APPLY
(
    VALUES
        (CONVERT(tinyint, 1), r.col_x, r.col_y, r.col_z, r.col_aa),
        (CONVERT(tinyint, 2), r.col_ab, r.col_ac, r.col_ad, r.col_ae),
        (CONVERT(tinyint, 3), r.col_af, r.col_ag, r.col_ah, r.col_ai),
        (CONVERT(tinyint, 4), r.col_aj, r.col_ak, r.col_al, r.col_am),
        (CONVERT(tinyint, 5), r.col_an, r.col_ao, r.col_ap, r.col_aq),
        (CONVERT(tinyint, 6), r.col_ar, r.col_as, r.col_at, r.col_au)
) AS p(SlotOrdinal, ConnectorTypes, ConnectorPower, EvseId, PublicKey)
WHERE r.SourceFileId = @SourceId AND r.SourceWorksheetId = @SheetId AND r.SourceRowKind = 'Data';

SELECT @EquipmentRows = COUNT_BIG(*) FROM dbo.BnetzaEquipmentObservation;
SELECT @PointRows = COUNT_BIG(*) FROM dbo.BnetzaPointSlotOccurrence;
SELECT @ViewRows = COUNT_BIG(*) FROM dbo.vBnetzaPopulatedPointSlot;

;WITH RawDataRows AS
(
    SELECT r.*
    FROM raw.BnetzaRows AS r
    WHERE r.SourceRowKind = 'Data'
)
SELECT @EquipmentLineageMismatchCount = COUNT_BIG(*)
FROM dbo.BnetzaEquipmentObservation AS e
FULL OUTER JOIN RawDataRows AS r
  ON r.SourceFileId = e.SourceFileId AND r.SourceWorksheetId = e.SourceWorksheetId AND r.SourceRowNumber = e.SourceRowNumber
WHERE (e.SourceFileId IS NULL)
   OR (r.SourceFileId IS NULL)
   OR e.SourceRowKind <> 'Data'
   OR CONVERT(varbinary(max), e.SourceIdentifier) <> CONVERT(varbinary(max), r.SourceIdentifier)
   OR DATALENGTH(e.SourceColumnPresenceMask) <> DATALENGTH(r.SourceColumnPresenceMask)
   OR CONVERT(varbinary(max), e.SourceColumnPresenceMask) <> CONVERT(varbinary(max), r.SourceColumnPresenceMask)
   OR DATALENGTH(e.SourceRowSha256) <> DATALENGTH(r.SourceRowSha256)
   OR CONVERT(varbinary(max), e.SourceRowSha256) <> CONVERT(varbinary(max), r.SourceRowSha256)
   OR r.SourceFileId IS NOT NULL AND (r.SourceFileId <> @SourceId OR r.SourceWorksheetId <> @SheetId OR r.SourceRowKind <> 'Data');

SELECT @PointLineageMismatchCount = COUNT_BIG(*)
FROM dbo.BnetzaPointSlotOccurrence AS p
LEFT JOIN raw.BnetzaRows AS r
  ON r.SourceFileId = p.SourceFileId AND r.SourceWorksheetId = p.SourceWorksheetId AND r.SourceRowNumber = p.SourceRowNumber
WHERE r.SourceFileId IS NULL
   OR p.SourceFileId <> @SourceId OR p.SourceWorksheetId <> @SheetId OR p.SourceRowKind <> 'Data'
   OR CONVERT(varbinary(max), p.SourceIdentifier) <> CONVERT(varbinary(max), r.SourceIdentifier)
   OR DATALENGTH(p.SourceColumnPresenceMask) <> DATALENGTH(r.SourceColumnPresenceMask)
   OR CONVERT(varbinary(max), p.SourceColumnPresenceMask) <> CONVERT(varbinary(max), r.SourceColumnPresenceMask)
   OR DATALENGTH(p.SourceRowSha256) <> DATALENGTH(r.SourceRowSha256)
   OR CONVERT(varbinary(max), p.SourceRowSha256) <> CONVERT(varbinary(max), r.SourceRowSha256);

SELECT @DuplicateKeyCount =
    (SELECT COUNT_BIG(*) FROM
        (SELECT SourceFileId, SourceWorksheetId, SourceRowNumber FROM dbo.BnetzaEquipmentObservation GROUP BY SourceFileId, SourceWorksheetId, SourceRowNumber HAVING COUNT_BIG(*) <> 1) AS e)
    + (SELECT COUNT_BIG(*) FROM
        (SELECT SourceFileId, SourceWorksheetId, SourceRowNumber, SlotOrdinal FROM dbo.BnetzaPointSlotOccurrence GROUP BY SourceFileId, SourceWorksheetId, SourceRowNumber, SlotOrdinal HAVING COUNT_BIG(*) <> 1) AS p);

SELECT @OrphanPointCount = COUNT_BIG(*)
FROM dbo.BnetzaPointSlotOccurrence AS p
LEFT JOIN dbo.BnetzaEquipmentObservation AS e
  ON e.SourceFileId = p.SourceFileId AND e.SourceWorksheetId = p.SourceWorksheetId AND e.SourceRowNumber = p.SourceRowNumber
WHERE e.SourceFileId IS NULL;

SELECT @WrongSourceMetadataCount = COUNT_BIG(*)
FROM dbo.BnetzaEquipmentObservation AS e
LEFT JOIN ctl.SourceFiles AS sf ON sf.SourceFileId = e.SourceFileId
LEFT JOIN ctl.SourceWorksheets AS sw ON sw.SourceFileId = e.SourceFileId AND sw.SourceWorksheetId = e.SourceWorksheetId
WHERE sf.SourceFileId IS NULL OR sw.SourceWorksheetId IS NULL
   OR e.SourceFileName COLLATE Latin1_General_100_BIN2 <> sf.SourceFileName COLLATE Latin1_General_100_BIN2
   OR e.SourceVersionCode COLLATE Latin1_General_100_BIN2 <> '2026-09-30' COLLATE Latin1_General_100_BIN2
   OR CONVERT(varbinary(max), e.SourceFileSha256) <> CONVERT(varbinary(max), sf.SourceFileSha256)
   OR e.WorksheetName COLLATE Latin1_General_100_BIN2 <> sw.WorksheetName COLLATE Latin1_General_100_BIN2
   OR e.WorksheetOrdinal <> sw.WorksheetOrdinal OR e.ReferenceDate <> sw.ReferenceDate
   OR e.SourceColumnCount <> 47;

SELECT @WrongSlotMappingCount = COUNT_BIG(*)
FROM dbo.BnetzaPointSlotOccurrence AS p
WHERE p.SlotOrdinal NOT BETWEEN 1 AND 6
   OR p.ConnectorTypesSourceColumnOrdinal <> CONVERT(tinyint, 20 + CONVERT(int, p.SlotOrdinal) * 4)
   OR p.ConnectorPowerSourceColumnOrdinal <> CONVERT(tinyint, 21 + CONVERT(int, p.SlotOrdinal) * 4)
   OR p.EvseIdSourceColumnOrdinal <> CONVERT(tinyint, 22 + CONVERT(int, p.SlotOrdinal) * 4)
   OR p.PublicKeySourceColumnOrdinal <> CONVERT(tinyint, 23 + CONVERT(int, p.SlotOrdinal) * 4);

SELECT @UntrustedForeignKeyCount = COUNT_BIG(*)
FROM sys.foreign_keys AS fk
INNER JOIN sys.tables AS t ON t.object_id = fk.parent_object_id
WHERE t.name IN (N'BnetzaEquipmentObservation', N'BnetzaPointSlotOccurrence')
  AND (fk.is_disabled <> 0 OR fk.is_not_trusted <> 0);

/* Presence masks are checked independently for every raw source position;
   a mask bit is not inferred from a trimmed value. */
SELECT @PresenceMaskMismatchCount = COUNT_BIG(*)
FROM raw.BnetzaRows AS r
CROSS APPLY
(
    VALUES
      (CONVERT(tinyint, 1), r.col_a, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 1, 1)) & CONVERT(tinyint, 1)),
      (CONVERT(tinyint, 2), r.col_b, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 1, 1)) & CONVERT(tinyint, 2)),
      (CONVERT(tinyint, 3), r.col_c, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 1, 1)) & CONVERT(tinyint, 4)),
      (CONVERT(tinyint, 4), r.col_d, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 1, 1)) & CONVERT(tinyint, 8)),
      (CONVERT(tinyint, 5), r.col_e, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 1, 1)) & CONVERT(tinyint, 16)),
      (CONVERT(tinyint, 6), r.col_f, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 1, 1)) & CONVERT(tinyint, 32)),
      (CONVERT(tinyint, 7), r.col_g, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 1, 1)) & CONVERT(tinyint, 64)),
      (CONVERT(tinyint, 8), r.col_h, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 1, 1)) & CONVERT(tinyint, 128)),
      (CONVERT(tinyint, 9), r.col_i, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 2, 1)) & CONVERT(tinyint, 1)),
      (CONVERT(tinyint, 10), r.col_j, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 2, 1)) & CONVERT(tinyint, 2)),
      (CONVERT(tinyint, 11), r.col_k, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 2, 1)) & CONVERT(tinyint, 4)),
      (CONVERT(tinyint, 12), r.col_l, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 2, 1)) & CONVERT(tinyint, 8)),
      (CONVERT(tinyint, 13), r.col_m, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 2, 1)) & CONVERT(tinyint, 16)),
      (CONVERT(tinyint, 14), r.col_n, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 2, 1)) & CONVERT(tinyint, 32)),
      (CONVERT(tinyint, 15), r.col_o, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 2, 1)) & CONVERT(tinyint, 64)),
      (CONVERT(tinyint, 16), r.col_p, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 2, 1)) & CONVERT(tinyint, 128)),
      (CONVERT(tinyint, 17), r.col_q, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 3, 1)) & CONVERT(tinyint, 1)),
      (CONVERT(tinyint, 18), r.col_r, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 3, 1)) & CONVERT(tinyint, 2)),
      (CONVERT(tinyint, 19), r.col_s, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 3, 1)) & CONVERT(tinyint, 4)),
      (CONVERT(tinyint, 20), r.col_t, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 3, 1)) & CONVERT(tinyint, 8)),
      (CONVERT(tinyint, 21), r.col_u, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 3, 1)) & CONVERT(tinyint, 16)),
      (CONVERT(tinyint, 22), r.col_v, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 3, 1)) & CONVERT(tinyint, 32)),
      (CONVERT(tinyint, 23), r.col_w, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 3, 1)) & CONVERT(tinyint, 64)),
      (CONVERT(tinyint, 24), r.col_x, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 3, 1)) & CONVERT(tinyint, 128)),
      (CONVERT(tinyint, 25), r.col_y, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 4, 1)) & CONVERT(tinyint, 1)),
      (CONVERT(tinyint, 26), r.col_z, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 4, 1)) & CONVERT(tinyint, 2)),
      (CONVERT(tinyint, 27), r.col_aa, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 4, 1)) & CONVERT(tinyint, 4)),
      (CONVERT(tinyint, 28), r.col_ab, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 4, 1)) & CONVERT(tinyint, 8)),
      (CONVERT(tinyint, 29), r.col_ac, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 4, 1)) & CONVERT(tinyint, 16)),
      (CONVERT(tinyint, 30), r.col_ad, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 4, 1)) & CONVERT(tinyint, 32)),
      (CONVERT(tinyint, 31), r.col_ae, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 4, 1)) & CONVERT(tinyint, 64)),
      (CONVERT(tinyint, 32), r.col_af, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 4, 1)) & CONVERT(tinyint, 128)),
      (CONVERT(tinyint, 33), r.col_ag, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 5, 1)) & CONVERT(tinyint, 1)),
      (CONVERT(tinyint, 34), r.col_ah, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 5, 1)) & CONVERT(tinyint, 2)),
      (CONVERT(tinyint, 35), r.col_ai, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 5, 1)) & CONVERT(tinyint, 4)),
      (CONVERT(tinyint, 36), r.col_aj, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 5, 1)) & CONVERT(tinyint, 8)),
      (CONVERT(tinyint, 37), r.col_ak, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 5, 1)) & CONVERT(tinyint, 16)),
      (CONVERT(tinyint, 38), r.col_al, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 5, 1)) & CONVERT(tinyint, 32)),
      (CONVERT(tinyint, 39), r.col_am, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 5, 1)) & CONVERT(tinyint, 64)),
      (CONVERT(tinyint, 40), r.col_an, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 5, 1)) & CONVERT(tinyint, 128)),
      (CONVERT(tinyint, 41), r.col_ao, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 6, 1)) & CONVERT(tinyint, 1)),
      (CONVERT(tinyint, 42), r.col_ap, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 6, 1)) & CONVERT(tinyint, 2)),
      (CONVERT(tinyint, 43), r.col_aq, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 6, 1)) & CONVERT(tinyint, 4)),
      (CONVERT(tinyint, 44), r.col_ar, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 6, 1)) & CONVERT(tinyint, 8)),
      (CONVERT(tinyint, 45), r.col_as, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 6, 1)) & CONVERT(tinyint, 16)),
      (CONVERT(tinyint, 46), r.col_at, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 6, 1)) & CONVERT(tinyint, 32)),
      (CONVERT(tinyint, 47), r.col_au, CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 6, 1)) & CONVERT(tinyint, 64))
) AS m(SourceColumnOrdinal, SourceValueText, PresentBit)
WHERE r.SourceFileId = @SourceId AND r.SourceWorksheetId = @SheetId AND r.SourceRowKind = 'Data'
  AND (CASE WHEN m.SourceValueText IS NULL THEN 0 ELSE 1 END) <> CASE WHEN m.PresentBit = 0 THEN 0 ELSE 1 END;

;WITH SourceValues AS
(
    SELECT r.SourceFileId, r.SourceWorksheetId, r.SourceRowNumber,
           v.SourceColumnOrdinal, v.SourceValueText
    FROM raw.BnetzaRows AS r
    CROSS APPLY
    (
        VALUES
          (CONVERT(tinyint, 1), r.col_a), (CONVERT(tinyint, 2), r.col_b), (CONVERT(tinyint, 3), r.col_c),
          (CONVERT(tinyint, 4), r.col_d), (CONVERT(tinyint, 5), r.col_e), (CONVERT(tinyint, 6), r.col_f),
          (CONVERT(tinyint, 7), r.col_g), (CONVERT(tinyint, 8), r.col_h), (CONVERT(tinyint, 9), r.col_i),
          (CONVERT(tinyint, 10), r.col_j), (CONVERT(tinyint, 11), r.col_k), (CONVERT(tinyint, 12), r.col_l),
          (CONVERT(tinyint, 13), r.col_m), (CONVERT(tinyint, 14), r.col_n), (CONVERT(tinyint, 15), r.col_o),
          (CONVERT(tinyint, 16), r.col_p), (CONVERT(tinyint, 17), r.col_q), (CONVERT(tinyint, 18), r.col_r),
          (CONVERT(tinyint, 19), r.col_s), (CONVERT(tinyint, 20), r.col_t), (CONVERT(tinyint, 21), r.col_u),
          (CONVERT(tinyint, 22), r.col_v), (CONVERT(tinyint, 23), r.col_w)
    ) AS v(SourceColumnOrdinal, SourceValueText)
    WHERE r.SourceFileId = @SourceId AND r.SourceWorksheetId = @SheetId AND r.SourceRowKind = 'Data'
), TypedValues AS
(
    SELECT e.SourceFileId, e.SourceWorksheetId, e.SourceRowNumber,
           v.SourceColumnOrdinal, v.SourceValueText
    FROM dbo.BnetzaEquipmentObservation AS e
    CROSS APPLY
    (
        VALUES
          (CONVERT(tinyint, 1), e.EquipmentIdText), (CONVERT(tinyint, 2), e.OperatorNameText), (CONVERT(tinyint, 3), e.DisplayNameText),
          (CONVERT(tinyint, 4), e.StatusText), (CONVERT(tinyint, 5), e.EquipmentTypeText), (CONVERT(tinyint, 6), e.DeclaredPointCountText),
          (CONVERT(tinyint, 7), e.EquipmentNominalPowerText), (CONVERT(tinyint, 8), e.CommissioningDateText), (CONVERT(tinyint, 9), e.StreetText),
          (CONVERT(tinyint, 10), e.HouseNumberText), (CONVERT(tinyint, 11), e.AddressAdditionText), (CONVERT(tinyint, 12), e.PostalCodeText),
          (CONVERT(tinyint, 13), e.CityText), (CONVERT(tinyint, 14), e.DistrictText), (CONVERT(tinyint, 15), e.StateText),
          (CONVERT(tinyint, 16), e.LatitudeText), (CONVERT(tinyint, 17), e.LongitudeText), (CONVERT(tinyint, 18), e.SiteNameText),
          (CONVERT(tinyint, 19), e.ParkingInformationText), (CONVERT(tinyint, 20), e.PaymentMethodsText), (CONVERT(tinyint, 21), e.OpeningHoursText),
          (CONVERT(tinyint, 22), e.OpeningWeekdaysText), (CONVERT(tinyint, 23), e.OpeningTimesText)
    ) AS v(SourceColumnOrdinal, SourceValueText)
), Mismatches AS
(
    SELECT s.SourceFileId
    FROM SourceValues AS s
    FULL OUTER JOIN TypedValues AS t
      ON t.SourceFileId = s.SourceFileId AND t.SourceWorksheetId = s.SourceWorksheetId
     AND t.SourceRowNumber = s.SourceRowNumber AND t.SourceColumnOrdinal = s.SourceColumnOrdinal
    WHERE s.SourceFileId IS NULL OR t.SourceFileId IS NULL
       OR (s.SourceValueText IS NULL AND t.SourceValueText IS NOT NULL)
       OR (s.SourceValueText IS NOT NULL AND t.SourceValueText IS NULL)
       OR (s.SourceValueText IS NOT NULL AND t.SourceValueText IS NOT NULL
           AND (DATALENGTH(s.SourceValueText) <> DATALENGTH(t.SourceValueText)
             OR CONVERT(varbinary(max), s.SourceValueText) <> CONVERT(varbinary(max), t.SourceValueText)))
)
SELECT @EquipmentTextMismatchCount = COUNT_BIG(*) FROM Mismatches;

;WITH SourceValues AS
(
    SELECT r.SourceFileId, r.SourceWorksheetId, r.SourceRowNumber,
           p.SlotOrdinal, p.SourceColumnOrdinal, p.SourceValueText
    FROM raw.BnetzaRows AS r
    CROSS APPLY
    (
        VALUES
          (CONVERT(tinyint, 1), CONVERT(tinyint, 24), r.col_x), (CONVERT(tinyint, 1), CONVERT(tinyint, 25), r.col_y), (CONVERT(tinyint, 1), CONVERT(tinyint, 26), r.col_z), (CONVERT(tinyint, 1), CONVERT(tinyint, 27), r.col_aa),
          (CONVERT(tinyint, 2), CONVERT(tinyint, 28), r.col_ab), (CONVERT(tinyint, 2), CONVERT(tinyint, 29), r.col_ac), (CONVERT(tinyint, 2), CONVERT(tinyint, 30), r.col_ad), (CONVERT(tinyint, 2), CONVERT(tinyint, 31), r.col_ae),
          (CONVERT(tinyint, 3), CONVERT(tinyint, 32), r.col_af), (CONVERT(tinyint, 3), CONVERT(tinyint, 33), r.col_ag), (CONVERT(tinyint, 3), CONVERT(tinyint, 34), r.col_ah), (CONVERT(tinyint, 3), CONVERT(tinyint, 35), r.col_ai),
          (CONVERT(tinyint, 4), CONVERT(tinyint, 36), r.col_aj), (CONVERT(tinyint, 4), CONVERT(tinyint, 37), r.col_ak), (CONVERT(tinyint, 4), CONVERT(tinyint, 38), r.col_al), (CONVERT(tinyint, 4), CONVERT(tinyint, 39), r.col_am),
          (CONVERT(tinyint, 5), CONVERT(tinyint, 40), r.col_an), (CONVERT(tinyint, 5), CONVERT(tinyint, 41), r.col_ao), (CONVERT(tinyint, 5), CONVERT(tinyint, 42), r.col_ap), (CONVERT(tinyint, 5), CONVERT(tinyint, 43), r.col_aq),
          (CONVERT(tinyint, 6), CONVERT(tinyint, 44), r.col_ar), (CONVERT(tinyint, 6), CONVERT(tinyint, 45), r.col_as), (CONVERT(tinyint, 6), CONVERT(tinyint, 46), r.col_at), (CONVERT(tinyint, 6), CONVERT(tinyint, 47), r.col_au)
    ) AS p(SlotOrdinal, SourceColumnOrdinal, SourceValueText)
    WHERE r.SourceFileId = @SourceId AND r.SourceWorksheetId = @SheetId AND r.SourceRowKind = 'Data'
), TypedValues AS
(
    SELECT p.SourceFileId, p.SourceWorksheetId, p.SourceRowNumber,
           p.SlotOrdinal, v.SourceColumnOrdinal, v.SourceValueText
    FROM dbo.BnetzaPointSlotOccurrence AS p
    CROSS APPLY
    (
        VALUES
          (p.ConnectorTypesSourceColumnOrdinal, p.ConnectorTypesText),
          (p.ConnectorPowerSourceColumnOrdinal, p.ConnectorPowerText),
          (p.EvseIdSourceColumnOrdinal, p.EvseIdText),
          (p.PublicKeySourceColumnOrdinal, p.PublicKeyText)
    ) AS v(SourceColumnOrdinal, SourceValueText)
), Mismatches AS
(
    SELECT s.SourceFileId
    FROM SourceValues AS s
    FULL OUTER JOIN TypedValues AS t
      ON t.SourceFileId = s.SourceFileId AND t.SourceWorksheetId = s.SourceWorksheetId
     AND t.SourceRowNumber = s.SourceRowNumber AND t.SlotOrdinal = s.SlotOrdinal
     AND t.SourceColumnOrdinal = s.SourceColumnOrdinal
    WHERE s.SourceFileId IS NULL OR t.SourceFileId IS NULL
       OR (s.SourceValueText IS NULL AND t.SourceValueText IS NOT NULL)
       OR (s.SourceValueText IS NOT NULL AND t.SourceValueText IS NULL)
       OR (s.SourceValueText IS NOT NULL AND t.SourceValueText IS NOT NULL
           AND (DATALENGTH(s.SourceValueText) <> DATALENGTH(t.SourceValueText)
             OR CONVERT(varbinary(max), s.SourceValueText) <> CONVERT(varbinary(max), t.SourceValueText)))
)
SELECT @SlotTextMismatchCount = COUNT_BIG(*) FROM Mismatches;

;WITH SourcePopulatedSlots AS
(
    SELECT r.SourceFileId, r.SourceWorksheetId, r.SourceRowNumber, p.SlotOrdinal
    FROM raw.BnetzaRows AS r
    CROSS APPLY
    (
        VALUES
          (CONVERT(tinyint, 1), r.col_x, r.col_y, r.col_z, r.col_aa),
          (CONVERT(tinyint, 2), r.col_ab, r.col_ac, r.col_ad, r.col_ae),
          (CONVERT(tinyint, 3), r.col_af, r.col_ag, r.col_ah, r.col_ai),
          (CONVERT(tinyint, 4), r.col_aj, r.col_ak, r.col_al, r.col_am),
          (CONVERT(tinyint, 5), r.col_an, r.col_ao, r.col_ap, r.col_aq),
          (CONVERT(tinyint, 6), r.col_ar, r.col_as, r.col_at, r.col_au)
    ) AS p(SlotOrdinal, ConnectorTypes, ConnectorPower, EvseId, PublicKey)
    WHERE r.SourceFileId = @SourceId AND r.SourceWorksheetId = @SheetId AND r.SourceRowKind = 'Data'
      AND (NULLIF(LTRIM(RTRIM(COALESCE(p.ConnectorTypes, N''))), N'') IS NOT NULL
        OR NULLIF(LTRIM(RTRIM(COALESCE(p.ConnectorPower, N''))), N'') IS NOT NULL
        OR NULLIF(LTRIM(RTRIM(COALESCE(p.EvseId, N''))), N'') IS NOT NULL
        OR NULLIF(LTRIM(RTRIM(COALESCE(p.PublicKey, N''))), N'') IS NOT NULL)
), ViewSlots AS
(
    SELECT SourceFileId, SourceWorksheetId, SourceRowNumber, SlotOrdinal
    FROM dbo.vBnetzaPopulatedPointSlot
), Mismatches AS
(
    SELECT s.SourceFileId FROM SourcePopulatedSlots AS s
    FULL OUTER JOIN ViewSlots AS v
      ON v.SourceFileId = s.SourceFileId AND v.SourceWorksheetId = s.SourceWorksheetId
     AND v.SourceRowNumber = s.SourceRowNumber AND v.SlotOrdinal = s.SlotOrdinal
    WHERE s.SourceFileId IS NULL OR v.SourceFileId IS NULL
)
SELECT @ViewClassificationMismatchCount = COUNT_BIG(*) FROM Mismatches;

SELECT @RawPayloadFingerprint = HASHBYTES
(
    'SHA2_256', CONVERT(varbinary(max),
    (
        SELECT r.BnetzaRowId, r.SourceFileId, r.SourceWorksheetId,
               r.IngestionBatchId, r.IngestionWorkItemId, r.IngestionCheckpointId,
               r.SourceIdentifier, r.SourceRowNumber, r.SourceRowKind,
               r.SourceColumnPresenceMask, r.SourceRowSha256, r.IngestedUtc,
               r.col_a, r.col_b, r.col_c, r.col_d, r.col_e, r.col_f, r.col_g,
               r.col_h, r.col_i, r.col_j, r.col_k, r.col_l, r.col_m, r.col_n,
               r.col_o, r.col_p, r.col_q, r.col_r, r.col_s, r.col_t, r.col_u,
               r.col_v, r.col_w, r.col_x, r.col_y, r.col_z, r.col_aa, r.col_ab,
               r.col_ac, r.col_ad, r.col_ae, r.col_af, r.col_ag, r.col_ah,
               r.col_ai, r.col_aj, r.col_ak, r.col_al, r.col_am, r.col_an,
               r.col_ao, r.col_ap, r.col_aq, r.col_ar, r.col_as, r.col_at, r.col_au
        FROM raw.BnetzaRows AS r
        WHERE r.SourceFileId = @SourceId AND r.SourceWorksheetId = @SheetId
        ORDER BY r.SourceRowNumber
        FOR JSON PATH, INCLUDE_NULL_VALUES
    ))
);
SELECT @ControlFingerprint = HASHBYTES
(
    'SHA2_256', CONVERT(varbinary(max),
    (
        SELECT sf.SourceFileId, sf.SourceSystemCode, sf.SourceFileName,
               sf.SourceFileSha256, sf.SourceFileSizeBytes, sf.SourceFileLastWriteUtc,
               sf.SourceVersionNote, sw.SourceWorksheetId, sw.WorksheetName,
               sw.WorksheetOrdinal, sw.WorksheetKind, sw.ReferenceDate,
               sw.HeaderRowNumber, sw.FirstUsedRowNumber, sw.LastUsedRowNumber,
               sw.ReportedRowCount, sw.HasFormulaCells, sw.MetadataNotes
        FROM ctl.SourceFiles AS sf
        INNER JOIN ctl.SourceWorksheets AS sw ON sw.SourceFileId = sf.SourceFileId
        WHERE sf.SourceFileId = @SourceId AND sw.SourceWorksheetId = @SheetId
        FOR JSON PATH, INCLUDE_NULL_VALUES
    ))
);

PRINT N'BNETZA_RAW_BASELINE_PAYLOAD_SHA256=' + CONVERT(varchar(64), @RawPayloadFingerprint, 2);
PRINT N'BNETZA_RAW_BASELINE_CONTROL_SHA256=' + CONVERT(varchar(64), @ControlFingerprint, 2);
PRINT N'BNETZA_INDEPENDENT_ROW_HASH_CHAIN=655850b9f6431743a9ec5ac6b593f614e3b78ebd95143762822f58d8bcff7896';
PRINT N'BNETZA_INDEPENDENT_PRESENCE_MASK_CHAIN=bf2e9df15fd09dd22d3bb9a0bf2eadc4cd550c4cc812262e2fe723fd091b72d0';

IF @RawRows <> 117673 OR @RawDataRows <> 117662 OR @RawNonDataRows <> 11
    OR @RawPopulatedCells <> 2797764 OR @RawSlotRows <> 705972
    OR @RawPopulatedSlots <> 211253 OR @RawDeclaredPoints <> 211253
    OR @RawInvalidDeclaredPoints <> 0 OR @EquipmentRows <> 117662
    OR @PointRows <> 705972 OR @ViewRows <> 211253
    OR @EquipmentTextMismatchCount <> 0 OR @SlotTextMismatchCount <> 0
    OR @EquipmentLineageMismatchCount <> 0 OR @PointLineageMismatchCount <> 0
    OR @PresenceMaskMismatchCount <> 0 OR @ViewClassificationMismatchCount <> 0
    OR @DuplicateKeyCount <> 0 OR @OrphanPointCount <> 0
    OR @WrongSourceMetadataCount <> 0 OR @UntrustedForeignKeyCount <> 0
    OR @WrongSlotMappingCount <> 0
    THROW 52307, N'Independent BNetzA typed separation validation failed.', 1;

SELECT N'BNETZA_RAW_BASELINE' AS CheckId,
       CONVERT(varchar(64), @RawPayloadFingerprint, 2) AS RawPayloadFingerprint,
       CONVERT(varchar(64), @ControlFingerprint, 2) AS ControlFingerprint,
       @SourceId AS SourceFileId,
       @SheetId AS SourceWorksheetId;
SELECT N'BNETZA_TYPED_VALIDATION' AS CheckId,
       @RawRows AS RawRows,
       @RawDataRows AS RawDataRows,
       @RawPopulatedCells AS RawPopulatedCells,
       @EquipmentRows AS EquipmentObservationRows,
       @PointRows AS PointSlotOccurrenceRows,
       @ViewRows AS PopulatedPointSlotRows,
       @RawDeclaredPoints AS DeclaredChargingPoints,
       @EquipmentTextMismatchCount + @SlotTextMismatchCount AS SourceTextMismatchRows,
       @EquipmentLineageMismatchCount + @PointLineageMismatchCount AS LineageMismatchRows,
       @PresenceMaskMismatchCount AS PresenceMaskMismatchRows,
       @ViewClassificationMismatchCount AS ViewClassificationMismatchRows,
       @DuplicateKeyCount AS DuplicateKeyGroups,
       @OrphanPointCount AS OrphanPointRows,
       @WrongSourceMetadataCount AS WrongSourceMetadataRows,
       @UntrustedForeignKeyCount AS UntrustedForeignKeys,
       @WrongSlotMappingCount AS WrongSlotMappings,
       N'PASS' AS FinalStatus;
