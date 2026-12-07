/* KBA Msg 51211 read-only diagnostic.
   This script compares the historical header contract that raised Msg 51211
   with the version-aware correction. It reads only ctl.SourceFiles,
   ctl.SourceWorksheets, and raw.KbaRows. It creates no permanent object and
   performs no DDL or DML. */

USE [GermanyEVCharging];
SET NOCOUNT ON;
SET ANSI_WARNINGS ON;

IF DB_NAME() <> N'GermanyEVCharging'
    THROW 51400, N'KBA header diagnostic must run in GermanyEVCharging.', 1;

/* The legacy value is the exact map used by the failed migration. The
   approved values retain the source-version-specific July spelling. */
;WITH ExpectedSources AS
(
    SELECT v.SourceFileId, v.SourceVersionCode
    FROM (VALUES
        (CONVERT(bigint,2), CONVERT(varchar(7),'2026-01')),
        (CONVERT(bigint,3), CONVERT(varchar(7),'2026-04')),
        (CONVERT(bigint,4), CONVERT(varchar(7),'2026-07'))
    ) AS v(SourceFileId, SourceVersionCode)
), HeaderRules AS
(
    SELECT v.WorksheetOrdinal, v.HeaderRowNumber, v.HeaderColumnPosition,
           v.LegacyExpectedHeaderText, v.ApprovedHeaderTextV1V2,
           v.ApprovedHeaderTextV3, v.SemanticStartRow
    FROM (VALUES
        (4,8,2,N'Land',N'Land',N'Land',9),
        (5,8,2,N'Land',N'Land',N'Land',9),
        (6,8,2,N'Land',N'Land',N'Land',9),
        (7,8,2,N'Land',N'Land',N'Land',9),
        (8,8,2,N'Land',N'Land',N'Land',9),
        (9,8,2,N'Land',N'Land',N'Land',9),
        (10,8,2,N'Fahrzeugalter',N'Fahrzeugalter',N'Fahrzeugalter',9),
        (11,8,2,N'Fahrzeugklasse',N'Fahrzeugklasse',N'Fahrzeugart',13),
        (12,8,2,N'Quartal',N'Quartal',N'Quartal',13),
        (13,8,2,N'Segment',N'Segment',N'Segment',13),
        (14,8,2,N'Marke',N'Marke',N'Marke',13),
        (15,8,2,N'Marke',N'Marke',N'Marke',12),
        (17,9,2,N'Modellreihe',N'Modellreihe',N'Modellreihe',10),
        (18,8,2,N'Land',N'Land',N'Land',13),
        (19,9,2,N'Postleitzahl',N'Postleitzahl',N'Postleitzahl',12),
        (20,9,2,N'Land',N'Land',N'Land',12)
    ) AS v(WorksheetOrdinal, HeaderRowNumber, HeaderColumnPosition,
            LegacyExpectedHeaderText, ApprovedHeaderTextV1V2,
            ApprovedHeaderTextV3, SemanticStartRow)
), HeaderEvidence AS
(
    SELECT
        e.SourceFileId,
        sw.SourceWorksheetId,
        sw.WorksheetName,
        e.SourceVersionCode,
        h.WorksheetOrdinal,
        h.HeaderRowNumber,
        h.HeaderColumnPosition,
        h.LegacyExpectedHeaderText AS ExpectedHeaderText,
        CASE WHEN e.SourceFileId = 4
             THEN h.ApprovedHeaderTextV3
             ELSE h.ApprovedHeaderTextV1V2 END AS ApprovedHeaderText,
        r.SourceRowNumber,
        r.SourceRowKind,
        actual.ActualHeaderText,
        actual.ActualHeaderUtf16Bytes,
        primary_header.ActualPrimaryHeaderRow,
        primary_header.ActualPrimaryHeaderColumn
    FROM ExpectedSources AS e
    CROSS JOIN HeaderRules AS h
    INNER JOIN ctl.SourceFiles AS sf
      ON sf.SourceFileId = e.SourceFileId
     AND sf.SourceSystemCode = 'KBA'
    INNER JOIN ctl.SourceWorksheets AS sw
      ON sw.SourceFileId = e.SourceFileId
     AND sw.WorksheetOrdinal = h.WorksheetOrdinal
    LEFT JOIN raw.KbaRows AS r
      ON r.SourceFileId = e.SourceFileId
     AND r.SourceWorksheetId = sw.SourceWorksheetId
     AND r.SourceRowNumber = h.HeaderRowNumber
    OUTER APPLY
    (
        SELECT v.ActualHeaderText,
               DATALENGTH(v.ActualHeaderText) AS ActualHeaderUtf16Bytes
        FROM
        (
            VALUES
              (CONVERT(tinyint,1),r.col_a), (CONVERT(tinyint,2),r.col_b),
              (CONVERT(tinyint,3),r.col_c), (CONVERT(tinyint,4),r.col_d),
              (CONVERT(tinyint,5),r.col_e), (CONVERT(tinyint,6),r.col_f),
              (CONVERT(tinyint,7),r.col_g), (CONVERT(tinyint,8),r.col_h),
              (CONVERT(tinyint,9),r.col_i), (CONVERT(tinyint,10),r.col_j),
              (CONVERT(tinyint,11),r.col_k), (CONVERT(tinyint,12),r.col_l),
              (CONVERT(tinyint,13),r.col_m), (CONVERT(tinyint,14),r.col_n),
              (CONVERT(tinyint,15),r.col_o)
        ) AS v(HeaderColumnPosition, ActualHeaderText)
        WHERE v.HeaderColumnPosition = h.HeaderColumnPosition
    ) AS actual
    OUTER APPLY
    (
        SELECT TOP (1)
               candidate.SourceRowNumber AS ActualPrimaryHeaderRow,
               candidate.HeaderColumnPosition AS ActualPrimaryHeaderColumn
        FROM
        (
            SELECT r2.SourceRowNumber, v2.HeaderColumnPosition, v2.HeaderText
            FROM raw.KbaRows AS r2
            CROSS APPLY
            (
                VALUES
                  (CONVERT(tinyint,1),r2.col_a), (CONVERT(tinyint,2),r2.col_b),
                  (CONVERT(tinyint,3),r2.col_c), (CONVERT(tinyint,4),r2.col_d),
                  (CONVERT(tinyint,5),r2.col_e), (CONVERT(tinyint,6),r2.col_f),
                  (CONVERT(tinyint,7),r2.col_g), (CONVERT(tinyint,8),r2.col_h),
                  (CONVERT(tinyint,9),r2.col_i), (CONVERT(tinyint,10),r2.col_j),
                  (CONVERT(tinyint,11),r2.col_k), (CONVERT(tinyint,12),r2.col_l),
                  (CONVERT(tinyint,13),r2.col_m), (CONVERT(tinyint,14),r2.col_n),
                  (CONVERT(tinyint,15),r2.col_o)
            ) AS v2(HeaderColumnPosition, HeaderText)
            WHERE r2.SourceFileId = e.SourceFileId
              AND r2.SourceWorksheetId = sw.SourceWorksheetId
              AND r2.SourceRowNumber < h.SemanticStartRow
        ) AS candidate
        WHERE CONVERT(varbinary(max), candidate.HeaderText) =
              CONVERT(varbinary(max), CASE WHEN e.SourceFileId = 4
                                           THEN h.ApprovedHeaderTextV3
                                           ELSE h.ApprovedHeaderTextV1V2 END)
        ORDER BY candidate.SourceRowNumber, candidate.HeaderColumnPosition
    ) AS primary_header
), Classified AS
(
    SELECT *,
           ApprovedHeaderText AS CorrectedExpectedHeaderText
    FROM HeaderEvidence
)
SELECT
    SourceFileId,
    SourceWorksheetId,
    WorksheetName,
    SourceVersionCode,
    WorksheetOrdinal,
    HeaderRowNumber,
    HeaderColumnPosition,
    ExpectedHeaderText,
    ApprovedHeaderText,
    SourceRowNumber,
    SourceRowKind,
    ActualHeaderText,
    ActualHeaderUtf16Bytes,
    ActualPrimaryHeaderRow,
    ActualPrimaryHeaderColumn,
    CONCAT(N'row=', HeaderRowNumber, N';column=', HeaderColumnPosition) AS ExpectedPrimaryHeaderPosition,
    CASE WHEN ActualPrimaryHeaderRow IS NULL THEN NULL
         ELSE CONCAT(N'row=', ActualPrimaryHeaderRow, N';column=', ActualPrimaryHeaderColumn) END
        AS ActualPrimaryHeaderPosition,
    DATALENGTH(ExpectedHeaderText) AS ExpectedUtf16ByteLength,
    ActualHeaderUtf16Bytes AS ActualUtf16ByteLength,
    CASE
        WHEN SourceRowNumber IS NULL THEN N'Wrong row position or missing source row'
        WHEN ActualHeaderText IS NULL THEN N'NULL versus expected header'
        WHEN ActualHeaderText = N'' THEN N'NULL versus empty string'
        WHEN ActualPrimaryHeaderRow IS NOT NULL AND ActualPrimaryHeaderRow <> HeaderRowNumber
            THEN N'Wrong row position'
        WHEN ActualPrimaryHeaderColumn IS NOT NULL AND ActualPrimaryHeaderColumn <> HeaderColumnPosition
            THEN N'Wrong column position'
        WHEN CONVERT(varbinary(max), ActualHeaderText) =
             CONVERT(varbinary(max), CorrectedExpectedHeaderText)
            THEN N'Wrong header spelling; source-version mapping missing'
        WHEN REPLACE(REPLACE(REPLACE(ActualHeaderText,N' ',N''),NCHAR(9),N''),NCHAR(10),N'') =
             REPLACE(REPLACE(REPLACE(ExpectedHeaderText,N' ',N''),NCHAR(9),N''),NCHAR(10),N'')
            THEN N'Whitespace difference'
        WHEN DATALENGTH(ActualHeaderText) = DATALENGTH(ExpectedHeaderText)
            THEN N'Unicode difference or wrong header spelling'
        ELSE N'Wrong header spelling'
    END AS MismatchType,
    CorrectedExpectedHeaderText,
    CONVERT(bigint,3) AS ApprovedSourceVersions,
    CONVERT(bigint,60) AS ApprovedWorksheets,
    CONVERT(bigint,48) AS HeaderAnchorsCompared,
    COUNT_BIG(*) OVER () AS LegacyMismatchCount,
    SUM(CASE WHEN SourceRowNumber IS NULL
                  OR ActualHeaderText IS NULL
                  OR CONVERT(varbinary(max), ActualHeaderText) <> CONVERT(varbinary(max), CorrectedExpectedHeaderText)
             THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END) OVER () AS CorrectedMismatchCount
FROM Classified
WHERE SourceRowNumber IS NULL
   OR ActualHeaderText IS NULL
   OR CONVERT(varbinary(max), ActualHeaderText) <> CONVERT(varbinary(max), ExpectedHeaderText)
ORDER BY SourceFileId, WorksheetOrdinal;
