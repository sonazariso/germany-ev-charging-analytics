/* Read-only rollback-state check. It never drops or repairs an object. */
USE [GermanyEVCharging];
SET NOCOUNT ON;
SET XACT_ABORT ON;

IF DB_NAME() <> N'GermanyEVCharging'
    THROW 52600, N'Unexpected database.', 1;
IF CONVERT(nvarchar(128), SERVERPROPERTY(N'MachineName')) <> N'WS2025'
    THROW 52601, N'Unexpected host.', 1;
IF CONVERT(nvarchar(128), SERVERPROPERTY(N'InstanceName')) <> N'SQLEXPRESS'
    THROW 52602, N'Unexpected SQL Server instance.', 1;
IF SUSER_SNAME() COLLATE Latin1_General_100_BIN2 <> N'ws2025\saeed' COLLATE Latin1_General_100_BIN2
    THROW 52603, N'Rollback-state check requires the approved ws2025\saeed identity.', 1;

DECLARE @TableCount bigint;
DECLARE @ViewCount bigint;
SELECT @TableCount = COUNT_BIG(*)
FROM sys.objects AS o
WHERE o.schema_id = SCHEMA_ID(N'dbo')
  AND o.type = 'U'
  AND o.name IN (N'BnetzaEquipmentObservation', N'BnetzaPointSlotOccurrence');
SELECT @ViewCount = COUNT_BIG(*)
FROM sys.objects AS o
WHERE o.schema_id = SCHEMA_ID(N'dbo')
  AND o.type = 'V'
  AND o.name = N'vBnetzaPopulatedPointSlot';

SELECT N'BNETZA_ROLLBACK_STATE' AS CheckId,
       @TableCount AS BnetzaTypedTableCount,
       @ViewCount AS BnetzaTypedViewCount,
       CASE WHEN @TableCount = 0 AND @ViewCount = 0 THEN N'PASS_TARGETS_ABSENT' ELSE N'REVIEW_TARGET_STATE' END AS FinalStatus;

IF @TableCount <> 0 OR @ViewCount <> 0
    THROW 52604, N'BNetzA rollback-state check found a remaining target object.', 1;
