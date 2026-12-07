/*
    BBSR RAW validation 01: strict lossless fl25 preservation

    READ-ONLY SSMS SCRIPT
    ----------------------
    This script reads only the approved BBSR source version from
    GermanyEVCharging.raw.BbsrRows and its control/lineage tables. It contains
    read-only statements and makes no database state changes.

    Strict policy:
      * The approved SHA-256 must resolve to exactly one BBSR SourceFileId.
      * Every source value remains visible as the original RAW text.
      * A typed decimal is safe only after lexical precision, conversion,
        overflow, and exact-decimal equality gates all pass.
      * No rounding, truncation, floating-point type, approximate equality, or
        tolerance is used anywhere in this validation.
      * Municipality and district fl25 values remain independent source facts.
      * A genuine district source-value difference is reported as
        SOURCE_VALUES_DIFFER; it is not repaired or raised as a SQL error.

    Export every result set from this file. In particular, retain the complete
    FL25_DISTRICT_RECONCILIATION_DETAIL result set and every RAW failure detail.
*/

USE [GermanyEVCharging];
SET NOCOUNT ON;

DECLARE @ExpectedSha256Hex varchar(64) =
    '083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525';
DECLARE @ExpectedSha256 varbinary(32) = CONVERT(varbinary(32), @ExpectedSha256Hex, 2);
DECLARE @SourceFileId bigint;
DECLARE @MatchingSourceVersionCount bigint;
DECLARE @ExpectedFl25DataRowCount bigint = 22298;

SELECT
    @MatchingSourceVersionCount = COUNT_BIG(*)
FROM ctl.SourceFiles AS sf
WHERE sf.SourceSystemCode = 'BBSR'
  AND sf.SourceFileSha256 = @ExpectedSha256;

/* Fail closed. There is deliberately no fallback SourceFileId selection. */
IF @MatchingSourceVersionCount <> 1
BEGIN
    SELECT
        'FL25_SOURCE_VERSION' AS CheckId,
        @MatchingSourceVersionCount AS MatchingSourceVersionCount,
        CONVERT(bigint, NULL) AS SelectedSourceFileId,
        @ExpectedSha256Hex AS ExpectedSha256Hex,
        'FAIL' AS Status;
    ;THROW 51000, N'Exactly one approved BBSR source version is required.', 1;
END;

SELECT
    @SourceFileId = sf.SourceFileId
FROM ctl.SourceFiles AS sf
WHERE sf.SourceSystemCode = 'BBSR'
  AND sf.SourceFileSha256 = @ExpectedSha256;

SELECT
    'FL25_SOURCE_VERSION' AS CheckId,
    @MatchingSourceVersionCount AS MatchingSourceVersionCount,
    @SourceFileId AS SelectedSourceFileId,
    sf.SourceFileName,
    sf.SourceVersionNote,
    @ExpectedSha256Hex AS ExpectedSha256Hex,
    'PASS' AS Status
FROM ctl.SourceFiles AS sf
WHERE sf.SourceFileId = @SourceFileId
  AND sf.SourceSystemCode = 'BBSR'
  AND sf.SourceFileSha256 = @ExpectedSha256;

/* -------------------------------------------------------------------------
   1. Source worksheet scope, exact row counts, and source coordinates
   ------------------------------------------------------------------------- */

;WITH ExpectedWorksheets AS
(
    SELECT v.WorksheetOrdinal,
           v.WorksheetName,
           v.ExpectedWorksheetKind,
           v.ExpectedWidth,
           v.ExpectedDataRows,
           v.IsFl25
    FROM (VALUES
        (CONVERT(smallint, 1), N'Nutzungshinweise',
            'Metadata', CONVERT(smallint, 1), CONVERT(bigint, 0), CONVERT(bit, 0)),
        (CONVERT(smallint, 2), N'Administrativ',
            'Data', CONVERT(smallint, 16), CONVERT(bigint, 10949), CONVERT(bit, 1)),
        (CONVERT(smallint, 3), N'Gemeindereferenz (inkl. Kreise)',
            'Data', CONVERT(smallint, 150), CONVERT(bigint, 10949), CONVERT(bit, 1)),
        (CONVERT(smallint, 4), N'Kreisreferenz',
            'Data', CONVERT(smallint, 76), CONVERT(bigint, 400), CONVERT(bit, 1)),
        (CONVERT(smallint, 5), N'Metropolregionen',
            'Data', CONVERT(smallint, 4), CONVERT(bigint, 448), CONVERT(bit, 0)),
        (CONVERT(smallint, 6), N'Grenzregionen',
            'Data', CONVERT(smallint, 4), CONVERT(bigint, 408), CONVERT(bit, 0))
    ) AS v(WorksheetOrdinal, WorksheetName, ExpectedWorksheetKind,
           ExpectedWidth, ExpectedDataRows, IsFl25)
), CatalogActual AS
(
    SELECT sw.WorksheetName,
           COUNT_BIG(*) AS CatalogRowCount,
           COUNT_BIG(DISTINCT sw.SourceWorksheetId) AS CatalogWorksheetIdCount,
           MIN(sw.SourceWorksheetId) AS CatalogSourceWorksheetId,
           MIN(sw.WorksheetOrdinal) AS CatalogWorksheetOrdinal,
           MAX(sw.WorksheetOrdinal) AS MaximumCatalogWorksheetOrdinal,
           MIN(sw.WorksheetKind) AS CatalogWorksheetKind,
           MAX(sw.WorksheetKind) AS MaximumCatalogWorksheetKind
    FROM ctl.SourceWorksheets AS sw
    WHERE sw.SourceFileId = @SourceFileId
    GROUP BY sw.WorksheetName
), RawDataActual AS
(
    SELECT r.WorksheetName,
           COUNT_BIG(*) AS RawDataRowCount,
           COUNT_BIG(DISTINCT r.SourceWorksheetId) AS RawDataWorksheetIdCount,
           COUNT_BIG(DISTINCT r.SourceRowNumber) AS RawDistinctSourceRowNumberCount,
           MIN(r.SourceColumnCount) AS RawMinimumWidth,
           MAX(r.SourceColumnCount) AS RawMaximumWidth
    FROM raw.BbsrRows AS r
    WHERE r.SourceFileId = @SourceFileId
      AND r.SourceRowKind = 'Data'
    GROUP BY r.WorksheetName
), DuplicateCoordinates AS
(
    SELECT r.SourceWorksheetId,
           r.SourceRowNumber,
           COUNT_BIG(*) AS CoordinateRowCount
    FROM raw.BbsrRows AS r
    WHERE r.SourceFileId = @SourceFileId
    GROUP BY r.SourceWorksheetId, r.SourceRowNumber
    HAVING COUNT_BIG(*) > 1
), Summary AS
(
    SELECT
        (SELECT COUNT_BIG(*) FROM ExpectedWorksheets) AS ExpectedWorksheetCount,
        (SELECT COUNT_BIG(*) FROM CatalogActual) AS ObservedCatalogWorksheetCount,
        (SELECT COUNT_BIG(*) FROM RawDataActual) AS ObservedDataWorksheetCount,
        (SELECT COALESCE(SUM(CASE WHEN e.IsFl25 = 1
                                  THEN COALESCE(a.RawDataRowCount, CONVERT(bigint, 0))
                                  ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0))
         FROM ExpectedWorksheets AS e
         LEFT JOIN RawDataActual AS a
           ON a.WorksheetName = e.WorksheetName)
            AS ObservedFl25DataRowCount,
        (SELECT COALESCE(SUM(COALESCE(a.RawDataRowCount, CONVERT(bigint, 0))),
                         CONVERT(bigint, 0))
         FROM ExpectedWorksheets AS e
         LEFT JOIN RawDataActual AS a
           ON a.WorksheetName = e.WorksheetName
         WHERE e.ExpectedWorksheetKind = 'Data')
            AS ObservedExpectedDataRowCount,
        (SELECT COALESCE(SUM(CASE WHEN c.WorksheetName IS NULL
                                  THEN CONVERT(bigint, 1)
                                  ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0))
         FROM ExpectedWorksheets AS e
         LEFT JOIN CatalogActual AS c
           ON c.WorksheetName = e.WorksheetName)
            AS MissingCatalogWorksheetCount,
        (SELECT COALESCE(SUM(CASE WHEN e.WorksheetName IS NULL
                                  THEN CONVERT(bigint, 1)
                                  ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0))
         FROM CatalogActual AS c
         LEFT JOIN ExpectedWorksheets AS e
           ON e.WorksheetName = c.WorksheetName)
            AS UnexpectedCatalogWorksheetCount,
        (SELECT COALESCE(SUM(CASE WHEN e.ExpectedDataRows <>
                                       COALESCE(a.RawDataRowCount, CONVERT(bigint, 0))
                                  THEN CONVERT(bigint, 1)
                                  ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0))
         FROM ExpectedWorksheets AS e
         LEFT JOIN RawDataActual AS a
           ON a.WorksheetName = e.WorksheetName)
            AS DataRowCountMismatchCount,
        (SELECT COALESCE(SUM(CASE WHEN c.WorksheetName IS NULL
                                  OR c.CatalogRowCount <> 1
                                  OR c.CatalogWorksheetIdCount <> 1
                                  OR c.CatalogWorksheetOrdinal <> e.WorksheetOrdinal
                                  OR c.MaximumCatalogWorksheetOrdinal <> e.WorksheetOrdinal
                                  OR c.CatalogWorksheetKind <> e.ExpectedWorksheetKind
                                  OR c.MaximumCatalogWorksheetKind <> e.ExpectedWorksheetKind
                                  THEN CONVERT(bigint, 1)
                                  ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0))
         FROM ExpectedWorksheets AS e
         LEFT JOIN CatalogActual AS c
           ON c.WorksheetName = e.WorksheetName)
            AS CatalogShapeFailureCount,
        (SELECT COALESCE(SUM(CASE WHEN (e.ExpectedWorksheetKind = 'Data' AND a.WorksheetName IS NULL)
                                  OR (a.WorksheetName IS NOT NULL
                                      AND (a.RawDataWorksheetIdCount <> 1
                                           OR a.RawDistinctSourceRowNumberCount <> a.RawDataRowCount
                                           OR a.RawMinimumWidth <> e.ExpectedWidth
                                           OR a.RawMaximumWidth <> e.ExpectedWidth))
                                  THEN CONVERT(bigint, 1)
                                  ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0))
         FROM ExpectedWorksheets AS e
         LEFT JOIN RawDataActual AS a
           ON a.WorksheetName = e.WorksheetName)
            AS RawDataShapeFailureCount,
        (SELECT COUNT_BIG(*) FROM DuplicateCoordinates)
            AS DuplicateCoordinateGroupCount,
        (SELECT COALESCE(SUM(d.CoordinateRowCount - CONVERT(bigint, 1)),
                         CONVERT(bigint, 0))
         FROM DuplicateCoordinates AS d)
            AS DuplicateCoordinateRowCount,
        (SELECT COUNT_BIG(*)
         FROM RawDataActual AS a
         LEFT JOIN ExpectedWorksheets AS e
           ON e.WorksheetName = a.WorksheetName
         WHERE e.WorksheetName IS NULL)
            AS UnexpectedDataWorksheetCount
)
SELECT
    'FL25_WORKSHEET_COVERAGE' AS CheckId,
    s.ExpectedWorksheetCount,
    s.ObservedCatalogWorksheetCount,
    s.ObservedDataWorksheetCount,
    CONVERT(bigint, 6) AS RequiredWorksheetCount,
    CONVERT(bigint, 5) AS RequiredDataWorksheetCount,
    @ExpectedFl25DataRowCount AS ExpectedFl25DataRowCount,
    s.ObservedFl25DataRowCount,
    CONVERT(bigint, 23154) AS ExpectedAllDataRowCount,
    s.ObservedExpectedDataRowCount,
    s.MissingCatalogWorksheetCount,
    s.UnexpectedCatalogWorksheetCount,
    s.UnexpectedDataWorksheetCount,
    s.DataRowCountMismatchCount,
    s.CatalogShapeFailureCount,
    s.RawDataShapeFailureCount,
    s.DuplicateCoordinateGroupCount,
    s.DuplicateCoordinateRowCount,
    CASE WHEN s.ExpectedWorksheetCount = 6
              AND s.ObservedCatalogWorksheetCount = 6
              AND s.ObservedDataWorksheetCount = 5
              AND s.ObservedFl25DataRowCount = @ExpectedFl25DataRowCount
              AND s.ObservedExpectedDataRowCount = 23154
              AND s.MissingCatalogWorksheetCount = 0
              AND s.UnexpectedCatalogWorksheetCount = 0
              AND s.UnexpectedDataWorksheetCount = 0
              AND s.DataRowCountMismatchCount = 0
              AND s.CatalogShapeFailureCount = 0
              AND s.RawDataShapeFailureCount = 0
              AND s.DuplicateCoordinateGroupCount = 0
              AND s.DuplicateCoordinateRowCount = 0
         THEN 'PASS' ELSE 'FAIL' END AS Status
FROM Summary AS s;

;WITH ExpectedWorksheets AS
(
    SELECT v.WorksheetOrdinal,
           v.WorksheetName,
           v.ExpectedWorksheetKind,
           v.ExpectedWidth,
           v.ExpectedDataRows,
           v.IsFl25
    FROM (VALUES
        (CONVERT(smallint, 1), N'Nutzungshinweise', 'Metadata', CONVERT(smallint, 1), CONVERT(bigint, 0), CONVERT(bit, 0)),
        (CONVERT(smallint, 2), N'Administrativ', 'Data', CONVERT(smallint, 16), CONVERT(bigint, 10949), CONVERT(bit, 1)),
        (CONVERT(smallint, 3), N'Gemeindereferenz (inkl. Kreise)', 'Data', CONVERT(smallint, 150), CONVERT(bigint, 10949), CONVERT(bit, 1)),
        (CONVERT(smallint, 4), N'Kreisreferenz', 'Data', CONVERT(smallint, 76), CONVERT(bigint, 400), CONVERT(bit, 1)),
        (CONVERT(smallint, 5), N'Metropolregionen', 'Data', CONVERT(smallint, 4), CONVERT(bigint, 448), CONVERT(bit, 0)),
        (CONVERT(smallint, 6), N'Grenzregionen', 'Data', CONVERT(smallint, 4), CONVERT(bigint, 408), CONVERT(bit, 0))
    ) AS v(WorksheetOrdinal, WorksheetName, ExpectedWorksheetKind,
           ExpectedWidth, ExpectedDataRows, IsFl25)
), CatalogActual AS
(
    SELECT sw.WorksheetName,
           COUNT_BIG(*) AS CatalogRowCount,
           COUNT_BIG(DISTINCT sw.SourceWorksheetId) AS CatalogWorksheetIdCount,
           MIN(sw.SourceWorksheetId) AS CatalogSourceWorksheetId,
           MIN(sw.WorksheetOrdinal) AS CatalogWorksheetOrdinal,
           MAX(sw.WorksheetOrdinal) AS MaximumCatalogWorksheetOrdinal,
           MIN(sw.WorksheetKind) AS CatalogWorksheetKind,
           MAX(sw.WorksheetKind) AS MaximumCatalogWorksheetKind
    FROM ctl.SourceWorksheets AS sw
    WHERE sw.SourceFileId = @SourceFileId
    GROUP BY sw.WorksheetName
), RawDataActual AS
(
    SELECT r.WorksheetName,
           COUNT_BIG(*) AS RawDataRowCount,
           COUNT_BIG(DISTINCT r.SourceWorksheetId) AS RawDataWorksheetIdCount,
           COUNT_BIG(DISTINCT r.SourceRowNumber) AS RawDistinctSourceRowNumberCount,
           MIN(r.SourceColumnCount) AS RawMinimumWidth,
           MAX(r.SourceColumnCount) AS RawMaximumWidth
    FROM raw.BbsrRows AS r
    WHERE r.SourceFileId = @SourceFileId
      AND r.SourceRowKind = 'Data'
    GROUP BY r.WorksheetName
)
SELECT
    'FL25_WORKSHEET_DETAIL' AS CheckId,
    e.WorksheetOrdinal,
    e.WorksheetName,
    e.ExpectedWorksheetKind,
    e.ExpectedWidth,
    e.ExpectedDataRows,
    e.IsFl25,
    c.CatalogSourceWorksheetId,
    c.CatalogRowCount,
    c.CatalogWorksheetIdCount,
    c.CatalogWorksheetOrdinal,
    c.CatalogWorksheetKind,
    COALESCE(a.RawDataRowCount, CONVERT(bigint, 0)) AS RawDataRowCount,
    COALESCE(a.RawDataWorksheetIdCount, CONVERT(bigint, 0)) AS RawDataWorksheetIdCount,
    COALESCE(a.RawDistinctSourceRowNumberCount, CONVERT(bigint, 0)) AS RawDistinctSourceRowNumberCount,
    a.RawMinimumWidth,
    a.RawMaximumWidth,
    CASE WHEN c.WorksheetName IS NOT NULL
              AND c.CatalogRowCount = 1
              AND c.CatalogWorksheetIdCount = 1
              AND c.CatalogWorksheetOrdinal = e.WorksheetOrdinal
              AND c.CatalogWorksheetKind = e.ExpectedWorksheetKind
              AND ((e.ExpectedWorksheetKind <> 'Data'
                    AND COALESCE(a.RawDataRowCount, CONVERT(bigint, 0)) = 0)
                   OR (e.ExpectedWorksheetKind = 'Data'
                       AND a.WorksheetName IS NOT NULL
                       AND a.RawDataRowCount = e.ExpectedDataRows
                       AND a.RawDataWorksheetIdCount = 1
                       AND a.RawDistinctSourceRowNumberCount = a.RawDataRowCount
                       AND a.RawMinimumWidth = e.ExpectedWidth
                       AND a.RawMaximumWidth = e.ExpectedWidth))
         THEN 'PASS' ELSE 'FAIL' END AS Status
FROM ExpectedWorksheets AS e
LEFT JOIN CatalogActual AS c
  ON c.WorksheetName = e.WorksheetName
LEFT JOIN RawDataActual AS a
  ON a.WorksheetName = e.WorksheetName
ORDER BY e.WorksheetOrdinal;

;WITH DuplicateCoordinates AS
(
    SELECT r.SourceWorksheetId,
           r.SourceRowNumber,
           COUNT_BIG(*) AS CoordinateRowCount
    FROM raw.BbsrRows AS r
    WHERE r.SourceFileId = @SourceFileId
    GROUP BY r.SourceWorksheetId, r.SourceRowNumber
    HAVING COUNT_BIG(*) > 1
)
SELECT
    'FL25_DUPLICATE_SOURCE_COORDINATE_DETAIL' AS CheckId,
    @SourceFileId AS SourceFileId,
    d.SourceWorksheetId,
    d.SourceRowNumber,
    d.CoordinateRowCount,
    'FAIL' AS Status
FROM DuplicateCoordinates AS d
ORDER BY d.SourceWorksheetId, d.SourceRowNumber;

/* -------------------------------------------------------------------------
   2. Full RAW/control lineage for the selected source version
   ------------------------------------------------------------------------- */

;WITH ExpectedWorksheetShape AS
(
    SELECT v.WorksheetName,
           v.ExpectedWorksheetKind,
           v.ExpectedWidth
    FROM (VALUES
        (N'Nutzungshinweise', 'Metadata', CONVERT(smallint, 1)),
        (N'Administrativ', 'Data', CONVERT(smallint, 16)),
        (N'Gemeindereferenz (inkl. Kreise)', 'Data', CONVERT(smallint, 150)),
        (N'Kreisreferenz', 'Data', CONVERT(smallint, 76)),
        (N'Metropolregionen', 'Data', CONVERT(smallint, 4)),
        (N'Grenzregionen', 'Data', CONVERT(smallint, 4))
    ) AS v(WorksheetName, ExpectedWorksheetKind, ExpectedWidth)
), LineageRows AS
(
    SELECT r.SourceFileId,
           r.SourceWorksheetId,
           r.IngestionBatchId,
           r.IngestionWorkItemId,
           r.IngestionCheckpointId,
           r.SourceIdentifier,
           r.WorksheetName,
           r.SourceColumnCount,
           r.SourceRowNumber,
           r.SourceRowKind,
           r.SourceColumnPresenceMask,
           r.SourceRowSha256,
           r.ReferenceDate,
           sf.SourceFileId AS LinkedSourceFileId,
           sf.SourceSystemCode,
           sf.SourceFileSha256,
           sw.SourceWorksheetId AS LinkedSourceWorksheetId,
           sw.WorksheetName AS CatalogWorksheetName,
           sw.WorksheetOrdinal,
           sw.WorksheetKind,
           sw.ReferenceDate AS CatalogReferenceDate,
           wi.IngestionWorkItemId AS LinkedWorkItemId,
           cp.IngestionCheckpointId AS LinkedCheckpointId,
           e.ExpectedWorksheetKind,
           e.ExpectedWidth
    FROM raw.BbsrRows AS r
    LEFT JOIN ctl.SourceFiles AS sf
      ON sf.SourceFileId = r.SourceFileId
    LEFT JOIN ctl.SourceWorksheets AS sw
      ON sw.SourceFileId = r.SourceFileId
     AND sw.SourceWorksheetId = r.SourceWorksheetId
    LEFT JOIN ctl.IngestionWorkItems AS wi
      ON wi.IngestionWorkItemId = r.IngestionWorkItemId
     AND wi.IngestionBatchId = r.IngestionBatchId
     AND wi.SourceFileId = r.SourceFileId
     AND wi.SourceWorksheetId = r.SourceWorksheetId
    LEFT JOIN ctl.IngestionCheckpoints AS cp
      ON cp.IngestionCheckpointId = r.IngestionCheckpointId
     AND cp.IngestionWorkItemId = r.IngestionWorkItemId
    LEFT JOIN ExpectedWorksheetShape AS e
      ON e.WorksheetName = r.WorksheetName
    WHERE r.SourceFileId = @SourceFileId
), LineageMeasures AS
(
    SELECT COUNT_BIG(*) AS RawRowCount,
           COALESCE(SUM(CASE WHEN l.LinkedSourceFileId IS NULL
                                  OR l.SourceSystemCode <> 'BBSR'
                                  OR l.SourceFileSha256 <> @ExpectedSha256
                             THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0))
               AS SourceFileIdentityFailures,
           COALESCE(SUM(CASE WHEN l.LinkedSourceWorksheetId IS NULL
                                  THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0))
               AS MissingSourceWorksheetLinks,
           COALESCE(SUM(CASE WHEN l.LinkedWorkItemId IS NULL
                                  THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0))
               AS MissingWorkItemLinks,
           COALESCE(SUM(CASE WHEN l.LinkedCheckpointId IS NULL
                                  THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0))
               AS MissingCheckpointLinks,
           COALESCE(SUM(CASE WHEN l.ExpectedWorksheetKind IS NULL
                                  THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0))
               AS UnexpectedWorksheetNameRows,
            COALESCE(SUM(CASE WHEN l.CatalogWorksheetName IS NULL
                                   OR l.WorksheetName IS NULL
                                   OR l.CatalogWorksheetName COLLATE Latin1_General_100_BIN2
                                      <> l.WorksheetName COLLATE Latin1_General_100_BIN2
                             THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0))
               AS WorksheetNameMismatches,
            COALESCE(SUM(CASE WHEN l.WorksheetKind IS NULL
                                   OR l.ExpectedWorksheetKind IS NULL
                                   OR l.WorksheetKind <> l.ExpectedWorksheetKind
                                  THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0))
               AS WorksheetKindMismatches,
            COALESCE(SUM(CASE WHEN l.SourceColumnCount IS NULL
                                   OR l.ExpectedWidth IS NULL
                                   OR l.SourceColumnCount <> l.ExpectedWidth
                                  THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0))
               AS SourceWidthMismatches,
           COALESCE(SUM(CASE WHEN l.SourceIdentifier IS NULL
                                  OR l.WorksheetOrdinal IS NULL
                                  OR l.SourceIdentifier <> CONCAT(
                                         N'BBSR|worksheet=', l.WorksheetOrdinal,
                                         N'|row=', l.SourceRowNumber)
                             THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0))
               AS InvalidSourceIdentifierRows,
            COALESCE(SUM(CASE WHEN l.SourceRowNumber IS NULL OR l.SourceRowNumber < 1
                                  THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0))
               AS InvalidSourceRowNumberRows,
           COALESCE(SUM(CASE WHEN ISNULL(l.ReferenceDate, CONVERT(date, '19000101'))
                                  <> ISNULL(l.CatalogReferenceDate, CONVERT(date, '19000101'))
                             THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0))
               AS ReferenceDateMismatches,
           COALESCE(SUM(CASE WHEN l.SourceRowSha256 IS NULL
                                  OR DATALENGTH(l.SourceRowSha256) <> 32
                             THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0))
               AS InvalidSourceRowHashRows,
            COALESCE(SUM(CASE WHEN l.SourceColumnPresenceMask IS NULL
                                   OR l.SourceColumnCount IS NULL
                                   OR DATALENGTH(l.SourceColumnPresenceMask)
                                      <> ((l.SourceColumnCount + 7) / 8)
                             THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0))
               AS InvalidPresenceMaskRows,
            COALESCE(SUM(CASE WHEN l.LinkedSourceFileId IS NULL
                                   OR l.SourceSystemCode IS NULL
                                   OR l.SourceSystemCode <> 'BBSR'
                                   OR l.SourceFileSha256 IS NULL
                                   OR l.SourceFileSha256 <> @ExpectedSha256
                                  OR l.LinkedSourceWorksheetId IS NULL
                                  OR l.LinkedWorkItemId IS NULL
                                  OR l.LinkedCheckpointId IS NULL
                                  OR l.ExpectedWorksheetKind IS NULL
                                   OR l.CatalogWorksheetName IS NULL
                                   OR l.WorksheetName IS NULL
                                   OR l.CatalogWorksheetName COLLATE Latin1_General_100_BIN2
                                      <> l.WorksheetName COLLATE Latin1_General_100_BIN2
                                   OR l.WorksheetKind IS NULL
                                   OR l.ExpectedWorksheetKind IS NULL
                                   OR l.WorksheetKind <> l.ExpectedWorksheetKind
                                   OR l.SourceColumnCount IS NULL
                                   OR l.ExpectedWidth IS NULL
                                   OR l.SourceColumnCount <> l.ExpectedWidth
                                  OR l.SourceIdentifier IS NULL
                                  OR l.WorksheetOrdinal IS NULL
                                  OR l.SourceIdentifier <> CONCAT(
                                         N'BBSR|worksheet=', l.WorksheetOrdinal,
                                         N'|row=', l.SourceRowNumber)
                                   OR l.SourceRowNumber IS NULL
                                   OR l.SourceRowNumber < 1
                                  OR ISNULL(l.ReferenceDate, CONVERT(date, '19000101'))
                                     <> ISNULL(l.CatalogReferenceDate, CONVERT(date, '19000101'))
                                  OR l.SourceRowSha256 IS NULL
                                  OR DATALENGTH(l.SourceRowSha256) <> 32
                                   OR l.SourceColumnPresenceMask IS NULL
                                   OR l.SourceColumnCount IS NULL
                                   OR DATALENGTH(l.SourceColumnPresenceMask)
                                      <> ((l.SourceColumnCount + 7) / 8)
                             THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0))
               AS RowsWithAnyLineageFailure
    FROM LineageRows AS l
)
SELECT
    'FL25_RAW_LINEAGE' AS CheckId,
    m.RawRowCount,
    m.SourceFileIdentityFailures,
    m.MissingSourceWorksheetLinks,
    m.MissingWorkItemLinks,
    m.MissingCheckpointLinks,
    m.UnexpectedWorksheetNameRows,
    m.WorksheetNameMismatches,
    m.WorksheetKindMismatches,
    m.SourceWidthMismatches,
    m.InvalidSourceIdentifierRows,
    m.InvalidSourceRowNumberRows,
    m.ReferenceDateMismatches,
    m.InvalidSourceRowHashRows,
    m.InvalidPresenceMaskRows,
    m.RowsWithAnyLineageFailure,
    CASE WHEN m.SourceFileIdentityFailures = 0
              AND m.MissingSourceWorksheetLinks = 0
              AND m.MissingWorkItemLinks = 0
              AND m.MissingCheckpointLinks = 0
              AND m.UnexpectedWorksheetNameRows = 0
              AND m.WorksheetNameMismatches = 0
              AND m.WorksheetKindMismatches = 0
              AND m.SourceWidthMismatches = 0
              AND m.InvalidSourceIdentifierRows = 0
              AND m.InvalidSourceRowNumberRows = 0
              AND m.ReferenceDateMismatches = 0
              AND m.InvalidSourceRowHashRows = 0
              AND m.InvalidPresenceMaskRows = 0
         THEN 'PASS' ELSE 'FAIL' END AS Status
FROM LineageMeasures AS m;

/* -------------------------------------------------------------------------
   3. Original RAW fl25 lexical profile and exact decimal(21,17) gate
   ------------------------------------------------------------------------- */

;WITH AreaRows AS
(
    SELECT r.SourceWorksheetId, r.SourceRowNumber, r.WorksheetName, N'col_f' AS SourceColumn, r.col_f AS RawText
    FROM raw.BbsrRows AS r
    WHERE r.SourceFileId = @SourceFileId AND r.WorksheetName IN (N'Administrativ', N'Gemeindereferenz (inkl. Kreise)') AND r.SourceRowKind = 'Data'
    UNION ALL
    SELECT r.SourceWorksheetId, r.SourceRowNumber, r.WorksheetName, N'col_d' AS SourceColumn, r.col_d AS RawText
    FROM raw.BbsrRows AS r
    WHERE r.SourceFileId = @SourceFileId AND r.WorksheetName = N'Kreisreferenz' AND r.SourceRowKind = 'Data'
), Lexical AS
(
    SELECT a.*, NULLIF(LTRIM(RTRIM(a.RawText)), N'') AS TrimmedRaw FROM AreaRows AS a
), Signed AS
(
    SELECT l.*, CASE WHEN LEFT(l.TrimmedRaw, 1) IN (N'+', N'-') THEN SUBSTRING(l.TrimmedRaw, 2, 2147483647) ELSE l.TrimmedRaw END AS UnsignedRaw FROM Lexical AS l
), Split AS
(
    SELECT s.*, CHARINDEX(N'.', s.UnsignedRaw) AS DecimalPointPosition, CASE WHEN s.UnsignedRaw IS NULL THEN NULL ELSE LEN(s.UnsignedRaw) - LEN(REPLACE(s.UnsignedRaw, N'.', N'')) END AS DecimalPointCount FROM Signed AS s
), Parts AS
(
    SELECT s.*, CASE WHEN s.DecimalPointPosition > 0 THEN LEFT(s.UnsignedRaw, s.DecimalPointPosition - 1) ELSE s.UnsignedRaw END AS IntegerPart, CASE WHEN s.DecimalPointPosition > 0 THEN SUBSTRING(s.UnsignedRaw, s.DecimalPointPosition + 1, 2147483647) ELSE N'' END AS FractionalPart, CASE WHEN s.TrimmedRaw IS NOT NULL AND s.UnsignedRaw IS NOT NULL AND s.UnsignedRaw <> N'' AND s.UnsignedRaw LIKE N'%[0-9]%' AND s.UnsignedRaw NOT LIKE N'%[^0-9.]%' AND s.DecimalPointCount BETWEEN 0 AND 1 THEN CONVERT(bit, 1) ELSE CONVERT(bit, 0) END AS IsLexicallyValid FROM Split AS s
), Parsed AS
(
    SELECT p.*, TRY_CONVERT(decimal(38,17), p.TrimmedRaw) AS ParsedDecimal38_17, TRY_CONVERT(decimal(21,17), p.TrimmedRaw) AS ParsedDecimal21_17 FROM Parts AS p
), Profiled AS
(
    SELECT p.*, CASE WHEN p.IsLexicallyValid = 1 AND p.IntegerPart NOT LIKE N'%[1-9]%' THEN 0 WHEN p.IsLexicallyValid = 1 THEN LEN(p.IntegerPart) - PATINDEX(N'%[1-9]%', p.IntegerPart) + 1 ELSE NULL END AS OriginalIntegerDigits, CASE WHEN p.IsLexicallyValid = 1 THEN LEN(p.FractionalPart) ELSE NULL END AS OriginalFractionalDigits, CASE WHEN p.IsLexicallyValid = 1 AND LEN(p.FractionalPart) > 17 AND SUBSTRING(p.FractionalPart, 18, 2147483647) LIKE N'%[1-9]%' THEN CONVERT(bit, 1) ELSE CONVERT(bit, 0) END AS NonZeroFractionalTailBeyond17 FROM Parsed AS p
), Classified AS
(
    SELECT p.*, CASE WHEN p.TrimmedRaw IS NOT NULL AND p.IsLexicallyValid = 1 AND p.ParsedDecimal38_17 IS NOT NULL AND p.ParsedDecimal21_17 IS NOT NULL AND p.OriginalIntegerDigits <= 4 AND p.NonZeroFractionalTailBeyond17 = 0 AND CONVERT(decimal(38,17), p.ParsedDecimal21_17) = p.ParsedDecimal38_17 THEN CONVERT(bit, 1) ELSE CONVERT(bit, 0) END AS IsExactlyRepresentable21_17, CASE WHEN p.TrimmedRaw IS NOT NULL AND p.IsLexicallyValid = 1 AND p.ParsedDecimal38_17 IS NULL THEN CONVERT(bit, 1) ELSE CONVERT(bit, 0) END AS IsDecimal38Failure, CASE WHEN p.TrimmedRaw IS NOT NULL AND p.IsLexicallyValid = 1 AND p.ParsedDecimal38_17 IS NOT NULL AND p.ParsedDecimal21_17 IS NULL THEN CONVERT(bit, 1) ELSE CONVERT(bit, 0) END AS IsDecimal21_17Overflow, CASE WHEN p.TrimmedRaw IS NOT NULL AND p.IsLexicallyValid = 0 THEN CONVERT(bit, 1) ELSE CONVERT(bit, 0) END AS IsInvalidNumericLexeme FROM Profiled AS p
), Metrics AS
(
    SELECT c.WorksheetName,
           COUNT_BIG(*) AS DataRowCount,
           COALESCE(SUM(CASE WHEN c.RawText IS NULL THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0)) AS RawNullCount,
           COALESCE(SUM(CASE WHEN c.RawText IS NOT NULL AND LTRIM(RTRIM(c.RawText)) = N'' THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0)) AS RawExplicitBlankCount,
           COALESCE(SUM(CASE WHEN c.TrimmedRaw IS NULL THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0)) AS NullOrBlankCount,
           COALESCE(SUM(CASE WHEN c.IsInvalidNumericLexeme = 1 THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0)) AS InvalidNumericLexemeCount,
           COALESCE(SUM(CASE WHEN c.IsDecimal38Failure = 1 THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0)) AS Decimal38ConversionFailureCount,
           COALESCE(SUM(CASE WHEN c.IsDecimal21_17Overflow = 1 THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0)) AS Decimal21_17OverflowCount,
           COALESCE(SUM(CASE WHEN c.OriginalFractionalDigits > 17 THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0)) AS OriginalScaleBeyond17Count,
           COALESCE(SUM(CASE WHEN c.NonZeroFractionalTailBeyond17 = 1 THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0)) AS NonZeroFractionalTailBeyond17Count,
           COALESCE(SUM(CASE WHEN c.OriginalIntegerDigits > 4 THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0)) AS OriginalIntegerDigitsBeyond4Count,
           COALESCE(SUM(CASE WHEN c.IsExactlyRepresentable21_17 = 1 THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0)) AS ExactDecimal21_17Count,
           COALESCE(SUM(CASE WHEN c.TrimmedRaw IS NOT NULL AND c.IsLexicallyValid = 1 AND c.ParsedDecimal21_17 IS NOT NULL AND c.ParsedDecimal38_17 IS NOT NULL AND CONVERT(decimal(38,17), c.ParsedDecimal21_17) <> c.ParsedDecimal38_17 THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0)) AS ExactDecimalEqualityFailureCount,
           COALESCE(SUM(CASE WHEN c.IsExactlyRepresentable21_17 = 0 THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0)) AS AnyExactPreservationFailureCount,
           MAX(CASE WHEN c.OriginalIntegerDigits IS NULL THEN 0 ELSE c.OriginalIntegerDigits END) AS MaximumOriginalIntegerDigits,
           MAX(CASE WHEN c.OriginalFractionalDigits IS NULL THEN 0 ELSE c.OriginalFractionalDigits END) AS MaximumOriginalFractionalDigits,
           MAX(CASE WHEN c.NonZeroFractionalTailBeyond17 = 1 THEN c.RawText ELSE NULL END) AS NonZeroTailExample,
           MAX(CASE WHEN c.IsExactlyRepresentable21_17 = 0 AND c.TrimmedRaw IS NOT NULL THEN c.RawText ELSE NULL END) AS FirstUnsafeRawExample
    FROM Classified AS c
    GROUP BY c.WorksheetName
)
SELECT
    'FL25_NUMERIC_PROFILE' AS CheckId,
    m.WorksheetName,
    m.DataRowCount,
    CASE m.WorksheetName WHEN N'Administrativ' THEN CONVERT(bigint, 10949) WHEN N'Gemeindereferenz (inkl. Kreise)' THEN CONVERT(bigint, 10949) WHEN N'Kreisreferenz' THEN CONVERT(bigint, 400) END AS ExpectedDataRowCount,
    m.RawNullCount,
    m.RawExplicitBlankCount,
    m.NullOrBlankCount,
    m.InvalidNumericLexemeCount,
    m.Decimal38ConversionFailureCount,
    m.Decimal21_17OverflowCount,
    m.OriginalScaleBeyond17Count,
    m.NonZeroFractionalTailBeyond17Count,
    m.OriginalIntegerDigitsBeyond4Count,
    m.ExactDecimal21_17Count,
    m.ExactDecimalEqualityFailureCount,
    m.AnyExactPreservationFailureCount,
    m.MaximumOriginalIntegerDigits,
    m.MaximumOriginalFractionalDigits,
    m.NonZeroTailExample,
    m.FirstUnsafeRawExample,
    CASE WHEN m.DataRowCount = CASE m.WorksheetName WHEN N'Administrativ' THEN 10949 WHEN N'Gemeindereferenz (inkl. Kreise)' THEN 10949 WHEN N'Kreisreferenz' THEN 400 END AND m.RawNullCount = 0 AND m.RawExplicitBlankCount = 0 AND m.InvalidNumericLexemeCount = 0 AND m.Decimal38ConversionFailureCount = 0 AND m.Decimal21_17OverflowCount = 0 AND m.NonZeroFractionalTailBeyond17Count = 0 AND m.OriginalIntegerDigitsBeyond4Count = 0 AND m.ExactDecimalEqualityFailureCount = 0 AND m.AnyExactPreservationFailureCount = 0 THEN 'PASS' ELSE 'FAIL' END AS Status
FROM Metrics AS m
ORDER BY m.WorksheetName;

/* Every failed gate retains the original RAW text in the result. */
;WITH AreaRows AS
(
    SELECT r.SourceWorksheetId, r.SourceRowNumber, r.WorksheetName, N'col_f' AS SourceColumn, r.col_f AS RawText FROM raw.BbsrRows AS r WHERE r.SourceFileId = @SourceFileId AND r.WorksheetName IN (N'Administrativ', N'Gemeindereferenz (inkl. Kreise)') AND r.SourceRowKind = 'Data'
    UNION ALL
    SELECT r.SourceWorksheetId, r.SourceRowNumber, r.WorksheetName, N'col_d' AS SourceColumn, r.col_d AS RawText FROM raw.BbsrRows AS r WHERE r.SourceFileId = @SourceFileId AND r.WorksheetName = N'Kreisreferenz' AND r.SourceRowKind = 'Data'
), Lexical AS
(
    SELECT a.*, NULLIF(LTRIM(RTRIM(a.RawText)), N'') AS TrimmedRaw FROM AreaRows AS a
), Signed AS
(
    SELECT l.*, CASE WHEN LEFT(l.TrimmedRaw, 1) IN (N'+', N'-') THEN SUBSTRING(l.TrimmedRaw, 2, 2147483647) ELSE l.TrimmedRaw END AS UnsignedRaw FROM Lexical AS l
), Split AS
(
    SELECT s.*, CHARINDEX(N'.', s.UnsignedRaw) AS DecimalPointPosition, CASE WHEN s.UnsignedRaw IS NULL THEN NULL ELSE LEN(s.UnsignedRaw) - LEN(REPLACE(s.UnsignedRaw, N'.', N'')) END AS DecimalPointCount FROM Signed AS s
), Parts AS
(
    SELECT s.*, CASE WHEN s.DecimalPointPosition > 0 THEN LEFT(s.UnsignedRaw, s.DecimalPointPosition - 1) ELSE s.UnsignedRaw END AS IntegerPart, CASE WHEN s.DecimalPointPosition > 0 THEN SUBSTRING(s.UnsignedRaw, s.DecimalPointPosition + 1, 2147483647) ELSE N'' END AS FractionalPart, CASE WHEN s.TrimmedRaw IS NOT NULL AND s.UnsignedRaw IS NOT NULL AND s.UnsignedRaw <> N'' AND s.UnsignedRaw LIKE N'%[0-9]%' AND s.UnsignedRaw NOT LIKE N'%[^0-9.]%' AND s.DecimalPointCount BETWEEN 0 AND 1 THEN CONVERT(bit, 1) ELSE CONVERT(bit, 0) END AS IsLexicallyValid FROM Split AS s
), Parsed AS
(
    SELECT p.*, TRY_CONVERT(decimal(38,17), p.TrimmedRaw) AS ParsedDecimal38_17, TRY_CONVERT(decimal(21,17), p.TrimmedRaw) AS ParsedDecimal21_17 FROM Parts AS p
), Profiled AS
(
    SELECT p.*, CASE WHEN p.IsLexicallyValid = 1 AND p.IntegerPart NOT LIKE N'%[1-9]%' THEN 0 WHEN p.IsLexicallyValid = 1 THEN LEN(p.IntegerPart) - PATINDEX(N'%[1-9]%', p.IntegerPart) + 1 ELSE NULL END AS OriginalIntegerDigits, CASE WHEN p.IsLexicallyValid = 1 THEN LEN(p.FractionalPart) ELSE NULL END AS OriginalFractionalDigits, CASE WHEN p.IsLexicallyValid = 1 AND LEN(p.FractionalPart) > 17 AND SUBSTRING(p.FractionalPart, 18, 2147483647) LIKE N'%[1-9]%' THEN CONVERT(bit, 1) ELSE CONVERT(bit, 0) END AS NonZeroFractionalTailBeyond17 FROM Parsed AS p
), Classified AS
(
    SELECT p.*, CASE WHEN p.TrimmedRaw IS NOT NULL AND p.IsLexicallyValid = 1 AND p.ParsedDecimal38_17 IS NOT NULL AND p.ParsedDecimal21_17 IS NOT NULL AND p.OriginalIntegerDigits <= 4 AND p.NonZeroFractionalTailBeyond17 = 0 AND CONVERT(decimal(38,17), p.ParsedDecimal21_17) = p.ParsedDecimal38_17 THEN CONVERT(bit, 1) ELSE CONVERT(bit, 0) END AS IsExactlyRepresentable21_17, CASE WHEN p.TrimmedRaw IS NOT NULL AND p.IsLexicallyValid = 1 AND p.ParsedDecimal38_17 IS NULL THEN CONVERT(bit, 1) ELSE CONVERT(bit, 0) END AS IsDecimal38Failure, CASE WHEN p.TrimmedRaw IS NOT NULL AND p.IsLexicallyValid = 1 AND p.ParsedDecimal38_17 IS NOT NULL AND p.ParsedDecimal21_17 IS NULL THEN CONVERT(bit, 1) ELSE CONVERT(bit, 0) END AS IsDecimal21_17Overflow, CASE WHEN p.TrimmedRaw IS NOT NULL AND p.IsLexicallyValid = 0 THEN CONVERT(bit, 1) ELSE CONVERT(bit, 0) END AS IsInvalidNumericLexeme FROM Profiled AS p
)
SELECT 'FL25_NUMERIC_CONVERSION_FAILURE_DETAIL' AS CheckId, c.WorksheetName, c.SourceWorksheetId, c.SourceRowNumber, c.SourceColumn, c.RawText,
       CASE WHEN c.RawText IS NULL THEN 'NULL_VALUE' WHEN c.TrimmedRaw IS NULL THEN 'BLANK_VALUE' WHEN c.IsInvalidNumericLexeme = 1 THEN 'INVALID_NUMERIC_LEXEME' WHEN c.IsDecimal38Failure = 1 THEN 'DECIMAL38_PARSE_OR_OVERFLOW' WHEN c.IsDecimal21_17Overflow = 1 THEN 'DECIMAL21_17_OVERFLOW' WHEN c.OriginalIntegerDigits > 4 THEN 'INTEGER_PRECISION_BEYOND_TARGET' WHEN c.NonZeroFractionalTailBeyond17 = 1 THEN 'NONZERO_FRACTIONAL_DIGIT_BEYOND_TARGET_SCALE' WHEN c.IsExactlyRepresentable21_17 = 0 THEN 'EXACT_DECIMAL_PRESERVATION_FAILURE' ELSE 'UNCLASSIFIED_FAILURE' END AS FailureCategory,
       'FAIL' AS Status
FROM Classified AS c
WHERE c.IsExactlyRepresentable21_17 = 0 OR c.TrimmedRaw IS NULL
ORDER BY c.WorksheetName, c.SourceRowNumber;

/* -------------------------------------------------------------------------
   4. Decimal arithmetic type/scale inspection
   ------------------------------------------------------------------------- */

;WITH ArithmeticValues AS
(
    SELECT N'SUM_ADMINISTRATIV_FL25' AS ExpressionId,
           CONVERT(sql_variant, COALESCE((SELECT SUM(CONVERT(decimal(38,17), TRY_CONVERT(decimal(21,17), NULLIF(LTRIM(RTRIM(r.col_f)), N'')))) FROM raw.BbsrRows AS r WHERE r.SourceFileId = @SourceFileId AND r.WorksheetName = N'Administrativ' AND r.SourceRowKind = 'Data'), CONVERT(decimal(38,17), 0))) AS ExpressionValue,
           CONVERT(int, 17) AS ExpectedScale,
           N'SUM(decimal(38,17))' AS SafeExpressionRule
    UNION ALL
    SELECT N'SUM_KREISREFERENZ_FL25', CONVERT(sql_variant, COALESCE((SELECT SUM(CONVERT(decimal(38,17), TRY_CONVERT(decimal(21,17), NULLIF(LTRIM(RTRIM(r.col_d)), N'')))) FROM raw.BbsrRows AS r WHERE r.SourceFileId = @SourceFileId AND r.WorksheetName = N'Kreisreferenz' AND r.SourceRowKind = 'Data'), CONVERT(decimal(38,17), 0))), CONVERT(int, 17), N'SUM(decimal(38,17))'
    UNION ALL
    SELECT N'POPULATION_SUM', CONVERT(sql_variant, COALESCE((SELECT SUM(CONVERT(decimal(19,0), TRY_CONVERT(bigint, NULLIF(LTRIM(RTRIM(r.col_c)), N'')))) FROM raw.BbsrRows AS r WHERE r.SourceFileId = @SourceFileId AND r.WorksheetName = N'Kreisreferenz' AND r.SourceRowKind = 'Data'), CONVERT(decimal(38,0), 0))), CONVERT(int, 0), N'SUM(decimal(19,0))'
    UNION ALL
    SELECT N'DISTRICT_AREA_SUBTRACTION', CONVERT(sql_variant, COALESCE((SELECT TOP (1) m.MunicipalityArea - d.DistrictArea FROM (SELECT TRY_CONVERT(decimal(30,17), SUM(CONVERT(decimal(38,17), TRY_CONVERT(decimal(21,17), NULLIF(LTRIM(RTRIM(r.col_f)), N''))))) AS MunicipalityArea FROM raw.BbsrRows AS r WHERE r.SourceFileId = @SourceFileId AND r.WorksheetName = N'Administrativ' AND r.SourceRowKind = 'Data') AS m CROSS JOIN (SELECT TRY_CONVERT(decimal(30,17), SUM(CONVERT(decimal(38,17), TRY_CONVERT(decimal(21,17), NULLIF(LTRIM(RTRIM(r.col_d)), N''))))) AS DistrictArea FROM raw.BbsrRows AS r WHERE r.SourceFileId = @SourceFileId AND r.WorksheetName = N'Kreisreferenz' AND r.SourceRowKind = 'Data') AS d WHERE m.MunicipalityArea IS NOT NULL AND d.DistrictArea IS NOT NULL), CONVERT(decimal(30,17), 0))), CONVERT(int, 17), N'checked decimal(30,17) - decimal(30,17); scale 17 is required'
    UNION ALL
    SELECT N'POPULATION_OVERCOUNT_MULTIPLICATION', CONVERT(sql_variant, CONVERT(decimal(19,0), 1) * CONVERT(decimal(10,0), 1)), CONVERT(int, 0), N'decimal(19,0) * decimal(10,0); no fractional scale to lose'
    UNION ALL
    SELECT N'AREA_OVERCOUNT_MULTIPLICATION', CONVERT(sql_variant, CONVERT(decimal(21,17), 1) * CONVERT(decimal(10,0), 1)), CONVERT(int, 17), N'decimal(21,17) * decimal(10,0); preserve scale 17'
    UNION ALL
    SELECT N'POPULATION_OVERCOUNT_SUBTRACTION', CONVERT(sql_variant, CONVERT(decimal(38,0), 1) - CONVERT(decimal(38,0), 1)), CONVERT(int, 0), N'decimal(38,0) - decimal(38,0); inspect integer result type'
    UNION ALL
    SELECT N'AREA_OVERCOUNT_SUBTRACTION', CONVERT(sql_variant, CONVERT(decimal(30,17), 1) - CONVERT(decimal(30,17), 1)), CONVERT(int, 17), N'decimal(30,17) - decimal(30,17); preserve scale 17'
)
SELECT 'FL25_DECIMAL_ARITHMETIC_TYPES' AS CheckId, a.ExpressionId, SQL_VARIANT_PROPERTY(a.ExpressionValue, 'BaseType') AS ResultBaseType, CONVERT(int, SQL_VARIANT_PROPERTY(a.ExpressionValue, 'Precision')) AS ResultPrecision, CONVERT(int, SQL_VARIANT_PROPERTY(a.ExpressionValue, 'Scale')) AS ResultScale, a.ExpectedScale, a.SafeExpressionRule,
       CASE WHEN SQL_VARIANT_PROPERTY(a.ExpressionValue, 'BaseType') = 'decimal' AND CONVERT(int, SQL_VARIANT_PROPERTY(a.ExpressionValue, 'Scale')) = a.ExpectedScale THEN 'PASS' ELSE 'FAIL' END AS Status
FROM ArithmeticValues AS a
ORDER BY a.ExpressionId;

/* -------------------------------------------------------------------------
   5. Exact district area reconciliation at source precision
   ------------------------------------------------------------------------- */

;WITH AreaRows AS
(
    SELECT r.SourceWorksheetId, r.SourceRowNumber, r.WorksheetName, CONVERT(nvarchar(4000), r.col_n) AS KRS2025, CONVERT(nvarchar(4000), NULL) AS KRS_NAME, r.col_f AS RawAreaText
    FROM raw.BbsrRows AS r WHERE r.SourceFileId = @SourceFileId AND r.WorksheetName = N'Administrativ' AND r.SourceRowKind = 'Data'
    UNION ALL
    SELECT r.SourceWorksheetId, r.SourceRowNumber, r.WorksheetName, CONVERT(nvarchar(4000), r.col_a) AS KRS2025, CONVERT(nvarchar(4000), r.col_b) AS KRS_NAME, r.col_d AS RawAreaText
    FROM raw.BbsrRows AS r WHERE r.SourceFileId = @SourceFileId AND r.WorksheetName = N'Kreisreferenz' AND r.SourceRowKind = 'Data'
), Lexical AS
(
    SELECT a.*, NULLIF(LTRIM(RTRIM(a.RawAreaText)), N'') AS TrimmedRaw FROM AreaRows AS a
), Signed AS
(
    SELECT l.*, CASE WHEN LEFT(l.TrimmedRaw, 1) IN (N'+', N'-') THEN SUBSTRING(l.TrimmedRaw, 2, 2147483647) ELSE l.TrimmedRaw END AS UnsignedRaw FROM Lexical AS l
), Split AS
(
    SELECT s.*, CHARINDEX(N'.', s.UnsignedRaw) AS DecimalPointPosition, CASE WHEN s.UnsignedRaw IS NULL THEN NULL ELSE LEN(s.UnsignedRaw) - LEN(REPLACE(s.UnsignedRaw, N'.', N'')) END AS DecimalPointCount FROM Signed AS s
), Parts AS
(
    SELECT s.*, CASE WHEN s.DecimalPointPosition > 0 THEN LEFT(s.UnsignedRaw, s.DecimalPointPosition - 1) ELSE s.UnsignedRaw END AS IntegerPart, CASE WHEN s.DecimalPointPosition > 0 THEN SUBSTRING(s.UnsignedRaw, s.DecimalPointPosition + 1, 2147483647) ELSE N'' END AS FractionalPart, CASE WHEN s.TrimmedRaw IS NOT NULL AND s.UnsignedRaw IS NOT NULL AND s.UnsignedRaw <> N'' AND s.UnsignedRaw LIKE N'%[0-9]%' AND s.UnsignedRaw NOT LIKE N'%[^0-9.]%' AND s.DecimalPointCount BETWEEN 0 AND 1 THEN CONVERT(bit, 1) ELSE CONVERT(bit, 0) END AS IsLexicallyValid FROM Split AS s
), Parsed AS
(
    SELECT p.*, TRY_CONVERT(decimal(38,17), p.TrimmedRaw) AS ParsedDecimal38_17, TRY_CONVERT(decimal(21,17), p.TrimmedRaw) AS ParsedDecimal21_17 FROM Parts AS p
), Profiled AS
(
    SELECT p.*, CASE WHEN p.IsLexicallyValid = 1 AND p.IntegerPart NOT LIKE N'%[1-9]%' THEN 0 WHEN p.IsLexicallyValid = 1 THEN LEN(p.IntegerPart) - PATINDEX(N'%[1-9]%', p.IntegerPart) + 1 ELSE NULL END AS OriginalIntegerDigits, CASE WHEN p.IsLexicallyValid = 1 THEN LEN(p.FractionalPart) ELSE NULL END AS OriginalFractionalDigits, CASE WHEN p.IsLexicallyValid = 1 AND LEN(p.FractionalPart) > 17 AND SUBSTRING(p.FractionalPart, 18, 2147483647) LIKE N'%[1-9]%' THEN CONVERT(bit, 1) ELSE CONVERT(bit, 0) END AS NonZeroFractionalTailBeyond17 FROM Parsed AS p
), SafeValues AS
(
    SELECT p.*, CASE WHEN p.TrimmedRaw IS NOT NULL AND p.IsLexicallyValid = 1 AND p.ParsedDecimal38_17 IS NOT NULL AND p.ParsedDecimal21_17 IS NOT NULL AND p.OriginalIntegerDigits <= 4 AND p.NonZeroFractionalTailBeyond17 = 0 AND CONVERT(decimal(38,17), p.ParsedDecimal21_17) = p.ParsedDecimal38_17 THEN p.ParsedDecimal21_17 ELSE NULL END AS SafeArea, CASE WHEN p.TrimmedRaw IS NULL OR p.IsLexicallyValid = 0 OR p.ParsedDecimal38_17 IS NULL OR p.ParsedDecimal21_17 IS NULL OR p.OriginalIntegerDigits > 4 OR p.NonZeroFractionalTailBeyond17 = 1 OR (p.ParsedDecimal38_17 IS NOT NULL AND p.ParsedDecimal21_17 IS NOT NULL AND CONVERT(decimal(38,17), p.ParsedDecimal21_17) <> p.ParsedDecimal38_17) THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END AS InvalidAreaFlag FROM Profiled AS p
), MunicipalityAreaByDistrict AS
(
    SELECT s.KRS2025, COUNT_BIG(*) AS MunicipalityRowCount, SUM(s.InvalidAreaFlag) AS MunicipalityInvalidAreaCount, SUM(CASE WHEN s.SafeArea IS NOT NULL THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END) AS MunicipalitySafeAreaValueCount, SUM(CONVERT(decimal(38,17), s.SafeArea)) AS MunicipalityAreaSum
    FROM SafeValues AS s WHERE s.WorksheetName = N'Administrativ' GROUP BY s.KRS2025
), DistrictAreaRows AS
(
    SELECT s.SourceWorksheetId, s.SourceRowNumber, s.KRS2025, s.KRS_NAME, s.RawAreaText AS DistrictRawAreaText, s.SafeArea AS DistrictArea, s.InvalidAreaFlag AS DistrictInvalidAreaFlag
    FROM SafeValues AS s WHERE s.WorksheetName = N'Kreisreferenz'
), ComparisonInputs AS
(
    SELECT d.SourceWorksheetId, d.SourceRowNumber, d.KRS2025, d.KRS_NAME, m.MunicipalityRowCount, m.MunicipalityInvalidAreaCount, m.MunicipalitySafeAreaValueCount, m.MunicipalityAreaSum, d.DistrictRawAreaText, d.DistrictArea, d.DistrictInvalidAreaFlag,
           TRY_CONVERT(decimal(30,17), m.MunicipalityAreaSum) AS MunicipalityAreaDifferenceOperand,
           TRY_CONVERT(decimal(30,17), d.DistrictArea) AS DistrictAreaDifferenceOperand
    FROM DistrictAreaRows AS d LEFT JOIN MunicipalityAreaByDistrict AS m ON m.KRS2025 = d.KRS2025
), Comparison AS
(
    SELECT c.SourceWorksheetId, c.SourceRowNumber, c.KRS2025, c.KRS_NAME, c.MunicipalityRowCount, c.MunicipalityInvalidAreaCount, c.MunicipalitySafeAreaValueCount, c.MunicipalityAreaSum, c.DistrictRawAreaText, c.DistrictArea, c.DistrictInvalidAreaFlag,
           CASE WHEN c.DistrictInvalidAreaFlag > 0 OR c.MunicipalityRowCount IS NULL OR c.MunicipalityInvalidAreaCount > 0 OR c.MunicipalitySafeAreaValueCount <> c.MunicipalityRowCount OR c.MunicipalityAreaSum IS NULL OR c.DistrictArea IS NULL OR c.MunicipalityAreaDifferenceOperand IS NULL OR c.DistrictAreaDifferenceOperand IS NULL OR CONVERT(decimal(38,17), c.MunicipalityAreaDifferenceOperand) <> c.MunicipalityAreaSum OR CONVERT(decimal(38,17), c.DistrictAreaDifferenceOperand) <> c.DistrictArea THEN 'INVALID_OR_MISSING' WHEN c.MunicipalityAreaDifferenceOperand = c.DistrictAreaDifferenceOperand THEN 'EXACT_MATCH' ELSE 'SOURCE_VALUES_DIFFER' END AS ReconciliationClassification,
           CASE WHEN c.DistrictInvalidAreaFlag = 0 AND c.MunicipalityRowCount IS NOT NULL AND c.MunicipalityInvalidAreaCount = 0 AND c.MunicipalitySafeAreaValueCount = c.MunicipalityRowCount AND c.MunicipalityAreaSum IS NOT NULL AND c.DistrictArea IS NOT NULL AND c.MunicipalityAreaDifferenceOperand IS NOT NULL AND c.DistrictAreaDifferenceOperand IS NOT NULL AND CONVERT(decimal(38,17), c.MunicipalityAreaDifferenceOperand) = c.MunicipalityAreaSum AND CONVERT(decimal(38,17), c.DistrictAreaDifferenceOperand) = c.DistrictArea THEN c.MunicipalityAreaDifferenceOperand - c.DistrictAreaDifferenceOperand ELSE NULL END AS ExactDifference
    FROM ComparisonInputs AS c
)
SELECT 'FL25_DISTRICT_RECONCILIATION_DETAIL' AS CheckId, c.SourceWorksheetId, c.SourceRowNumber, c.KRS2025, c.KRS_NAME, c.MunicipalityRowCount, c.MunicipalityInvalidAreaCount, c.MunicipalitySafeAreaValueCount, c.MunicipalityAreaSum, c.DistrictRawAreaText, c.DistrictArea, c.ExactDifference, CASE WHEN c.ExactDifference IS NULL THEN NULL ELSE ABS(c.ExactDifference) END AS AbsoluteDifference, c.ReconciliationClassification, CASE WHEN c.ReconciliationClassification = 'EXACT_MATCH' THEN 'PASS' ELSE 'FAIL' END AS Status
FROM Comparison AS c
ORDER BY c.KRS2025, c.SourceRowNumber;

;WITH AreaRows AS
(
    SELECT r.SourceWorksheetId, r.SourceRowNumber, r.WorksheetName, CONVERT(nvarchar(4000), r.col_n) AS KRS2025, CONVERT(nvarchar(4000), NULL) AS KRS_NAME, r.col_f AS RawAreaText FROM raw.BbsrRows AS r WHERE r.SourceFileId = @SourceFileId AND r.WorksheetName = N'Administrativ' AND r.SourceRowKind = 'Data'
    UNION ALL
    SELECT r.SourceWorksheetId, r.SourceRowNumber, r.WorksheetName, CONVERT(nvarchar(4000), r.col_a) AS KRS2025, CONVERT(nvarchar(4000), r.col_b) AS KRS_NAME, r.col_d AS RawAreaText FROM raw.BbsrRows AS r WHERE r.SourceFileId = @SourceFileId AND r.WorksheetName = N'Kreisreferenz' AND r.SourceRowKind = 'Data'
), Lexical AS
(
    SELECT a.*, NULLIF(LTRIM(RTRIM(a.RawAreaText)), N'') AS TrimmedRaw FROM AreaRows AS a
), Signed AS
(
    SELECT l.*, CASE WHEN LEFT(l.TrimmedRaw, 1) IN (N'+', N'-') THEN SUBSTRING(l.TrimmedRaw, 2, 2147483647) ELSE l.TrimmedRaw END AS UnsignedRaw FROM Lexical AS l
), Split AS
(
    SELECT s.*, CHARINDEX(N'.', s.UnsignedRaw) AS DecimalPointPosition, CASE WHEN s.UnsignedRaw IS NULL THEN NULL ELSE LEN(s.UnsignedRaw) - LEN(REPLACE(s.UnsignedRaw, N'.', N'')) END AS DecimalPointCount FROM Signed AS s
), Parts AS
(
    SELECT s.*, CASE WHEN s.DecimalPointPosition > 0 THEN LEFT(s.UnsignedRaw, s.DecimalPointPosition - 1) ELSE s.UnsignedRaw END AS IntegerPart, CASE WHEN s.DecimalPointPosition > 0 THEN SUBSTRING(s.UnsignedRaw, s.DecimalPointPosition + 1, 2147483647) ELSE N'' END AS FractionalPart, CASE WHEN s.TrimmedRaw IS NOT NULL AND s.UnsignedRaw IS NOT NULL AND s.UnsignedRaw <> N'' AND s.UnsignedRaw LIKE N'%[0-9]%' AND s.UnsignedRaw NOT LIKE N'%[^0-9.]%' AND s.DecimalPointCount BETWEEN 0 AND 1 THEN CONVERT(bit, 1) ELSE CONVERT(bit, 0) END AS IsLexicallyValid FROM Split AS s
), Parsed AS
(
    SELECT p.*, TRY_CONVERT(decimal(38,17), p.TrimmedRaw) AS ParsedDecimal38_17, TRY_CONVERT(decimal(21,17), p.TrimmedRaw) AS ParsedDecimal21_17 FROM Parts AS p
), Profiled AS
(
    SELECT p.*, CASE WHEN p.IsLexicallyValid = 1 AND p.IntegerPart NOT LIKE N'%[1-9]%' THEN 0 WHEN p.IsLexicallyValid = 1 THEN LEN(p.IntegerPart) - PATINDEX(N'%[1-9]%', p.IntegerPart) + 1 ELSE NULL END AS OriginalIntegerDigits, CASE WHEN p.IsLexicallyValid = 1 THEN LEN(p.FractionalPart) ELSE NULL END AS OriginalFractionalDigits, CASE WHEN p.IsLexicallyValid = 1 AND LEN(p.FractionalPart) > 17 AND SUBSTRING(p.FractionalPart, 18, 2147483647) LIKE N'%[1-9]%' THEN CONVERT(bit, 1) ELSE CONVERT(bit, 0) END AS NonZeroFractionalTailBeyond17 FROM Parsed AS p
), SafeValues AS
(
    SELECT p.*, CASE WHEN p.TrimmedRaw IS NOT NULL AND p.IsLexicallyValid = 1 AND p.ParsedDecimal38_17 IS NOT NULL AND p.ParsedDecimal21_17 IS NOT NULL AND p.OriginalIntegerDigits <= 4 AND p.NonZeroFractionalTailBeyond17 = 0 AND CONVERT(decimal(38,17), p.ParsedDecimal21_17) = p.ParsedDecimal38_17 THEN p.ParsedDecimal21_17 ELSE NULL END AS SafeArea, CASE WHEN p.TrimmedRaw IS NULL OR p.IsLexicallyValid = 0 OR p.ParsedDecimal38_17 IS NULL OR p.ParsedDecimal21_17 IS NULL OR p.OriginalIntegerDigits > 4 OR p.NonZeroFractionalTailBeyond17 = 1 OR (p.ParsedDecimal38_17 IS NOT NULL AND p.ParsedDecimal21_17 IS NOT NULL AND CONVERT(decimal(38,17), p.ParsedDecimal21_17) <> p.ParsedDecimal38_17) THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END AS InvalidAreaFlag FROM Profiled AS p
), MunicipalityAreaByDistrict AS
(
    SELECT s.KRS2025, COUNT_BIG(*) AS MunicipalityRowCount, SUM(s.InvalidAreaFlag) AS MunicipalityInvalidAreaCount, SUM(CASE WHEN s.SafeArea IS NOT NULL THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END) AS MunicipalitySafeAreaValueCount, SUM(CONVERT(decimal(38,17), s.SafeArea)) AS MunicipalityAreaSum FROM SafeValues AS s WHERE s.WorksheetName = N'Administrativ' GROUP BY s.KRS2025
), DistrictAreaRows AS
(
    SELECT s.SourceWorksheetId, s.SourceRowNumber, s.KRS2025, s.KRS_NAME, s.RawAreaText AS DistrictRawAreaText, s.SafeArea AS DistrictArea, s.InvalidAreaFlag AS DistrictInvalidAreaFlag FROM SafeValues AS s WHERE s.WorksheetName = N'Kreisreferenz'
), ComparisonInputs AS
(
    SELECT d.SourceWorksheetId, d.SourceRowNumber, d.KRS2025, d.KRS_NAME, m.MunicipalityRowCount, m.MunicipalityInvalidAreaCount, m.MunicipalitySafeAreaValueCount, m.MunicipalityAreaSum, d.DistrictRawAreaText, d.DistrictArea, d.DistrictInvalidAreaFlag, TRY_CONVERT(decimal(30,17), m.MunicipalityAreaSum) AS MunicipalityAreaDifferenceOperand, TRY_CONVERT(decimal(30,17), d.DistrictArea) AS DistrictAreaDifferenceOperand
    FROM DistrictAreaRows AS d LEFT JOIN MunicipalityAreaByDistrict AS m ON m.KRS2025 = d.KRS2025
), Comparison AS
(
    SELECT c.SourceWorksheetId, c.SourceRowNumber, c.KRS2025, c.KRS_NAME, c.MunicipalityRowCount, c.MunicipalityInvalidAreaCount, c.MunicipalitySafeAreaValueCount, c.MunicipalityAreaSum, c.DistrictRawAreaText, c.DistrictArea, c.DistrictInvalidAreaFlag, CASE WHEN c.DistrictInvalidAreaFlag > 0 OR c.MunicipalityRowCount IS NULL OR c.MunicipalityInvalidAreaCount > 0 OR c.MunicipalitySafeAreaValueCount <> c.MunicipalityRowCount OR c.MunicipalityAreaSum IS NULL OR c.DistrictArea IS NULL OR c.MunicipalityAreaDifferenceOperand IS NULL OR c.DistrictAreaDifferenceOperand IS NULL OR CONVERT(decimal(38,17), c.MunicipalityAreaDifferenceOperand) <> c.MunicipalityAreaSum OR CONVERT(decimal(38,17), c.DistrictAreaDifferenceOperand) <> c.DistrictArea THEN 'INVALID_OR_MISSING' WHEN c.MunicipalityAreaDifferenceOperand = c.DistrictAreaDifferenceOperand THEN 'EXACT_MATCH' ELSE 'SOURCE_VALUES_DIFFER' END AS ReconciliationClassification, CASE WHEN c.DistrictInvalidAreaFlag = 0 AND c.MunicipalityRowCount IS NOT NULL AND c.MunicipalityInvalidAreaCount = 0 AND c.MunicipalitySafeAreaValueCount = c.MunicipalityRowCount AND c.MunicipalityAreaSum IS NOT NULL AND c.DistrictArea IS NOT NULL AND c.MunicipalityAreaDifferenceOperand IS NOT NULL AND c.DistrictAreaDifferenceOperand IS NOT NULL AND CONVERT(decimal(38,17), c.MunicipalityAreaDifferenceOperand) = c.MunicipalityAreaSum AND CONVERT(decimal(38,17), c.DistrictAreaDifferenceOperand) = c.DistrictArea THEN c.MunicipalityAreaDifferenceOperand - c.DistrictAreaDifferenceOperand ELSE NULL END AS ExactDifference
    FROM ComparisonInputs AS c
), Summary AS
(
    SELECT COUNT_BIG(*) AS DistrictRowCount, COALESCE(SUM(CASE WHEN ReconciliationClassification = 'EXACT_MATCH' THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0)) AS ExactMatchCount, COALESCE(SUM(CASE WHEN ReconciliationClassification = 'SOURCE_VALUES_DIFFER' THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0)) AS SourceValuesDifferCount, COALESCE(SUM(CASE WHEN ReconciliationClassification = 'INVALID_OR_MISSING' THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0)) AS InvalidOrMissingCount, MAX(CASE WHEN ReconciliationClassification = 'SOURCE_VALUES_DIFFER' THEN ABS(ExactDifference) ELSE NULL END) AS MaximumAbsoluteDifference FROM Comparison
)
SELECT 'FL25_DISTRICT_RECONCILIATION' AS CheckId, s.DistrictRowCount, CONVERT(bigint, 400) AS ExpectedDistrictRowCount, s.ExactMatchCount, s.SourceValuesDifferCount, s.InvalidOrMissingCount, s.MaximumAbsoluteDifference, CASE WHEN s.SourceValuesDifferCount > 0 THEN 'SOURCE_VALUES_DIFFER' WHEN s.InvalidOrMissingCount > 0 THEN 'INVALID_OR_MISSING' ELSE 'EXACT_MATCH' END AS ReconciliationResult, CASE WHEN s.DistrictRowCount = 400 AND s.ExactMatchCount = 400 AND s.SourceValuesDifferCount = 0 AND s.InvalidOrMissingCount = 0 THEN 'PASS' ELSE 'FAIL' END AS Status
FROM Summary AS s;

/* -------------------------------------------------------------------------
   6. RAW regional memberships and exact double-counting assessment
   ------------------------------------------------------------------------- */

;WITH DistrictRaw AS
(
    SELECT CONVERT(nvarchar(4000), r.col_a) AS KRS2025, r.col_c AS RawPopulationText, r.col_d AS RawAreaText
    FROM raw.BbsrRows AS r WHERE r.SourceFileId = @SourceFileId AND r.WorksheetName = N'Kreisreferenz' AND r.SourceRowKind = 'Data'
), DistrictText AS
(
    SELECT d.*, NULLIF(LTRIM(RTRIM(d.RawPopulationText)), N'') AS PopulationText, NULLIF(LTRIM(RTRIM(d.RawAreaText)), N'') AS AreaText FROM DistrictRaw AS d
), DistrictSigned AS
(
    SELECT d.*, CASE WHEN LEFT(d.PopulationText, 1) IN (N'+', N'-') THEN SUBSTRING(d.PopulationText, 2, 2147483647) ELSE d.PopulationText END AS PopulationUnsigned, CASE WHEN LEFT(d.AreaText, 1) IN (N'+', N'-') THEN SUBSTRING(d.AreaText, 2, 2147483647) ELSE d.AreaText END AS AreaUnsigned FROM DistrictText AS d
), DistrictSplit AS
(
    SELECT d.*, CHARINDEX(N'.', d.AreaUnsigned) AS AreaDecimalPointPosition, CASE WHEN d.AreaUnsigned IS NULL THEN NULL ELSE LEN(d.AreaUnsigned) - LEN(REPLACE(d.AreaUnsigned, N'.', N'')) END AS AreaDecimalPointCount FROM DistrictSigned AS d
), DistrictParts AS
(
    SELECT d.*, CASE WHEN d.AreaDecimalPointPosition > 0 THEN LEFT(d.AreaUnsigned, d.AreaDecimalPointPosition - 1) ELSE d.AreaUnsigned END AS AreaIntegerPart, CASE WHEN d.AreaDecimalPointPosition > 0 THEN SUBSTRING(d.AreaUnsigned, d.AreaDecimalPointPosition + 1, 2147483647) ELSE N'' END AS AreaFractionalPart FROM DistrictSplit AS d
), DistrictParsed AS
(
    SELECT d.*, CASE WHEN d.PopulationText IS NOT NULL AND d.PopulationUnsigned <> N'' AND d.PopulationUnsigned NOT LIKE N'%[^0-9]%' THEN CONVERT(bit, 1) ELSE CONVERT(bit, 0) END AS IsPopulationLexicallyValid, CASE WHEN d.AreaText IS NOT NULL AND d.AreaUnsigned <> N'' AND d.AreaUnsigned LIKE N'%[0-9]%' AND d.AreaUnsigned NOT LIKE N'%[^0-9.]%' AND d.AreaDecimalPointCount BETWEEN 0 AND 1 THEN CONVERT(bit, 1) ELSE CONVERT(bit, 0) END AS IsAreaLexicallyValid, TRY_CONVERT(bigint, d.PopulationText) AS ParsedPopulation, TRY_CONVERT(decimal(38,17), d.AreaText) AS ParsedArea38_17, TRY_CONVERT(decimal(21,17), d.AreaText) AS ParsedArea21_17 FROM DistrictParts AS d
), DistrictProfiled AS
(
    SELECT d.*, CASE WHEN d.IsAreaLexicallyValid = 1 AND d.AreaIntegerPart NOT LIKE N'%[1-9]%' THEN 0 WHEN d.IsAreaLexicallyValid = 1 THEN LEN(d.AreaIntegerPart) - PATINDEX(N'%[1-9]%', d.AreaIntegerPart) + 1 ELSE NULL END AS OriginalAreaIntegerDigits, CASE WHEN d.IsAreaLexicallyValid = 1 THEN LEN(d.AreaFractionalPart) ELSE NULL END AS OriginalAreaFractionalDigits FROM DistrictParsed AS d
), DistrictFacts AS
(
    SELECT d.KRS2025, d.RawPopulationText, d.RawAreaText, CASE WHEN d.IsPopulationLexicallyValid = 1 AND d.ParsedPopulation IS NOT NULL THEN d.ParsedPopulation ELSE NULL END AS DistrictPopulation, CASE WHEN d.IsAreaLexicallyValid = 1 AND d.ParsedArea38_17 IS NOT NULL AND d.ParsedArea21_17 IS NOT NULL AND d.OriginalAreaIntegerDigits <= 4 AND (d.OriginalAreaFractionalDigits <= 17 OR SUBSTRING(d.AreaFractionalPart, 18, 2147483647) NOT LIKE N'%[1-9]%') AND CONVERT(decimal(38,17), d.ParsedArea21_17) = d.ParsedArea38_17 THEN d.ParsedArea21_17 ELSE NULL END AS DistrictArea, CASE WHEN d.PopulationText IS NULL OR d.IsPopulationLexicallyValid = 0 OR d.ParsedPopulation IS NULL THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END AS PopulationInvalidFlag, CASE WHEN d.AreaText IS NULL OR d.IsAreaLexicallyValid = 0 OR d.ParsedArea38_17 IS NULL OR d.ParsedArea21_17 IS NULL OR d.OriginalAreaIntegerDigits > 4 OR (d.OriginalAreaFractionalDigits > 17 AND SUBSTRING(d.AreaFractionalPart, 18, 2147483647) LIKE N'%[1-9]%') OR (d.ParsedArea38_17 IS NOT NULL AND d.ParsedArea21_17 IS NOT NULL AND CONVERT(decimal(38,17), d.ParsedArea21_17) <> d.ParsedArea38_17) THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END AS AreaInvalidFlag FROM DistrictProfiled AS d
), DistrictKeyCounts AS
(
    SELECT d.KRS2025, COUNT_BIG(*) AS KeyRowCount FROM DistrictFacts AS d GROUP BY d.KRS2025
), RegionSourceRows AS
(
    SELECT r.WorksheetName, r.SourceWorksheetId, r.SourceRowNumber, CONVERT(nvarchar(4000), r.col_a) AS KRS2025, r.col_c AS RegionCode, r.col_d AS RegionName, CASE WHEN r.WorksheetName = N'Metropolregionen' AND r.col_c = N'999' AND r.col_d = N'keine Metropolregion' THEN 'NO_REGION' WHEN r.WorksheetName = N'Grenzregionen' AND r.col_c = N'99' AND r.col_d = N'keine Grenzregion' THEN 'NO_REGION' WHEN NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(4000), r.col_a))), N'') IS NULL OR NULLIF(LTRIM(RTRIM(r.col_c)), N'') IS NULL OR NULLIF(LTRIM(RTRIM(r.col_d)), N'') IS NULL THEN 'INVALID_OR_MISSING' ELSE 'MEMBER' END AS MembershipStatus
    FROM raw.BbsrRows AS r WHERE r.SourceFileId = @SourceFileId AND r.SourceRowKind = 'Data' AND r.WorksheetName IN (N'Metropolregionen', N'Grenzregionen')
), MemberRows AS
(
    SELECT s.* FROM RegionSourceRows AS s WHERE s.MembershipStatus = 'MEMBER'
), ValidDistrictFacts AS
(
    SELECT d.* FROM DistrictFacts AS d WHERE NULLIF(LTRIM(RTRIM(d.KRS2025)), N'') IS NOT NULL AND d.DistrictPopulation IS NOT NULL AND d.DistrictArea IS NOT NULL AND d.PopulationInvalidFlag = 0 AND d.AreaInvalidFlag = 0
), RegionWorksheetCounts AS
(
    SELECT COALESCE(SUM(CASE WHEN s.WorksheetName = N'Metropolregionen' THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0)) AS MetropolitanRowCount, COALESCE(SUM(CASE WHEN s.WorksheetName = N'Grenzregionen' THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0)) AS BorderRowCount, COALESCE(SUM(CASE WHEN s.MembershipStatus = 'NO_REGION' THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0)) AS ExplicitNoRegionRowCount, COALESCE(SUM(CASE WHEN s.MembershipStatus = 'INVALID_OR_MISSING' OR NULLIF(LTRIM(RTRIM(s.KRS2025)), N'') IS NULL THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0)) AS InvalidOrMissingRegionRowCount
    FROM RegionSourceRows AS s
), DistrictFactProfile AS
(
    SELECT COUNT_BIG(*) AS RawDistrictRowCount, COUNT_BIG(DISTINCT d.KRS2025) AS DistinctDistrictCount, COALESCE(SUM(CASE WHEN NULLIF(LTRIM(RTRIM(d.KRS2025)), N'') IS NULL THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0)) AS NullOrBlankDistrictKeyCount, COALESCE(SUM(CASE WHEN d.PopulationInvalidFlag = 1 THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0)) AS PopulationInvalidCount, COALESCE(SUM(CASE WHEN d.AreaInvalidFlag = 1 THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0)) AS AreaInvalidCount, (SELECT COALESCE(SUM(CASE WHEN k.KeyRowCount > 1 THEN k.KeyRowCount - CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0)) FROM DistrictKeyCounts AS k) AS DuplicateDistrictKeyRowCount
    FROM DistrictFacts AS d
), RegionOrphans AS
(
    SELECT s.*
    FROM RegionSourceRows AS s
    WHERE s.MembershipStatus IN ('MEMBER', 'NO_REGION')
      AND NULLIF(LTRIM(RTRIM(s.KRS2025)), N'') IS NOT NULL
      AND NOT EXISTS (SELECT 1 FROM DistrictFacts AS d WHERE d.KRS2025 = s.KRS2025)
), SafeMembershipTotals AS
(
    SELECT COUNT_BIG(DISTINCT d.KRS2025) AS DistinctCoveredDistricts, COALESCE(SUM(CONVERT(decimal(19,0), d.DistrictPopulation)), CONVERT(decimal(38,0), 0)) AS SafeMembershipPopulation, TRY_CONVERT(decimal(30,17), COALESCE(SUM(CONVERT(decimal(38,17), d.DistrictArea)), CONVERT(decimal(38,17), 0))) AS SafeMembershipArea, CASE WHEN TRY_CONVERT(decimal(30,17), COALESCE(SUM(CONVERT(decimal(38,17), d.DistrictArea)), CONVERT(decimal(38,17), 0))) IS NULL THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END AS SafeMembershipAreaNarrowingFailureCount
    FROM ValidDistrictFacts AS d WHERE EXISTS (SELECT 1 FROM MemberRows AS m WHERE m.KRS2025 = d.KRS2025)
), NaiveMembershipTotals AS
(
    SELECT COUNT_BIG(*) AS NaiveJoinedRows, COALESCE(SUM(CONVERT(decimal(19,0), d.DistrictPopulation)), CONVERT(decimal(38,0), 0)) AS NaivePopulation, TRY_CONVERT(decimal(30,17), COALESCE(SUM(CONVERT(decimal(38,17), d.DistrictArea)), CONVERT(decimal(38,17), 0))) AS NaiveArea, CASE WHEN TRY_CONVERT(decimal(30,17), COALESCE(SUM(CONVERT(decimal(38,17), d.DistrictArea)), CONVERT(decimal(38,17), 0))) IS NULL THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END AS NaiveAreaNarrowingFailureCount
    FROM ValidDistrictFacts AS d INNER JOIN MemberRows AS m ON m.KRS2025 = d.KRS2025
), BaseTotals AS
(
    SELECT COUNT_BIG(*) AS ValidDistrictCount, COALESCE(SUM(CONVERT(decimal(19,0), d.DistrictPopulation)), CONVERT(decimal(38,0), 0)) AS BasePopulation, TRY_CONVERT(decimal(30,17), COALESCE(SUM(CONVERT(decimal(38,17), d.DistrictArea)), CONVERT(decimal(38,17), 0))) AS BaseArea, CASE WHEN TRY_CONVERT(decimal(30,17), COALESCE(SUM(CONVERT(decimal(38,17), d.DistrictArea)), CONVERT(decimal(38,17), 0))) IS NULL THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END AS BaseAreaNarrowingFailureCount
    FROM ValidDistrictFacts AS d
), MemberCounts AS
(
    SELECT m.KRS2025, COUNT_BIG(*) AS LegitimateMembershipRowCount FROM MemberRows AS m GROUP BY m.KRS2025
), ValidMultipleMemberships AS
(
    SELECT c.KRS2025, c.LegitimateMembershipRowCount, d.DistrictPopulation, d.DistrictArea, TRY_CONVERT(decimal(10,0), c.LegitimateMembershipRowCount - CONVERT(bigint, 1)) AS SafeOvercountFactor
    FROM MemberCounts AS c INNER JOIN ValidDistrictFacts AS d ON d.KRS2025 = c.KRS2025 WHERE c.LegitimateMembershipRowCount > 1
), OrphanSummary AS
(
    SELECT COUNT_BIG(*) AS OrphanRegionReferenceCount FROM RegionOrphans
), MultipleSummary AS
(
    SELECT COUNT_BIG(*) AS MultipleMembershipDistrictCount, COALESCE(SUM(CASE WHEN SafeOvercountFactor IS NULL THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END), CONVERT(bigint, 0)) AS OvercountFactorBoundFailureCount FROM ValidMultipleMemberships
)
SELECT 'FL25_RAW_DOUBLE_COUNTING' AS CheckId, p.RawDistrictRowCount, p.DistinctDistrictCount, p.NullOrBlankDistrictKeyCount, p.DuplicateDistrictKeyRowCount, p.PopulationInvalidCount, p.AreaInvalidCount, w.MetropolitanRowCount, CONVERT(bigint, 448) AS ExpectedMetropolitanRowCount, w.BorderRowCount, CONVERT(bigint, 408) AS ExpectedBorderRowCount, w.ExplicitNoRegionRowCount, w.InvalidOrMissingRegionRowCount, o.OrphanRegionReferenceCount, b.ValidDistrictCount, b.BasePopulation, b.BaseArea, b.BaseAreaNarrowingFailureCount, s.DistinctCoveredDistricts, s.SafeMembershipPopulation, s.SafeMembershipArea, s.SafeMembershipAreaNarrowingFailureCount, n.NaiveJoinedRows, n.NaivePopulation, n.NaiveArea, n.NaiveAreaNarrowingFailureCount, n.NaiveJoinedRows - s.DistinctCoveredDistricts AS NaiveRowMultiplicationCount, n.NaivePopulation - s.SafeMembershipPopulation AS NaivePopulationOvercount, n.NaiveArea - s.SafeMembershipArea AS NaiveAreaOvercount, ms.MultipleMembershipDistrictCount, ms.OvercountFactorBoundFailureCount,
       CASE WHEN p.RawDistrictRowCount = 400 AND p.DistinctDistrictCount = 400 AND p.NullOrBlankDistrictKeyCount = 0 AND p.DuplicateDistrictKeyRowCount = 0 AND o.OrphanRegionReferenceCount = 0 AND w.InvalidOrMissingRegionRowCount = 0 AND w.MetropolitanRowCount = 448 AND w.BorderRowCount = 408 THEN 'PASS' ELSE 'FAIL' END AS SourceIntegrityStatus,
       CASE WHEN p.PopulationInvalidCount = 0 AND p.AreaInvalidCount = 0 THEN 'PASS' ELSE 'FAIL' END AS NumericConversionStatus,
       CASE WHEN ms.OvercountFactorBoundFailureCount = 0 AND b.BaseAreaNarrowingFailureCount = 0 AND s.SafeMembershipAreaNarrowingFailureCount = 0 AND n.NaiveAreaNarrowingFailureCount = 0 THEN 'PASS' ELSE 'FAIL' END AS ExactOvercountArithmeticStatus,
       CASE WHEN n.NaiveJoinedRows > s.DistinctCoveredDistricts THEN 'EXPECTED_REGION_MEMBERSHIP_MULTIPLICATION' ELSE 'NO_MULTIPLICATION_OBSERVED' END AS NaiveJoinAssessment,
       CASE WHEN p.RawDistrictRowCount = 400 AND p.DistinctDistrictCount = 400 AND p.NullOrBlankDistrictKeyCount = 0 AND p.DuplicateDistrictKeyRowCount = 0 AND p.PopulationInvalidCount = 0 AND p.AreaInvalidCount = 0 AND w.MetropolitanRowCount = 448 AND w.BorderRowCount = 408 AND w.InvalidOrMissingRegionRowCount = 0 AND o.OrphanRegionReferenceCount = 0 AND ms.OvercountFactorBoundFailureCount = 0 AND b.BaseAreaNarrowingFailureCount = 0 AND s.SafeMembershipAreaNarrowingFailureCount = 0 AND n.NaiveAreaNarrowingFailureCount = 0 THEN 'PASS' ELSE 'FAIL' END AS Status
FROM DistrictFactProfile AS p CROSS JOIN RegionWorksheetCounts AS w CROSS JOIN OrphanSummary AS o CROSS JOIN BaseTotals AS b CROSS JOIN SafeMembershipTotals AS s CROSS JOIN NaiveMembershipTotals AS n CROSS JOIN MultipleSummary AS ms;

;WITH RegionSourceRows AS
(
    SELECT r.WorksheetName, r.SourceWorksheetId, r.SourceRowNumber, CONVERT(nvarchar(4000), r.col_a) AS KRS2025, r.col_c AS RegionCode, r.col_d AS RegionName, CASE WHEN r.WorksheetName = N'Metropolregionen' AND r.col_c = N'999' AND r.col_d = N'keine Metropolregion' THEN 'NO_REGION' WHEN r.WorksheetName = N'Grenzregionen' AND r.col_c = N'99' AND r.col_d = N'keine Grenzregion' THEN 'NO_REGION' WHEN NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(4000), r.col_a))), N'') IS NULL OR NULLIF(LTRIM(RTRIM(r.col_c)), N'') IS NULL OR NULLIF(LTRIM(RTRIM(r.col_d)), N'') IS NULL THEN 'INVALID_OR_MISSING' ELSE 'MEMBER' END AS MembershipStatus
    FROM raw.BbsrRows AS r WHERE r.SourceFileId = @SourceFileId AND r.SourceRowKind = 'Data' AND r.WorksheetName IN (N'Metropolregionen', N'Grenzregionen')
)
SELECT 'FL25_REGION_CLASSIFICATION' AS CheckId, r.WorksheetName, r.MembershipStatus, COUNT_BIG(*) AS SourceRowCount, SUM(CASE WHEN r.MembershipStatus = 'NO_REGION' THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END) AS ExplicitNoRegionCount, SUM(CASE WHEN r.MembershipStatus = 'MEMBER' THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END) AS LegitimateMemberCount, CASE WHEN r.MembershipStatus = 'INVALID_OR_MISSING' OR SUM(CASE WHEN NULLIF(LTRIM(RTRIM(r.KRS2025)), N'') IS NULL THEN CONVERT(bigint, 1) ELSE CONVERT(bigint, 0) END) > 0 THEN 'FAIL' ELSE 'PASS' END AS Status
FROM RegionSourceRows AS r
GROUP BY r.WorksheetName, r.MembershipStatus
ORDER BY r.WorksheetName, r.MembershipStatus;

;WITH DistrictKeys AS
(
    SELECT CONVERT(nvarchar(4000), r.col_a) AS KRS2025 FROM raw.BbsrRows AS r WHERE r.SourceFileId = @SourceFileId AND r.WorksheetName = N'Kreisreferenz' AND r.SourceRowKind = 'Data'
), RegionSourceRows AS
(
    SELECT r.WorksheetName, r.SourceWorksheetId, r.SourceRowNumber, CONVERT(nvarchar(4000), r.col_a) AS KRS2025, r.col_c AS RegionCode, r.col_d AS RegionName, CASE WHEN r.WorksheetName = N'Metropolregionen' AND r.col_c = N'999' AND r.col_d = N'keine Metropolregion' THEN 'NO_REGION' WHEN r.WorksheetName = N'Grenzregionen' AND r.col_c = N'99' AND r.col_d = N'keine Grenzregion' THEN 'NO_REGION' WHEN NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(4000), r.col_a))), N'') IS NULL OR NULLIF(LTRIM(RTRIM(r.col_c)), N'') IS NULL OR NULLIF(LTRIM(RTRIM(r.col_d)), N'') IS NULL THEN 'INVALID_OR_MISSING' ELSE 'MEMBER' END AS MembershipStatus
    FROM raw.BbsrRows AS r WHERE r.SourceFileId = @SourceFileId AND r.SourceRowKind = 'Data' AND r.WorksheetName IN (N'Metropolregionen', N'Grenzregionen')
)
SELECT 'FL25_REGION_REFERENCE_WITHOUT_DISTRICT' AS CheckId, r.WorksheetName, r.SourceWorksheetId, r.SourceRowNumber, r.KRS2025, r.RegionCode, r.RegionName, r.MembershipStatus, 'FAIL' AS Status
FROM RegionSourceRows AS r
WHERE r.MembershipStatus IN ('MEMBER', 'NO_REGION')
  AND NULLIF(LTRIM(RTRIM(r.KRS2025)), N'') IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM DistrictKeys AS d WHERE d.KRS2025 = r.KRS2025)
ORDER BY r.WorksheetName, r.SourceRowNumber;

;WITH DistrictFacts AS
(
    SELECT CONVERT(nvarchar(4000), r.col_a) AS KRS2025, TRY_CONVERT(bigint, NULLIF(LTRIM(RTRIM(r.col_c)), N'')) AS DistrictPopulation, TRY_CONVERT(decimal(21,17), NULLIF(LTRIM(RTRIM(r.col_d)), N'')) AS DistrictArea
    FROM raw.BbsrRows AS r WHERE r.SourceFileId = @SourceFileId AND r.WorksheetName = N'Kreisreferenz' AND r.SourceRowKind = 'Data'
), MemberRows AS
(
    SELECT CONVERT(nvarchar(4000), r.col_a) AS KRS2025 FROM raw.BbsrRows AS r WHERE r.SourceFileId = @SourceFileId AND r.SourceRowKind = 'Data' AND r.WorksheetName = N'Metropolregionen' AND NOT (r.col_c = N'999' AND r.col_d = N'keine Metropolregion') AND NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(4000), r.col_a))), N'') IS NOT NULL AND NULLIF(LTRIM(RTRIM(r.col_c)), N'') IS NOT NULL AND NULLIF(LTRIM(RTRIM(r.col_d)), N'') IS NOT NULL
    UNION ALL
    SELECT CONVERT(nvarchar(4000), r.col_a) FROM raw.BbsrRows AS r WHERE r.SourceFileId = @SourceFileId AND r.SourceRowKind = 'Data' AND r.WorksheetName = N'Grenzregionen' AND NOT (r.col_c = N'99' AND r.col_d = N'keine Grenzregion') AND NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(4000), r.col_a))), N'') IS NOT NULL AND NULLIF(LTRIM(RTRIM(r.col_c)), N'') IS NOT NULL AND NULLIF(LTRIM(RTRIM(r.col_d)), N'') IS NOT NULL
), MultiplicationByDistrict AS
(
    SELECT d.KRS2025, d.DistrictPopulation, d.DistrictArea, COUNT_BIG(*) AS LegitimateMembershipRowCount, TRY_CONVERT(decimal(10,0), COUNT_BIG(*) - CONVERT(bigint, 1)) AS SafeOvercountFactor
    FROM DistrictFacts AS d INNER JOIN MemberRows AS m ON m.KRS2025 = d.KRS2025
    GROUP BY d.KRS2025, d.DistrictPopulation, d.DistrictArea
)
SELECT 'FL25_RAW_MEMBERSHIP_MULTIPLICATION' AS CheckId, m.KRS2025, m.DistrictPopulation, m.DistrictArea, m.LegitimateMembershipRowCount, m.LegitimateMembershipRowCount - CONVERT(bigint, 1) AS RowMultiplicationCount, CONVERT(decimal(19,0), m.DistrictPopulation) * m.SafeOvercountFactor AS PopulationOvercount, CONVERT(decimal(21,17), m.DistrictArea) * m.SafeOvercountFactor AS AreaOvercount, CASE WHEN m.SafeOvercountFactor IS NULL THEN 'FAIL' ELSE 'INFO_EXPECTED_REGION_MEMBERSHIP_MULTIPLICATION' END AS Status
FROM MultiplicationByDistrict AS m
WHERE m.LegitimateMembershipRowCount > 1
ORDER BY m.KRS2025;

