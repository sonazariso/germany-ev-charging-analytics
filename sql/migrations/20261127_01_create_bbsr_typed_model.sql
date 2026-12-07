/*
    BBSR typed analytical model, source version 5

    Target: GermanyEVCharging / dbo
    Source: ctl.SourceFiles.SourceFileId = 5
    SHA-256: 083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525

    This is a fail-closed, one-shot deployment. It never changes ctl or raw.
    The target tables are source-versioned and keyed by immutable RAW source
    coordinates. The transaction is committed only after source shape,
    numeric conversion, provenance, source-wide Bez_KRS consistency, row
    counts, relationship cardinality, and exact source-text checks pass.

    Do not rerun this file after a successful deployment. If any target table
    already exists, the script stops without changing it.
*/

USE [GermanyEVCharging];
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_WARNINGS ON;

DECLARE @ExpectedSourceFileId bigint = 5;
DECLARE @ExpectedSha256Hex varchar(64) =
    '083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525';
DECLARE @ExpectedSha256 varbinary(32) = CONVERT(varbinary(32), @ExpectedSha256Hex, 2);

IF DB_NAME() <> N'GermanyEVCharging'
    THROW 51100, N'BBSR deployment must run in GermanyEVCharging.', 1;

IF OBJECT_ID(N'dbo.BbsrMunicipality', N'U') IS NOT NULL
    OR OBJECT_ID(N'dbo.BbsrDistrict', N'U') IS NOT NULL
    OR OBJECT_ID(N'dbo.BbsrDistrictRegionMembership', N'U') IS NOT NULL
    THROW 51101, N'At least one BBSR typed target already exists; deployment stopped.', 1;

DECLARE @ExpectedWorksheets TABLE
(
    WorksheetOrdinal smallint NOT NULL PRIMARY KEY,
    WorksheetName nvarchar(255) COLLATE Latin1_General_100_BIN2 NOT NULL,
    WorksheetKind varchar(20) NOT NULL,
    ExpectedRetainedRows bigint NOT NULL,
    ExpectedDataRows bigint NOT NULL,
    ExpectedWidth smallint NOT NULL
);

INSERT @ExpectedWorksheets
    (WorksheetOrdinal, WorksheetName, WorksheetKind, ExpectedRetainedRows,
     ExpectedDataRows, ExpectedWidth)
VALUES
    (1, N'Nutzungshinweise', 'Metadata', 14, 0, 1),
    (2, N'Administrativ', 'Data', 10951, 10949, 16),
    (3, N'Gemeindereferenz (inkl. Kreise)', 'Data', 10951, 10949, 150),
    (4, N'Kreisreferenz', 'Data', 402, 400, 76),
    (5, N'Metropolregionen', 'Data', 450, 448, 4),
    (6, N'Grenzregionen', 'Data', 410, 408, 4);

DECLARE @SourceVersionCount bigint;
SELECT @SourceVersionCount = COUNT_BIG(*)
FROM ctl.SourceFiles AS sf
WHERE sf.SourceFileId = @ExpectedSourceFileId
  AND sf.SourceSystemCode = 'BBSR'
  AND sf.SourceFileName = N'raumgliederungen-referenzen-2025.xlsx'
  AND sf.SourceFileSha256 = @ExpectedSha256;

IF @SourceVersionCount <> 1
    THROW 51102, N'Expected BBSR source identity is not present exactly once.', 1;

IF EXISTS
(
    SELECT 1
    FROM @ExpectedWorksheets AS e
    FULL OUTER JOIN
    (
        SELECT *
        FROM ctl.SourceWorksheets
        WHERE SourceFileId = @ExpectedSourceFileId
    ) AS sw
      ON sw.WorksheetOrdinal = e.WorksheetOrdinal
    WHERE e.WorksheetOrdinal IS NULL
       OR sw.SourceWorksheetId IS NULL
       OR sw.WorksheetName COLLATE Latin1_General_100_BIN2
             <> e.WorksheetName COLLATE Latin1_General_100_BIN2
       OR sw.WorksheetKind <> e.WorksheetKind
       OR sw.ReportedRowCount <> e.ExpectedRetainedRows
       OR sw.FirstUsedRowNumber <> 1
       OR sw.LastUsedRowNumber <> e.ExpectedRetainedRows
)
    THROW 51103, N'BBSR worksheet catalog differs from the approved source shape.', 1;

DECLARE @RawTotalRows bigint;
DECLARE @RawDataRows bigint;
DECLARE @RawTabularPositions bigint;
SELECT
    @RawTotalRows = COUNT_BIG(*),
    @RawDataRows = COALESCE(SUM(CASE WHEN r.SourceRowKind = 'Data' THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0),
    @RawTabularPositions = COALESCE(SUM(CASE WHEN sw.WorksheetKind = 'Data' THEN CONVERT(bigint, r.SourceColumnCount) ELSE CONVERT(bigint, 0) END), 0)
FROM raw.BbsrRows AS r
INNER JOIN ctl.SourceWorksheets AS sw
  ON sw.SourceFileId = r.SourceFileId
 AND sw.SourceWorksheetId = r.SourceWorksheetId
WHERE r.SourceFileId = @ExpectedSourceFileId;

IF @RawTotalRows <> 23178
   OR @RawDataRows <> 23154
   OR @RawTabularPositions <>
      (SELECT SUM(CONVERT(bigint, ExpectedRetainedRows) * CONVERT(bigint, ExpectedWidth))
       FROM @ExpectedWorksheets
       WHERE WorksheetKind = 'Data')
    THROW 51104, N'BBSR RAW total/data shape differs from the approved source evidence.', 1;

/* 250 is the number of distinct worksheet-local tabular field positions:
   16 + 150 + 76 + 4 + 4. The raw row-position sum above is intentionally a
   separate check and is not used as a substitute for this field count. */
IF (SELECT SUM(CONVERT(bigint, ExpectedWidth)) FROM @ExpectedWorksheets WHERE WorksheetKind = 'Data') <> 250
    THROW 51105, N'BBSR expected tabular field-position count is not 250.', 1;

IF EXISTS
(
    SELECT 1
    FROM @ExpectedWorksheets AS e
    LEFT JOIN
    (
        SELECT sw.WorksheetOrdinal, sw.WorksheetName, sw.WorksheetKind,
               COUNT_BIG(*) AS RawRows,
               SUM(CASE WHEN r.SourceRowKind = 'Data' THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END) AS DataRows,
               MIN(r.SourceColumnCount) AS MinimumWidth,
               MAX(r.SourceColumnCount) AS MaximumWidth
        FROM ctl.SourceWorksheets AS sw
        LEFT JOIN raw.BbsrRows AS r
          ON r.SourceFileId = sw.SourceFileId
         AND r.SourceWorksheetId = sw.SourceWorksheetId
        WHERE sw.SourceFileId = @ExpectedSourceFileId
        GROUP BY sw.WorksheetOrdinal, sw.WorksheetName, sw.WorksheetKind
    ) AS a
      ON a.WorksheetOrdinal = e.WorksheetOrdinal
    WHERE a.WorksheetOrdinal IS NULL
       OR a.RawRows <> e.ExpectedRetainedRows
       OR a.DataRows <> e.ExpectedDataRows
       OR a.MinimumWidth <> e.ExpectedWidth
       OR a.MaximumWidth <> e.ExpectedWidth
)
    THROW 51106, N'BBSR RAW worksheet counts or worksheet-local widths differ.', 1;

IF EXISTS
(
    SELECT 1
    FROM raw.BbsrRows AS r
    LEFT JOIN ctl.SourceWorksheets AS sw
      ON sw.SourceFileId = r.SourceFileId
     AND sw.SourceWorksheetId = r.SourceWorksheetId
    WHERE r.SourceFileId = @ExpectedSourceFileId
      AND (sw.SourceWorksheetId IS NULL
        OR r.WorksheetName COLLATE Latin1_General_100_BIN2
             <> sw.WorksheetName COLLATE Latin1_General_100_BIN2
        OR r.SourceIdentifier COLLATE Latin1_General_100_BIN2
             <> (N'BBSR|worksheet=' + CONVERT(nvarchar(10), sw.WorksheetOrdinal)
                 + N'|row=' + CONVERT(nvarchar(20), r.SourceRowNumber)) COLLATE Latin1_General_100_BIN2
        OR r.SourceRowSha256 IS NULL
        OR DATALENGTH(r.SourceRowSha256) <> 32
        OR DATALENGTH(r.SourceColumnPresenceMask) <> ((r.SourceColumnCount + 7) / 8))
)
    THROW 51107, N'BBSR RAW lineage, identifier, row-hash, or presence-mask evidence failed.', 1;

/* The source key and Bez_KRS comparison is deliberately byte-based. SQL
   ordinary text equality is not sufficient for trailing-space proof. */
DECLARE @BezKrsConsistencyFailures bigint;
;WITH Occurrences AS
(
    SELECT CONVERT(varbinary(8000), r.col_n) AS KrsBinary,
           r.col_p AS BezKrs,
           CONVERT(varbinary(8000), r.col_p) AS BezKrsBinary,
           CONVERT(bigint, 63) AS SourceWorksheetId
    FROM raw.BbsrRows AS r
    WHERE r.SourceFileId = @ExpectedSourceFileId
      AND r.SourceWorksheetId = 63
      AND r.SourceRowKind = 'Data'
    UNION ALL
    SELECT CONVERT(varbinary(8000), r.col_bx),
           r.col_bz,
           CONVERT(varbinary(8000), r.col_bz),
           CONVERT(bigint, 64)
    FROM raw.BbsrRows AS r
    WHERE r.SourceFileId = @ExpectedSourceFileId
      AND r.SourceWorksheetId = 64
      AND r.SourceRowKind = 'Data'
), ByKey AS
(
    SELECT KrsBinary,
           SUM(CASE WHEN SourceWorksheetId = 63 THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END) AS AdministrativRows,
           SUM(CASE WHEN SourceWorksheetId = 64 THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END) AS GemeindereferenzRows,
           COUNT_BIG(DISTINCT BezKrsBinary) AS DistinctBezKrsValues,
           MAX(DATALENGTH(BezKrs)) AS MaximumBezKrsBytes
    FROM Occurrences
    GROUP BY KrsBinary
)
SELECT @BezKrsConsistencyFailures = COUNT_BIG(*)
FROM ByKey
WHERE AdministrativRows = 0
   OR GemeindereferenzRows = 0
   OR DistinctBezKrsValues <> 1;

IF @BezKrsConsistencyFailures > 0
    THROW 51108, N'Bez_KRS is not byte-consistent across its two source worksheets.', 1;

/* Exact numeric source contract. Numeric sidecars are nullable by design,
   but this approved source must have no missing, invalid, overflowed, or
   precision-changing population/area values. */
DECLARE @NumericFailureCount bigint;
;WITH NumericRows AS
(
    SELECT N'Administrativ' AS WorksheetName, r.SourceRowNumber,
           r.col_e AS PopulationText, r.col_f AS AreaText
    FROM raw.BbsrRows AS r
    WHERE r.SourceFileId = @ExpectedSourceFileId AND r.SourceWorksheetId = 63 AND r.SourceRowKind = 'Data'
    UNION ALL
    SELECT N'Gemeindereferenz (inkl. Kreise)', r.SourceRowNumber, r.col_e, r.col_f
    FROM raw.BbsrRows AS r
    WHERE r.SourceFileId = @ExpectedSourceFileId AND r.SourceWorksheetId = 64 AND r.SourceRowKind = 'Data'
    UNION ALL
    SELECT N'Kreisreferenz', r.SourceRowNumber, r.col_c, r.col_d
    FROM raw.BbsrRows AS r
    WHERE r.SourceFileId = @ExpectedSourceFileId AND r.SourceWorksheetId = 65 AND r.SourceRowKind = 'Data'
), Profiled AS
(
    SELECT n.*,
           TRY_CONVERT(bigint, n.PopulationText) AS ParsedPopulation,
           TRY_CONVERT(decimal(38,17), n.AreaText) AS ParsedArea38_17,
           TRY_CONVERT(decimal(21,17), n.AreaText) AS ParsedArea21_17,
           CASE WHEN n.AreaText IS NULL OR n.AreaText = N'' THEN 1
                WHEN n.AreaText LIKE N'%[^0-9.+-]%' THEN 1
                WHEN n.AreaText LIKE N'%[^0-9]%' AND n.AreaText NOT LIKE N'%[.]%' THEN 1
                WHEN LEN(n.AreaText) - LEN(REPLACE(n.AreaText, N'.', N'')) > 1 THEN 1
                ELSE 0 END AS InvalidAreaLexeme
    FROM NumericRows AS n
), AreaParts AS
(
    SELECT p.*,
           CASE WHEN CHARINDEX(N'.', p.AreaText) > 0
                THEN LEFT(p.AreaText, CHARINDEX(N'.', p.AreaText) - 1)
                ELSE p.AreaText END AS IntegerPart,
           CASE WHEN CHARINDEX(N'.', p.AreaText) > 0
                THEN SUBSTRING(p.AreaText, CHARINDEX(N'.', p.AreaText) + 1, 4000)
                ELSE N'' END AS FractionPart
    FROM Profiled AS p
), NumericFailures AS
(
    SELECT *
    FROM AreaParts AS p
    WHERE p.PopulationText IS NULL OR p.PopulationText = N''
       OR p.ParsedPopulation IS NULL
       OR p.AreaText IS NULL OR p.AreaText = N''
       OR p.InvalidAreaLexeme = 1
       OR p.ParsedArea38_17 IS NULL OR p.ParsedArea21_17 IS NULL
       OR (CASE WHEN p.IntegerPart NOT LIKE N'%[1-9]%'
                THEN 0
                ELSE LEN(p.IntegerPart) - PATINDEX(N'%[1-9]%', p.IntegerPart) + 1
           END) > 4
       OR (LEN(p.FractionPart) > 17 AND SUBSTRING(p.FractionPart, 18, 4000) LIKE N'%[1-9]%')
       OR CONVERT(decimal(38,17), p.ParsedArea21_17) <> p.ParsedArea38_17
)
SELECT @NumericFailureCount = COUNT_BIG(*) FROM NumericFailures;

IF @NumericFailureCount > 0
    THROW 51109, N'BBSR numeric conversion or precision gate failed.', 1;

/* Domain is explicit and source-specific. In particular, code 99 in any
   unrelated source field is not used by this membership classification. */
DECLARE @RegionDomain TABLE
(
    WorksheetId bigint NOT NULL,
    RegionCode nvarchar(50) COLLATE Latin1_General_100_BIN2 NOT NULL,
    RegionName nvarchar(200) COLLATE Latin1_General_100_BIN2 NOT NULL,
    IsNoRegion bit NOT NULL,
    PRIMARY KEY (WorksheetId, RegionCode, RegionName)
);

INSERT @RegionDomain (WorksheetId, RegionCode, RegionName, IsNoRegion)
VALUES
    (66,N'010',N'Hauptstadtregion Berlin-Brandenburg',0),
    (66,N'020',N'Metropolregion FrankfurtRheinMain',0),
    (66,N'030',N'Metropolregion Hamburg',0),
    (66,N'040',N'Metropolregion Hannover Braunschweig Göttingen Wolfsburg',0),
    (66,N'050',N'Metropolregion Mitteldeutschland',0),
    (66,N'060',N'Metropolregion München',0),
    (66,N'070',N'Metropolregion Nordwest',0),
    (66,N'080',N'Metropolregion Nürnberg',0),
    (66,N'090',N'Metropolregion Rhein-Neckar',0),
    (66,N'100',N'Metropolregion Rhein-Ruhr',0),
    (66,N'101',N'Metropole Ruhr',0),
    (66,N'102',N'Metropolregion Rheinland',0),
    (66,N'110',N'Metropolregion Stuttgart',0),
    (66,N'111',N'Verband Region Stuttgart',0),
    (66,N'999',N'keine Metropolregion',1),
    (67,N'10',N'Grenzregion zu Belgien',0),
    (67,N'20',N'Grenzregion zu Dänemark',0),
    (67,N'30',N'Grenzregion zu Frankreich',0),
    (67,N'40',N'Grenzregion zu Luxemburg',0),
    (67,N'50',N'Grenzregion zu den Niederlanden',0),
    (67,N'60',N'Grenzregion zu Österreich',0),
    (67,N'70',N'Grenzregion zu Polen',0),
    (67,N'80',N'Grenzregion zur Schweiz',0),
    (67,N'90',N'Grenzregion zu Tschechien',0),
    (67,N'99',N'keine Grenzregion',1);

IF EXISTS
(
    SELECT 1
    FROM raw.BbsrRows AS r
    LEFT JOIN @RegionDomain AS d
      ON d.WorksheetId = r.SourceWorksheetId
     AND CONVERT(varbinary(8000), d.RegionCode) = CONVERT(varbinary(8000), r.col_c)
     AND CONVERT(varbinary(8000), d.RegionName) = CONVERT(varbinary(8000), r.col_d)
    WHERE r.SourceFileId = @ExpectedSourceFileId
      AND r.SourceWorksheetId IN (66,67)
      AND r.SourceRowKind = 'Data'
      AND d.WorksheetId IS NULL
)
    THROW 51110, N'BBSR region code/name domain contains an unknown source pair.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

    CREATE TABLE dbo.BbsrDistrict
    (
        SourceFileId bigint NOT NULL,
        SourceWorksheetId bigint NOT NULL,
        SourceIdentifier nvarchar(512) COLLATE Latin1_General_100_BIN2 NOT NULL,
        SourceRowNumber int NOT NULL,
        SourceRowKind varchar(20) NOT NULL CONSTRAINT CK_BbsrDistrict_RowKind CHECK (SourceRowKind = 'Data'),
        SourceColumnCount smallint NOT NULL CONSTRAINT CK_BbsrDistrict_ColumnCount CHECK (SourceColumnCount = 76),
        SourceColumnPresenceMask varbinary(19) NOT NULL,
        SourceRowSha256 varbinary(32) NOT NULL CONSTRAINT CK_BbsrDistrict_RowSha256 CHECK (DATALENGTH(SourceRowSha256) = 32),
        ReferenceYear smallint NOT NULL CONSTRAINT CK_BbsrDistrict_ReferenceYear CHECK (ReferenceYear = 2025),
        ReferenceDate date NULL,

        KRS2025 nvarchar(8) COLLATE Latin1_General_100_BIN2 NOT NULL,
        KRS_NAME nvarchar(44) COLLATE Latin1_General_100_BIN2 NULL,
        bev25 nvarchar(7) COLLATE Latin1_General_100_BIN2 NULL,
        fl25 nvarchar(18) COLLATE Latin1_General_100_BIN2 NULL,
        AAB2025 nvarchar(3) COLLATE Latin1_General_100_BIN2 NULL,
        AAB_NAME nvarchar(36) COLLATE Latin1_General_100_BIN2 NULL,
        KAM2025 nvarchar(3) COLLATE Latin1_General_100_BIN2 NULL,
        KAM_NAME nvarchar(32) COLLATE Latin1_General_100_BIN2 NULL,
        KBN2025 nvarchar(1) COLLATE Latin1_General_100_BIN2 NULL,
        KBN_NAME nvarchar(22) COLLATE Latin1_General_100_BIN2 NULL,
        KBK2025 nvarchar(1) COLLATE Latin1_General_100_BIN2 NULL,
        KBK_NAME nvarchar(46) COLLATE Latin1_General_100_BIN2 NULL,
        BND2025 nvarchar(3) COLLATE Latin1_General_100_BIN2 NULL,
        BND_NAME nvarchar(26) COLLATE Latin1_General_100_BIN2 NULL,
        BLD2025 nvarchar(2) COLLATE Latin1_General_100_BIN2 NULL,
        BLD_NAME nvarchar(22) COLLATE Latin1_General_100_BIN2 NULL,
        GR22025 nvarchar(1) COLLATE Latin1_General_100_BIN2 NULL,
        GR2_NAME nvarchar(56) COLLATE Latin1_General_100_BIN2 NULL,
        GRW2025 nvarchar(1) COLLATE Latin1_General_100_BIN2 NULL,
        GRW_NAME nvarchar(16) COLLATE Latin1_General_100_BIN2 NULL,
        SLK2025 nvarchar(1) COLLATE Latin1_General_100_BIN2 NULL,
        SLK_NAME nvarchar(16) COLLATE Latin1_General_100_BIN2 NULL,
        KKR2025 nvarchar(8) COLLATE Latin1_General_100_BIN2 NULL,
        KKR_NAME nvarchar(44) COLLATE Latin1_General_100_BIN2 NULL,
        BLG2025 nvarchar(1) COLLATE Latin1_General_100_BIN2 NULL,
        BLG_NAME nvarchar(6) COLLATE Latin1_General_100_BIN2 NULL,
        N2D2025 nvarchar(4) COLLATE Latin1_General_100_BIN2 NULL,
        N2D_NAME nvarchar(22) COLLATE Latin1_General_100_BIN2 NULL,
        N3D2025 nvarchar(5) COLLATE Latin1_General_100_BIN2 NULL,
        N3D_NAME nvarchar(33) COLLATE Latin1_General_100_BIN2 NULL,
        KRO2025 nvarchar(4) COLLATE Latin1_General_100_BIN2 NULL,
        KRO_NAME nvarchar(29) COLLATE Latin1_General_100_BIN2 NULL,
        RLK2025 nvarchar(1) COLLATE Latin1_General_100_BIN2 NULL,
        RLK_NAME nvarchar(13) COLLATE Latin1_General_100_BIN2 NULL,
        RBZ2025 nvarchar(3) COLLATE Latin1_General_100_BIN2 NULL,
        RBZ_NAME nvarchar(22) COLLATE Latin1_General_100_BIN2 NULL,
        KTL2025 nvarchar(3) COLLATE Latin1_General_100_BIN2 NULL,
        KTL_NAME nvarchar(66) COLLATE Latin1_General_100_BIN2 NULL,
        KTD2025 nvarchar(2) COLLATE Latin1_General_100_BIN2 NULL,
        KTD_NAME nvarchar(41) COLLATE Latin1_General_100_BIN2 NULL,
        KTK2025 nvarchar(2) COLLATE Latin1_General_100_BIN2 NULL,
        KTK_NAME nvarchar(27) COLLATE Latin1_General_100_BIN2 NULL,
        KTO2025 nvarchar(2) COLLATE Latin1_General_100_BIN2 NULL,
        KTO_NAME nvarchar(48) COLLATE Latin1_General_100_BIN2 NULL,
        KTU2025 nvarchar(1) COLLATE Latin1_General_100_BIN2 NULL,
        KTU_NAME nvarchar(41) COLLATE Latin1_General_100_BIN2 NULL,
        RTL2025 nvarchar(3) COLLATE Latin1_General_100_BIN2 NULL,
        RTL_NAME nvarchar(55) COLLATE Latin1_General_100_BIN2 NULL,
        RTO2025 nvarchar(2) COLLATE Latin1_General_100_BIN2 NULL,
        RTO_NAME nvarchar(42) COLLATE Latin1_General_100_BIN2 NULL,
        RTU2025 nvarchar(1) COLLATE Latin1_General_100_BIN2 NULL,
        RTU_NAME nvarchar(35) COLLATE Latin1_General_100_BIN2 NULL,
        SAM2025 nvarchar(1) COLLATE Latin1_General_100_BIN2 NULL,
        SAM_NAME nvarchar(53) COLLATE Latin1_General_100_BIN2 NULL,
        SLT2025 nvarchar(1) COLLATE Latin1_General_100_BIN2 NULL,
        SLT_NAME nvarchar(19) COLLATE Latin1_General_100_BIN2 NULL,
        KSL2025 nvarchar(3) COLLATE Latin1_General_100_BIN2 NULL,
        KSL_NAME nvarchar(41) COLLATE Latin1_General_100_BIN2 NULL,
        KSO2025 nvarchar(2) COLLATE Latin1_General_100_BIN2 NULL,
        KSO_NAME nvarchar(23) COLLATE Latin1_General_100_BIN2 NULL,
        KSU2025 nvarchar(1) COLLATE Latin1_General_100_BIN2 NULL,
        KSU_NAME nvarchar(16) COLLATE Latin1_General_100_BIN2 NULL,
        TH32025 nvarchar(1) COLLATE Latin1_General_100_BIN2 NULL,
        TH3_NAME nvarchar(14) COLLATE Latin1_General_100_BIN2 NULL,
        TH52025 nvarchar(1) COLLATE Latin1_General_100_BIN2 NULL,
        TH5_NAME nvarchar(50) COLLATE Latin1_General_100_BIN2 NULL,
        AAV2025 nvarchar(4) COLLATE Latin1_General_100_BIN2 NULL,
        AAV_NAME nvarchar(173) COLLATE Latin1_General_100_BIN2 NULL,
        AWS2025 nvarchar(1) COLLATE Latin1_General_100_BIN2 NULL,
        AWS_NAME nvarchar(37) COLLATE Latin1_General_100_BIN2 NULL,
        KWS2025 nvarchar(1) COLLATE Latin1_General_100_BIN2 NULL,
        KWS_NAME nvarchar(37) COLLATE Latin1_General_100_BIN2 NULL,
        KWB2025 nvarchar(1) COLLATE Latin1_General_100_BIN2 NULL,
        KWB_NAME nvarchar(19) COLLATE Latin1_General_100_BIN2 NULL,
        KWO2025 nvarchar(1) COLLATE Latin1_General_100_BIN2 NULL,
        KWO_NAME nvarchar(6) COLLATE Latin1_General_100_BIN2 NULL,
        Bez_KRS nvarchar(16) COLLATE Latin1_General_100_BIN2 NULL,
        Population2025 bigint NULL,
        AreaKm2_2025 decimal(21,17) NULL,

        BezKrsSourceWorksheetId bigint NOT NULL,
        BezKrsSourceColumn nvarchar(128) COLLATE Latin1_General_100_BIN2 NOT NULL CONSTRAINT CK_BbsrDistrict_BezKrsSourceColumn CHECK (BezKrsSourceColumn = N'col_bz'),
        BezKrsSourceIdentifier nvarchar(512) COLLATE Latin1_General_100_BIN2 NOT NULL,
        BezKrsSourceRowNumber int NOT NULL,
        BezKrsSourceRowSha256 varbinary(32) NOT NULL CONSTRAINT CK_BbsrDistrict_BezKrsSourceRowSha256 CHECK (DATALENGTH(BezKrsSourceRowSha256) = 32),

        CONSTRAINT PK_BbsrDistrict_SourceCoordinate PRIMARY KEY CLUSTERED (SourceFileId, SourceWorksheetId, SourceRowNumber),
        CONSTRAINT UQ_BbsrDistrict_SourceVersion_KRS UNIQUE (SourceFileId, KRS2025),
        CONSTRAINT FK_BbsrDistrict_SourceFile FOREIGN KEY (SourceFileId) REFERENCES ctl.SourceFiles (SourceFileId),
        CONSTRAINT FK_BbsrDistrict_SourceWorksheet FOREIGN KEY (SourceFileId, SourceWorksheetId) REFERENCES ctl.SourceWorksheets (SourceFileId, SourceWorksheetId),
        CONSTRAINT FK_BbsrDistrict_BezKrsWorksheet FOREIGN KEY (SourceFileId, BezKrsSourceWorksheetId) REFERENCES ctl.SourceWorksheets (SourceFileId, SourceWorksheetId),
        CONSTRAINT FK_BbsrDistrict_BezKrsRawCoordinate FOREIGN KEY (SourceFileId, BezKrsSourceWorksheetId, BezKrsSourceRowNumber) REFERENCES raw.BbsrRows (SourceFileId, SourceWorksheetId, SourceRowNumber)
    );

    CREATE TABLE dbo.BbsrMunicipality
    (
        SourceFileId bigint NOT NULL,
        SourceWorksheetId bigint NOT NULL,
        SourceIdentifier nvarchar(512) COLLATE Latin1_General_100_BIN2 NOT NULL,
        SourceRowNumber int NOT NULL,
        SourceRowKind varchar(20) NOT NULL CONSTRAINT CK_BbsrMunicipality_RowKind CHECK (SourceRowKind = 'Data'),
        SourceColumnCount smallint NOT NULL CONSTRAINT CK_BbsrMunicipality_ColumnCount CHECK (SourceColumnCount = 150),
        SourceColumnPresenceMask varbinary(19) NOT NULL,
        SourceRowSha256 varbinary(32) NOT NULL CONSTRAINT CK_BbsrMunicipality_RowSha256 CHECK (DATALENGTH(SourceRowSha256) = 32),
        ReferenceYear smallint NOT NULL CONSTRAINT CK_BbsrMunicipality_ReferenceYear CHECK (ReferenceYear = 2025),
        ReferenceDate date NULL,

        GEM2025 nvarchar(8) COLLATE Latin1_General_100_BIN2 NOT NULL,
        GEM2025_RS nvarchar(12) COLLATE Latin1_General_100_BIN2 NOT NULL,
        GEM_NAME nvarchar(49) COLLATE Latin1_General_100_BIN2 NULL,
        Bez_GEM nvarchar(32) COLLATE Latin1_General_100_BIN2 NULL,
        bev25 nvarchar(7) COLLATE Latin1_General_100_BIN2 NULL,
        fl25 nvarchar(19) COLLATE Latin1_General_100_BIN2 NULL,
        PLZ_Verwaltungssitz nvarchar(5) COLLATE Latin1_General_100_BIN2 NULL,
        PLZ_multi nvarchar(1) COLLATE Latin1_General_100_BIN2 NULL,
        BWK nvarchar(3) COLLATE Latin1_General_100_BIN2 NULL,
        BWK_multi nvarchar(3) COLLATE Latin1_General_100_BIN2 NULL,
        VWG2025 nvarchar(9) COLLATE Latin1_General_100_BIN2 NULL,
        VWG_NAME nvarchar(49) COLLATE Latin1_General_100_BIN2 NULL,
        Bez_VWG nvarchar(23) COLLATE Latin1_General_100_BIN2 NULL,
        AAG2025 nvarchar(5) COLLATE Latin1_General_100_BIN2 NULL,
        AAG_NAME nvarchar(33) COLLATE Latin1_General_100_BIN2 NULL,
        GMB2025 nvarchar(9) COLLATE Latin1_General_100_BIN2 NULL,
        GMB_NAME nvarchar(45) COLLATE Latin1_General_100_BIN2 NULL,
        DUG2025 nvarchar(1) COLLATE Latin1_General_100_BIN2 NULL,
        DUG_NAME nvarchar(17) COLLATE Latin1_General_100_BIN2 NULL,
        DUV2025 nvarchar(1) COLLATE Latin1_General_100_BIN2 NULL,
        DUV_NAME nvarchar(17) COLLATE Latin1_General_100_BIN2 NULL,
        FUC2025 nvarchar(1) COLLATE Latin1_General_100_BIN2 NULL,
        FUC_NAME nvarchar(11) COLLATE Latin1_General_100_BIN2 NULL,
        FUA2025 nvarchar(6) COLLATE Latin1_General_100_BIN2 NULL,
        FUA_NAME nvarchar(24) COLLATE Latin1_General_100_BIN2 NULL,
        GEB2025 nvarchar(1) COLLATE Latin1_General_100_BIN2 NULL,
        GEB_NAME nvarchar(36) COLLATE Latin1_General_100_BIN2 NULL,
        GGR2025 nvarchar(9) COLLATE Latin1_General_100_BIN2 NULL,
        GGR_NAME nvarchar(35) COLLATE Latin1_General_100_BIN2 NULL,
        GIB2025 nvarchar(2) COLLATE Latin1_General_100_BIN2 NULL,
        GIB_NAME nvarchar(58) COLLATE Latin1_General_100_BIN2 NULL,
        RBG2025 nvarchar(1) COLLATE Latin1_General_100_BIN2 NULL,
        RBG_NAME nvarchar(21) COLLATE Latin1_General_100_BIN2 NULL,
        RBV2025 nvarchar(1) COLLATE Latin1_General_100_BIN2 NULL,
        RBV_NAME nvarchar(21) COLLATE Latin1_General_100_BIN2 NULL,
        RLG2025 nvarchar(1) COLLATE Latin1_General_100_BIN2 NULL,
        RLG_NAME nvarchar(13) COLLATE Latin1_General_100_BIN2 NULL,
        RLV2025 nvarchar(1) COLLATE Latin1_General_100_BIN2 NULL,
        RLV_NAME nvarchar(13) COLLATE Latin1_General_100_BIN2 NULL,
        RS52025 nvarchar(2) COLLATE Latin1_General_100_BIN2 NULL,
        RS5_NAME nvarchar(33) COLLATE Latin1_General_100_BIN2 NULL,
        RSS2025 nvarchar(3) COLLATE Latin1_General_100_BIN2 NULL,
        RSS_NAME nvarchar(69) COLLATE Latin1_General_100_BIN2 NULL,
        RS22025 nvarchar(1) COLLATE Latin1_General_100_BIN2 NULL,
        RS2_NAME nvarchar(16) COLLATE Latin1_General_100_BIN2 NULL,
        RS72025 nvarchar(2) COLLATE Latin1_General_100_BIN2 NULL,
        RS7_NAME nvarchar(52) COLLATE Latin1_General_100_BIN2 NULL,
        GSR2025 nvarchar(8) COLLATE Latin1_General_100_BIN2 NULL,
        GSR_NAME nvarchar(23) COLLATE Latin1_General_100_BIN2 NULL,
        GTL2025 nvarchar(4) COLLATE Latin1_General_100_BIN2 NULL,
        GTL_NAME nvarchar(44) COLLATE Latin1_General_100_BIN2 NULL,
        GTD2025 nvarchar(2) COLLATE Latin1_General_100_BIN2 NULL,
        GTD_NAME nvarchar(19) COLLATE Latin1_General_100_BIN2 NULL,
        GTO2025 nvarchar(3) COLLATE Latin1_General_100_BIN2 NULL,
        GTO_NAME nvarchar(25) COLLATE Latin1_General_100_BIN2 NULL,
        GTU2025 nvarchar(2) COLLATE Latin1_General_100_BIN2 NULL,
        GTU_NAME nvarchar(18) COLLATE Latin1_General_100_BIN2 NULL,
        GVR2025 nvarchar(2) COLLATE Latin1_General_100_BIN2 NULL,
        GVR_NAME nvarchar(23) COLLATE Latin1_General_100_BIN2 NULL,
        GWS2025 nvarchar(1) COLLATE Latin1_General_100_BIN2 NULL,
        GWS_NAME nvarchar(37) COLLATE Latin1_General_100_BIN2 NULL,
        GZ22025 nvarchar(1) COLLATE Latin1_General_100_BIN2 NULL,
        GZ2_NAME nvarchar(30) COLLATE Latin1_General_100_BIN2 NULL,
        GZZ2025 nvarchar(2) COLLATE Latin1_General_100_BIN2 NULL,
        GZZ_NAME nvarchar(31) COLLATE Latin1_General_100_BIN2 NULL,
        GZO2025 nvarchar(2) COLLATE Latin1_General_100_BIN2 NULL,
        GZO_NAME nvarchar(63) COLLATE Latin1_General_100_BIN2 NULL,
        GGZ2025 nvarchar(8) COLLATE Latin1_General_100_BIN2 NULL,
        GGZ_NAME nvarchar(41) COLLATE Latin1_General_100_BIN2 NULL,
        GKF2025 nvarchar(8) COLLATE Latin1_General_100_BIN2 NULL,
        GKF_NAME nvarchar(43) COLLATE Latin1_General_100_BIN2 NULL,
        GMZ2025 nvarchar(8) COLLATE Latin1_General_100_BIN2 NULL,
        GMZ_NAME nvarchar(49) COLLATE Latin1_General_100_BIN2 NULL,
        GOZ2025 nvarchar(8) COLLATE Latin1_General_100_BIN2 NULL,
        GOZ_NAME nvarchar(49) COLLATE Latin1_General_100_BIN2 NULL,
        Population2025 bigint NULL,
        AreaKm2_2025 decimal(21,17) NULL,
        KRS2025 nvarchar(8) COLLATE Latin1_General_100_BIN2 NOT NULL,

        CONSTRAINT PK_BbsrMunicipality_SourceCoordinate PRIMARY KEY CLUSTERED (SourceFileId, SourceWorksheetId, SourceRowNumber),
        CONSTRAINT UQ_BbsrMunicipality_SourceVersion_GEM UNIQUE (SourceFileId, GEM2025),
        CONSTRAINT UQ_BbsrMunicipality_SourceVersion_GEMRS UNIQUE (SourceFileId, GEM2025_RS),
        CONSTRAINT FK_BbsrMunicipality_SourceFile FOREIGN KEY (SourceFileId) REFERENCES ctl.SourceFiles (SourceFileId),
        CONSTRAINT FK_BbsrMunicipality_SourceWorksheet FOREIGN KEY (SourceFileId, SourceWorksheetId) REFERENCES ctl.SourceWorksheets (SourceFileId, SourceWorksheetId),
        CONSTRAINT FK_BbsrMunicipality_District FOREIGN KEY (SourceFileId, KRS2025) REFERENCES dbo.BbsrDistrict (SourceFileId, KRS2025)
    );

    CREATE TABLE dbo.BbsrDistrictRegionMembership
    (
        SourceFileId bigint NOT NULL,
        SourceWorksheetId bigint NOT NULL,
        SourceIdentifier nvarchar(512) COLLATE Latin1_General_100_BIN2 NOT NULL,
        SourceRowNumber int NOT NULL,
        SourceRowKind varchar(20) NOT NULL CONSTRAINT CK_BbsrDistrictRegionMembership_RowKind CHECK (SourceRowKind = 'Data'),
        SourceColumnCount smallint NOT NULL CONSTRAINT CK_BbsrDistrictRegionMembership_ColumnCount CHECK (SourceColumnCount = 4),
        SourceColumnPresenceMask varbinary(19) NOT NULL,
        SourceRowSha256 varbinary(32) NOT NULL CONSTRAINT CK_BbsrDistrictRegionMembership_RowSha256 CHECK (DATALENGTH(SourceRowSha256) = 32),
        ReferenceYear smallint NOT NULL CONSTRAINT CK_BbsrDistrictRegionMembership_ReferenceYear CHECK (ReferenceYear = 2025),
        ReferenceDate date NULL,

        KRS2025 nvarchar(8) COLLATE Latin1_General_100_BIN2 NOT NULL,
        KRS_NAME nvarchar(44) COLLATE Latin1_General_100_BIN2 NOT NULL,
        RegionType varchar(20) NOT NULL CONSTRAINT CK_BbsrDistrictRegionMembership_RegionType CHECK (RegionType IN ('Metropolregion','Grenzregion')),
        RegionSourceField varchar(7) NOT NULL CONSTRAINT CK_BbsrDistrictRegionMembership_RegionSourceField CHECK (RegionSourceField IN ('KMR2025','KGN2024')),
        RegionCode nvarchar(3) COLLATE Latin1_General_100_BIN2 NOT NULL,
        RegionName nvarchar(56) COLLATE Latin1_General_100_BIN2 NOT NULL,
        MembershipStatus varchar(20) NOT NULL CONSTRAINT CK_BbsrDistrictRegionMembership_Status CHECK (MembershipStatus IN ('MEMBER','NO_REGION')),

        CONSTRAINT PK_BbsrDistrictRegionMembership_SourceCoordinate PRIMARY KEY CLUSTERED (SourceFileId, SourceWorksheetId, SourceRowNumber),
        CONSTRAINT FK_BbsrDistrictRegionMembership_SourceFile FOREIGN KEY (SourceFileId) REFERENCES ctl.SourceFiles (SourceFileId),
        CONSTRAINT FK_BbsrDistrictRegionMembership_SourceWorksheet FOREIGN KEY (SourceFileId, SourceWorksheetId) REFERENCES ctl.SourceWorksheets (SourceFileId, SourceWorksheetId),
        CONSTRAINT FK_BbsrDistrictRegionMembership_District FOREIGN KEY (SourceFileId, KRS2025) REFERENCES dbo.BbsrDistrict (SourceFileId, KRS2025)
    );

    CREATE INDEX IX_BbsrMunicipality_SourceVersion_KRS
        ON dbo.BbsrMunicipality (SourceFileId, KRS2025);
    CREATE INDEX IX_BbsrMunicipality_SourceVersion_GEMRS
        ON dbo.BbsrMunicipality (SourceFileId, GEM2025_RS);
    CREATE INDEX IX_BbsrDistrictRegionMembership_SourceVersion_Region
        ON dbo.BbsrDistrictRegionMembership (SourceFileId, RegionType, MembershipStatus, KRS2025);

    /* Canonical district source: Kreisreferenz. Bez_KRS is selected from the
       first Gemeindereferenz Data row per district only after the source-wide
       binary consistency gate above. */
    ;WITH BezKrsSource AS
    (
        SELECT r.SourceFileId, r.SourceWorksheetId, r.SourceIdentifier,
               r.SourceRowNumber, r.SourceRowSha256, r.col_bx AS KRS2025,
               r.col_bz AS Bez_KRS,
               ROW_NUMBER() OVER
               (
                   PARTITION BY CONVERT(varbinary(8000), r.col_bx)
                   ORDER BY r.SourceRowNumber
               ) AS SourceOrdinal
        FROM raw.BbsrRows AS r
        WHERE r.SourceFileId = @ExpectedSourceFileId
          AND r.SourceWorksheetId = 64
          AND r.SourceRowKind = 'Data'
    )
    INSERT dbo.BbsrDistrict
    (
        SourceFileId, SourceWorksheetId, SourceIdentifier, SourceRowNumber,
        SourceRowKind, SourceColumnCount, SourceColumnPresenceMask, SourceRowSha256,
        ReferenceYear, ReferenceDate,
        KRS2025, KRS_NAME, bev25, fl25, AAB2025, AAB_NAME, KAM2025, KAM_NAME,
        KBN2025, KBN_NAME, KBK2025, KBK_NAME, BND2025, BND_NAME, BLD2025,
        BLD_NAME, GR22025, GR2_NAME, GRW2025, GRW_NAME, SLK2025, SLK_NAME,
        KKR2025, KKR_NAME, BLG2025, BLG_NAME, N2D2025, N2D_NAME, N3D2025,
        N3D_NAME, KRO2025, KRO_NAME, RLK2025, RLK_NAME, RBZ2025, RBZ_NAME,
        KTL2025, KTL_NAME, KTD2025, KTD_NAME, KTK2025, KTK_NAME, KTO2025,
        KTO_NAME, KTU2025, KTU_NAME, RTL2025, RTL_NAME, RTO2025, RTO_NAME,
        RTU2025, RTU_NAME, SAM2025, SAM_NAME, SLT2025, SLT_NAME, KSL2025,
        KSL_NAME, KSO2025, KSO_NAME, KSU2025, KSU_NAME, TH32025, TH3_NAME,
        TH52025, TH5_NAME, AAV2025, AAV_NAME, AWS2025, AWS_NAME, KWS2025,
        KWS_NAME, KWB2025, KWB_NAME, KWO2025, KWO_NAME, Bez_KRS,
        Population2025, AreaKm2_2025,
        BezKrsSourceWorksheetId, BezKrsSourceColumn, BezKrsSourceIdentifier,
        BezKrsSourceRowNumber, BezKrsSourceRowSha256
    )
    SELECT r.SourceFileId, r.SourceWorksheetId, r.SourceIdentifier, r.SourceRowNumber,
           r.SourceRowKind, r.SourceColumnCount, r.SourceColumnPresenceMask, r.SourceRowSha256,
           CONVERT(smallint, 2025), sw.ReferenceDate,
           r.col_a, r.col_b, r.col_c, r.col_d, r.col_e, r.col_f, r.col_g, r.col_h,
           r.col_i, r.col_j, r.col_k, r.col_l, r.col_m, r.col_n, r.col_o,
           r.col_p, r.col_q, r.col_r, r.col_s, r.col_t, r.col_u, r.col_v,
           r.col_w, r.col_x, r.col_y, r.col_z, r.col_aa, r.col_ab, r.col_ac,
           r.col_ad, r.col_ae, r.col_af, r.col_ag, r.col_ah, r.col_ai, r.col_aj,
           r.col_ak, r.col_al, r.col_am, r.col_an, r.col_ao, r.col_ap, r.col_aq,
           r.col_ar, r.col_as, r.col_at, r.col_au, r.col_av, r.col_aw, r.col_ax,
           r.col_ay, r.col_az, r.col_ba, r.col_bb, r.col_bc, r.col_bd, r.col_be,
           r.col_bf, r.col_bg, r.col_bh, r.col_bi, r.col_bj, r.col_bk, r.col_bl,
           r.col_bm, r.col_bn, r.col_bo, r.col_bp, r.col_bq, r.col_br, r.col_bs,
           r.col_bt, r.col_bu, r.col_bv, r.col_bw, r.col_bx,
           b.Bez_KRS,
           TRY_CONVERT(bigint, NULLIF(r.col_c, N'')),
           TRY_CONVERT(decimal(21,17), NULLIF(r.col_d, N'')),
           b.SourceWorksheetId, N'col_bz', b.SourceIdentifier,
           b.SourceRowNumber, b.SourceRowSha256
    FROM raw.BbsrRows AS r
    INNER JOIN ctl.SourceWorksheets AS sw
      ON sw.SourceFileId = r.SourceFileId
     AND sw.SourceWorksheetId = r.SourceWorksheetId
    INNER JOIN BezKrsSource AS b
      ON b.SourceFileId = r.SourceFileId
     AND b.SourceOrdinal = 1
     AND CONVERT(varbinary(8000), b.KRS2025) = CONVERT(varbinary(8000), r.col_a)
    WHERE r.SourceFileId = @ExpectedSourceFileId
      AND r.SourceWorksheetId = 65
      AND r.SourceRowKind = 'Data';

    INSERT dbo.BbsrMunicipality
    (
        SourceFileId, SourceWorksheetId, SourceIdentifier, SourceRowNumber,
        SourceRowKind, SourceColumnCount, SourceColumnPresenceMask, SourceRowSha256,
        ReferenceYear, ReferenceDate,
        GEM2025, GEM2025_RS, GEM_NAME, Bez_GEM, bev25, fl25,
        PLZ_Verwaltungssitz, PLZ_multi, BWK, BWK_multi, VWG2025, VWG_NAME,
        Bez_VWG, AAG2025, AAG_NAME, GMB2025, GMB_NAME, DUG2025, DUG_NAME,
        DUV2025, DUV_NAME, FUC2025, FUC_NAME, FUA2025, FUA_NAME, GEB2025,
        GEB_NAME, GGR2025, GGR_NAME, GIB2025, GIB_NAME, RBG2025, RBG_NAME,
        RBV2025, RBV_NAME, RLG2025, RLG_NAME, RLV2025, RLV_NAME, RS52025,
        RS5_NAME, RSS2025, RSS_NAME, RS22025, RS2_NAME, RS72025, RS7_NAME,
        GSR2025, GSR_NAME, GTL2025, GTL_NAME, GTD2025, GTD_NAME, GTO2025,
        GTO_NAME, GTU2025, GTU_NAME, GVR2025, GVR_NAME, GWS2025, GWS_NAME,
        GZ22025, GZ2_NAME, GZZ2025, GZZ_NAME, GZO2025, GZO_NAME, GGZ2025,
        GGZ_NAME, GKF2025, GKF_NAME, GMZ2025, GMZ_NAME, GOZ2025, GOZ_NAME,
        Population2025, AreaKm2_2025, KRS2025
    )
    SELECT r.SourceFileId, r.SourceWorksheetId, r.SourceIdentifier, r.SourceRowNumber,
           r.SourceRowKind, r.SourceColumnCount, r.SourceColumnPresenceMask, r.SourceRowSha256,
           CONVERT(smallint, 2025), sw.ReferenceDate,
           r.col_a, r.col_b, r.col_c, r.col_d, r.col_e, r.col_f,
           r.col_g, r.col_h, r.col_i, r.col_j, r.col_k, r.col_l,
           r.col_m, r.col_n, r.col_o, r.col_p, r.col_q, r.col_r, r.col_s,
           r.col_t, r.col_u, r.col_v, r.col_w, r.col_x, r.col_y, r.col_z,
           r.col_aa, r.col_ab, r.col_ac, r.col_ad, r.col_ae, r.col_af,
           r.col_ag, r.col_ah, r.col_ai, r.col_aj, r.col_ak, r.col_al,
           r.col_am, r.col_an, r.col_ao, r.col_ap, r.col_aq, r.col_ar,
           r.col_as, r.col_at, r.col_au, r.col_av, r.col_aw, r.col_ax,
           r.col_ay, r.col_az, r.col_ba, r.col_bb, r.col_bc, r.col_bd,
           r.col_be, r.col_bf, r.col_bg, r.col_bh, r.col_bi, r.col_bj,
           r.col_bk, r.col_bl, r.col_bm, r.col_bn, r.col_bo, r.col_bp,
           r.col_bq, r.col_br, r.col_bs, r.col_bt, r.col_bu, r.col_bv,
           r.col_bw,
           TRY_CONVERT(bigint, NULLIF(r.col_e, N'')),
           TRY_CONVERT(decimal(21,17), NULLIF(r.col_f, N'')),
           r.col_bx
    FROM raw.BbsrRows AS r
    INNER JOIN ctl.SourceWorksheets AS sw
      ON sw.SourceFileId = r.SourceFileId
     AND sw.SourceWorksheetId = r.SourceWorksheetId
    WHERE r.SourceFileId = @ExpectedSourceFileId
      AND r.SourceWorksheetId = 64
      AND r.SourceRowKind = 'Data';

    INSERT dbo.BbsrDistrictRegionMembership
    (
        SourceFileId, SourceWorksheetId, SourceIdentifier, SourceRowNumber,
        SourceRowKind, SourceColumnCount, SourceColumnPresenceMask, SourceRowSha256,
        ReferenceYear, ReferenceDate, KRS2025, KRS_NAME, RegionType,
        RegionSourceField, RegionCode, RegionName, MembershipStatus
    )
    SELECT r.SourceFileId, r.SourceWorksheetId, r.SourceIdentifier, r.SourceRowNumber,
           r.SourceRowKind, r.SourceColumnCount, r.SourceColumnPresenceMask, r.SourceRowSha256,
           CONVERT(smallint, 2025), sw.ReferenceDate,
           r.col_a, r.col_b,
           CASE WHEN r.SourceWorksheetId = 66 THEN 'Metropolregion' ELSE 'Grenzregion' END,
           CASE WHEN r.SourceWorksheetId = 66 THEN 'KMR2025' ELSE 'KGN2024' END,
           r.col_c, r.col_d,
           CASE WHEN d.IsNoRegion = 1 THEN 'NO_REGION' ELSE 'MEMBER' END
    FROM raw.BbsrRows AS r
    INNER JOIN ctl.SourceWorksheets AS sw
      ON sw.SourceFileId = r.SourceFileId
     AND sw.SourceWorksheetId = r.SourceWorksheetId
    INNER JOIN @RegionDomain AS d
      ON d.WorksheetId = r.SourceWorksheetId
     AND CONVERT(varbinary(8000), d.RegionCode) = CONVERT(varbinary(8000), r.col_c)
     AND CONVERT(varbinary(8000), d.RegionName) = CONVERT(varbinary(8000), r.col_d)
    WHERE r.SourceFileId = @ExpectedSourceFileId
      AND r.SourceWorksheetId IN (66,67)
      AND r.SourceRowKind = 'Data';

    IF (SELECT COUNT_BIG(*) FROM dbo.BbsrMunicipality) <> 10949
       OR (SELECT COUNT_BIG(*) FROM dbo.BbsrDistrict) <> 400
       OR (SELECT COUNT_BIG(*) FROM dbo.BbsrDistrictRegionMembership) <> 856
        THROW 51111, N'BBSR target row counts failed before commit.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM dbo.BbsrMunicipality AS m
        LEFT JOIN dbo.BbsrDistrict AS d
          ON d.SourceFileId = m.SourceFileId AND d.KRS2025 = m.KRS2025
        WHERE d.SourceFileId IS NULL
    )
        THROW 51112, N'Municipality-to-district relationship failed before commit.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM dbo.BbsrDistrictRegionMembership AS x
        LEFT JOIN dbo.BbsrDistrict AS d
          ON d.SourceFileId = x.SourceFileId AND d.KRS2025 = x.KRS2025
        WHERE d.SourceFileId IS NULL
    )
        THROW 51113, N'Regional membership district relationship failed before commit.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM dbo.BbsrDistrict AS d
        WHERE d.Population2025 IS NULL OR d.AreaKm2_2025 IS NULL
           OR d.Population2025 <> TRY_CONVERT(bigint, d.bev25)
           OR CONVERT(decimal(38,17), d.AreaKm2_2025) <> TRY_CONVERT(decimal(38,17), d.fl25)
    )
        THROW 51114, N'District numeric sidecar round-trip failed before commit.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM dbo.BbsrMunicipality AS m
        WHERE m.Population2025 IS NULL OR m.AreaKm2_2025 IS NULL
           OR m.Population2025 <> TRY_CONVERT(bigint, m.bev25)
           OR CONVERT(decimal(38,17), m.AreaKm2_2025) <> TRY_CONVERT(decimal(38,17), m.fl25)
    )
        THROW 51115, N'Municipality numeric sidecar round-trip failed before commit.', 1;

    SELECT N'BBSR_TYPED_DEPLOYMENT_PRECOMMIT' AS CheckId,
           (SELECT COUNT_BIG(*) FROM dbo.BbsrMunicipality) AS MunicipalityRows,
           (SELECT COUNT_BIG(*) FROM dbo.BbsrDistrict) AS DistrictRows,
           (SELECT COUNT_BIG(*) FROM dbo.BbsrDistrictRegionMembership) AS MembershipRows,
           N'PASS' AS Status;

    COMMIT TRANSACTION;

    SELECT N'BBSR_TYPED_DEPLOYMENT' AS CheckId,
           N'COMMITTED' AS TransactionStatus,
           N'dbo.BbsrMunicipality' AS MunicipalityTable,
           N'dbo.BbsrDistrict' AS DistrictTable,
           N'dbo.BbsrDistrictRegionMembership' AS MembershipTable;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    SELECT N'BBSR_TYPED_DEPLOYMENT' AS CheckId,
           N'ROLLEDBACK' AS TransactionStatus,
           ERROR_NUMBER() AS ErrorNumber,
           ERROR_MESSAGE() AS ErrorMessage;
    THROW;
END CATCH;
