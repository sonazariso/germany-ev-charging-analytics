# BBSR target model design

## Strict numeric preservation policy

The candidate model preserves original BBSR numeric text in RAW and keeps
municipality and district `fl25` values independently. No rounding,
truncation, approximation, tolerance, or silent repair is permitted. A typed
conversion requires evidence that exact decimal arithmetic loses no original
value. The prior four-decimal comparison is historical evidence only and is
not an accepted final-model reconciliation rule. Exact source differences
remain visible and are never silently repaired.

Status: `VERIFIED — IMPLEMENTED AND RUNTIME-VALIDATED` (2026-11-27 UTC)

This document began as a candidate analytical model. Its final implementation
is now deployed by the target-gated migration linked below. The implementation
reads only the immutable RAW/ctl source slice and does not mutate RAW, ctl, or
the source workbook.

## Decision summary

The smallest practical candidate model is three analytical tables, in addition
to the existing immutable `ctl` lineage tables and `raw.BbsrRows`:

| Candidate table | Grain | Purpose |
|---|---|---|
| `BbsrMunicipality` | One `Data` row per `GEM2025` per `SourceFileId` | Municipality identity, names, administrative attributes, population/area, and municipality-level BBSR classifications |
| `BbsrDistrict` | One `Data` row per `KRS2025` per `SourceFileId` | District identity, district population/area, district classifications, and the municipality-to-district parent entity |
| `BbsrDistrictRegionMembership` | One regional source row per district and regional worksheet, including `NO_REGION` rows | Multiple metropolitan and border-region memberships without multiplying municipality or district facts |

The proposal deliberately does not create separate lookup tables for every
classification family. The source codes and labels are already the analytical
attributes needed for this scope; further normalization would add joins and
new keys without evidence that it improves correctness. The source's repeated
code/name pairs are retained once at the appropriate grain, while the original
occurrences remain losslessly traceable in `raw.BbsrRows`.

`GEM2025` and `KRS2025` are the candidate entity identity keys for municipality
and district rows. `BLD2025`, `DUG2025`, `GR22025`, `GZ22025`, and other BBSR
geographic/classification codes remain source-text attributes; they are not
automatically primary keys or unique identifiers, and no uniqueness constraint
is proposed for them. Leading zeros and original text are preserved.

## Source and version contract

| Item | Verified value |
|---|---|
| Source file | `raumgliederungen-referenzen-2025.xlsx` |
| SHA-256 | `083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525` |
| Workbook status | `Stand 11.09.2026` |
| Geographic reference | `Gebietsstand 31.12.2025` |
| Candidate reference year | 2025, from the source version and field descriptions |
| Row-level `ReferenceDate` | `NULL` for the five tabular sheets; do not infer/fill it |
| Explicit source date | `2025-12-31` appears on `Nutzungshinweise` and is retained in source metadata |
| Source lineage | `SourceFileId`, `SourceWorksheetId`, `SourceIdentifier`, `SourceRowNumber`, and `SourceRowSha256` back to `raw.BbsrRows` |

`SourceFileId` is the version key. A later workbook version must create a new
source-file version and must not overwrite the 2025 rows. `ReferenceYear` may be
stored as the explicit source version year after approval; it is not a substitute
for a missing row-level date. `ReferenceDate` stays nullable unless a future
source row explicitly supplies one or a separately approved version rule adds
one.

## Recorded strict stage-01 evidence

The supplied stage-01 evidence (`sql/test/30.csv`, `31.csv`, `32.csv`, plus the
SSMS source/worksheet screenshot) records `SourceFileId = 5`, three of three
worksheet groups `PASS`, 22,298 area source rows, zero NULL/blank values, zero
numeric conversion failures, zero precision-loss failures, and
`decimal(21,17) = PASS`. The 400-row district comparison records 131
`EXACT_MATCH`, 269 `SOURCE_VALUES_DIFFER`, zero `INVALID_OR_MISSING`, and
maximum absolute difference `0.00000000000020600`.

The regional assessment records 856 source rows, 391 genuine membership rows,
465 explicit `NO_REGION` rows, 301 covered districts, 90 extra naive-join rows,
population overcount `24934121`, and exact area overcount
`66209.28000000000019600`. These results keep municipality and district facts
independent; source differences remain visible and are not repaired.

## Recorded validation stage 02 evidence

Stage 02 execution was `SUCCESS`. The evidence files are `sql/test/33.csv`
(250 field profiles), `sql/test/34.csv` (source version), and `sql/test/35.csv`
(complete distinct-value domains).

| Result | Status |
|---|---|
| Source version | `PASS`; `SourceFileId = 5` |
| Field coverage | `PASS`; 250/250 positions |
| Candidate type safety | `PASS`; 250/250 profiles |
| Total source field occurrences | 1,851,358 |
| NULL / non-NULL occurrences | 21,862 / 1,829,496 |
| Explicit blank values | 0 |
| Reported numeric conversion failures | 0 |
| Distinct-value domain export | 156,461 rows |
| Domain semantics | `PENDING_REVIEW` for all 250 profiles |

The domain correction is binding for the candidate mapping: `BWK_multi` is a
textual categorical code, not a Boolean. In each of the two municipality
worksheets it has 18 non-NULL values and 10,931 NULL values; observed values
include `023`, `042`, and `259`, so the original text and leading zeros must be
preserved. `PLZ_multi` has observed values `0` and `1`, and `GZ22025` has
observed codes `1` and `4`; neither may be converted to Boolean without
documented semantic justification. All source numeric values remain exact;
rounding, truncation, and tolerance rules are prohibited.

## Recorded validation stage 03 evidence

Stage 03 completed successfully in SSMS. Evidence is retained in
`sql/test/40.csv` through `sql/test/50.csv` for `SourceFileId = 5`, SHA-256
`083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525`.

| Stage 03 check | Result |
|---|---|
| Source version | `PASS`; `SourceFileId = 5` |
| Regional worksheet coverage | `PASS`; `Metropolregionen` 448 rows / 400 districts; `Grenzregionen` 408 rows / 400 districts |
| Exact special-code classification | `PASS`; metropolitan `NO_REGION` 152, border `NO_REGION` 313, unknown or mismatched rows 0 |
| Genuine memberships | `PASS`; metropolitan 296 rows / 248 districts, border 95 rows / 87 districts, 391 total; all 391 rows independently cross-checked against the code/name domain |
| Multiple memberships | `PASS`; metropolitan 46 districts, maximum 3; border 8 districts, maximum 2 |
| Region code/name domain | `PASS`; 25 distinct code/name combinations (15 metropolitan, 10 border), exact reconciliation to all 856 source rows, no conflicts |
| `KGN2024` domain | `PASS`; `10,20,30,40,50,60,70,80,90,99`; unknown values 0 |
| Uniqueness | `PASS`; duplicate source coordinates 0, duplicate membership tuples 0, code/name conflicts 0, unknown region rows 0 |
| Non-region-field `99` occurrences | 24,628 unrelated BBSR source-field occurrences; not regional `NO_REGION` classifications or validation failures |
| Source headers and metadata | `PASS` for both worksheets; preserve original `KGN2024` and separate 2025 metadata description |

Stage 03 is `PASS (SSMS runtime verified)`. Stage 01 remains `PASS`; Stage 02
technical safety remains `PASS` while domain semantics remain
`PENDING_REVIEW`. Stages 05 and 06 are `PASS (SSMS runtime verified)` against
the committed tables. Any candidate-status language retained elsewhere in
this historical design is superseded by the final closeout at the end.

## Recorded validation stage 04 evidence

Stage 04 completed successfully in SSMS. Evidence is the 14-result-set export
set `sql/test/51.csv` through `sql/test/64.csv` for `SourceFileId = 5` and
registered SHA-256
`083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525`.
The SHA result is a registry equality check, not a recomputation of the
workbook SHA-256.

| Stage 04 check | Result |
|---|---|
| Execution context and source identity | `PASS`; `SourceFileId = 5`; registered SHA equality `PASS` |
| Worksheet catalog and details | `PASS`; 6 expected / 6 actual, all 6 ordinal/name pairs correct, no missing/unexpected worksheets or duplicate IDs/ordinals/names; all six details pass |
| RAW coverage and shape | `PASS`; 23,178 RAW rows, 23,154 Data rows, six worksheets, unexpected worksheet rows 0; 250 tabular positions and 150 physical RAW positional columns |
| Source-coordinate duplicates | `PASS`; 0 |
| RAW lineage | `PASS`; 23,178 rows checked and all 15 reported error indicators 0 |
| Dates and row kinds | `PASS`; 14 `Nutzungshinweise` rows comprise 10 `Metadata` and 4 `Blank`, all with `ReferenceDate = 2025-12-31`; five tabular worksheets retain `ReferenceDate = NULL` |
| Date evidence | `PASS`; `Gebietsstand 31.12.2025` maps to `2025-12-31`, and `Stand 11.09.2026` maps to workbook status date `2026-09-11` |
| Metadata detail and grouped reconciliation | `PASS` for 2 date-evidence rows; 8 unrelated descriptive rows are expected `REVIEW`; 17 `SourceRowKind` groups reconcile to 23,178 RAW rows |

An older narrative reported 15 `Metadata` rows. That value is preserved as a
historical discrepancy only; the current 14-row classification is supported by
the Stage 04 row-kind totals, the 10-plus-4 split, and the all-14-row date
checks. Stage 04 is `PASS (SSMS runtime verified)`.

## Candidate table contracts

The following are logical contracts, not executable DDL.

### `BbsrMunicipality`

Candidate columns are the municipality-grain portion of
`Gemeindereferenz (inkl. Kreise)` positions 1–75, plus `KRS2025` as the parent
district key. The 16 `Administrativ` fields map to these canonical columns or
to the district parent; they are not copied a second time merely because they
occur in a second worksheet.

Required lineage/version columns:

`BbsrMunicipalityKey` (surrogate primary key), `SourceFileId`,
`SourceWorksheetId`, `SourceIdentifier`, `SourceRowNumber`, `SourceRowSha256`,
`ReferenceYear`, and nullable `ReferenceDate`.

Candidate natural uniqueness: `(SourceFileId, GEM2025)`. Candidate foreign keys:
`SourceFileId` to `ctl.SourceFiles`, `SourceWorksheetId` to the matching
`ctl.SourceWorksheets` row, and `KRS2025` to the same source version in
`BbsrDistrict`. `GEM2025` and `GEM2025_RS` remain Unicode text so leading zeros
are preserved.

The source has 10,949 municipality `Data` rows, 10,949 unique AGS-equivalent
`GEM2025` values, and 10,949 unique ARS-equivalent `GEM2025_RS` values. The
candidate table should keep source text and use typed `Population2025` and
`AreaKm2_2025` only after conversion checks pass; a failed conversion or blank
source value must remain a review/null condition, never a zero default.

### `BbsrDistrict`

Candidate columns are the 76 `Kreisreferenz` fields plus `Bez_KRS`, which is
available in the municipality reference and administrative worksheet but not
as a separate `Kreisreferenz` column. District classifications repeated on
municipality rows map to this canonical district entity only after the
source-wide equality/normalization gate in the field mapping is approved.
Until then, RAW remains the authoritative copy.

Required lineage/version columns are the same as for `BbsrMunicipality`.
Candidate natural uniqueness: `(SourceFileId, KRS2025)`. Candidate primary key:
`BbsrDistrictKey`. Candidate foreign keys: `SourceFileId` and
`SourceWorksheetId` to the control lineage tables. `KRS2025` is Unicode text;
it is not an integer.

The candidate district table has 400 source `Data` rows and 400 unique district
keys. `bev25` and `fl25` are district-grain measures here, distinct from the
municipality-grain fields with the same source names. The completed source
historical evidence covered all 400 districts: population was exact, while
the area comparison used a four-decimal reporting scale. That comparison is
retained as historical evidence only and is not an accepted final-model
reconciliation rule. The supplied strict stage-01 evidence records 131 exact
area matches, 269 source-value differences, zero invalid/missing rows, and
`decimal(21,17) = PASS`; Stage 01 remains `PASS` from the retained strict
evidence, while every future typed row still requires SQL lineage checks.

### `BbsrDistrictRegionMembership`

Candidate columns:

`BbsrDistrictRegionMembershipKey` (surrogate primary key), `SourceFileId`,
`SourceWorksheetId`, `SourceIdentifier`, `SourceRowNumber`, `SourceRowSha256`,
`ReferenceYear`, nullable `ReferenceDate`, `KRS2025`, `RegionType`,
`RegionCode`, `RegionName`, proposed `RegionSourceField`, and proposed derived
`MembershipStatus`.

`RegionSourceField` preserves whether the source field was `KMR2025` or
`KGN2024`; it is audit metadata, not a renamed source field. `RegionType` is
the controlled candidate value `Metropolregion` or
`Grenzregion`; it is not a source value and exists to prevent code collisions
between the two worksheets. `RegionCode` and `RegionName` preserve the source
text. The source-field indicator remains `KMR2025` for metropolitan rows and
`KGN2024` for border rows; the latter is not renamed to `KGN2025`. The original
`KRS_NAME` is used for validation/lineage and is not copied as a second
analytical district name; the district name is obtained by the `KRS2025` foreign
key. If approval requires retaining the exact source label in the typed layer,
add an explicitly named audit column rather than silently overwriting the
canonical district name.

`MembershipStatus` is derived, not a source replacement. It is `NO_REGION` for
the exact source pairs `KGN2024='99'` / `KGN_NAME='keine Grenzregion'` and
`KMR2025='999'` / `KMR_NAME='keine Metropolregion'`; it is `MEMBER` for other
validated codes and `REVIEW_UNKNOWN` for a future blank or unrecognized value.
All 448 metropolitan and 408 border source rows remain represented or
traceable. Reports must use `MEMBER` when counting actual memberships.

Candidate foreign key: `(SourceFileId, KRS2025)` to `BbsrDistrict`.
Candidate uniqueness, pending full profiling: `(SourceFileId, SourceWorksheetId,
KRS2025, RegionCode, RegionName)`. Keep `SourceRowNumber` as the immutable
source-coordinate fallback so repeated source memberships are not deleted or
collapsed by an unapproved deduplication rule.

Verified source shape: 448 `Metropolregionen` source rows and 408
`Grenzregionen` source rows, with 400 distinct districts in each worksheet.
The source has 152 metropolitan `NO_REGION` rows and 313 border `NO_REGION`
rows; the remaining 296 and 95 rows are genuine membership rows. Across both
worksheets this is 856 source rows, 391 genuine memberships, and 465
`NO_REGION` rows. Multiple memberships exist, so neither regional worksheet may
be joined as a one-to-one dimension.

## Proposed types and nullability policy

These are candidate types for a typed promotion; the current RAW columns remain
`nvarchar(max)` and are not changed. Candidate widths are not proven final
field-specific widths: exact MaxLength evidence and explicit user approval are
required before any SQL type or length is selected. No automatic promotion to
`nvarchar(2000)` is implied.

| Source family | Candidate type | Candidate nullability | Rule |
|---|---|---|---|
| AGS/ARS/KRS identifier fields | candidate `nvarchar(50)` | Nullable in the first design; `NOT NULL` only for validated `Data` keys | Preserve exact text and leading zeros; do not cast to numeric; final width is not approved |
| Names and labels | candidate `nvarchar(512)` | Nullable | Preserve Unicode and source spelling; no trimming unless a documented comparison-only normalization is used; final width is not approved |
| Long classification descriptions | candidate `nvarchar(2000)` | Nullable | Use only where observed maximum length requires it; profile before narrowing; final width is not approved |
| Population (`bev25`) | `bigint` | Nullable | Parse exact integer text; no default zero; keep source text in RAW |
| Area (`fl25`) | `decimal(21,17)` (minimum candidate; `decimal(38,17)` is a wider option) | Nullable | Preserve exact parsed source value in km²; observed source reaches 4 integer digits and 17 decimal places; a 4-decimal value is derived only for reconciliation/reporting |
| `PLZ_multi`, `BWK_multi`, `GZ22025`, and other categorical yes/no fields | `nvarchar(2000)` | Nullable | Preserve source codes as text; do not assume a Boolean domain without documented field-specific semantic justification; domain review remains `PENDING_REVIEW` |
| Reference year | `smallint` | Nullable until source-version rule is approved | Candidate value 2025 only from approved source version metadata |
| Reference date | `date` | Nullable | Remains NULL for tabular rows in this source |

## Keys, indexes, and join safety

Recommended candidate constraints and indexes:

- Primary keys: one surrogate key per candidate table.
- Unique constraints: `(SourceFileId, GEM2025)` on municipalities and
  `(SourceFileId, KRS2025)` on districts.
- No unique or primary-key constraint is proposed for `BLD2025`, `DUG2025`,
  `GR22025`, `GZ22025`, or any other geographic/classification code.
- Membership uniqueness: the candidate composite key above, subject to a
  profiling query that distinguishes repeated source rows from true duplicate
  memberships.
- Foreign keys: every typed row retains `SourceFileId` and
  `SourceWorksheetId`; municipality `KRS2025` and membership `KRS2025` point to
  the same source-version district.
- Index `BbsrMunicipality(SourceFileId, KRS2025)` for parent-child joins and
  `BbsrMunicipality(SourceFileId, GEM2025_RS)` for ARS lookup.
- Index `BbsrDistrictRegionMembership(SourceFileId, RegionType, RegionCode,
  KRS2025)` for regional filtering without scanning municipality facts.
- Do not index every classification code automatically. Add a targeted index
  only when a reviewed query workload justifies it.

To prevent double counting, aggregate municipality measures before joining to a
district, aggregate membership counts from the bridge independently, and never
join a district fact directly to the membership table and then sum the district
fact. A district can have multiple regional memberships and a municipality can
be the child of exactly one district in this source version; those cardinalities
must be explicit in every analytical query. `NO_REGION` rows are retained for
lineage but excluded from actual membership counts.

## Alternative with fewer tables

Two tables are technically possible by embedding region membership columns in
`BbsrDistrict` or by retaining a repeated, wide municipality row. Both options
are rejected for this proposal: embedding memberships cannot represent multiple
memberships without repeating district rows, and repeating district attributes
in municipality rows creates avoidable storage and double-counting risk. A
single wide table would also mix municipality, district, and relationship grain.
Three tables are therefore the smallest practical design that preserves grain,
multiple memberships, source versioning, and lossless RAW traceability.

## Validation gate before implementation

The following are required before any typed promotion is approved:

- retain the verified field-specific comparison rules for `AAB_NAME`,
  `N2D_NAME`, and `AAV_NAME`; do not apply them to keys or other names;
- execute SQL decimal conversion and numeric round-trip checks for every
  relevant `fl25` Data row; the current source profile supports
  `decimal(21,17)` but does not approve it for implementation;
- preserve the completed stage-02 profile and distinct-value export; review and
  approve domain semantics for all 250 fields, including the corrected
  `BWK_multi`, `PLZ_multi`, and `GZ22025` mappings;
- validate district-row uniqueness and source-wide consistency of district
  attributes carried in `Gemeindereferenz`;
- validate regional membership duplicate semantics and the candidate unique key;
- verify that every typed row can be traced to exactly one RAW source coordinate;
- run explicit cardinality and double-counting tests for municipality-to-district
  and district-to-region joins;
- validate that `99`/`999` no-region rows cannot be counted as memberships and
  that `ReferenceDate` remains NULL for all tabular Data rows;
- obtain user approval for the three-table model and its candidate types.

The exact read-only execution order and CSV evidence contract is maintained in
[`../sql/bbsr_validation/README.md`](../sql/bbsr_validation/README.md). Stage 01
is recorded as `PASS`, Stage 02 technical safety is `PASS` with domain
semantics `PENDING_REVIEW`, and Stages 03 and 04 are `PASS (SSMS runtime
verified)`. Stages 05 and 06 are now `PASS (SSMS runtime verified)` against the
committed tables.

The final implementation status is recorded below; `raw.BbsrRows` remains the
immutable source of truth, while the three typed tables are the approved
analytical projection for this exact source snapshot.

## Final implementation closeout — 2026-11-27 UTC

The target-gated migration
[`../sql/migrations/20261127_01_create_bbsr_typed_model.sql`](../sql/migrations/20261127_01_create_bbsr_typed_model.sql)
committed `dbo.BbsrMunicipality` (10,949 rows), `dbo.BbsrDistrict` (400 rows),
and `dbo.BbsrDistrictRegionMembership` (856 rows) in one transaction. The
deployment is bound to `SourceFileId=5`, the exact approved BBSR filename, and
SHA-256 `083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525`.

The tables use source-coordinate primary keys, source-version natural keys,
composite source file/worksheet foreign keys, and a municipality-to-district
foreign key. All source text is preserved with `Latin1_General_100_BIN2`; no
source identifier is converted to an integer. `fl25` remains text beside the
exactly checked `decimal(21,17)` sidecar, and `bev25` remains text beside its
`bigint` sidecar. `Bez_KRS` is stored once at district grain with the selected
`Gemeindereferenz.col_bz` coordinate retained as provenance.

Runtime evidence is retained in
[`../reports/bbsr-stage05-runtime.txt`](../reports/bbsr-stage05-runtime.txt)
and [`../reports/bbsr-stage06-runtime.txt`](../reports/bbsr-stage06-runtime.txt):
both final gates report `FailureCount=0 PASS`; Stage 06 reports 157 exact text
fields with zero mismatches, zero numeric failures, 131 exact/269 genuine
district area outcomes, and a passing grain-safe aggregation check.

## Hardened post-deployment acceptance validation — 2026-11-27 UTC — v2026-11-27.1

The current read-only evidence is
[`../reports/bbsr-stage05-runtime-20261127-hardened.txt`](../reports/bbsr-stage05-runtime-20261127-hardened.txt)
and
[`../reports/bbsr-stage06-runtime-20261127-hardened.txt`](../reports/bbsr-stage06-runtime-20261127-hardened.txt).
These checks were executed after the migration had already committed and did
not rerun, rebuild, replace, or modify any table.

Stage 05 is `PASS`, `FailureCount=0`. Stage 06 is data-gate clean with
`FailureCount=0`, but its explicit final status is
`PASS_WITH_LINEAGE_LIMITATION` because none of the three typed tables has a
canonical RAW-coordinate FK; only the district table's separate `Bez_KRS`
provenance coordinate has a RAW FK.

The hardened Stage 06 map proves 76 municipality canonical fields, 76 district
canonical fields, four membership fields, and one `Bez_KRS` field: 157 target
text columns, 250 original worksheet-local positions, 161 mapped source
occurrences, and 89 RAW-only occurrences. Every mapped text value passed exact
NULL, byte-length, and complete binary-content comparison. Numeric sidecars
had zero failures. Independent exact aggregation returned 400 source
districts, 301 distinct eligible districts, 391 MEMBER rows, safe totals of
`67584608` population and `256888.72000000000051400` area, and naive-join
overcounts of `24934121` and `66209.28000000000019600`.

RAW/ctl immutability is inferred from the read-only validation operation, not
independently proven by before/after snapshots. The workbook itself was not
rechecked, so Excel-to-RAW fidelity is outside this acceptance run.

## Stage 07 source-fidelity evidence - 2026-11-27 UTC

The independent Stage 07 audit passed against the exact approved workbook and
`ctl.SourceFileId = 5`. Evidence is retained in
[`../reports/bbsr-stage07-excel-to-raw-integrity-audit-20261127.json`](../reports/bbsr-stage07-excel-to-raw-integrity-audit-20261127.json)
and
[`../reports/bbsr-stage07-excel-to-raw-integrity-audit-20261127.md`](../reports/bbsr-stage07-excel-to-raw-integrity-audit-20261127.md).
The workbook identity was `8768335` bytes with SHA-256
`083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525`.

The audit compared every retained row (`23,178`) and every worksheet-local
position (`1,851,872`) with exact NULL/empty-string, UTF-16 length, and
UTF-16 binary-content checks against `raw.BbsrRows`; it also checked all
`3,476,700` physical RAW storage positions so columns outside each worksheet
width were proven NULL. There were zero reader-to-RAW mismatches, zero
OOXML-to-reader logical or lexical differences, zero numeric representation
differences, zero Unicode/whitespace differences, zero presence-mask
mismatches, and zero unexplained conversions. The independent row-hash and
presence-mask reconstructions passed for all rows.

The model remains source-text-first. This Stage 07 result does not prove
historical RAW/ctl immutability and does not remove the three previously
reported missing canonical RAW-coordinate foreign keys from the typed model.

## Stage 08 - RAW coordinate foreign-key readiness audit - 2026-11-27 UTC

Stage 08 produced new read-only evidence in
[`../reports/bbsr-stage08-raw-coordinate-fk-readiness-20261127-runtime.json`](../reports/bbsr-stage08-raw-coordinate-fk-readiness-20261127-runtime.json)
and its Markdown summary. No database object or row was modified; no
migration or import was rerun.

The proposed referenced key is the existing trusted/enabled unique constraint
`UQ_raw_BbsrRows_SourceCoordinate` on
`raw.BbsrRows(SourceFileId, SourceWorksheetId, SourceRowNumber)`. The actual
types are `BIGINT, BIGINT, INT`, with all six child/parent coordinate columns
`NOT NULL`. Each typed table already has an enabled clustered primary-key index
with the exact child-column order.

Live exact-coordinate results were: municipality `10,949/10,949`, district
`400/400`, and membership `856/856`; all referenced RAW rows were
`SourceRowKind = 'Data'`. Missing, typed duplicate, RAW duplicate, invalid,
and non-Data counts were zero for every table. The three recommendations are
`READY`, subject to explicit DDL review; they are not implemented.

The current district RAW FK remains only the `Bez_KRS` provenance FK using
`BezKrsSourceWorksheetId` and `BezKrsSourceRowNumber`. It must not be treated
as coverage of the canonical district coordinate. A trusted FK addition may
scan existing rows and take schema/data locks. Existing relationships use
`NO_ACTION`; source-version deletion therefore needs typed-before-RAW ordering,
while `SourceFileId` preserves version scoping.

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
