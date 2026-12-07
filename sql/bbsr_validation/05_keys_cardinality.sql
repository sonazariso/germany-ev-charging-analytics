/*
    BBSR Stage 05: typed keys, foreign keys, source-version lineage, and
    regional cardinality.

    READ-ONLY post-deployment acceptance validation. This file validates the
    committed dbo tables; it does not create, alter, or repair anything.
    Every emitted FAIL condition is added to @FailureCount before the final
    result is emitted. A failed gate raises an error after its evidence.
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
    THROW 51200, N'All three BBSR typed tables are required for Stage 05.', 1;

DECLARE @SourceIdentity TABLE
(
    MatchingSourceRows bigint NOT NULL,
    SelectedSourceFileId bigint NULL,
    SourceNameMatches bigint NOT NULL,
    SourceHashMatches bigint NOT NULL
);

INSERT @SourceIdentity
SELECT COUNT_BIG(*), MIN(sf.SourceFileId),
       COALESCE(SUM(CASE WHEN sf.SourceFileName = N'raumgliederungen-referenzen-2025.xlsx' THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0),
       COALESCE(SUM(CASE WHEN sf.SourceFileSha256 = @ExpectedSha256 THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0)
FROM ctl.SourceFiles AS sf
WHERE sf.SourceFileId = @ExpectedSourceFileId
  AND sf.SourceSystemCode = 'BBSR';

SELECT N'STAGE05_SOURCE_IDENTITY' AS CheckId,
       MatchingSourceRows, SelectedSourceFileId, SourceNameMatches,
       SourceHashMatches,
       CASE WHEN MatchingSourceRows = 1 AND SelectedSourceFileId = @ExpectedSourceFileId
                  AND SourceNameMatches = 1 AND SourceHashMatches = 1
            THEN N'PASS' ELSE N'FAIL' END AS Status
FROM @SourceIdentity;

SELECT @FailureCount += CASE WHEN MatchingSourceRows = 1 AND SelectedSourceFileId = @ExpectedSourceFileId
                                  AND SourceNameMatches = 1 AND SourceHashMatches = 1
                             THEN 0 ELSE 1 END
FROM @SourceIdentity;

/* Exact source-version row counts. */
DECLARE @EntityAudit TABLE
(
    EntityName sysname NOT NULL,
    ExpectedRows bigint NOT NULL,
    ActualRows bigint NOT NULL
);

INSERT @EntityAudit
SELECT N'BbsrMunicipality', 10949, COUNT_BIG(*)
FROM dbo.BbsrMunicipality
WHERE SourceFileId = @ExpectedSourceFileId
UNION ALL
SELECT N'BbsrDistrict', 400, COUNT_BIG(*)
FROM dbo.BbsrDistrict
WHERE SourceFileId = @ExpectedSourceFileId
UNION ALL
SELECT N'BbsrDistrictRegionMembership', 856, COUNT_BIG(*)
FROM dbo.BbsrDistrictRegionMembership
WHERE SourceFileId = @ExpectedSourceFileId;

SELECT EntityName, ExpectedRows, ActualRows,
       CASE WHEN ExpectedRows = ActualRows THEN N'PASS' ELSE N'FAIL' END AS Status
FROM @EntityAudit;

SELECT @FailureCount += COUNT_BIG(*)
FROM @EntityAudit
WHERE ExpectedRows <> ActualRows;

/* Natural-key and immutable-source-coordinate uniqueness. */
DECLARE @NaturalKeyAudit TABLE
(
    EntityName sysname NOT NULL,
    DuplicateGroups bigint NOT NULL
);

INSERT @NaturalKeyAudit
SELECT N'BbsrMunicipality', COUNT_BIG(*)
FROM
(
    SELECT SourceFileId, CONVERT(varbinary(8000), GEM2025) AS NaturalKey
    FROM dbo.BbsrMunicipality
    WHERE SourceFileId = @ExpectedSourceFileId
    GROUP BY SourceFileId, CONVERT(varbinary(8000), GEM2025)
    HAVING COUNT_BIG(*) <> 1
) AS q
UNION ALL
SELECT N'BbsrDistrict', COUNT_BIG(*)
FROM
(
    SELECT SourceFileId, CONVERT(varbinary(8000), KRS2025) AS NaturalKey
    FROM dbo.BbsrDistrict
    WHERE SourceFileId = @ExpectedSourceFileId
    GROUP BY SourceFileId, CONVERT(varbinary(8000), KRS2025)
    HAVING COUNT_BIG(*) <> 1
) AS q
UNION ALL
SELECT N'BbsrDistrictRegionMembership source coordinate', COUNT_BIG(*)
FROM
(
    SELECT SourceFileId, SourceWorksheetId, SourceRowNumber
    FROM dbo.BbsrDistrictRegionMembership
    WHERE SourceFileId = @ExpectedSourceFileId
    GROUP BY SourceFileId, SourceWorksheetId, SourceRowNumber
    HAVING COUNT_BIG(*) <> 1
) AS q
UNION ALL
SELECT N'BbsrDistrictRegionMembership natural tuple', COUNT_BIG(*)
FROM
(
    SELECT SourceFileId, SourceWorksheetId,
           CONVERT(varbinary(8000), KRS2025) AS KRS2025,
           CONVERT(varbinary(8000), RegionCode) AS RegionCode,
           CONVERT(varbinary(8000), RegionName) AS RegionName,
           MembershipStatus
    FROM dbo.BbsrDistrictRegionMembership
    WHERE SourceFileId = @ExpectedSourceFileId
    GROUP BY SourceFileId, SourceWorksheetId,
             CONVERT(varbinary(8000), KRS2025),
             CONVERT(varbinary(8000), RegionCode),
             CONVERT(varbinary(8000), RegionName), MembershipStatus
    HAVING COUNT_BIG(*) <> 1
) AS q;

SELECT EntityName, DuplicateGroups,
       CASE WHEN DuplicateGroups = 0 THEN N'PASS' ELSE N'FAIL' END AS Status
FROM @NaturalKeyAudit;

SELECT @FailureCount += COALESCE(SUM(DuplicateGroups), 0)
FROM @NaturalKeyAudit;

/* Blank/NULL keys are a separate required gate, including the municipality's
   district and regional natural keys. DATALENGTH distinguishes empty text. */
DECLARE @BlankKeyAudit TABLE
(
    EntityName sysname NOT NULL,
    BlankKeyRows bigint NOT NULL
);

INSERT @BlankKeyAudit
SELECT N'BbsrMunicipality', COALESCE(SUM(CASE WHEN GEM2025 IS NULL OR DATALENGTH(GEM2025) = 0
                                                   OR GEM2025_RS IS NULL OR DATALENGTH(GEM2025_RS) = 0
                                                   OR KRS2025 IS NULL OR DATALENGTH(KRS2025) = 0
                                              THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0)
FROM dbo.BbsrMunicipality
WHERE SourceFileId = @ExpectedSourceFileId
UNION ALL
SELECT N'BbsrDistrict', COALESCE(SUM(CASE WHEN KRS2025 IS NULL OR DATALENGTH(KRS2025) = 0
                                         THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0)
FROM dbo.BbsrDistrict
WHERE SourceFileId = @ExpectedSourceFileId
UNION ALL
SELECT N'BbsrDistrictRegionMembership', COALESCE(SUM(CASE WHEN KRS2025 IS NULL OR DATALENGTH(KRS2025) = 0
                                                               OR KRS_NAME IS NULL OR DATALENGTH(KRS_NAME) = 0
                                                               OR RegionCode IS NULL OR DATALENGTH(RegionCode) = 0
                                                               OR RegionName IS NULL OR DATALENGTH(RegionName) = 0
                                                          THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0)
FROM dbo.BbsrDistrictRegionMembership
WHERE SourceFileId = @ExpectedSourceFileId;

SELECT EntityName, BlankKeyRows,
       CASE WHEN BlankKeyRows = 0 THEN N'PASS' ELSE N'FAIL' END AS Status
FROM @BlankKeyAudit;

SELECT @FailureCount += COALESCE(SUM(BlankKeyRows), 0)
FROM @BlankKeyAudit;

/* Municipality regional-key uniqueness is separately reported because it is a
   distinct deployed unique constraint and a separate acceptance requirement. */
DECLARE @MunicipalityRegionalDuplicateGroups bigint;
SELECT @MunicipalityRegionalDuplicateGroups = COUNT_BIG(*)
FROM
(
    SELECT SourceFileId, CONVERT(varbinary(8000), GEM2025_RS) AS RegionalKey
    FROM dbo.BbsrMunicipality
    WHERE SourceFileId = @ExpectedSourceFileId
    GROUP BY SourceFileId, CONVERT(varbinary(8000), GEM2025_RS)
    HAVING COUNT_BIG(*) <> 1
) AS q;

SELECT N'STAGE05_MUNICIPALITY_REGIONAL_KEY_UNIQUENESS' AS CheckId,
       @MunicipalityRegionalDuplicateGroups AS DuplicateGroups,
       CASE WHEN @MunicipalityRegionalDuplicateGroups = 0 THEN N'PASS' ELSE N'FAIL' END AS Status;

SET @FailureCount += @MunicipalityRegionalDuplicateGroups;

/* Source-version identity is checked for every row, including unexpected
   source versions that would otherwise be omitted by a SourceFileId filter. */
DECLARE @VersionAudit TABLE
(
    EntityName sysname NOT NULL,
    InvalidRows bigint NOT NULL
);

INSERT @VersionAudit
SELECT N'BbsrMunicipality', COUNT_BIG(*)
FROM dbo.BbsrMunicipality AS t
LEFT JOIN ctl.SourceFiles AS sf ON sf.SourceFileId = t.SourceFileId
WHERE t.SourceFileId <> @ExpectedSourceFileId
   OR sf.SourceFileId IS NULL
   OR sf.SourceSystemCode <> 'BBSR'
   OR sf.SourceFileName <> N'raumgliederungen-referenzen-2025.xlsx'
   OR sf.SourceFileSha256 <> @ExpectedSha256
UNION ALL
SELECT N'BbsrDistrict', COUNT_BIG(*)
FROM dbo.BbsrDistrict AS t
LEFT JOIN ctl.SourceFiles AS sf ON sf.SourceFileId = t.SourceFileId
WHERE t.SourceFileId <> @ExpectedSourceFileId
   OR sf.SourceFileId IS NULL
   OR sf.SourceSystemCode <> 'BBSR'
   OR sf.SourceFileName <> N'raumgliederungen-referenzen-2025.xlsx'
   OR sf.SourceFileSha256 <> @ExpectedSha256
UNION ALL
SELECT N'BbsrDistrictRegionMembership', COUNT_BIG(*)
FROM dbo.BbsrDistrictRegionMembership AS t
LEFT JOIN ctl.SourceFiles AS sf ON sf.SourceFileId = t.SourceFileId
WHERE t.SourceFileId <> @ExpectedSourceFileId
   OR sf.SourceFileId IS NULL
   OR sf.SourceSystemCode <> 'BBSR'
   OR sf.SourceFileName <> N'raumgliederungen-referenzen-2025.xlsx'
   OR sf.SourceFileSha256 <> @ExpectedSha256;

SELECT EntityName, InvalidRows,
       CASE WHEN InvalidRows = 0 THEN N'PASS' ELSE N'FAIL' END AS Status
FROM @VersionAudit;

SELECT @FailureCount += COALESCE(SUM(InvalidRows), 0)
FROM @VersionAudit;

/* Source worksheet identity is checked by exact ID and binary text name. */
DECLARE @WorksheetAudit TABLE
(
    EntityName sysname NOT NULL,
    InvalidRows bigint NOT NULL
);

INSERT @WorksheetAudit
SELECT N'BbsrMunicipality', COUNT_BIG(*)
FROM dbo.BbsrMunicipality AS t
LEFT JOIN ctl.SourceWorksheets AS sw
  ON sw.SourceFileId = t.SourceFileId AND sw.SourceWorksheetId = t.SourceWorksheetId
WHERE t.SourceFileId = @ExpectedSourceFileId
  AND (t.SourceWorksheetId <> 64 OR sw.SourceWorksheetId IS NULL
       OR sw.WorksheetName COLLATE Latin1_General_100_BIN2 <> N'Gemeindereferenz (inkl. Kreise)' COLLATE Latin1_General_100_BIN2)
UNION ALL
SELECT N'BbsrDistrict', COUNT_BIG(*)
FROM dbo.BbsrDistrict AS t
LEFT JOIN ctl.SourceWorksheets AS sw
  ON sw.SourceFileId = t.SourceFileId AND sw.SourceWorksheetId = t.SourceWorksheetId
WHERE t.SourceFileId = @ExpectedSourceFileId
  AND (t.SourceWorksheetId <> 65 OR sw.SourceWorksheetId IS NULL
       OR sw.WorksheetName COLLATE Latin1_General_100_BIN2 <> N'Kreisreferenz' COLLATE Latin1_General_100_BIN2)
UNION ALL
SELECT N'BbsrDistrictRegionMembership', COUNT_BIG(*)
FROM dbo.BbsrDistrictRegionMembership AS t
LEFT JOIN ctl.SourceWorksheets AS sw
  ON sw.SourceFileId = t.SourceFileId AND sw.SourceWorksheetId = t.SourceWorksheetId
WHERE t.SourceFileId = @ExpectedSourceFileId
  AND (t.SourceWorksheetId NOT IN (66, 67) OR sw.SourceWorksheetId IS NULL
       OR (t.SourceWorksheetId = 66 AND sw.WorksheetName COLLATE Latin1_General_100_BIN2 <> N'Metropolregionen' COLLATE Latin1_General_100_BIN2)
       OR (t.SourceWorksheetId = 67 AND sw.WorksheetName COLLATE Latin1_General_100_BIN2 <> N'Grenzregionen' COLLATE Latin1_General_100_BIN2));

SELECT EntityName, InvalidRows,
       CASE WHEN InvalidRows = 0 THEN N'PASS' ELSE N'FAIL' END AS Status
FROM @WorksheetAudit;

SELECT @FailureCount += COALESCE(SUM(InvalidRows), 0)
FROM @WorksheetAudit;

/* Verify the actual deployed relational foreign keys as well as live parent
   existence. Disabled or untrusted required FKs are failures. */
DECLARE @ForeignKeyAudit TABLE
(
    ForeignKeyName sysname NOT NULL,
    ParentTable sysname NOT NULL,
    ReferencedTable sysname NOT NULL,
    IsPresent bit NOT NULL,
    IsDisabled bit NULL,
    IsNotTrusted bit NULL
);

INSERT @ForeignKeyAudit
SELECT e.ForeignKeyName, e.ParentTable, e.ReferencedTable,
       CONVERT(bit, CASE WHEN fk.object_id IS NULL THEN 0 ELSE 1 END),
       fk.is_disabled, fk.is_not_trusted
FROM
(
    SELECT N'FK_BbsrMunicipality_District' AS ForeignKeyName, N'BbsrMunicipality' AS ParentTable, N'BbsrDistrict' AS ReferencedTable
    UNION ALL SELECT N'FK_BbsrDistrictRegionMembership_District', N'BbsrDistrictRegionMembership', N'BbsrDistrict'
) AS e
LEFT JOIN sys.foreign_keys AS fk
  ON fk.name = e.ForeignKeyName
 AND fk.parent_object_id = OBJECT_ID(N'dbo.' + e.ParentTable, N'U')
 AND fk.referenced_object_id = OBJECT_ID(N'dbo.' + e.ReferencedTable, N'U');

SELECT ForeignKeyName, ParentTable, ReferencedTable,
       IsPresent, IsDisabled, IsNotTrusted,
       CASE WHEN IsPresent = 1 AND ISNULL(IsDisabled, 1) = 0 AND ISNULL(IsNotTrusted, 1) = 0
            THEN N'PASS' ELSE N'FAIL' END AS Status
FROM @ForeignKeyAudit;

SELECT @FailureCount += COUNT_BIG(*)
FROM @ForeignKeyAudit
WHERE IsPresent = 0 OR ISNULL(IsDisabled, 1) <> 0 OR ISNULL(IsNotTrusted, 1) <> 0;

DECLARE @RelationshipAudit TABLE
(
    RelationshipName sysname NOT NULL,
    MissingRows bigint NOT NULL
);

INSERT @RelationshipAudit
SELECT N'MunicipalityDistrict', COUNT_BIG(*)
FROM dbo.BbsrMunicipality AS m
LEFT JOIN dbo.BbsrDistrict AS d
  ON d.SourceFileId = m.SourceFileId
 AND CONVERT(varbinary(8000), d.KRS2025) = CONVERT(varbinary(8000), m.KRS2025)
WHERE m.SourceFileId = @ExpectedSourceFileId
  AND d.SourceFileId IS NULL
UNION ALL
SELECT N'MembershipDistrict', COUNT_BIG(*)
FROM dbo.BbsrDistrictRegionMembership AS x
LEFT JOIN dbo.BbsrDistrict AS d
  ON d.SourceFileId = x.SourceFileId
 AND CONVERT(varbinary(8000), d.KRS2025) = CONVERT(varbinary(8000), x.KRS2025)
WHERE x.SourceFileId = @ExpectedSourceFileId
  AND d.SourceFileId IS NULL
UNION ALL
SELECT N'DistrictWithoutMunicipality', COUNT_BIG(*)
FROM dbo.BbsrDistrict AS d
LEFT JOIN dbo.BbsrMunicipality AS m
  ON m.SourceFileId = d.SourceFileId
 AND CONVERT(varbinary(8000), m.KRS2025) = CONVERT(varbinary(8000), d.KRS2025)
WHERE d.SourceFileId = @ExpectedSourceFileId
GROUP BY d.SourceFileId, d.KRS2025
HAVING COUNT(m.SourceFileId) = 0;

SELECT RelationshipName, MissingRows,
       CASE WHEN MissingRows = 0 THEN N'PASS' ELSE N'FAIL' END AS Status
FROM @RelationshipAudit;

SELECT @FailureCount += COALESCE(SUM(MissingRows), 0)
FROM @RelationshipAudit;

/* Region type/status cardinality. The UNKNOWN row is an explicit failure
   bucket so unexpected combinations cannot be hidden by the expected rows. */
DECLARE @ExpectedRegionCounts TABLE
(
    RegionType varchar(20) NOT NULL,
    MembershipStatus varchar(20) NOT NULL,
    ExpectedRows bigint NOT NULL,
    PRIMARY KEY (RegionType, MembershipStatus)
);

INSERT @ExpectedRegionCounts VALUES
    ('Metropolregion','MEMBER',296),
    ('Metropolregion','NO_REGION',152),
    ('Grenzregion','MEMBER',95),
    ('Grenzregion','NO_REGION',313);

DECLARE @RegionCounts TABLE
(
    RegionType varchar(20) NULL,
    MembershipStatus varchar(20) NULL,
    ActualRows bigint NOT NULL
);

INSERT @RegionCounts
SELECT RegionType, MembershipStatus, COUNT_BIG(*)
FROM dbo.BbsrDistrictRegionMembership
WHERE SourceFileId = @ExpectedSourceFileId
GROUP BY RegionType, MembershipStatus;

SELECT e.RegionType, e.MembershipStatus, e.ExpectedRows,
       COALESCE(a.ActualRows, 0) AS ActualRows,
       CASE WHEN COALESCE(a.ActualRows, 0) = e.ExpectedRows THEN N'PASS' ELSE N'FAIL' END AS Status
FROM @ExpectedRegionCounts AS e
LEFT JOIN @RegionCounts AS a
  ON a.RegionType = e.RegionType AND a.MembershipStatus = e.MembershipStatus
UNION ALL
SELECT N'UNKNOWN', N'UNKNOWN', 0, COALESCE(SUM(a.ActualRows), 0),
       CASE WHEN COALESCE(SUM(a.ActualRows), 0) = 0 THEN N'PASS' ELSE N'FAIL' END
FROM @RegionCounts AS a
WHERE NOT EXISTS
(
    SELECT 1 FROM @ExpectedRegionCounts AS e
    WHERE e.RegionType = a.RegionType AND e.MembershipStatus = a.MembershipStatus
);

SELECT @FailureCount +=
       COALESCE((SELECT COUNT_BIG(*)
                 FROM @ExpectedRegionCounts AS e
                 LEFT JOIN @RegionCounts AS a
                   ON a.RegionType = e.RegionType AND a.MembershipStatus = e.MembershipStatus
                 WHERE COALESCE(a.ActualRows, 0) <> e.ExpectedRows), 0)
       + COALESCE((SELECT COUNT_BIG(*)
                   FROM @RegionCounts AS a
                   WHERE NOT EXISTS
                   (
                       SELECT 1 FROM @ExpectedRegionCounts AS e
                       WHERE e.RegionType = a.RegionType AND e.MembershipStatus = a.MembershipStatus
                   )), 0);

/* Verify the source-specific derived classification on every membership row.
   This check is deliberately row-level; group totals alone cannot prove it. */
DECLARE @ExpectedRegionPairs TABLE
(
    SourceWorksheetId bigint NOT NULL,
    RegionCode nvarchar(50) COLLATE Latin1_General_100_BIN2 NOT NULL,
    RegionName nvarchar(200) COLLATE Latin1_General_100_BIN2 NOT NULL,
    PRIMARY KEY (SourceWorksheetId,RegionCode,RegionName)
);

INSERT @ExpectedRegionPairs VALUES
 (66,N'010',N'Hauptstadtregion Berlin-Brandenburg'),
 (66,N'020',N'Metropolregion FrankfurtRheinMain'),
 (66,N'030',N'Metropolregion Hamburg'),
 (66,N'040',N'Metropolregion Hannover Braunschweig Göttingen Wolfsburg'),
 (66,N'050',N'Metropolregion Mitteldeutschland'),
 (66,N'060',N'Metropolregion München'),
 (66,N'070',N'Metropolregion Nordwest'),
 (66,N'080',N'Metropolregion Nürnberg'),
 (66,N'090',N'Metropolregion Rhein-Neckar'),
 (66,N'100',N'Metropolregion Rhein-Ruhr'),
 (66,N'101',N'Metropole Ruhr'),
 (66,N'102',N'Metropolregion Rheinland'),
 (66,N'110',N'Metropolregion Stuttgart'),
 (66,N'111',N'Verband Region Stuttgart'),
 (66,N'999',N'keine Metropolregion'),
 (67,N'10',N'Grenzregion zu Belgien'),
 (67,N'20',N'Grenzregion zu Dänemark'),
 (67,N'30',N'Grenzregion zu Frankreich'),
 (67,N'40',N'Grenzregion zu Luxemburg'),
 (67,N'50',N'Grenzregion zu den Niederlanden'),
 (67,N'60',N'Grenzregion zu Österreich'),
 (67,N'70',N'Grenzregion zu Polen'),
 (67,N'80',N'Grenzregion zur Schweiz'),
 (67,N'90',N'Grenzregion zu Tschechien'),
 (67,N'99',N'keine Grenzregion');

DECLARE @RegionClassificationAudit TABLE
(
    RowsChecked bigint NOT NULL,
    InvalidWorksheetRows bigint NOT NULL,
    InvalidRegionTypeRows bigint NOT NULL,
    InvalidRegionSourceFieldRows bigint NOT NULL,
    InvalidMembershipStatusRows bigint NOT NULL,
    UnknownSourcePairRows bigint NOT NULL
);

INSERT @RegionClassificationAudit
SELECT COUNT_BIG(*),
       COALESCE(SUM(CASE WHEN r.BbsrRowId IS NULL THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0),
       COALESCE(SUM(CASE WHEN r.BbsrRowId IS NULL
                              OR (x.SourceWorksheetId = 66 AND x.RegionType <> 'Metropolregion')
                              OR (x.SourceWorksheetId = 67 AND x.RegionType <> 'Grenzregion')
                              OR x.SourceWorksheetId NOT IN (66, 67)
                         THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0),
       COALESCE(SUM(CASE WHEN r.BbsrRowId IS NULL
                              OR (x.SourceWorksheetId = 66 AND x.RegionSourceField <> 'KMR2025')
                              OR (x.SourceWorksheetId = 67 AND x.RegionSourceField <> 'KGN2024')
                              OR x.SourceWorksheetId NOT IN (66, 67)
                         THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0),
       COALESCE(SUM(CASE WHEN r.BbsrRowId IS NULL
                              OR x.MembershipStatus <> CASE
                                    WHEN x.SourceWorksheetId = 66
                                     AND CONVERT(varbinary(8000), r.col_c) = CONVERT(varbinary(8000), N'999')
                                     AND CONVERT(varbinary(8000), r.col_d) = CONVERT(varbinary(8000), N'keine Metropolregion')
                                        THEN 'NO_REGION'
                                    WHEN x.SourceWorksheetId = 67
                                     AND CONVERT(varbinary(8000), r.col_c) = CONVERT(varbinary(8000), N'99')
                                     AND CONVERT(varbinary(8000), r.col_d) = CONVERT(varbinary(8000), N'keine Grenzregion')
                                        THEN 'NO_REGION'
                                    WHEN x.SourceWorksheetId IN (66, 67)
                                        THEN 'MEMBER'
                                    ELSE 'UNKNOWN'
                                END
                         THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0),
       COALESCE(SUM(CASE WHEN r.BbsrRowId IS NOT NULL
                              AND x.SourceWorksheetId IN (66, 67)
                              AND p.SourceWorksheetId IS NULL
                         THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0)
FROM dbo.BbsrDistrictRegionMembership AS x
LEFT JOIN raw.BbsrRows AS r
  ON r.SourceFileId = x.SourceFileId
 AND r.SourceWorksheetId = x.SourceWorksheetId
 AND r.SourceRowNumber = x.SourceRowNumber
LEFT JOIN @ExpectedRegionPairs AS p
  ON p.SourceWorksheetId=x.SourceWorksheetId
 AND CONVERT(varbinary(8000),p.RegionCode)=CONVERT(varbinary(8000),r.col_c)
 AND CONVERT(varbinary(8000),p.RegionName)=CONVERT(varbinary(8000),r.col_d)
WHERE x.SourceFileId = @ExpectedSourceFileId;

SELECT RowsChecked, InvalidWorksheetRows, InvalidRegionTypeRows,
       InvalidRegionSourceFieldRows, InvalidMembershipStatusRows,
       UnknownSourcePairRows,
       CASE WHEN InvalidWorksheetRows = 0 AND InvalidRegionTypeRows = 0
                  AND InvalidRegionSourceFieldRows = 0 AND InvalidMembershipStatusRows = 0
                  AND UnknownSourcePairRows = 0
            THEN N'PASS' ELSE N'FAIL' END AS Status
FROM @RegionClassificationAudit;

SELECT @FailureCount += InvalidWorksheetRows + InvalidRegionTypeRows
                       + InvalidRegionSourceFieldRows + InvalidMembershipStatusRows
                       + UnknownSourcePairRows
FROM @RegionClassificationAudit;

SELECT N'STAGE05_FINAL' AS CheckId,
       @FailureCount AS FailureCount,
       CASE WHEN @FailureCount = 0 THEN N'PASS' ELSE N'FAIL' END AS Status;

IF @FailureCount <> 0
    THROW 51201, N'BBSR Stage 05 failed one or more live cardinality/key gates.', 1;
