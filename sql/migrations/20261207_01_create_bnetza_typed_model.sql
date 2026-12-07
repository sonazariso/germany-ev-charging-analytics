/*
    BNetzA lossless RAW-to-typed separation, source version 2026-09-30.

    This migration creates only new dbo.Bnetza* tables and one read-only view.
    It never updates, deletes, truncates, or alters raw.*, ctl.*, BBSR/KBA
    typed objects, the source workbook, or any dashboard/export object.

    The authoritative grain is the source coordinate, not equipment_id:
      (SourceFileId, SourceWorksheetId, SourceRowNumber)
    Equipment positions col_a-col_w are stored once per source Data row.
    Six fixed point-slot occurrences are stored for every Data row, including
    slots whose four source values are all NULL.

    Source row-hash and presence-mask chain definitions were independently
    confirmed by tools/audit_bnetza_source_separation.py. This SQL migration
    validates every RAW row hash/mask as pass-through lineage and the
    independent source audit is a mandatory deployment gate; the chain values
    are not recomputed by a different SQL serialization.

    Do not rerun after a successful deployment. The target-absence guard is
    intentional and the transaction is all-or-nothing.
*/

USE [GermanyEVCharging];
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_WARNINGS ON;
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;

DECLARE @ExpectedServer nvarchar(128) = N'WS2025\SQLEXPRESS';
DECLARE @ExpectedDatabase sysname = N'GermanyEVCharging';
DECLARE @ExpectedLogin nvarchar(256) = N'ws2025\saeed';
DECLARE @ExpectedSourceSystem varchar(20) = 'BNETZA';
DECLARE @ExpectedSourceFileName nvarchar(260) = N'Ladesaeulenregister_BNetzA_2026-09-30.xlsx';
DECLARE @ExpectedSourceHash varbinary(32) = CONVERT(varbinary(32), '1e82c1734b17e17e51092a0f9460a5e204888569fb12aa5940b30e9cdb726342', 2);
DECLARE @ExpectedWorksheetName nvarchar(255) = N'Lades' + NCHAR(0x00E4) + N'ulenregister';
DECLARE @ExpectedSourceVersionCode varchar(10) = '2026-09-30';
DECLARE @ExpectedReferenceDate date = CONVERT(date, '20260930', 112);
DECLARE @ExpectedHeaderRow int = 11;
DECLARE @ExpectedDataStartRow int = 12;
DECLARE @ExpectedLastRow int = 117673;
DECLARE @ExpectedRawRows bigint = 117673;
DECLARE @ExpectedDataRows bigint = 117662;
DECLARE @ExpectedNonDataRows bigint = 11;
DECLARE @ExpectedPopulatedCells bigint = 2797764;
DECLARE @ExpectedSlotRows bigint = 705972;
DECLARE @ExpectedPopulatedSlots bigint = 211253;
DECLARE @ExpectedDeclaredPoints bigint = 211253;
DECLARE @ExpectedDataPositions bigint = 5530114;
DECLARE @ExpectedRowHashChain varchar(64) = '655850b9f6431743a9ec5ac6b593f614e3b78ebd95143762822f58d8bcff7896';
DECLARE @ExpectedPresenceMaskChain varchar(64) = 'bf2e9df15fd09dd22d3bb9a0bf2eadc4cd550c4cc812262e2fe723fd091b72d0';
DECLARE @MinimumFreeBytes bigint = CONVERT(bigint, 1073741824);

IF DB_NAME() <> @ExpectedDatabase
    THROW 52200, N'BNetzA deployment must run in GermanyEVCharging.', 1;
IF CONVERT(nvarchar(128), SERVERPROPERTY(N'MachineName')) <> N'WS2025'
    THROW 52201, N'BNetzA deployment must run on WS2025.', 1;
IF CONVERT(nvarchar(128), SERVERPROPERTY(N'InstanceName')) <> N'SQLEXPRESS'
    THROW 52202, N'BNetzA deployment must run on SQLEXPRESS.', 1;
IF SUSER_SNAME() COLLATE Latin1_General_100_BIN2 <> @ExpectedLogin COLLATE Latin1_General_100_BIN2
    THROW 52203, N'BNetzA deployment requires the approved ws2025\saeed identity.', 1;
IF OBJECT_ID(N'raw.BnetzaRows', N'U') IS NULL
    OR OBJECT_ID(N'ctl.SourceFiles', N'U') IS NULL
    OR OBJECT_ID(N'ctl.SourceFileHashes', N'U') IS NULL
    OR OBJECT_ID(N'ctl.SourceWorksheets', N'U') IS NULL
    THROW 52204, N'Required RAW or CTL object is absent.', 1;

IF EXISTS
(
    SELECT 1
    FROM sys.objects AS o
    WHERE o.schema_id = SCHEMA_ID(N'dbo')
      AND o.name IN
          (N'BnetzaEquipmentObservation', N'BnetzaPointSlotOccurrence', N'vBnetzaPopulatedPointSlot')
)
    THROW 52205, N'At least one BNetzA typed target already exists; deployment stopped.', 1;

DECLARE @SourceFileCount bigint;
SELECT @SourceFileCount = COUNT_BIG(*)
FROM ctl.SourceFiles AS sf
WHERE sf.SourceSystemCode = @ExpectedSourceSystem
  AND sf.SourceFileName COLLATE Latin1_General_100_BIN2 = @ExpectedSourceFileName COLLATE Latin1_General_100_BIN2
  AND CONVERT(varbinary(max), sf.SourceFileSha256) = CONVERT(varbinary(max), @ExpectedSourceHash);
IF @SourceFileCount <> 1
    THROW 52206, N'Approved immutable BNetzA source identity is absent or ambiguous.', 1;

DECLARE @SourceFileId bigint;
SELECT @SourceFileId = sf.SourceFileId
FROM ctl.SourceFiles AS sf
WHERE sf.SourceSystemCode = @ExpectedSourceSystem
  AND sf.SourceFileName COLLATE Latin1_General_100_BIN2 = @ExpectedSourceFileName COLLATE Latin1_General_100_BIN2
  AND CONVERT(varbinary(max), sf.SourceFileSha256) = CONVERT(varbinary(max), @ExpectedSourceHash);

IF EXISTS
(
    SELECT 1
    FROM ctl.SourceFiles AS sf
    WHERE sf.SourceFileId = @SourceFileId
      AND (DATALENGTH(sf.SourceFileSha256) <> 32
        OR CONVERT(varbinary(max), sf.SourceFileSha256) <> CONVERT(varbinary(max), @ExpectedSourceHash))
)
    THROW 52207, N'Registered BNetzA source SHA-256 is not the approved 32-byte value.', 1;

IF (SELECT COUNT_BIG(*)
    FROM ctl.SourceFileHashes AS h
    WHERE h.SourceFileId = @SourceFileId
      AND h.HashAlgorithm COLLATE Latin1_General_100_BIN2 = 'SHA-256' COLLATE Latin1_General_100_BIN2
      AND h.IsVerified = 1
      AND DATALENGTH(h.HashValue) = 32
      AND CONVERT(varbinary(max), h.HashValue) = CONVERT(varbinary(max), @ExpectedSourceHash)) <> 1
    OR EXISTS
    (
        SELECT 1
        FROM ctl.SourceFileHashes AS h
        WHERE h.SourceFileId = @SourceFileId
          AND h.IsVerified = 1
          AND (h.HashAlgorithm COLLATE Latin1_General_100_BIN2 <> 'SHA-256' COLLATE Latin1_General_100_BIN2
            OR DATALENGTH(h.HashValue) <> 32
            OR CONVERT(varbinary(max), h.HashValue) <> CONVERT(varbinary(max), @ExpectedSourceHash))
    )
    THROW 52208, N'Verified CTL source-hash evidence is absent, ambiguous, or conflicting.', 1;

DECLARE @SourceWorksheetCount bigint;
SELECT @SourceWorksheetCount = COUNT_BIG(*)
FROM ctl.SourceWorksheets AS sw
WHERE sw.SourceFileId = @SourceFileId
  AND sw.WorksheetOrdinal = 1
  AND sw.WorksheetName COLLATE Latin1_General_100_BIN2 = @ExpectedWorksheetName COLLATE Latin1_General_100_BIN2
  AND sw.WorksheetKind = 'Data'
  AND sw.ReferenceDate = @ExpectedReferenceDate
  AND sw.HeaderRowNumber = @ExpectedHeaderRow
  AND sw.FirstUsedRowNumber = 1
  AND sw.LastUsedRowNumber = @ExpectedLastRow
  AND sw.ReportedRowCount = @ExpectedRawRows
  AND ISNULL(sw.HasFormulaCells, 0) = 0;
IF @SourceWorksheetCount <> 1
    THROW 52209, N'Approved BNetzA worksheet metadata is absent, ambiguous, or changed.', 1;

DECLARE @SourceWorksheetId bigint;
SELECT @SourceWorksheetId = sw.SourceWorksheetId
FROM ctl.SourceWorksheets AS sw
WHERE sw.SourceFileId = @SourceFileId
  AND sw.WorksheetOrdinal = 1
  AND sw.WorksheetName COLLATE Latin1_General_100_BIN2 = @ExpectedWorksheetName COLLATE Latin1_General_100_BIN2;

/* Resource gate: a single atomic load must not start with a nearly full log
   or a volume that cannot absorb its DDL/index growth. */
DECLARE @TotalLogBytes bigint;
DECLARE @UsedLogBytes bigint;
SELECT
    @TotalLogBytes = CONVERT(bigint, total_log_size_in_bytes),
    @UsedLogBytes = CONVERT(bigint, total_log_size_in_bytes * used_log_space_in_percent / 100.0)
FROM sys.dm_db_log_space_usage;
IF @TotalLogBytes IS NULL OR @TotalLogBytes - @UsedLogBytes < @MinimumFreeBytes
    THROW 52210, N'BNetzA deployment stopped: insufficient free transaction-log capacity.', 1;
IF EXISTS
(
    SELECT 1
    FROM sys.database_files AS df
    CROSS APPLY sys.dm_os_volume_stats(DB_ID(), df.file_id) AS vs
    WHERE vs.available_bytes < @MinimumFreeBytes
)
    THROW 52211, N'BNetzA deployment stopped: insufficient free database-volume capacity.', 1;

DECLARE @RawRowsBefore bigint;
DECLARE @RawDataRowsBefore bigint;
DECLARE @RawNonDataRowsBefore bigint;
DECLARE @RawPopulatedCellsBefore bigint;
DECLARE @RawSlotRowsBefore bigint;
DECLARE @RawPopulatedSlotsBefore bigint;
DECLARE @DeclaredPointsBefore bigint;
DECLARE @InvalidDeclaredPointsBefore bigint;
DECLARE @NullRowHashesBefore bigint;
DECLARE @BadPresenceMasksBefore bigint;
DECLARE @BadDataCoordinatesBefore bigint;
DECLARE @DuplicateCoordinatesBefore bigint;
DECLARE @BadSourceIdentifiersBefore bigint;
DECLARE @BadRowKindsBefore bigint;

SELECT
    @RawRowsBefore = COUNT_BIG(*),
    @RawDataRowsBefore = COALESCE(SUM(CASE WHEN r.SourceRowKind = 'Data' THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0),
    @RawNonDataRowsBefore = COALESCE(SUM(CASE WHEN r.SourceRowKind <> 'Data' THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0),
    @NullRowHashesBefore = COALESCE(SUM(CASE WHEN r.SourceRowSha256 IS NULL OR DATALENGTH(r.SourceRowSha256) <> 32 THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0),
    @BadPresenceMasksBefore = COALESCE(SUM(CASE WHEN DATALENGTH(r.SourceColumnPresenceMask) <> 6 THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0),
    @BadDataCoordinatesBefore = COALESCE(SUM(CASE WHEN r.SourceRowKind = 'Data' AND (r.SourceRowNumber < @ExpectedDataStartRow OR r.SourceRowNumber > @ExpectedLastRow) THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0),
    @BadSourceIdentifiersBefore = COALESCE(SUM(CASE WHEN r.SourceIdentifier COLLATE Latin1_General_100_BIN2 <> (N'BNETZA|worksheet=1|row=' + CONVERT(nvarchar(20), r.SourceRowNumber)) COLLATE Latin1_General_100_BIN2 THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0),
    @BadRowKindsBefore = COALESCE(SUM(CASE WHEN r.SourceRowKind NOT IN ('Data', 'Header', 'Metadata', 'Blank') THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0)
FROM raw.BnetzaRows AS r
WHERE r.SourceFileId = @SourceFileId
  AND r.SourceWorksheetId = @SourceWorksheetId;

SELECT @RawPopulatedCellsBefore = COUNT_BIG(*)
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
WHERE r.SourceFileId = @SourceFileId
  AND r.SourceWorksheetId = @SourceWorksheetId
  AND all_values.SourceValueText IS NOT NULL;

SELECT
    @DeclaredPointsBefore = COALESCE(SUM(CASE WHEN TRY_CONVERT(bigint, NULLIF(LTRIM(RTRIM(r.col_f)), N'')) IS NOT NULL AND TRY_CONVERT(bigint, NULLIF(LTRIM(RTRIM(r.col_f)), N'')) >= 0 THEN TRY_CONVERT(bigint, NULLIF(LTRIM(RTRIM(r.col_f)), N'')) ELSE CONVERT(bigint, 0) END), 0),
    @InvalidDeclaredPointsBefore = COALESCE(SUM(CASE WHEN r.col_f IS NULL OR NULLIF(LTRIM(RTRIM(r.col_f)), N'') IS NULL OR TRY_CONVERT(bigint, NULLIF(LTRIM(RTRIM(r.col_f)), N'')) IS NULL OR TRY_CONVERT(bigint, NULLIF(LTRIM(RTRIM(r.col_f)), N'')) < 0 THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0)
FROM raw.BnetzaRows AS r
WHERE r.SourceFileId = @SourceFileId
  AND r.SourceWorksheetId = @SourceWorksheetId
  AND r.SourceRowKind = 'Data';

SELECT
    @RawSlotRowsBefore = COUNT_BIG(*),
    @RawPopulatedSlotsBefore = COALESCE(SUM(CASE WHEN NULLIF(LTRIM(RTRIM(COALESCE(p.ConnectorTypes, N''))), N'') IS NOT NULL OR NULLIF(LTRIM(RTRIM(COALESCE(p.ConnectorPower, N''))), N'') IS NOT NULL OR NULLIF(LTRIM(RTRIM(COALESCE(p.EvseId, N''))), N'') IS NOT NULL OR NULLIF(LTRIM(RTRIM(COALESCE(p.PublicKey, N''))), N'') IS NOT NULL THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0)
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
WHERE r.SourceFileId = @SourceFileId
  AND r.SourceWorksheetId = @SourceWorksheetId
  AND r.SourceRowKind = 'Data';

SELECT @DuplicateCoordinatesBefore = COALESCE(SUM(CONVERT(bigint, DuplicateCount - 1)), 0)
FROM
(
    SELECT r.SourceFileId, r.SourceWorksheetId, r.SourceRowNumber, COUNT_BIG(*) AS DuplicateCount
    FROM raw.BnetzaRows AS r
    WHERE r.SourceFileId = @SourceFileId AND r.SourceWorksheetId = @SourceWorksheetId
    GROUP BY r.SourceFileId, r.SourceWorksheetId, r.SourceRowNumber
    HAVING COUNT_BIG(*) > 1
) AS duplicates;

IF @RawRowsBefore <> @ExpectedRawRows
    OR @RawDataRowsBefore <> @ExpectedDataRows
    OR @RawNonDataRowsBefore <> @ExpectedNonDataRows
    OR @RawPopulatedCellsBefore <> @ExpectedPopulatedCells
    OR @RawSlotRowsBefore <> @ExpectedSlotRows
    OR @RawPopulatedSlotsBefore <> @ExpectedPopulatedSlots
    OR @DeclaredPointsBefore <> @ExpectedDeclaredPoints
    OR @InvalidDeclaredPointsBefore <> 0
    OR @NullRowHashesBefore <> 0
    OR @BadPresenceMasksBefore <> 0
    OR @BadDataCoordinatesBefore <> 0
    OR @DuplicateCoordinatesBefore <> 0
    OR @BadSourceIdentifiersBefore <> 0
    OR @BadRowKindsBefore <> 0
    THROW 52212, N'BNetzA RAW inventory, lineage, mask, or source-derived count gate failed.', 1;

/* The offline source audit supplies these immutable observations. They are
   emitted in the evidence result and are not treated as a SQL serialization
   substitute for the Python reader's byte-stream chain definition. */
IF LEN(@ExpectedRowHashChain) <> 64 OR LEN(@ExpectedPresenceMaskChain) <> 64
    THROW 52213, N'BNetzA immutable source-chain evidence is malformed.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

    /* Recheck the source immediately before the first persistent write. */
    IF (SELECT COUNT_BIG(*) FROM raw.BnetzaRows WHERE SourceFileId = @SourceFileId AND SourceWorksheetId = @SourceWorksheetId AND SourceRowKind = 'Data') <> @ExpectedDataRows
        THROW 52214, N'BNetzA RAW Data coverage changed before transaction writes.', 1;
    IF (SELECT COUNT_BIG(*) FROM ctl.SourceWorksheets WHERE SourceFileId = @SourceFileId AND SourceWorksheetId = @SourceWorksheetId AND WorksheetName COLLATE Latin1_General_100_BIN2 = @ExpectedWorksheetName COLLATE Latin1_General_100_BIN2 AND ReferenceDate = @ExpectedReferenceDate) <> 1
        THROW 52215, N'BNetzA worksheet lineage changed before transaction writes.', 1;
    IF EXISTS
    (
        SELECT 1
        FROM sys.objects AS o
        WHERE o.schema_id = SCHEMA_ID(N'dbo')
          AND o.name IN (N'BnetzaEquipmentObservation', N'BnetzaPointSlotOccurrence', N'vBnetzaPopulatedPointSlot')
    )
        THROW 52216, N'BNetzA typed target appeared concurrently before creation.', 1;

    CREATE TABLE dbo.BnetzaEquipmentObservation
    (
        SourceFileId             bigint NOT NULL,
        SourceWorksheetId        bigint NOT NULL,
        SourceRowNumber          int NOT NULL,
        SourceFileName           nvarchar(260) COLLATE Latin1_General_100_BIN2 NOT NULL,
        SourceVersionCode        varchar(10) COLLATE Latin1_General_100_BIN2 NOT NULL,
        SourceFileSha256         varbinary(32) NOT NULL,
        WorksheetName            nvarchar(255) COLLATE Latin1_General_100_BIN2 NOT NULL,
        WorksheetOrdinal         smallint NOT NULL,
        ReferenceDate             date NOT NULL,
        SourceIdentifier         nvarchar(512) COLLATE Latin1_General_100_BIN2 NOT NULL,
        SourceRowKind             varchar(20) COLLATE Latin1_General_100_BIN2 NOT NULL,
        SourceColumnCount         tinyint NOT NULL,
        SourceColumnPresenceMask  varbinary(6) NOT NULL,
        SourceRowSha256            varbinary(32) NOT NULL,

        EquipmentIdText            nvarchar(max) COLLATE Latin1_General_100_BIN2 NULL,
        OperatorNameText           nvarchar(max) COLLATE Latin1_General_100_BIN2 NULL,
        DisplayNameText            nvarchar(max) COLLATE Latin1_General_100_BIN2 NULL,
        StatusText                 nvarchar(max) COLLATE Latin1_General_100_BIN2 NULL,
        EquipmentTypeText          nvarchar(max) COLLATE Latin1_General_100_BIN2 NULL,
        DeclaredPointCountText     nvarchar(max) COLLATE Latin1_General_100_BIN2 NULL,
        EquipmentNominalPowerText  nvarchar(max) COLLATE Latin1_General_100_BIN2 NULL,
        CommissioningDateText      nvarchar(max) COLLATE Latin1_General_100_BIN2 NULL,
        StreetText                 nvarchar(max) COLLATE Latin1_General_100_BIN2 NULL,
        HouseNumberText            nvarchar(max) COLLATE Latin1_General_100_BIN2 NULL,
        AddressAdditionText        nvarchar(max) COLLATE Latin1_General_100_BIN2 NULL,
        PostalCodeText             nvarchar(max) COLLATE Latin1_General_100_BIN2 NULL,
        CityText                   nvarchar(max) COLLATE Latin1_General_100_BIN2 NULL,
        DistrictText               nvarchar(max) COLLATE Latin1_General_100_BIN2 NULL,
        StateText                  nvarchar(max) COLLATE Latin1_General_100_BIN2 NULL,
        LatitudeText               nvarchar(max) COLLATE Latin1_General_100_BIN2 NULL,
        LongitudeText              nvarchar(max) COLLATE Latin1_General_100_BIN2 NULL,
        SiteNameText               nvarchar(max) COLLATE Latin1_General_100_BIN2 NULL,
        ParkingInformationText     nvarchar(max) COLLATE Latin1_General_100_BIN2 NULL,
        PaymentMethodsText         nvarchar(max) COLLATE Latin1_General_100_BIN2 NULL,
        OpeningHoursText           nvarchar(max) COLLATE Latin1_General_100_BIN2 NULL,
        OpeningWeekdaysText        nvarchar(max) COLLATE Latin1_General_100_BIN2 NULL,
        OpeningTimesText           nvarchar(max) COLLATE Latin1_General_100_BIN2 NULL,

        CONSTRAINT PK_BnetzaEquipmentObservation_SourceCoordinate
            PRIMARY KEY CLUSTERED (SourceFileId, SourceWorksheetId, SourceRowNumber),
        CONSTRAINT FK_BnetzaEquipmentObservation_SourceFile
            FOREIGN KEY (SourceFileId) REFERENCES ctl.SourceFiles (SourceFileId),
        CONSTRAINT FK_BnetzaEquipmentObservation_SourceWorksheet
            FOREIGN KEY (SourceFileId, SourceWorksheetId) REFERENCES ctl.SourceWorksheets (SourceFileId, SourceWorksheetId),
        CONSTRAINT FK_BnetzaEquipmentObservation_RawCoordinate
            FOREIGN KEY (SourceFileId, SourceWorksheetId, SourceRowNumber) REFERENCES raw.BnetzaRows (SourceFileId, SourceWorksheetId, SourceRowNumber),
        CONSTRAINT CK_BnetzaEquipmentObservation_SourceRowNumber CHECK (SourceRowNumber >= 1),
        CONSTRAINT CK_BnetzaEquipmentObservation_SourceRowKind CHECK (SourceRowKind = 'Data'),
        CONSTRAINT CK_BnetzaEquipmentObservation_SourceColumnCount CHECK (SourceColumnCount = 47),
        CONSTRAINT CK_BnetzaEquipmentObservation_SourceMask CHECK (DATALENGTH(SourceColumnPresenceMask) = 6),
        CONSTRAINT CK_BnetzaEquipmentObservation_SourceRowSha256 CHECK (DATALENGTH(SourceRowSha256) = 32),
        CONSTRAINT CK_BnetzaEquipmentObservation_WorksheetOrdinal CHECK (WorksheetOrdinal = 1)
    );

    CREATE TABLE dbo.BnetzaPointSlotOccurrence
    (
        SourceFileId                         bigint NOT NULL,
        SourceWorksheetId                    bigint NOT NULL,
        SourceRowNumber                      int NOT NULL,
        SlotOrdinal                          tinyint NOT NULL,
        SourceFileName                       nvarchar(260) COLLATE Latin1_General_100_BIN2 NOT NULL,
        SourceVersionCode                    varchar(10) COLLATE Latin1_General_100_BIN2 NOT NULL,
        SourceFileSha256                     varbinary(32) NOT NULL,
        WorksheetName                        nvarchar(255) COLLATE Latin1_General_100_BIN2 NOT NULL,
        WorksheetOrdinal                     smallint NOT NULL,
        ReferenceDate                         date NOT NULL,
        SourceIdentifier                     nvarchar(512) COLLATE Latin1_General_100_BIN2 NOT NULL,
        SourceRowKind                         varchar(20) COLLATE Latin1_General_100_BIN2 NOT NULL,
        SourceColumnCount                     tinyint NOT NULL,
        SourceColumnPresenceMask              varbinary(6) NOT NULL,
        SourceRowSha256                        varbinary(32) NOT NULL,
        ConnectorTypesSourceColumnOrdinal      tinyint NOT NULL,
        ConnectorPowerSourceColumnOrdinal      tinyint NOT NULL,
        EvseIdSourceColumnOrdinal              tinyint NOT NULL,
        PublicKeySourceColumnOrdinal           tinyint NOT NULL,
        ConnectorTypesText                     nvarchar(max) COLLATE Latin1_General_100_BIN2 NULL,
        ConnectorPowerText                     nvarchar(max) COLLATE Latin1_General_100_BIN2 NULL,
        EvseIdText                             nvarchar(max) COLLATE Latin1_General_100_BIN2 NULL,
        PublicKeyText                          nvarchar(max) COLLATE Latin1_General_100_BIN2 NULL,

        CONSTRAINT PK_BnetzaPointSlotOccurrence_SourceCoordinateSlot
            PRIMARY KEY CLUSTERED (SourceFileId, SourceWorksheetId, SourceRowNumber, SlotOrdinal),
        CONSTRAINT FK_BnetzaPointSlotOccurrence_SourceFile
            FOREIGN KEY (SourceFileId) REFERENCES ctl.SourceFiles (SourceFileId),
        CONSTRAINT FK_BnetzaPointSlotOccurrence_SourceWorksheet
            FOREIGN KEY (SourceFileId, SourceWorksheetId) REFERENCES ctl.SourceWorksheets (SourceFileId, SourceWorksheetId),
        CONSTRAINT FK_BnetzaPointSlotOccurrence_RawCoordinate
            FOREIGN KEY (SourceFileId, SourceWorksheetId, SourceRowNumber) REFERENCES raw.BnetzaRows (SourceFileId, SourceWorksheetId, SourceRowNumber),
        CONSTRAINT FK_BnetzaPointSlotOccurrence_EquipmentObservation
            FOREIGN KEY (SourceFileId, SourceWorksheetId, SourceRowNumber) REFERENCES dbo.BnetzaEquipmentObservation (SourceFileId, SourceWorksheetId, SourceRowNumber),
        CONSTRAINT CK_BnetzaPointSlotOccurrence_SourceRowNumber CHECK (SourceRowNumber >= 1),
        CONSTRAINT CK_BnetzaPointSlotOccurrence_SlotOrdinal CHECK (SlotOrdinal BETWEEN 1 AND 6),
        CONSTRAINT CK_BnetzaPointSlotOccurrence_SourceRowKind CHECK (SourceRowKind = 'Data'),
        CONSTRAINT CK_BnetzaPointSlotOccurrence_SourceColumnCount CHECK (SourceColumnCount = 47),
        CONSTRAINT CK_BnetzaPointSlotOccurrence_SourceMask CHECK (DATALENGTH(SourceColumnPresenceMask) = 6),
        CONSTRAINT CK_BnetzaPointSlotOccurrence_SourceRowSha256 CHECK (DATALENGTH(SourceRowSha256) = 32),
        CONSTRAINT CK_BnetzaPointSlotOccurrence_WorksheetOrdinal CHECK (WorksheetOrdinal = 1),
        CONSTRAINT CK_BnetzaPointSlotOccurrence_ColumnOrdinals CHECK
        (
            ConnectorTypesSourceColumnOrdinal = CONVERT(tinyint, 20 + CONVERT(int, SlotOrdinal) * 4)
            AND ConnectorPowerSourceColumnOrdinal = CONVERT(tinyint, 21 + CONVERT(int, SlotOrdinal) * 4)
            AND EvseIdSourceColumnOrdinal = CONVERT(tinyint, 22 + CONVERT(int, SlotOrdinal) * 4)
            AND PublicKeySourceColumnOrdinal = CONVERT(tinyint, 23 + CONVERT(int, SlotOrdinal) * 4)
        )
    );

    INSERT dbo.BnetzaEquipmentObservation
    (
        SourceFileId, SourceWorksheetId, SourceRowNumber, SourceFileName,
        SourceVersionCode, SourceFileSha256, WorksheetName, WorksheetOrdinal,
        ReferenceDate, SourceIdentifier, SourceRowKind, SourceColumnCount,
        SourceColumnPresenceMask, SourceRowSha256,
        EquipmentIdText, OperatorNameText, DisplayNameText, StatusText,
        EquipmentTypeText, DeclaredPointCountText, EquipmentNominalPowerText,
        CommissioningDateText, StreetText, HouseNumberText, AddressAdditionText,
        PostalCodeText, CityText, DistrictText, StateText, LatitudeText,
        LongitudeText, SiteNameText, ParkingInformationText, PaymentMethodsText,
        OpeningHoursText, OpeningWeekdaysText, OpeningTimesText
    )
    SELECT
        r.SourceFileId, r.SourceWorksheetId, r.SourceRowNumber, sf.SourceFileName,
        @ExpectedSourceVersionCode, sf.SourceFileSha256, sw.WorksheetName,
        sw.WorksheetOrdinal, sw.ReferenceDate, r.SourceIdentifier, r.SourceRowKind,
        CONVERT(tinyint, 47), r.SourceColumnPresenceMask, r.SourceRowSha256,
        r.col_a, r.col_b, r.col_c, r.col_d, r.col_e, r.col_f, r.col_g, r.col_h,
        r.col_i, r.col_j, r.col_k, r.col_l, r.col_m, r.col_n, r.col_o, r.col_p,
        r.col_q, r.col_r, r.col_s, r.col_t, r.col_u, r.col_v, r.col_w
    FROM raw.BnetzaRows AS r
    INNER JOIN ctl.SourceFiles AS sf
        ON sf.SourceFileId = r.SourceFileId
    INNER JOIN ctl.SourceWorksheets AS sw
        ON sw.SourceFileId = r.SourceFileId
       AND sw.SourceWorksheetId = r.SourceWorksheetId
    WHERE r.SourceFileId = @SourceFileId
      AND r.SourceWorksheetId = @SourceWorksheetId
      AND r.SourceRowKind = 'Data';

    INSERT dbo.BnetzaPointSlotOccurrence
    (
        SourceFileId, SourceWorksheetId, SourceRowNumber, SlotOrdinal,
        SourceFileName, SourceVersionCode, SourceFileSha256, WorksheetName,
        WorksheetOrdinal, ReferenceDate, SourceIdentifier, SourceRowKind,
        SourceColumnCount, SourceColumnPresenceMask, SourceRowSha256,
        ConnectorTypesSourceColumnOrdinal, ConnectorPowerSourceColumnOrdinal,
        EvseIdSourceColumnOrdinal, PublicKeySourceColumnOrdinal,
        ConnectorTypesText, ConnectorPowerText, EvseIdText, PublicKeyText
    )
    SELECT
        r.SourceFileId, r.SourceWorksheetId, r.SourceRowNumber, p.SlotOrdinal,
        sf.SourceFileName, @ExpectedSourceVersionCode, sf.SourceFileSha256,
        sw.WorksheetName, sw.WorksheetOrdinal, sw.ReferenceDate, r.SourceIdentifier,
        r.SourceRowKind, CONVERT(tinyint, 47), r.SourceColumnPresenceMask,
        r.SourceRowSha256, p.ConnectorTypesSourceColumnOrdinal,
        p.ConnectorPowerSourceColumnOrdinal, p.EvseIdSourceColumnOrdinal,
        p.PublicKeySourceColumnOrdinal, p.ConnectorTypesText, p.ConnectorPowerText,
        p.EvseIdText, p.PublicKeyText
    FROM raw.BnetzaRows AS r
    INNER JOIN ctl.SourceFiles AS sf
        ON sf.SourceFileId = r.SourceFileId
    INNER JOIN ctl.SourceWorksheets AS sw
        ON sw.SourceFileId = r.SourceFileId
       AND sw.SourceWorksheetId = r.SourceWorksheetId
    CROSS APPLY
    (
        VALUES
            (CONVERT(tinyint, 1), CONVERT(tinyint, 24), CONVERT(tinyint, 25), CONVERT(tinyint, 26), CONVERT(tinyint, 27), r.col_x, r.col_y, r.col_z, r.col_aa),
            (CONVERT(tinyint, 2), CONVERT(tinyint, 28), CONVERT(tinyint, 29), CONVERT(tinyint, 30), CONVERT(tinyint, 31), r.col_ab, r.col_ac, r.col_ad, r.col_ae),
            (CONVERT(tinyint, 3), CONVERT(tinyint, 32), CONVERT(tinyint, 33), CONVERT(tinyint, 34), CONVERT(tinyint, 35), r.col_af, r.col_ag, r.col_ah, r.col_ai),
            (CONVERT(tinyint, 4), CONVERT(tinyint, 36), CONVERT(tinyint, 37), CONVERT(tinyint, 38), CONVERT(tinyint, 39), r.col_aj, r.col_ak, r.col_al, r.col_am),
            (CONVERT(tinyint, 5), CONVERT(tinyint, 40), CONVERT(tinyint, 41), CONVERT(tinyint, 42), CONVERT(tinyint, 43), r.col_an, r.col_ao, r.col_ap, r.col_aq),
            (CONVERT(tinyint, 6), CONVERT(tinyint, 44), CONVERT(tinyint, 45), CONVERT(tinyint, 46), CONVERT(tinyint, 47), r.col_ar, r.col_as, r.col_at, r.col_au)
    ) AS p
    (
        SlotOrdinal, ConnectorTypesSourceColumnOrdinal, ConnectorPowerSourceColumnOrdinal,
        EvseIdSourceColumnOrdinal, PublicKeySourceColumnOrdinal,
        ConnectorTypesText, ConnectorPowerText, EvseIdText, PublicKeyText
    )
    WHERE r.SourceFileId = @SourceFileId
      AND r.SourceWorksheetId = @SourceWorksheetId
      AND r.SourceRowKind = 'Data';

    EXEC
    (
        N'CREATE VIEW dbo.vBnetzaPopulatedPointSlot AS
          SELECT SourceFileId, SourceWorksheetId, SourceRowNumber, SlotOrdinal,
                 SourceFileName, SourceVersionCode, SourceFileSha256, WorksheetName,
                 WorksheetOrdinal, ReferenceDate, SourceIdentifier, SourceRowKind,
                 SourceColumnCount, SourceColumnPresenceMask, SourceRowSha256,
                 ConnectorTypesSourceColumnOrdinal, ConnectorPowerSourceColumnOrdinal,
                 EvseIdSourceColumnOrdinal, PublicKeySourceColumnOrdinal,
                 ConnectorTypesText, ConnectorPowerText, EvseIdText, PublicKeyText
          FROM dbo.BnetzaPointSlotOccurrence
          WHERE NULLIF(LTRIM(RTRIM(COALESCE(ConnectorTypesText, N''''))), N'''') IS NOT NULL
             OR NULLIF(LTRIM(RTRIM(COALESCE(ConnectorPowerText, N''''))), N'''') IS NOT NULL
             OR NULLIF(LTRIM(RTRIM(COALESCE(EvseIdText, N''''))), N'''') IS NOT NULL
             OR NULLIF(LTRIM(RTRIM(COALESCE(PublicKeyText, N''''))), N'''') IS NOT NULL;'
    );

    DECLARE @EquipmentRowsAfter bigint = (SELECT COUNT_BIG(*) FROM dbo.BnetzaEquipmentObservation);
    DECLARE @PointRowsAfter bigint = (SELECT COUNT_BIG(*) FROM dbo.BnetzaPointSlotOccurrence);
    IF @EquipmentRowsAfter <> @ExpectedDataRows OR @PointRowsAfter <> @ExpectedSlotRows
        THROW 52217, N'BNetzA typed physical row counts failed before commit.', 1;
    IF @EquipmentRowsAfter * CONVERT(bigint, 23) + @PointRowsAfter * CONVERT(bigint, 4) <> @ExpectedDataPositions
        THROW 52218, N'BNetzA typed 47-position coverage arithmetic failed before commit.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM raw.BnetzaRows AS r
        LEFT JOIN dbo.BnetzaEquipmentObservation AS e
          ON e.SourceFileId = r.SourceFileId
         AND e.SourceWorksheetId = r.SourceWorksheetId
         AND e.SourceRowNumber = r.SourceRowNumber
        WHERE r.SourceFileId = @SourceFileId
          AND r.SourceWorksheetId = @SourceWorksheetId
          AND r.SourceRowKind = 'Data'
          AND e.SourceFileId IS NULL
    )
        THROW 52219, N'BNetzA typed equipment coverage has an omitted RAW Data coordinate.', 1;
    IF EXISTS
    (
        SELECT 1
        FROM dbo.BnetzaEquipmentObservation AS e
        LEFT JOIN raw.BnetzaRows AS r
          ON r.SourceFileId = e.SourceFileId
         AND r.SourceWorksheetId = e.SourceWorksheetId
         AND r.SourceRowNumber = e.SourceRowNumber
        WHERE r.BnetzaRowId IS NULL OR r.SourceRowKind <> 'Data'
    )
        THROW 52220, N'BNetzA typed equipment coverage contains an extra or non-Data coordinate.', 1;
    IF EXISTS
    (
        SELECT e.SourceFileId, e.SourceWorksheetId, e.SourceRowNumber
        FROM dbo.BnetzaEquipmentObservation AS e
        LEFT JOIN dbo.BnetzaPointSlotOccurrence AS p
          ON p.SourceFileId = e.SourceFileId
         AND p.SourceWorksheetId = e.SourceWorksheetId
         AND p.SourceRowNumber = e.SourceRowNumber
        GROUP BY e.SourceFileId, e.SourceWorksheetId, e.SourceRowNumber
        HAVING COUNT_BIG(p.SlotOrdinal) <> 6
    )
        THROW 52221, N'BNetzA typed slot membership is not exactly six rows per equipment coordinate.', 1;
    IF EXISTS
    (
        SELECT SourceFileId, SourceWorksheetId, SourceRowNumber, SlotOrdinal
        FROM dbo.BnetzaPointSlotOccurrence
        GROUP BY SourceFileId, SourceWorksheetId, SourceRowNumber, SlotOrdinal
        HAVING COUNT_BIG(*) <> 1
    )
        THROW 52222, N'BNetzA typed slot coordinate duplicate detected.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM dbo.BnetzaEquipmentObservation AS e
        INNER JOIN raw.BnetzaRows AS r
          ON r.SourceFileId = e.SourceFileId
         AND r.SourceWorksheetId = e.SourceWorksheetId
         AND r.SourceRowNumber = e.SourceRowNumber
        WHERE CONVERT(varbinary(max), e.SourceIdentifier) <> CONVERT(varbinary(max), r.SourceIdentifier)
           OR e.SourceRowKind <> r.SourceRowKind COLLATE Latin1_General_100_BIN2
           OR DATALENGTH(e.SourceColumnPresenceMask) <> DATALENGTH(r.SourceColumnPresenceMask)
           OR CONVERT(varbinary(max), e.SourceColumnPresenceMask) <> CONVERT(varbinary(max), r.SourceColumnPresenceMask)
           OR DATALENGTH(e.SourceRowSha256) <> DATALENGTH(r.SourceRowSha256)
           OR CONVERT(varbinary(max), e.SourceRowSha256) <> CONVERT(varbinary(max), r.SourceRowSha256)
    )
        THROW 52223, N'BNetzA equipment lineage metadata is not byte-exact to RAW.', 1;
    IF EXISTS
    (
        SELECT 1
        FROM dbo.BnetzaPointSlotOccurrence AS p
        INNER JOIN raw.BnetzaRows AS r
          ON r.SourceFileId = p.SourceFileId
         AND r.SourceWorksheetId = p.SourceWorksheetId
         AND r.SourceRowNumber = p.SourceRowNumber
        WHERE CONVERT(varbinary(max), p.SourceIdentifier) <> CONVERT(varbinary(max), r.SourceIdentifier)
           OR p.SourceRowKind <> r.SourceRowKind COLLATE Latin1_General_100_BIN2
           OR DATALENGTH(p.SourceColumnPresenceMask) <> DATALENGTH(r.SourceColumnPresenceMask)
           OR CONVERT(varbinary(max), p.SourceColumnPresenceMask) <> CONVERT(varbinary(max), r.SourceColumnPresenceMask)
           OR DATALENGTH(p.SourceRowSha256) <> DATALENGTH(r.SourceRowSha256)
           OR CONVERT(varbinary(max), p.SourceRowSha256) <> CONVERT(varbinary(max), r.SourceRowSha256)
    )
        THROW 52224, N'BNetzA slot lineage metadata is not byte-exact to RAW.', 1;

    DECLARE @EquipmentTextMismatchCount bigint = 0;
    ;WITH SourceValues AS
    (
        SELECT r.SourceFileId, r.SourceWorksheetId, r.SourceRowNumber,
               v.SourceColumnOrdinal, v.SourceValueText
        FROM raw.BnetzaRows AS r
        CROSS APPLY
        (
            VALUES
                (CONVERT(tinyint, 1), r.col_a), (CONVERT(tinyint, 2), r.col_b),
                (CONVERT(tinyint, 3), r.col_c), (CONVERT(tinyint, 4), r.col_d),
                (CONVERT(tinyint, 5), r.col_e), (CONVERT(tinyint, 6), r.col_f),
                (CONVERT(tinyint, 7), r.col_g), (CONVERT(tinyint, 8), r.col_h),
                (CONVERT(tinyint, 9), r.col_i), (CONVERT(tinyint, 10), r.col_j),
                (CONVERT(tinyint, 11), r.col_k), (CONVERT(tinyint, 12), r.col_l),
                (CONVERT(tinyint, 13), r.col_m), (CONVERT(tinyint, 14), r.col_n),
                (CONVERT(tinyint, 15), r.col_o), (CONVERT(tinyint, 16), r.col_p),
                (CONVERT(tinyint, 17), r.col_q), (CONVERT(tinyint, 18), r.col_r),
                (CONVERT(tinyint, 19), r.col_s), (CONVERT(tinyint, 20), r.col_t),
                (CONVERT(tinyint, 21), r.col_u), (CONVERT(tinyint, 22), r.col_v),
                (CONVERT(tinyint, 23), r.col_w)
        ) AS v(SourceColumnOrdinal, SourceValueText)
        WHERE r.SourceFileId = @SourceFileId AND r.SourceWorksheetId = @SourceWorksheetId AND r.SourceRowKind = 'Data'
    ), TypedValues AS
    (
        SELECT e.SourceFileId, e.SourceWorksheetId, e.SourceRowNumber,
               v.SourceColumnOrdinal, v.SourceValueText
        FROM dbo.BnetzaEquipmentObservation AS e
        CROSS APPLY
        (
            VALUES
                (CONVERT(tinyint, 1), e.EquipmentIdText), (CONVERT(tinyint, 2), e.OperatorNameText),
                (CONVERT(tinyint, 3), e.DisplayNameText), (CONVERT(tinyint, 4), e.StatusText),
                (CONVERT(tinyint, 5), e.EquipmentTypeText), (CONVERT(tinyint, 6), e.DeclaredPointCountText),
                (CONVERT(tinyint, 7), e.EquipmentNominalPowerText), (CONVERT(tinyint, 8), e.CommissioningDateText),
                (CONVERT(tinyint, 9), e.StreetText), (CONVERT(tinyint, 10), e.HouseNumberText),
                (CONVERT(tinyint, 11), e.AddressAdditionText), (CONVERT(tinyint, 12), e.PostalCodeText),
                (CONVERT(tinyint, 13), e.CityText), (CONVERT(tinyint, 14), e.DistrictText),
                (CONVERT(tinyint, 15), e.StateText), (CONVERT(tinyint, 16), e.LatitudeText),
                (CONVERT(tinyint, 17), e.LongitudeText), (CONVERT(tinyint, 18), e.SiteNameText),
                (CONVERT(tinyint, 19), e.ParkingInformationText), (CONVERT(tinyint, 20), e.PaymentMethodsText),
                (CONVERT(tinyint, 21), e.OpeningHoursText), (CONVERT(tinyint, 22), e.OpeningWeekdaysText),
                (CONVERT(tinyint, 23), e.OpeningTimesText)
        ) AS v(SourceColumnOrdinal, SourceValueText)
    )
    SELECT @EquipmentTextMismatchCount = COUNT_BIG(*)
    FROM SourceValues AS s
    FULL OUTER JOIN TypedValues AS t
      ON t.SourceFileId = s.SourceFileId
     AND t.SourceWorksheetId = s.SourceWorksheetId
     AND t.SourceRowNumber = s.SourceRowNumber
     AND t.SourceColumnOrdinal = s.SourceColumnOrdinal
    WHERE s.SourceFileId IS NULL OR t.SourceFileId IS NULL
       OR (s.SourceValueText IS NULL AND t.SourceValueText IS NOT NULL)
       OR (s.SourceValueText IS NOT NULL AND t.SourceValueText IS NULL)
       OR (s.SourceValueText IS NOT NULL AND t.SourceValueText IS NOT NULL
           AND (DATALENGTH(s.SourceValueText) <> DATALENGTH(t.SourceValueText)
             OR CONVERT(varbinary(max), s.SourceValueText) <> CONVERT(varbinary(max), t.SourceValueText)));

    DECLARE @SlotTextMismatchCount bigint = 0;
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
        WHERE r.SourceFileId = @SourceFileId AND r.SourceWorksheetId = @SourceWorksheetId AND r.SourceRowKind = 'Data'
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
    )
    SELECT @SlotTextMismatchCount = COUNT_BIG(*)
    FROM SourceValues AS s
    FULL OUTER JOIN TypedValues AS t
      ON t.SourceFileId = s.SourceFileId
     AND t.SourceWorksheetId = s.SourceWorksheetId
     AND t.SourceRowNumber = s.SourceRowNumber
     AND t.SlotOrdinal = s.SlotOrdinal
     AND t.SourceColumnOrdinal = s.SourceColumnOrdinal
    WHERE s.SourceFileId IS NULL OR t.SourceFileId IS NULL
       OR (s.SourceValueText IS NULL AND t.SourceValueText IS NOT NULL)
       OR (s.SourceValueText IS NOT NULL AND t.SourceValueText IS NULL)
       OR (s.SourceValueText IS NOT NULL AND t.SourceValueText IS NOT NULL
           AND (DATALENGTH(s.SourceValueText) <> DATALENGTH(t.SourceValueText)
             OR CONVERT(varbinary(max), s.SourceValueText) <> CONVERT(varbinary(max), t.SourceValueText)));

    IF @EquipmentTextMismatchCount <> 0 OR @SlotTextMismatchCount <> 0
        THROW 52225, N'BNetzA typed text is not NULL/empty/Unicode byte-exact to RAW.', 1;

    DECLARE @ViewPopulatedSlots bigint = (SELECT COUNT_BIG(*) FROM dbo.vBnetzaPopulatedPointSlot);
    IF @ViewPopulatedSlots <> @ExpectedPopulatedSlots
        THROW 52226, N'BNetzA populated-point-slot view classification failed.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM sys.foreign_keys AS fk
        INNER JOIN sys.tables AS t ON t.object_id = fk.parent_object_id
        WHERE t.name IN (N'BnetzaEquipmentObservation', N'BnetzaPointSlotOccurrence')
          AND (fk.is_disabled <> 0 OR fk.is_not_trusted <> 0)
    )
        THROW 52227, N'BNetzA source-lineage foreign keys are disabled or untrusted.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM dbo.BnetzaPointSlotOccurrence AS p
        WHERE p.ConnectorTypesSourceColumnOrdinal NOT BETWEEN 24 AND 44
           OR p.ConnectorPowerSourceColumnOrdinal NOT BETWEEN 25 AND 45
           OR p.EvseIdSourceColumnOrdinal NOT BETWEEN 26 AND 46
           OR p.PublicKeySourceColumnOrdinal NOT BETWEEN 27 AND 47
    )
        THROW 52228, N'BNetzA slot-to-source-position mapping failed.', 1;

    SELECT N'BNETZA_TYPED_DEPLOYMENT_PRECOMMIT' AS CheckId,
           @SourceFileId AS SourceFileId,
           @SourceWorksheetId AS SourceWorksheetId,
           @RawRowsBefore AS RawRows,
           @RawDataRowsBefore AS RawDataRows,
           @RawPopulatedCellsBefore AS RawPopulatedCells,
           @ExpectedRowHashChain AS IndependentRowHashChainEvidence,
           @ExpectedPresenceMaskChain AS IndependentPresenceMaskChainEvidence,
           @EquipmentRowsAfter AS EquipmentObservationRows,
           @PointRowsAfter AS PointSlotOccurrenceRows,
           @EquipmentTextMismatchCount + @SlotTextMismatchCount AS SourceTextMismatchRows,
           @ViewPopulatedSlots AS PopulatedPointSlotRows,
           N'PASS' AS Status;

    COMMIT TRANSACTION;

    SELECT N'BNETZA_TYPED_DEPLOYMENT' AS CheckId,
           N'COMMITTED_PENDING_INDEPENDENT_VALIDATION' AS TransactionStatus,
           N'dbo.BnetzaEquipmentObservation' AS EquipmentTable,
           N'dbo.BnetzaPointSlotOccurrence' AS PointSlotTable,
           N'dbo.vBnetzaPopulatedPointSlot' AS PopulatedPointSlotView,
           N'No RAW, CTL, BBSR, KBA, workbook, dashboard, or export object was modified.' AS Scope;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    SELECT N'BNETZA_TYPED_DEPLOYMENT' AS CheckId,
           N'ROLLEDBACK' AS TransactionStatus,
           ERROR_NUMBER() AS ErrorNumber,
           ERROR_MESSAGE() AS ErrorMessage,
           CASE WHEN OBJECT_ID(N'dbo.BnetzaEquipmentObservation', N'U') IS NULL
                  AND OBJECT_ID(N'dbo.BnetzaPointSlotOccurrence', N'U') IS NULL
                  AND OBJECT_ID(N'dbo.vBnetzaPopulatedPointSlot', N'V') IS NULL
                THEN N'PASS_TARGETS_ABSENT'
                ELSE N'REVIEW_TARGET_STATE'
           END AS RollbackTargetState;
    THROW;
END CATCH;
