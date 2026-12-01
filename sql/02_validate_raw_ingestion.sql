/*
    GermanyEVCharging - Phase 1 RAW validation

    REVIEW-ONLY, READ-ONLY SQL
    ---------------------------
    This file contains post-ingestion SELECT statements only.  It does not
    import source data, create database objects, update metadata, or execute
    a transaction.  Run it only after the approved DDL and loader workflow
    have been reviewed.

    The four ExpectedSha256Hex values below are the independently verified
    snapshot hashes from the original source manifest.  Each is converted
    with SQL Server binary style 2: 64 hexadecimal characters become exactly
    32 bytes in varbinary(32).  No file hash is calculated by this validator.
*/

USE [GermanyEVCharging];
GO

DECLARE @ApprovedSourceManifest TABLE
(
    ManifestOrdinal       int           NOT NULL PRIMARY KEY,
    SourceSystemCode      varchar(20)   NOT NULL,
    SourceFileName        nvarchar(260) NOT NULL,
    ExpectedSha256Hex     varchar(64)   NOT NULL,
    ManifestNote          nvarchar(200) NULL
);

INSERT @ApprovedSourceManifest
(
    ManifestOrdinal,
    SourceSystemCode,
    SourceFileName,
    ExpectedSha256Hex,
    ManifestNote
)
VALUES
    (1, 'BNETZA', N'Ladesaeulenregister_BNetzA_2026-09-30.xlsx',
        '1e82c1734b17e17e51092a0f9460a5e204888569fb12aa5940b30e9cdb726342',
        N'Verified Windows Server snapshot; BNetzA reference date 2026-09-30.'),
    (2, 'KBA', N'fz27_202601.xlsx',
        '29ab2eaa178a1c6a3463d5cad707fee1e762241304ae6bb08c29702d6e6aea31',
        N'Verified Windows Server snapshot; KBA January 2026.'),
    (3, 'KBA', N'fz27_202604.xlsx',
        '28fffaa7d2f21ede6d7f6988a717b749b759a308755c472df4d391c73a0653e7',
        N'Verified Windows Server snapshot; KBA April 2026.'),
    (4, 'KBA', N'fz27_202607.xlsx',
        'd6a26702fa6f8358cc5f0e15e88c04ac6c36527be404058674138dd9571bc803',
        N'Verified Windows Server snapshot; KBA July 2026.');

DECLARE @ExpectedRawColumns TABLE
(
    TableName  sysname NOT NULL,
    ColumnName sysname NOT NULL,
    PRIMARY KEY (TableName, ColumnName)
);

INSERT @ExpectedRawColumns (TableName, ColumnName)
VALUES
    (N'raw.BnetzaRows', N'col_a'), (N'raw.BnetzaRows', N'col_b'),
    (N'raw.BnetzaRows', N'col_c'), (N'raw.BnetzaRows', N'col_d'),
    (N'raw.BnetzaRows', N'col_e'), (N'raw.BnetzaRows', N'col_f'),
    (N'raw.BnetzaRows', N'col_g'), (N'raw.BnetzaRows', N'col_h'),
    (N'raw.BnetzaRows', N'col_i'), (N'raw.BnetzaRows', N'col_j'),
    (N'raw.BnetzaRows', N'col_k'), (N'raw.BnetzaRows', N'col_l'),
    (N'raw.BnetzaRows', N'col_m'), (N'raw.BnetzaRows', N'col_n'),
    (N'raw.BnetzaRows', N'col_o'), (N'raw.BnetzaRows', N'col_p'),
    (N'raw.BnetzaRows', N'col_q'), (N'raw.BnetzaRows', N'col_r'),
    (N'raw.BnetzaRows', N'col_s'), (N'raw.BnetzaRows', N'col_t'),
    (N'raw.BnetzaRows', N'col_u'), (N'raw.BnetzaRows', N'col_v'),
    (N'raw.BnetzaRows', N'col_w'), (N'raw.BnetzaRows', N'col_x'),
    (N'raw.BnetzaRows', N'col_y'), (N'raw.BnetzaRows', N'col_z'),
    (N'raw.BnetzaRows', N'col_aa'), (N'raw.BnetzaRows', N'col_ab'),
    (N'raw.BnetzaRows', N'col_ac'), (N'raw.BnetzaRows', N'col_ad'),
    (N'raw.BnetzaRows', N'col_ae'), (N'raw.BnetzaRows', N'col_af'),
    (N'raw.BnetzaRows', N'col_ag'), (N'raw.BnetzaRows', N'col_ah'),
    (N'raw.BnetzaRows', N'col_ai'), (N'raw.BnetzaRows', N'col_aj'),
    (N'raw.BnetzaRows', N'col_ak'), (N'raw.BnetzaRows', N'col_al'),
    (N'raw.BnetzaRows', N'col_am'), (N'raw.BnetzaRows', N'col_an'),
    (N'raw.BnetzaRows', N'col_ao'), (N'raw.BnetzaRows', N'col_ap'),
    (N'raw.BnetzaRows', N'col_aq'), (N'raw.BnetzaRows', N'col_ar'),
    (N'raw.BnetzaRows', N'col_as'), (N'raw.BnetzaRows', N'col_at'),
    (N'raw.BnetzaRows', N'col_au'),
    (N'raw.KbaRows', N'col_a'), (N'raw.KbaRows', N'col_b'),
    (N'raw.KbaRows', N'col_c'), (N'raw.KbaRows', N'col_d'),
    (N'raw.KbaRows', N'col_e'), (N'raw.KbaRows', N'col_f'),
    (N'raw.KbaRows', N'col_g'), (N'raw.KbaRows', N'col_h'),
    (N'raw.KbaRows', N'col_i'), (N'raw.KbaRows', N'col_j'),
    (N'raw.KbaRows', N'col_k'), (N'raw.KbaRows', N'col_l'),
    (N'raw.KbaRows', N'col_m'), (N'raw.KbaRows', N'col_n'),
    (N'raw.KbaRows', N'col_o');

DECLARE @ApprovedFiles TABLE
(
    ManifestOrdinal  int           NOT NULL PRIMARY KEY,
    SourceFileId     bigint        NOT NULL UNIQUE,
    SourceSystemCode varchar(20)   NOT NULL,
    SourceFileName   nvarchar(260) NOT NULL
);

INSERT @ApprovedFiles
(
    ManifestOrdinal,
    SourceFileId,
    SourceSystemCode,
    SourceFileName
)
SELECT
    m.ManifestOrdinal,
    sf.SourceFileId,
    sf.SourceSystemCode,
    sf.SourceFileName
FROM @ApprovedSourceManifest m
INNER JOIN ctl.SourceFiles sf
    ON sf.SourceSystemCode = m.SourceSystemCode
   AND sf.SourceFileName = m.SourceFileName
   AND m.ExpectedSha256Hex IS NOT NULL
   AND sf.SourceFileSha256 = TRY_CONVERT(varbinary(32), m.ExpectedSha256Hex, 2);

/* -------------------------------------------------------------------------
   1. Four independent source-workbook SHA-256 gates
   ------------------------------------------------------------------------- */

;WITH Manifest AS
(
    SELECT
        m.*,
        TRY_CONVERT(varbinary(32), m.ExpectedSha256Hex, 2) AS ExpectedSha256
    FROM @ApprovedSourceManifest m
),
NamedFiles AS
(
    SELECT
        m.ManifestOrdinal,
        sf.SourceFileId,
        sf.SourceSystemCode,
        sf.SourceFileName,
        sf.SourceFileSha256,
        m.ExpectedSha256,
        ROW_NUMBER() OVER
        (
            PARTITION BY m.ManifestOrdinal
            ORDER BY
                CASE WHEN sf.SourceFileSha256 = m.ExpectedSha256 THEN 0 ELSE 1 END,
                sf.SourceFileId DESC
        ) AS FileChoice
    FROM Manifest m
    LEFT JOIN ctl.SourceFiles sf
        ON sf.SourceSystemCode = m.SourceSystemCode
       AND sf.SourceFileName = m.SourceFileName
)
SELECT
    m.ManifestOrdinal,
    m.SourceSystemCode,
    m.SourceFileName,
    m.ExpectedSha256Hex,
    DATALENGTH(m.ExpectedSha256) AS ExpectedHashByteCount,
    CONVERT(varchar(64), m.ExpectedSha256, 2) AS ConvertedExpectedSha256Hex,
    CASE
        WHEN LEN(m.ExpectedSha256Hex) = 64
         AND DATALENGTH(m.ExpectedSha256) = 32
         AND LOWER(CONVERT(varchar(64), m.ExpectedSha256, 2))
             = LOWER(m.ExpectedSha256Hex)
            THEN 'PASS'
        ELSE 'FAIL'
    END AS Sha256ConversionStatus,
    nf.SourceFileId,
    sys.fn_varbintohexstr(nf.SourceFileSha256) AS RegisteredSha256,
    CASE
        WHEN m.ExpectedSha256Hex IS NULL
          OR LEN(m.ExpectedSha256Hex) <> 64
          OR m.ExpectedSha256 IS NULL
            THEN 'MANIFEST_HASH_REQUIRED'
        WHEN nf.SourceFileId IS NULL
            THEN 'NOT_LOADED'
        WHEN nf.SourceFileSha256 <> m.ExpectedSha256
            THEN 'FAIL_HASH_MISMATCH'
        WHEN NOT EXISTS
        (
            SELECT 1
            FROM ctl.SourceFileHashes h
            WHERE h.SourceFileId = nf.SourceFileId
              AND h.HashAlgorithm = 'SHA-256'
              AND h.HashValue = nf.SourceFileSha256
              AND h.IsVerified = 1
        ) THEN 'FAIL_UNVERIFIED'
        ELSE 'PASS'
    END AS ValidationStatus
FROM Manifest m
LEFT JOIN NamedFiles nf
    ON nf.ManifestOrdinal = m.ManifestOrdinal
   AND nf.FileChoice = 1
ORDER BY m.ManifestOrdinal;

/* Every SourceFileHashes row is historical evidence for its immutable source
   version.  A different hash attached to that version is a review condition. */
SELECT
    h.SourceFileHashId,
    h.SourceFileId,
    sf.SourceSystemCode,
    sf.SourceFileName,
    sys.fn_varbintohexstr(sf.SourceFileSha256) AS CanonicalSha256,
    sys.fn_varbintohexstr(h.HashValue) AS ObservedSha256,
    h.IsVerified,
    h.HashCapturedUtc,
    h.HashSource,
    h.VerificationNote
FROM ctl.SourceFileHashes h
INNER JOIN ctl.SourceFiles sf
    ON sf.SourceFileId = h.SourceFileId
INNER JOIN @ApprovedFiles af
    ON af.SourceFileId = sf.SourceFileId
WHERE h.HashAlgorithm <> 'SHA-256'
   OR h.HashValue <> sf.SourceFileSha256
ORDER BY h.SourceFileId, h.HashCapturedUtc, h.SourceFileHashId;

/* -------------------------------------------------------------------------
   2. Approved-scope row counts and KBA workbook/worksheet counts
   ------------------------------------------------------------------------- */

SELECT
    af.ManifestOrdinal,
    af.SourceFileId,
    af.SourceFileName,
    COUNT_BIG(r.BnetzaRowId) AS BnetzaDataRowCount,
    CONVERT(bigint, 117662) AS ExpectedBnetzaDataRowCount,
    CASE WHEN COUNT_BIG(r.BnetzaRowId) = 117662 THEN 'PASS' ELSE 'CHECK' END AS ValidationStatus
FROM @ApprovedFiles af
LEFT JOIN raw.BnetzaRows r
    ON r.SourceFileId = af.SourceFileId
   AND r.SourceRowKind = 'Data'
WHERE af.SourceSystemCode = 'BNETZA'
GROUP BY af.ManifestOrdinal, af.SourceFileId, af.SourceFileName
ORDER BY af.ManifestOrdinal;

SELECT
    COUNT(DISTINCT af.SourceFileId) AS KbaWorkbookCount,
    COUNT(DISTINCT sw.SourceWorksheetId) AS KbaWorksheetCount,
    CONVERT(int, 3) AS ExpectedKbaWorkbookCount,
    CONVERT(int, 60) AS ExpectedKbaWorksheetCount,
    CASE WHEN COUNT(DISTINCT af.SourceFileId) = 3
            AND COUNT(DISTINCT sw.SourceWorksheetId) = 60
         THEN 'PASS' ELSE 'CHECK' END AS ValidationStatus
FROM @ApprovedFiles af
LEFT JOIN ctl.SourceWorksheets sw
    ON sw.SourceFileId = af.SourceFileId
WHERE af.SourceSystemCode = 'KBA';

/* -------------------------------------------------------------------------
   3. Physical source-column counts and exact positional names
   ------------------------------------------------------------------------- */

SELECT
    e.TableName,
    COUNT(*) AS ExpectedSourceColumnCount,
    COUNT(c.column_id) AS ActualSourceColumnCount,
    CASE WHEN COUNT(*) = COUNT(c.column_id) THEN 'PASS' ELSE 'CHECK' END AS ValidationStatus
FROM @ExpectedRawColumns e
LEFT JOIN sys.tables t
    ON t.object_id = OBJECT_ID(e.TableName)
LEFT JOIN sys.columns c
    ON c.object_id = t.object_id
   AND c.name = e.ColumnName
GROUP BY e.TableName
ORDER BY e.TableName;

SELECT N'MISSING' AS Finding, e.TableName, e.ColumnName
FROM @ExpectedRawColumns e
WHERE NOT EXISTS
(
    SELECT 1
    FROM sys.columns c
    WHERE c.object_id = OBJECT_ID(e.TableName)
      AND c.name = e.ColumnName
)
UNION ALL
SELECT N'UNEXPECTED' AS Finding,
       CASE WHEN OBJECT_ID(N'raw.BnetzaRows') = c.object_id
            THEN N'raw.BnetzaRows' ELSE N'raw.KbaRows' END,
       c.name
FROM sys.columns c
WHERE c.object_id IN (OBJECT_ID(N'raw.BnetzaRows'), OBJECT_ID(N'raw.KbaRows'))
  AND c.name LIKE N'col[_]%'
  AND NOT EXISTS
  (
      SELECT 1
      FROM @ExpectedRawColumns e
      WHERE e.TableName = CASE WHEN OBJECT_ID(N'raw.BnetzaRows') = c.object_id
                              THEN N'raw.BnetzaRows' ELSE N'raw.KbaRows' END
        AND e.ColumnName = c.name
  )
ORDER BY Finding, TableName, ColumnName;

/* -------------------------------------------------------------------------
   4. Source-coordinate uniqueness and immutable row-conflict checks
   ------------------------------------------------------------------------- */

SELECT
    N'BNetzA' AS SourceSystemCode,
    r.SourceFileId,
    r.SourceWorksheetId,
    r.SourceRowNumber,
    COUNT_BIG(*) AS DuplicateRowCount
FROM raw.BnetzaRows r
INNER JOIN @ApprovedFiles af
    ON af.SourceFileId = r.SourceFileId
   AND af.SourceSystemCode = 'BNETZA'
GROUP BY r.SourceFileId, r.SourceWorksheetId, r.SourceRowNumber
HAVING COUNT_BIG(*) > 1;

SELECT
    N'KBA' AS SourceSystemCode,
    r.SourceFileId,
    r.SourceWorksheetId,
    r.SourceRowNumber,
    COUNT_BIG(*) AS DuplicateRowCount
FROM raw.KbaRows r
INNER JOIN @ApprovedFiles af
    ON af.SourceFileId = r.SourceFileId
   AND af.SourceSystemCode = 'KBA'
GROUP BY r.SourceFileId, r.SourceWorksheetId, r.SourceRowNumber
HAVING COUNT_BIG(*) > 1;

/* A non-empty result would mean that more than one row version exists at one
   source coordinate.  The unique coordinate constraints should make this
   impossible; an incoming different hash must be rejected before insert and
   must never be resolved by updating the existing raw row. */
SELECT
    N'BNetzA' AS SourceSystemCode,
    r.SourceFileId,
    r.SourceWorksheetId,
    r.SourceRowNumber,
    COUNT_BIG(*) AS RowVersionCount,
    COUNT(DISTINCT CONVERT(varchar(64), SourceRowSha256, 2)) AS DistinctRowHashCount
FROM raw.BnetzaRows r
INNER JOIN @ApprovedFiles af
    ON af.SourceFileId = r.SourceFileId
   AND af.SourceSystemCode = 'BNETZA'
GROUP BY r.SourceFileId, r.SourceWorksheetId, r.SourceRowNumber
HAVING COUNT_BIG(*) > 1
    OR COUNT(DISTINCT CONVERT(varchar(64), SourceRowSha256, 2)) > 1
UNION ALL
SELECT
    N'KBA',
    r.SourceFileId,
    r.SourceWorksheetId,
    r.SourceRowNumber,
    COUNT_BIG(*),
    COUNT(DISTINCT CONVERT(varchar(64), SourceRowSha256, 2))
FROM raw.KbaRows r
INNER JOIN @ApprovedFiles af
    ON af.SourceFileId = r.SourceFileId
   AND af.SourceSystemCode = 'KBA'
GROUP BY r.SourceFileId, r.SourceWorksheetId, r.SourceRowNumber
HAVING COUNT_BIG(*) > 1
    OR COUNT(DISTINCT CONVERT(varchar(64), SourceRowSha256, 2)) > 1;

/* -------------------------------------------------------------------------
   5. Worksheet-name consistency and raw lineage
   ------------------------------------------------------------------------- */

SELECT
    r.SourceFileId,
    r.SourceWorksheetId,
    r.SourceRowNumber,
    r.WorksheetName AS RawWorksheetName,
    sw.WorksheetName AS RegisteredWorksheetName
FROM raw.KbaRows r
INNER JOIN @ApprovedFiles af
    ON af.SourceFileId = r.SourceFileId
   AND af.SourceSystemCode = 'KBA'
INNER JOIN ctl.SourceWorksheets sw
    ON sw.SourceFileId = r.SourceFileId
   AND sw.SourceWorksheetId = r.SourceWorksheetId
WHERE r.WorksheetName COLLATE Latin1_General_100_BIN2
      <> sw.WorksheetName COLLATE Latin1_General_100_BIN2
ORDER BY r.SourceFileId, r.SourceWorksheetId, r.SourceRowNumber;

SELECT
    N'BNetzA' AS SourceSystemCode,
    r.BnetzaRowId AS RawRowId,
    r.SourceFileId,
    r.SourceWorksheetId,
    r.IngestionBatchId,
    r.IngestionWorkItemId,
    r.IngestionCheckpointId
FROM raw.BnetzaRows r
INNER JOIN @ApprovedFiles af
    ON af.SourceFileId = r.SourceFileId
   AND af.SourceSystemCode = 'BNETZA'
LEFT JOIN ctl.SourceFiles sf
    ON sf.SourceFileId = r.SourceFileId
LEFT JOIN ctl.SourceWorksheets sw
    ON sw.SourceFileId = r.SourceFileId
   AND sw.SourceWorksheetId = r.SourceWorksheetId
LEFT JOIN ctl.IngestionBatches b
    ON b.IngestionBatchId = r.IngestionBatchId
   AND b.SourceFileId = r.SourceFileId
LEFT JOIN ctl.IngestionWorkItems wi
    ON wi.IngestionWorkItemId = r.IngestionWorkItemId
   AND wi.IngestionBatchId = r.IngestionBatchId
   AND wi.SourceFileId = r.SourceFileId
   AND wi.SourceWorksheetId = r.SourceWorksheetId
LEFT JOIN ctl.IngestionCheckpoints cp
    ON cp.IngestionCheckpointId = r.IngestionCheckpointId
   AND cp.IngestionWorkItemId = r.IngestionWorkItemId
WHERE sf.SourceFileId IS NULL
   OR sf.SourceSystemCode <> 'BNETZA'
   OR sw.SourceWorksheetId IS NULL
   OR b.IngestionBatchId IS NULL
   OR wi.IngestionWorkItemId IS NULL
   OR cp.IngestionCheckpointId IS NULL;

SELECT
    N'KBA' AS SourceSystemCode,
    r.KbaRowId AS RawRowId,
    r.SourceFileId,
    r.SourceWorksheetId,
    r.IngestionBatchId,
    r.IngestionWorkItemId,
    r.IngestionCheckpointId
FROM raw.KbaRows r
INNER JOIN @ApprovedFiles af
    ON af.SourceFileId = r.SourceFileId
   AND af.SourceSystemCode = 'KBA'
LEFT JOIN ctl.SourceFiles sf
    ON sf.SourceFileId = r.SourceFileId
LEFT JOIN ctl.SourceWorksheets sw
    ON sw.SourceFileId = r.SourceFileId
   AND sw.SourceWorksheetId = r.SourceWorksheetId
LEFT JOIN ctl.IngestionBatches b
    ON b.IngestionBatchId = r.IngestionBatchId
   AND b.SourceFileId = r.SourceFileId
LEFT JOIN ctl.IngestionWorkItems wi
    ON wi.IngestionWorkItemId = r.IngestionWorkItemId
   AND wi.IngestionBatchId = r.IngestionBatchId
   AND wi.SourceFileId = r.SourceFileId
   AND wi.SourceWorksheetId = r.SourceWorksheetId
LEFT JOIN ctl.IngestionCheckpoints cp
    ON cp.IngestionCheckpointId = r.IngestionCheckpointId
   AND cp.IngestionWorkItemId = r.IngestionWorkItemId
WHERE sf.SourceFileId IS NULL
   OR sf.SourceSystemCode <> 'KBA'
   OR sw.SourceWorksheetId IS NULL
   OR b.IngestionBatchId IS NULL
   OR wi.IngestionWorkItemId IS NULL
   OR cp.IngestionCheckpointId IS NULL;

/* -------------------------------------------------------------------------
   6. Source-column presence masks: missing, blank, and value semantics
   ------------------------------------------------------------------------- */

/* Bits 47 and above are unused in the six-byte BNetzA mask. */
SELECT r.SourceFileId, r.SourceWorksheetId, r.SourceRowNumber,
       sys.fn_varbintohexstr(r.SourceColumnPresenceMask) AS PresenceMask
FROM raw.BnetzaRows r
INNER JOIN @ApprovedFiles af
    ON af.SourceFileId = r.SourceFileId
   AND af.SourceSystemCode = 'BNETZA'
WHERE CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 6, 1)) & 128 <> 0;

/* Bits 15 and above are unused in the two-byte KBA mask. */
SELECT r.SourceFileId, r.SourceWorksheetId, r.SourceRowNumber,
       sys.fn_varbintohexstr(r.SourceColumnPresenceMask) AS PresenceMask
FROM raw.KbaRows r
INNER JOIN @ApprovedFiles af
    ON af.SourceFileId = r.SourceFileId
   AND af.SourceSystemCode = 'KBA'
WHERE CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 2, 1)) & 128 <> 0;

/* A set bit must have a non-NULL raw value.  N'' represents an explicit
   blank and therefore correctly has a set bit; NULL represents Missing. */
SELECT
    r.SourceFileId,
    r.SourceWorksheetId,
    r.SourceRowNumber,
    v.SourceColumn,
    v.RawText,
    v.PresenceBit,
    CASE WHEN v.RawText IS NULL THEN 0 ELSE 1 END AS ExpectedPresenceBit
FROM raw.BnetzaRows r
INNER JOIN @ApprovedFiles af
    ON af.SourceFileId = r.SourceFileId
   AND af.SourceSystemCode = 'BNETZA'
CROSS APPLY
(
    VALUES
        (N'col_a', r.col_a, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 1, 1)) & 1),
        (N'col_b', r.col_b, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 1, 1)) & 2),
        (N'col_c', r.col_c, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 1, 1)) & 4),
        (N'col_d', r.col_d, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 1, 1)) & 8),
        (N'col_e', r.col_e, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 1, 1)) & 16),
        (N'col_f', r.col_f, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 1, 1)) & 32),
        (N'col_g', r.col_g, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 1, 1)) & 64),
        (N'col_h', r.col_h, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 1, 1)) & 128),
        (N'col_i', r.col_i, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 2, 1)) & 1),
        (N'col_j', r.col_j, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 2, 1)) & 2),
        (N'col_k', r.col_k, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 2, 1)) & 4),
        (N'col_l', r.col_l, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 2, 1)) & 8),
        (N'col_m', r.col_m, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 2, 1)) & 16),
        (N'col_n', r.col_n, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 2, 1)) & 32),
        (N'col_o', r.col_o, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 2, 1)) & 64),
        (N'col_p', r.col_p, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 2, 1)) & 128),
        (N'col_q', r.col_q, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 3, 1)) & 1),
        (N'col_r', r.col_r, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 3, 1)) & 2),
        (N'col_s', r.col_s, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 3, 1)) & 4),
        (N'col_t', r.col_t, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 3, 1)) & 8),
        (N'col_u', r.col_u, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 3, 1)) & 16),
        (N'col_v', r.col_v, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 3, 1)) & 32),
        (N'col_w', r.col_w, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 3, 1)) & 64),
        (N'col_x', r.col_x, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 3, 1)) & 128),
        (N'col_y', r.col_y, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 4, 1)) & 1),
        (N'col_z', r.col_z, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 4, 1)) & 2),
        (N'col_aa', r.col_aa, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 4, 1)) & 4),
        (N'col_ab', r.col_ab, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 4, 1)) & 8),
        (N'col_ac', r.col_ac, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 4, 1)) & 16),
        (N'col_ad', r.col_ad, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 4, 1)) & 32),
        (N'col_ae', r.col_ae, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 4, 1)) & 64),
        (N'col_af', r.col_af, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 4, 1)) & 128),
        (N'col_ag', r.col_ag, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 5, 1)) & 1),
        (N'col_ah', r.col_ah, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 5, 1)) & 2),
        (N'col_ai', r.col_ai, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 5, 1)) & 4),
        (N'col_aj', r.col_aj, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 5, 1)) & 8),
        (N'col_ak', r.col_ak, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 5, 1)) & 16),
        (N'col_al', r.col_al, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 5, 1)) & 32),
        (N'col_am', r.col_am, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 5, 1)) & 64),
        (N'col_an', r.col_an, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 5, 1)) & 128),
        (N'col_ao', r.col_ao, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 6, 1)) & 1),
        (N'col_ap', r.col_ap, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 6, 1)) & 2),
        (N'col_aq', r.col_aq, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 6, 1)) & 4),
        (N'col_ar', r.col_ar, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 6, 1)) & 8),
        (N'col_as', r.col_as, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 6, 1)) & 16),
        (N'col_at', r.col_at, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 6, 1)) & 32),
        (N'col_au', r.col_au, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 6, 1)) & 64)
) v(SourceColumn, RawText, PresenceBit)
WHERE CASE WHEN v.PresenceBit <> 0 THEN 1 ELSE 0 END
      <> CASE WHEN v.RawText IS NULL THEN 0 ELSE 1 END;

SELECT
    r.SourceFileId,
    r.SourceWorksheetId,
    r.SourceRowNumber,
    v.SourceColumn,
    v.RawText,
    v.PresenceBit,
    CASE WHEN v.RawText IS NULL THEN 0 ELSE 1 END AS ExpectedPresenceBit
FROM raw.KbaRows r
INNER JOIN @ApprovedFiles af
    ON af.SourceFileId = r.SourceFileId
   AND af.SourceSystemCode = 'KBA'
CROSS APPLY
(
    VALUES
        (N'col_a', r.col_a, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 1, 1)) & 1),
        (N'col_b', r.col_b, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 1, 1)) & 2),
        (N'col_c', r.col_c, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 1, 1)) & 4),
        (N'col_d', r.col_d, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 1, 1)) & 8),
        (N'col_e', r.col_e, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 1, 1)) & 16),
        (N'col_f', r.col_f, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 1, 1)) & 32),
        (N'col_g', r.col_g, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 1, 1)) & 64),
        (N'col_h', r.col_h, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 1, 1)) & 128),
        (N'col_i', r.col_i, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 2, 1)) & 1),
        (N'col_j', r.col_j, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 2, 1)) & 2),
        (N'col_k', r.col_k, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 2, 1)) & 4),
        (N'col_l', r.col_l, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 2, 1)) & 8),
        (N'col_m', r.col_m, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 2, 1)) & 16),
        (N'col_n', r.col_n, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 2, 1)) & 32),
        (N'col_o', r.col_o, CONVERT(int, SUBSTRING(r.SourceColumnPresenceMask, 2, 1)) & 64)
) v(SourceColumn, RawText, PresenceBit)
WHERE CASE WHEN v.PresenceBit <> 0 THEN 1 ELSE 0 END
      <> CASE WHEN v.RawText IS NULL THEN 0 ELSE 1 END;

/* -------------------------------------------------------------------------
   7. Transactionally consistent checkpoints
   ------------------------------------------------------------------------- */

/* Every raw row must point to the checkpoint and work item that committed it. */
SELECT
    N'BNetzA' AS SourceSystemCode,
    r.BnetzaRowId AS RawRowId,
    r.IngestionCheckpointId,
    r.IngestionWorkItemId
FROM raw.BnetzaRows r
INNER JOIN @ApprovedFiles af
    ON af.SourceFileId = r.SourceFileId
   AND af.SourceSystemCode = 'BNETZA'
LEFT JOIN ctl.IngestionCheckpoints cp
    ON cp.IngestionCheckpointId = r.IngestionCheckpointId
   AND cp.IngestionWorkItemId = r.IngestionWorkItemId
WHERE cp.IngestionCheckpointId IS NULL
UNION ALL
SELECT
    N'KBA',
    r.KbaRowId,
    r.IngestionCheckpointId,
    r.IngestionWorkItemId
FROM raw.KbaRows r
INNER JOIN @ApprovedFiles af
    ON af.SourceFileId = r.SourceFileId
   AND af.SourceSystemCode = 'KBA'
LEFT JOIN ctl.IngestionCheckpoints cp
    ON cp.IngestionCheckpointId = r.IngestionCheckpointId
   AND cp.IngestionWorkItemId = r.IngestionWorkItemId
WHERE cp.IngestionCheckpointId IS NULL;

/* RowsWritten is cumulative per work item.  The delta must equal the number
   of raw rows linked to that checkpoint.  A zero-row retry is valid: both
   the delta and linked-row count are zero. */
;WITH LinkedRows AS
(
    SELECT r.IngestionCheckpointId, COUNT_BIG(*) AS LinkedRawRowCount
    FROM raw.BnetzaRows r
    INNER JOIN @ApprovedFiles af
        ON af.SourceFileId = r.SourceFileId
       AND af.SourceSystemCode = 'BNETZA'
    GROUP BY r.IngestionCheckpointId
    UNION ALL
    SELECT r.IngestionCheckpointId, COUNT_BIG(*)
    FROM raw.KbaRows r
    INNER JOIN @ApprovedFiles af
        ON af.SourceFileId = r.SourceFileId
       AND af.SourceSystemCode = 'KBA'
    GROUP BY r.IngestionCheckpointId
),
Linked AS
(
    SELECT IngestionCheckpointId, SUM(LinkedRawRowCount) AS LinkedRawRowCount
    FROM LinkedRows
    GROUP BY IngestionCheckpointId
),
Progress AS
(
    SELECT
        cp.IngestionCheckpointId,
        cp.IngestionWorkItemId,
        cp.CheckpointSequence,
        cp.RowsRead,
        cp.RowsWritten,
        LAG(cp.RowsRead, 1, CONVERT(bigint, 0)) OVER
        (
            PARTITION BY cp.IngestionWorkItemId
            ORDER BY cp.CheckpointSequence
        ) AS PreviousRowsRead,
        LAG(cp.RowsWritten, 1, CONVERT(bigint, 0)) OVER
        (
            PARTITION BY cp.IngestionWorkItemId
            ORDER BY cp.CheckpointSequence
        ) AS PreviousRowsWritten
    FROM ctl.IngestionCheckpoints cp
    INNER JOIN ctl.IngestionWorkItems wi
        ON wi.IngestionWorkItemId = cp.IngestionWorkItemId
    INNER JOIN @ApprovedFiles af
        ON af.SourceFileId = wi.SourceFileId
)
SELECT
    p.IngestionCheckpointId,
    p.IngestionWorkItemId,
    p.CheckpointSequence,
    p.RowsRead,
    p.PreviousRowsRead,
    p.RowsWritten,
    p.PreviousRowsWritten,
    COALESCE(l.LinkedRawRowCount, 0) AS LinkedRawRowCount
FROM Progress p
LEFT JOIN Linked l
    ON l.IngestionCheckpointId = p.IngestionCheckpointId
WHERE p.RowsRead < p.PreviousRowsRead
   OR p.RowsWritten < p.PreviousRowsWritten
   OR p.RowsWritten - p.PreviousRowsWritten <> COALESCE(l.LinkedRawRowCount, 0);

/* The work item boundary must equal the last checkpoint boundary. */
SELECT
    wi.IngestionWorkItemId,
    wi.LastCommittedRowNumber,
    COALESCE(MAX(cp.CheckpointRowNumber), 0) AS MaxCheckpointRowNumber
FROM ctl.IngestionWorkItems wi
INNER JOIN @ApprovedFiles af
    ON af.SourceFileId = wi.SourceFileId
LEFT JOIN ctl.IngestionCheckpoints cp
    ON cp.IngestionWorkItemId = wi.IngestionWorkItemId
GROUP BY wi.IngestionWorkItemId, wi.LastCommittedRowNumber
HAVING wi.LastCommittedRowNumber <> COALESCE(MAX(cp.CheckpointRowNumber), 0);

/* -------------------------------------------------------------------------
   8. Per-worksheet and per-workbook completeness
   ------------------------------------------------------------------------- */

DECLARE @WorksheetCompleteness TABLE
(
    SourceFileId             bigint        NOT NULL,
    SourceSystemCode         varchar(20)   NOT NULL,
    SourceFileName           nvarchar(260) NOT NULL,
    SourceWorksheetId        bigint        NOT NULL,
    WorksheetName            nvarchar(255) NOT NULL,
    LatestCompletedBatchId   bigint        NULL,
    LatestAttemptRowsWritten bigint        NULL,
    RawRowCount              bigint        NOT NULL,
    MaxRawRowNumber          int           NULL,
    ReportedRowCount         bigint        NULL,
    LastUsedRowNumber        int           NULL,
    MaxCommittedRowNumber    int           NOT NULL,
    ValidationStatus         varchar(20)   NOT NULL
);

;WITH RawCounts AS
(
    SELECT SourceFileId, SourceWorksheetId,
           COUNT_BIG(*) AS RawRowCount,
           MAX(SourceRowNumber) AS MaxRawRowNumber
    FROM raw.BnetzaRows
    GROUP BY SourceFileId, SourceWorksheetId
    UNION ALL
    SELECT SourceFileId, SourceWorksheetId,
           COUNT_BIG(*) AS RawRowCount,
           MAX(SourceRowNumber) AS MaxRawRowNumber
    FROM raw.KbaRows
    GROUP BY SourceFileId, SourceWorksheetId
),
CombinedRawCounts AS
(
    SELECT SourceFileId, SourceWorksheetId,
           SUM(RawRowCount) AS RawRowCount,
           MAX(MaxRawRowNumber) AS MaxRawRowNumber
    FROM RawCounts
    GROUP BY SourceFileId, SourceWorksheetId
),
CompletedWorkState AS
(
    SELECT
        wi.SourceFileId,
        wi.SourceWorksheetId,
        MAX(wi.LastCommittedRowNumber) AS MaxCommittedRowNumber
    FROM ctl.IngestionWorkItems wi
    INNER JOIN ctl.IngestionBatches b
        ON b.IngestionBatchId = wi.IngestionBatchId
       AND b.SourceFileId = wi.SourceFileId
    WHERE b.BatchStatus = 'Completed'
      AND wi.WorkItemStatus = 'Completed'
    GROUP BY wi.SourceFileId, wi.SourceWorksheetId
)
INSERT @WorksheetCompleteness
(
    SourceFileId,
    SourceSystemCode,
    SourceFileName,
    SourceWorksheetId,
    WorksheetName,
    LatestCompletedBatchId,
    LatestAttemptRowsWritten,
    RawRowCount,
    MaxRawRowNumber,
    ReportedRowCount,
    LastUsedRowNumber,
    MaxCommittedRowNumber,
    ValidationStatus
)
SELECT
    af.SourceFileId,
    af.SourceSystemCode,
    af.SourceFileName,
    sw.SourceWorksheetId,
    sw.WorksheetName,
    latest.IngestionBatchId,
    latest.RowsWritten,
    COALESCE(rc.RawRowCount, 0),
    rc.MaxRawRowNumber,
    sw.ReportedRowCount,
    sw.LastUsedRowNumber,
    COALESCE(cws.MaxCommittedRowNumber, 0),
    CASE
        WHEN latest.IngestionBatchId IS NULL THEN 'CHECK'
        WHEN sw.ReportedRowCount IS NOT NULL
         AND COALESCE(rc.RawRowCount, 0) <> sw.ReportedRowCount THEN 'CHECK'
        WHEN sw.LastUsedRowNumber IS NOT NULL
         AND COALESCE(rc.MaxRawRowNumber, 0) < sw.LastUsedRowNumber THEN 'CHECK'
        WHEN COALESCE(cws.MaxCommittedRowNumber, 0) < COALESCE(rc.MaxRawRowNumber, 0) THEN 'CHECK'
        ELSE 'PASS'
    END
FROM @ApprovedFiles af
INNER JOIN ctl.SourceWorksheets sw
    ON sw.SourceFileId = af.SourceFileId
LEFT JOIN CombinedRawCounts rc
    ON rc.SourceFileId = sw.SourceFileId
   AND rc.SourceWorksheetId = sw.SourceWorksheetId
LEFT JOIN CompletedWorkState cws
    ON cws.SourceFileId = sw.SourceFileId
   AND cws.SourceWorksheetId = sw.SourceWorksheetId
OUTER APPLY
(
    SELECT TOP (1)
        wi.IngestionBatchId,
        wi.RowsWritten
    FROM ctl.IngestionWorkItems wi
    INNER JOIN ctl.IngestionBatches b
        ON b.IngestionBatchId = wi.IngestionBatchId
       AND b.SourceFileId = wi.SourceFileId
    WHERE wi.SourceFileId = sw.SourceFileId
      AND wi.SourceWorksheetId = sw.SourceWorksheetId
      AND b.BatchStatus = 'Completed'
      AND wi.WorkItemStatus = 'Completed'
    ORDER BY wi.IngestionBatchId DESC
) latest;

SELECT *
FROM @WorksheetCompleteness
ORDER BY SourceSystemCode, SourceFileId, SourceWorksheetId;

/* A revalidation batch can have LatestAttemptRowsWritten = 0 because all
   coordinates already existed.  Completeness intentionally uses the
   immutable raw-row total and the maximum committed boundary across completed
   attempts, not the latest attempt's RowsWritten counter. */
SELECT
    SourceFileId,
    SourceSystemCode,
    SourceFileName,
    COUNT(*) AS WorksheetCount,
    SUM(CASE WHEN ValidationStatus = 'PASS' THEN 1 ELSE 0 END) AS CompleteWorksheetCount,
    CASE WHEN COUNT(*) = SUM(CASE WHEN ValidationStatus = 'PASS' THEN 1 ELSE 0 END)
         THEN 'PASS' ELSE 'CHECK' END AS ValidationStatus
FROM @WorksheetCompleteness
GROUP BY SourceFileId, SourceSystemCode, SourceFileName
ORDER BY SourceSystemCode, SourceFileId;

/* -------------------------------------------------------------------------
   9. KBA non-numeric text review
   ------------------------------------------------------------------------- */

SELECT TOP (200)
    r.SourceFileId,
    r.SourceWorksheetId,
    r.WorksheetName,
    r.SourceRowNumber,
    v.SourceColumn,
    v.RawText
FROM raw.KbaRows r
INNER JOIN @ApprovedFiles af
    ON af.SourceFileId = r.SourceFileId
   AND af.SourceSystemCode = 'KBA'
CROSS APPLY
(
    VALUES
        (N'col_a', r.col_a), (N'col_b', r.col_b), (N'col_c', r.col_c),
        (N'col_d', r.col_d), (N'col_e', r.col_e), (N'col_f', r.col_f),
        (N'col_g', r.col_g), (N'col_h', r.col_h), (N'col_i', r.col_i),
        (N'col_j', r.col_j), (N'col_k', r.col_k), (N'col_l', r.col_l),
        (N'col_m', r.col_m), (N'col_n', r.col_n), (N'col_o', r.col_o)
) v(SourceColumn, RawText)
WHERE v.RawText IS NOT NULL
  AND LTRIM(RTRIM(v.RawText)) <> N''
  AND TRY_CONVERT(decimal(38, 10), v.RawText) IS NULL
ORDER BY r.SourceFileId, r.SourceWorksheetId, r.SourceRowNumber, v.SourceColumn;
