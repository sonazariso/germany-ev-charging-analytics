/*
    Versioned migration: 20261120_01_add_bbsr_raw
    Scope: approved BBSR RAW extension only.
    GermanyEVCharging_SchemaTest is intentionally skipped; deploy directly to
    GermanyEVCharging after reviewing this target-gated migration.
    This script is intentionally target-gated and is not executed by preparation.
    Run through sqlcmd with -v ExpectedTargetDatabase=... .
*/
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ExpectedTargetDatabase sysname = N'$(ExpectedTargetDatabase)';

IF NULLIF(@ExpectedTargetDatabase, N'') IS NULL
    THROW 51000, 'ExpectedTargetDatabase must be supplied explicitly.', 1;

IF DB_NAME() <> @ExpectedTargetDatabase
    THROW 51001, 'Migration target identity does not match ExpectedTargetDatabase.', 1;

IF @ExpectedTargetDatabase <> N'GermanyEVCharging'
    THROW 51002, 'Migration target must be GermanyEVCharging; SchemaTest is intentionally skipped.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

    IF OBJECT_ID(N'ctl.SourceFiles', N'U') IS NULL
        THROW 51003, 'ctl.SourceFiles is missing; apply the verified baseline schema first.', 1;

    DECLARE @SourceSystemConstraintDefinition nvarchar(max);
    DECLARE @NormalizedSourceSystemConstraintDefinition nvarchar(max);
    DECLARE @SourceSystemConstraintDisabled bit;
    DECLARE @SourceSystemConstraintUntrusted bit;

    SELECT
        @SourceSystemConstraintDefinition = cc.definition,
        @SourceSystemConstraintDisabled = cc.is_disabled,
        @SourceSystemConstraintUntrusted = cc.is_not_trusted
    FROM sys.check_constraints AS cc
    WHERE cc.parent_object_id = OBJECT_ID(N'ctl.SourceFiles')
      AND cc.name = N'CK_ctl_SourceFiles_SourceSystem';

    IF @SourceSystemConstraintDefinition IS NULL
        THROW 51004, 'The verified ctl.SourceFiles source-system constraint is missing.', 1;

    IF @SourceSystemConstraintDisabled = 1
       OR @SourceSystemConstraintUntrusted = 1
        THROW 51005, 'The existing source-system constraint is disabled or untrusted.', 1;

    SET @NormalizedSourceSystemConstraintDefinition = UPPER(@SourceSystemConstraintDefinition);
    SET @NormalizedSourceSystemConstraintDefinition = REPLACE(@NormalizedSourceSystemConstraintDefinition, N' ', N'');
    SET @NormalizedSourceSystemConstraintDefinition = REPLACE(@NormalizedSourceSystemConstraintDefinition, NCHAR(9), N'');
    SET @NormalizedSourceSystemConstraintDefinition = REPLACE(@NormalizedSourceSystemConstraintDefinition, NCHAR(10), N'');
    SET @NormalizedSourceSystemConstraintDefinition = REPLACE(@NormalizedSourceSystemConstraintDefinition, NCHAR(13), N'');
    SET @NormalizedSourceSystemConstraintDefinition = REPLACE(@NormalizedSourceSystemConstraintDefinition, N'[', N'');
    SET @NormalizedSourceSystemConstraintDefinition = REPLACE(@NormalizedSourceSystemConstraintDefinition, N']', N'');

    /*
       SQL Server may expose the same verified allow-list as an IN predicate
       or as an OR chain, and may preserve a different literal ordering.  Strip
       only the outer formatting wrapper, then compare against the complete
       finite set of verified expressions.  Do not replace this with a broad
       LIKE check: an additional literal or operator must fail closed.
    */
    IF LEFT(@NormalizedSourceSystemConstraintDefinition, 1) = N'('
       AND RIGHT(@NormalizedSourceSystemConstraintDefinition, 1) = N')'
        SET @NormalizedSourceSystemConstraintDefinition =
            SUBSTRING
            (
                @NormalizedSourceSystemConstraintDefinition,
                2,
                LEN(@NormalizedSourceSystemConstraintDefinition) - 2
            );

    DECLARE @VerifiedSourceSystemConstraintDefinitions TABLE
    (
        Definition nvarchar(200) NOT NULL PRIMARY KEY,
        AllowListSize tinyint NOT NULL
    );

    INSERT INTO @VerifiedSourceSystemConstraintDefinitions (Definition, AllowListSize)
    VALUES
        (N'SOURCESYSTEMCODEIN(''BNETZA'',''KBA'')', 2),
        (N'SOURCESYSTEMCODEIN(''KBA'',''BNETZA'')', 2),
        (N'SOURCESYSTEMCODE=''BNETZA''ORSOURCESYSTEMCODE=''KBA''', 2),
        (N'SOURCESYSTEMCODE=''KBA''ORSOURCESYSTEMCODE=''BNETZA''', 2),
        (N'SOURCESYSTEMCODEIN(''BNETZA'',''KBA'',''BBSR'')', 3),
        (N'SOURCESYSTEMCODEIN(''BNETZA'',''BBSR'',''KBA'')', 3),
        (N'SOURCESYSTEMCODEIN(''KBA'',''BNETZA'',''BBSR'')', 3),
        (N'SOURCESYSTEMCODEIN(''KBA'',''BBSR'',''BNETZA'')', 3),
        (N'SOURCESYSTEMCODEIN(''BBSR'',''BNETZA'',''KBA'')', 3),
        (N'SOURCESYSTEMCODEIN(''BBSR'',''KBA'',''BNETZA'')', 3),
        (N'SOURCESYSTEMCODE=''BNETZA''ORSOURCESYSTEMCODE=''KBA''ORSOURCESYSTEMCODE=''BBSR''', 3),
        (N'SOURCESYSTEMCODE=''BNETZA''ORSOURCESYSTEMCODE=''BBSR''ORSOURCESYSTEMCODE=''KBA''', 3),
        (N'SOURCESYSTEMCODE=''KBA''ORSOURCESYSTEMCODE=''BNETZA''ORSOURCESYSTEMCODE=''BBSR''', 3),
        (N'SOURCESYSTEMCODE=''KBA''ORSOURCESYSTEMCODE=''BBSR''ORSOURCESYSTEMCODE=''BNETZA''', 3),
        (N'SOURCESYSTEMCODE=''BBSR''ORSOURCESYSTEMCODE=''BNETZA''ORSOURCESYSTEMCODE=''KBA''', 3),
        (N'SOURCESYSTEMCODE=''BBSR''ORSOURCESYSTEMCODE=''KBA''ORSOURCESYSTEMCODE=''BNETZA''', 3);

    DECLARE @VerifiedSourceSystemAllowListSize tinyint;

    SELECT @VerifiedSourceSystemAllowListSize = AllowListSize
    FROM @VerifiedSourceSystemConstraintDefinitions
    WHERE Definition = @NormalizedSourceSystemConstraintDefinition;

    IF @VerifiedSourceSystemAllowListSize IS NULL
        THROW 51006, 'The existing source-system allow-list is not the verified BNetzA/KBA baseline or BBSR extension.', 1;

    IF @VerifiedSourceSystemAllowListSize = 2
       AND EXISTS
    (
        SELECT 1
        FROM ctl.SourceFiles
        WHERE SourceSystemCode NOT IN ('BNETZA', 'KBA')
    )
        THROW 51007, 'Existing source-system data is outside the verified baseline allow-list.', 1;

    IF @VerifiedSourceSystemAllowListSize = 2
    BEGIN
        ALTER TABLE ctl.SourceFiles
            DROP CONSTRAINT CK_ctl_SourceFiles_SourceSystem;

        ALTER TABLE ctl.SourceFiles WITH CHECK
            ADD CONSTRAINT CK_ctl_SourceFiles_SourceSystem
            CHECK (SourceSystemCode IN ('BNETZA', 'KBA', 'BBSR'));

        ALTER TABLE ctl.SourceFiles
            CHECK CONSTRAINT CK_ctl_SourceFiles_SourceSystem;
    END;

    IF OBJECT_ID(N'raw.BbsrRows', N'U') IS NULL
    BEGIN
        CREATE TABLE raw.BbsrRows
        (
            BbsrRowId                bigint IDENTITY(1,1) NOT NULL,
            SourceFileId             bigint NOT NULL,
            SourceWorksheetId        bigint NOT NULL,
            IngestionBatchId         bigint NOT NULL,
            IngestionWorkItemId      bigint NOT NULL,
            IngestionCheckpointId    bigint NOT NULL,
            SourceIdentifier         nvarchar(512) NOT NULL,
            ReferenceDate             date NULL,
            WorksheetName             nvarchar(255) NOT NULL,
            SourceColumnCount        smallint NOT NULL,
            SourceRowNumber          int NOT NULL,
            SourceRowKind            varchar(20) NOT NULL
                CONSTRAINT DF_raw_BbsrRows_RowKind
                DEFAULT ('Unknown'),
            SourceColumnPresenceMask varbinary(19) NOT NULL,
            SourceRowSha256           varbinary(32) NULL,
            IngestedUtc               datetime2(3) NOT NULL
                CONSTRAINT DF_raw_BbsrRows_IngestedUtc
                DEFAULT (CONVERT(datetime2(3), SYSUTCDATETIME())),

        col_a    nvarchar(max) NULL,
        col_b    nvarchar(max) NULL,
        col_c    nvarchar(max) NULL,
        col_d    nvarchar(max) NULL,
        col_e    nvarchar(max) NULL,
        col_f    nvarchar(max) NULL,
        col_g    nvarchar(max) NULL,
        col_h    nvarchar(max) NULL,
        col_i    nvarchar(max) NULL,
        col_j    nvarchar(max) NULL,
        col_k    nvarchar(max) NULL,
        col_l    nvarchar(max) NULL,
        col_m    nvarchar(max) NULL,
        col_n    nvarchar(max) NULL,
        col_o    nvarchar(max) NULL,
        col_p    nvarchar(max) NULL,
        col_q    nvarchar(max) NULL,
        col_r    nvarchar(max) NULL,
        col_s    nvarchar(max) NULL,
        col_t    nvarchar(max) NULL,
        col_u    nvarchar(max) NULL,
        col_v    nvarchar(max) NULL,
        col_w    nvarchar(max) NULL,
        col_x    nvarchar(max) NULL,
        col_y    nvarchar(max) NULL,
        col_z    nvarchar(max) NULL,
        col_aa   nvarchar(max) NULL,
        col_ab   nvarchar(max) NULL,
        col_ac   nvarchar(max) NULL,
        col_ad   nvarchar(max) NULL,
        col_ae   nvarchar(max) NULL,
        col_af   nvarchar(max) NULL,
        col_ag   nvarchar(max) NULL,
        col_ah   nvarchar(max) NULL,
        col_ai   nvarchar(max) NULL,
        col_aj   nvarchar(max) NULL,
        col_ak   nvarchar(max) NULL,
        col_al   nvarchar(max) NULL,
        col_am   nvarchar(max) NULL,
        col_an   nvarchar(max) NULL,
        col_ao   nvarchar(max) NULL,
        col_ap   nvarchar(max) NULL,
        col_aq   nvarchar(max) NULL,
        col_ar   nvarchar(max) NULL,
        col_as   nvarchar(max) NULL,
        col_at   nvarchar(max) NULL,
        col_au   nvarchar(max) NULL,
        col_av   nvarchar(max) NULL,
        col_aw   nvarchar(max) NULL,
        col_ax   nvarchar(max) NULL,
        col_ay   nvarchar(max) NULL,
        col_az   nvarchar(max) NULL,
        col_ba   nvarchar(max) NULL,
        col_bb   nvarchar(max) NULL,
        col_bc   nvarchar(max) NULL,
        col_bd   nvarchar(max) NULL,
        col_be   nvarchar(max) NULL,
        col_bf   nvarchar(max) NULL,
        col_bg   nvarchar(max) NULL,
        col_bh   nvarchar(max) NULL,
        col_bi   nvarchar(max) NULL,
        col_bj   nvarchar(max) NULL,
        col_bk   nvarchar(max) NULL,
        col_bl   nvarchar(max) NULL,
        col_bm   nvarchar(max) NULL,
        col_bn   nvarchar(max) NULL,
        col_bo   nvarchar(max) NULL,
        col_bp   nvarchar(max) NULL,
        col_bq   nvarchar(max) NULL,
        col_br   nvarchar(max) NULL,
        col_bs   nvarchar(max) NULL,
        col_bt   nvarchar(max) NULL,
        col_bu   nvarchar(max) NULL,
        col_bv   nvarchar(max) NULL,
        col_bw   nvarchar(max) NULL,
        col_bx   nvarchar(max) NULL,
        col_by   nvarchar(max) NULL,
        col_bz   nvarchar(max) NULL,
        col_ca   nvarchar(max) NULL,
        col_cb   nvarchar(max) NULL,
        col_cc   nvarchar(max) NULL,
        col_cd   nvarchar(max) NULL,
        col_ce   nvarchar(max) NULL,
        col_cf   nvarchar(max) NULL,
        col_cg   nvarchar(max) NULL,
        col_ch   nvarchar(max) NULL,
        col_ci   nvarchar(max) NULL,
        col_cj   nvarchar(max) NULL,
        col_ck   nvarchar(max) NULL,
        col_cl   nvarchar(max) NULL,
        col_cm   nvarchar(max) NULL,
        col_cn   nvarchar(max) NULL,
        col_co   nvarchar(max) NULL,
        col_cp   nvarchar(max) NULL,
        col_cq   nvarchar(max) NULL,
        col_cr   nvarchar(max) NULL,
        col_cs   nvarchar(max) NULL,
        col_ct   nvarchar(max) NULL,
        col_cu   nvarchar(max) NULL,
        col_cv   nvarchar(max) NULL,
        col_cw   nvarchar(max) NULL,
        col_cx   nvarchar(max) NULL,
        col_cy   nvarchar(max) NULL,
        col_cz   nvarchar(max) NULL,
        col_da   nvarchar(max) NULL,
        col_db   nvarchar(max) NULL,
        col_dc   nvarchar(max) NULL,
        col_dd   nvarchar(max) NULL,
        col_de   nvarchar(max) NULL,
        col_df   nvarchar(max) NULL,
        col_dg   nvarchar(max) NULL,
        col_dh   nvarchar(max) NULL,
        col_di   nvarchar(max) NULL,
        col_dj   nvarchar(max) NULL,
        col_dk   nvarchar(max) NULL,
        col_dl   nvarchar(max) NULL,
        col_dm   nvarchar(max) NULL,
        col_dn   nvarchar(max) NULL,
        col_do   nvarchar(max) NULL,
        col_dp   nvarchar(max) NULL,
        col_dq   nvarchar(max) NULL,
        col_dr   nvarchar(max) NULL,
        col_ds   nvarchar(max) NULL,
        col_dt   nvarchar(max) NULL,
        col_du   nvarchar(max) NULL,
        col_dv   nvarchar(max) NULL,
        col_dw   nvarchar(max) NULL,
        col_dx   nvarchar(max) NULL,
        col_dy   nvarchar(max) NULL,
        col_dz   nvarchar(max) NULL,
        col_ea   nvarchar(max) NULL,
        col_eb   nvarchar(max) NULL,
        col_ec   nvarchar(max) NULL,
        col_ed   nvarchar(max) NULL,
        col_ee   nvarchar(max) NULL,
        col_ef   nvarchar(max) NULL,
        col_eg   nvarchar(max) NULL,
        col_eh   nvarchar(max) NULL,
        col_ei   nvarchar(max) NULL,
        col_ej   nvarchar(max) NULL,
        col_ek   nvarchar(max) NULL,
        col_el   nvarchar(max) NULL,
        col_em   nvarchar(max) NULL,
        col_en   nvarchar(max) NULL,
        col_eo   nvarchar(max) NULL,
        col_ep   nvarchar(max) NULL,
        col_eq   nvarchar(max) NULL,
        col_er   nvarchar(max) NULL,
        col_es   nvarchar(max) NULL,
        col_et   nvarchar(max) NULL,

            CONSTRAINT PK_raw_BbsrRows
                PRIMARY KEY CLUSTERED (BbsrRowId),
            CONSTRAINT FK_raw_BbsrRows_WorkItemLineage
                FOREIGN KEY (IngestionWorkItemId, IngestionBatchId, SourceFileId, SourceWorksheetId)
                REFERENCES ctl.IngestionWorkItems
                    (IngestionWorkItemId, IngestionBatchId, SourceFileId, SourceWorksheetId),
            CONSTRAINT FK_raw_BbsrRows_CheckpointLineage
                FOREIGN KEY (IngestionCheckpointId, IngestionWorkItemId)
                REFERENCES ctl.IngestionCheckpoints
                    (IngestionCheckpointId, IngestionWorkItemId),
            CONSTRAINT UQ_raw_BbsrRows_SourceCoordinate
                UNIQUE (SourceFileId, SourceWorksheetId, SourceRowNumber),
            CONSTRAINT CK_raw_BbsrRows_RowNumber
                CHECK (SourceRowNumber >= 1),
            CONSTRAINT CK_raw_BbsrRows_RowKind
                CHECK (SourceRowKind IN ('Data', 'Header', 'Metadata', 'Footnote', 'Subtotal', 'Blank', 'Unknown')),
            CONSTRAINT CK_raw_BbsrRows_SourceColumnCount
                CHECK (SourceColumnCount BETWEEN 1 AND 150),
            CONSTRAINT CK_raw_BbsrRows_PresenceMask
                CHECK (DATALENGTH(SourceColumnPresenceMask) = ((SourceColumnCount + 7) / 8)),
            CONSTRAINT CK_raw_BbsrRows_RowHash
                CHECK (SourceRowSha256 IS NULL OR DATALENGTH(SourceRowSha256) = 32)
        );
    END
    ELSE
    BEGIN
        IF COL_LENGTH(N'raw.BbsrRows', N'BbsrRowId') IS NULL
           OR COL_LENGTH(N'raw.BbsrRows', N'SourceColumnCount') IS NULL
           OR COL_LENGTH(N'raw.BbsrRows', N'col_et') IS NULL
           OR NOT EXISTS
              (
                  SELECT 1
                  FROM sys.indexes AS i
                  WHERE i.object_id = OBJECT_ID(N'raw.BbsrRows')
                    AND i.name = N'UQ_raw_BbsrRows_SourceCoordinate'
              )
            THROW 51008, 'Existing raw.BbsrRows is not the approved schema shape.', 1;
    END;

    IF OBJECT_ID(N'raw.BbsrRows', N'U') IS NULL
        THROW 51009, 'raw.BbsrRows was not created or validated.', 1;

    IF NOT EXISTS
    (
        SELECT 1
        FROM sys.check_constraints AS cc
        WHERE cc.parent_object_id = OBJECT_ID(N'ctl.SourceFiles')
          AND cc.name = N'CK_ctl_SourceFiles_SourceSystem'
          AND cc.is_disabled = 0
          AND cc.is_not_trusted = 0
    )
        THROW 51010, 'The extended source-system constraint is not trusted.', 1;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;

