/*
    GermanyEVCharging - Phase 1 SQL Server RAW schema

    REVIEW-ONLY DRAFT
    -----------------
    This file is intentionally non-destructive and create-if-absent.  It is
    DDL only.  Do not execute it until the design, source mappings,
    permissions, and expected source hashes have been reviewed and explicitly
    approved.

    Scope:
      * ctl metadata for immutable source versions, locations, worksheets,
        ingestion batches, work items, and checkpoints
      * raw.BnetzaRows: one wide row per BNetzA equipment/source row
      * raw.KbaRows: one wide row per KBA worksheet/source row

    Not in scope:
      * source-file import or Excel parsing
      * BBSR
      * typed staging, Core, Fact, Dimension, or Power BI objects
      * DROP, TRUNCATE, DELETE, or other destructive operations
*/

USE [GermanyEVCharging];
GO

IF SCHEMA_ID(N'ctl') IS NULL
    EXEC(N'CREATE SCHEMA ctl AUTHORIZATION dbo;');
GO

IF SCHEMA_ID(N'raw') IS NULL
    EXEC(N'CREATE SCHEMA raw AUTHORIZATION dbo;');
GO

/* -------------------------------------------------------------------------
   Control and lineage metadata
   ------------------------------------------------------------------------- */

IF OBJECT_ID(N'ctl.SourceFiles', N'U') IS NULL
BEGIN
    CREATE TABLE ctl.SourceFiles
    (
        SourceFileId              bigint IDENTITY(1,1) NOT NULL,
        SourceSystemCode          varchar(20) NOT NULL,
        SourceFileName            nvarchar(260) NOT NULL,
        SourceFileSha256          varbinary(32) NOT NULL,
        SourceFileSizeBytes       bigint NULL,
        SourceFileLastWriteUtc    datetime2(3) NULL,
        RegisteredUtc              datetime2(3) NOT NULL
            CONSTRAINT DF_ctl_SourceFiles_RegisteredUtc
            DEFAULT (CONVERT(datetime2(3), SYSUTCDATETIME())),
        SourceVersionNote         nvarchar(2000) NULL,

        CONSTRAINT PK_ctl_SourceFiles
            PRIMARY KEY CLUSTERED (SourceFileId),
        CONSTRAINT UQ_ctl_SourceFiles_SystemSha256
            UNIQUE (SourceSystemCode, SourceFileSha256),
        CONSTRAINT CK_ctl_SourceFiles_SourceSystem
            CHECK (SourceSystemCode IN ('BNETZA', 'KBA')),
        CONSTRAINT CK_ctl_SourceFiles_Sha256Length
            CHECK (DATALENGTH(SourceFileSha256) = 32),
        CONSTRAINT CK_ctl_SourceFiles_Size
            CHECK (SourceFileSizeBytes IS NULL OR SourceFileSizeBytes >= 0)
    );
END;
GO

IF OBJECT_ID(N'ctl.SourceFileHashes', N'U') IS NULL
BEGIN
    /*
       This table is an append-only verification-evidence ledger, not a
       current-state table.  IsVerified describes this observation.  The
       canonical immutable identity remains ctl.SourceFiles.SourceFileSha256.
       The unique key de-duplicates an identical observation for a source-file
       version; a materially different observation is a review condition.
    */
    CREATE TABLE ctl.SourceFileHashes
    (
        SourceFileHashId          bigint IDENTITY(1,1) NOT NULL,
        SourceFileId              bigint NOT NULL,
        HashAlgorithm             varchar(20) NOT NULL
            CONSTRAINT DF_ctl_SourceFileHashes_HashAlgorithm
            DEFAULT ('SHA-256'),
        HashValue                 varbinary(32) NOT NULL,
        IsVerified                bit NOT NULL
            CONSTRAINT DF_ctl_SourceFileHashes_IsVerified
            DEFAULT (0),
        HashCapturedUtc           datetime2(3) NOT NULL
            CONSTRAINT DF_ctl_SourceFileHashes_CapturedUtc
            DEFAULT (CONVERT(datetime2(3), SYSUTCDATETIME())),
        HashSource                nvarchar(200) NULL,
        VerificationNote          nvarchar(2000) NULL,

        CONSTRAINT PK_ctl_SourceFileHashes
            PRIMARY KEY CLUSTERED (SourceFileHashId),
        CONSTRAINT FK_ctl_SourceFileHashes_SourceFiles
            FOREIGN KEY (SourceFileId)
            REFERENCES ctl.SourceFiles (SourceFileId),
        CONSTRAINT UQ_ctl_SourceFileHashes_Observation
            UNIQUE (SourceFileId, HashAlgorithm, HashValue),
        CONSTRAINT CK_ctl_SourceFileHashes_Algorithm
            CHECK (HashAlgorithm = 'SHA-256'),
        CONSTRAINT CK_ctl_SourceFileHashes_Length
            CHECK (DATALENGTH(HashValue) = 32)
    );
END;
GO

IF OBJECT_ID(N'ctl.SourceFileLocations', N'U') IS NULL
BEGIN
    CREATE TABLE ctl.SourceFileLocations
    (
        SourceFileLocationId     bigint IDENTITY(1,1) NOT NULL,
        SourceFileId              bigint NOT NULL,
        OriginalPath              nvarchar(2048) NOT NULL,
        LocationPathSha256        varbinary(32) NOT NULL,
        LocationType              varchar(20) NOT NULL
            CONSTRAINT DF_ctl_SourceFileLocations_LocationType
            DEFAULT ('Original'),
        ObservedUtc               datetime2(3) NOT NULL
            CONSTRAINT DF_ctl_SourceFileLocations_ObservedUtc
            DEFAULT (CONVERT(datetime2(3), SYSUTCDATETIME())),
        IsCurrent                 bit NOT NULL
            CONSTRAINT DF_ctl_SourceFileLocations_IsCurrent
            DEFAULT (1),

        CONSTRAINT PK_ctl_SourceFileLocations
            PRIMARY KEY CLUSTERED (SourceFileLocationId),
        CONSTRAINT FK_ctl_SourceFileLocations_SourceFiles
            FOREIGN KEY (SourceFileId)
            REFERENCES ctl.SourceFiles (SourceFileId),
        CONSTRAINT UQ_ctl_SourceFileLocations_FilePathHash
            UNIQUE (SourceFileId, LocationPathSha256),
        CONSTRAINT CK_ctl_SourceFileLocations_PathHashLength
            CHECK (DATALENGTH(LocationPathSha256) = 32),
        CONSTRAINT CK_ctl_SourceFileLocations_Type
            CHECK (LocationType IN ('Original', 'Archive', 'Mirror', 'Other'))
    );
END;
GO

IF OBJECT_ID(N'ctl.SourceWorksheets', N'U') IS NULL
BEGIN
    CREATE TABLE ctl.SourceWorksheets
    (
        SourceWorksheetId         bigint IDENTITY(1,1) NOT NULL,
        SourceFileId              bigint NOT NULL,
        WorksheetName             nvarchar(255) NOT NULL,
        WorksheetOrdinal          smallint NOT NULL,
        WorksheetKind             varchar(20) NOT NULL
            CONSTRAINT DF_ctl_SourceWorksheets_WorksheetKind
            DEFAULT ('Unknown'),
        ReferenceDate             date NULL,
        HeaderRowNumber           int NULL,
        FirstUsedRowNumber        int NULL,
        LastUsedRowNumber         int NULL,
        ReportedRowCount          bigint NULL,
        HasFormulaCells           bit NULL,
        MetadataNotes             nvarchar(max) NULL,

        CONSTRAINT PK_ctl_SourceWorksheets
            PRIMARY KEY CLUSTERED (SourceWorksheetId),
        CONSTRAINT FK_ctl_SourceWorksheets_SourceFiles
            FOREIGN KEY (SourceFileId)
            REFERENCES ctl.SourceFiles (SourceFileId),
        CONSTRAINT UQ_ctl_SourceWorksheets_FileId
            UNIQUE (SourceFileId, SourceWorksheetId),
        CONSTRAINT UQ_ctl_SourceWorksheets_FileName
            UNIQUE (SourceFileId, WorksheetName),
        CONSTRAINT UQ_ctl_SourceWorksheets_FileOrdinal
            UNIQUE (SourceFileId, WorksheetOrdinal),
        CONSTRAINT CK_ctl_SourceWorksheets_Ordinal
            CHECK (WorksheetOrdinal >= 1),
        CONSTRAINT CK_ctl_SourceWorksheets_Kind
            CHECK (WorksheetKind IN ('Data', 'Metadata', 'Footnote', 'Unknown')),
        CONSTRAINT CK_ctl_SourceWorksheets_HeaderRow
            CHECK (HeaderRowNumber IS NULL OR HeaderRowNumber >= 1),
        CONSTRAINT CK_ctl_SourceWorksheets_FirstRow
            CHECK (FirstUsedRowNumber IS NULL OR FirstUsedRowNumber >= 1),
        CONSTRAINT CK_ctl_SourceWorksheets_LastRow
            CHECK (LastUsedRowNumber IS NULL OR LastUsedRowNumber >= 1),
        CONSTRAINT CK_ctl_SourceWorksheets_RowCount
            CHECK (ReportedRowCount IS NULL OR ReportedRowCount >= 0)
    );
END;
GO

IF OBJECT_ID(N'ctl.IngestionBatches', N'U') IS NULL
BEGIN
    CREATE TABLE ctl.IngestionBatches
    (
        IngestionBatchId          bigint IDENTITY(1,1) NOT NULL,
        SourceFileId              bigint NOT NULL,
        BatchStatus               varchar(20) NOT NULL
            CONSTRAINT DF_ctl_IngestionBatches_Status
            DEFAULT ('Pending'),
        LoaderName                nvarchar(128) NULL,
        LoaderVersion             nvarchar(64) NULL,
        StartedUtc                datetime2(3) NULL,
        CompletedUtc              datetime2(3) NULL,
        LastCheckpointUtc         datetime2(3) NULL,
        RowsRead                  bigint NOT NULL
            CONSTRAINT DF_ctl_IngestionBatches_RowsRead
            DEFAULT (0),
        RowsWritten               bigint NOT NULL
            CONSTRAINT DF_ctl_IngestionBatches_RowsWritten
            DEFAULT (0),
        ErrorMessage              nvarchar(max) NULL,

        CONSTRAINT PK_ctl_IngestionBatches
            PRIMARY KEY CLUSTERED (IngestionBatchId),
        CONSTRAINT FK_ctl_IngestionBatches_SourceFiles
            FOREIGN KEY (SourceFileId)
            REFERENCES ctl.SourceFiles (SourceFileId),
        CONSTRAINT UQ_ctl_IngestionBatches_BatchFile
            UNIQUE (IngestionBatchId, SourceFileId),
        CONSTRAINT CK_ctl_IngestionBatches_Status
            CHECK (BatchStatus IN ('Pending', 'Running', 'Completed', 'Failed', 'Cancelled')),
        CONSTRAINT CK_ctl_IngestionBatches_RowCounts
            CHECK (RowsRead >= 0 AND RowsWritten >= 0)
    );
END;
GO

IF OBJECT_ID(N'ctl.IngestionWorkItems', N'U') IS NULL
BEGIN
    CREATE TABLE ctl.IngestionWorkItems
    (
        IngestionWorkItemId       bigint IDENTITY(1,1) NOT NULL,
        IngestionBatchId          bigint NOT NULL,
        SourceFileId              bigint NOT NULL,
        SourceWorksheetId         bigint NOT NULL,
        WorkItemOrdinal           int NOT NULL,
        WorkItemStatus            varchar(20) NOT NULL
            CONSTRAINT DF_ctl_IngestionWorkItems_Status
            DEFAULT ('Pending'),
        LastCommittedRowNumber    int NOT NULL
            CONSTRAINT DF_ctl_IngestionWorkItems_LastRow
            DEFAULT (0),
        RowsRead                  bigint NOT NULL
            CONSTRAINT DF_ctl_IngestionWorkItems_RowsRead
            DEFAULT (0),
        RowsWritten               bigint NOT NULL
            CONSTRAINT DF_ctl_IngestionWorkItems_RowsWritten
            DEFAULT (0),
        LastCheckpointUtc         datetime2(3) NULL,
        ErrorMessage              nvarchar(max) NULL,

        CONSTRAINT PK_ctl_IngestionWorkItems
            PRIMARY KEY CLUSTERED (IngestionWorkItemId),
        CONSTRAINT FK_ctl_IngestionWorkItems_BatchFile
            FOREIGN KEY (IngestionBatchId, SourceFileId)
            REFERENCES ctl.IngestionBatches (IngestionBatchId, SourceFileId),
        CONSTRAINT FK_ctl_IngestionWorkItems_FileWorksheet
            FOREIGN KEY (SourceFileId, SourceWorksheetId)
            REFERENCES ctl.SourceWorksheets (SourceFileId, SourceWorksheetId),
        CONSTRAINT UQ_ctl_IngestionWorkItems_BatchWorksheet
            UNIQUE (IngestionBatchId, SourceFileId, SourceWorksheetId),
        CONSTRAINT UQ_ctl_IngestionWorkItems_Lineage
            UNIQUE (IngestionWorkItemId, IngestionBatchId, SourceFileId, SourceWorksheetId),
        CONSTRAINT CK_ctl_IngestionWorkItems_Ordinal
            CHECK (WorkItemOrdinal >= 1),
        CONSTRAINT CK_ctl_IngestionWorkItems_Status
            CHECK (WorkItemStatus IN ('Pending', 'Running', 'Completed', 'Failed', 'Cancelled')),
        CONSTRAINT CK_ctl_IngestionWorkItems_LastRow
            CHECK (LastCommittedRowNumber >= 0),
        CONSTRAINT CK_ctl_IngestionWorkItems_RowCounts
            CHECK (RowsRead >= 0 AND RowsWritten >= 0)
    );
END;
GO

IF OBJECT_ID(N'ctl.IngestionCheckpoints', N'U') IS NULL
BEGIN
    CREATE TABLE ctl.IngestionCheckpoints
    (
        IngestionCheckpointId     bigint IDENTITY(1,1) NOT NULL,
        IngestionWorkItemId       bigint NOT NULL,
        CheckpointSequence        int NOT NULL,
        CheckpointRowNumber       int NOT NULL,
        RowsRead                  bigint NOT NULL,
        RowsWritten               bigint NOT NULL,
        CommittedUtc              datetime2(3) NOT NULL
            CONSTRAINT DF_ctl_IngestionCheckpoints_CommittedUtc
            DEFAULT (CONVERT(datetime2(3), SYSUTCDATETIME())),
        CommitToken               uniqueidentifier NOT NULL
            CONSTRAINT DF_ctl_IngestionCheckpoints_CommitToken
            DEFAULT (NEWID()),

        CONSTRAINT PK_ctl_IngestionCheckpoints
            PRIMARY KEY CLUSTERED (IngestionCheckpointId),
        CONSTRAINT FK_ctl_IngestionCheckpoints_WorkItem
            FOREIGN KEY (IngestionWorkItemId)
            REFERENCES ctl.IngestionWorkItems (IngestionWorkItemId),
        CONSTRAINT UQ_ctl_IngestionCheckpoints_Lineage
            UNIQUE (IngestionCheckpointId, IngestionWorkItemId),
        CONSTRAINT UQ_ctl_IngestionCheckpoints_Sequence
            UNIQUE (IngestionWorkItemId, CheckpointSequence),
        CONSTRAINT UQ_ctl_IngestionCheckpoints_Row
            UNIQUE (IngestionWorkItemId, CheckpointRowNumber),
        CONSTRAINT CK_ctl_IngestionCheckpoints_Sequence
            CHECK (CheckpointSequence >= 1),
        CONSTRAINT CK_ctl_IngestionCheckpoints_Row
            CHECK (CheckpointRowNumber >= 1),
        CONSTRAINT CK_ctl_IngestionCheckpoints_Counts
            CHECK (RowsRead >= 0 AND RowsWritten >= 0)
    );
END;
GO

/* -------------------------------------------------------------------------
   Wide RAW landing tables

   All source columns are deliberately text.  Do not add numeric conversions
   here: KBA suppression markers, notes, and locale-specific strings must
   survive the landing step unchanged.
   ------------------------------------------------------------------------- */

IF OBJECT_ID(N'raw.BnetzaRows', N'U') IS NULL
BEGIN
    CREATE TABLE raw.BnetzaRows
    (
        BnetzaRowId              bigint IDENTITY(1,1) NOT NULL,
        SourceFileId             bigint NOT NULL,
        SourceWorksheetId        bigint NOT NULL,
        IngestionBatchId         bigint NOT NULL,
        IngestionWorkItemId      bigint NOT NULL,
        IngestionCheckpointId    bigint NOT NULL,
        SourceIdentifier         nvarchar(512) NOT NULL,
        SourceRowNumber          int NOT NULL,
        SourceRowKind            varchar(20) NOT NULL
            CONSTRAINT DF_raw_BnetzaRows_RowKind
            DEFAULT ('Data'),
        SourceColumnPresenceMask varbinary(6) NOT NULL,
        SourceRowSha256           varbinary(32) NULL,
        IngestedUtc               datetime2(3) NOT NULL
            CONSTRAINT DF_raw_BnetzaRows_IngestedUtc
            DEFAULT (CONVERT(datetime2(3), SYSUTCDATETIME())),

        col_a                    nvarchar(max) NULL,
        col_b                    nvarchar(max) NULL,
        col_c                    nvarchar(max) NULL,
        col_d                    nvarchar(max) NULL,
        col_e                    nvarchar(max) NULL,
        col_f                    nvarchar(max) NULL,
        col_g                    nvarchar(max) NULL,
        col_h                    nvarchar(max) NULL,
        col_i                    nvarchar(max) NULL,
        col_j                    nvarchar(max) NULL,
        col_k                    nvarchar(max) NULL,
        col_l                    nvarchar(max) NULL,
        col_m                    nvarchar(max) NULL,
        col_n                    nvarchar(max) NULL,
        col_o                    nvarchar(max) NULL,
        col_p                    nvarchar(max) NULL,
        col_q                    nvarchar(max) NULL,
        col_r                    nvarchar(max) NULL,
        col_s                    nvarchar(max) NULL,
        col_t                    nvarchar(max) NULL,
        col_u                    nvarchar(max) NULL,
        col_v                    nvarchar(max) NULL,
        col_w                    nvarchar(max) NULL,
        col_x                    nvarchar(max) NULL,
        col_y                    nvarchar(max) NULL,
        col_z                    nvarchar(max) NULL,
        col_aa                   nvarchar(max) NULL,
        col_ab                   nvarchar(max) NULL,
        col_ac                   nvarchar(max) NULL,
        col_ad                   nvarchar(max) NULL,
        col_ae                   nvarchar(max) NULL,
        col_af                   nvarchar(max) NULL,
        col_ag                   nvarchar(max) NULL,
        col_ah                   nvarchar(max) NULL,
        col_ai                   nvarchar(max) NULL,
        col_aj                   nvarchar(max) NULL,
        col_ak                   nvarchar(max) NULL,
        col_al                   nvarchar(max) NULL,
        col_am                   nvarchar(max) NULL,
        col_an                   nvarchar(max) NULL,
        col_ao                   nvarchar(max) NULL,
        col_ap                   nvarchar(max) NULL,
        col_aq                   nvarchar(max) NULL,
        col_ar                   nvarchar(max) NULL,
        col_as                   nvarchar(max) NULL,
        col_at                   nvarchar(max) NULL,
        col_au                   nvarchar(max) NULL,

        CONSTRAINT PK_raw_BnetzaRows
            PRIMARY KEY CLUSTERED (BnetzaRowId),
        CONSTRAINT FK_raw_BnetzaRows_WorkItemLineage
            FOREIGN KEY (IngestionWorkItemId, IngestionBatchId, SourceFileId, SourceWorksheetId)
            REFERENCES ctl.IngestionWorkItems
                (IngestionWorkItemId, IngestionBatchId, SourceFileId, SourceWorksheetId),
        CONSTRAINT FK_raw_BnetzaRows_CheckpointLineage
            FOREIGN KEY (IngestionCheckpointId, IngestionWorkItemId)
            REFERENCES ctl.IngestionCheckpoints
                (IngestionCheckpointId, IngestionWorkItemId),
        CONSTRAINT UQ_raw_BnetzaRows_SourceCoordinate
            UNIQUE (SourceFileId, SourceWorksheetId, SourceRowNumber),
        CONSTRAINT CK_raw_BnetzaRows_RowNumber
            CHECK (SourceRowNumber >= 1),
        CONSTRAINT CK_raw_BnetzaRows_RowKind
            CHECK (SourceRowKind IN ('Data', 'Header', 'Metadata', 'Footnote', 'Subtotal', 'Blank', 'Unknown')),
        CONSTRAINT CK_raw_BnetzaRows_PresenceMask
            CHECK (DATALENGTH(SourceColumnPresenceMask) = 6),
        CONSTRAINT CK_raw_BnetzaRows_RowHash
            CHECK (SourceRowSha256 IS NULL OR DATALENGTH(SourceRowSha256) = 32)
    );
END;
GO

IF OBJECT_ID(N'raw.KbaRows', N'U') IS NULL
BEGIN
    CREATE TABLE raw.KbaRows
    (
        KbaRowId                 bigint IDENTITY(1,1) NOT NULL,
        SourceFileId             bigint NOT NULL,
        SourceWorksheetId        bigint NOT NULL,
        IngestionBatchId         bigint NOT NULL,
        IngestionWorkItemId      bigint NOT NULL,
        IngestionCheckpointId    bigint NOT NULL,
        SourceIdentifier         nvarchar(512) NOT NULL,
        ReferenceDate            date NULL,
        WorksheetName            nvarchar(255) NOT NULL,
        SourceRowNumber          int NOT NULL,
        SourceRowKind            varchar(20) NOT NULL
            CONSTRAINT DF_raw_KbaRows_RowKind
            DEFAULT ('Unknown'),
        SourceColumnPresenceMask varbinary(2) NOT NULL,
        SourceRowSha256           varbinary(32) NULL,
        IngestedUtc               datetime2(3) NOT NULL
            CONSTRAINT DF_raw_KbaRows_IngestedUtc
            DEFAULT (CONVERT(datetime2(3), SYSUTCDATETIME())),

        col_a                    nvarchar(max) NULL,
        col_b                    nvarchar(max) NULL,
        col_c                    nvarchar(max) NULL,
        col_d                    nvarchar(max) NULL,
        col_e                    nvarchar(max) NULL,
        col_f                    nvarchar(max) NULL,
        col_g                    nvarchar(max) NULL,
        col_h                    nvarchar(max) NULL,
        col_i                    nvarchar(max) NULL,
        col_j                    nvarchar(max) NULL,
        col_k                    nvarchar(max) NULL,
        col_l                    nvarchar(max) NULL,
        col_m                    nvarchar(max) NULL,
        col_n                    nvarchar(max) NULL,
        col_o                    nvarchar(max) NULL,

        CONSTRAINT PK_raw_KbaRows
            PRIMARY KEY CLUSTERED (KbaRowId),
        CONSTRAINT FK_raw_KbaRows_WorkItemLineage
            FOREIGN KEY (IngestionWorkItemId, IngestionBatchId, SourceFileId, SourceWorksheetId)
            REFERENCES ctl.IngestionWorkItems
                (IngestionWorkItemId, IngestionBatchId, SourceFileId, SourceWorksheetId),
        CONSTRAINT FK_raw_KbaRows_CheckpointLineage
            FOREIGN KEY (IngestionCheckpointId, IngestionWorkItemId)
            REFERENCES ctl.IngestionCheckpoints
                (IngestionCheckpointId, IngestionWorkItemId),
        CONSTRAINT UQ_raw_KbaRows_SourceCoordinate
            UNIQUE (SourceFileId, SourceWorksheetId, SourceRowNumber),
        CONSTRAINT CK_raw_KbaRows_RowNumber
            CHECK (SourceRowNumber >= 1),
        CONSTRAINT CK_raw_KbaRows_RowKind
            CHECK (SourceRowKind IN ('Data', 'Header', 'Metadata', 'Footnote', 'Subtotal', 'Blank', 'Unknown')),
        CONSTRAINT CK_raw_KbaRows_PresenceMask
            CHECK (DATALENGTH(SourceColumnPresenceMask) = 2),
        CONSTRAINT CK_raw_KbaRows_RowHash
            CHECK (SourceRowSha256 IS NULL OR DATALENGTH(SourceRowSha256) = 32)
    );
END;
GO

/*
    Post-ingestion validation is intentionally kept in
    sql/02_validate_raw_ingestion.sql.  This file creates no validation result
    sets and performs no source import or data mutation.
*/
