/*
    BBSR Stage 10 — add the three canonical RAW-coordinate foreign keys.

    Target: GermanyEVCharging on ws2025\SQLEXPRESS
    Approved login: ws2025\saeed
    Approved source: SourceFileId = 5
    Approved SHA-256: 083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525

    This migration is deliberately limited to the three named foreign keys.
    It does not rebuild or reload RAW, create analytical tables, change ctl,
    change column definitions, or perform persistent-table DML. All gates and
    the DDL execute in one explicit transaction and the transaction commits
    only after the post-DDL metadata and data checks pass.
*/

USE [GermanyEVCharging];
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_WARNINGS ON;

DECLARE @ExpectedSourceFileId bigint = 5;
DECLARE @ExpectedSha256Hex varchar(64) =
    '083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525';
DECLARE @ExpectedSha256 varbinary(32) = CONVERT(varbinary(32), @ExpectedSha256Hex, 2);
DECLARE @ExpectedDatabase sysname = N'GermanyEVCharging';
DECLARE @ExpectedServer nvarchar(128) = N'WS2025\SQLEXPRESS';
DECLARE @ExpectedMachine nvarchar(128) = N'WS2025';
DECLARE @ExpectedInstance nvarchar(128) = N'SQLEXPRESS';
DECLARE @ExpectedLogin nvarchar(128) = N'WS2025\SAEED';

DECLARE @RawObjectId int = OBJECT_ID(N'raw.BbsrRows', N'U');
DECLARE @MunicipalityObjectId int = OBJECT_ID(N'dbo.BbsrMunicipality', N'U');
DECLARE @DistrictObjectId int = OBJECT_ID(N'dbo.BbsrDistrict', N'U');
DECLARE @MembershipObjectId int = OBJECT_ID(N'dbo.BbsrDistrictRegionMembership', N'U');

DECLARE @BeforeRawRows bigint;
DECLARE @BeforeRawDataRows bigint;
DECLARE @BeforeMunicipalityRows bigint;
DECLARE @BeforeDistrictRows bigint;
DECLARE @BeforeMembershipRows bigint;
DECLARE @AfterRawRows bigint;
DECLARE @AfterRawDataRows bigint;
DECLARE @AfterMunicipalityRows bigint;
DECLARE @AfterDistrictRows bigint;
DECLARE @AfterMembershipRows bigint;
DECLARE @SourceIdentityRows bigint;
DECLARE @SourceIdentityRowsAfter bigint;
DECLARE @CommitUtc datetime2(7);

DECLARE @ExpectedWorksheets TABLE
(
    SourceFileId bigint NOT NULL,
    SourceWorksheetId bigint NOT NULL PRIMARY KEY,
    WorksheetName nvarchar(255) COLLATE Latin1_General_100_BIN2 NOT NULL,
    WorksheetOrdinal smallint NOT NULL,
    WorksheetKind varchar(20) NOT NULL,
    ExpectedRetainedRows bigint NOT NULL,
    ExpectedFirstUsedRowNumber int NOT NULL,
    ExpectedLastUsedRowNumber int NOT NULL,
    ExpectedDataRows bigint NOT NULL,
    ExpectedWidth smallint NOT NULL
);

INSERT @ExpectedWorksheets
(
    SourceFileId, SourceWorksheetId, WorksheetName, WorksheetOrdinal,
    WorksheetKind, ExpectedRetainedRows, ExpectedFirstUsedRowNumber,
    ExpectedLastUsedRowNumber, ExpectedDataRows, ExpectedWidth
)
VALUES
    (5, 62, N'Nutzungshinweise', 1, 'Metadata', 14, 1, 14, 0, 1),
    (5, 63, N'Administrativ', 2, 'Data', 10951, 1, 10951, 10949, 16),
    (5, 64, N'Gemeindereferenz (inkl. Kreise)', 3, 'Data', 10951, 1, 10951, 10949, 150),
    (5, 65, N'Kreisreferenz', 4, 'Data', 402, 1, 402, 400, 76),
    (5, 66, N'Metropolregionen', 5, 'Data', 450, 1, 450, 448, 4),
    (5, 67, N'Grenzregionen', 6, 'Data', 410, 1, 410, 408, 4);

DECLARE @ExpectedTypedDistribution TABLE
(
    TableName sysname NOT NULL,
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

DECLARE @ExpectedCoordinateColumns TABLE
(
    SchemaName sysname NOT NULL,
    TableName sysname NOT NULL,
    ColumnName sysname NOT NULL,
    ExpectedSystemType sysname NOT NULL,
    ExpectedMaxLengthBytes smallint NOT NULL,
    ExpectedPrecision tinyint NOT NULL,
    ExpectedScale tinyint NOT NULL,
    ExpectedNullable bit NOT NULL,
    PRIMARY KEY (SchemaName, TableName, ColumnName)
);

INSERT @ExpectedCoordinateColumns
(
    SchemaName, TableName, ColumnName, ExpectedSystemType,
    ExpectedMaxLengthBytes, ExpectedPrecision, ExpectedScale, ExpectedNullable
)
VALUES
    (N'raw', N'BbsrRows', N'SourceFileId', N'bigint', 8, 19, 0, 0),
    (N'raw', N'BbsrRows', N'SourceWorksheetId', N'bigint', 8, 19, 0, 0),
    (N'raw', N'BbsrRows', N'SourceRowNumber', N'int', 4, 10, 0, 0),
    (N'dbo', N'BbsrMunicipality', N'SourceFileId', N'bigint', 8, 19, 0, 0),
    (N'dbo', N'BbsrMunicipality', N'SourceWorksheetId', N'bigint', 8, 19, 0, 0),
    (N'dbo', N'BbsrMunicipality', N'SourceRowNumber', N'int', 4, 10, 0, 0),
    (N'dbo', N'BbsrDistrict', N'SourceFileId', N'bigint', 8, 19, 0, 0),
    (N'dbo', N'BbsrDistrict', N'SourceWorksheetId', N'bigint', 8, 19, 0, 0),
    (N'dbo', N'BbsrDistrict', N'SourceRowNumber', N'int', 4, 10, 0, 0),
    (N'dbo', N'BbsrDistrictRegionMembership', N'SourceFileId', N'bigint', 8, 19, 0, 0),
    (N'dbo', N'BbsrDistrictRegionMembership', N'SourceWorksheetId', N'bigint', 8, 19, 0, 0),
    (N'dbo', N'BbsrDistrictRegionMembership', N'SourceRowNumber', N'int', 4, 10, 0, 0);

DECLARE @ExpectedCanonicalFks TABLE
(
    ConstraintName sysname NOT NULL PRIMARY KEY,
    ParentObjectId int NULL,
    ReferencedObjectId int NULL,
    ParentTableName sysname NOT NULL
);

INSERT @ExpectedCanonicalFks (ConstraintName, ParentObjectId, ReferencedObjectId, ParentTableName)
VALUES
    (N'FK_BbsrMunicipality_RawCoordinate', @MunicipalityObjectId, @RawObjectId, N'BbsrMunicipality'),
    (N'FK_BbsrDistrict_RawCoordinate', @DistrictObjectId, @RawObjectId, N'BbsrDistrict'),
    (N'FK_BbsrDistrictRegionMembership_RawCoordinate', @MembershipObjectId, @RawObjectId, N'BbsrDistrictRegionMembership');

DECLARE @ExpectedFkColumns TABLE
(
    ConstraintName sysname NOT NULL,
    ConstraintColumnId int NOT NULL,
    ParentColumnName sysname NOT NULL,
    ReferencedColumnName sysname NOT NULL,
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

DECLARE @BeforeForeignKeys TABLE
(
    ForeignKeyName sysname NOT NULL,
    ParentSchemaName sysname NOT NULL,
    ParentTableName sysname NOT NULL,
    ReferencedSchemaName sysname NOT NULL,
    ReferencedTableName sysname NOT NULL,
    IsDisabled bit NOT NULL,
    IsNotTrusted bit NOT NULL,
    IsNotForReplication bit NOT NULL,
    DeleteAction tinyint NOT NULL,
    UpdateAction tinyint NOT NULL
);

DECLARE @AfterForeignKeys TABLE
(
    ForeignKeyName sysname NOT NULL,
    ParentSchemaName sysname NOT NULL,
    ParentTableName sysname NOT NULL,
    ReferencedSchemaName sysname NOT NULL,
    ReferencedTableName sysname NOT NULL,
    IsDisabled bit NOT NULL,
    IsNotTrusted bit NOT NULL,
    IsNotForReplication bit NOT NULL,
    DeleteAction tinyint NOT NULL,
    UpdateAction tinyint NOT NULL
);

BEGIN TRY
    BEGIN TRANSACTION;

    /* Deployment identity and local transport are fail-closed. */
    IF DB_NAME() COLLATE Latin1_General_100_BIN2 <> @ExpectedDatabase COLLATE Latin1_General_100_BIN2
        THROW 51400, N'BBSR Stage 10 requires database GermanyEVCharging.', 1;

    IF UPPER(CONVERT(nvarchar(128), SERVERPROPERTY(N'ServerName'))) COLLATE Latin1_General_100_BIN2
           <> @ExpectedServer COLLATE Latin1_General_100_BIN2
        THROW 51401, N'BBSR Stage 10 requires server ws2025\SQLEXPRESS.', 1;

    IF UPPER(CONVERT(nvarchar(128), SERVERPROPERTY(N'MachineName'))) COLLATE Latin1_General_100_BIN2
           <> @ExpectedMachine COLLATE Latin1_General_100_BIN2
        THROW 51402, N'BBSR Stage 10 requires local machine ws2025.', 1;

    IF UPPER(CONVERT(nvarchar(128), SERVERPROPERTY(N'InstanceName'))) COLLATE Latin1_General_100_BIN2
           <> @ExpectedInstance COLLATE Latin1_General_100_BIN2
        THROW 51403, N'BBSR Stage 10 requires SQLEXPRESS.', 1;

    IF UPPER(CONVERT(nvarchar(128), ORIGINAL_LOGIN())) COLLATE Latin1_General_100_BIN2
           <> @ExpectedLogin COLLATE Latin1_General_100_BIN2
        THROW 51404, N'BBSR Stage 10 requires ORIGINAL_LOGIN ws2025\saeed.', 1;

    DECLARE @NetTransport nvarchar(40);
    SELECT @NetTransport = net_transport
    FROM sys.dm_exec_connections
    WHERE session_id = @@SPID;

    IF @NetTransport IS NULL OR UPPER(@NetTransport) <> N'SHARED MEMORY'
        THROW 51405, N'BBSR Stage 10 requires local Shared Memory transport.', 1;

    /* Object existence is checked before any DDL. */
    IF @RawObjectId IS NULL
       OR @MunicipalityObjectId IS NULL
       OR @DistrictObjectId IS NULL
       OR @MembershipObjectId IS NULL
        THROW 51406, N'BBSR RAW or typed target objects are missing.', 1;

    /* Exact source identity and approved hash. */
    SELECT @SourceIdentityRows = COUNT_BIG(*)
    FROM ctl.SourceFiles AS sf
    WHERE sf.SourceFileId = @ExpectedSourceFileId
      AND sf.SourceSystemCode = 'BBSR'
      AND sf.SourceFileName = N'raumgliederungen-referenzen-2025.xlsx'
      AND sf.SourceFileSha256 = @ExpectedSha256;

    IF @SourceIdentityRows <> 1
        THROW 51407, N'Approved BBSR source identity or SHA-256 is not present exactly once.', 1;

    /* Exact worksheet catalog, including the actual SourceWorksheetId values. */
    IF (SELECT COUNT_BIG(*) FROM ctl.SourceWorksheets WHERE SourceFileId = @ExpectedSourceFileId) <> 6
        THROW 51408, N'Approved BBSR worksheet catalog does not contain exactly six rows.', 1;

    IF EXISTS
    (
        SELECT e.SourceWorksheetId
        FROM @ExpectedWorksheets AS e
        FULL OUTER JOIN
        (
            SELECT SourceFileId, SourceWorksheetId, WorksheetName, WorksheetOrdinal,
                   WorksheetKind, ReportedRowCount, FirstUsedRowNumber, LastUsedRowNumber
            FROM ctl.SourceWorksheets
            WHERE SourceFileId = @ExpectedSourceFileId
        ) AS sw
          ON sw.SourceFileId = e.SourceFileId
         AND sw.SourceWorksheetId = e.SourceWorksheetId
        WHERE e.SourceWorksheetId IS NULL
           OR sw.SourceWorksheetId IS NULL
           OR sw.WorksheetName COLLATE Latin1_General_100_BIN2
                <> e.WorksheetName COLLATE Latin1_General_100_BIN2
           OR sw.WorksheetOrdinal <> e.WorksheetOrdinal
           OR sw.WorksheetKind <> e.WorksheetKind
           OR sw.ReportedRowCount IS NULL
           OR sw.ReportedRowCount <> e.ExpectedRetainedRows
           OR sw.FirstUsedRowNumber IS NULL
           OR sw.FirstUsedRowNumber <> e.ExpectedFirstUsedRowNumber
           OR sw.LastUsedRowNumber IS NULL
           OR sw.LastUsedRowNumber <> e.ExpectedLastUsedRowNumber
    )
        THROW 51409, N'Approved BBSR worksheet catalog differs from ctl.SourceWorksheets.', 1;

    /* RAW cardinality, worksheet shape, and RAW coordinate uniqueness. */
    SELECT
        @BeforeRawRows = COUNT_BIG(*),
        @BeforeRawDataRows = COALESCE(SUM(CASE WHEN r.SourceRowKind = 'Data' THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0)
    FROM raw.BbsrRows AS r
    WHERE r.SourceFileId = @ExpectedSourceFileId;

    IF @BeforeRawRows <> 23178 OR @BeforeRawDataRows <> 23154
        THROW 51410, N'BBSR RAW row counts differ from the approved 23178/23154 evidence.', 1;

    IF EXISTS
    (
        SELECT e.SourceWorksheetId
        FROM @ExpectedWorksheets AS e
        LEFT JOIN
        (
            SELECT
                r.SourceWorksheetId,
                COUNT_BIG(*) AS RawRows,
                COALESCE(SUM(CASE WHEN r.SourceRowKind = 'Data' THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0) AS DataRows,
                MIN(r.SourceColumnCount) AS MinimumWidth,
                MAX(r.SourceColumnCount) AS MaximumWidth
            FROM raw.BbsrRows AS r
            WHERE r.SourceFileId = @ExpectedSourceFileId
            GROUP BY r.SourceWorksheetId
        ) AS a
          ON a.SourceWorksheetId = e.SourceWorksheetId
        WHERE a.SourceWorksheetId IS NULL
           OR a.RawRows <> e.ExpectedRetainedRows
           OR a.DataRows <> e.ExpectedDataRows
           OR a.MinimumWidth <> e.ExpectedWidth
           OR a.MaximumWidth <> e.ExpectedWidth
    )
        THROW 51411, N'BBSR RAW worksheet counts or widths differ from the approved evidence.', 1;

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
            OR r.SourceRowNumber < 1
            OR r.SourceRowKind IS NULL)
    )
        THROW 51412, N'BBSR RAW coordinate or worksheet lineage validation failed.', 1;

    IF EXISTS
    (
        SELECT r.SourceFileId, r.SourceWorksheetId, r.SourceRowNumber
        FROM raw.BbsrRows AS r
        WHERE r.SourceFileId = @ExpectedSourceFileId
        GROUP BY r.SourceFileId, r.SourceWorksheetId, r.SourceRowNumber
        HAVING COUNT_BIG(*) <> 1
    )
        THROW 51413, N'BBSR RAW coordinates are duplicated.', 1;

    /* Exact typed counts and worksheet distributions. */
    SELECT @BeforeMunicipalityRows = COUNT_BIG(*) FROM dbo.BbsrMunicipality;
    SELECT @BeforeDistrictRows = COUNT_BIG(*) FROM dbo.BbsrDistrict;
    SELECT @BeforeMembershipRows = COUNT_BIG(*) FROM dbo.BbsrDistrictRegionMembership;

    IF @BeforeMunicipalityRows <> 10949
       OR @BeforeDistrictRows <> 400
       OR @BeforeMembershipRows <> 856
        THROW 51414, N'BBSR typed table row counts differ from the approved evidence.', 1;

    DECLARE @ActualTypedDistribution TABLE
    (
        TableName sysname NOT NULL,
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
        SELECT TableName, SourceFileId, SourceWorksheetId, ExpectedRows
        FROM @ExpectedTypedDistribution
        EXCEPT
        SELECT TableName, SourceFileId, SourceWorksheetId, ActualRows
        FROM @ActualTypedDistribution
    )
    OR EXISTS
    (
        SELECT TableName, SourceFileId, SourceWorksheetId, ActualRows
        FROM @ActualTypedDistribution
        EXCEPT
        SELECT TableName, SourceFileId, SourceWorksheetId, ExpectedRows
        FROM @ExpectedTypedDistribution
    )
        THROW 51415, N'BBSR typed worksheet distribution differs from the approved evidence.', 1;

    IF EXISTS
    (
        SELECT 1 FROM dbo.BbsrMunicipality
        WHERE SourceFileId IS NULL OR SourceWorksheetId IS NULL OR SourceRowNumber IS NULL
           OR SourceFileId <> 5 OR SourceWorksheetId <> 64 OR SourceRowNumber < 1
        UNION ALL
        SELECT 1 FROM dbo.BbsrDistrict
        WHERE SourceFileId IS NULL OR SourceWorksheetId IS NULL OR SourceRowNumber IS NULL
           OR SourceFileId <> 5 OR SourceWorksheetId <> 65 OR SourceRowNumber < 1
        UNION ALL
        SELECT 1 FROM dbo.BbsrDistrictRegionMembership
        WHERE SourceFileId IS NULL OR SourceWorksheetId IS NULL OR SourceRowNumber IS NULL
           OR SourceFileId <> 5 OR SourceWorksheetId NOT IN (66, 67) OR SourceRowNumber < 1
    )
        THROW 51416, N'BBSR typed canonical coordinates contain NULL or invalid values.', 1;

    IF EXISTS
    (
        SELECT SourceFileId, SourceWorksheetId, SourceRowNumber
        FROM dbo.BbsrMunicipality
        GROUP BY SourceFileId, SourceWorksheetId, SourceRowNumber
        HAVING COUNT_BIG(*) <> 1
        UNION ALL
        SELECT SourceFileId, SourceWorksheetId, SourceRowNumber
        FROM dbo.BbsrDistrict
        GROUP BY SourceFileId, SourceWorksheetId, SourceRowNumber
        HAVING COUNT_BIG(*) <> 1
        UNION ALL
        SELECT SourceFileId, SourceWorksheetId, SourceRowNumber
        FROM dbo.BbsrDistrictRegionMembership
        GROUP BY SourceFileId, SourceWorksheetId, SourceRowNumber
        HAVING COUNT_BIG(*) <> 1
    )
        THROW 51417, N'BBSR typed canonical coordinates are duplicated.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM
        (
            SELECT SourceFileId, SourceWorksheetId, SourceRowNumber FROM dbo.BbsrMunicipality
            UNION ALL
            SELECT SourceFileId, SourceWorksheetId, SourceRowNumber FROM dbo.BbsrDistrict
            UNION ALL
            SELECT SourceFileId, SourceWorksheetId, SourceRowNumber FROM dbo.BbsrDistrictRegionMembership
        ) AS t
        LEFT JOIN raw.BbsrRows AS r
          ON r.SourceFileId = t.SourceFileId
         AND r.SourceWorksheetId = t.SourceWorksheetId
         AND r.SourceRowNumber = t.SourceRowNumber
        WHERE r.BbsrRowId IS NULL OR r.SourceRowKind <> 'Data'
    )
        THROW 51418, N'BBSR typed coordinates have a missing or non-Data RAW parent.', 1;

    /* Exact coordinate SQL types and nullability are part of the FK contract. */
    IF EXISTS
    (
        SELECT 1
        FROM @ExpectedCoordinateColumns AS e
        LEFT JOIN sys.objects AS o
          ON o.schema_id = SCHEMA_ID(e.SchemaName)
         AND o.name = e.TableName
         AND o.type = 'U'
        LEFT JOIN sys.columns AS c
          ON c.object_id = o.object_id
         AND c.name = e.ColumnName
        LEFT JOIN sys.types AS ty
          ON ty.user_type_id = c.user_type_id
        WHERE c.object_id IS NULL
           OR ty.name <> e.ExpectedSystemType
           OR c.max_length <> e.ExpectedMaxLengthBytes
           OR c.precision <> e.ExpectedPrecision
           OR c.scale <> e.ExpectedScale
           OR c.is_nullable <> e.ExpectedNullable
           OR c.is_computed <> 0
    )
        THROW 51419, N'BBSR coordinate SQL types or nullability differ from the approved contract.', 1;

    /* The existing RAW parent key must be the named active unfiltered UQ. */
    DECLARE @RawKeyIndexId int;
    DECLARE @RawKeyConstraintObjectId int;

    SELECT
        @RawKeyIndexId = i.index_id,
        @RawKeyConstraintObjectId = kc.object_id
    FROM sys.key_constraints AS kc
    INNER JOIN sys.indexes AS i
      ON i.object_id = kc.parent_object_id
     AND i.index_id = kc.unique_index_id
    WHERE kc.parent_object_id = @RawObjectId
      AND kc.name = N'UQ_raw_BbsrRows_SourceCoordinate'
      AND kc.type = 'UQ';

    IF @RawKeyIndexId IS NULL OR @RawKeyConstraintObjectId IS NULL
        THROW 51420, N'Named RAW coordinate unique constraint is missing.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM sys.key_constraints AS kc
        INNER JOIN sys.indexes AS i
          ON i.object_id = kc.parent_object_id
         AND i.index_id = kc.unique_index_id
        WHERE kc.object_id = @RawKeyConstraintObjectId
          AND (i.is_unique <> 1 OR i.is_unique_constraint <> 1 OR i.is_disabled <> 0
            OR i.has_filter <> 0 OR i.filter_definition IS NOT NULL)
    )
        THROW 51421, N'Named RAW coordinate unique constraint is not active, unique, and unfiltered.', 1;

    IF (SELECT COUNT_BIG(*) FROM sys.index_columns WHERE object_id = @RawObjectId AND index_id = @RawKeyIndexId AND key_ordinal > 0) <> 3
       OR EXISTS
       (
           SELECT 1
           FROM sys.index_columns AS ic
           INNER JOIN sys.columns AS c
             ON c.object_id = ic.object_id
            AND c.column_id = ic.column_id
           WHERE ic.object_id = @RawObjectId
             AND ic.index_id = @RawKeyIndexId
             AND ic.is_included_column = 0
             AND (ic.key_ordinal = 1 AND c.name <> N'SourceFileId'
               OR ic.key_ordinal = 2 AND c.name <> N'SourceWorksheetId'
               OR ic.key_ordinal = 3 AND c.name <> N'SourceRowNumber')
       )
       OR EXISTS
       (
           SELECT 1
           FROM sys.index_columns AS ic
           WHERE ic.object_id = @RawObjectId
             AND ic.index_id = @RawKeyIndexId
             AND ic.key_ordinal > 3
       )
        THROW 51422, N'Named RAW coordinate unique constraint has an unexpected key definition.', 1;

    /* Existing relevant FKs must already be enabled and trusted. */
    IF EXISTS
    (
        SELECT 1
        FROM sys.foreign_keys AS fk
        WHERE (fk.parent_object_id IN (@MunicipalityObjectId, @DistrictObjectId, @MembershipObjectId)
            OR fk.referenced_object_id = @RawObjectId)
          AND (fk.is_disabled <> 0 OR fk.is_not_trusted <> 0)
    )
        THROW 51423, N'An existing relevant BBSR foreign key is disabled or untrusted.', 1;

    /* A relationship under another name is inspected and rejected, never duplicated. */
    IF EXISTS
    (
        SELECT 1
        FROM sys.foreign_keys AS fk
        WHERE fk.referenced_object_id = @RawObjectId
          AND fk.parent_object_id IN (@MunicipalityObjectId, @DistrictObjectId, @MembershipObjectId)
          AND fk.name NOT IN
          (
              N'FK_BbsrMunicipality_RawCoordinate',
              N'FK_BbsrDistrict_RawCoordinate',
              N'FK_BbsrDistrictRegionMembership_RawCoordinate'
          )
          AND (SELECT COUNT_BIG(*) FROM sys.foreign_key_columns AS fkc WHERE fkc.constraint_object_id = fk.object_id) = 3
          AND NOT EXISTS
          (
              SELECT 1
              FROM sys.foreign_key_columns AS fkc
              INNER JOIN sys.columns AS pc
                ON pc.object_id = fkc.parent_object_id
               AND pc.column_id = fkc.parent_column_id
              INNER JOIN sys.columns AS rc
                ON rc.object_id = fkc.referenced_object_id
               AND rc.column_id = fkc.referenced_column_id
              WHERE fkc.constraint_object_id = fk.object_id
                AND ((fkc.constraint_column_id = 1 AND (pc.name <> N'SourceFileId' OR rc.name <> N'SourceFileId'))
                  OR (fkc.constraint_column_id = 2 AND (pc.name <> N'SourceWorksheetId' OR rc.name <> N'SourceWorksheetId'))
                  OR (fkc.constraint_column_id = 3 AND (pc.name <> N'SourceRowNumber' OR rc.name <> N'SourceRowNumber')))
          )
    )
        THROW 51424, N'An unexpected FK already implements a canonical BBSR RAW relationship.', 1;

    /* A named canonical FK is either exact and valid, or deployment stops. */
    IF EXISTS
    (
        SELECT 1
        FROM @ExpectedCanonicalFks AS e
        INNER JOIN sys.foreign_keys AS fk
          ON fk.name = e.ConstraintName
        WHERE fk.parent_object_id <> e.ParentObjectId
           OR fk.referenced_object_id <> e.ReferencedObjectId
           OR fk.is_disabled <> 0
           OR fk.is_not_trusted <> 0
           OR fk.is_not_for_replication <> 0
           OR fk.delete_referential_action <> 0
           OR fk.update_referential_action <> 0
           OR (SELECT COUNT_BIG(*) FROM sys.foreign_key_columns AS fkc WHERE fkc.constraint_object_id = fk.object_id) <> 3
           OR EXISTS
           (
               SELECT 1
               FROM sys.foreign_key_columns AS fkc
               INNER JOIN sys.columns AS pc
                 ON pc.object_id = fkc.parent_object_id
                AND pc.column_id = fkc.parent_column_id
               INNER JOIN sys.columns AS rc
                 ON rc.object_id = fkc.referenced_object_id
                AND rc.column_id = fkc.referenced_column_id
               WHERE fkc.constraint_object_id = fk.object_id
                 AND ((fkc.constraint_column_id = 1 AND (pc.name <> N'SourceFileId' OR rc.name <> N'SourceFileId'))
                   OR (fkc.constraint_column_id = 2 AND (pc.name <> N'SourceWorksheetId' OR rc.name <> N'SourceWorksheetId'))
                   OR (fkc.constraint_column_id = 3 AND (pc.name <> N'SourceRowNumber' OR rc.name <> N'SourceRowNumber')))
           )
    )
        THROW 51425, N'A named canonical BBSR RAW FK exists but is incorrect, disabled, untrusted, or cascading.', 1;

    INSERT @BeforeForeignKeys
    (
        ForeignKeyName, ParentSchemaName, ParentTableName,
        ReferencedSchemaName, ReferencedTableName, IsDisabled,
        IsNotTrusted, IsNotForReplication, DeleteAction, UpdateAction
    )
    SELECT
        fk.name, ps.name, po.name, rs.name, ro.name, fk.is_disabled,
        fk.is_not_trusted, fk.is_not_for_replication,
        fk.delete_referential_action, fk.update_referential_action
    FROM sys.foreign_keys AS fk
    INNER JOIN sys.objects AS po ON po.object_id = fk.parent_object_id
    INNER JOIN sys.schemas AS ps ON ps.schema_id = po.schema_id
    INNER JOIN sys.objects AS ro ON ro.object_id = fk.referenced_object_id
    INNER JOIN sys.schemas AS rs ON rs.schema_id = ro.schema_id
    WHERE fk.parent_object_id IN (@MunicipalityObjectId, @DistrictObjectId, @MembershipObjectId)
       OR fk.referenced_object_id = @RawObjectId;

    /* The only permitted persistent change: create absent canonical FKs. */
    IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_BbsrMunicipality_RawCoordinate')
    BEGIN
        ALTER TABLE dbo.BbsrMunicipality
        WITH CHECK
        ADD CONSTRAINT FK_BbsrMunicipality_RawCoordinate
        FOREIGN KEY (SourceFileId, SourceWorksheetId, SourceRowNumber)
        REFERENCES raw.BbsrRows (SourceFileId, SourceWorksheetId, SourceRowNumber)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION;
    END;

    IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_BbsrDistrict_RawCoordinate')
    BEGIN
        ALTER TABLE dbo.BbsrDistrict
        WITH CHECK
        ADD CONSTRAINT FK_BbsrDistrict_RawCoordinate
        FOREIGN KEY (SourceFileId, SourceWorksheetId, SourceRowNumber)
        REFERENCES raw.BbsrRows (SourceFileId, SourceWorksheetId, SourceRowNumber)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION;
    END;

    IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_BbsrDistrictRegionMembership_RawCoordinate')
    BEGIN
        ALTER TABLE dbo.BbsrDistrictRegionMembership
        WITH CHECK
        ADD CONSTRAINT FK_BbsrDistrictRegionMembership_RawCoordinate
        FOREIGN KEY (SourceFileId, SourceWorksheetId, SourceRowNumber)
        REFERENCES raw.BbsrRows (SourceFileId, SourceWorksheetId, SourceRowNumber)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION;
    END;

    /* Verify every canonical FK from sys.foreign_keys/sys.foreign_key_columns. */
    INSERT @AfterForeignKeys
    (
        ForeignKeyName, ParentSchemaName, ParentTableName,
        ReferencedSchemaName, ReferencedTableName, IsDisabled,
        IsNotTrusted, IsNotForReplication, DeleteAction, UpdateAction
    )
    SELECT
        fk.name, ps.name, po.name, rs.name, ro.name, fk.is_disabled,
        fk.is_not_trusted, fk.is_not_for_replication,
        fk.delete_referential_action, fk.update_referential_action
    FROM sys.foreign_keys AS fk
    INNER JOIN sys.objects AS po ON po.object_id = fk.parent_object_id
    INNER JOIN sys.schemas AS ps ON ps.schema_id = po.schema_id
    INNER JOIN sys.objects AS ro ON ro.object_id = fk.referenced_object_id
    INNER JOIN sys.schemas AS rs ON rs.schema_id = ro.schema_id
    WHERE fk.parent_object_id IN (@MunicipalityObjectId, @DistrictObjectId, @MembershipObjectId)
       OR fk.referenced_object_id = @RawObjectId;

    DECLARE @ActualFkColumns TABLE
    (
        ConstraintName sysname NOT NULL,
        ConstraintColumnId int NOT NULL,
        ParentColumnName sysname NOT NULL,
        ReferencedColumnName sysname NOT NULL
    );

    INSERT @ActualFkColumns
    (
        ConstraintName, ConstraintColumnId, ParentColumnName, ReferencedColumnName
    )
    SELECT fk.name, fkc.constraint_column_id, pc.name, rc.name
    FROM sys.foreign_keys AS fk
    INNER JOIN @ExpectedCanonicalFks AS e
      ON e.ConstraintName = fk.name
    INNER JOIN sys.foreign_key_columns AS fkc
      ON fkc.constraint_object_id = fk.object_id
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
        LEFT JOIN @AfterForeignKeys AS a ON a.ForeignKeyName = e.ConstraintName
        WHERE a.ForeignKeyName IS NULL
           OR a.ParentSchemaName <> N'dbo'
           OR a.ParentTableName <> e.ParentTableName
           OR a.ReferencedSchemaName <> N'raw'
           OR a.ReferencedTableName <> N'BbsrRows'
           OR a.IsDisabled <> 0
           OR a.IsNotTrusted <> 0
           OR a.IsNotForReplication <> 0
           OR a.DeleteAction <> 0
           OR a.UpdateAction <> 0
    )
        THROW 51426, N'One or more canonical BBSR RAW FKs failed metadata verification.', 1;

    IF EXISTS
    (
        SELECT ConstraintName, ConstraintColumnId, ParentColumnName, ReferencedColumnName
        FROM @ExpectedFkColumns
        EXCEPT
        SELECT ConstraintName, ConstraintColumnId, ParentColumnName, ReferencedColumnName
        FROM @ActualFkColumns
    )
    OR EXISTS
    (
        SELECT ConstraintName, ConstraintColumnId, ParentColumnName, ReferencedColumnName
        FROM @ActualFkColumns
        EXCEPT
        SELECT ConstraintName, ConstraintColumnId, ParentColumnName, ReferencedColumnName
        FROM @ExpectedFkColumns
    )
        THROW 51427, N'Canonical BBSR RAW FK column mappings are not exact.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM sys.foreign_keys AS fk
        WHERE (fk.parent_object_id IN (@MunicipalityObjectId, @DistrictObjectId, @MembershipObjectId)
            OR fk.referenced_object_id = @RawObjectId)
          AND (fk.is_disabled <> 0 OR fk.is_not_trusted <> 0)
    )
        THROW 51428, N'An existing relevant BBSR FK is disabled or untrusted after DDL.', 1;

    /* Recheck source identity and all row counts before commit. */
    SELECT @SourceIdentityRowsAfter = COUNT_BIG(*)
    FROM ctl.SourceFiles AS sf
    WHERE sf.SourceFileId = @ExpectedSourceFileId
      AND sf.SourceSystemCode = 'BBSR'
      AND sf.SourceFileName = N'raumgliederungen-referenzen-2025.xlsx'
      AND sf.SourceFileSha256 = @ExpectedSha256;

    SELECT
        @AfterRawRows = COUNT_BIG(*),
        @AfterRawDataRows = COALESCE(SUM(CASE WHEN r.SourceRowKind = 'Data' THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), 0)
    FROM raw.BbsrRows AS r
    WHERE r.SourceFileId = @ExpectedSourceFileId;

    SELECT @AfterMunicipalityRows = COUNT_BIG(*) FROM dbo.BbsrMunicipality;
    SELECT @AfterDistrictRows = COUNT_BIG(*) FROM dbo.BbsrDistrict;
    SELECT @AfterMembershipRows = COUNT_BIG(*) FROM dbo.BbsrDistrictRegionMembership;

    IF @SourceIdentityRowsAfter <> 1
       OR @AfterRawRows <> @BeforeRawRows
       OR @AfterRawDataRows <> @BeforeRawDataRows
       OR @AfterMunicipalityRows <> @BeforeMunicipalityRows
       OR @AfterDistrictRows <> @BeforeDistrictRows
       OR @AfterMembershipRows <> @BeforeMembershipRows
        THROW 51429, N'BBSR source or typed row counts changed during the FK deployment.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM
        (
            SELECT SourceFileId, SourceWorksheetId, SourceRowNumber FROM dbo.BbsrMunicipality
            UNION ALL
            SELECT SourceFileId, SourceWorksheetId, SourceRowNumber FROM dbo.BbsrDistrict
            UNION ALL
            SELECT SourceFileId, SourceWorksheetId, SourceRowNumber FROM dbo.BbsrDistrictRegionMembership
        ) AS t
        LEFT JOIN raw.BbsrRows AS r
          ON r.SourceFileId = t.SourceFileId
         AND r.SourceWorksheetId = t.SourceWorksheetId
         AND r.SourceRowNumber = t.SourceRowNumber
        WHERE r.BbsrRowId IS NULL OR r.SourceRowKind <> 'Data'
    )
        THROW 51430, N'Canonical RAW orphan or non-Data relationship exists before commit.', 1;

    SET @CommitUtc = SYSUTCDATETIME();
    COMMIT TRANSACTION;

    /* This result is emitted only after COMMIT has succeeded. */
    SELECT
    (
        SELECT
            N'BBSR_STAGE10_MIGRATION' AS ReportType,
            N'COMMITTED' AS MigrationStatus,
            @CommitUtc AS CommitUtc,
            @ExpectedDatabase AS DatabaseName,
            @ExpectedServer AS ServerName,
            @ExpectedLogin AS OriginalLogin,
            @ExpectedSha256Hex AS SourceSha256,
            @BeforeRawRows AS RawRowsBefore,
            @AfterRawRows AS RawRowsAfter,
            @BeforeRawDataRows AS RawDataRowsBefore,
            @AfterRawDataRows AS RawDataRowsAfter,
            @BeforeMunicipalityRows AS BbsrMunicipalityRowsBefore,
            @AfterMunicipalityRows AS BbsrMunicipalityRowsAfter,
            @BeforeDistrictRows AS BbsrDistrictRowsBefore,
            @AfterDistrictRows AS BbsrDistrictRowsAfter,
            @BeforeMembershipRows AS BbsrDistrictRegionMembershipRowsBefore,
            @AfterMembershipRows AS BbsrDistrictRegionMembershipRowsAfter,
            JSON_QUERY((
                SELECT ForeignKeyName, ParentSchemaName, ParentTableName,
                       ReferencedSchemaName, ReferencedTableName, IsDisabled,
                       IsNotTrusted, IsNotForReplication, DeleteAction, UpdateAction
                FROM @AfterForeignKeys
                ORDER BY ForeignKeyName
                FOR JSON PATH
            )) AS ForeignKeysAfter,
            JSON_QUERY((
                SELECT ForeignKeyName, ParentSchemaName, ParentTableName,
                       ReferencedSchemaName, ReferencedTableName, IsDisabled,
                       IsNotTrusted, IsNotForReplication, DeleteAction, UpdateAction
                FROM @BeforeForeignKeys
                ORDER BY ForeignKeyName
                FOR JSON PATH
            )) AS ForeignKeysBefore,
            CONVERT(bit, 1) AS NoPersistentTableDml,
            CONVERT(bit, 1) AS CommitChecksPassed
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
    ) AS MigrationReport;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
