# BBSR source review

## Strict numeric preservation policy

The approved source review now follows a lossless rule: do not round,
truncate, approximate, or silently change original numeric text. Keep both
municipality and district `fl25` values independently in RAW. Typed conversion
requires evidence of no loss under exact decimal arithmetic. Historical
four-decimal comparison evidence is retained for context only and is not an
accepted final-model reconciliation rule; genuine source differences remain
visible.

Status: BBSR production RAW import, source reconciliation, and the field-level
analytical model are `PASS — IMPLEMENTED AND RUNTIME-VALIDATED` as of
2026-11-27 UTC. The authoritative import closeout is
[`reports/bbsr-import-production-postmigration-20261124.json`](../reports/bbsr-import-production-postmigration-20261124.json);
the final phase status is `BBSR_IMPORT_RECONCILED`.

The BBSR manifest, reader/loader extension, target-gated migration, runner,
focused tests, and full dry-run evidence are now present. BBSR remains a
separate approved source scope; the historical four-workbook default scope is
unchanged.

This document records verified source, RAW, and typed-model evidence. The
complete source-field disposition is documented separately in
[`docs/bbsr-target-model-design.md`](bbsr-target-model-design.md) and
[`docs/bbsr-field-mapping.md`](bbsr-field-mapping.md). Those documents do not
authorize DDL, ETL, database writes, source changes, or Power BI changes.
The final-audit status is now `VERIFIED — IMPLEMENTED AND RUNTIME-VALIDATED`.
Source/RAW and all six BBSR stages are retained; the typed post-implementation
gates are in the read-only pack in
[`../sql/bbsr_validation/README.md`](../sql/bbsr_validation/README.md), whose
stage 02 all-field profile and stages 03–04 runtime results are recorded below;
Stages 05–06 runtime results are retained in the linked reports below.

The verified stage disposition is: Stage 01 `PASS` for strict numeric
preservation with 131 exact district matches and 269 source-value differences;
Stage 02 technical profiling `PASS` for 250/250 positions with domain semantics
`PENDING_REVIEW`; and Stages 03–06 `PASS (SSMS runtime verified)`. The typed
model is implemented for this exact source snapshot.

## Final typed-model closeout — 2026-11-27 UTC

The target-gated migration
[`../sql/migrations/20261127_01_create_bbsr_typed_model.sql`](../sql/migrations/20261127_01_create_bbsr_typed_model.sql)
committed three tables from `raw.BbsrRows` without mutating RAW or ctl:
`dbo.BbsrMunicipality` (10,949), `dbo.BbsrDistrict` (400), and
`dbo.BbsrDistrictRegionMembership` (856). The source gate is
`SourceFileId=5`, filename `raumgliederungen-referenzen-2025.xlsx`, and SHA-256
`083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525`.

The runtime reports are
[`../reports/bbsr-stage05-runtime.txt`](../reports/bbsr-stage05-runtime.txt)
and [`../reports/bbsr-stage06-runtime.txt`](../reports/bbsr-stage06-runtime.txt).
They record source-coordinate and source-version lineage, composite FKs,
region cardinality 296/152 and 95/313 MEMBER/NO_REGION outcomes, 157 exact
text fields with zero mismatches, zero numeric sidecar failures, and a passing
safe-grain aggregation check. `fl25` differences remain visible: 131 district
rows are exactly equal to municipality aggregates and 269 are genuine source
differences; no rounding or tolerance was introduced.

## Phase 1 verified results

The following values are verified from the approved workbook
`raumgliederungen-referenzen-2025.xlsx`, its manifest, the full offline scan,
and the live RAW reconciliation:

| Check | Result | Evidence/status |
|---|---:|---|
| Municipality records | 10,949 | `Administrativ` / `Gemeindereferenz`, `Data` rows |
| District records | 400 | `Kreisreferenz`, `Data` rows |
| Unique municipality AGS (`GEM2025`) | 10,949 | live profiling; no duplicates |
| Unique district KRS (`KRS2025`) | 400 | source profiling/reconciliation |
| Missing identifiers | 0 | AGS/ARS profiling; district key inventory |
| Duplicate identifiers | 0 | AGS/ARS profiling; district key inventory |
| Invalid identifiers | 0 | AGS/ARS profiling predicates |
| Municipality-to-district unmatched rows | 0 | exact source key checks in the review evidence |
| District code mismatches | 0 | source-to-source district-key reconciliation |
| `Bez_KRS` inconsistencies | 0 | source comparison evidence |
| Metropolregionen source rows | 448 | 296 genuine memberships, 152 `NO_REGION`, 400 distinct districts |
| Grenzregionen source rows | 408 | 95 genuine memberships, 313 `NO_REGION`, 400 distinct districts |
| Regional worksheet district coverage | 400 each | both regional worksheets cover all districts |

Across both regional worksheets there are 856 source rows, 391 genuine
membership rows, and 465 `NO_REGION` rows. Multiple memberships are preserved
as separate source relationships; the 448 and 408 totals must not be called all
genuine memberships.

The source-to-source evidence distinguishes exact equality from equality after
text normalization. All 16 `Administrativ` fields match their corresponding
`Gemeindereferenz` fields exactly for all 10,949 municipalities. The complete
`Kreisreferenz` comparison records 71 shared fields as exact and identifies the
three comparison-only fields: `AAB_NAME` is exact for 8,854 rows and differs
by `U+0096` versus `U+2013` for 2,095; `N2D_NAME` is exact for 10,694 rows and
differs by whitespace for 255; and `AAV_NAME` differs only by whitespace for
all 10,949 rows. Related code mismatches are zero. Original values remain
authoritative and are not normalized in RAW. Historical evidence showed exact
population aggregation for all 400 districts, while the area comparison used
a four-decimal reporting scale. That comparison is historical evidence only,
not an accepted final-model reconciliation rule. The strict gate must retain
both independent `fl25` source occurrences and compare exact decimal values;
the final typed numeric conversion remains pending.

## Source identity and coverage

| Property | Observed value |
|---|---|
| Source | `C:\PowerBI\EVChargingRaw\bbsr\raumgliederungen-referenzen-2025.xlsx` |
| Size | `8,768,335` bytes |
| SHA-256 | `083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525` |
| Workbook date system | 1900 |
| Worksheets | 6, all visible, workbook order preserved |
| Geographic coverage | Germany, administrative and BBSR regional classifications at the 2025 territorial status |
| Reference date | `2025-12-31`, stated in `Nutzungshinweise` as `Gebietsstand 31.12.2025` |
| Source status date | `2026-09-11`, stated as `Stand 11.09.2026` |
| Formulas / explicit blank cells | 0 / 0 |
| Maximum source-column ordinal | 150 (`col_et`) |

The source itself contains the publisher's German text exactly as decoded by
the XML-first reader. No spelling, encoding, trimming, or identifier
normalization was applied. The original workbook remains authoritative.

## Worksheet inventory and retained shape

The retained row count includes every source row from Excel row 1 through the
last used row; header, descriptive, instruction, and blank rows are retained.
The width is the maximum populated positional column for that worksheet.

| Ordinal | Worksheet | Retained rows | Width | Populated cells | Missing cells |
|---:|---|---:|---:|---:|---:|
| 1 | `Nutzungshinweise` | 14 | 1 | 10 | 4 |
| 2 | `Administrativ` | 10,951 | 16 | 164,285 | 10,931 |
| 3 | `Gemeindereferenz (inkl. Kreise)` | 10,951 | 150 | 1,631,719 | 10,931 |
| 4 | `Kreisreferenz` | 402 | 76 | 30,552 | 0 |
| 5 | `Metropolregionen` | 450 | 4 | 1,800 | 0 |
| 6 | `Grenzregionen` | 410 | 4 | 1,640 | 0 |
| **Total** |  | **23,178** |  | **1,830,006** | **21,866** |

The five tabular sheets use row 1 for field codes and row 2 for the source
meanings. Their data begins at row 3. `Nutzungshinweise` is an instruction and
provenance sheet rather than a tabular fact sheet and must not be dropped.

## Column inventories and meanings

The inventories below preserve the exact source field-code spelling. A
`*_NAME` field is the corresponding descriptive label for the preceding code;
the source row 2 supplies the full German meaning, including the 2025 version
where shown.

### `Administrativ` — 16 columns

`GEM2025` (municipality code), `GEM2025_RS` (municipality regionalschlüssel),
`GEM_NAME` (municipality name), `Bez_GEM` (municipality classification),
`bev25` (population 2025), `fl25` (area in km²), `PLZ_Verwaltungssitz`
(postal code of administrative seat), `PLZ_multi` (multiple postal codes),
`BWK` (federal electoral district), `BWK_multi` (multiple electoral districts),
`VWG2025` (municipal association code), `VWG_NAME` (association name),
`Bez_VWG` (association classification), `KRS2025` (district code),
`KRS_NAME` (district name), and `Bez_KRS` (district classification).

### `Gemeindereferenz (inkl. Kreise)` — 150 columns

Columns 1–13 repeat the administrative inventory through `Bez_VWG`. Columns
14–75 are municipality/association reference and classification pairs:

```text
AAG2025/AAG_NAME, GMB2025/GMB_NAME, DUG2025/DUG_NAME,
DUV2025/DUV_NAME, FUC2025/FUC_NAME, FUA2025/FUA_NAME,
GEB2025/GEB_NAME, GGR2025/GGR_NAME, GIB2025/GIB_NAME,
RBG2025/RBG_NAME, RBV2025/RBV_NAME, RLG2025/RLG_NAME,
RLV2025/RLV_NAME, RS52025/RS5_NAME, RSS2025/RSS_NAME,
RS22025/RS2_NAME, RS72025/RS7_NAME, GSR2025/GSR_NAME,
GTL2025/GTL_NAME, GTD2025/GTD_NAME, GTO2025/GTO_NAME,
GTU2025/GTU_NAME, GVR2025/GVR_NAME, GWS2025/GWS_NAME,
GZ22025/GZ2_NAME, GZZ2025/GZZ_NAME, GZO2025/GZO_NAME,
GGZ2025/GGZ_NAME, GKF2025/GKF_NAME, GMZ2025/GMZ_NAME,
GOZ2025/GOZ_NAME
```

Their row-2 meanings cover Arbeitsagentur business offices, BBSR middle
centres, Degree of Urbanisation, Functional Urban Areas, Großstadtregionen,
IHK districts, settlement/location types, RegioStaR variants, city and
municipality types, densification areas, growth/shrinkage, and central-place
functions. The remaining columns are the district reference carried on each
municipality row:

```text
KRS2025/KRS_NAME/Bez_KRS,
AAB2025/AAB_NAME, KAM2025/KAM_NAME,
KBN2025/KBN_NAME, KBK2025/KBK_NAME,
BND2025/BND_NAME, BLD2025/BLD_NAME,
GR22025/GR2_NAME, GRW2025/GRW_NAME,
SLK2025/SLK_NAME, KKR2025/KKR_NAME,
BLG2025/BLG_NAME, N2D2025/N2D_NAME,
N3D2025/N3D_NAME, KRO2025/KRO_NAME,
RLK2025/RLK_NAME, RBZ2025/RBZ_NAME,
KTL2025/KTL_NAME, KTD2025/KTD_NAME,
KTK2025/KTK_NAME, KTO2025/KTO_NAME,
KTU2025/KTU_NAME, RTL2025/RTL_NAME,
RTO2025/RTO_NAME, RTU2025/RTU_NAME,
SAM2025/SAM_NAME, SLT2025/SLT_NAME,
KSL2025/KSL_NAME, KSO2025/KSO_NAME,
KSU2025/KSU_NAME, TH32025/TH3_NAME,
TH52025/TH5_NAME, AAV2025/AAV_NAME,
AWS2025/AWS_NAME, KWS2025/KWS_NAME,
KWB2025/KWB_NAME, KWO2025/KWO_NAME
```

These row-2 meanings cover employment-agency and labour-market regions,
lignite regions, federal/state and GRW classifications, district and NUTS2/
NUTS3 references, spatial-planning regions, settlement-structural types,
urban/rural typologies, Thünen typologies, agency comparison types,
growth/shrinkage, and West–East classifications.

### `Kreisreferenz` — 76 columns

`KRS2025/KRS_NAME`, `bev25`, `fl25`, followed by the exact code/name pairs:

```text
AAB2025/AAB_NAME, KAM2025/KAM_NAME, KBN2025/KBN_NAME,
KBK2025/KBK_NAME, BND2025/BND_NAME, BLD2025/BLD_NAME,
GR22025/GR2_NAME, GRW2025/GRW_NAME, SLK2025/SLK_NAME,
KKR2025/KKR_NAME, BLG2025/BLG_NAME, N2D2025/N2D_NAME,
N3D2025/N3D_NAME, KRO2025/KRO_NAME, RLK2025/RLK_NAME,
RBZ2025/RBZ_NAME, KTL2025/KTL_NAME, KTD2025/KTD_NAME,
KTK2025/KTK_NAME, KTO2025/KTO_NAME, KTU2025/KTU_NAME,
RTL2025/RTL_NAME, RTO2025/RTO_NAME, RTU2025/RTU_NAME,
SAM2025/SAM_NAME, SLT2025/SLT_NAME, KSL2025/KSL_NAME,
KSO2025/KSO_NAME, KSU2025/KSU_NAME, TH32025/TH3_NAME,
TH52025/TH5_NAME, AAV2025/AAV_NAME, AWS2025/AWS_NAME,
KWS2025/KWS_NAME, KWB2025/KWB_NAME, KWO2025/KWO_NAME
```

The meanings are the district-level equivalents of the classification families
listed for the municipality reference, with `bev25` and `fl25` as the two
quantitative fields.

### `Metropolregionen` and `Grenzregionen` — 4 columns each

`Metropolregionen` is `KRS2025`, `KRS_NAME`, `KMR2025` (metropolitan-region
code), and `KMR_NAME` (metropolitan-region name). `Grenzregionen` is `KRS2025`,
`KRS_NAME`, `KGN2024` (neighbour-country border-region code), and `KGN_NAME`
(border-region name). The `KGN2024` field name is retained exactly even though
the row-2 description refers to the 2025 territorial status.

## Identifiers and entity counts

| Evidence | Result |
|---|---:|
| Municipality rows (`GEM2025`) | 10,949 unique values |
| Municipality regionalschlüssel (`GEM2025_RS`) | 10,949 unique values |
| District rows in `Kreisreferenz` | 400 unique `KRS2025` values |
| Districts represented in `Administrativ` / `Gemeindereferenz` | 400 distinct `KRS2025` values |
| `Metropolregionen` rows / distinct districts | 448 / 400 |
| `Grenzregionen` rows / distinct districts | 408 / 400 |

`GEM2025` is the AGS-equivalent eight-digit municipality identifier in this
source, while `GEM2025_RS` is the ARS-equivalent twelve-digit
Regionalschlüssel. `KRS2025` is an eight-digit district identifier. These
fields are text, not numbers: 8,518 of the 10,949 municipality IDs and
8,518 of the municipality regionalschlüssel begin with `0`; 318 of the 400
district IDs in `Kreisreferenz` begin with `0`. Any loader or downstream model
must preserve those leading zeros.

Only `GEM2025` and `KRS2025` are the candidate municipality and district entity
identity keys. `BLD2025`, `DUG2025`, `GR22025`, `GZ22025`, and other BBSR
geographic/classification codes are source-text attributes, not automatic
primary keys or unique identifiers; no uniqueness constraint is implied for
them.

## Final-audit source evidence (2026-11-25)

### Numeric formats and precision

The approved workbook was inspected on Data rows without modifying the source
or RAW. `bev25` parsed as an integer for all 10,949 `Administrativ` rows and
all 400 `Kreisreferenz` rows, with zero failures and a maximum of seven integer
digits. The first 13 fields of `Gemeindereferenz` are an exact duplicate of
`Administrativ`, so its `bev25`/`fl25` profile has the same boundary.

| Source field | Data rows | Parse failures | Maximum integer digits | Maximum decimal places | Example source text |
|---|---:|---:|---:|---:|---|
| `Administrativ.fl25` | 10,949 | 0 | 3 | 17 | `0.56000000000000005` |
| `Gemeindereferenz.fl25` | 10,949 | 0 | 3 | 17 | exact duplicate of `Administrativ.fl25` |
| `Kreisreferenz.fl25` | 400 | 0 | 4 | 15 | `2083.5300000000002` |

The observed source text supports `decimal(21,17)` as a minimum candidate
typed type for `fl25` (or the wider `decimal(38,17)`). Historical quantization
to four decimal places changed 1,294 municipality values and 44 district
values; the maximum deltas observed were `3E-14` and `2E-13`. Those values are
historical evidence only, not a final reconciliation rule or a replacement for
source text. The supplied strict stage-01 evidence below records zero
numeric/precision failures and `decimal(21,17) = PASS`; Stage 01 remains
`PASS` from that retained evidence. Arithmetic-scale review and future-version
overflow behavior remain version-gated; the final typed implementation and
lineage are runtime-validated for SourceFileId 5. The
all-400 reconciliation output is retained in `sql/test/18.csv`; the
field-level comparison counts are retained in `sql/test/19.csv` and the
representative source pairs in `sql/test/20.csv`.

The supplied strict stage-01 evidence is retained separately in
`sql/test/30.csv`, `31.csv`, and `32.csv`, together with the SSMS
source/worksheet screenshot. It records `SourceFileId = 5`, 3/3 worksheet
groups `PASS`, 22,298 area source rows, zero NULL/blank values, zero numeric
conversion failures, zero precision-loss failures, and `decimal(21,17) = PASS`.
The exact district result is 400 checked rows: 131 `EXACT_MATCH`, 269
`SOURCE_VALUES_DIFFER`, zero `INVALID_OR_MISSING`, and maximum absolute
difference `0.00000000000020600`. The regional result is 856 source rows, 391
genuine membership rows, 465 `NO_REGION` rows, 301 covered districts, 90 extra
naive-join rows, population overcount `24934121`, and exact area overcount
`66209.28000000000019600`. These remain separate outcomes: numeric
preservation `PASS`, district comparison `131 MATCH / 269 SOURCE DIFFERENCES`,
and RAW regional cardinality `PASS`.

### Validation stage 02 execution and source-domain correction

Stage 02 execution was `SUCCESS`. Evidence is retained in `sql/test/33.csv`
(250 field profiles), `sql/test/34.csv` (source version), and `sql/test/35.csv`
(complete distinct-value domain export).

| Result | Status/value |
|---|---|
| Source version | `PASS`; `SourceFileId = 5` |
| Field coverage | `PASS`; 250/250 positions |
| Candidate type safety | `PASS`; 250/250 profiles |
| Total source field occurrences | 1,851,358 |
| NULL / non-NULL occurrences | 21,862 / 1,829,496 |
| Explicit blank values | 0 |
| Reported numeric conversion failures | 0 |
| Distinct-value domain export | 156,461 rows |
| Domain semantics | `PENDING_REVIEW`; all 250 profiles |

The Stage 02 candidate type-safety result is technical evidence only. It does
not prove that a shortened field-specific `nvarchar` width is safe. Final SQL
types and lengths require exact MaxLength evidence and explicit user approval;
no blanket `nvarchar(2000)` promotion is implied.

The complete domain export corrects the source mapping. `BWK_multi` is not a
Boolean: each municipality worksheet has 18 non-NULL values and 10,931 NULL
values, with observed non-NULL text including `023`, `042`, and `259`. The
original text and leading zeros must be preserved. `PLZ_multi` has values `0`
and `1`; `GZ22025` has categorical codes `1` and `4`. These fields remain
categorical source text and must not be converted to Boolean without documented
semantic justification. All source numeric values remain exact; no rounding,
truncation, or tolerance rule is permitted.

### `KGN2024` and region-code semantics

The original `Grenzregionen` header is `KRS2025`, `KRS_NAME`, `KGN2024`,
`KGN_NAME`. The row-2 description for `KGN2024` is
`Grenzregionen - Nachbarländer (2025) Kennziffer`; the source does not state
that the `2024` suffix should be renamed. `Nutzungshinweise` identifies the
workbook as the BBSR system at territorial status `31.12.2025`, with status
date `11.09.2026`. The complete observed border-code domain is `10`, `20`,
`30`, `40`, `50`, `60`, `70`, `80`, `90`, and `99`. The evidence supports
preserving `KGN2024` and its metadata;
the historical meaning of the suffix itself remains `PENDING`.

The regional Data rows contain no NULL or blank code/name values. The 448
`Metropolregionen` rows include 152 `KMR2025='999'` / `KMR_NAME='keine
Metropolregion'` explicit no-region classifications and 296 actual membership
rows. The 408 `Grenzregionen` rows include 313 `KGN2024='99'` /
`KGN_NAME='keine Grenzregion'` explicit no-region classifications and 95
actual membership rows covering 87 districts. The 448 `Metropolregionen` rows
have 296 actual membership rows covering 248 districts. There are zero
duplicate source coordinates and zero duplicate full membership tuples.
The proposed bridge retains every row and uses a derived status to exclude
these no-region classifications from membership counts; NULL, blank, and
unrecognized future values remain review conditions.

### Stage 03 validation result (SSMS runtime verified; 2026-11-25)

Stage 03 completed successfully in SSMS. The retained evidence is
`sql/test/40.csv` through `sql/test/50.csv`, for `SourceFileId = 5` and
SHA-256 `083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525`.

| Worksheet | Total rows | `NO_REGION` rows | `MEMBER` rows | Member districts | Multi-membership districts | Maximum memberships | District codes |
|---|---:|---:|---:|---:|---:|---:|---:|
| `Metropolregionen` | 448 | 152 | 296 | 248 | 46 | 3 | 400 |
| `Grenzregionen` | 408 | 313 | 95 | 87 | 8 | 2 | 400 |

The stage-03 domain and uniqueness results are also `PASS`: there are 25
distinct region code/name combinations (15 metropolitan, 10 border), all
source frequency totals reconcile exactly to 856 rows, and there are zero
unknown `KGN2024` values outside the observed domain
`10,20,30,40,50,60,70,80,90,99`. Duplicate source coordinates, duplicate
membership tuples, code/name conflicts, and unknown region rows are all zero.
The 24,628 occurrences of `99` in unrelated BBSR source fields are not
regional `NO_REGION` classifications or validation failures. Both worksheet
headers and metadata passed; the original `KGN2024` field name and separate
2025 metadata description are preserved.

All 391 genuine membership rows were independently cross-checked against the
code/name domain. The validation grouped source membership rows by worksheet
and exact source-text `KRS2025`, preserved every source row, and checked both
worksheets, source coordinates, duplicate tuples, code/name conflicts, exact
special pairs, and separate Header/Metadata evidence. `KGN2024` remains text
and is not renamed to `KGN2025`.

Stage 03 status is `PASS (SSMS runtime verified)`. No database, RAW, Excel,
Power BI, DDL, DML, rounding, numeric geographic-code coercion, or source-value
replacement was performed.

### Stage 04 validation result (SSMS runtime verified; 2026-11-27)

Stage 04 completed successfully in SSMS. Evidence is `sql/test/51.csv` through
`sql/test/64.csv` (14 result sets), for `SourceFileId = 5` and registered
SHA-256 `083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525`.
The SHA result is a registry equality check, not a recomputation of the
workbook SHA-256.

| Stage 04 check | Result |
|---|---|
| Execution context | `PASS` |
| Worksheet catalog | `PASS`; expected 6, actual 6, all 6 ordinal/name pairs correct, missing 0, unexpected 0, duplicate IDs/ordinals/names 0 |
| Worksheet catalog details | `PASS`; all six details |
| RAW coverage | `PASS`; 23,178 RAW rows, 23,154 Data rows, six worksheets, unexpected worksheet rows 0 |
| Tabular source positions | `PASS`; 250 positions and 150 physical RAW positional columns |
| Source-coordinate duplicates | `PASS`; 0 |
| RAW lineage | `PASS`; 23,178 rows checked and all 15 reported error indicators 0 |
| `Nutzungshinweise` | `PASS`; 14 rows: 10 `Metadata` and 4 `Blank`; all 14 have `ReferenceDate = 2025-12-31` |
| Five tabular worksheet dates | `PASS`; `ReferenceDate` remains `NULL`; no date inferred or filled |
| Source date evidence | `PASS`; territorial `2025-12-31` / `Gebietsstand 31.12.2025`; workbook status `2026-09-11` / `Stand 11.09.2026` |
| Metadata detail | 2 date-evidence rows `PASS`; 8 unrelated descriptive rows are expected `REVIEW` |
| `SourceRowKind` reconciliation | `PASS`; 17 grouped results reconcile exactly to 23,178 RAW rows |

An older source-review note reported `Metadata=15`. The current verified RAW
snapshot is 10 `Metadata` plus 4 `Blank` rows, so the old value is retained as
a historical discrepancy rather than treated as a current failure. The Stage
04 row-kind totals, 14-row worksheet coverage, and all-14-row date checks
support the current classification. Stage 04 status is `PASS (SSMS runtime
verified)`.

### Evidence status matrix

| Finding | Status | Evidence / limitation |
|---|---|---|
| 250 source positions and RAW shape | VERIFIED | 16 + 150 + 76 + 4 + 4 mapped positions; six worksheets and source lineage retained |
| `AAB_NAME`, `N2D_NAME`, `AAV_NAME` comparison rules | VERIFIED / PROPOSED | Exact counts, source examples, and comparison-only function documented; RAW is unchanged |
| `bev25` parsing and all-400 reconciliation | VERIFIED / PENDING FINAL-MODEL APPROVAL | Historical population aggregation was exact; supplied strict evidence records 131 exact area matches, 269 source-value differences, and zero invalid/missing rows; no rounding or tolerance rule is approved |
| Final `fl25` SQL type and round-trip | VERIFIED / RUNTIME PASS | `fl25` remains source text beside `decimal(21,17)`; Stage 06 reports zero typed numeric failures and preserves the 131/269 district outcomes |
| `KGN2024` source naming and 2025 metadata | VERIFIED | Header/row-2 description/workbook metadata inspected; suffix interpretation remains open |
| Stage 02 field coverage and candidate type safety | PASS | 250/250 positions and 250/250 candidate profiles passed; source-version check is `PASS` for `SourceFileId = 5` |
| Stage 02 domain semantics | PENDING_REVIEW | 156,461 distinct-value rows were exported completely; all 250 field domains remain pending semantic approval |
| `BWK_multi`, `PLZ_multi`, `GZ22025` source mapping | VERIFIED correction / PENDING semantic approval | Preserve categorical source text; `BWK_multi` is not Boolean and leading zeros are material |
| Stage 03 regional validation | PASS (SSMS runtime verified) | Exports `40.csv` through `50.csv` verify 448/408 rows, 400 district codes per worksheet, exact `NO_REGION` classifications, 296/248 and 95/87 member row/district counts, 46/8 multi-membership districts, maxima 3/2, zero duplicate coordinates/tuples, no conflicts, and the complete ten-code `KGN2024` domain |
| Stage 04 source lineage and reference-date validation | PASS (SSMS runtime verified) | Exports `51.csv` through `64.csv` verify source identity, six worksheets and catalog details, 23,178 RAW / 23,154 Data rows, 250/150 source positions, zero coordinate duplicates, zero lineage indicators, 14 `Nutzungshinweise` rows (10 Metadata + 4 Blank), NULL tabular dates, both date-evidence checks, expected descriptive-metadata review rows, and 17 reconciled `SourceRowKind` groups |
| `99`/`999` no-region reporting guard | PROPOSED / PENDING | Exact source classifications verified; live report/cardinality guard not executed |
| Read-only SQL connection attempt | FAILED (connection only) | The client could not establish the explicitly verified target connection; no typed query executed |
| Typed lineage, composite FKs, and cardinality | PENDING | Stage 04 closes the RAW-side source lineage gate; typed post-implementation checks remain pending in the six-stage query pack at [`../sql/bbsr_validation/README.md`](../sql/bbsr_validation/README.md) |

## Potential joins to the existing sources

- BNetzA has `Postleitzahl`, `Ort`, and `Kreis/kreisfreie Stadt`, but no
  approved AGS/ARS column. A district-name join to `KRS_NAME` or a postal-code
  join to `PLZ_Verwaltungssitz` is only a review candidate: names and postal
  codes are not unique or stable enough to be accepted as an exact key.
  Coordinate-based assignment would require boundary geometry, which this
  workbook does not contain.
- KBA `FZ 27.x` has `Land` and vehicle-category measures at federal-state
  level, not municipality or district identifiers. A reviewed state mapping to
  `BLD2025`/`BLD_NAME` is possible for aggregate analysis; it is not a
  municipality/district join and must not be presented as one.
- The exact join keys for future typed integration are therefore
  `BNetzA -> BBSR` only after a separately approved geographic resolution
  method, and `KBA -> BBSR` only at state level through a reviewed mapping.

## Reuse assessment and implemented minimal extension

Reuse the existing XML-first `WorkbookReader`, `RawRowRecord`, source hash and
coordinate logic, transactional `SqlRawLoader`, checkpoint/retry behavior,
source locks, and independent reconciliation. Do not create a BBSR-specific
ingestion framework.

The implementation preserves the original workbook bytes plus every retained
worksheet row, positional cell value, presence state, formula/cache state,
coordinate, and row hash in the same sense as the current RAW contract. The
current contract does not land Excel presentation metadata such as formatting,
comments, hyperlinks, drawings, or merged-cell layout; the original workbook
must remain the authoritative evidence for those. Adding such metadata to RAW
would be a separate decision, not an assumption in this extension.

The implemented schema is one new positional table,
`raw.BbsrRows`, with the existing lineage columns plus `WorksheetName`,
`ReferenceDate`, `SourceColumnCount`, a variable-length presence mask stored up
to 19 bytes, a 32-byte row
hash, and `col_a` through `col_et` (150 Unicode text positions). The six source
worksheets retain their own `SourceColumnCount` values (1, 16, 150, 76, 4,
and 4). The existing control and ingestion tables remain shared. The source
system allow-list includes `BBSR`, and the schema contract includes the new
table and its lineage/coordinate/check constraints.

Implemented changes:

1. Added a BBSR manifest entry with the verified hash, six exact worksheet names,
   per-worksheet widths, reference date, and source path convention.
2. Generalized reader and loader width/table selection from the current
   BNetzA/KBA two-width assumption to a manifest-provided worksheet width;
   keep the same XML cell-presence, Unicode, formula-cache, row-hash,
   coordinate, and source-immutability rules.
3. Added BBSR row-kind rules for the instruction sheet and the two-row tabular
   headers; every row is retained, including metadata and blank rows.
4. Added the `raw.BbsrRows` migration, adapter contract, preflight inventory, and
   independent source-to-RAW reconciliation. Do not alter existing BNetzA or
   KBA rows or their fixed masks.
5. Added targeted offline tests for variable widths, exact per-worksheet masks, leading-zero
   identifiers, the six-sheet inventory, row gaps, and the no-SQL/no-write
   contract. The migration is prepared for direct production execution only;
   SchemaTest and TransactionTest are intentionally skipped and no live
   migration or import was performed during preparation.

## Direct production deployment and failure handling

The approved execution order is the target-gated migration against
`GermanyEVCharging`, followed by the runner with
`--confirm-production-write`. The runner does not open a SchemaTest or
TransactionTest connection for this BBSR deployment. Batch size remains fixed
at 200, the existing reader/source hashes/RAW contract are unchanged, and the
production TLS exception remains opt-in and target-gated.

The preflight and post-write stability check compares only the original
BNetzA/KBA records. It resolves the original `SourceFileId` set and restricts
all dependent hashes, locations, worksheets, batches, work items,
checkpoints, and original RAW rows to that lineage. Rows are read in bounded
primary-key windows and each window retains an exact payload digest, so BBSR
additions do not appear as modifications and row counts are not used as a
substitute for payload comparison.

The runner records SQL and write-attempt evidence separately from confirmed
commits. An unknown commit outcome is never reported as zero writes. A failure
after a write attempt preserves the exception, marks reconciliation as
required, and blocks automatic retry until an independent read-only
reconciliation passes. Exit code 0 is reserved for a completed live import
whose independent reconciliation passes (or for the explicitly non-live
dry-run preparation path).

## Verified production migration result

The migration preflight connected to `localhost\SQLEXPRESS` as
`ws2025\saeed` and verified `DB_NAME() = GermanyEVCharging`. Before DDL, the
database contained exactly 4 original `ctl.SourceFiles` rows, no `BBSR`
source registration, `raw.BnetzaRows = 117,673`, and `raw.KbaRows = 62,181`.
The observed trusted source constraint was:

```text
([SourceSystemCode]='KBA' OR [SourceSystemCode]='BNETZA')
```

The root cause of SQL error 51006 was an exact-predicate mismatch: the
migration accepted only a normalized `IN (...)` spelling and did not recognize
SQL Server's legitimate normalized `OR` spelling. The guard now compares the
normalized expression against the finite, semantically verified BNetzA/KBA and
BNetzA/KBA/BBSR `IN` and `OR` permutations. Additional source systems,
unexpected operators, disabled constraints, and untrusted constraints remain
rejected.

The target-gated migration ran with the approved local `sqlcmd -C` TLS
exception, explicit `-d GermanyEVCharging`, `-b`, and
`-v ExpectedTargetDatabase=GermanyEVCharging`. The migration exit code was
`0`; a second run exercising the idempotent already-extended path also exited
`0`. Independent read-only validation then passed with 165 total BBSR table
columns, exactly 150 positional columns (`col_a` through `col_et`), both
approved BBSR foreign keys, all required BBSR constraints, the trusted
BNETZA/KBA/BBSR source allow-list, unchanged BNetzA/KBA counts, zero BBSR
source registrations, and zero BBSR data rows.

This was the schema-only production checkpoint before the data import:
existing BNetzA/KBA records were preserved at their verified preflight counts
and no BBSR data had yet been imported. The historical failed import report
[`reports/bbsr-import-production-20261124.json`](../reports/bbsr-import-production-20261124.json)
is preserved unchanged. The migration status at that checkpoint was
`MIGRATION_PASS`; the subsequent import and reconciliation are recorded below.

## Verified reconciliation and dry-run evidence

The following values were verified from the original workbook and the full
offline dry-run; they are not evidence of a live database write:

| Measure | Expected |
|---|---:|
| Source files | 1 |
| Worksheets | 6 |
| Retained RAW rows | 23,178 |
| Populated cells | 1,830,006 |
| Missing positional cells | 21,866 |
| Municipality rows | 10,949 |
| District rows | 400 |
| Duplicate source coordinates | 0 |
| Source hash mismatch | 0 |
| Formula-cache blockers | 0 |
| Fresh batch-200 checkpoints | 120 (`1+55+55+3+3+3`) |
| New database records | 23,314 |
| Expected total database records | 204,246 |
| Dry-run duration | 37.476 seconds (peak memory unavailable) |

The verified per-worksheet presence-mask lengths are `1/2/19/10/1/1` bytes.
The current verified row-kind totals are `Data=23,154`, `Header=10`,
`Metadata=10`, and `Blank=4`. The only explicit source reference date is
`2025-12-31` on `Nutzungshinweise`; other worksheet `ReferenceDate` values
remain NULL rather than being inferred. `GEM2025`, `GEM2025_RS`, `KRS2025`,
and related geographic identifiers remain Unicode text, including leading
zeros. Excel number formats were inspected but are not applied to the RAW
payload; any semantic numeric conversion belongs in a separately documented
Staging layer.

An older version of this narrative reported `Metadata=15`. That historical
discrepancy is preserved for traceability, but the current SSMS Stage 04
evidence supports 14 `Nutzungshinweise` rows classified as 10 `Metadata` and 4
`Blank`: the `SourceRowKind` groups reconcile to 23,178 RAW rows, all 14 rows
carry `ReferenceDate = 2025-12-31`, and the two date-evidence rows plus eight
unrelated descriptive rows are reported separately.

Implementation evidence:

- Runner: [`tools/run_bbsr_import.py`](../tools/run_bbsr_import.py)
- Dry-run report: [`reports/bbsr-import-dry-run.json`](../reports/bbsr-import-dry-run.json)
- Migration: [`sql/migrations/20261120_01_add_bbsr_raw.sql`](../sql/migrations/20261120_01_add_bbsr_raw.sql)
- Focused tests: 7 passed; complete offline suite: 155/155 passed.
- Offline migration guard validation: `PASS`; exact observed SQL Server OR
  expression accepted and unsafe operator/additional-system variants rejected.
- Dry-run status: `PASS`; verified production schema status:
  `MIGRATION_PASS`; BBSR import status: `NOT_RUN`.
- T-SQL runtime execution and independent production schema validation:
  `PASS`; SQL migration exit code `0`; idempotency rerun exit code `0`.

## Verified BBSR production import closeout (2026-11-24)

The authorized production import completed with `status=PASS`,
`phase_status=BBSR_IMPORT_RECONCILED`, `commit_outcome=CONFIRMED`, and
`unknown_commit_outcome=false`. The authoritative report is
[`reports/bbsr-import-production-postmigration-20261124.json`](../reports/bbsr-import-production-postmigration-20261124.json),
SHA-256
`f671f2267591e1aef68b7f961666005100727ecd9feb3fb7f4abba0ef62c9a70`.

The post-write report records actual values as follows:

| Check | Actual result |
|---|---:|
| BBSR retained RAW rows (`raw.BbsrRows`) | 23,178 |
| BBSR rows read / written by loader | 23,178 / 23,178 |
| BBSR worksheets | 6 |
| Worksheets reaching source EOF | 6 of 6 |
| Reconciled checkpoints (`ctl.IngestionCheckpoints`) | 120 |
| Payload mismatches | 0 |
| Duplicate coordinates | 0 |
| Lineage failures | 0 |
| Incomplete worksheets | 0 |
| Unknown commit outcomes | 0 |
| Existing-record modifications | 0 |

The independent reconciliation's actual counts equal its expected counts for
`raw.BbsrRows=23,178` and `ctl.IngestionCheckpoints=120`. The loader completed
at source EOF, and all 128 transaction-evidence entries were confirmed and
committed. The live schema gate also reports `raw.BbsrRows` present with 165
columns, 150 positional columns through `col_et`, one coordinate constraint,
and one trusted BBSR source constraint.

The existing BNetzA/KBA baseline is unchanged by exact count and SHA-256
comparison before and after the BBSR write:

| Source | Actual RAW rows after import |
|---|---:|
| BNetzA | 117,673 |
| KBA | 62,181 |
| BBSR | 23,178 |
| **Total RAW** | **203,032** |

The dry-run fields `expected_new_database_records=23,314` and
`expected_total_database_records=204,246` remain planned values and are not
reported here as measured database totals. The earlier failed report remains
preserved at
[`reports/bbsr-import-production-20261124.json`](../reports/bbsr-import-production-20261124.json);
no report was overwritten or deleted. The report's retained
`sql_validation.status=PENDING_SSMS_PARSE` is preparation metadata; the live
`schema_gate` and post-write reconciliation passed, so it is not a remaining
production reconciliation failure.

## Verified municipality profiling and AGS join validation (2026-11-24)

Live SQL profiling was completed for the two municipality-level 2025 source
worksheets `Administrativ` and `Gemeindereferenz (inkl. Kreise)`. In this
profiling, AGS refers to the municipality identifier represented by
`GEM2025`, and ARS refers to the municipality `Regionalschlüssel` represented
by `GEM2025_RS`. A Data row is a source row classified as `Data`; header,
metadata, and blank rows are excluded. Missing means NULL or blank, and
invalid means a nonmissing value that fails the profiling query's AGS/ARS
validity predicate.

| Worksheet | Data rows | Distinct AGS | Distinct ARS | Missing AGS/ARS | Invalid AGS/ARS |
|---|---:|---:|---:|---:|---:|
| `Administrativ` | 10,949 | 10,949 | 10,949 | 0 | 0 |
| `Gemeindereferenz (inkl. Kreise)` | 10,949 | 10,949 | 10,949 | 0 | 0 |

The live FULL OUTER JOIN on AGS produced the following result:

| Join measure | Result |
|---|---:|
| `TotalJoinedRows` | 10,949 |
| `MatchedMunicipalities` | 10,949 |
| `OnlyInAdministrativ` | 0 |
| `OnlyInGemeindereferenz` | 0 |
| `DifferentARS` | 0 |

This completes the BBSR municipality profiling milestone for these two 2025
worksheets. AGS is unique within each worksheet, the municipality code sets
match exactly, and ARS agrees for every matching AGS. A one-to-one join on AGS
is therefore supported for these two source worksheets.

The validation is intentionally limited to row counts, AGS/ARS presence and
validity, AGS uniqueness and set equality, and ARS agreement for matching AGS.
Other attributes have not been compared. This result does not approve a
geographic join between BBSR and BNetzA or KBA; no BNetzA/KBA geographic join
is approved by this profiling milestone.

## Verified BBSR population reconciliation (2025)

The completed reconciliation uses the 2025 population field `bev25` from the
same BBSR workbook, retained in `raw.BbsrRows`, and compares the municipality
worksheet `Administrativ` with the district worksheet `Kreisreferenz`.

The two datasets have different grains:

- `Administrativ` is municipality grain: each `Data` row represents one
  municipality, identified by `GEM2025`, and carries its district identifier
  in `KRS2025` plus municipality population in `bev25`.
- `Kreisreferenz` is district grain: each `Data` row represents one district,
  identified by `KRS2025`, and carries the district population in `bev25`.

The reconciliation filters both worksheets to `RowKind = Data`, joins each
municipality to its district by the exact text key `KRS2025`, and groups the
municipality rows by that key. For each checked district, the municipality
population sum is compared with the corresponding `Kreisreferenz.bev25`;
the reported difference is `SUM(Administrativ.bev25) - Kreisreferenz.bev25`.
`KRS_NAME` is used as the reported district label, not as the join key.

| District | Municipalities | Municipality `SUM(bev25)` | `Kreisreferenz.bev25` | Difference |
|---|---:|---:|---:|---:|
| Köln, Stadt | 1 | 1,025,523 | 1,025,523 | 0 |
| Rhein-Erft-Kreis | 10 | 476,913 | 476,913 | 0 |
| Rheinisch-Bergischer Kreis | 8 | 283,775 | 283,775 | 0 |
| Rhein-Sieg-Kreis | 19 | 603,456 | 603,456 | 0 |

The reconciliation was completed for all 400 districts for source year 2025;
the four rows above are representative named results, not the full scope. The
population difference was zero for every district in the historical evidence.
The historical area comparison rounded both municipality and district `fl25`
values to four decimal places; that result is not accepted for the final model.
The strict script now reports exact differences and classifies each district as
`EXACT_MATCH`, `SOURCE_VALUES_DIFFER`, or `INVALID_OR_MISSING`. A zero
aggregate difference does not prove row-level correctness: missing or
duplicated municipalities, incorrect district assignments, or compensating
errors could still produce the same aggregate. It does not approve a
geographic join from BBSR to BNetzA or KBA, and the final
typed lineage/cardinality checks remain pending.

## Verified BNetzA/BBSR municipality candidate matching analysis

The verified preliminary candidate matching analysis is limited to `Köln` and
`Rhein-Erft-Kreis`. It compares BNetzA charging-equipment rows with BBSR
municipality names from the 2025 reference data. These counts represent
charging equipment rows, not charging points.

| Scope | Total charging-equipment rows | Exact-name candidates | Needs review | Unmatched name variants |
|---|---:|---:|---:|---:|
| `Köln` | 1,477 | 1,433 | 44 | 14 |
| `Rhein-Erft-Kreis` | 427 | 419 | 8 | 6 |
| **Total** | **1,904** | **1,852** | **52** | **20** |

There are no ambiguous exact-name candidates in this scope. Overall candidate
coverage is `1,852 / 1,904 = 97.27%`. The exact-name results are preliminary
candidate matches, not approved AGS assignments. Postal addresses and other
geographic evidence have not yet been validated, so the analysis does not
approve a BNetzA-to-BBSR geographic join.

The BBSR reference year is 2025 and the BNetzA snapshot is September 2026.
The BNetzA RAW data remains unchanged; this analysis is documentation and
review evidence only and does not rewrite source or RAW records.

## Verified BNetzA equipment and coordinate profiling (2026-11-25)

The verified SSMS profiling result uses `raw.BnetzaRows` from the BNetzA
September 2026 snapshot. The checked Kerpen-Sindorf equipment identifiers are
`1055053`, `1055054`, and `1055069`. Each identifier occurs exactly once in
the imported BNetzA `Data` rows. All three rows share latitude `50.911672`
and longitude `6.683405`.

| Measure | Result |
|---|---:|
| Equipment rows | 3 |
| Distinct equipment IDs | 3 |
| Declared charging points | 6 |
| Coordinate groups at 6 decimals | 1 |

The shared coordinates do not prove a single physically verified charging
site. Coordinates must not be used as the sole deduplication key. Equipment
count, charging-point count, and site count are distinct analytical measures.
This profiling result makes no full-dataset equipment-ID uniqueness claim.

## Verified cross-source district charging KPI (2026-11-25)

The following KPIs were calculated at district grain from the BNetzA September
2026 snapshot in `raw.BnetzaRows` and the BBSR 2025 reference data in
`raw.BbsrRows`, worksheet `Kreisreferenz`. The geographic scope is explicitly
limited to these two reviewed mappings:

| KPI district label | BNetzA scope | BBSR `Kreisreferenz` mapping |
|---|---|---|
| `Köln` | BNetzA district scope `Köln` | `KRS_NAME = Köln, Stadt` |
| `Rhein-Erft-Kreis` | BNetzA district scope `Rhein-Erft-Kreis` | `KRS_NAME = Rhein-Erft-Kreis` |

For each mapped district, BNetzA rows were restricted to `RowKind = Data` and
grouped at district grain. Equipment is the count of BNetzA equipment rows in
the mapped scope. Charging points are the sum of the declared charging-point
values on those rows. Population is the BBSR `bev25` value from the matching
district row in `Kreisreferenz`; the district identity is resolved through the
reviewed mapping above and the BBSR district key `KRS2025`. The population
relative KPI is calculated as:

```text
Points per 1000 residents = Charging points / Population * 1000
```

The area-normalized density uses the BBSR `fl25` value from the same
`Kreisreferenz` district row. It is calculated as:

```text
Points per 100 km² = Charging points / Area in km² * 100
```

Thus, the geographic grain is the reviewed administrative district mapping:
charging points are aggregated within the BNetzA district scope, while area
and population are taken from the corresponding BBSR district row. The area
measure is district area in square kilometres, not a municipality, postal
code, charging-site, or point-radius measure.

The result, rounded to two decimal places, is:

| District | Equipment | Charging points | Area (km²) | Population | Points per 1000 residents | Points per 100 km² |
|---|---:|---:|---:|---:|---:|---:|
| `Köln` | 1,477 | 2,711 | 405.02 | 1,025,523 | 2.64 | 669.35 |
| `Rhein-Erft-Kreis` | 427 | 781 | 704.70 | 476,913 | 1.64 | 110.83 |

Equipment, charging points, and population are absolute counts. The points per
1,000 residents value is a derived relative density measure; it is not an
equipment-per-resident measure and does not convert equipment rows into sites.
The area values are absolute district areas from BBSR `fl25`; points per
100 km² is a derived geographic density measure and does not indicate how
charging points are distributed within the district.
The BNetzA observations are from September 2026, while the BBSR population is
the 2025 reference values (`2025-12-31` / `Gebietsstand 31.12.2025`) for both
population and area. The KPIs therefore combine a 2026 charging snapshot with
2025 BBSR denominators and must not be presented as same-date measures.

This is a documented two-district review calculation, not a nationwide
approval of a BNetzA-to-BBSR geographic join. The KPI alone does not measure
charging accessibility or adequacy: it does not capture spatial distribution,
travel distance, site clustering, public or operational availability,
charging power or speed, utilization and demand, vehicle fleet size, private
charging, or cross-district travel. It should therefore be used only as a
descriptive district-level density indicator. Neither points per 1,000 residents
nor points per 100 km² is a sufficiency, coverage, or service-quality conclusion;
the area KPI in particular can conceal intra-district concentration and does
not establish accessibility or adequacy.


## Hardened BBSR typed acceptance validation — 2026-11-27 UTC — v2026-11-27.1

The post-deployment validators were executed read-only against the committed
tables. Evidence is retained in
[`../reports/bbsr-stage05-runtime-20261127-hardened.txt`](../reports/bbsr-stage05-runtime-20261127-hardened.txt)
and
[`../reports/bbsr-stage06-runtime-20261127-hardened.txt`](../reports/bbsr-stage06-runtime-20261127-hardened.txt).
The migration had already committed before this separate Stage 05/06 runtime
acceptance validation and was not rerun.

Stage 05 passed with final `FailureCount=0`. Stage 06 reported final
`FailureCount=0` and `PASS_WITH_LINEAGE_LIMITATION`: 157 materialized source
text columns had zero exact mismatches under NULL, DATALENGTH, and complete
VARBINARY(MAX) checks; all 250 original worksheet-local positions were
covered; numeric sidecars had zero failures; all 856 membership source rows
had correct source-specific `RegionType`, `RegionSourceField`, and derived
`MembershipStatus`; and the exact decimal aggregation overcounts were
population `24934121` and area `66209.28000000000019600`.

The 400 RAW district totals were population `83467117` and area
`357675.51000000000046700`. Distinct eligible and independently safe-filtered
totals covered 301 districts and returned population `67584608` and area
`256888.72000000000051400`; the naive membership join used 391 rows and
returned population `92518729` and area `323098.00000000000071000`.

The structural provenance limitation is explicit: no typed table has a
canonical RAW-coordinate FK, although `BbsrDistrict` has a separate RAW FK
for the `Bez_KRS` coordinate. Typed-to-RAW comparisons passed, but RAW/ctl
unchanged is inferred only from the read-only operation, not independently
proven with before/after snapshots. The original workbook was not rechecked,
so this task does not independently prove Excel-to-RAW fidelity.

## Stage 07 independent source-to-RAW integrity audit - 2026-11-27 UTC

The original workbook was independently rechecked in the new Stage 07 audit.
The evidence is retained in
[`../reports/bbsr-stage07-excel-to-raw-integrity-audit-20261127.json`](../reports/bbsr-stage07-excel-to-raw-integrity-audit-20261127.json)
and
[`../reports/bbsr-stage07-excel-to-raw-integrity-audit-20261127.md`](../reports/bbsr-stage07-excel-to-raw-integrity-audit-20261127.md).
The exact path was
`C:\PowerBI\EVChargingRaw\bbsr\raumgliederungen-referenzen-2025.xlsx`; its
size was `8768335` bytes and its SHA-256 was
`083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525`, matching
the manifest and `ctl.SourceFileId = 5`.

Stage 07 passed all mandatory exactness gates: six worksheet names/order,
`23,178` retained rows, `23,154` Data rows, `1,851,872` source positions,
`1,830,006` populated source cells, and `3,476,700` RAW storage positions
including outside-width NULL checks. Reader-to-RAW exact text/UTF-16
comparisons reported zero mismatches, as did source-row/mask checks, OOXML
logical/lexical checks, numeric representation checks, Unicode/whitespace or
blank checks, and unexplained conversions. The separate territorial date
evidence (`Gebietsstand 31.12.2025`) and workbook status date
(`Stand 11.09.2026`) were both found and retained as distinct facts.

This present-day comparison does not establish historical RAW/ctl immutability.
The three previously reported missing canonical RAW-coordinate foreign keys
remain a separate unresolved limitation.

## Stage 08 - RAW coordinate foreign-key readiness audit - 2026-11-27 UTC

New runtime evidence is retained at
[`../reports/bbsr-stage08-raw-coordinate-fk-readiness-20261127-runtime.json`](../reports/bbsr-stage08-raw-coordinate-fk-readiness-20261127-runtime.json)
and
[`../reports/bbsr-stage08-raw-coordinate-fk-readiness-20261127-runtime.md`](../reports/bbsr-stage08-raw-coordinate-fk-readiness-20261127-runtime.md).
The audit used the existing production read-only connection and made no
persistent database or source-data changes.

The observed RAW key is the unique constraint
`UQ_raw_BbsrRows_SourceCoordinate` over
`SourceFileId, SourceWorksheetId, SourceRowNumber`; the RAW primary key
`PK_raw_BbsrRows` remains the surrogate `BbsrRowId`. Metadata confirmed exact
`BIGINT, BIGINT, INT` type and nullability compatibility and matching child
source-coordinate indexes.

Every typed coordinate matched one RAW row: 10,949 municipality rows, 400
district rows, and 856 membership rows. All matched RAW rows were `Data`.
Missing, duplicate, and invalid coordinate counts were zero for each table.
The per-table recommendation is `READY`, while the overall Stage 08 state is
`READY_FOR_CONSTRAINT_REVIEW` and no FK was added.

The separate district `Bez_KRS` provenance FK was present, trusted, enabled,
and validated independently; it is not canonical district lineage. Constraint
creation remains operationally reviewable because trusted validation can take
schema/data locks, snapshot isolation was off during the audit, and existing
`NO_ACTION` behavior requires typed dependents to be handled before RAW source
version retirement.

## Stage 09 final evidence reconciliation - 2026-11-27 UTC

Stage 09 is `COMPLETE`. This is a read-only documentation and evidence
closeout; it does not authorize or execute a migration, import, DDL, or DML.

Evidence checked:

- [`../reports/bbsr-stage07-local-20261127-130601.json`](../reports/bbsr-stage07-local-20261127-130601.json)
- [`../reports/bbsr-stage07-local-20261127-130601.md`](../reports/bbsr-stage07-local-20261127-130601.md)
- [`../reports/bbsr-stage08-raw-coordinate-fk-readiness-20261127-local.json`](../reports/bbsr-stage08-raw-coordinate-fk-readiness-20261127-local.json)
- [`../reports/bbsr-stage08-raw-coordinate-fk-readiness-20261127-local.md`](../reports/bbsr-stage08-raw-coordinate-fk-readiness-20261127-local.md)
- [`../reports/bbsr-stage09-validation-20261127T125024Z.json`](../reports/bbsr-stage09-validation-20261127T125024Z.json)
- [`../reports/bbsr-stage09-validation-20261127T125024Z.md`](../reports/bbsr-stage09-validation-20261127T125024Z.md)
- [`../reports/bbsr-stage09-validation-20261127.json`](../reports/bbsr-stage09-validation-20261127.json)
- [`../reports/bbsr-stage09-validation-20261127.md`](../reports/bbsr-stage09-validation-20261127.md) (cross-checked because the Stage 07/08 evidence embeds that path)

Stage 07 executed with exit code `0` and overall status `PASS`. Its mandatory
failure list is empty and all 21 mandatory statuses pass. The approved source
identity is `SourceFileId = 5`, `raumgliederungen-referenzen-2025.xlsx`,
`8768335` bytes, SHA-256
`083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525`.
Independent checks confirmed `23178` retained rows, `3476700` RAW physical
positions, `0` reader-to-RAW text mismatches, `0` row-metadata mismatches,
`0` presence-mask mismatches, `0` row-hash mismatches, and no missing, extra,
or duplicate RAW coordinates.

Stage 08 executed with exit code `0` and status `EXECUTED`; its overall status
is `READY_FOR_CONSTRAINT_REVIEW`. All nine named mandatory gates pass,
`all_mandatory_gates_passed` is true, and the mandatory-failure list is empty.
Exact canonical-coordinate matches are `10949/10949` for
`BbsrMunicipality`, `400/400` for `BbsrDistrict`, and `856/856` for
`BbsrDistrictRegionMembership`; missing, duplicate, invalid, and non-Data
anomalies are zero. The proposed parent is the unique
`UQ_raw_BbsrRows_SourceCoordinate` key.

Stage 09 test evidence is `PASS`: 24 negative tests, 155 regression tests,
and 179 full-suite tests, all with zero failures, errors, or skips. The report
marks the run read-only with `database_modified = false` and
`workbook_modified = false`.

The three canonical RAW-coordinate foreign keys remain `NOT IMPLEMENTED`.
Stage 08 readiness is a constraint-review recommendation, not deployment.
Historical RAW/ctl immutability remains unproven because these present-day
read-only checks did not provide before/after historical snapshots. Earlier
reports and their original timestamps are preserved.

## Stage 10 implementation and live-verification handoff - 2026-12-01 UTC

The approved live SQL result supplied for this stage confirms that the three
canonical RAW-coordinate foreign keys now exist and are `ENABLED_TRUSTED`:

| Parent table | Constraint | Parent/reference coordinate |
|---|---|---|
| `dbo.BbsrMunicipality` | `FK_BbsrMunicipality_RawCoordinate` | `SourceFileId, SourceWorksheetId, SourceRowNumber` -> the same columns on `raw.BbsrRows` |
| `dbo.BbsrDistrict` | `FK_BbsrDistrict_RawCoordinate` | `SourceFileId, SourceWorksheetId, SourceRowNumber` -> the same columns on `raw.BbsrRows` |
| `dbo.BbsrDistrictRegionMembership` | `FK_BbsrDistrictRegionMembership_RawCoordinate` | `SourceFileId, SourceWorksheetId, SourceRowNumber` -> the same columns on `raw.BbsrRows` |

The migration was not rerun by this workspace. The Stage 10 SQL verifier is
read-only and checks the exact names, parent/reference tables, all three
mapping ordinals, enabled/trusted state, `NOT FOR REPLICATION = false`, and
`NO ACTION` delete/update behavior through `sys.foreign_keys` and
`sys.foreign_key_columns`. It also emits orphan and duplicate audits.

The preserved pre-deployment Stage 08/09 counts were RAW retained `23,178`,
RAW `Data` `23,154`, municipality `10,949`, district `400`, and membership
`856`, with zero missing references and zero duplicate coordinate groups.
Because Stage 10 is DDL-only, the expected post-deployment counts are the
same; the approved-user read-only run must independently record those after
counts before this stage can be marked complete.

The runner correction is recorded in
[`../tools/run_bbsr_stage10_migration.ps1`](../tools/run_bbsr_stage10_migration.ps1):
report-directory initialization no longer evaluates `$PSScriptRoot` in the
parameter default, and native commands use Windows PowerShell-compatible
`System.Diagnostics.Process` capture with separate stdout/stderr and the
actual process exit code. Informational `sqlcmd` stderr therefore does not
become a false failure, while nonzero exits remain failures and full
diagnostics are retained. The read-only handoff is
[`../tools/run_bbsr_stage10_verification.ps1`](../tools/run_bbsr_stage10_verification.ps1).

Offline runner regression tests passed with exit code `0` (`3` tests); the
complete Python suite passed with exit code `0` (`183` tests). Historical
Stage 09 evidence remains preserved: `179` tests, exit code `0`. The sandbox
verification attempt correctly stopped at the identity gate with exit code
`12`; it did not connect to SQL Server. An approved local run must use:

```powershell
powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File .\tools\run_bbsr_stage10_verification.ps1
```

It will create timestamped JSON and text evidence under `reports\`.
The sandbox-only identity-gate evidence is preserved at
[`../reports/bbsr-stage10-verification-20261201T123927Z.json`](../reports/bbsr-stage10-verification-20261201T123927Z.json)
and
[`../reports/bbsr-stage10-verification-20261201T123927Z.txt`](../reports/bbsr-stage10-verification-20261201T123927Z.txt).
Until that run succeeds, the remaining limitations are unchanged: historical
RAW/ctl immutability is not proven by a present-day read-only check, and
unrelated semantic mapping questions remain unresolved. The Stage 10 final
At the time of this handoff entry, the Stage 10 final status was pending the
approved-user evidence; the final result is recorded below.

### Stage 10 final read-only verification - 2026-12-01 13:24:42 UTC

The corrected verifier was executed under `ws2025\saeed` against local
`ws2025\SQLEXPRESS` over Shared Memory. It returned SQLCMD exit code `0`,
reported `Status = PASS`, and the runner reported
`BBSR_TECHNICAL_SEPARATION_COMPLETE`. The worksheet catalog passed with
explicit `Latin1_General_100_BIN2` comparisons on both sides of each textual
set comparison; no `-W` or `-h` option is combined with the preserved `-y 0`
and `-Y 0` options.

The live evidence records RAW retained `23,178`, RAW `Data` `23,154`,
municipality `10,949`, district `400`, and membership `856`. The approved
source SHA-256 matched as `varbinary(32)` for `SourceFileId = 5`; the report's
uppercase hexadecimal display is only formatting. All three canonical
coordinate FKs are enabled and trusted with the exact three-column mappings,
zero orphan coordinates, and zero duplicate coordinate groups. The runner
records `read_only = true`, `database_modified = false`, and
`migration_executed = false`.

Final evidence: [`bbsr-stage10-verification-20261201T132442Z.json`](../reports/bbsr-stage10-verification-20261201T132442Z.json)
and [`bbsr-stage10-verification-20261201T132442Z.txt`](../reports/bbsr-stage10-verification-20261201T132442Z.txt).
The earlier blocked, failed, and pre-deployment reports remain preserved. The
complete automated suite passed with `186` tests and one safety skip; the
focused Stage 10 module passed with `6` tests and one safety skip.
