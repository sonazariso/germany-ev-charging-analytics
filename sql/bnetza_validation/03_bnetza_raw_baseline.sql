/*
    Immutable BNetzA RAW/CTL baseline fingerprint. READ ONLY.
    Run before and after the approved typed migration and compare the emitted
    BNETZA_RAW_BASELINE_* lines exactly. The JSON payload preserves NULL versus
    empty text and source-coordinate order.
*/
USE [GermanyEVCharging];
SET NOCOUNT ON;
SET XACT_ABORT ON;

IF DB_NAME() <> N'GermanyEVCharging'
    THROW 52400, N'Unexpected database.', 1;
IF CONVERT(nvarchar(128), SERVERPROPERTY(N'MachineName')) <> N'WS2025'
    THROW 52401, N'Unexpected host.', 1;
IF CONVERT(nvarchar(128), SERVERPROPERTY(N'InstanceName')) <> N'SQLEXPRESS'
    THROW 52402, N'Unexpected SQL Server instance.', 1;
IF SUSER_SNAME() COLLATE Latin1_General_100_BIN2 <> N'ws2025\saeed' COLLATE Latin1_General_100_BIN2
    THROW 52403, N'Baseline requires the approved ws2025\saeed identity.', 1;

DECLARE @ExpectedHash varbinary(32) = CONVERT(varbinary(32), '1e82c1734b17e17e51092a0f9460a5e204888569fb12aa5940b30e9cdb726342', 2);
DECLARE @SourceId bigint;
DECLARE @SheetId bigint;
DECLARE @RawPayloadFingerprint varbinary(32);
DECLARE @ControlFingerprint varbinary(32);

IF (SELECT COUNT_BIG(*) FROM ctl.SourceFiles AS sf
    WHERE sf.SourceSystemCode = 'BNETZA'
      AND sf.SourceFileName COLLATE Latin1_General_100_BIN2 = N'Ladesaeulenregister_BNetzA_2026-09-30.xlsx' COLLATE Latin1_General_100_BIN2
      AND CONVERT(varbinary(max), sf.SourceFileSha256) = CONVERT(varbinary(max), @ExpectedHash)) <> 1
    THROW 52404, N'Approved BNetzA source is absent or ambiguous.', 1;

SELECT @SourceId = sf.SourceFileId
FROM ctl.SourceFiles AS sf
WHERE sf.SourceSystemCode = 'BNETZA'
  AND sf.SourceFileName COLLATE Latin1_General_100_BIN2 = N'Ladesaeulenregister_BNetzA_2026-09-30.xlsx' COLLATE Latin1_General_100_BIN2
  AND CONVERT(varbinary(max), sf.SourceFileSha256) = CONVERT(varbinary(max), @ExpectedHash);

SELECT @SheetId = sw.SourceWorksheetId
FROM ctl.SourceWorksheets AS sw
WHERE sw.SourceFileId = @SourceId AND sw.WorksheetOrdinal = 1
  AND sw.WorksheetName COLLATE Latin1_General_100_BIN2 = (N'Lades' + NCHAR(0x00E4) + N'ulenregister') COLLATE Latin1_General_100_BIN2;

IF @SheetId IS NULL
    THROW 52405, N'Approved BNetzA worksheet is absent.', 1;

/* Stable logical RAW fingerprint: source coordinate order, all lineage
   metadata, and all 47 source values with INCLUDE_NULL_VALUES. */
SELECT @RawPayloadFingerprint = HASHBYTES
(
    'SHA2_256',
    CONVERT(varbinary(max),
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
    'SHA2_256',
    CONVERT(varbinary(max),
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

PRINT N'BNETZA_RAW_BASELINE_SOURCE_ID=' + CONVERT(nvarchar(30), @SourceId);
PRINT N'BNETZA_RAW_BASELINE_WORKSHEET_ID=' + CONVERT(nvarchar(30), @SheetId);
PRINT N'BNETZA_RAW_BASELINE_PAYLOAD_SHA256=' + CONVERT(varchar(64), @RawPayloadFingerprint, 2);
PRINT N'BNETZA_RAW_BASELINE_CONTROL_SHA256=' + CONVERT(varchar(64), @ControlFingerprint, 2);

SELECT N'BNETZA_RAW_BASELINE' AS CheckId,
       @SourceId AS SourceFileId,
       @SheetId AS SourceWorksheetId,
       (SELECT COUNT_BIG(*) FROM raw.BnetzaRows WHERE SourceFileId = @SourceId AND SourceWorksheetId = @SheetId) AS RawRows,
       (SELECT COUNT_BIG(*) FROM raw.BnetzaRows WHERE SourceFileId = @SourceId AND SourceWorksheetId = @SheetId AND SourceRowKind = 'Data') AS DataRows,
       CONVERT(varchar(64), @RawPayloadFingerprint, 2) AS RawPayloadFingerprint,
       CONVERT(varchar(64), @ControlFingerprint, 2) AS ControlFingerprint,
       N'PASS' AS FinalStatus;
