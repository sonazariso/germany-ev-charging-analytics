/*
    BBSR Stage 06: exact source round-trip, complete source mapping, numeric
    preservation, source lineage, derived classifications, and aggregation.

    READ-ONLY post-deployment acceptance validation. Text equality is
    fail-closed and requires exact NULL equivalence, identical DATALENGTH,
    and identical complete VARBINARY(MAX) content. No TRIM, LOWER, ROUND,
    tolerance, FLOAT, or REAL is used. Temporary validation structures are
    allowed; no persistent object or data is changed.
*/

USE [GermanyEVCharging];
:ON ERROR EXIT
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ExpectedSourceFileId bigint = 5;
DECLARE @ExpectedSha256 varbinary(32) = CONVERT(varbinary(32),
    '083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525', 2);
DECLARE @FailureCount bigint = 0;

IF OBJECT_ID(N'dbo.BbsrMunicipality', N'U') IS NULL
   OR OBJECT_ID(N'dbo.BbsrDistrict', N'U') IS NULL
   OR OBJECT_ID(N'dbo.BbsrDistrictRegionMembership', N'U') IS NULL
    THROW 51300, N'All three BBSR typed tables are required for Stage 06.', 1;

SELECT N'STAGE06_SOURCE_IDENTITY' AS CheckId,
       COUNT_BIG(*) AS MatchingSourceRows,
       MIN(SourceFileId) AS SelectedSourceFileId,
       CASE WHEN COUNT_BIG(*) = 1 AND MIN(SourceFileId) = @ExpectedSourceFileId
            THEN N'PASS' ELSE N'FAIL' END AS Status
FROM ctl.SourceFiles
WHERE SourceFileId = @ExpectedSourceFileId
  AND SourceSystemCode = 'BBSR'
  AND SourceFileName = N'raumgliederungen-referenzen-2025.xlsx'
  AND SourceFileSha256 = @ExpectedSha256;

SELECT @FailureCount += CASE WHEN EXISTS
(
    SELECT 1 FROM ctl.SourceFiles
    WHERE SourceFileId=@ExpectedSourceFileId
      AND SourceSystemCode='BBSR'
      AND SourceFileName=N'raumgliederungen-referenzen-2025.xlsx'
      AND SourceFileSha256=@ExpectedSha256
) THEN 0 ELSE 1 END;

/* Every typed row must resolve to a Data RAW coordinate and preserve the full
   coordinate envelope, including the original RAW ReferenceDate. */
DECLARE @LineageSummary TABLE
(
    EntityName sysname NOT NULL,
    TypedRows bigint NOT NULL,
    MissingRaw bigint NOT NULL,
    NonDataRaw bigint NOT NULL,
    VersionMismatches bigint NOT NULL,
    WorksheetMismatches bigint NOT NULL,
    IdentifierMismatches bigint NOT NULL,
    RowNumberMismatches bigint NOT NULL,
    HashMismatches bigint NOT NULL,
    ShapeMismatches bigint NOT NULL,
    ReferenceDateMismatches bigint NOT NULL
);

;WITH Typed AS
(
    SELECT N'BbsrMunicipality' AS EntityName, t.SourceFileId, t.SourceWorksheetId,
           t.SourceIdentifier, t.SourceRowNumber, t.SourceRowKind,
           t.SourceColumnCount, t.SourceColumnPresenceMask, t.SourceRowSha256,
           t.ReferenceDate, CONVERT(bigint,64) AS ExpectedWorksheetId,
           N'Gemeindereferenz (inkl. Kreise)' AS ExpectedWorksheetName,
           CONVERT(smallint,150) AS ExpectedWidth
    FROM dbo.BbsrMunicipality AS t
    UNION ALL
    SELECT N'BbsrDistrict', t.SourceFileId, t.SourceWorksheetId,
           t.SourceIdentifier, t.SourceRowNumber, t.SourceRowKind,
           t.SourceColumnCount, t.SourceColumnPresenceMask, t.SourceRowSha256,
           t.ReferenceDate, CONVERT(bigint,65), N'Kreisreferenz', CONVERT(smallint,76)
    FROM dbo.BbsrDistrict AS t
    UNION ALL
    SELECT N'BbsrDistrictRegionMembership', t.SourceFileId, t.SourceWorksheetId,
           t.SourceIdentifier, t.SourceRowNumber, t.SourceRowKind,
           t.SourceColumnCount, t.SourceColumnPresenceMask, t.SourceRowSha256,
           t.ReferenceDate, NULL, NULL, CONVERT(smallint,4)
    FROM dbo.BbsrDistrictRegionMembership AS t
)
INSERT @LineageSummary
SELECT t.EntityName, COUNT_BIG(*),
       COALESCE(SUM(CASE WHEN r.BbsrRowId IS NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END),0),
       COALESCE(SUM(CASE WHEN r.BbsrRowId IS NULL OR r.SourceRowKind <> 'Data' THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END),0),
       COALESCE(SUM(CASE WHEN t.SourceFileId <> @ExpectedSourceFileId
                              OR sf.SourceFileId IS NULL OR sf.SourceSystemCode <> 'BBSR'
                              OR sf.SourceFileName <> N'raumgliederungen-referenzen-2025.xlsx'
                              OR sf.SourceFileSha256 <> @ExpectedSha256
                              OR r.SourceFileId IS NULL OR r.SourceFileId <> t.SourceFileId
                         THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END),0),
       COALESCE(SUM(CASE WHEN r.BbsrRowId IS NULL
                              OR (t.ExpectedWorksheetId IS NOT NULL AND t.SourceWorksheetId <> t.ExpectedWorksheetId)
                              OR (t.ExpectedWorksheetId IS NULL AND t.SourceWorksheetId NOT IN (66,67))
                              OR r.SourceWorksheetId <> t.SourceWorksheetId
                              OR r.WorksheetName COLLATE Latin1_General_100_BIN2 <>
                                 CASE WHEN t.EntityName=N'BbsrMunicipality' THEN N'Gemeindereferenz (inkl. Kreise)'
                                      WHEN t.EntityName=N'BbsrDistrict' THEN N'Kreisreferenz'
                                      WHEN t.SourceWorksheetId=66 THEN N'Metropolregionen'
                                      WHEN t.SourceWorksheetId=67 THEN N'Grenzregionen'
                                      ELSE N'' END COLLATE Latin1_General_100_BIN2
                              OR sw.SourceWorksheetId IS NULL
                              OR sw.WorksheetName COLLATE Latin1_General_100_BIN2 <>
                                 CASE WHEN t.EntityName=N'BbsrMunicipality' THEN N'Gemeindereferenz (inkl. Kreise)'
                                      WHEN t.EntityName=N'BbsrDistrict' THEN N'Kreisreferenz'
                                      WHEN t.SourceWorksheetId=66 THEN N'Metropolregionen'
                                      WHEN t.SourceWorksheetId=67 THEN N'Grenzregionen'
                                      ELSE N'' END COLLATE Latin1_General_100_BIN2
                         THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END),0),
       COALESCE(SUM(CASE WHEN r.BbsrRowId IS NULL OR r.SourceIdentifier IS NULL
                              OR DATALENGTH(r.SourceIdentifier) <> DATALENGTH(t.SourceIdentifier)
                              OR CONVERT(varbinary(max),r.SourceIdentifier) <> CONVERT(varbinary(max),t.SourceIdentifier)
                         THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END),0),
       COALESCE(SUM(CASE WHEN r.BbsrRowId IS NULL OR r.SourceRowNumber <> t.SourceRowNumber
                         THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END),0),
       COALESCE(SUM(CASE WHEN r.BbsrRowId IS NULL OR r.SourceRowSha256 IS NULL
                              OR DATALENGTH(r.SourceRowSha256) <> DATALENGTH(t.SourceRowSha256)
                              OR CONVERT(varbinary(max),r.SourceRowSha256) <> CONVERT(varbinary(max),t.SourceRowSha256)
                         THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END),0),
       COALESCE(SUM(CASE WHEN r.BbsrRowId IS NULL OR r.SourceColumnCount <> t.SourceColumnCount
                              OR r.SourceColumnCount <> t.ExpectedWidth
                              OR r.SourceColumnPresenceMask IS NULL
                              OR DATALENGTH(r.SourceColumnPresenceMask) <> DATALENGTH(t.SourceColumnPresenceMask)
                              OR CONVERT(varbinary(max),r.SourceColumnPresenceMask) <> CONVERT(varbinary(max),t.SourceColumnPresenceMask)
                         THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END),0),
        COALESCE(SUM(CASE WHEN r.BbsrRowId IS NULL
                               OR (r.ReferenceDate IS NULL AND t.ReferenceDate IS NOT NULL)
                               OR (r.ReferenceDate IS NOT NULL AND t.ReferenceDate IS NULL)
                               OR (r.ReferenceDate IS NOT NULL AND t.ReferenceDate IS NOT NULL AND r.ReferenceDate <> t.ReferenceDate)
                         THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END),0)
FROM Typed AS t
LEFT JOIN raw.BbsrRows AS r
  ON r.SourceFileId=t.SourceFileId AND r.SourceWorksheetId=t.SourceWorksheetId AND r.SourceRowNumber=t.SourceRowNumber
LEFT JOIN ctl.SourceFiles AS sf ON sf.SourceFileId=t.SourceFileId
LEFT JOIN ctl.SourceWorksheets AS sw ON sw.SourceFileId=t.SourceFileId AND sw.SourceWorksheetId=t.SourceWorksheetId
GROUP BY t.EntityName;

SELECT EntityName,TypedRows,MissingRaw,NonDataRaw,VersionMismatches,WorksheetMismatches,
       IdentifierMismatches,RowNumberMismatches,HashMismatches,ShapeMismatches,
       ReferenceDateMismatches,
       CASE WHEN MissingRaw=0 AND NonDataRaw=0 AND VersionMismatches=0
                  AND WorksheetMismatches=0 AND IdentifierMismatches=0
                  AND RowNumberMismatches=0 AND HashMismatches=0
                  AND ShapeMismatches=0 AND ReferenceDateMismatches=0
            THEN N'PASS' ELSE N'FAIL' END AS Status
FROM @LineageSummary;

SELECT @FailureCount += MissingRaw + NonDataRaw + VersionMismatches
                       + WorksheetMismatches + IdentifierMismatches
                       + RowNumberMismatches + HashMismatches + ShapeMismatches
                       + ReferenceDateMismatches
FROM @LineageSummary;

/* Check every original canonical source coordinate in the four data
   worksheets, plus the absence of typed coordinates outside those slices. */
DECLARE @CoordinateCoverage TABLE
(
    EntityName sysname NOT NULL,
    RawRows bigint NOT NULL,
    TypedRows bigint NOT NULL,
    MissingTypedRows bigint NOT NULL,
    ExtraTypedRows bigint NOT NULL
);

INSERT @CoordinateCoverage
SELECT N'BbsrMunicipality',
       (SELECT COUNT_BIG(*) FROM raw.BbsrRows WHERE SourceFileId=@ExpectedSourceFileId AND SourceWorksheetId=64 AND SourceRowKind='Data'),
       (SELECT COUNT_BIG(*) FROM dbo.BbsrMunicipality WHERE SourceFileId=@ExpectedSourceFileId),
       (SELECT COUNT_BIG(*) FROM raw.BbsrRows AS r LEFT JOIN dbo.BbsrMunicipality AS t ON t.SourceFileId=r.SourceFileId AND t.SourceWorksheetId=r.SourceWorksheetId AND t.SourceRowNumber=r.SourceRowNumber WHERE r.SourceFileId=@ExpectedSourceFileId AND r.SourceWorksheetId=64 AND r.SourceRowKind='Data' AND t.SourceFileId IS NULL),
       (SELECT COUNT_BIG(*) FROM dbo.BbsrMunicipality AS t LEFT JOIN raw.BbsrRows AS r ON r.SourceFileId=t.SourceFileId AND r.SourceWorksheetId=t.SourceWorksheetId AND r.SourceRowNumber=t.SourceRowNumber WHERE t.SourceFileId=@ExpectedSourceFileId AND (r.BbsrRowId IS NULL OR r.SourceRowKind<>'Data'))
UNION ALL
SELECT N'BbsrDistrict',
       (SELECT COUNT_BIG(*) FROM raw.BbsrRows WHERE SourceFileId=@ExpectedSourceFileId AND SourceWorksheetId=65 AND SourceRowKind='Data'),
       (SELECT COUNT_BIG(*) FROM dbo.BbsrDistrict WHERE SourceFileId=@ExpectedSourceFileId),
       (SELECT COUNT_BIG(*) FROM raw.BbsrRows AS r LEFT JOIN dbo.BbsrDistrict AS t ON t.SourceFileId=r.SourceFileId AND t.SourceWorksheetId=r.SourceWorksheetId AND t.SourceRowNumber=r.SourceRowNumber WHERE r.SourceFileId=@ExpectedSourceFileId AND r.SourceWorksheetId=65 AND r.SourceRowKind='Data' AND t.SourceFileId IS NULL),
       (SELECT COUNT_BIG(*) FROM dbo.BbsrDistrict AS t LEFT JOIN raw.BbsrRows AS r ON r.SourceFileId=t.SourceFileId AND r.SourceWorksheetId=t.SourceWorksheetId AND r.SourceRowNumber=t.SourceRowNumber WHERE t.SourceFileId=@ExpectedSourceFileId AND (r.BbsrRowId IS NULL OR r.SourceRowKind<>'Data'))
UNION ALL
SELECT N'BbsrDistrictRegionMembership',
       (SELECT COUNT_BIG(*) FROM raw.BbsrRows WHERE SourceFileId=@ExpectedSourceFileId AND SourceWorksheetId IN (66,67) AND SourceRowKind='Data'),
       (SELECT COUNT_BIG(*) FROM dbo.BbsrDistrictRegionMembership WHERE SourceFileId=@ExpectedSourceFileId),
       (SELECT COUNT_BIG(*) FROM raw.BbsrRows AS r LEFT JOIN dbo.BbsrDistrictRegionMembership AS t ON t.SourceFileId=r.SourceFileId AND t.SourceWorksheetId=r.SourceWorksheetId AND t.SourceRowNumber=r.SourceRowNumber WHERE r.SourceFileId=@ExpectedSourceFileId AND r.SourceWorksheetId IN (66,67) AND r.SourceRowKind='Data' AND t.SourceFileId IS NULL),
       (SELECT COUNT_BIG(*) FROM dbo.BbsrDistrictRegionMembership AS t LEFT JOIN raw.BbsrRows AS r ON r.SourceFileId=t.SourceFileId AND r.SourceWorksheetId=t.SourceWorksheetId AND r.SourceRowNumber=t.SourceRowNumber WHERE t.SourceFileId=@ExpectedSourceFileId AND (r.BbsrRowId IS NULL OR r.SourceRowKind<>'Data'));

SELECT EntityName,RawRows,TypedRows,MissingTypedRows,ExtraTypedRows,
       CASE WHEN MissingTypedRows=0 AND ExtraTypedRows=0 AND RawRows=TypedRows THEN N'PASS' ELSE N'FAIL' END AS Status
FROM @CoordinateCoverage;

SELECT @FailureCount += MissingTypedRows + ExtraTypedRows
FROM @CoordinateCoverage;

/* Build the expected canonical field map from the deployed schema boundaries.
   This proves the 76/76/4 target-field counts while the RAW column ordinal is
   generated independently as an Excel-style worksheet-local position. */
DECLARE @TextMap TABLE
(
    EntityName nvarchar(40) NOT NULL,
    TargetTable sysname NOT NULL,
    TargetColumn sysname NOT NULL,
    RawColumn sysname NOT NULL
);

;WITH Fields AS
(
    SELECT N'Municipality' AS EntityName, N'BbsrMunicipality' AS TargetTable,
           c.name AS TargetColumn, c.column_id
    FROM sys.columns AS c
    WHERE c.object_id=OBJECT_ID(N'dbo.BbsrMunicipality',N'U')
      AND c.system_type_id=231
      AND c.column_id BETWEEN COLUMNPROPERTY(OBJECT_ID(N'dbo.BbsrMunicipality',N'U'),N'GEM2025','ColumnId')
                          AND COLUMNPROPERTY(OBJECT_ID(N'dbo.BbsrMunicipality',N'U'),N'GOZ_NAME','ColumnId')
    UNION ALL
    SELECT N'Municipality',N'BbsrMunicipality',c.name,c.column_id
    FROM sys.columns AS c
    WHERE c.object_id=OBJECT_ID(N'dbo.BbsrMunicipality',N'U') AND c.name=N'KRS2025'
    UNION ALL
    SELECT N'District',N'BbsrDistrict',c.name,c.column_id
    FROM sys.columns AS c
    WHERE c.object_id=OBJECT_ID(N'dbo.BbsrDistrict',N'U')
      AND c.system_type_id=231
      AND c.column_id BETWEEN COLUMNPROPERTY(OBJECT_ID(N'dbo.BbsrDistrict',N'U'),N'KRS2025','ColumnId')
                          AND COLUMNPROPERTY(OBJECT_ID(N'dbo.BbsrDistrict',N'U'),N'KWO_NAME','ColumnId')
    UNION ALL
    SELECT N'Membership',N'BbsrDistrictRegionMembership',c.name,c.column_id
    FROM sys.columns AS c
    WHERE c.object_id=OBJECT_ID(N'dbo.BbsrDistrictRegionMembership',N'U')
      AND c.system_type_id=231
      AND c.column_id BETWEEN COLUMNPROPERTY(OBJECT_ID(N'dbo.BbsrDistrictRegionMembership',N'U'),N'KRS2025','ColumnId')
                          AND COLUMNPROPERTY(OBJECT_ID(N'dbo.BbsrDistrictRegionMembership',N'U'),N'RegionName','ColumnId')
), Numbered AS
(
    SELECT EntityName,TargetTable,TargetColumn,
           ROW_NUMBER() OVER (PARTITION BY TargetTable ORDER BY column_id) AS SourceOrdinal
    FROM Fields
)
INSERT @TextMap(EntityName,TargetTable,TargetColumn,RawColumn)
SELECT EntityName,TargetTable,TargetColumn,
       CASE WHEN SourceOrdinal <= 26
            THEN N'col_' + CONVERT(nvarchar(1),CHAR(96 + CONVERT(int,SourceOrdinal)))
            ELSE N'col_' + CONVERT(nvarchar(1),CHAR(96 + CONVERT(int,(SourceOrdinal-1)/26)))
                      + CONVERT(nvarchar(1),CHAR(97 + CONVERT(int,(SourceOrdinal-1)%26)))
       END
FROM Numbered;

DECLARE @RawColumnCatalog TABLE
(
    RawColumn sysname NOT NULL PRIMARY KEY,
    RawOrdinal int NOT NULL
);

INSERT @RawColumnCatalog
SELECT c.name,
       CASE LEN(SUBSTRING(c.name,5,20))
            WHEN 1 THEN UNICODE(SUBSTRING(c.name,5,1))-96
            WHEN 2 THEN (UNICODE(SUBSTRING(c.name,5,1))-96)*26 + UNICODE(SUBSTRING(c.name,6,1))-96
            WHEN 3 THEN (UNICODE(SUBSTRING(c.name,5,1))-96)*676 + (UNICODE(SUBSTRING(c.name,6,1))-96)*26 + UNICODE(SUBSTRING(c.name,7,1))-96
       END
FROM sys.columns AS c
WHERE c.object_id=OBJECT_ID(N'raw.BbsrRows',N'U')
  AND c.name LIKE N'col[_]%';

DECLARE @ExpectedTextMap TABLE
(
    EntityName nvarchar(40) NOT NULL,
    TargetTable sysname NOT NULL,
    TargetColumn sysname NOT NULL,
    SourceWorksheetId bigint NOT NULL,
    RawColumn sysname NOT NULL,
    RawOrdinal int NULL
);

INSERT @ExpectedTextMap
SELECT m.EntityName,m.TargetTable,m.TargetColumn,CONVERT(bigint,64),m.RawColumn,c.RawOrdinal
FROM @TextMap AS m LEFT JOIN @RawColumnCatalog AS c ON c.RawColumn=m.RawColumn
WHERE m.EntityName=N'Municipality'
UNION ALL
SELECT m.EntityName,m.TargetTable,m.TargetColumn,CONVERT(bigint,65),m.RawColumn,c.RawOrdinal
FROM @TextMap AS m LEFT JOIN @RawColumnCatalog AS c ON c.RawColumn=m.RawColumn
WHERE m.EntityName=N'District'
UNION ALL
SELECT m.EntityName,m.TargetTable,m.TargetColumn,CONVERT(bigint,66),m.RawColumn,c.RawOrdinal
FROM @TextMap AS m LEFT JOIN @RawColumnCatalog AS c ON c.RawColumn=m.RawColumn
WHERE m.EntityName=N'Membership'
UNION ALL
SELECT m.EntityName,m.TargetTable,m.TargetColumn,CONVERT(bigint,67),m.RawColumn,c.RawOrdinal
FROM @TextMap AS m LEFT JOIN @RawColumnCatalog AS c ON c.RawColumn=m.RawColumn
WHERE m.EntityName=N'Membership';

INSERT @ExpectedTextMap VALUES (N'District',N'BbsrDistrict',N'Bez_KRS',64,N'col_bz',78);

DECLARE @ExpectedTargetMap TABLE
(
    EntityName nvarchar(40) NOT NULL,
    TargetTable sysname NOT NULL,
    TargetColumn sysname NOT NULL,
    PRIMARY KEY (TargetTable,TargetColumn)
);

INSERT @ExpectedTargetMap
SELECT EntityName,TargetTable,TargetColumn
FROM @ExpectedTextMap
GROUP BY EntityName,TargetTable,TargetColumn;

DECLARE @ExpectedSourcePositions TABLE
(
    SourceWorksheetId bigint NOT NULL,
    RawOrdinal int NOT NULL,
    PRIMARY KEY (SourceWorksheetId,RawOrdinal)
);

;WITH N AS
(
    SELECT 1 AS n
    UNION ALL SELECT n+1 FROM N WHERE n < 150
)
INSERT @ExpectedSourcePositions
SELECT 64,n FROM N
OPTION (MAXRECURSION 0);

;WITH N AS
(
    SELECT 1 AS n
    UNION ALL SELECT n+1 FROM N WHERE n < 76
)
INSERT @ExpectedSourcePositions
SELECT 65,n FROM N
OPTION (MAXRECURSION 0);

;WITH N AS
(
    SELECT 1 AS n
    UNION ALL SELECT n+1 FROM N WHERE n < 4
)
INSERT @ExpectedSourcePositions
SELECT 66,n FROM N UNION ALL SELECT 67,n FROM N
OPTION (MAXRECURSION 0);

;WITH N AS
(
    SELECT 1 AS n
    UNION ALL SELECT n+1 FROM N WHERE n < 16
)
INSERT @ExpectedSourcePositions
SELECT 63,n FROM N
OPTION (MAXRECURSION 0);

DECLARE @CanonicalMapCount bigint = (SELECT COUNT_BIG(*) FROM @TextMap);
DECLARE @MunicipalityMapCount bigint = (SELECT COUNT_BIG(*) FROM @TextMap WHERE EntityName=N'Municipality');
DECLARE @DistrictMapCount bigint = (SELECT COUNT_BIG(*) FROM @TextMap WHERE EntityName=N'District');
DECLARE @MembershipMapCount bigint = (SELECT COUNT_BIG(*) FROM @TextMap WHERE EntityName=N'Membership');
DECLARE @MaterializedTextFieldCount bigint = (SELECT COUNT_BIG(*) FROM @ExpectedTargetMap);
DECLARE @DuplicateTargetMappingGroups bigint =
(
    SELECT COUNT_BIG(*) FROM
    (
        SELECT TargetTable,TargetColumn FROM @TextMap
        GROUP BY TargetTable,TargetColumn HAVING COUNT_BIG(*) <> 1
    ) AS q
);
DECLARE @MissingTargetMappings bigint =
(
    SELECT COUNT_BIG(*)
    FROM @ExpectedTargetMap AS m
    LEFT JOIN sys.columns AS c
      ON c.object_id=OBJECT_ID(N'dbo.'+m.TargetTable,N'U')
     AND c.name=m.TargetColumn
    WHERE c.object_id IS NULL OR c.system_type_id <> 231
);
DECLARE @UnexpectedTargetMappings bigint =
(
    SELECT COUNT_BIG(*)
    FROM sys.columns AS c
    INNER JOIN sys.tables AS t ON t.object_id=c.object_id
    INNER JOIN sys.schemas AS s ON s.schema_id=t.schema_id AND s.name=N'dbo'
    WHERE t.name IN (N'BbsrMunicipality',N'BbsrDistrict',N'BbsrDistrictRegionMembership')
      AND c.system_type_id=231
      AND c.name NOT IN (N'SourceIdentifier',N'BezKrsSourceColumn',N'BezKrsSourceIdentifier')
      AND NOT EXISTS (SELECT 1 FROM @ExpectedTargetMap AS m WHERE m.TargetTable=t.name AND m.TargetColumn=c.name)
);
DECLARE @InvalidRawMappings bigint =
(
    SELECT COUNT_BIG(*)
    FROM @ExpectedTextMap AS m
    WHERE m.RawOrdinal IS NULL
       OR NOT EXISTS (SELECT 1 FROM @ExpectedSourcePositions AS p WHERE p.SourceWorksheetId=m.SourceWorksheetId AND p.RawOrdinal=m.RawOrdinal)
);
DECLARE @RawPositionCoverageFailures bigint =
(
    SELECT COUNT_BIG(*)
    FROM @ExpectedSourcePositions AS p
    WHERE NOT EXISTS (SELECT 1 FROM @RawColumnCatalog AS c WHERE c.RawOrdinal=p.RawOrdinal)
);
DECLARE @MappedSourceOccurrences bigint =
(
    SELECT COUNT_BIG(*)
    FROM @ExpectedTextMap AS m
    WHERE m.RawOrdinal IS NOT NULL
      AND EXISTS (SELECT 1 FROM @ExpectedSourcePositions AS p WHERE p.SourceWorksheetId=m.SourceWorksheetId AND p.RawOrdinal=m.RawOrdinal)
);
DECLARE @MappingBoundaryFailures bigint =
(
    SELECT CASE WHEN NOT EXISTS (SELECT 1 FROM @TextMap WHERE EntityName=N'Municipality' AND TargetColumn=N'GEM2025' AND RawColumn=N'col_a') THEN 1 ELSE 0 END
         + CASE WHEN NOT EXISTS (SELECT 1 FROM @TextMap WHERE EntityName=N'Municipality' AND TargetColumn=N'KRS2025' AND RawColumn=N'col_bx') THEN 1 ELSE 0 END
         + CASE WHEN NOT EXISTS (SELECT 1 FROM @TextMap WHERE EntityName=N'District' AND TargetColumn=N'KRS2025' AND RawColumn=N'col_a') THEN 1 ELSE 0 END
         + CASE WHEN NOT EXISTS (SELECT 1 FROM @TextMap WHERE EntityName=N'District' AND TargetColumn=N'KWO_NAME' AND RawColumn=N'col_bx') THEN 1 ELSE 0 END
         + CASE WHEN NOT EXISTS (SELECT 1 FROM @TextMap WHERE EntityName=N'Membership' AND TargetColumn=N'KRS2025' AND RawColumn=N'col_a') THEN 1 ELSE 0 END
         + CASE WHEN NOT EXISTS (SELECT 1 FROM @TextMap WHERE EntityName=N'Membership' AND TargetColumn=N'RegionName' AND RawColumn=N'col_d') THEN 1 ELSE 0 END
);
DECLARE @MappingFailureCount bigint =
       CASE WHEN @CanonicalMapCount<>156 OR @MunicipalityMapCount<>76 OR @DistrictMapCount<>76 OR @MembershipMapCount<>4 THEN 1 ELSE 0 END
       + CASE WHEN @MaterializedTextFieldCount<>157 THEN 1 ELSE 0 END
       + @DuplicateTargetMappingGroups + @MissingTargetMappings + @UnexpectedTargetMappings
       + @InvalidRawMappings + @RawPositionCoverageFailures + @MappingBoundaryFailures
       + CASE WHEN @MappedSourceOccurrences<>161 THEN 1 ELSE 0 END;

SELECT N'STAGE06_TEXT_MAP_COVERAGE' AS CheckId,
       @MunicipalityMapCount AS MunicipalityCanonicalFields,
       @DistrictMapCount AS DistrictCanonicalFields,
       @MembershipMapCount AS MembershipCanonicalFields,
       @CanonicalMapCount AS CanonicalMappings,
       @MaterializedTextFieldCount AS MaterializedTextColumns,
       CONVERT(bigint,1) AS AdditionalBezKrsMapping,
       CONVERT(bigint,250) AS OriginalSourcePositions,
       @MappedSourceOccurrences AS MappedSourceOccurrences,
       CONVERT(bigint,250)-@MappedSourceOccurrences AS RemainingRawOnlySourceOccurrences,
       @DuplicateTargetMappingGroups AS DuplicateTargetMappingGroups,
       @MissingTargetMappings AS MissingTargetMappings,
       @UnexpectedTargetMappings AS UnexpectedTargetMappings,
       @InvalidRawMappings AS InvalidRawMappings,
       @RawPositionCoverageFailures AS RawPositionCoverageFailures,
       @MappingBoundaryFailures AS MappingBoundaryFailures,
       CASE WHEN @MappingFailureCount=0 THEN N'PASS' ELSE N'FAIL' END AS Status;

SET @FailureCount += @MappingFailureCount;

/* Exact text round-trip evidence. Every field starts in the result, so a
   missing target mapping cannot silently reduce FieldsReviewed. */
CREATE TABLE #TextMismatches
(
    EntityName nvarchar(40) NOT NULL,
    TargetColumn sysname NOT NULL,
    MismatchRows bigint NOT NULL,
    PRIMARY KEY (EntityName,TargetColumn)
);

CREATE TABLE #TextMismatchDetails
(
    EntityName nvarchar(40) NOT NULL,
    TargetColumn sysname NOT NULL,
    SourceFileId bigint NOT NULL,
    SourceWorksheetId bigint NOT NULL,
    SourceRowNumber int NOT NULL,
    SourceIdentifier nvarchar(512) NULL,
    RawPresent bit NOT NULL,
    TargetByteLength int NULL,
    RawByteLength int NULL,
    TargetVarbinaryHex varchar(max) NULL,
    RawVarbinaryHex varchar(max) NULL
);

INSERT #TextMismatches
SELECT EntityName,TargetColumn,0
FROM @ExpectedTargetMap;

DECLARE @EntityName nvarchar(40), @TargetTable sysname, @TargetColumn sysname,
        @RawColumn sysname, @Sql nvarchar(max);

DECLARE TextCursor CURSOR LOCAL FAST_FORWARD FOR
SELECT m.EntityName,m.TargetTable,m.TargetColumn,m.RawColumn
FROM @TextMap AS m
WHERE EXISTS
(
    SELECT 1 FROM sys.columns AS c
    WHERE c.object_id=OBJECT_ID(N'dbo.'+m.TargetTable,N'U') AND c.name=m.TargetColumn AND c.system_type_id=231
)
AND EXISTS (SELECT 1 FROM @RawColumnCatalog AS c WHERE c.RawColumn=m.RawColumn)
ORDER BY m.EntityName,m.TargetColumn;

OPEN TextCursor;
FETCH NEXT FROM TextCursor INTO @EntityName,@TargetTable,@TargetColumn,@RawColumn;
WHILE @@FETCH_STATUS=0
BEGIN
    SET @Sql = N'
        INSERT #TextMismatchDetails
        SELECT @Entity,@Target,t.SourceFileId,t.SourceWorksheetId,t.SourceRowNumber,t.SourceIdentifier,
               CONVERT(bit,CASE WHEN r.BbsrRowId IS NULL THEN 0 ELSE 1 END),
               DATALENGTH(t.'+QUOTENAME(@TargetColumn)+N'),DATALENGTH(r.'+QUOTENAME(@RawColumn)+N'),
               CONVERT(varchar(max),CONVERT(varbinary(max),t.'+QUOTENAME(@TargetColumn)+N'),2),
               CONVERT(varchar(max),CONVERT(varbinary(max),r.'+QUOTENAME(@RawColumn)+N'),2)
        FROM dbo.'+QUOTENAME(@TargetTable)+N' AS t
        LEFT JOIN raw.BbsrRows AS r
          ON r.SourceFileId=t.SourceFileId AND r.SourceWorksheetId=t.SourceWorksheetId AND r.SourceRowNumber=t.SourceRowNumber
        WHERE t.SourceFileId=@FileId
          AND (r.BbsrRowId IS NULL
               OR (t.'+QUOTENAME(@TargetColumn)+N' IS NULL AND r.'+QUOTENAME(@RawColumn)+N' IS NOT NULL)
               OR (t.'+QUOTENAME(@TargetColumn)+N' IS NOT NULL AND r.'+QUOTENAME(@RawColumn)+N' IS NULL)
               OR (t.'+QUOTENAME(@TargetColumn)+N' IS NOT NULL AND r.'+QUOTENAME(@RawColumn)+N' IS NOT NULL
                   AND (DATALENGTH(t.'+QUOTENAME(@TargetColumn)+N') <> DATALENGTH(r.'+QUOTENAME(@RawColumn)+N')
                        OR CONVERT(varbinary(max),t.'+QUOTENAME(@TargetColumn)+N') <> CONVERT(varbinary(max),r.'+QUOTENAME(@RawColumn)+N'))));';
    EXEC sys.sp_executesql @Sql,N'@Entity nvarchar(40),@Target sysname,@FileId bigint',
                           @Entity=@EntityName,@Target=@TargetColumn,@FileId=@ExpectedSourceFileId;
    FETCH NEXT FROM TextCursor INTO @EntityName,@TargetTable,@TargetColumn,@RawColumn;
END;
CLOSE TextCursor;
DEALLOCATE TextCursor;

INSERT #TextMismatchDetails
SELECT N'District',N'Bez_KRS',d.SourceFileId,d.BezKrsSourceWorksheetId,d.BezKrsSourceRowNumber,d.BezKrsSourceIdentifier,
       CONVERT(bit,CASE WHEN r.BbsrRowId IS NULL THEN 0 ELSE 1 END),
       DATALENGTH(d.Bez_KRS),DATALENGTH(r.col_bz),
       CONVERT(varchar(max),CONVERT(varbinary(max),d.Bez_KRS),2),
       CONVERT(varchar(max),CONVERT(varbinary(max),r.col_bz),2)
FROM dbo.BbsrDistrict AS d
LEFT JOIN raw.BbsrRows AS r
  ON r.SourceFileId=d.SourceFileId AND r.SourceWorksheetId=d.BezKrsSourceWorksheetId AND r.SourceRowNumber=d.BezKrsSourceRowNumber
WHERE d.SourceFileId=@ExpectedSourceFileId
  AND (r.BbsrRowId IS NULL
       OR (d.Bez_KRS IS NULL AND r.col_bz IS NOT NULL)
       OR (d.Bez_KRS IS NOT NULL AND r.col_bz IS NULL)
       OR (d.Bez_KRS IS NOT NULL AND r.col_bz IS NOT NULL
           AND (DATALENGTH(d.Bez_KRS) <> DATALENGTH(r.col_bz)
                OR CONVERT(varbinary(max),d.Bez_KRS) <> CONVERT(varbinary(max),r.col_bz))));

UPDATE m
SET MismatchRows=(SELECT COUNT_BIG(*) FROM #TextMismatchDetails AS d WHERE d.EntityName=m.EntityName AND d.TargetColumn=m.TargetColumn)
FROM #TextMismatches AS m;

SELECT EntityName,TargetColumn,SourceFileId,SourceWorksheetId,SourceRowNumber,SourceIdentifier,
       RawPresent,TargetByteLength,RawByteLength,TargetVarbinaryHex,RawVarbinaryHex,
       N'FAIL' AS Status
FROM #TextMismatchDetails
ORDER BY EntityName,TargetColumn,SourceWorksheetId,SourceRowNumber;

SELECT N'STAGE06_EXACT_TEXT_ROUNDTRIP' AS CheckId,
       COUNT_BIG(*) AS FieldsReviewed,
       COALESCE(SUM(MismatchRows),0) AS MismatchRows,
       CASE WHEN COALESCE(SUM(MismatchRows),0)=0 THEN N'PASS' ELSE N'FAIL' END AS Status
FROM #TextMismatches;

SELECT @FailureCount += COALESCE(SUM(MismatchRows),0)
FROM #TextMismatches;

/* Bez_KRS has an independent source coordinate and therefore receives a
   separate lineage proof beyond its exact text check. */
DECLARE @BezKrsAudit TABLE
(
    RowsChecked bigint NOT NULL,
    MissingRawRows bigint NOT NULL,
    SourceVersionMismatches bigint NOT NULL,
    SourceWorksheetMismatches bigint NOT NULL,
    NonDataRows bigint NOT NULL,
    DistrictIdentifierMismatches bigint NOT NULL,
    SourceIdentifierMismatches bigint NOT NULL,
    SourceRowNumberMismatches bigint NOT NULL,
    SourceRowSha256Mismatches bigint NOT NULL,
    SourceTextMismatches bigint NOT NULL
);

INSERT @BezKrsAudit
SELECT COUNT_BIG(*),
       COALESCE(SUM(CASE WHEN r.BbsrRowId IS NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END),0),
       COALESCE(SUM(CASE WHEN sf.SourceFileId IS NULL OR d.SourceFileId<>@ExpectedSourceFileId OR sf.SourceSystemCode<>'BBSR' OR sf.SourceFileName<>N'raumgliederungen-referenzen-2025.xlsx' OR sf.SourceFileSha256<>@ExpectedSha256 OR r.SourceFileId IS NULL OR r.SourceFileId<>d.SourceFileId THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END),0),
       COALESCE(SUM(CASE WHEN r.BbsrRowId IS NULL OR d.BezKrsSourceWorksheetId<>64 OR r.SourceWorksheetId<>64 OR sw.SourceWorksheetId IS NULL OR sw.WorksheetName COLLATE Latin1_General_100_BIN2<>N'Gemeindereferenz (inkl. Kreise)' COLLATE Latin1_General_100_BIN2 THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END),0),
       COALESCE(SUM(CASE WHEN r.BbsrRowId IS NULL OR r.SourceRowKind<>'Data' THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END),0),
       COALESCE(SUM(CASE WHEN r.BbsrRowId IS NULL OR r.col_bx IS NULL OR DATALENGTH(d.KRS2025)<>DATALENGTH(r.col_bx) OR CONVERT(varbinary(max),d.KRS2025)<>CONVERT(varbinary(max),r.col_bx) THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END),0),
       COALESCE(SUM(CASE WHEN r.BbsrRowId IS NULL OR r.SourceIdentifier IS NULL OR DATALENGTH(d.BezKrsSourceIdentifier)<>DATALENGTH(r.SourceIdentifier) OR CONVERT(varbinary(max),d.BezKrsSourceIdentifier)<>CONVERT(varbinary(max),r.SourceIdentifier) THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END),0),
       COALESCE(SUM(CASE WHEN r.BbsrRowId IS NULL OR d.BezKrsSourceRowNumber<>r.SourceRowNumber THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END),0),
       COALESCE(SUM(CASE WHEN r.BbsrRowId IS NULL OR r.SourceRowSha256 IS NULL OR DATALENGTH(d.BezKrsSourceRowSha256)<>DATALENGTH(r.SourceRowSha256) OR CONVERT(varbinary(max),d.BezKrsSourceRowSha256)<>CONVERT(varbinary(max),r.SourceRowSha256) THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END),0),
       COALESCE(SUM(CASE WHEN r.BbsrRowId IS NULL OR (d.Bez_KRS IS NULL AND r.col_bz IS NOT NULL) OR (d.Bez_KRS IS NOT NULL AND r.col_bz IS NULL) OR (d.Bez_KRS IS NOT NULL AND r.col_bz IS NOT NULL AND (DATALENGTH(d.Bez_KRS)<>DATALENGTH(r.col_bz) OR CONVERT(varbinary(max),d.Bez_KRS)<>CONVERT(varbinary(max),r.col_bz))) THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END),0)
FROM dbo.BbsrDistrict AS d
LEFT JOIN raw.BbsrRows AS r ON r.SourceFileId=d.SourceFileId AND r.SourceWorksheetId=d.BezKrsSourceWorksheetId AND r.SourceRowNumber=d.BezKrsSourceRowNumber
LEFT JOIN ctl.SourceFiles AS sf ON sf.SourceFileId=d.SourceFileId
LEFT JOIN ctl.SourceWorksheets AS sw ON sw.SourceFileId=d.SourceFileId AND sw.SourceWorksheetId=d.BezKrsSourceWorksheetId
WHERE d.SourceFileId=@ExpectedSourceFileId;

SELECT RowsChecked,MissingRawRows,SourceVersionMismatches,SourceWorksheetMismatches,
       NonDataRows,DistrictIdentifierMismatches,SourceIdentifierMismatches,
       SourceRowNumberMismatches,SourceRowSha256Mismatches,SourceTextMismatches,
       CASE WHEN MissingRawRows=0 AND SourceVersionMismatches=0 AND SourceWorksheetMismatches=0
                  AND NonDataRows=0 AND DistrictIdentifierMismatches=0
                  AND SourceIdentifierMismatches=0 AND SourceRowNumberMismatches=0
                  AND SourceRowSha256Mismatches=0 AND SourceTextMismatches=0
            THEN N'PASS' ELSE N'FAIL' END AS Status
FROM @BezKrsAudit;

SELECT @FailureCount += MissingRawRows + SourceVersionMismatches + SourceWorksheetMismatches
                       + NonDataRows + DistrictIdentifierMismatches
                       + SourceIdentifierMismatches + SourceRowNumberMismatches
                       + SourceRowSha256Mismatches + SourceTextMismatches
FROM @BezKrsAudit;

/* Every membership source row must derive the correct type, source field, and
   status from the exact source-specific code/name pair. */
DECLARE @RegionDomain TABLE
(
    SourceWorksheetId bigint NOT NULL,
    RegionCode nvarchar(50) COLLATE Latin1_General_100_BIN2 NOT NULL,
    RegionName nvarchar(200) COLLATE Latin1_General_100_BIN2 NOT NULL,
    ExpectedStatus varchar(20) NOT NULL,
    PRIMARY KEY (SourceWorksheetId,RegionCode,RegionName)
);

INSERT @RegionDomain VALUES
 (66,N'010',N'Hauptstadtregion Berlin-Brandenburg','MEMBER'),
 (66,N'020',N'Metropolregion FrankfurtRheinMain','MEMBER'),
 (66,N'030',N'Metropolregion Hamburg','MEMBER'),
 (66,N'040',N'Metropolregion Hannover Braunschweig Göttingen Wolfsburg','MEMBER'),
 (66,N'050',N'Metropolregion Mitteldeutschland','MEMBER'),
 (66,N'060',N'Metropolregion München','MEMBER'),
 (66,N'070',N'Metropolregion Nordwest','MEMBER'),
 (66,N'080',N'Metropolregion Nürnberg','MEMBER'),
 (66,N'090',N'Metropolregion Rhein-Neckar','MEMBER'),
 (66,N'100',N'Metropolregion Rhein-Ruhr','MEMBER'),
 (66,N'101',N'Metropole Ruhr','MEMBER'),
 (66,N'102',N'Metropolregion Rheinland','MEMBER'),
 (66,N'110',N'Metropolregion Stuttgart','MEMBER'),
 (66,N'111',N'Verband Region Stuttgart','MEMBER'),
 (66,N'999',N'keine Metropolregion','NO_REGION'),
 (67,N'10',N'Grenzregion zu Belgien','MEMBER'),
 (67,N'20',N'Grenzregion zu Dänemark','MEMBER'),
 (67,N'30',N'Grenzregion zu Frankreich','MEMBER'),
 (67,N'40',N'Grenzregion zu Luxemburg','MEMBER'),
 (67,N'50',N'Grenzregion zu den Niederlanden','MEMBER'),
 (67,N'60',N'Grenzregion zu Österreich','MEMBER'),
 (67,N'70',N'Grenzregion zu Polen','MEMBER'),
 (67,N'80',N'Grenzregion zur Schweiz','MEMBER'),
 (67,N'90',N'Grenzregion zu Tschechien','MEMBER'),
 (67,N'99',N'keine Grenzregion','NO_REGION');

CREATE TABLE #RegionDerivedFailures
(
    SourceWorksheetId bigint NOT NULL,
    SourceRowNumber int NOT NULL,
    SourceIdentifier nvarchar(512) NULL,
    ExpectedRegionType varchar(20) NULL,
    ActualRegionType varchar(20) NULL,
    ExpectedRegionSourceField varchar(7) NULL,
    ActualRegionSourceField varchar(7) NULL,
    ExpectedMembershipStatus varchar(20) NULL,
    ActualMembershipStatus varchar(20) NULL,
    UnknownSourcePair bit NOT NULL,
    RegionTypeMismatch bit NOT NULL,
    RegionSourceFieldMismatch bit NOT NULL,
    MembershipStatusMismatch bit NOT NULL
);

INSERT #RegionDerivedFailures
SELECT r.SourceWorksheetId,r.SourceRowNumber,r.SourceIdentifier,
       CASE WHEN r.SourceWorksheetId=66 THEN 'Metropolregion' WHEN r.SourceWorksheetId=67 THEN 'Grenzregion' END,
       x.RegionType,
       CASE WHEN r.SourceWorksheetId=66 THEN 'KMR2025' WHEN r.SourceWorksheetId=67 THEN 'KGN2024' END,
       x.RegionSourceField,
       d.ExpectedStatus,x.MembershipStatus,
       CONVERT(bit,CASE WHEN d.SourceWorksheetId IS NULL THEN 1 ELSE 0 END),
       CONVERT(bit,CASE WHEN x.SourceWorksheetId IS NULL OR x.RegionType <> CASE WHEN r.SourceWorksheetId=66 THEN 'Metropolregion' WHEN r.SourceWorksheetId=67 THEN 'Grenzregion' END THEN 1 ELSE 0 END),
       CONVERT(bit,CASE WHEN x.SourceWorksheetId IS NULL OR x.RegionSourceField <> CASE WHEN r.SourceWorksheetId=66 THEN 'KMR2025' WHEN r.SourceWorksheetId=67 THEN 'KGN2024' END THEN 1 ELSE 0 END),
       CONVERT(bit,CASE WHEN x.SourceWorksheetId IS NULL OR d.SourceWorksheetId IS NULL OR x.MembershipStatus <> d.ExpectedStatus THEN 1 ELSE 0 END)
FROM raw.BbsrRows AS r
LEFT JOIN @RegionDomain AS d
  ON d.SourceWorksheetId=r.SourceWorksheetId
 AND CONVERT(varbinary(max),d.RegionCode)=CONVERT(varbinary(max),r.col_c)
 AND CONVERT(varbinary(max),d.RegionName)=CONVERT(varbinary(max),r.col_d)
LEFT JOIN dbo.BbsrDistrictRegionMembership AS x
  ON x.SourceFileId=r.SourceFileId AND x.SourceWorksheetId=r.SourceWorksheetId AND x.SourceRowNumber=r.SourceRowNumber
WHERE r.SourceFileId=@ExpectedSourceFileId AND r.SourceWorksheetId IN (66,67) AND r.SourceRowKind='Data'
  AND (d.SourceWorksheetId IS NULL OR x.SourceWorksheetId IS NULL
       OR x.RegionType <> CASE WHEN r.SourceWorksheetId=66 THEN 'Metropolregion' ELSE 'Grenzregion' END
       OR x.RegionSourceField <> CASE WHEN r.SourceWorksheetId=66 THEN 'KMR2025' ELSE 'KGN2024' END
       OR x.MembershipStatus <> d.ExpectedStatus);

SELECT SourceWorksheetId,SourceRowNumber,SourceIdentifier,ExpectedRegionType,ActualRegionType,
       ExpectedRegionSourceField,ActualRegionSourceField,ExpectedMembershipStatus,
       ActualMembershipStatus,UnknownSourcePair,RegionTypeMismatch,
       RegionSourceFieldMismatch,MembershipStatusMismatch,N'FAIL' AS Status
FROM #RegionDerivedFailures
ORDER BY SourceWorksheetId,SourceRowNumber;

DECLARE @RegionDerivedFailureCount bigint = (SELECT COUNT_BIG(*) FROM #RegionDerivedFailures);
SELECT N'STAGE06_REGION_DERIVED_FIELDS' AS CheckId,
       CONVERT(bigint,856) AS ExpectedRows,
       CONVERT(bigint,856)-@RegionDerivedFailureCount AS PassingRows,
       @RegionDerivedFailureCount AS FailureRows,
       COALESCE(SUM(CONVERT(bigint,UnknownSourcePair)),0) AS UnknownSourcePairRows,
       COALESCE(SUM(CONVERT(bigint,RegionTypeMismatch)),0) AS RegionTypeMismatchRows,
       COALESCE(SUM(CONVERT(bigint,RegionSourceFieldMismatch)),0) AS RegionSourceFieldMismatchRows,
       COALESCE(SUM(CONVERT(bigint,MembershipStatusMismatch)),0) AS MembershipStatusMismatchRows,
       CASE WHEN @RegionDerivedFailureCount=0 THEN N'PASS' ELSE N'FAIL' END AS Status
FROM #RegionDerivedFailures;

SELECT @FailureCount += @RegionDerivedFailureCount;

/* Numeric sidecars use exact decimal arithmetic. Detail rows are emitted for
   any conversion, NULL, overflow, or exact-value mismatch. */
;WITH NumericChecks AS
(
    SELECT N'BbsrMunicipality' AS EntityName,m.SourceRowNumber,m.bev25 AS PopulationText,m.fl25 AS AreaText,m.Population2025,m.AreaKm2_2025
    FROM dbo.BbsrMunicipality AS m WHERE m.SourceFileId=@ExpectedSourceFileId
    UNION ALL
    SELECT N'BbsrDistrict',d.SourceRowNumber,d.bev25,d.fl25,d.Population2025,d.AreaKm2_2025
    FROM dbo.BbsrDistrict AS d WHERE d.SourceFileId=@ExpectedSourceFileId
), P AS
(
    SELECT *,TRY_CONVERT(bigint,PopulationText) AS ParsedPopulation,
           TRY_CONVERT(decimal(38,17),AreaText) AS ParsedArea38,
           TRY_CONVERT(decimal(21,17),AreaText) AS ParsedArea21
    FROM NumericChecks
), F AS
(
    SELECT *,
           CASE WHEN PopulationText IS NULL OR PopulationText=N'' OR ParsedPopulation IS NULL
                     OR Population2025 IS NULL OR Population2025<>ParsedPopulation THEN 1 ELSE 0 END AS PopulationFailure,
           CASE WHEN AreaText IS NULL OR AreaText=N'' OR ParsedArea38 IS NULL OR ParsedArea21 IS NULL
                     OR CONVERT(decimal(38,17),ParsedArea21)<>ParsedArea38
                     OR AreaKm2_2025 IS NULL OR CONVERT(decimal(38,17),AreaKm2_2025)<>ParsedArea38 THEN 1 ELSE 0 END AS AreaFailure
    FROM P
)
SELECT EntityName,SourceRowNumber,PopulationText,AreaText,Population2025,AreaKm2_2025,
       ParsedPopulation,ParsedArea38,ParsedArea21,PopulationFailure,AreaFailure,N'FAIL' AS Status
FROM F
WHERE PopulationFailure=1 OR AreaFailure=1
ORDER BY EntityName,SourceRowNumber;

;WITH NumericChecks AS
(
    SELECT N'BbsrMunicipality' AS EntityName,m.bev25 AS PopulationText,m.fl25 AS AreaText,m.Population2025,m.AreaKm2_2025
    FROM dbo.BbsrMunicipality AS m WHERE m.SourceFileId=@ExpectedSourceFileId
    UNION ALL
    SELECT N'BbsrDistrict',d.bev25,d.fl25,d.Population2025,d.AreaKm2_2025
    FROM dbo.BbsrDistrict AS d WHERE d.SourceFileId=@ExpectedSourceFileId
), P AS
(
    SELECT *,TRY_CONVERT(bigint,PopulationText) AS ParsedPopulation,TRY_CONVERT(decimal(38,17),AreaText) AS ParsedArea38,TRY_CONVERT(decimal(21,17),AreaText) AS ParsedArea21
    FROM NumericChecks
)
SELECT EntityName,COUNT_BIG(*) AS Rows,
       SUM(CASE WHEN PopulationText IS NULL OR PopulationText=N'' OR ParsedPopulation IS NULL OR Population2025 IS NULL OR Population2025<>ParsedPopulation THEN 1 ELSE 0 END) AS PopulationFailures,
       SUM(CASE WHEN AreaText IS NULL OR AreaText=N'' OR ParsedArea38 IS NULL OR ParsedArea21 IS NULL OR CONVERT(decimal(38,17),ParsedArea21)<>ParsedArea38 OR AreaKm2_2025 IS NULL OR CONVERT(decimal(38,17),AreaKm2_2025)<>ParsedArea38 THEN 1 ELSE 0 END) AS AreaFailures,
       CASE WHEN SUM(CASE WHEN PopulationText IS NULL OR PopulationText=N'' OR ParsedPopulation IS NULL OR Population2025 IS NULL OR Population2025<>ParsedPopulation THEN 1 ELSE 0 END)=0
               AND SUM(CASE WHEN AreaText IS NULL OR AreaText=N'' OR ParsedArea38 IS NULL OR ParsedArea21 IS NULL OR CONVERT(decimal(38,17),ParsedArea21)<>ParsedArea38 OR AreaKm2_2025 IS NULL OR CONVERT(decimal(38,17),AreaKm2_2025)<>ParsedArea38 THEN 1 ELSE 0 END)=0
            THEN N'PASS' ELSE N'FAIL' END AS Status
FROM P GROUP BY EntityName;

;WITH NumericChecks AS
(
    SELECT m.bev25 AS PopulationText,m.fl25 AS AreaText,m.Population2025,m.AreaKm2_2025 FROM dbo.BbsrMunicipality AS m WHERE m.SourceFileId=@ExpectedSourceFileId
    UNION ALL SELECT d.bev25,d.fl25,d.Population2025,d.AreaKm2_2025 FROM dbo.BbsrDistrict AS d WHERE d.SourceFileId=@ExpectedSourceFileId
), P AS
(
    SELECT *,TRY_CONVERT(bigint,PopulationText) AS ParsedPopulation,TRY_CONVERT(decimal(38,17),AreaText) AS ParsedArea38,TRY_CONVERT(decimal(21,17),AreaText) AS ParsedArea21 FROM NumericChecks
)
SELECT @FailureCount += COALESCE(SUM(CASE WHEN PopulationText IS NULL OR PopulationText=N'' OR ParsedPopulation IS NULL OR Population2025 IS NULL OR Population2025<>ParsedPopulation OR AreaText IS NULL OR AreaText=N'' OR ParsedArea38 IS NULL OR ParsedArea21 IS NULL OR CONVERT(decimal(38,17),ParsedArea21)<>ParsedArea38 OR AreaKm2_2025 IS NULL OR CONVERT(decimal(38,17),AreaKm2_2025)<>ParsedArea38 THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END),0)
FROM P;

/* District reconciliation preserves the historical 131 exact / 269 genuine
   source-area-difference result without treating those differences as loss. */
;WITH MunicipalityFacts AS
(
    SELECT CONVERT(varbinary(8000),KRS2025) AS KRSBinary,
           SUM(CONVERT(decimal(38,0),Population2025)) AS MunicipalityPopulation,
           SUM(CONVERT(decimal(38,17),AreaKm2_2025)) AS MunicipalityArea
    FROM dbo.BbsrMunicipality WHERE SourceFileId=@ExpectedSourceFileId GROUP BY CONVERT(varbinary(8000),KRS2025)
), DistrictFacts AS
(
    SELECT CONVERT(varbinary(8000),KRS2025) AS KRSBinary,Population2025 AS DistrictPopulation,AreaKm2_2025 AS DistrictArea
    FROM dbo.BbsrDistrict WHERE SourceFileId=@ExpectedSourceFileId
), Reconciliation AS
(
    SELECT d.KRSBinary,m.MunicipalityPopulation,CONVERT(decimal(38,0),d.DistrictPopulation) AS DistrictPopulation,
           m.MunicipalityArea,CONVERT(decimal(38,17),d.DistrictArea) AS DistrictArea,
           m.MunicipalityPopulation-CONVERT(decimal(38,0),d.DistrictPopulation) AS PopulationDifference,
           m.MunicipalityArea-CONVERT(decimal(38,17),d.DistrictArea) AS AreaDifference
    FROM DistrictFacts AS d LEFT JOIN MunicipalityFacts AS m ON m.KRSBinary=d.KRSBinary
)
SELECT N'STAGE06_DISTRICT_RECONCILIATION' AS CheckId,COUNT_BIG(*) AS DistrictRows,
       SUM(CASE WHEN MunicipalityPopulation IS NULL OR DistrictPopulation IS NULL OR MunicipalityArea IS NULL OR DistrictArea IS NULL THEN 1 ELSE 0 END) AS MissingFactRows,
       SUM(CASE WHEN PopulationDifference<>0 THEN 1 ELSE 0 END) AS PopulationDifferences,
       SUM(CASE WHEN AreaDifference=0 THEN 1 ELSE 0 END) AS ExactAreaMatches,
       SUM(CASE WHEN AreaDifference<>0 THEN 1 ELSE 0 END) AS SourceAreaDifferences,
       MAX(ABS(AreaDifference)) AS MaximumAbsoluteAreaDifference,
       CASE WHEN COUNT_BIG(*)=400 AND SUM(CASE WHEN MunicipalityPopulation IS NULL OR DistrictPopulation IS NULL OR MunicipalityArea IS NULL OR DistrictArea IS NULL THEN 1 ELSE 0 END)=0 AND SUM(CASE WHEN PopulationDifference<>0 THEN 1 ELSE 0 END)=0 AND SUM(CASE WHEN AreaDifference=0 THEN 1 ELSE 0 END)=131 AND SUM(CASE WHEN AreaDifference<>0 THEN 1 ELSE 0 END)=269 THEN N'PASS' ELSE N'FAIL' END AS Status
FROM Reconciliation;

;WITH MunicipalityFacts AS
(
    SELECT CONVERT(varbinary(8000),KRS2025) AS KRSBinary,SUM(CONVERT(decimal(38,0),Population2025)) AS MunicipalityPopulation,SUM(CONVERT(decimal(38,17),AreaKm2_2025)) AS MunicipalityArea
    FROM dbo.BbsrMunicipality WHERE SourceFileId=@ExpectedSourceFileId GROUP BY CONVERT(varbinary(8000),KRS2025)
), DistrictFacts AS
(
    SELECT CONVERT(varbinary(8000),KRS2025) AS KRSBinary,Population2025 AS DistrictPopulation,AreaKm2_2025 AS DistrictArea
    FROM dbo.BbsrDistrict WHERE SourceFileId=@ExpectedSourceFileId
), Reconciliation AS
(
    SELECT m.MunicipalityPopulation,CONVERT(decimal(38,0),d.DistrictPopulation) AS DistrictPopulation,m.MunicipalityArea,CONVERT(decimal(38,17),d.DistrictArea) AS DistrictArea,m.MunicipalityPopulation-CONVERT(decimal(38,0),d.DistrictPopulation) AS PopulationDifference,m.MunicipalityArea-CONVERT(decimal(38,17),d.DistrictArea) AS AreaDifference
    FROM DistrictFacts AS d LEFT JOIN MunicipalityFacts AS m ON m.KRSBinary=d.KRSBinary
)
SELECT @FailureCount += CASE WHEN COUNT_BIG(*)=400 AND SUM(CASE WHEN MunicipalityPopulation IS NULL OR DistrictPopulation IS NULL OR MunicipalityArea IS NULL OR DistrictArea IS NULL THEN 1 ELSE 0 END)=0 AND SUM(CASE WHEN PopulationDifference<>0 THEN 1 ELSE 0 END)=0 AND SUM(CASE WHEN AreaDifference=0 THEN 1 ELSE 0 END)=131 AND SUM(CASE WHEN AreaDifference<>0 THEN 1 ELSE 0 END)=269 THEN 0 ELSE 1 END
FROM Reconciliation;

/* Independent aggregation paths:
   1) original district totals come directly from RAW;
   2) distinct eligible totals join a distinct membership-key relation;
   3) safe totals use EXISTS, a different grain-safe path;
   4) naive totals multiply one district by every MEMBER row. */
;WITH RawDistrictFacts AS
(
    SELECT CONVERT(varbinary(8000),r.col_a) AS KRSBinary,
           TRY_CONVERT(bigint,NULLIF(r.col_c,N'')) AS PopulationValue,
           TRY_CONVERT(decimal(38,17),NULLIF(r.col_d,N'')) AS AreaValue
    FROM raw.BbsrRows AS r
    WHERE r.SourceFileId=@ExpectedSourceFileId AND r.SourceWorksheetId=65 AND r.SourceRowKind='Data'
), OriginalDistrictTotals AS
(
    SELECT COUNT_BIG(*) AS OriginalDistricts,SUM(CONVERT(decimal(38,0),PopulationValue)) AS OriginalDistrictPopulation,SUM(CONVERT(decimal(38,17),AreaValue)) AS OriginalDistrictArea
    FROM RawDistrictFacts
), EligibleKeys AS
(
    SELECT DISTINCT CONVERT(varbinary(8000),KRS2025) AS KRSBinary
    FROM dbo.BbsrDistrictRegionMembership
    WHERE SourceFileId=@ExpectedSourceFileId AND MembershipStatus='MEMBER'
), DistinctEligibleTotals AS
(
    SELECT COUNT_BIG(*) AS EligibleDistricts,SUM(CONVERT(decimal(38,0),d.Population2025)) AS EligiblePopulation,SUM(CONVERT(decimal(38,17),d.AreaKm2_2025)) AS EligibleArea
    FROM dbo.BbsrDistrict AS d INNER JOIN EligibleKeys AS e ON e.KRSBinary=CONVERT(varbinary(8000),d.KRS2025)
    WHERE d.SourceFileId=@ExpectedSourceFileId
), SafeFilteredTotals AS
(
    SELECT COUNT_BIG(*) AS SafeDistricts,SUM(CONVERT(decimal(38,0),d.Population2025)) AS SafePopulation,SUM(CONVERT(decimal(38,17),d.AreaKm2_2025)) AS SafeArea
    FROM dbo.BbsrDistrict AS d
    WHERE d.SourceFileId=@ExpectedSourceFileId
      AND EXISTS (SELECT 1 FROM dbo.BbsrDistrictRegionMembership AS x WHERE x.SourceFileId=d.SourceFileId AND x.MembershipStatus='MEMBER' AND CONVERT(varbinary(8000),x.KRS2025)=CONVERT(varbinary(8000),d.KRS2025))
), NaiveJoinTotals AS
(
    SELECT COUNT_BIG(*) AS NaiveRows,SUM(CONVERT(decimal(38,0),d.Population2025)) AS NaivePopulation,SUM(CONVERT(decimal(38,17),d.AreaKm2_2025)) AS NaiveArea
    FROM dbo.BbsrDistrict AS d INNER JOIN dbo.BbsrDistrictRegionMembership AS x
      ON x.SourceFileId=d.SourceFileId AND x.MembershipStatus='MEMBER' AND CONVERT(varbinary(8000),x.KRS2025)=CONVERT(varbinary(8000),d.KRS2025)
    WHERE d.SourceFileId=@ExpectedSourceFileId
)
SELECT N'STAGE06_DISTRICT_MEMBERSHIP_DOUBLE_COUNTING' AS CheckId,
       o.OriginalDistricts,o.OriginalDistrictPopulation,o.OriginalDistrictArea,
       e.EligibleDistricts,e.EligiblePopulation AS DistinctEligiblePopulation,e.EligibleArea AS DistinctEligibleArea,
       s.SafeDistricts,s.SafePopulation,s.SafeArea,
       n.NaiveRows,n.NaivePopulation,n.NaiveArea,
       n.NaivePopulation-e.EligiblePopulation AS PopulationNaiveJoinOvercount,
       n.NaiveArea-e.EligibleArea AS AreaNaiveJoinOvercount,
       CONVERT(decimal(38,0),24934121) AS ExpectedPopulationNaiveJoinOvercount,
       CONVERT(decimal(38,17),'66209.28000000000019600') AS ExpectedAreaNaiveJoinOvercount,
       CASE WHEN o.OriginalDistricts=400 AND e.EligibleDistricts=301 AND s.SafeDistricts=301 AND n.NaiveRows=391
                  AND s.SafePopulation=e.EligiblePopulation AND s.SafeArea=e.EligibleArea
                  AND n.NaivePopulation-e.EligiblePopulation=CONVERT(decimal(38,0),24934121)
                  AND n.NaiveArea-e.EligibleArea=CONVERT(decimal(38,17),'66209.28000000000019600')
            THEN N'PASS' ELSE N'FAIL' END AS Status
FROM OriginalDistrictTotals AS o CROSS JOIN DistinctEligibleTotals AS e CROSS JOIN SafeFilteredTotals AS s CROSS JOIN NaiveJoinTotals AS n;

;WITH RawDistrictFacts AS
(
    SELECT TRY_CONVERT(bigint,NULLIF(r.col_c,N'')) AS PopulationValue,TRY_CONVERT(decimal(38,17),NULLIF(r.col_d,N'')) AS AreaValue
    FROM raw.BbsrRows AS r WHERE r.SourceFileId=@ExpectedSourceFileId AND r.SourceWorksheetId=65 AND r.SourceRowKind='Data'
), OriginalDistrictTotals AS
(
    SELECT COUNT_BIG(*) AS OriginalDistricts,SUM(CONVERT(decimal(38,0),PopulationValue)) AS OriginalDistrictPopulation,SUM(CONVERT(decimal(38,17),AreaValue)) AS OriginalDistrictArea FROM RawDistrictFacts
), EligibleKeys AS
(
    SELECT DISTINCT CONVERT(varbinary(8000),KRS2025) AS KRSBinary FROM dbo.BbsrDistrictRegionMembership WHERE SourceFileId=@ExpectedSourceFileId AND MembershipStatus='MEMBER'
), DistinctEligibleTotals AS
(
    SELECT COUNT_BIG(*) AS EligibleDistricts,SUM(CONVERT(decimal(38,0),d.Population2025)) AS EligiblePopulation,SUM(CONVERT(decimal(38,17),d.AreaKm2_2025)) AS EligibleArea FROM dbo.BbsrDistrict AS d INNER JOIN EligibleKeys AS e ON e.KRSBinary=CONVERT(varbinary(8000),d.KRS2025) WHERE d.SourceFileId=@ExpectedSourceFileId
), SafeFilteredTotals AS
(
    SELECT COUNT_BIG(*) AS SafeDistricts,SUM(CONVERT(decimal(38,0),d.Population2025)) AS SafePopulation,SUM(CONVERT(decimal(38,17),d.AreaKm2_2025)) AS SafeArea FROM dbo.BbsrDistrict AS d WHERE d.SourceFileId=@ExpectedSourceFileId AND EXISTS (SELECT 1 FROM dbo.BbsrDistrictRegionMembership AS x WHERE x.SourceFileId=d.SourceFileId AND x.MembershipStatus='MEMBER' AND CONVERT(varbinary(8000),x.KRS2025)=CONVERT(varbinary(8000),d.KRS2025))
), NaiveJoinTotals AS
(
    SELECT COUNT_BIG(*) AS NaiveRows,SUM(CONVERT(decimal(38,0),d.Population2025)) AS NaivePopulation,SUM(CONVERT(decimal(38,17),d.AreaKm2_2025)) AS NaiveArea FROM dbo.BbsrDistrict AS d INNER JOIN dbo.BbsrDistrictRegionMembership AS x ON x.SourceFileId=d.SourceFileId AND x.MembershipStatus='MEMBER' AND CONVERT(varbinary(8000),x.KRS2025)=CONVERT(varbinary(8000),d.KRS2025) WHERE d.SourceFileId=@ExpectedSourceFileId
)
SELECT @FailureCount += CASE WHEN o.OriginalDistricts=400 AND e.EligibleDistricts=301 AND s.SafeDistricts=301 AND n.NaiveRows=391 AND s.SafePopulation=e.EligiblePopulation AND s.SafeArea=e.EligibleArea AND n.NaivePopulation-e.EligiblePopulation=CONVERT(decimal(38,0),24934121) AND n.NaiveArea-e.EligibleArea=CONVERT(decimal(38,17),'66209.28000000000019600') THEN 0 ELSE 1 END
FROM OriginalDistrictTotals AS o CROSS JOIN DistinctEligibleTotals AS e CROSS JOIN SafeFilteredTotals AS s CROSS JOIN NaiveJoinTotals AS n;

/* The deployed migration has no canonical source-coordinate FK on these three
   typed tables. Report the actual metadata fact; the live lineage comparisons
   above remain the data proof. This is a provenance limitation, not a hidden
   PASS condition and not added to the data FailureCount. */
DECLARE @RawCoordinateFkAudit TABLE
(
    EntityName sysname NOT NULL,
    HasRawSourceCoordinateForeignKey bit NOT NULL,
    ForeignKeyName sysname NULL
);

INSERT @RawCoordinateFkAudit
SELECT N'BbsrMunicipality',CONVERT(bit,CASE WHEN EXISTS
(
    SELECT 1 FROM sys.foreign_keys AS fk
    WHERE fk.parent_object_id=OBJECT_ID(N'dbo.BbsrMunicipality',N'U')
      AND fk.referenced_object_id=OBJECT_ID(N'raw.BbsrRows',N'U')
      AND fk.is_disabled=0 AND fk.is_not_trusted=0
      AND (SELECT COUNT_BIG(*) FROM sys.foreign_key_columns WHERE constraint_object_id=fk.object_id)=3
      AND NOT EXISTS
      (SELECT 1 FROM sys.foreign_key_columns AS fkc
       INNER JOIN sys.columns AS pc ON pc.object_id=fk.parent_object_id AND pc.column_id=fkc.parent_column_id
       INNER JOIN sys.columns AS rc ON rc.object_id=fk.referenced_object_id AND rc.column_id=fkc.referenced_column_id
       WHERE fkc.constraint_object_id=fk.object_id
         AND ((fkc.constraint_column_id=1 AND (pc.name<>N'SourceFileId' OR rc.name<>N'SourceFileId'))
           OR (fkc.constraint_column_id=2 AND (pc.name<>N'SourceWorksheetId' OR rc.name<>N'SourceWorksheetId'))
           OR (fkc.constraint_column_id=3 AND (pc.name<>N'SourceRowNumber' OR rc.name<>N'SourceRowNumber')))
      )
) THEN 1 ELSE 0 END),
(SELECT TOP (1) fk.name FROM sys.foreign_keys AS fk WHERE fk.parent_object_id=OBJECT_ID(N'dbo.BbsrMunicipality',N'U') AND fk.referenced_object_id=OBJECT_ID(N'raw.BbsrRows',N'U'))
UNION ALL
SELECT N'BbsrDistrict',CONVERT(bit,CASE WHEN EXISTS
(
    SELECT 1 FROM sys.foreign_keys AS fk
    WHERE fk.parent_object_id=OBJECT_ID(N'dbo.BbsrDistrict',N'U')
      AND fk.referenced_object_id=OBJECT_ID(N'raw.BbsrRows',N'U')
      AND fk.is_disabled=0 AND fk.is_not_trusted=0
      AND (SELECT COUNT_BIG(*) FROM sys.foreign_key_columns WHERE constraint_object_id=fk.object_id)=3
      AND NOT EXISTS
      (SELECT 1 FROM sys.foreign_key_columns AS fkc INNER JOIN sys.columns AS pc ON pc.object_id=fk.parent_object_id AND pc.column_id=fkc.parent_column_id INNER JOIN sys.columns AS rc ON rc.object_id=fk.referenced_object_id AND rc.column_id=fkc.referenced_column_id WHERE fkc.constraint_object_id=fk.object_id AND ((fkc.constraint_column_id=1 AND (pc.name<>N'SourceFileId' OR rc.name<>N'SourceFileId')) OR (fkc.constraint_column_id=2 AND (pc.name<>N'SourceWorksheetId' OR rc.name<>N'SourceWorksheetId')) OR (fkc.constraint_column_id=3 AND (pc.name<>N'SourceRowNumber' OR rc.name<>N'SourceRowNumber'))))
) THEN 1 ELSE 0 END),
(SELECT TOP (1) fk.name FROM sys.foreign_keys AS fk WHERE fk.parent_object_id=OBJECT_ID(N'dbo.BbsrDistrict',N'U') AND fk.referenced_object_id=OBJECT_ID(N'raw.BbsrRows',N'U'))
UNION ALL
SELECT N'BbsrDistrictRegionMembership',CONVERT(bit,CASE WHEN EXISTS
(
    SELECT 1 FROM sys.foreign_keys AS fk
    WHERE fk.parent_object_id=OBJECT_ID(N'dbo.BbsrDistrictRegionMembership',N'U')
      AND fk.referenced_object_id=OBJECT_ID(N'raw.BbsrRows',N'U')
      AND fk.is_disabled=0 AND fk.is_not_trusted=0
      AND (SELECT COUNT_BIG(*) FROM sys.foreign_key_columns WHERE constraint_object_id=fk.object_id)=3
      AND NOT EXISTS
      (SELECT 1 FROM sys.foreign_key_columns AS fkc INNER JOIN sys.columns AS pc ON pc.object_id=fk.parent_object_id AND pc.column_id=fkc.parent_column_id INNER JOIN sys.columns AS rc ON rc.object_id=fk.referenced_object_id AND rc.column_id=fkc.referenced_column_id WHERE fkc.constraint_object_id=fk.object_id AND ((fkc.constraint_column_id=1 AND (pc.name<>N'SourceFileId' OR rc.name<>N'SourceFileId')) OR (fkc.constraint_column_id=2 AND (pc.name<>N'SourceWorksheetId' OR rc.name<>N'SourceWorksheetId')) OR (fkc.constraint_column_id=3 AND (pc.name<>N'SourceRowNumber' OR rc.name<>N'SourceRowNumber'))))
) THEN 1 ELSE 0 END),
(SELECT TOP (1) fk.name FROM sys.foreign_keys AS fk WHERE fk.parent_object_id=OBJECT_ID(N'dbo.BbsrDistrictRegionMembership',N'U') AND fk.referenced_object_id=OBJECT_ID(N'raw.BbsrRows',N'U'));

SELECT EntityName,HasRawSourceCoordinateForeignKey,ForeignKeyName,
       CASE WHEN HasRawSourceCoordinateForeignKey=1 THEN N'PRESENT' ELSE N'LIMITATION_MISSING' END AS Status
FROM @RawCoordinateFkAudit;

DECLARE @RawCoordinateFkLimitations bigint =
    (SELECT COUNT_BIG(*) FROM @RawCoordinateFkAudit WHERE HasRawSourceCoordinateForeignKey=0);

SELECT N'STAGE06_FINAL' AS CheckId,
       @FailureCount AS FailureCount,
       @RawCoordinateFkLimitations AS RawCoordinateForeignKeyLimitations,
       CASE WHEN @FailureCount<>0 THEN N'FAIL'
            WHEN @RawCoordinateFkLimitations<>0 THEN N'PASS_WITH_LINEAGE_LIMITATION'
            ELSE N'PASS' END AS Status;

IF @FailureCount<>0
    THROW 51302, N'BBSR Stage 06 failed one or more live zero-loss, lineage, classification, or aggregation gates.', 1;
