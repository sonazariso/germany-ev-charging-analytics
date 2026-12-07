/*
    Independent BNetzA 47-position and six-slot diagnostic. READ ONLY.
    This is intentionally separate from the migration and post-commit
    validator so a reviewer can inspect every source position independently.
*/
USE [GermanyEVCharging];
SET NOCOUNT ON;
SET XACT_ABORT ON;

IF DB_NAME() <> N'GermanyEVCharging'
    THROW 52500, N'Unexpected database.', 1;
IF SUSER_SNAME() COLLATE Latin1_General_100_BIN2 <> N'ws2025\saeed' COLLATE Latin1_General_100_BIN2
    THROW 52501, N'Position diagnostic requires the approved ws2025\saeed identity.', 1;
IF OBJECT_ID(N'dbo.BnetzaEquipmentObservation', N'U') IS NULL
    OR OBJECT_ID(N'dbo.BnetzaPointSlotOccurrence', N'U') IS NULL
    OR OBJECT_ID(N'dbo.vBnetzaPopulatedPointSlot', N'V') IS NULL
    THROW 52502, N'BNetzA typed targets are absent.', 1;

DECLARE @ExpectedHash varbinary(32) = CONVERT(varbinary(32), '1e82c1734b17e17e51092a0f9460a5e204888569fb12aa5940b30e9cdb726342', 2);
DECLARE @SourceId bigint;
DECLARE @SheetId bigint;
SELECT @SourceId = sf.SourceFileId
FROM ctl.SourceFiles AS sf
WHERE sf.SourceSystemCode = 'BNETZA'
  AND sf.SourceFileName COLLATE Latin1_General_100_BIN2 = N'Ladesaeulenregister_BNetzA_2026-09-30.xlsx' COLLATE Latin1_General_100_BIN2
  AND CONVERT(varbinary(max), sf.SourceFileSha256) = CONVERT(varbinary(max), @ExpectedHash);
SELECT @SheetId = sw.SourceWorksheetId
FROM ctl.SourceWorksheets AS sw
WHERE sw.SourceFileId = @SourceId AND sw.WorksheetOrdinal = 1
  AND sw.WorksheetName COLLATE Latin1_General_100_BIN2 = (N'Lades' + NCHAR(0x00E4) + N'ulenregister') COLLATE Latin1_General_100_BIN2;
IF @SourceId IS NULL OR @SheetId IS NULL
    THROW 52503, N'Approved BNetzA source lineage is absent.', 1;

DECLARE @PositionSummary TABLE
(
    SourceColumnOrdinal tinyint NOT NULL,
    RawColumnName nvarchar(10) NOT NULL,
    TargetGrain nvarchar(20) NOT NULL,
    TargetColumnName nvarchar(80) NOT NULL,
    SourcePositionOccurrences bigint NOT NULL,
    SourceNullOccurrences bigint NOT NULL,
    SourceEmptyOccurrences bigint NOT NULL,
    TypedPositionOccurrences bigint NOT NULL,
    TypedNullOccurrences bigint NOT NULL,
    TypedEmptyOccurrences bigint NOT NULL,
    ExactMismatchOccurrences bigint NOT NULL
);

;WITH PositionMap AS
(
    SELECT *
    FROM (VALUES
      (CONVERT(tinyint, 1), N'col_a', N'Equipment', N'EquipmentIdText'),
      (2, N'col_b', N'Equipment', N'OperatorNameText'),
      (3, N'col_c', N'Equipment', N'DisplayNameText'),
      (4, N'col_d', N'Equipment', N'StatusText'),
      (5, N'col_e', N'Equipment', N'EquipmentTypeText'),
      (6, N'col_f', N'Equipment', N'DeclaredPointCountText'),
      (7, N'col_g', N'Equipment', N'EquipmentNominalPowerText'),
      (8, N'col_h', N'Equipment', N'CommissioningDateText'),
      (9, N'col_i', N'Equipment', N'StreetText'),
      (10, N'col_j', N'Equipment', N'HouseNumberText'),
      (11, N'col_k', N'Equipment', N'AddressAdditionText'),
      (12, N'col_l', N'Equipment', N'PostalCodeText'),
      (13, N'col_m', N'Equipment', N'CityText'),
      (14, N'col_n', N'Equipment', N'DistrictText'),
      (15, N'col_o', N'Equipment', N'StateText'),
      (16, N'col_p', N'Equipment', N'LatitudeText'),
      (17, N'col_q', N'Equipment', N'LongitudeText'),
      (18, N'col_r', N'Equipment', N'SiteNameText'),
      (19, N'col_s', N'Equipment', N'ParkingInformationText'),
      (20, N'col_t', N'Equipment', N'PaymentMethodsText'),
      (21, N'col_u', N'Equipment', N'OpeningHoursText'),
      (22, N'col_v', N'Equipment', N'OpeningWeekdaysText'),
      (23, N'col_w', N'Equipment', N'OpeningTimesText'),
      (24, N'col_x', N'PointSlot', N'ConnectorTypesText'),
      (25, N'col_y', N'PointSlot', N'ConnectorPowerText'),
      (26, N'col_z', N'PointSlot', N'EvseIdText'),
      (27, N'col_aa', N'PointSlot', N'PublicKeyText'),
      (28, N'col_ab', N'PointSlot', N'ConnectorTypesText'),
      (29, N'col_ac', N'PointSlot', N'ConnectorPowerText'),
      (30, N'col_ad', N'PointSlot', N'EvseIdText'),
      (31, N'col_ae', N'PointSlot', N'PublicKeyText'),
      (32, N'col_af', N'PointSlot', N'ConnectorTypesText'),
      (33, N'col_ag', N'PointSlot', N'ConnectorPowerText'),
      (34, N'col_ah', N'PointSlot', N'EvseIdText'),
      (35, N'col_ai', N'PointSlot', N'PublicKeyText'),
      (36, N'col_aj', N'PointSlot', N'ConnectorTypesText'),
      (37, N'col_ak', N'PointSlot', N'ConnectorPowerText'),
      (38, N'col_al', N'PointSlot', N'EvseIdText'),
      (39, N'col_am', N'PointSlot', N'PublicKeyText'),
      (40, N'col_an', N'PointSlot', N'ConnectorTypesText'),
      (41, N'col_ao', N'PointSlot', N'ConnectorPowerText'),
      (42, N'col_ap', N'PointSlot', N'EvseIdText'),
      (43, N'col_aq', N'PointSlot', N'PublicKeyText'),
      (44, N'col_ar', N'PointSlot', N'ConnectorTypesText'),
      (45, N'col_as', N'PointSlot', N'ConnectorPowerText'),
      (46, N'col_at', N'PointSlot', N'EvseIdText'),
      (47, N'col_au', N'PointSlot', N'PublicKeyText')
    ) AS p(SourceColumnOrdinal, RawColumnName, TargetGrain, TargetColumnName)
), SourceValues AS
(
    SELECT r.SourceFileId, r.SourceWorksheetId, r.SourceRowNumber,
           v.SourceColumnOrdinal, v.SourceValueText
    FROM raw.BnetzaRows AS r
    CROSS APPLY
    (
      VALUES
        (CONVERT(tinyint,1),r.col_a),(2,r.col_b),(3,r.col_c),(4,r.col_d),(5,r.col_e),(6,r.col_f),(7,r.col_g),(8,r.col_h),(9,r.col_i),(10,r.col_j),(11,r.col_k),(12,r.col_l),(13,r.col_m),(14,r.col_n),(15,r.col_o),(16,r.col_p),(17,r.col_q),(18,r.col_r),(19,r.col_s),(20,r.col_t),(21,r.col_u),(22,r.col_v),(23,r.col_w),
        (24,r.col_x),(25,r.col_y),(26,r.col_z),(27,r.col_aa),(28,r.col_ab),(29,r.col_ac),(30,r.col_ad),(31,r.col_ae),(32,r.col_af),(33,r.col_ag),(34,r.col_ah),(35,r.col_ai),(36,r.col_aj),(37,r.col_ak),(38,r.col_al),(39,r.col_am),(40,r.col_an),(41,r.col_ao),(42,r.col_ap),(43,r.col_aq),(44,r.col_ar),(45,r.col_as),(46,r.col_at),(47,r.col_au)
    ) AS v(SourceColumnOrdinal, SourceValueText)
    WHERE r.SourceFileId = @SourceId AND r.SourceWorksheetId = @SheetId AND r.SourceRowKind = 'Data'
), TypedValues AS
(
    SELECT e.SourceFileId, e.SourceWorksheetId, e.SourceRowNumber,
           v.SourceColumnOrdinal, v.SourceValueText
    FROM dbo.BnetzaEquipmentObservation AS e
    CROSS APPLY
    (
      VALUES
        (CONVERT(tinyint,1),e.EquipmentIdText),(2,e.OperatorNameText),(3,e.DisplayNameText),(4,e.StatusText),(5,e.EquipmentTypeText),(6,e.DeclaredPointCountText),(7,e.EquipmentNominalPowerText),(8,e.CommissioningDateText),(9,e.StreetText),(10,e.HouseNumberText),(11,e.AddressAdditionText),(12,e.PostalCodeText),(13,e.CityText),(14,e.DistrictText),(15,e.StateText),(16,e.LatitudeText),(17,e.LongitudeText),(18,e.SiteNameText),(19,e.ParkingInformationText),(20,e.PaymentMethodsText),(21,e.OpeningHoursText),(22,e.OpeningWeekdaysText),(23,e.OpeningTimesText)
    ) AS v(SourceColumnOrdinal, SourceValueText)
    UNION ALL
    SELECT p.SourceFileId, p.SourceWorksheetId, p.SourceRowNumber,
           v.SourceColumnOrdinal, v.SourceValueText
    FROM dbo.BnetzaPointSlotOccurrence AS p
    CROSS APPLY
    (
      VALUES
        (p.ConnectorTypesSourceColumnOrdinal,p.ConnectorTypesText),
        (p.ConnectorPowerSourceColumnOrdinal,p.ConnectorPowerText),
        (p.EvseIdSourceColumnOrdinal,p.EvseIdText),
        (p.PublicKeySourceColumnOrdinal,p.PublicKeyText)
    ) AS v(SourceColumnOrdinal, SourceValueText)
), PositionSummary AS
(
    SELECT m.SourceColumnOrdinal, m.RawColumnName, m.TargetGrain, m.TargetColumnName,
           COUNT_BIG(s.SourceFileId) AS SourcePositionOccurrences,
           SUM(CASE WHEN s.SourceValueText IS NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END) AS SourceNullOccurrences,
           SUM(CASE WHEN s.SourceValueText = N'' THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END) AS SourceEmptyOccurrences,
           COUNT_BIG(t.SourceFileId) AS TypedPositionOccurrences,
           SUM(CASE WHEN t.SourceValueText IS NULL THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END) AS TypedNullOccurrences,
           SUM(CASE WHEN t.SourceValueText = N'' THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END) AS TypedEmptyOccurrences,
           SUM(CASE WHEN s.SourceFileId IS NULL OR t.SourceFileId IS NULL
                     OR (s.SourceValueText IS NULL AND t.SourceValueText IS NOT NULL)
                     OR (s.SourceValueText IS NOT NULL AND t.SourceValueText IS NULL)
                     OR (s.SourceValueText IS NOT NULL AND t.SourceValueText IS NOT NULL
                         AND (DATALENGTH(s.SourceValueText) <> DATALENGTH(t.SourceValueText)
                           OR CONVERT(varbinary(max), s.SourceValueText) <> CONVERT(varbinary(max), t.SourceValueText)))
                    THEN CONVERT(bigint,1) ELSE CONVERT(bigint,0) END) AS ExactMismatchOccurrences
    FROM PositionMap AS m
    LEFT JOIN SourceValues AS s ON s.SourceColumnOrdinal = m.SourceColumnOrdinal
    LEFT JOIN TypedValues AS t
      ON t.SourceFileId = s.SourceFileId AND t.SourceWorksheetId = s.SourceWorksheetId
     AND t.SourceRowNumber = s.SourceRowNumber AND t.SourceColumnOrdinal = s.SourceColumnOrdinal
    GROUP BY m.SourceColumnOrdinal, m.RawColumnName, m.TargetGrain, m.TargetColumnName
)
INSERT @PositionSummary
(
    SourceColumnOrdinal, RawColumnName, TargetGrain, TargetColumnName,
    SourcePositionOccurrences, SourceNullOccurrences, SourceEmptyOccurrences,
    TypedPositionOccurrences, TypedNullOccurrences, TypedEmptyOccurrences,
    ExactMismatchOccurrences
)
SELECT SourceColumnOrdinal, RawColumnName, TargetGrain, TargetColumnName,
       SourcePositionOccurrences, SourceNullOccurrences, SourceEmptyOccurrences,
       TypedPositionOccurrences, TypedNullOccurrences, TypedEmptyOccurrences,
       ExactMismatchOccurrences
FROM PositionSummary
;

SELECT SourceColumnOrdinal, RawColumnName, TargetGrain, TargetColumnName,
       SourcePositionOccurrences, SourceNullOccurrences, SourceEmptyOccurrences,
       TypedPositionOccurrences, TypedNullOccurrences, TypedEmptyOccurrences,
       ExactMismatchOccurrences
FROM @PositionSummary
ORDER BY SourceColumnOrdinal;

DECLARE @PositionMismatchCount bigint;
SELECT @PositionMismatchCount = COALESCE(SUM(ExactMismatchOccurrences), 0)
FROM @PositionSummary;

DECLARE @SlotClassificationMismatchCount bigint;
;WITH SourceSlots AS
(
    SELECT r.SourceFileId, r.SourceWorksheetId, r.SourceRowNumber, p.SlotOrdinal
    FROM raw.BnetzaRows AS r
    CROSS APPLY
    (
      VALUES
        (CONVERT(tinyint,1),r.col_x,r.col_y,r.col_z,r.col_aa),
        (CONVERT(tinyint,2),r.col_ab,r.col_ac,r.col_ad,r.col_ae),
        (CONVERT(tinyint,3),r.col_af,r.col_ag,r.col_ah,r.col_ai),
        (CONVERT(tinyint,4),r.col_aj,r.col_ak,r.col_al,r.col_am),
        (CONVERT(tinyint,5),r.col_an,r.col_ao,r.col_ap,r.col_aq),
        (CONVERT(tinyint,6),r.col_ar,r.col_as,r.col_at,r.col_au)
    ) AS p(SlotOrdinal,ConnectorTypes,ConnectorPower,EvseId,PublicKey)
    WHERE r.SourceFileId = @SourceId AND r.SourceWorksheetId = @SheetId AND r.SourceRowKind = 'Data'
      AND (NULLIF(LTRIM(RTRIM(COALESCE(p.ConnectorTypes,N''))),N'') IS NOT NULL
        OR NULLIF(LTRIM(RTRIM(COALESCE(p.ConnectorPower,N''))),N'') IS NOT NULL
        OR NULLIF(LTRIM(RTRIM(COALESCE(p.EvseId,N''))),N'') IS NOT NULL
        OR NULLIF(LTRIM(RTRIM(COALESCE(p.PublicKey,N''))),N'') IS NOT NULL)
), ViewSlots AS
(
    SELECT SourceFileId, SourceWorksheetId, SourceRowNumber, SlotOrdinal
    FROM dbo.vBnetzaPopulatedPointSlot
), Mismatches AS
(
    SELECT s.SourceFileId FROM SourceSlots AS s
    FULL OUTER JOIN ViewSlots AS v
      ON v.SourceFileId=s.SourceFileId AND v.SourceWorksheetId=s.SourceWorksheetId
     AND v.SourceRowNumber=s.SourceRowNumber AND v.SlotOrdinal=s.SlotOrdinal
    WHERE s.SourceFileId IS NULL OR v.SourceFileId IS NULL
)
SELECT @SlotClassificationMismatchCount = COUNT_BIG(*) FROM Mismatches;

SELECT N'BNETZA_POSITION_SLOT_DIAGNOSTIC' AS CheckId,
       @PositionMismatchCount AS ExactPositionMismatchOccurrences,
       @SlotClassificationMismatchCount AS SlotClassificationMismatchRows,
       (SELECT COUNT_BIG(*) FROM dbo.BnetzaEquipmentObservation) AS EquipmentRows,
       (SELECT COUNT_BIG(*) FROM dbo.BnetzaPointSlotOccurrence) AS SixSlotRows,
       (SELECT COUNT_BIG(*) FROM dbo.vBnetzaPopulatedPointSlot) AS PopulatedSlotRows,
       N'PASS' AS FinalStatus;

IF @PositionMismatchCount <> 0 OR @SlotClassificationMismatchCount <> 0
    THROW 52504, N'BNetzA position or slot diagnostic found mismatches.', 1;
