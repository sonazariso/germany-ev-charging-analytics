/* BNetzA source readiness gate. READ ONLY. */
USE [GermanyEVCharging];
SET NOCOUNT ON;
SET XACT_ABORT ON;

IF DB_NAME() <> N'GermanyEVCharging'
    THROW 52100, N'Unexpected database.', 1;
IF CONVERT(nvarchar(128), SERVERPROPERTY(N'MachineName')) <> N'WS2025'
    THROW 52101, N'Unexpected host.', 1;
IF CONVERT(nvarchar(128), SERVERPROPERTY(N'InstanceName')) <> N'SQLEXPRESS'
    THROW 52102, N'Unexpected SQL Server instance.', 1;
IF SUSER_SNAME() COLLATE Latin1_General_100_BIN2 <> N'ws2025\saeed' COLLATE Latin1_General_100_BIN2
    THROW 52103, N'Expected approved Windows identity.', 1;
IF OBJECT_ID(N'raw.BnetzaRows', N'U') IS NULL
    OR OBJECT_ID(N'ctl.SourceFiles', N'U') IS NULL
    OR OBJECT_ID(N'ctl.SourceFileHashes', N'U') IS NULL
    OR OBJECT_ID(N'ctl.SourceWorksheets', N'U') IS NULL
    THROW 52104, N'Required RAW or lineage tables are absent.', 1;

DECLARE @ExpectedHash varbinary(32) = CONVERT(varbinary(32), '1e82c1734b17e17e51092a0f9460a5e204888569fb12aa5940b30e9cdb726342', 2);
DECLARE @SourceId bigint;
DECLARE @SheetId bigint;
DECLARE @SourceVersion varchar(10) = '2026-09-30';
DECLARE @WorksheetName nvarchar(255) = N'Lades' + NCHAR(0x00E4) + N'ulenregister';

IF (SELECT COUNT_BIG(*) FROM ctl.SourceFiles AS sf
    WHERE sf.SourceSystemCode = 'BNETZA'
      AND sf.SourceFileName COLLATE Latin1_General_100_BIN2 = N'Ladesaeulenregister_BNetzA_2026-09-30.xlsx' COLLATE Latin1_General_100_BIN2
      AND CONVERT(varbinary(max), sf.SourceFileSha256) = CONVERT(varbinary(max), @ExpectedHash)) <> 1
    THROW 52105, N'Approved immutable source identity missing or ambiguous.', 1;

SELECT @SourceId = sf.SourceFileId
FROM ctl.SourceFiles AS sf
WHERE sf.SourceSystemCode = 'BNETZA'
  AND sf.SourceFileName COLLATE Latin1_General_100_BIN2 = N'Ladesaeulenregister_BNetzA_2026-09-30.xlsx' COLLATE Latin1_General_100_BIN2
  AND CONVERT(varbinary(max), sf.SourceFileSha256) = CONVERT(varbinary(max), @ExpectedHash);

IF (SELECT COUNT_BIG(*) FROM ctl.SourceFileHashes AS h
    WHERE h.SourceFileId = @SourceId AND h.HashAlgorithm = 'SHA-256' AND h.IsVerified = 1
      AND CONVERT(varbinary(max), h.HashValue) = CONVERT(varbinary(max), @ExpectedHash)) <> 1
    THROW 52106, N'Approved verified CTL hash evidence missing or ambiguous.', 1;

IF (SELECT COUNT_BIG(*) FROM ctl.SourceWorksheets AS sw
    WHERE sw.SourceFileId = @SourceId AND sw.WorksheetOrdinal = 1
      AND sw.WorksheetName COLLATE Latin1_General_100_BIN2 = @WorksheetName COLLATE Latin1_General_100_BIN2
      AND sw.WorksheetKind = 'Data' AND sw.ReferenceDate = CONVERT(date, '20260930', 112)
      AND sw.HeaderRowNumber = 11 AND sw.FirstUsedRowNumber = 1
      AND sw.LastUsedRowNumber = 117673 AND sw.ReportedRowCount = 117673
      AND ISNULL(sw.HasFormulaCells, 0) = 0) <> 1
    THROW 52107, N'Approved worksheet metadata missing or changed.', 1;

SELECT @SheetId = sw.SourceWorksheetId
FROM ctl.SourceWorksheets AS sw
WHERE sw.SourceFileId = @SourceId AND sw.WorksheetOrdinal = 1
  AND sw.WorksheetName COLLATE Latin1_General_100_BIN2 = @WorksheetName COLLATE Latin1_General_100_BIN2;

DECLARE @RawRows bigint;
DECLARE @DataRows bigint;
DECLARE @NonDataRows bigint;
DECLARE @PopulatedCells bigint;
DECLARE @Slots bigint;
DECLARE @PopulatedSlots bigint;
DECLARE @DeclaredPoints bigint;
DECLARE @InvalidDeclaredPoints bigint;
DECLARE @NullHashes bigint;
DECLARE @BadMasks bigint;
DECLARE @BadDataCoordinates bigint;
DECLARE @BadSourceIdentifiers bigint;
DECLARE @DuplicateCoordinates bigint;

SELECT
    @RawRows = COUNT_BIG(*),
    @DataRows = COALESCE(SUM(CASE WHEN r.SourceRowKind = 'Data' THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0),
    @NonDataRows = COALESCE(SUM(CASE WHEN r.SourceRowKind <> 'Data' THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0),
    @NullHashes = COALESCE(SUM(CASE WHEN r.SourceRowSha256 IS NULL OR DATALENGTH(r.SourceRowSha256) <> 32 THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0),
    @BadMasks = COALESCE(SUM(CASE WHEN DATALENGTH(r.SourceColumnPresenceMask) <> 6 THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0),
    @BadDataCoordinates = COALESCE(SUM(CASE WHEN r.SourceRowKind = 'Data' AND (r.SourceRowNumber < 12 OR r.SourceRowNumber > 117673) THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0),
    @BadSourceIdentifiers = COALESCE(SUM(CASE WHEN r.SourceIdentifier COLLATE Latin1_General_100_BIN2 <> (N'BNETZA|worksheet=1|row=' + CONVERT(nvarchar(20), r.SourceRowNumber)) COLLATE Latin1_General_100_BIN2 THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0)
FROM raw.BnetzaRows AS r
WHERE r.SourceFileId = @SourceId AND r.SourceWorksheetId = @SheetId;

SELECT @PopulatedCells = COUNT_BIG(*)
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
) AS values_for_count(SourceValueText)
WHERE r.SourceFileId = @SourceId AND r.SourceWorksheetId = @SheetId
  AND values_for_count.SourceValueText IS NOT NULL;

SELECT
    @DeclaredPoints = COALESCE(SUM(CASE WHEN TRY_CONVERT(bigint, NULLIF(LTRIM(RTRIM(r.col_f)), N'')) IS NOT NULL AND TRY_CONVERT(bigint, NULLIF(LTRIM(RTRIM(r.col_f)), N'')) >= 0 THEN TRY_CONVERT(bigint, NULLIF(LTRIM(RTRIM(r.col_f)), N'')) ELSE CONVERT(bigint, 0) END), 0),
    @InvalidDeclaredPoints = COALESCE(SUM(CASE WHEN r.col_f IS NULL OR NULLIF(LTRIM(RTRIM(r.col_f)), N'') IS NULL OR TRY_CONVERT(bigint, NULLIF(LTRIM(RTRIM(r.col_f)), N'')) IS NULL OR TRY_CONVERT(bigint, NULLIF(LTRIM(RTRIM(r.col_f)), N'')) < 0 THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0)
FROM raw.BnetzaRows AS r
WHERE r.SourceFileId = @SourceId AND r.SourceWorksheetId = @SheetId AND r.SourceRowKind = 'Data';

SELECT
    @Slots = COUNT_BIG(*),
    @PopulatedSlots = COALESCE(SUM(CASE WHEN NULLIF(LTRIM(RTRIM(COALESCE(p.ConnectorTypes, N''))), N'') IS NOT NULL OR NULLIF(LTRIM(RTRIM(COALESCE(p.ConnectorPower, N''))), N'') IS NOT NULL OR NULLIF(LTRIM(RTRIM(COALESCE(p.EvseId, N''))), N'') IS NOT NULL OR NULLIF(LTRIM(RTRIM(COALESCE(p.PublicKey, N''))), N'') IS NOT NULL THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0)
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

SELECT @DuplicateCoordinates = COALESCE(SUM(CONVERT(bigint, DuplicateCount - 1)), 0)
FROM
(
    SELECT r.SourceFileId, r.SourceWorksheetId, r.SourceRowNumber, COUNT_BIG(*) AS DuplicateCount
    FROM raw.BnetzaRows AS r
    WHERE r.SourceFileId = @SourceId AND r.SourceWorksheetId = @SheetId
    GROUP BY r.SourceFileId, r.SourceWorksheetId, r.SourceRowNumber
    HAVING COUNT_BIG(*) > 1
) AS duplicate_coordinates;

SELECT N'BNETZA_READONLY_SOURCE_READINESS' AS Audit,
       @SourceId AS SourceFileId,
       @SheetId AS SourceWorksheetId,
       @RawRows AS RawRows,
       @DataRows AS EquipmentDataRows,
       @NonDataRows AS RawOnlyNonDataRows,
       @PopulatedCells AS PopulatedCellsEntireRetainedWorksheet,
       @Slots AS SixSlotOccurrences,
       @PopulatedSlots AS PopulatedPointSlots,
       @DeclaredPoints AS DeclaredChargingPoints,
       @InvalidDeclaredPoints AS InvalidDeclaredPointNumbers,
       @NullHashes AS NullRowHashes,
       @BadMasks AS BadPresenceMasks,
       @BadDataCoordinates AS InvalidDataRowCoordinates,
       @BadSourceIdentifiers AS InvalidSourceIdentifiers,
       @DuplicateCoordinates AS DuplicateCoordinates,
       N'655850b9f6431743a9ec5ac6b593f614e3b78ebd95143762822f58d8bcff7896' AS IndependentRowHashChainEvidence,
       N'bf2e9df15fd09dd22d3bb9a0bf2eadc4cd550c4cc812262e2fe723fd091b72d0' AS IndependentPresenceMaskChainEvidence;

IF @RawRows <> 117673 OR @DataRows <> 117662 OR @NonDataRows <> 11
    OR @PopulatedCells <> 2797764 OR @Slots <> 705972
    OR @PopulatedSlots <> 211253 OR @DeclaredPoints <> 211253
    OR @InvalidDeclaredPoints <> 0 OR @NullHashes <> 0 OR @BadMasks <> 0
    OR @BadDataCoordinates <> 0 OR @BadSourceIdentifiers <> 0 OR @DuplicateCoordinates <> 0
    THROW 52108, N'BNetzA RAW source readiness reconciliation failed.', 1;

SELECT N'BNETZA_READONLY_SOURCE_READINESS' AS Audit,
       N'PASS' AS FinalStatus,
       N'No RAW, CTL, typed, workbook, dashboard, or export data were modified.' AS Scope;
