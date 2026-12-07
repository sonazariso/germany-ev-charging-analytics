/*
    KBA FZ27 lossless analytical separation

    Target: GermanyEVCharging / dbo
    Source: raw.KbaRows, SourceFileId 2, 3, 4
    Source versions:
      2 fz27_202601.xlsx  29ab2eaa178a1c6a3463d5cad707fee1e762241304ae6bb08c29702d6e6aea31
      3 fz27_202604.xlsx  28fffaa7d2f21ede6d7f6988a717b749b759a308755c472df4d391c73a0653e7
      4 fz27_202607.xlsx  d6a26702fa6f8358cc5f0e15e88c04ac6c36527be404058674138dd9571bc803

    This migration never changes ctl, raw, original workbooks, BBSR, or BNetzA.
    It promotes only genuine statistical rows from FZ 27.1-27.12 and FZ 27.14-27.17.
    Deckblatt, Impressum, Inhaltsverzeichnis, and the chart-only FZ 27.13 remain
    RAW-only. Source totals and subtotals are retained but marked non-additive.

    Do not rerun after a successful deployment. Existing target-object collisions
    stop before the transaction begins; any mandatory mismatch rolls back.
*/

USE [GermanyEVCharging];
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_WARNINGS ON;

DECLARE @ExpectedServer nvarchar(128) = N'WS2025\SQLEXPRESS';
DECLARE @ExpectedRawRows bigint = 62181;
DECLARE @ExpectedRawDataRows bigint = 61173;
DECLARE @ExpectedRawPopulatedCells bigint = 450990;
DECLARE @ExpectedObservationRows bigint = 61193;
DECLARE @ExpectedFieldRows bigint = 917895;

DECLARE @ExpectedSources TABLE
(
    SourceFileId bigint NOT NULL PRIMARY KEY,
    SourceFileName nvarchar(260) COLLATE Latin1_General_100_BIN2 NOT NULL,
    SourceFileSha256 varbinary(32) NOT NULL,
    SourceVersionCode varchar(7) NOT NULL,
    ReferenceDate date NOT NULL,
    ReferenceDateEvidence nvarchar(40) COLLATE Latin1_General_100_BIN2 NOT NULL,
    OriginalPath nvarchar(400) COLLATE Latin1_General_100_BIN2 NOT NULL,
    ExpectedRetainedRows bigint NOT NULL,
    ExpectedDataRows bigint NOT NULL,
    ExpectedPopulatedCells bigint NOT NULL
);

INSERT @ExpectedSources
(
    SourceFileId, SourceFileName, SourceFileSha256, SourceVersionCode,
    ReferenceDate, ReferenceDateEvidence, OriginalPath,
    ExpectedRetainedRows, ExpectedDataRows, ExpectedPopulatedCells
)
VALUES
    (2, N'fz27_202601.xlsx', CONVERT(varbinary(32), '29ab2eaa178a1c6a3463d5cad707fee1e762241304ae6bb08c29702d6e6aea31', 2), '2026-01', '20260101', N'1. Januar 2026', N'C:\PowerBI\EVChargingRaw\kba\fz27_202601.xlsx', 20715, 20379, 150158),
    (3, N'fz27_202604.xlsx', CONVERT(varbinary(32), '28fffaa7d2f21ede6d7f6988a717b749b759a308755c472df4d391c73a0653e7', 2), '2026-04', '20260401', N'1. April 2026', N'C:\PowerBI\EVChargingRaw\kba\fz27_202604.xlsx', 20725, 20390, 150318),
    (4, N'fz27_202607.xlsx', CONVERT(varbinary(32), 'd6a26702fa6f8358cc5f0e15e88c04ac6c36527be404058674138dd9571bc803', 2), '2026-07', '20260701', N'1. Juli 2026', N'C:\PowerBI\EVChargingRaw\kba\fz27_202607.xlsx', 20741, 20404, 150514);

DECLARE @ExpectedWorksheets TABLE
(
    SourceFileId bigint NOT NULL,
    WorksheetOrdinal smallint NOT NULL,
    WorksheetName nvarchar(255) COLLATE Latin1_General_100_BIN2 NOT NULL,
    WorksheetKind varchar(20) NOT NULL,
    ExpectedRetainedRows bigint NOT NULL,
    ExpectedDataRows bigint NOT NULL,
    ExpectedPopulatedCells bigint NOT NULL,
    ExpectedFirstUsedRow int NOT NULL,
    ExpectedLastUsedRow int NOT NULL,
    SemanticStartRow int NULL,
    SemanticLastRow int NULL,
    ExpectedSemanticRows bigint NOT NULL,
    PRIMARY KEY (SourceFileId, WorksheetOrdinal)
);

/* Historical source inventory. Semantic rows are source rows with a genuine
   statistical table boundary, not the reader's generic SourceRowKind=Data. */
INSERT @ExpectedWorksheets
(
    SourceFileId, WorksheetOrdinal, WorksheetName, WorksheetKind,
    ExpectedRetainedRows, ExpectedDataRows, ExpectedPopulatedCells,
    ExpectedFirstUsedRow, ExpectedLastUsedRow,
    SemanticStartRow, SemanticLastRow, ExpectedSemanticRows
)
VALUES
    (2,1,N'Deckblatt','Metadata',16,6,6,1,16,NULL,NULL,0),
    (2,2,N'Impressum','Metadata',26,14,26,1,26,NULL,NULL,0),
    (2,3,N'Inhaltsverzeichnis','Metadata',44,27,62,1,44,NULL,NULL,0),
    (2,4,N'FZ 27.1','Data',28,17,233,1,28,9,26,18),
    (2,5,N'FZ 27.2','Data',154,112,1619,1,154,9,152,144),
    (2,6,N'FZ 27.3','Data',208,184,2213,1,208,9,206,198),
    (2,7,N'FZ 27.4','Data',154,112,1764,1,154,9,152,144),
    (2,8,N'FZ 27.5','Data',66,58,521,1,66,9,62,54),
    (2,9,N'FZ 27.6','Data',102,93,845,1,102,9,98,90),
    (2,10,N'FZ 27.7','Data',76,52,730,1,76,9,72,64),
    (2,11,N'FZ 27.8','Data',22,12,137,1,22,13,20,8),
    (2,12,N'FZ 27.9','Data',45,36,459,1,45,13,43,31),
    (2,13,N'FZ 27.10','Data',44,35,445,1,44,13,42,30),
    (2,14,N'FZ 27.11','Data',101,90,1231,2,102,13,98,86),
    (2,15,N'FZ 27.12','Data',89,82,840,1,89,12,85,74),
    (2,16,N'FZ 27.13','Data',39,5,5,1,39,NULL,NULL,0),
    (2,17,N'FZ 27.14','Data',94,81,504,1,94,10,92,83),
    (2,18,N'FZ 27.15','Data',435,407,5460,1,435,13,430,418),
    (2,19,N'FZ 27.16','Data',8212,8204,57398,1,8212,12,8208,8197),
    (2,20,N'FZ 27.17','Data',10760,10752,75660,1,10760,12,10756,10745),

    (3,1,N'Deckblatt','Metadata',16,6,6,1,16,NULL,NULL,0),
    (3,2,N'Impressum','Metadata',26,14,26,1,26,NULL,NULL,0),
    (3,3,N'Inhaltsverzeichnis','Metadata',44,27,62,1,44,NULL,NULL,0),
    (3,4,N'FZ 27.1','Data',28,17,233,1,28,9,26,18),
    (3,5,N'FZ 27.2','Data',154,112,1619,1,154,9,152,144),
    (3,6,N'FZ 27.3','Data',208,184,2213,1,208,9,206,198),
    (3,7,N'FZ 27.4','Data',154,112,1764,1,154,9,152,144),
    (3,8,N'FZ 27.5','Data',66,58,521,1,66,9,62,54),
    (3,9,N'FZ 27.6','Data',102,93,845,1,102,9,98,90),
    (3,10,N'FZ 27.7','Data',76,52,730,1,76,9,72,64),
    (3,11,N'FZ 27.8','Data',30,19,249,1,30,13,28,16),
    (3,12,N'FZ 27.9','Data',46,37,473,1,46,13,44,32),
    (3,13,N'FZ 27.10','Data',44,35,445,1,44,13,42,30),
    (3,14,N'FZ 27.11','Data',101,91,1243,1,101,13,99,87),
    (3,15,N'FZ 27.12','Data',89,83,860,1,89,12,87,76),
    (3,16,N'FZ 27.13','Data',39,5,5,1,39,NULL,NULL,0),
    (3,17,N'FZ 27.14','Data',95,82,507,1,95,10,93,84),
    (3,18,N'FZ 27.15','Data',435,407,5460,1,435,13,430,418),
    (3,19,N'FZ 27.16','Data',8212,8204,57398,1,8212,12,8208,8197),
    (3,20,N'FZ 27.17','Data',10760,10752,75659,1,10760,12,10756,10745),

    (4,1,N'Deckblatt','Metadata',16,6,6,1,16,NULL,NULL,0),
    (4,2,N'Impressum','Metadata',26,14,26,1,26,NULL,NULL,0),
    (4,3,N'Inhaltsverzeichnis','Metadata',44,27,62,1,44,NULL,NULL,0),
    (4,4,N'FZ 27.1','Data',28,17,233,1,28,9,26,18),
    (4,5,N'FZ 27.2','Data',154,112,1619,1,154,9,152,144),
    (4,6,N'FZ 27.3','Data',208,184,2213,1,208,9,206,198),
    (4,7,N'FZ 27.4','Data',154,112,1764,1,154,9,152,144),
    (4,8,N'FZ 27.5','Data',66,58,521,1,66,9,62,54),
    (4,9,N'FZ 27.6','Data',102,93,845,1,102,9,98,90),
    (4,10,N'FZ 27.7','Data',76,52,730,1,76,9,72,64),
    (4,11,N'FZ 27.8','Data',38,26,361,1,38,13,36,24),
    (4,12,N'FZ 27.9','Data',47,38,487,1,47,13,45,33),
    (4,13,N'FZ 27.10','Data',44,35,445,1,44,13,42,30),
    (4,14,N'FZ 27.11','Data',103,93,1271,1,103,13,101,89),
    (4,15,N'FZ 27.12','Data',92,86,893,1,92,12,90,79),
    (4,16,N'FZ 27.13','Data',40,5,5,1,40,NULL,NULL,0),
    (4,17,N'FZ 27.14','Data',95,82,507,1,95,10,93,84),
    (4,18,N'FZ 27.15','Data',435,407,5462,1,435,13,430,418),
    (4,19,N'FZ 27.16','Data',8213,8205,57405,1,8213,12,8209,8198),
    (4,20,N'FZ 27.17','Data',10760,10752,75659,1,10760,12,10756,10745);

DECLARE @ExpectedHeaders TABLE
(
    SourceFileId bigint NOT NULL,
    WorksheetOrdinal smallint NOT NULL,
    HeaderRowNumber int NOT NULL,
    HeaderColumnPosition tinyint NOT NULL,
    HeaderText nvarchar(100) COLLATE Latin1_General_100_BIN2 NOT NULL,
    PRIMARY KEY (SourceFileId, WorksheetOrdinal)
);

INSERT @ExpectedHeaders
(
    SourceFileId, WorksheetOrdinal, HeaderRowNumber, HeaderColumnPosition, HeaderText
)
VALUES
    (2,4,8,2,N'Land'), (2,5,8,2,N'Land'), (2,6,8,2,N'Land'), (2,7,8,2,N'Land'),
    (2,8,8,2,N'Land'), (2,9,8,2,N'Land'), (2,10,8,2,N'Fahrzeugalter'),
    (2,11,8,2,N'Fahrzeugklasse'), (2,12,8,2,N'Quartal'), (2,13,8,2,N'Segment'),
    (2,14,8,2,N'Marke'), (2,15,8,2,N'Marke'), (2,17,9,2,N'Modellreihe'),
    (2,18,8,2,N'Land'), (2,19,9,2,N'Postleitzahl'), (2,20,9,2,N'Land'),

    (3,4,8,2,N'Land'), (3,5,8,2,N'Land'), (3,6,8,2,N'Land'), (3,7,8,2,N'Land'),
    (3,8,8,2,N'Land'), (3,9,8,2,N'Land'), (3,10,8,2,N'Fahrzeugalter'),
    (3,11,8,2,N'Fahrzeugklasse'), (3,12,8,2,N'Quartal'), (3,13,8,2,N'Segment'),
    (3,14,8,2,N'Marke'), (3,15,8,2,N'Marke'), (3,17,9,2,N'Modellreihe'),
    (3,18,8,2,N'Land'), (3,19,9,2,N'Postleitzahl'), (3,20,9,2,N'Land'),

    (4,4,8,2,N'Land'), (4,5,8,2,N'Land'), (4,6,8,2,N'Land'), (4,7,8,2,N'Land'),
    (4,8,8,2,N'Land'), (4,9,8,2,N'Land'), (4,10,8,2,N'Fahrzeugalter'),
    /* FZ 27.8 changed this source header in the 2026-07 workbook. */
    (4,11,8,2,N'Fahrzeugart'), (4,12,8,2,N'Quartal'), (4,13,8,2,N'Segment'),
    (4,14,8,2,N'Marke'), (4,15,8,2,N'Marke'), (4,17,9,2,N'Modellreihe'),
    (4,18,8,2,N'Land'), (4,19,9,2,N'Postleitzahl'), (4,20,9,2,N'Land');

IF DB_NAME() <> N'GermanyEVCharging'
    THROW 51200, N'KBA deployment must run in GermanyEVCharging.', 1;

IF UPPER(CONVERT(nvarchar(128), SERVERPROPERTY(N'ServerName'))) <> @ExpectedServer
    THROW 51201, N'KBA deployment server identity differs from WS2025\SQLEXPRESS.', 1;

IF OBJECT_ID(N'dbo.KbaFz27Observation', N'U') IS NOT NULL
    OR OBJECT_ID(N'dbo.KbaFz27FieldOccurrence', N'U') IS NOT NULL
    THROW 51202, N'At least one KBA typed target already exists; deployment stopped.', 1;

IF EXISTS
(
    SELECT 1
    FROM @ExpectedSources AS e
    LEFT JOIN ctl.SourceFiles AS sf
      ON sf.SourceFileId = e.SourceFileId
     AND sf.SourceSystemCode = 'KBA'
     AND sf.SourceFileName COLLATE Latin1_General_100_BIN2 = e.SourceFileName COLLATE Latin1_General_100_BIN2
     AND CONVERT(varbinary(32), sf.SourceFileSha256) = e.SourceFileSha256
    WHERE sf.SourceFileId IS NULL
)
    THROW 51203, N'KBA source-file identity, filename, or SHA-256 differs from the approved contract.', 1;

IF EXISTS
(
    SELECT 1
    FROM @ExpectedSources AS e
    LEFT JOIN ctl.SourceFileLocations AS sl
      ON sl.SourceFileId = e.SourceFileId
     AND sl.LocationType = 'Original'
     AND sl.IsCurrent = 1
     AND sl.OriginalPath COLLATE Latin1_General_100_BIN2 = e.OriginalPath COLLATE Latin1_General_100_BIN2
    WHERE sl.SourceFileLocationId IS NULL
)
    THROW 51204, N'KBA original source location is missing or differs from the approved contract.', 1;

IF EXISTS
(
    SELECT 1
    FROM @ExpectedSources AS e
    LEFT JOIN ctl.SourceFileHashes AS sh
      ON sh.SourceFileId = e.SourceFileId
     AND sh.HashAlgorithm = 'SHA-256'
     AND sh.IsVerified = 1
     AND CONVERT(varbinary(32), sh.HashValue) = e.SourceFileSha256
    WHERE sh.SourceFileHashId IS NULL
)
    THROW 51205, N'KBA verified SHA-256 evidence is missing.', 1;

IF (SELECT COUNT_BIG(*) FROM ctl.SourceFiles WHERE SourceSystemCode = 'KBA' AND SourceFileId IN (2,3,4)) <> 3
    THROW 51206, N'The approved KBA source ID set is not exactly 2, 3, and 4.', 1;

/* Exact worksheet identity, ordinal, kind, used-row boundary, and retained
   count. The join uses source ID plus ordinal; it never assumes generated IDs
   equal ordinals. */
IF EXISTS
(
    SELECT 1
    FROM @ExpectedWorksheets AS e
    LEFT JOIN ctl.SourceWorksheets AS sw
      ON sw.SourceFileId = e.SourceFileId
     AND sw.WorksheetOrdinal = e.WorksheetOrdinal
    WHERE sw.SourceWorksheetId IS NULL
       OR sw.WorksheetName COLLATE Latin1_General_100_BIN2 <> e.WorksheetName COLLATE Latin1_General_100_BIN2
       OR sw.WorksheetKind <> e.WorksheetKind
       OR sw.ReportedRowCount IS NULL
       OR sw.ReportedRowCount <> e.ExpectedRetainedRows
       OR sw.FirstUsedRowNumber IS NULL
       OR sw.FirstUsedRowNumber <> e.ExpectedFirstUsedRow
       OR sw.LastUsedRowNumber IS NULL
       OR sw.LastUsedRowNumber <> e.ExpectedLastUsedRow
)
    THROW 51207, N'KBA worksheet identity, kind, or layout boundary differs from the approved inventory.', 1;

IF (SELECT COUNT_BIG(*) FROM ctl.SourceWorksheets WHERE SourceFileId IN (2,3,4)) <> 60
    THROW 51208, N'KBA worksheet catalog is not exactly 60 worksheets.', 1;

/* RAW row counts, source-reader classifications, populated-cell counts, and
   worksheet-local semantic row ranges are independently checked. */
IF EXISTS
(
    SELECT 1
    FROM @ExpectedWorksheets AS e
    INNER JOIN ctl.SourceWorksheets AS sw
      ON sw.SourceFileId = e.SourceFileId AND sw.WorksheetOrdinal = e.WorksheetOrdinal
    OUTER APPLY
    (
        SELECT COUNT_BIG(r.KbaRowId) AS RawRows,
               COALESCE(SUM(CASE WHEN r.SourceRowKind = 'Data' THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END),0) AS DataRows,
               COALESCE(SUM(
                   CASE WHEN r.col_a IS NOT NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END
                 + CASE WHEN r.col_b IS NOT NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END
                 + CASE WHEN r.col_c IS NOT NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END
                 + CASE WHEN r.col_d IS NOT NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END
                 + CASE WHEN r.col_e IS NOT NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END
                 + CASE WHEN r.col_f IS NOT NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END
                 + CASE WHEN r.col_g IS NOT NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END
                 + CASE WHEN r.col_h IS NOT NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END
                 + CASE WHEN r.col_i IS NOT NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END
                 + CASE WHEN r.col_j IS NOT NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END
                 + CASE WHEN r.col_k IS NOT NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END
                 + CASE WHEN r.col_l IS NOT NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END
                 + CASE WHEN r.col_m IS NOT NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END
                 + CASE WHEN r.col_n IS NOT NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END
                 + CASE WHEN r.col_o IS NOT NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END
               ),0) AS PopulatedCells
        FROM raw.KbaRows AS r
        WHERE r.SourceFileId = e.SourceFileId AND r.SourceWorksheetId = sw.SourceWorksheetId
    ) AS a
    WHERE a.RawRows <> e.ExpectedRetainedRows
       OR a.DataRows <> e.ExpectedDataRows
       OR a.PopulatedCells <> e.ExpectedPopulatedCells
)
    THROW 51209, N'KBA RAW worksheet counts or populated-cell inventory differs from approved evidence.', 1;

IF EXISTS
(
    SELECT 1
    FROM @ExpectedWorksheets AS e
    INNER JOIN ctl.SourceWorksheets AS sw
      ON sw.SourceFileId = e.SourceFileId AND sw.WorksheetOrdinal = e.WorksheetOrdinal
    OUTER APPLY
    (
        SELECT COUNT_BIG(*) AS SemanticRows,
               MIN(r.SourceRowNumber) AS FirstSemanticRow,
               MAX(r.SourceRowNumber) AS LastSemanticRow,
               SUM(CASE WHEN r.SourceRowKind NOT IN ('Data','Subtotal') THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END) AS InvalidKinds,
               SUM(CASE WHEN r.col_a IS NULL AND r.col_b IS NULL AND r.col_c IS NULL AND r.col_d IS NULL
                              AND r.col_e IS NULL AND r.col_f IS NULL AND r.col_g IS NULL AND r.col_h IS NULL
                              AND r.col_i IS NULL AND r.col_j IS NULL AND r.col_k IS NULL AND r.col_l IS NULL
                              AND r.col_m IS NULL AND r.col_n IS NULL AND r.col_o IS NULL
                        THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END) AS BlankRows
        FROM raw.KbaRows AS r
        WHERE r.SourceFileId = e.SourceFileId
          AND r.SourceWorksheetId = sw.SourceWorksheetId
          AND e.SemanticStartRow IS NOT NULL
          AND r.SourceRowNumber BETWEEN e.SemanticStartRow AND e.SemanticLastRow
          AND (r.col_a IS NOT NULL OR r.col_b IS NOT NULL OR r.col_c IS NOT NULL OR r.col_d IS NOT NULL
            OR r.col_e IS NOT NULL OR r.col_f IS NOT NULL OR r.col_g IS NOT NULL OR r.col_h IS NOT NULL
            OR r.col_i IS NOT NULL OR r.col_j IS NOT NULL OR r.col_k IS NOT NULL OR r.col_l IS NOT NULL
            OR r.col_m IS NOT NULL OR r.col_n IS NOT NULL OR r.col_o IS NOT NULL)
    ) AS a
    WHERE a.SemanticRows <> e.ExpectedSemanticRows
       OR ISNULL(a.FirstSemanticRow, -1) <> ISNULL(e.SemanticStartRow, -1)
       OR ISNULL(a.LastSemanticRow, -1) <> ISNULL(e.SemanticLastRow, -1)
       OR ISNULL(a.InvalidKinds, 0) <> 0
       OR ISNULL(a.BlankRows, 0) <> 0
)
    THROW 51210, N'KBA semantic row boundaries or row-kind separation differs from the source audit.', 1;

IF EXISTS
(
    SELECT 1
    FROM @ExpectedHeaders AS h
    INNER JOIN @ExpectedSources AS e
      ON e.SourceFileId = h.SourceFileId
    INNER JOIN ctl.SourceWorksheets AS sw
      ON sw.SourceFileId = e.SourceFileId AND sw.WorksheetOrdinal = h.WorksheetOrdinal
    LEFT JOIN raw.KbaRows AS r
      ON r.SourceFileId = e.SourceFileId
     AND r.SourceWorksheetId = sw.SourceWorksheetId
     AND r.SourceRowNumber = h.HeaderRowNumber
    OUTER APPLY
    (
        SELECT v.ActualHeaderText
        FROM
        (
            VALUES
              (CONVERT(tinyint,1), r.col_a), (CONVERT(tinyint,2), r.col_b),
              (CONVERT(tinyint,3), r.col_c), (CONVERT(tinyint,4), r.col_d),
              (CONVERT(tinyint,5), r.col_e), (CONVERT(tinyint,6), r.col_f),
              (CONVERT(tinyint,7), r.col_g), (CONVERT(tinyint,8), r.col_h),
              (CONVERT(tinyint,9), r.col_i), (CONVERT(tinyint,10), r.col_j),
              (CONVERT(tinyint,11), r.col_k), (CONVERT(tinyint,12), r.col_l),
              (CONVERT(tinyint,13), r.col_m), (CONVERT(tinyint,14), r.col_n),
              (CONVERT(tinyint,15), r.col_o)
        ) AS v(HeaderColumnPosition, ActualHeaderText)
        WHERE v.HeaderColumnPosition = h.HeaderColumnPosition
    ) AS a
     WHERE r.KbaRowId IS NULL
       OR a.ActualHeaderText IS NULL
       OR CONVERT(varbinary(max), a.ActualHeaderText) <> CONVERT(varbinary(max), h.HeaderText)
)
    THROW 51211, N'KBA header spelling or primary header position differs from the source audit.', 1;

IF EXISTS
(
    SELECT 1
    FROM @ExpectedSources AS e
    INNER JOIN ctl.SourceWorksheets AS sw
      ON sw.SourceFileId = e.SourceFileId AND sw.WorksheetOrdinal = 4
    LEFT JOIN raw.KbaRows AS r
      ON r.SourceFileId = e.SourceFileId
     AND r.SourceWorksheetId = sw.SourceWorksheetId
     AND r.SourceRowNumber = 6
     WHERE r.KbaRowId IS NULL
       OR r.col_b IS NULL
       OR r.col_b COLLATE Latin1_General_100_BIN2 NOT LIKE N'%' + e.ReferenceDateEvidence + N'%'
)
    THROW 51212, N'KBA reference-date evidence is missing or differs from the source title row.', 1;

IF EXISTS
(
    SELECT 1
    FROM raw.KbaRows AS r
    INNER JOIN ctl.SourceWorksheets AS sw
      ON sw.SourceFileId = r.SourceFileId AND sw.SourceWorksheetId = r.SourceWorksheetId
    WHERE r.SourceFileId IN (2,3,4)
      AND (
          r.WorksheetName COLLATE Latin1_General_100_BIN2 <> sw.WorksheetName COLLATE Latin1_General_100_BIN2
       OR CONVERT(varbinary(max), r.SourceIdentifier) <> CONVERT(varbinary(max), N'KBA|worksheet=' + CONVERT(nvarchar(10), sw.WorksheetOrdinal) + N'|row=' + CONVERT(nvarchar(20), r.SourceRowNumber))
       OR r.SourceRowSha256 IS NULL OR DATALENGTH(r.SourceRowSha256) <> 32
       OR DATALENGTH(r.SourceColumnPresenceMask) <> 2
       OR (CONVERT(tinyint, SUBSTRING(r.SourceColumnPresenceMask, 2, 1)) & 128) <> 0
      )
)
    THROW 51213, N'KBA RAW source coordinate, worksheet name, row hash, or presence-mask evidence failed.', 1;

/* Presence masks are checked independently from value nullability. This
   preserves missing values versus explicit empty strings. */
IF EXISTS
(
    SELECT 1
    FROM raw.KbaRows AS r
    CROSS APPLY
    (
        VALUES
          (CONVERT(tinyint,1), r.col_a, CONVERT(bit, CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,1,1)) & 1) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,2), r.col_b, CONVERT(bit, CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,1,1)) & 2) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,3), r.col_c, CONVERT(bit, CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,1,1)) & 4) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,4), r.col_d, CONVERT(bit, CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,1,1)) & 8) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,5), r.col_e, CONVERT(bit, CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,1,1)) & 16) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,6), r.col_f, CONVERT(bit, CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,1,1)) & 32) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,7), r.col_g, CONVERT(bit, CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,1,1)) & 64) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,8), r.col_h, CONVERT(bit, CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,1,1)) & 128) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,9), r.col_i, CONVERT(bit, CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,2,1)) & 1) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,10), r.col_j, CONVERT(bit, CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,2,1)) & 2) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,11), r.col_k, CONVERT(bit, CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,2,1)) & 4) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,12), r.col_l, CONVERT(bit, CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,2,1)) & 8) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,13), r.col_m, CONVERT(bit, CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,2,1)) & 16) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,14), r.col_n, CONVERT(bit, CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,2,1)) & 32) <> 0 THEN 1 ELSE 0 END)),
          (CONVERT(tinyint,15), r.col_o, CONVERT(bit, CASE WHEN (CONVERT(tinyint,SUBSTRING(r.SourceColumnPresenceMask,2,1)) & 64) <> 0 THEN 1 ELSE 0 END))
    ) AS p(SourceColumnOrdinal, SourceValueText, SourceColumnPresent)
    WHERE r.SourceFileId IN (2,3,4)
      AND ((p.SourceColumnPresent = 1 AND p.SourceValueText IS NULL)
        OR (p.SourceColumnPresent = 0 AND p.SourceValueText IS NOT NULL))
)
    THROW 51214, N'KBA RAW presence masks do not agree with NULL and empty-string storage.', 1;

/* Exact validated source capacities for semantic rows. These are UTF-16
   character capacities from the independent source inventory, not guesses. */
IF EXISTS
(
    SELECT 1
    FROM raw.KbaRows AS r
    INNER JOIN ctl.SourceWorksheets AS sw ON sw.SourceFileId = r.SourceFileId AND sw.SourceWorksheetId = r.SourceWorksheetId
    INNER JOIN @ExpectedWorksheets AS e ON e.SourceFileId = sw.SourceFileId AND e.WorksheetOrdinal = sw.WorksheetOrdinal
    WHERE e.SemanticStartRow IS NOT NULL
      AND r.SourceRowNumber BETWEEN e.SemanticStartRow AND e.SemanticLastRow
      AND (DATALENGTH(r.col_a) > 2 OR DATALENGTH(r.col_b) > 78 OR DATALENGTH(r.col_c) > 68
        OR DATALENGTH(r.col_d) > 72 OR DATALENGTH(r.col_e) > 78 OR DATALENGTH(r.col_f) > 16
        OR DATALENGTH(r.col_g) > 36 OR DATALENGTH(r.col_h) > 36 OR DATALENGTH(r.col_i) > 36
        OR DATALENGTH(r.col_j) > 38 OR DATALENGTH(r.col_k) > 16 OR DATALENGTH(r.col_l) > 38
        OR DATALENGTH(r.col_m) > 16 OR DATALENGTH(r.col_n) > 16 OR DATALENGTH(r.col_o) > 12)
)
    THROW 51215, N'KBA semantic source text exceeds an independently profiled NVARCHAR capacity.', 1;

DECLARE @RawRowsBefore bigint;
DECLARE @RawDataRowsBefore bigint;
DECLARE @RawPopulatedCellsBefore bigint;
SELECT
    @RawRowsBefore = COUNT_BIG(*),
    @RawDataRowsBefore = SUM(CASE WHEN SourceRowKind = 'Data' THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END),
    @RawPopulatedCellsBefore = SUM(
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

IF @RawRowsBefore <> @ExpectedRawRows OR @RawDataRowsBefore <> @ExpectedRawDataRows OR @RawPopulatedCellsBefore <> @ExpectedRawPopulatedCells
    THROW 51216, N'KBA RAW baseline differs before target creation.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

    CREATE TABLE dbo.KbaFz27Observation
    (
        SourceFileId bigint NOT NULL,
        SourceWorksheetId bigint NOT NULL,
        SourceFileName nvarchar(260) COLLATE Latin1_General_100_BIN2 NOT NULL,
        SourceVersionCode varchar(7) NOT NULL,
        SourceFileSha256 varbinary(32) NOT NULL,
        WorksheetName nvarchar(255) COLLATE Latin1_General_100_BIN2 NOT NULL,
        Fz27Number tinyint NOT NULL,
        SourceIdentifier nvarchar(512) COLLATE Latin1_General_100_BIN2 NOT NULL,
        SourceRowNumber int NOT NULL,
        SourceRowKind varchar(20) NOT NULL,
        AnalyticalGrainCode varchar(32) NOT NULL,
        AnalyticalRowRole varchar(20) NOT NULL,
        IsAdditiveComponent bit NOT NULL,
        SourceColumnPresenceMask varbinary(2) NOT NULL,
        SourceRowSha256 varbinary(32) NOT NULL,
        ReferenceDate date NOT NULL,
        ReferenceDateEvidenceSourceRowNumber int NOT NULL,
        ReferenceDateEvidenceSourceColumn varchar(5) NOT NULL,

        CONSTRAINT PK_KbaFz27Observation_SourceCoordinate
            PRIMARY KEY CLUSTERED (SourceFileId, SourceWorksheetId, SourceRowNumber),
        CONSTRAINT CK_KbaFz27Observation_SourceFileSha256
            CHECK (DATALENGTH(SourceFileSha256) = 32),
        CONSTRAINT CK_KbaFz27Observation_SourceRowKind
            CHECK (SourceRowKind IN ('Data','Subtotal')),
        CONSTRAINT CK_KbaFz27Observation_Fz27Number
            CHECK (Fz27Number BETWEEN 1 AND 17 AND Fz27Number <> 13),
        CONSTRAINT CK_KbaFz27Observation_Grain
            CHECK (AnalyticalGrainCode IN ('StateVehicle','NationalVehicle','BrandVehicle','ModelVehicle','DistrictVehicle','PostalCodeVehicle','MunicipalityVehicle')),
        CONSTRAINT CK_KbaFz27Observation_RowRole
            CHECK (AnalyticalRowRole IN ('Observation','SourceSubtotal','SourceTotal')),
        CONSTRAINT CK_KbaFz27Observation_AdditiveRole
            CHECK (IsAdditiveComponent = CASE WHEN AnalyticalRowRole = 'Observation' THEN CONVERT(bit,1) ELSE CONVERT(bit,0) END),
        CONSTRAINT CK_KbaFz27Observation_Mask
            CHECK (DATALENGTH(SourceColumnPresenceMask) = 2),
        CONSTRAINT CK_KbaFz27Observation_RowSha256
            CHECK (DATALENGTH(SourceRowSha256) = 32),
        CONSTRAINT CK_KbaFz27Observation_ReferenceEvidence
            CHECK (ReferenceDateEvidenceSourceRowNumber = 6 AND ReferenceDateEvidenceSourceColumn = 'col_b')
    );

    CREATE TABLE dbo.KbaFz27FieldOccurrence
    (
        SourceFileId bigint NOT NULL,
        SourceWorksheetId bigint NOT NULL,
        SourceRowNumber int NOT NULL,
        SourceColumnOrdinal tinyint NOT NULL,
        SourceColumnName varchar(5) NOT NULL,
        SourceColumnPresent bit NOT NULL,
        SourceValueText nvarchar(39) COLLATE Latin1_General_100_BIN2 NULL,
        SourceValueDisposition varchar(24) NOT NULL,
        NumericValue decimal(38,17) NULL,

        CONSTRAINT PK_KbaFz27FieldOccurrence
            PRIMARY KEY CLUSTERED (SourceFileId, SourceWorksheetId, SourceRowNumber, SourceColumnOrdinal),
        CONSTRAINT CK_KbaFz27FieldOccurrence_Ordinal
            CHECK (SourceColumnOrdinal BETWEEN 1 AND 15),
        CONSTRAINT CK_KbaFz27FieldOccurrence_Name
            CHECK (SourceColumnName = 'col_' + CHAR(96 + CONVERT(int, SourceColumnOrdinal))),
        CONSTRAINT CK_KbaFz27FieldOccurrence_Disposition
            CHECK (SourceValueDisposition IN ('NULL','EmptyString','Suppressed','NumericExact','Text','InvalidNumeric','UnverifiedLocaleNumeric')),
        CONSTRAINT CK_KbaFz27FieldOccurrence_NumericValue
            CHECK (
                (SourceValueDisposition = 'NumericExact' AND NumericValue IS NOT NULL)
                OR (SourceValueDisposition <> 'NumericExact' AND NumericValue IS NULL)
            ),
        CONSTRAINT CK_KbaFz27FieldOccurrence_Presence
            CHECK (
                (SourceColumnPresent = 0 AND SourceValueText IS NULL)
                OR (SourceColumnPresent = 1 AND SourceValueText IS NOT NULL)
            )
    );

    INSERT dbo.KbaFz27Observation
    (
        SourceFileId, SourceWorksheetId, SourceFileName, SourceVersionCode,
        SourceFileSha256, WorksheetName, Fz27Number, SourceIdentifier,
        SourceRowNumber, SourceRowKind, AnalyticalGrainCode, AnalyticalRowRole,
        IsAdditiveComponent, SourceColumnPresenceMask, SourceRowSha256,
        ReferenceDate, ReferenceDateEvidenceSourceRowNumber, ReferenceDateEvidenceSourceColumn
    )
    /* s = @ExpectedSources; e = @ExpectedWorksheets. SourceVersionCode is
       declared only by @ExpectedSources and must stay in the s scope. */
    SELECT r.SourceFileId, r.SourceWorksheetId, sf.SourceFileName, s.SourceVersionCode,
           sf.SourceFileSha256, r.WorksheetName, CONVERT(tinyint, sw.WorksheetOrdinal - 3),
           r.SourceIdentifier, r.SourceRowNumber, r.SourceRowKind,
           CASE WHEN sw.WorksheetOrdinal BETWEEN 4 AND 10 THEN 'StateVehicle'
                WHEN sw.WorksheetOrdinal BETWEEN 11 AND 13 THEN 'NationalVehicle'
                WHEN sw.WorksheetOrdinal IN (14,15) THEN 'BrandVehicle'
                WHEN sw.WorksheetOrdinal = 17 THEN 'ModelVehicle'
                WHEN sw.WorksheetOrdinal = 18 THEN 'DistrictVehicle'
                WHEN sw.WorksheetOrdinal = 19 THEN 'PostalCodeVehicle'
                WHEN sw.WorksheetOrdinal = 20 THEN 'MunicipalityVehicle'
                ELSE 'NationalVehicle' END,
            CASE
              WHEN sw.WorksheetOrdinal IN (11,12,13)
                   AND r.SourceRowNumber = e.SemanticStartRow THEN 'SourceTotal'
              WHEN sw.WorksheetOrdinal = 17
                   AND CONVERT(varbinary(max), r.col_b) = CONVERT(varbinary(max), N'Alternativer Antrieb insgesamt') THEN 'SourceTotal'
              WHEN CONVERT(varbinary(max), r.col_b) = CONVERT(varbinary(max), N'Deutschland insgesamt') THEN 'SourceTotal'
              WHEN r.col_b COLLATE Latin1_General_100_BIN2 LIKE N'% zusammen'
                OR (sw.WorksheetOrdinal IN (11,12,13,17)
                    AND r.col_b COLLATE Latin1_General_100_BIN2 LIKE N'% insgesamt') THEN 'SourceSubtotal'
             ELSE 'Observation'
           END,
           CASE
             WHEN sw.WorksheetOrdinal IN (11,12,13) AND r.SourceRowNumber = e.SemanticStartRow THEN CONVERT(bit,0)
             WHEN sw.WorksheetOrdinal = 17 AND CONVERT(varbinary(max), r.col_b) = CONVERT(varbinary(max), N'Alternativer Antrieb insgesamt') THEN CONVERT(bit,0)
              WHEN CONVERT(varbinary(max), r.col_b) = CONVERT(varbinary(max), N'Deutschland insgesamt') THEN CONVERT(bit,0)
              WHEN r.col_b COLLATE Latin1_General_100_BIN2 LIKE N'% zusammen'
                OR (sw.WorksheetOrdinal IN (11,12,13,17)
                    AND r.col_b COLLATE Latin1_General_100_BIN2 LIKE N'% insgesamt') THEN CONVERT(bit,0)
             ELSE CONVERT(bit,1)
           END,
           r.SourceColumnPresenceMask, r.SourceRowSha256,
            s.ReferenceDate, 6, 'col_b'
    FROM raw.KbaRows AS r
    INNER JOIN ctl.SourceFiles AS sf ON sf.SourceFileId = r.SourceFileId
    INNER JOIN ctl.SourceWorksheets AS sw ON sw.SourceFileId = r.SourceFileId AND sw.SourceWorksheetId = r.SourceWorksheetId
    INNER JOIN @ExpectedSources AS s ON s.SourceFileId = r.SourceFileId
    INNER JOIN @ExpectedWorksheets AS e ON e.SourceFileId = sw.SourceFileId AND e.WorksheetOrdinal = sw.WorksheetOrdinal
    WHERE e.SemanticStartRow IS NOT NULL
      AND r.SourceRowNumber BETWEEN e.SemanticStartRow AND e.SemanticLastRow
      AND r.SourceRowKind IN ('Data','Subtotal')
      AND (r.col_a IS NOT NULL OR r.col_b IS NOT NULL OR r.col_c IS NOT NULL OR r.col_d IS NOT NULL
        OR r.col_e IS NOT NULL OR r.col_f IS NOT NULL OR r.col_g IS NOT NULL OR r.col_h IS NOT NULL
        OR r.col_i IS NOT NULL OR r.col_j IS NOT NULL OR r.col_k IS NOT NULL OR r.col_l IS NOT NULL
        OR r.col_m IS NOT NULL OR r.col_n IS NOT NULL OR r.col_o IS NOT NULL);

    INSERT dbo.KbaFz27FieldOccurrence
    (
        SourceFileId, SourceWorksheetId, SourceRowNumber, SourceColumnOrdinal,
        SourceColumnName, SourceColumnPresent, SourceValueText,
        SourceValueDisposition, NumericValue
    )
    SELECT o.SourceFileId, o.SourceWorksheetId, o.SourceRowNumber,
           v.SourceColumnOrdinal, v.SourceColumnName, v.SourceColumnPresent,
           CONVERT(nvarchar(39), v.SourceValueText),
           d.SourceValueDisposition,
           CASE WHEN d.SourceValueDisposition = 'NumericExact'
                THEN TRY_CONVERT(decimal(38,17), v.SourceValueText)
                ELSE NULL END
    FROM dbo.KbaFz27Observation AS o
    INNER JOIN raw.KbaRows AS r
      ON r.SourceFileId = o.SourceFileId
     AND r.SourceWorksheetId = o.SourceWorksheetId
     AND r.SourceRowNumber = o.SourceRowNumber
    INNER JOIN ctl.SourceWorksheets AS sw
      ON sw.SourceFileId = o.SourceFileId
     AND sw.SourceWorksheetId = o.SourceWorksheetId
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
    ) AS v(SourceColumnOrdinal, SourceColumnName, SourceValueText, SourceColumnPresent)
    CROSS APPLY
    (
        VALUES
        (
            CASE
                WHEN v.SourceValueText IS NULL THEN 'NULL'
                WHEN v.SourceValueText = N'' THEN 'EmptyString'
                WHEN CONVERT(varbinary(max), v.SourceValueText) IN (CONVERT(varbinary(max), N'-'), CONVERT(varbinary(max), NCHAR(0x2013)), CONVERT(varbinary(max), NCHAR(0x2014)), CONVERT(varbinary(max), N'...')) THEN 'Suppressed'
                /* The approved source audit shows a literal period used as
                   source text in FZ 27.16/FZ 27.17 numeric positions. It is
                   not a decimal value and must remain text, not an invalid
                   numeric that trips 51221. */
                WHEN v.SourceValueText = N'.'
                 AND ((sw.WorksheetOrdinal = 19 AND v.SourceColumnOrdinal IN (3,4,5,6,7,8))
                   OR (sw.WorksheetOrdinal = 20 AND v.SourceColumnOrdinal IN (5,6,7,9,10))) THEN 'Text'
                /* FZ 27.9 col_b contains historical date labels. The dots
                   are date separators, not numeric separators. Parse only
                   for classification with the explicit German date style;
                   the original text is still stored unchanged. */
                WHEN sw.WorksheetOrdinal = 12
                 AND v.SourceColumnOrdinal = 2
                 AND v.SourceValueText LIKE N'[0-9][0-9].[0-9][0-9].[0-9][0-9][0-9][0-9]'
                 AND v.SourceValueText NOT LIKE N'%[^0-9.]%'
                 AND TRY_CONVERT(date, v.SourceValueText, 104) IS NOT NULL THEN 'Text'
                WHEN v.SourceValueText LIKE N'%,%' AND v.SourceValueText NOT LIKE N'%[^0-9,+-]%' THEN 'UnverifiedLocaleNumeric'
                WHEN v.SourceValueText NOT LIKE N'%[^0-9.+-]%'
                 AND v.SourceValueText NOT LIKE N'%[0-9][+-]%'
                 AND v.SourceValueText NOT LIKE N'%[.][+-]%'
                 AND v.SourceValueText NOT LIKE N'%[+-][+-]%'
                 AND v.SourceValueText NOT LIKE N'%[.][.]%'
                 AND v.SourceValueText NOT LIKE N'%.'
                 AND v.SourceValueText NOT LIKE N'.%'
                 AND TRY_CONVERT(decimal(38,17), v.SourceValueText) IS NOT NULL THEN 'NumericExact'
                WHEN v.SourceValueText NOT LIKE N'%[^0-9.+-]%' THEN 'InvalidNumeric'
                ELSE 'Text'
            END
        )
    ) AS d(SourceValueDisposition);

    IF (SELECT COUNT_BIG(*) FROM dbo.KbaFz27Observation) <> @ExpectedObservationRows
       OR (SELECT COUNT_BIG(*) FROM dbo.KbaFz27FieldOccurrence) <> @ExpectedFieldRows
        THROW 51217, N'KBA typed target row counts failed before commit.', 1;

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
           OR CONVERT(varbinary(max), o.SourceColumnPresenceMask) <> CONVERT(varbinary(max), r.SourceColumnPresenceMask)
           OR CONVERT(varbinary(max), o.SourceRowSha256) <> CONVERT(varbinary(max), r.SourceRowSha256)
    )
        THROW 51218, N'KBA observation lineage does not resolve exactly to one RAW source coordinate.', 1;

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
    INNER JOIN SourceValues AS s
      ON s.SourceFileId = f.SourceFileId AND s.SourceWorksheetId = f.SourceWorksheetId AND s.SourceRowNumber = f.SourceRowNumber AND s.SourceColumnOrdinal = f.SourceColumnOrdinal
    WHERE (f.SourceValueText IS NULL AND s.SourceValueText IS NOT NULL)
       OR (f.SourceValueText IS NOT NULL AND s.SourceValueText IS NULL)
       OR (f.SourceValueText IS NOT NULL AND s.SourceValueText IS NOT NULL AND DATALENGTH(f.SourceValueText) <> DATALENGTH(s.SourceValueText))
       OR (f.SourceValueText IS NOT NULL AND s.SourceValueText IS NOT NULL AND CONVERT(varbinary(max), f.SourceValueText) <> CONVERT(varbinary(max), s.SourceValueText));

    IF @TextMismatchCount <> 0
        THROW 51219, N'KBA source text mismatch: NULL, length, or binary representation differs.', 1;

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
          AND (v.SourceValueText IS NULL OR TRY_CONVERT(decimal(38,17), v.SourceValueText) IS NULL
            OR f.NumericValue <> TRY_CONVERT(decimal(38,17), v.SourceValueText))
    )
        THROW 51220, N'KBA numeric sidecar conversion is missing, invalid, or precision-changing.', 1;

    IF EXISTS (SELECT 1 FROM dbo.KbaFz27FieldOccurrence WHERE SourceValueDisposition IN ('InvalidNumeric','UnverifiedLocaleNumeric'))
        THROW 51221, N'KBA numeric lexical precision or locale semantics are not independently verified.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM dbo.KbaFz27FieldOccurrence AS f
        CROSS APPLY
        (
            VALUES
            (
                CASE WHEN CHARINDEX(N'.', f.SourceValueText) > 0
                     THEN SUBSTRING(f.SourceValueText, CHARINDEX(N'.', f.SourceValueText) + 1, 4000)
                     ELSE N'' END,
                CASE WHEN CHARINDEX(N'.', f.SourceValueText) > 0
                     THEN LEFT(f.SourceValueText, CHARINDEX(N'.', f.SourceValueText) - 1)
                     ELSE f.SourceValueText END
            )
        ) AS p(FractionPart, IntegerPart)
        WHERE f.SourceValueDisposition = 'NumericExact'
          AND (LEN(p.FractionPart) > 17
            OR CASE WHEN p.IntegerPart NOT LIKE N'%[1-9]%'
                    THEN 0
                    ELSE LEN(p.IntegerPart) - PATINDEX(N'%[1-9]%', p.IntegerPart) + 1
               END > 21)
    )
        THROW 51225, N'KBA numeric lexical precision exceeds DECIMAL(38,17); no rounding is permitted.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM dbo.KbaFz27Observation
        WHERE (AnalyticalRowRole <> 'Observation' AND IsAdditiveComponent <> 0)
           OR (AnalyticalRowRole = 'Observation' AND IsAdditiveComponent <> 1)
           OR Fz27Number = 13
    )
        THROW 51222, N'KBA hierarchical source totals/subtotals or chart rows were promoted as additive facts.', 1;

    IF @RawRowsBefore <> (SELECT COUNT_BIG(*) FROM raw.KbaRows WHERE SourceFileId IN (2,3,4))
       OR @RawDataRowsBefore <> (SELECT COUNT_BIG(*) FROM raw.KbaRows WHERE SourceFileId IN (2,3,4) AND SourceRowKind = 'Data')
       OR @RawPopulatedCellsBefore <> (
           SELECT SUM(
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
           FROM raw.KbaRows WHERE SourceFileId IN (2,3,4)
       )
        THROW 51223, N'KBA RAW inventory changed during migration.', 1;

    ALTER TABLE dbo.KbaFz27Observation WITH CHECK
        ADD CONSTRAINT FK_KbaFz27Observation_SourceFile
            FOREIGN KEY (SourceFileId) REFERENCES ctl.SourceFiles (SourceFileId);
    ALTER TABLE dbo.KbaFz27Observation WITH CHECK
        ADD CONSTRAINT FK_KbaFz27Observation_SourceWorksheet
            FOREIGN KEY (SourceFileId, SourceWorksheetId) REFERENCES ctl.SourceWorksheets (SourceFileId, SourceWorksheetId);
    ALTER TABLE dbo.KbaFz27Observation WITH CHECK
        ADD CONSTRAINT FK_KbaFz27Observation_RawCoordinate
            FOREIGN KEY (SourceFileId, SourceWorksheetId, SourceRowNumber) REFERENCES raw.KbaRows (SourceFileId, SourceWorksheetId, SourceRowNumber);
    ALTER TABLE dbo.KbaFz27FieldOccurrence WITH CHECK
        ADD CONSTRAINT FK_KbaFz27FieldOccurrence_Observation
            FOREIGN KEY (SourceFileId, SourceWorksheetId, SourceRowNumber) REFERENCES dbo.KbaFz27Observation (SourceFileId, SourceWorksheetId, SourceRowNumber);

    CREATE INDEX IX_KbaFz27Observation_Grain
        ON dbo.KbaFz27Observation (SourceFileId, AnalyticalGrainCode, ReferenceDate, IsAdditiveComponent);
    CREATE INDEX IX_KbaFz27Observation_WorksheetRole
        ON dbo.KbaFz27Observation (SourceFileId, SourceWorksheetId, AnalyticalRowRole, SourceRowNumber);
    CREATE INDEX IX_KbaFz27FieldOccurrence_Disposition
        ON dbo.KbaFz27FieldOccurrence (SourceFileId, SourceWorksheetId, SourceColumnOrdinal, SourceValueDisposition);

    /* Candidate natural keys were profiled in the source audit but are not
       promoted: repeated labels/codes occur across valid source hierarchies.
       The source coordinate is the only approved analytical key. */
    IF EXISTS
    (
        SELECT 1
        FROM sys.indexes AS ix
        INNER JOIN sys.tables AS t ON t.object_id = ix.object_id
        WHERE t.name = N'KbaFz27Observation'
          AND ix.is_unique = 1
          AND ix.name <> N'PK_KbaFz27Observation_SourceCoordinate'
    )
        THROW 51226, N'An unapproved KBA natural key or unique index was promoted.', 1;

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
        THROW 51227, N'KBA worksheet-to-analytical-grain mapping is not approved.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM @ExpectedSources AS s
        INNER JOIN dbo.KbaFz27Observation AS o ON o.SourceFileId = s.SourceFileId
        WHERE o.SourceVersionCode <> s.SourceVersionCode
           OR o.SourceFileSha256 <> s.SourceFileSha256
           OR o.ReferenceDate <> s.ReferenceDate
           OR o.ReferenceDateEvidenceSourceRowNumber <> 6
           OR o.ReferenceDateEvidenceSourceColumn <> 'col_b'
    )
        THROW 51228, N'KBA promoted source version or reference-date evidence is not preserved.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM dbo.KbaFz27Observation
        GROUP BY SourceFileId, SourceWorksheetId, SourceRowNumber
        HAVING COUNT_BIG(*) <> 1
    )
       OR EXISTS
    (
        SELECT 1
        FROM dbo.KbaFz27FieldOccurrence
        GROUP BY SourceFileId, SourceWorksheetId, SourceRowNumber, SourceColumnOrdinal
        HAVING COUNT_BIG(*) <> 1
    )
        THROW 51229, N'KBA source-coordinate or field-occurrence duplicate key detected.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM sys.foreign_keys AS fk
        INNER JOIN sys.tables AS t ON t.object_id = fk.parent_object_id
        WHERE t.name IN (N'KbaFz27Observation',N'KbaFz27FieldOccurrence')
          AND (fk.is_disabled <> 0 OR fk.is_not_trusted <> 0)
    )
        THROW 51224, N'KBA foreign-key trust or enabled-state validation failed.', 1;

    SELECT N'KBA_TYPED_DEPLOYMENT_PRECOMMIT' AS CheckId,
           @RawRowsBefore AS RawRows,
           @RawDataRowsBefore AS RawDataRows,
           @RawPopulatedCellsBefore AS RawPopulatedCells,
           (SELECT COUNT_BIG(*) FROM dbo.KbaFz27Observation) AS ObservationRows,
           (SELECT COUNT_BIG(*) FROM dbo.KbaFz27FieldOccurrence) AS FieldOccurrenceRows,
           @TextMismatchCount AS SourceTextMismatchRows,
           CONVERT(bigint,0) AS NumericConversionFailures,
           CONVERT(bigint,0) AS ForeignKeyFailures,
           CONVERT(bigint,0) AS DoubleCountingPromotionFailures,
           N'PASS' AS Status;

    COMMIT TRANSACTION;

    SELECT N'KBA_TYPED_DEPLOYMENT' AS CheckId,
           N'COMMITTED' AS TransactionStatus,
           N'dbo.KbaFz27Observation' AS ObservationTable,
           N'dbo.KbaFz27FieldOccurrence' AS FieldOccurrenceTable,
           @ExpectedObservationRows AS ExpectedObservationRows,
           @ExpectedFieldRows AS ExpectedFieldOccurrenceRows;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    SELECT N'KBA_TYPED_DEPLOYMENT' AS CheckId,
           N'ROLLEDBACK' AS TransactionStatus,
           ERROR_NUMBER() AS ErrorNumber,
           ERROR_MESSAGE() AS ErrorMessage;
    THROW;
END CATCH;
