/*
    KBA rollback-state check

    READ ONLY. This checks whether the two KBA target objects and their
    persisted rows are present after a failed/rolled-back deployment attempt.
    It does not retry the migration and does not create, alter, or modify any
    object or data.

    Both target objects absent is the strongest result for a deployment that
    creates them inside its transaction. Existing objects, even empty ones,
    require REVIEW_REQUIRED because the rollback message alone cannot prove
    their provenance.
*/

USE [GermanyEVCharging];
SET NOCOUNT ON;
SET ANSI_WARNINGS ON;

IF DB_NAME() <> N'GermanyEVCharging'
    THROW 51240, N'KBA rollback-state check must run in GermanyEVCharging.', 1;

;WITH TargetNames AS
(
    SELECT v.TargetObjectName
    FROM (VALUES
        (N'dbo.KbaFz27Observation'),
        (N'dbo.KbaFz27FieldOccurrence')
    ) AS v(TargetObjectName)
), TargetState AS
(
    SELECT
        n.TargetObjectName,
        OBJECT_ID(n.TargetObjectName, N'U') AS ObjectId,
        CASE WHEN OBJECT_ID(n.TargetObjectName, N'U') IS NULL THEN CONVERT(bit,0) ELSE CONVERT(bit,1) END AS ObjectExists
    FROM TargetNames AS n
), Counts AS
(
    SELECT
        s.TargetObjectName,
        s.ObjectId,
        s.ObjectExists,
        COALESCE(SUM(CASE WHEN ps.index_id IN (0,1) THEN ps.row_count ELSE CONVERT(bigint,0) END), CONVERT(bigint,0)) AS PersistedRowCount
    FROM TargetState AS s
    LEFT JOIN sys.dm_db_partition_stats AS ps
      ON ps.object_id = s.ObjectId
    GROUP BY s.TargetObjectName, s.ObjectId, s.ObjectExists
), RollbackSummary AS
(
    SELECT
        COUNT_BIG(*) AS TargetObjectCount,
        SUM(CONVERT(bigint,ObjectExists)) AS PresentObjectCount,
        SUM(PersistedRowCount) AS PersistedRowCount
    FROM Counts
)
SELECT
    N'KBA_ROLLBACK_STATE_OBJECTS' AS CheckId,
    c.TargetObjectName,
    c.ObjectId,
    c.ObjectExists,
    c.PersistedRowCount,
    CASE WHEN c.ObjectExists = 0 THEN N'ABSENT' ELSE N'PRESENT_REVIEW_REQUIRED' END AS ObjectState
FROM Counts AS c

UNION ALL

SELECT
    N'KBA_ROLLBACK_STATE_SUMMARY',
    N'(both target objects)',
    CONVERT(int,NULL),
    CONVERT(bit,CASE WHEN s.PresentObjectCount = 0 THEN 0 ELSE 1 END),
    s.PersistedRowCount,
    CASE WHEN s.PresentObjectCount = 0 AND s.PersistedRowCount = 0
         THEN N'PASS_ROLLBACK_ABSENT'
         ELSE N'REVIEW_REQUIRED'
    END
FROM RollbackSummary AS s
ORDER BY CheckId, TargetObjectName;
