/*
    BBSR Stage 10 targeted read-only verification.

    This script does not execute DDL or DML. It emits one machine-readable
    JSON result set and returns a nonzero SQLCMD exit code when any gate fails.
*/

USE [GermanyEVCharging];
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_WARNINGS ON;

DECLARE @ExpectedSourceFileId bigint = 5;
DECLARE @ExpectedSha256Hex varchar(64) =
    '083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525';
DECLARE @ExpectedSha256 varbinary(32) = CONVERT(varbinary(32), @ExpectedSha256Hex, 2);
DECLARE @RawObjectId int = OBJECT_ID(N'raw.BbsrRows', N'U');
DECLARE @MunicipalityObjectId int = OBJECT_ID(N'dbo.BbsrMunicipality', N'U');
DECLARE @DistrictObjectId int = OBJECT_ID(N'dbo.BbsrDistrict', N'U');
DECLARE @MembershipObjectId int = OBJECT_ID(N'dbo.BbsrDistrictRegionMembership', N'U');
DECLARE @ExecutionUtc datetime2(7) = SYSUTCDATETIME();

DECLARE @ExpectedWorksheets TABLE
(
    SourceFileId bigint NOT NULL,
    SourceWorksheetId bigint NOT NULL PRIMARY KEY,
    WorksheetName nvarchar(255) COLLATE Latin1_General_100_BIN2 NOT NULL,
    WorksheetOrdinal smallint NOT NULL,
    WorksheetKind varchar(20) COLLATE Latin1_General_100_BIN2 NOT NULL,
    ExpectedRows bigint NOT NULL
);

INSERT @ExpectedWorksheets
(
    SourceFileId, SourceWorksheetId, WorksheetName, WorksheetOrdinal,
    WorksheetKind, ExpectedRows
)
VALUES
    (5, 62, N'Nutzungshinweise', 1, 'Metadata', 14),
    (5, 63, N'Administrativ', 2, 'Data', 10951),
    (5, 64, N'Gemeindereferenz (inkl. Kreise)', 3, 'Data', 10951),
    (5, 65, N'Kreisreferenz', 4, 'Data', 402),
    (5, 66, N'Metropolregionen', 5, 'Data', 450),
    (5, 67, N'Grenzregionen', 6, 'Data', 410);

DECLARE @ExpectedTypedDistribution TABLE
(
    TableName sysname COLLATE Latin1_General_100_BIN2 NOT NULL,
    SourceFileId bigint NOT NULL,
    SourceWorksheetId bigint NOT NULL,
    ExpectedRows bigint NOT NULL,
    PRIMARY KEY (TableName, SourceFileId, SourceWorksheetId)
);

INSERT @ExpectedTypedDistribution (TableName, SourceFileId, SourceWorksheetId, ExpectedRows)
VALUES
    (N'BbsrMunicipality', 5, 64, 10949),
    (N'BbsrDistrict', 5, 65, 400),
    (N'BbsrDistrictRegionMembership', 5, 66, 448),
    (N'BbsrDistrictRegionMembership', 5, 67, 408);

DECLARE @ExpectedCanonicalFks TABLE
(
    ConstraintName sysname COLLATE Latin1_General_100_BIN2 NOT NULL PRIMARY KEY,
    ParentObjectId int NULL,
    ReferencedObjectId int NULL,
    ParentTableName sysname COLLATE Latin1_General_100_BIN2 NOT NULL
);

INSERT @ExpectedCanonicalFks (ConstraintName, ParentObjectId, ReferencedObjectId, ParentTableName)
VALUES
    (N'FK_BbsrMunicipality_RawCoordinate', @MunicipalityObjectId, @RawObjectId, N'BbsrMunicipality'),
    (N'FK_BbsrDistrict_RawCoordinate', @DistrictObjectId, @RawObjectId, N'BbsrDistrict'),
    (N'FK_BbsrDistrictRegionMembership_RawCoordinate', @MembershipObjectId, @RawObjectId, N'BbsrDistrictRegionMembership');

DECLARE @ExpectedFkColumns TABLE
(
    ConstraintName sysname COLLATE Latin1_General_100_BIN2 NOT NULL,
    ConstraintColumnId int NOT NULL,
    ParentColumnName sysname COLLATE Latin1_General_100_BIN2 NOT NULL,
    ReferencedColumnName sysname COLLATE Latin1_General_100_BIN2 NOT NULL,
    PRIMARY KEY (ConstraintName, ConstraintColumnId)
);

INSERT @ExpectedFkColumns
(
    ConstraintName, ConstraintColumnId, ParentColumnName, ReferencedColumnName
)
SELECT e.ConstraintName, n.ConstraintColumnId, n.ColumnName, n.ColumnName
FROM @ExpectedCanonicalFks AS e
CROSS JOIN
(
    VALUES
        (1, CONVERT(sysname, N'SourceFileId')),
        (2, CONVERT(sysname, N'SourceWorksheetId')),
        (3, CONVERT(sysname, N'SourceRowNumber'))
) AS n (ConstraintColumnId, ColumnName);

DECLARE @Failures TABLE
(
    CheckName sysname NOT NULL PRIMARY KEY,
    Details nvarchar(4000) NOT NULL
);

DECLARE @ServerName nvarchar(128) = CONVERT(nvarchar(128), SERVERPROPERTY(N'ServerName'));
DECLARE @MachineName nvarchar(128) = CONVERT(nvarchar(128), SERVERPROPERTY(N'MachineName'));
DECLARE @InstanceName nvarchar(128) = CONVERT(nvarchar(128), SERVERPROPERTY(N'InstanceName'));
DECLARE @DatabaseName sysname = DB_NAME();
DECLARE @LoginName nvarchar(128) = ORIGINAL_LOGIN();
DECLARE @NetTransport nvarchar(40);
SELECT @NetTransport = net_transport
FROM sys.dm_exec_connections
WHERE session_id = @@SPID;

IF @DatabaseName COLLATE Latin1_General_100_BIN2 <> N'GermanyEVCharging' COLLATE Latin1_General_100_BIN2
    INSERT @Failures VALUES (N'connection_database', N'Unexpected database.');
IF @ServerName COLLATE Latin1_General_100_BIN2 <> N'ws2025\SQLEXPRESS' COLLATE Latin1_General_100_BIN2
    INSERT @Failures VALUES (N'connection_server', N'Unexpected server.');
IF @MachineName COLLATE Latin1_General_100_BIN2 <> N'ws2025' COLLATE Latin1_General_100_BIN2
    INSERT @Failures VALUES (N'connection_machine', N'Unexpected machine.');
IF @InstanceName COLLATE Latin1_General_100_BIN2 <> N'SQLEXPRESS' COLLATE Latin1_General_100_BIN2
    INSERT @Failures VALUES (N'connection_instance', N'Unexpected SQL Server instance.');
IF @LoginName COLLATE Latin1_General_100_BIN2 <> N'ws2025\saeed' COLLATE Latin1_General_100_BIN2
    INSERT @Failures VALUES (N'connection_original_login', N'Unexpected ORIGINAL_LOGIN.');
IF @NetTransport IS NULL OR @NetTransport COLLATE Latin1_General_100_BIN2 <> N'Shared memory' COLLATE Latin1_General_100_BIN2
    INSERT @Failures VALUES (N'connection_transport', N'Connection is not local Shared Memory.');

DECLARE @SourceIdentityCount bigint;
DECLARE @ActualSourceSha256 varbinary(32);
DECLARE @ActualSourceSha256Hex varchar(64);
SELECT
    @SourceIdentityCount = COUNT_BIG(*),
    @ActualSourceSha256 = MAX(sf.SourceFileSha256),
    @ActualSourceSha256Hex = MAX(CONVERT(varchar(64), sf.SourceFileSha256, 2))
FROM ctl.SourceFiles AS sf
WHERE sf.SourceFileId = @ExpectedSourceFileId;

IF @SourceIdentityCount <> 1
   OR @ActualSourceSha256 <> @ExpectedSha256
   OR NOT EXISTS
   (
       SELECT 1
       FROM ctl.SourceFiles AS sf
       WHERE sf.SourceFileId = @ExpectedSourceFileId
         AND sf.SourceSystemCode COLLATE Latin1_General_100_BIN2 = 'BBSR' COLLATE Latin1_General_100_BIN2
         AND sf.SourceFileName COLLATE Latin1_General_100_BIN2 = N'raumgliederungen-referenzen-2025.xlsx' COLLATE Latin1_General_100_BIN2
         AND sf.SourceFileSha256 = @ExpectedSha256
   )
    INSERT @Failures VALUES (N'source_identity_sha256', N'Approved source identity or SHA-256 does not match.');

DECLARE @ActualWorksheets TABLE
(
    SourceFileId bigint NOT NULL,
    SourceWorksheetId bigint NOT NULL,
    WorksheetName nvarchar(255) COLLATE Latin1_General_100_BIN2 NULL,
    WorksheetOrdinal smallint NULL,
    WorksheetKind varchar(20) COLLATE Latin1_General_100_BIN2 NULL,
    ReportedRowCount bigint NULL
);

INSERT @ActualWorksheets
SELECT SourceFileId, SourceWorksheetId, WorksheetName, WorksheetOrdinal,
       WorksheetKind, ReportedRowCount
FROM ctl.SourceWorksheets
WHERE SourceFileId = @ExpectedSourceFileId;

IF EXISTS
(
    SELECT SourceWorksheetId,
           WorksheetName COLLATE Latin1_General_100_BIN2,
           WorksheetOrdinal,
           WorksheetKind COLLATE Latin1_General_100_BIN2,
           ExpectedRows
    FROM @ExpectedWorksheets
    EXCEPT
    SELECT SourceWorksheetId,
           WorksheetName COLLATE Latin1_General_100_BIN2,
           WorksheetOrdinal,
           WorksheetKind COLLATE Latin1_General_100_BIN2,
           ReportedRowCount
    FROM @ActualWorksheets
)
OR EXISTS
(
    SELECT SourceWorksheetId,
           WorksheetName COLLATE Latin1_General_100_BIN2,
           WorksheetOrdinal,
           WorksheetKind COLLATE Latin1_General_100_BIN2,
           ReportedRowCount
    FROM @ActualWorksheets
    EXCEPT
    SELECT SourceWorksheetId,
           WorksheetName COLLATE Latin1_General_100_BIN2,
           WorksheetOrdinal,
           WorksheetKind COLLATE Latin1_General_100_BIN2,
           ExpectedRows
    FROM @ExpectedWorksheets
)
    INSERT @Failures VALUES (N'source_worksheet_catalog', N'Unexpected ctl.SourceWorksheets catalog.');

DECLARE @RawRows bigint;
DECLARE @RawDataRows bigint;
SELECT
    @RawRows = COUNT_BIG(*),
    @RawDataRows = COALESCE(SUM(CASE WHEN SourceRowKind COLLATE Latin1_General_100_BIN2 = 'Data' COLLATE Latin1_General_100_BIN2 THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0)
FROM raw.BbsrRows
WHERE SourceFileId = @ExpectedSourceFileId;

IF @RawRows <> 23178 OR @RawDataRows <> 23154
    INSERT @Failures VALUES (N'raw_counts', N'RAW counts differ from 23178 retained / 23154 Data.');

DECLARE @TypedCounts TABLE
(
    TableName sysname COLLATE Latin1_General_100_BIN2 NOT NULL PRIMARY KEY,
    ActualRows bigint NOT NULL
);

INSERT @TypedCounts (TableName, ActualRows)
VALUES
    (N'BbsrMunicipality', (SELECT COUNT_BIG(*) FROM dbo.BbsrMunicipality)),
    (N'BbsrDistrict', (SELECT COUNT_BIG(*) FROM dbo.BbsrDistrict)),
    (N'BbsrDistrictRegionMembership', (SELECT COUNT_BIG(*) FROM dbo.BbsrDistrictRegionMembership));

DECLARE @ActualTypedDistribution TABLE
(
    TableName sysname COLLATE Latin1_General_100_BIN2 NOT NULL,
    SourceFileId bigint NULL,
    SourceWorksheetId bigint NULL,
    ActualRows bigint NOT NULL
);

INSERT @ActualTypedDistribution (TableName, SourceFileId, SourceWorksheetId, ActualRows)
SELECT N'BbsrMunicipality', SourceFileId, SourceWorksheetId, COUNT_BIG(*)
FROM dbo.BbsrMunicipality
GROUP BY SourceFileId, SourceWorksheetId
UNION ALL
SELECT N'BbsrDistrict', SourceFileId, SourceWorksheetId, COUNT_BIG(*)
FROM dbo.BbsrDistrict
GROUP BY SourceFileId, SourceWorksheetId
UNION ALL
SELECT N'BbsrDistrictRegionMembership', SourceFileId, SourceWorksheetId, COUNT_BIG(*)
FROM dbo.BbsrDistrictRegionMembership
GROUP BY SourceFileId, SourceWorksheetId;

IF EXISTS
(
    SELECT TableName COLLATE Latin1_General_100_BIN2, SourceFileId, SourceWorksheetId, ExpectedRows
    FROM @ExpectedTypedDistribution
    EXCEPT
    SELECT TableName COLLATE Latin1_General_100_BIN2, SourceFileId, SourceWorksheetId, ActualRows
    FROM @ActualTypedDistribution
)
OR EXISTS
(
    SELECT TableName COLLATE Latin1_General_100_BIN2, SourceFileId, SourceWorksheetId, ActualRows
    FROM @ActualTypedDistribution
    EXCEPT
    SELECT TableName COLLATE Latin1_General_100_BIN2, SourceFileId, SourceWorksheetId, ExpectedRows
    FROM @ExpectedTypedDistribution
)
    INSERT @Failures VALUES (N'typed_worksheet_distribution', N'Typed source worksheet distribution differs from approved counts.');

IF EXISTS
(
    SELECT TableName
    FROM @TypedCounts
    WHERE (TableName COLLATE Latin1_General_100_BIN2 = N'BbsrMunicipality' COLLATE Latin1_General_100_BIN2 AND ActualRows <> 10949)
       OR (TableName COLLATE Latin1_General_100_BIN2 = N'BbsrDistrict' COLLATE Latin1_General_100_BIN2 AND ActualRows <> 400)
       OR (TableName COLLATE Latin1_General_100_BIN2 = N'BbsrDistrictRegionMembership' COLLATE Latin1_General_100_BIN2 AND ActualRows <> 856)
)
    INSERT @Failures VALUES (N'typed_counts', N'Typed table counts differ from 10949 / 400 / 856.');

DECLARE @Orphans TABLE
(
    TableName sysname COLLATE Latin1_General_100_BIN2 NOT NULL PRIMARY KEY,
    MissingOrNonDataRows bigint NOT NULL
);

INSERT @Orphans (TableName, MissingOrNonDataRows)
SELECT N'BbsrMunicipality', COUNT_BIG(*)
FROM dbo.BbsrMunicipality AS t
LEFT JOIN raw.BbsrRows AS r
  ON r.SourceFileId = t.SourceFileId
 AND r.SourceWorksheetId = t.SourceWorksheetId
 AND r.SourceRowNumber = t.SourceRowNumber
WHERE r.BbsrRowId IS NULL OR r.SourceRowKind COLLATE Latin1_General_100_BIN2 <> 'Data' COLLATE Latin1_General_100_BIN2
UNION ALL
SELECT N'BbsrDistrict', COUNT_BIG(*)
FROM dbo.BbsrDistrict AS t
LEFT JOIN raw.BbsrRows AS r
  ON r.SourceFileId = t.SourceFileId
 AND r.SourceWorksheetId = t.SourceWorksheetId
 AND r.SourceRowNumber = t.SourceRowNumber
WHERE r.BbsrRowId IS NULL OR r.SourceRowKind COLLATE Latin1_General_100_BIN2 <> 'Data' COLLATE Latin1_General_100_BIN2
UNION ALL
SELECT N'BbsrDistrictRegionMembership', COUNT_BIG(*)
FROM dbo.BbsrDistrictRegionMembership AS t
LEFT JOIN raw.BbsrRows AS r
  ON r.SourceFileId = t.SourceFileId
 AND r.SourceWorksheetId = t.SourceWorksheetId
 AND r.SourceRowNumber = t.SourceRowNumber
WHERE r.BbsrRowId IS NULL OR r.SourceRowKind COLLATE Latin1_General_100_BIN2 <> 'Data' COLLATE Latin1_General_100_BIN2;

IF EXISTS (SELECT 1 FROM @Orphans WHERE MissingOrNonDataRows <> 0)
    INSERT @Failures VALUES (N'canonical_raw_orphans', N'Canonical typed coordinates have missing or non-Data RAW parents.');

IF EXISTS
(
    SELECT SourceFileId, SourceWorksheetId, SourceRowNumber
    FROM dbo.BbsrMunicipality
    GROUP BY SourceFileId, SourceWorksheetId, SourceRowNumber
    HAVING COUNT_BIG(*) > 1
    UNION ALL
    SELECT SourceFileId, SourceWorksheetId, SourceRowNumber
    FROM dbo.BbsrDistrict
    GROUP BY SourceFileId, SourceWorksheetId, SourceRowNumber
    HAVING COUNT_BIG(*) > 1
    UNION ALL
    SELECT SourceFileId, SourceWorksheetId, SourceRowNumber
    FROM dbo.BbsrDistrictRegionMembership
    GROUP BY SourceFileId, SourceWorksheetId, SourceRowNumber
    HAVING COUNT_BIG(*) > 1
)
    INSERT @Failures VALUES (N'typed_duplicate_coordinates', N'Duplicate typed canonical coordinates exist.');

IF EXISTS
(
    SELECT 1
    FROM raw.BbsrRows
    WHERE SourceFileId = @ExpectedSourceFileId
    GROUP BY SourceFileId, SourceWorksheetId, SourceRowNumber
    HAVING COUNT_BIG(*) > 1
)
    INSERT @Failures VALUES (N'raw_duplicate_coordinates', N'Duplicate RAW coordinates exist.');

DECLARE @DuplicateAudit TABLE
(
    TableName sysname COLLATE Latin1_General_100_BIN2 NOT NULL PRIMARY KEY,
    DuplicateCoordinateGroups bigint NOT NULL,
    DuplicateRows bigint NOT NULL
);

INSERT @DuplicateAudit (TableName, DuplicateCoordinateGroups, DuplicateRows)
SELECT N'BbsrMunicipality',
       COUNT_BIG(*),
       COALESCE(SUM(DuplicateCount), 0)
FROM
(
    SELECT SourceFileId, SourceWorksheetId, SourceRowNumber,
           COUNT_BIG(*) AS DuplicateCount
    FROM dbo.BbsrMunicipality
    GROUP BY SourceFileId, SourceWorksheetId, SourceRowNumber
    HAVING COUNT_BIG(*) > 1
) AS municipality_duplicates;

INSERT @DuplicateAudit (TableName, DuplicateCoordinateGroups, DuplicateRows)
SELECT N'BbsrDistrict',
       COUNT_BIG(*),
       COALESCE(SUM(DuplicateCount), 0)
FROM
(
    SELECT SourceFileId, SourceWorksheetId, SourceRowNumber,
           COUNT_BIG(*) AS DuplicateCount
    FROM dbo.BbsrDistrict
    GROUP BY SourceFileId, SourceWorksheetId, SourceRowNumber
    HAVING COUNT_BIG(*) > 1
) AS district_duplicates;

INSERT @DuplicateAudit (TableName, DuplicateCoordinateGroups, DuplicateRows)
SELECT N'BbsrDistrictRegionMembership',
       COUNT_BIG(*),
       COALESCE(SUM(DuplicateCount), 0)
FROM
(
    SELECT SourceFileId, SourceWorksheetId, SourceRowNumber,
           COUNT_BIG(*) AS DuplicateCount
    FROM dbo.BbsrDistrictRegionMembership
    GROUP BY SourceFileId, SourceWorksheetId, SourceRowNumber
    HAVING COUNT_BIG(*) > 1
) AS membership_duplicates;

INSERT @DuplicateAudit (TableName, DuplicateCoordinateGroups, DuplicateRows)
SELECT N'raw.BbsrRows',
       COUNT_BIG(*),
       COALESCE(SUM(DuplicateCount), 0)
FROM
(
    SELECT SourceFileId, SourceWorksheetId, SourceRowNumber,
           COUNT_BIG(*) AS DuplicateCount
    FROM raw.BbsrRows
    WHERE SourceFileId = @ExpectedSourceFileId
    GROUP BY SourceFileId, SourceWorksheetId, SourceRowNumber
    HAVING COUNT_BIG(*) > 1
) AS raw_duplicates;

DECLARE @RelevantForeignKeys TABLE
(
    ForeignKeyName sysname COLLATE Latin1_General_100_BIN2 NOT NULL PRIMARY KEY,
    ParentSchemaName sysname COLLATE Latin1_General_100_BIN2 NOT NULL,
    ParentTableName sysname COLLATE Latin1_General_100_BIN2 NOT NULL,
    ReferencedSchemaName sysname COLLATE Latin1_General_100_BIN2 NOT NULL,
    ReferencedTableName sysname COLLATE Latin1_General_100_BIN2 NOT NULL,
    IsDisabled bit NOT NULL,
    IsNotTrusted bit NOT NULL,
    IsNotForReplication bit NOT NULL,
    DeleteAction tinyint NOT NULL,
    UpdateAction tinyint NOT NULL,
    DeleteActionName nvarchar(60) NOT NULL,
    UpdateActionName nvarchar(60) NOT NULL
);

INSERT @RelevantForeignKeys
(
    ForeignKeyName, ParentSchemaName, ParentTableName,
    ReferencedSchemaName, ReferencedTableName, IsDisabled,
    IsNotTrusted, IsNotForReplication, DeleteAction, UpdateAction,
    DeleteActionName, UpdateActionName
)
SELECT fk.name, ps.name, po.name, rs.name, ro.name,
       fk.is_disabled, fk.is_not_trusted, fk.is_not_for_replication,
       fk.delete_referential_action, fk.update_referential_action,
       CASE fk.delete_referential_action
           WHEN 0 THEN N'NO_ACTION'
           WHEN 1 THEN N'CASCADE'
           WHEN 2 THEN N'SET_NULL'
           WHEN 3 THEN N'SET_DEFAULT'
           ELSE N'UNKNOWN'
       END,
       CASE fk.update_referential_action
           WHEN 0 THEN N'NO_ACTION'
           WHEN 1 THEN N'CASCADE'
           WHEN 2 THEN N'SET_NULL'
           WHEN 3 THEN N'SET_DEFAULT'
           ELSE N'UNKNOWN'
       END
FROM sys.foreign_keys AS fk
INNER JOIN sys.objects AS po ON po.object_id = fk.parent_object_id
INNER JOIN sys.schemas AS ps ON ps.schema_id = po.schema_id
INNER JOIN sys.objects AS ro ON ro.object_id = fk.referenced_object_id
INNER JOIN sys.schemas AS rs ON rs.schema_id = ro.schema_id
WHERE fk.parent_object_id IN (@MunicipalityObjectId, @DistrictObjectId, @MembershipObjectId)
   OR fk.referenced_object_id = @RawObjectId;

IF EXISTS
(
    SELECT 1 FROM @RelevantForeignKeys
    WHERE IsDisabled <> 0 OR IsNotTrusted <> 0
)
    INSERT @Failures VALUES (N'relevant_fk_trust', N'An existing relevant FK is disabled or untrusted.');

DECLARE @ActualCanonicalFkColumns TABLE
(
    ConstraintName sysname COLLATE Latin1_General_100_BIN2 NOT NULL,
    ConstraintColumnId int NOT NULL,
    ParentColumnName sysname COLLATE Latin1_General_100_BIN2 NOT NULL,
    ReferencedColumnName sysname COLLATE Latin1_General_100_BIN2 NOT NULL
);

INSERT @ActualCanonicalFkColumns
(
    ConstraintName, ConstraintColumnId, ParentColumnName, ReferencedColumnName
)
SELECT fk.name, fkc.constraint_column_id, pc.name, rc.name
FROM sys.foreign_keys AS fk
INNER JOIN @ExpectedCanonicalFks AS e
  ON e.ConstraintName COLLATE Latin1_General_100_BIN2 = fk.name COLLATE Latin1_General_100_BIN2
INNER JOIN sys.foreign_key_columns AS fkc ON fkc.constraint_object_id = fk.object_id
INNER JOIN sys.columns AS pc
  ON pc.object_id = fkc.parent_object_id
 AND pc.column_id = fkc.parent_column_id
INNER JOIN sys.columns AS rc
  ON rc.object_id = fkc.referenced_object_id
 AND rc.column_id = fkc.referenced_column_id;

IF EXISTS
(
    SELECT e.ConstraintName
    FROM @ExpectedCanonicalFks AS e
    LEFT JOIN sys.foreign_keys AS fk
      ON fk.name COLLATE Latin1_General_100_BIN2 = e.ConstraintName COLLATE Latin1_General_100_BIN2
    OUTER APPLY
    (
        SELECT COUNT_BIG(*) AS MappingCount
        FROM sys.foreign_key_columns AS fkc
        WHERE fkc.constraint_object_id = fk.object_id
    ) AS mappings
    WHERE fk.object_id IS NULL
       OR fk.parent_object_id <> e.ParentObjectId
       OR fk.referenced_object_id <> e.ReferencedObjectId
       OR fk.is_disabled <> 0
       OR fk.is_not_trusted <> 0
       OR fk.is_not_for_replication <> 0
       OR fk.delete_referential_action <> 0
       OR fk.update_referential_action <> 0
       OR mappings.MappingCount <> 3
)
    INSERT @Failures VALUES (N'canonical_fk_metadata', N'One or more canonical FKs are missing or have incorrect metadata.');

IF EXISTS
(
    SELECT ConstraintName COLLATE Latin1_General_100_BIN2,
           ConstraintColumnId,
           ParentColumnName COLLATE Latin1_General_100_BIN2,
           ReferencedColumnName COLLATE Latin1_General_100_BIN2
    FROM @ExpectedFkColumns
    EXCEPT
    SELECT ConstraintName COLLATE Latin1_General_100_BIN2,
           ConstraintColumnId,
           ParentColumnName COLLATE Latin1_General_100_BIN2,
           ReferencedColumnName COLLATE Latin1_General_100_BIN2
    FROM @ActualCanonicalFkColumns
)
OR EXISTS
(
    SELECT ConstraintName COLLATE Latin1_General_100_BIN2,
           ConstraintColumnId,
           ParentColumnName COLLATE Latin1_General_100_BIN2,
           ReferencedColumnName COLLATE Latin1_General_100_BIN2
    FROM @ActualCanonicalFkColumns
    EXCEPT
    SELECT ConstraintName COLLATE Latin1_General_100_BIN2,
           ConstraintColumnId,
           ParentColumnName COLLATE Latin1_General_100_BIN2,
           ReferencedColumnName COLLATE Latin1_General_100_BIN2
    FROM @ExpectedFkColumns
)
    INSERT @Failures VALUES (N'canonical_fk_columns', N'Canonical FK column mappings are not exact.');

DECLARE @CanonicalFkCount int =
(
    SELECT COUNT(*)
    FROM sys.foreign_keys AS fk
    INNER JOIN @ExpectedCanonicalFks AS e
      ON e.ConstraintName COLLATE Latin1_General_100_BIN2 = fk.name COLLATE Latin1_General_100_BIN2
    WHERE fk.parent_object_id = e.ParentObjectId
      AND fk.referenced_object_id = e.ReferencedObjectId
);

IF @CanonicalFkCount <> 3
    INSERT @Failures VALUES (N'canonical_fk_count', N'Expected exactly three canonical BBSR RAW FKs.');

DECLARE @Status nvarchar(10) = CASE WHEN EXISTS (SELECT 1 FROM @Failures) THEN N'FAIL' ELSE N'PASS' END;

SELECT
(
    SELECT
        N'BBSR_STAGE10_READONLY_VERIFICATION' AS ReportType,
        @Status AS Status,
        @ExecutionUtc AS ExecutionUtc,
        @DatabaseName AS DatabaseName,
        @ServerName AS ServerName,
        @MachineName AS MachineName,
        @InstanceName AS InstanceName,
        @LoginName AS OriginalLogin,
        @NetTransport AS NetTransport,
        @ExpectedSha256Hex AS ExpectedSourceSha256,
        @ActualSourceSha256Hex AS ActualSourceSha256,
        @RawRows AS RawRows,
        @RawDataRows AS RawDataRows,
        JSON_QUERY((SELECT TableName, ActualRows FROM @TypedCounts ORDER BY TableName FOR JSON PATH)) AS TypedCounts,
        JSON_QUERY((SELECT TableName, SourceFileId, SourceWorksheetId, ActualRows FROM @ActualTypedDistribution ORDER BY TableName, SourceFileId, SourceWorksheetId FOR JSON PATH)) AS TypedWorksheetDistribution,
        JSON_QUERY((SELECT * FROM @ActualWorksheets ORDER BY SourceWorksheetId FOR JSON PATH)) AS SourceWorksheetCatalog,
        JSON_QUERY((SELECT * FROM @RelevantForeignKeys ORDER BY ForeignKeyName FOR JSON PATH)) AS RelevantForeignKeys,
        JSON_QUERY((SELECT * FROM @Orphans ORDER BY TableName FOR JSON PATH)) AS OrphanAudit,
        JSON_QUERY((SELECT * FROM @DuplicateAudit ORDER BY TableName FOR JSON PATH)) AS DuplicateAudit,
        JSON_QUERY((
            SELECT e.ConstraintName,
                   ps.name AS ParentSchemaName,
                   po.name AS ParentTableName,
                   rs.name AS ReferencedSchemaName,
                   ro.name AS ReferencedTableName,
                   CONVERT(bit, CASE WHEN fk.is_disabled = 0 THEN 1 ELSE 0 END) AS Enabled,
                   CONVERT(bit, CASE WHEN fk.is_not_trusted = 0 THEN 1 ELSE 0 END) AS Trusted,
                   fk.is_disabled AS IsDisabled,
                   fk.is_not_trusted AS IsNotTrusted,
                   fk.is_not_for_replication AS IsNotForReplication,
                   fk.delete_referential_action AS DeleteAction,
                   fk.update_referential_action AS UpdateAction,
                   CASE fk.delete_referential_action
                       WHEN 0 THEN N'NO_ACTION'
                       WHEN 1 THEN N'CASCADE'
                       WHEN 2 THEN N'SET_NULL'
                       WHEN 3 THEN N'SET_DEFAULT'
                       ELSE N'UNKNOWN'
                   END AS DeleteActionName,
                   CASE fk.update_referential_action
                       WHEN 0 THEN N'NO_ACTION'
                       WHEN 1 THEN N'CASCADE'
                       WHEN 2 THEN N'SET_NULL'
                       WHEN 3 THEN N'SET_DEFAULT'
                       ELSE N'UNKNOWN'
                   END AS UpdateActionName,
                   fkc.constraint_column_id AS MappingOrdinal,
                   pc.name AS ParentColumnName,
                   rc.name AS ReferencedColumnName
            FROM @ExpectedCanonicalFks AS e
             LEFT JOIN sys.foreign_keys AS fk
               ON fk.name COLLATE Latin1_General_100_BIN2 = e.ConstraintName COLLATE Latin1_General_100_BIN2
            LEFT JOIN sys.objects AS po ON po.object_id = fk.parent_object_id
            LEFT JOIN sys.schemas AS ps ON ps.schema_id = po.schema_id
            LEFT JOIN sys.objects AS ro ON ro.object_id = fk.referenced_object_id
            LEFT JOIN sys.schemas AS rs ON rs.schema_id = ro.schema_id
            LEFT JOIN sys.foreign_key_columns AS fkc ON fkc.constraint_object_id = fk.object_id
            LEFT JOIN sys.columns AS pc
              ON pc.object_id = fkc.parent_object_id
             AND pc.column_id = fkc.parent_column_id
            LEFT JOIN sys.columns AS rc
              ON rc.object_id = fkc.referenced_object_id
             AND rc.column_id = fkc.referenced_column_id
            ORDER BY e.ConstraintName, fkc.constraint_column_id
            FOR JSON PATH, INCLUDE_NULL_VALUES
        )) AS CanonicalForeignKeyMappings,
        JSON_QUERY((SELECT DISTINCT fk.name AS ForeignKeyName,
                           fk.is_disabled AS IsDisabled,
                           fk.is_not_trusted AS IsNotTrusted,
                           fk.is_not_for_replication AS IsNotForReplication,
                           fk.delete_referential_action AS DeleteAction,
                           fk.update_referential_action AS UpdateAction
                    FROM sys.foreign_keys AS fk
                     INNER JOIN @ExpectedCanonicalFks AS e
                       ON e.ConstraintName COLLATE Latin1_General_100_BIN2 = fk.name COLLATE Latin1_General_100_BIN2
                    ORDER BY fk.name
                    FOR JSON PATH)) AS CanonicalForeignKeys,
        JSON_QUERY((SELECT * FROM @Failures ORDER BY CheckName FOR JSON PATH)) AS Failures,
        CONVERT(bit, CASE WHEN @Status COLLATE Latin1_General_100_BIN2 = N'PASS' COLLATE Latin1_General_100_BIN2 THEN 1 ELSE 0 END) AS ReadOnlyChecksPassed
    FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
) AS VerificationReport;

IF @Status COLLATE Latin1_General_100_BIN2 <> N'PASS' COLLATE Latin1_General_100_BIN2
    THROW 51500, N'BBSR Stage 10 read-only verification failed.', 1;
