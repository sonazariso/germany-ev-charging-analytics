# BBSR analytical model final audit

## Strict numeric preservation policy

The final model must not round, truncate, approximate, or silently change any
original BBSR numeric value. RAW source text remains authoritative; municipality
and district `fl25` values stay independent; typed conversion requires proof
of exact decimal preservation. The earlier four-decimal reconciliation is
historical evidence only, not an accepted final-model rule. Genuine source
differences remain visible as source differences.

Status: `VERIFIED — IMPLEMENTED AND RUNTIME-VALIDATED` (2026-11-27 UTC)

This is an independent final audit of:

- [`bbsr-target-model-design.md`](bbsr-target-model-design.md)
- [`bbsr-field-mapping.md`](bbsr-field-mapping.md)
- [`bbsr-source-review.md`](bbsr-source-review.md)
- [`project-roadmap.md`](project-roadmap.md)

The original audit was prepared before typed promotion. The final closeout
below records the subsequently authorized schema deployment; it did not
mutate RAW, ctl, the source workbook, or Power BI artifacts.

Current stage status: Stage 01 is `PASS` for strict numeric preservation, with
131 exact district matches and 269 source-value differences; Stage 02 technical
profiling is `PASS` for 250/250 source positions while domain semantics are
`PENDING_REVIEW`; and Stages 03 and 04 are `PASS (SSMS runtime verified)`.
Stages 05 and 06 are now executed and passing against the committed typed
model. Earlier candidate-status statements in this historical audit are
superseded by the final implementation closeout below.

## Executive result

The source coverage and source-to-RAW lineage are complete. The workbook's
actual headers match all 250 mapping positions. The three candidate analytical
tables are structurally sufficient to represent municipality facts, district
facts, and multiple regional memberships without multiplying facts.

The source findings and stage-02 through stage-06 execution results are now
recorded at the documentation/evidence level. The model is implemented and
runtime-validated; the remaining `PENDING_REVIEW` label applies only to
semantic interpretation of source domains. The historical findings are:

1. record the three district-name comparisons that require comparison-only
   normalization (`AAB_NAME`, `N2D_NAME`, `AAV_NAME`);
2. define the lossless decimal-preservation rule for `fl25`, whose Excel
   numeric text contains binary-floating-point artifacts;
3. preserve the field-specific meaning of `KGN2024` instead of implying that
   every BBSR code is a 2025 classification;
4. make the `99` and `999` code treatment explicitly text-preserving;
5. provide the exact read-only SQL validation pack for typed
   foreign-key/lineage constraints; the typed target remains unavailable for
   this review;
6. record stage 02 field safety as `PASS` while keeping all domain semantics
   pending, including the corrected `BWK_multi`, `PLZ_multi`, and `GZ22025`
   mappings.

## Audit status by area

| Audit area | Status | Result |
|---|---|---|
| 1. All source field positions accounted for | PASS | 16 + 150 + 76 + 4 + 4 = 250 mapping rows; no missing or silently discarded position. The one-column `Nutzungshinweise` metadata sheet is separately retained through RAW/control metadata. |
| 2. Source-to-target headers verified | PASS | Independent workbook XML inspection found exact row-1 header matches for all 250 positions, with zero mismatches. |
| 3. Original German names and aliases | VERIFIED / PROPOSED | Original source field names are retained. English aliases are optional and documented separately; `KGN2024` remains the source name. |
| 4. Types, NULLs, versions, dates, and RAW lineage | STAGE 02 TECHNICAL PASS / DOMAIN `PENDING_REVIEW` / TYPED PASS | Stage 02 records source-version `PASS`, 250/250 field coverage, and candidate type safety; Stages 05–06 verify promoted-row lineage, exact numeric sidecars, and zero text mismatches. |
| 5. Keys, uniqueness, FKs, and cardinality | VERIFIED / RUNTIME PASS | Source identity, natural keys, source-coordinate keys, composite FKs, and region cardinality pass in Stage 05. |
| 6. Municipality, district, and region-membership representation | PASS | The proposed grains represent all observed relationships without fact multiplication. The bridge must retain one row per regional source row, including `NO_REGION` rows, and must never be flattened into district columns. |
| 7. Special worksheets, codes, dates, and grain semantics | STAGE 03 PASS / STAGE 04 PASS / TYPED PASS | SSMS stages 03–06 validate regional codes, worksheet catalog, RAW coverage, lineage, dates, row-kind classification, exact region statuses, and safe aggregation; future-version validation remains version-gated. |
| 8. Unnecessary tables and duplicated columns | PASS | No fourth classification lookup table is required for this scope. Repeating district attributes in municipality rows or flattening memberships would be riskier than the proposed bridge. |
| 9. Sufficiency of the three-table model | IMPLEMENTED / VERIFIED | Three tables are the minimal committed analytical projection; Stage 06 proves the bridge does not double-count at safe grain. |
| 10. Unresolved transformations explicitly reported | PASS | All remaining unverified transformations are listed in this audit and are approval blockers. |

## Independent source checks

### Header and position coverage

The approved workbook at
`C:\PowerBI\EVChargingRaw\bbsr\raumgliederungen-referenzen-2025.xlsx` was
inspected directly from its XLSX XML. The observed row-1 widths were:

| Worksheet | Width | Mapping rows | Header mismatches |
|---|---:|---:|---:|
| `Administrativ` | 16 | 16 | 0 |
| `Gemeindereferenz (inkl. Kreise)` | 150 | 150 | 0 |
| `Kreisreferenz` | 76 | 76 | 0 |
| `Metropolregionen` | 4 | 4 | 0 |
| `Grenzregionen` | 4 | 4 | 0 |
| **Total** | **250** | **250** | **0** |

The important positional relationship is correct:

- `Gemeindereferenz` positions 1–75 are municipality/association fields.
- `Gemeindereferenz` positions 76–78 are `KRS2025`, `KRS_NAME`, and
  `Bez_KRS`.
- `Gemeindereferenz` positions 79–150 correspond to `Kreisreferenz` positions
  5–76.
- `Kreisreferenz` positions 1–4 are its own `KRS2025`, `KRS_NAME`, `bev25`,
  and `fl25` fields.

The 16 `Administrativ` fields were also compared to their correct duplicate
positions: `Administrativ` positions 1–13 to `Gemeindereferenz` positions 1–13,
and positions 14–16 to positions 76–78. There were zero unmatched municipality
keys and zero field differences across 10,949 rows.

### Keys, parent relationships, and quantitative grain

The source profile and independent workbook checks support:

- 10,949 municipality rows with present `GEM2025`, `GEM2025_RS`, and `KRS2025`;
- 400 district rows with present and parseable `KRS2025`, `bev25`, and `fl25`;
- 400 municipality parent-district keys found in `Kreisreferenz`;
- no within-district variation in `Bez_KRS`;
- all municipality and district population values parseable as integers;
- all municipality and district area values parseable as decimals.

The historical evidence reported exact population aggregation for all 400
districts when municipality `bev25` was summed by exact `KRS2025`. The earlier
area comparison used a four-decimal reporting scale and raw decimal text could
differ by approximately `2.1e-13` because of Excel floating-point
serialization. That comparison is historical evidence only; the final rule is
exact source-value comparison with no rounding or tolerance.

Examples of raw area text include `0.56000000000000005`,
`19.850000000000001`, and `1287.3699999999999`. Therefore the current wording
“parse exact decimal” is not sufficient for `fl25`. RAW text must remain
authoritative, and the typed conversion must document its scale, overflow
behavior, and exact equality evidence. No rounding or reconciliation tolerance
is accepted for the final model.

### District attribute equality

Across the 74 shared district fields (`KRS2025`, `KRS_NAME`, and the 72
classification fields), the source values resolve to 71 exact fields and three
comparison-only normalized fields:

| Field | Required comparison treatment | Source text treatment |
|---|---|---|
| `AAB_NAME` | Normalize the observed dash/control-character representation (`U+0096` versus the displayed en dash) for comparison | Preserve each original value exactly in RAW; do not overwrite the source spelling |
| `N2D_NAME` | Whitespace/dash normalization | Preserve exact source text |
| `AAV_NAME` | Whitespace/dash normalization | Preserve exact source text |

This normalization is valid only for equality testing. It must not become a
general text-cleaning transformation for names or labels. The mapping document
should identify these three columns and the exact comparison function before
typed promotion.

### Regional memberships and special codes

Independent checks found:

| Worksheet | Source rows | Distinct districts | Distinct full membership tuples | Duplicate tuples | Member rows | Member districts | Districts with multiple memberships | Maximum per district |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `Metropolregionen` | 448 | 400 | 448 | 0 | 296 | 248 | 46 | 3 |
| `Grenzregionen` | 408 | 400 | 408 | 0 | 95 | 87 | 8 | 2 |

These are source-row totals, not counts of genuine memberships. Across both
worksheets there are 856 source rows, 391 genuine membership rows, and 465
`NO_REGION` rows, with 400 distinct district identifiers in each worksheet.
Multiple membership relationships remain preserved.

Every region code mapped to one region name within its worksheet. The current
source therefore supports the bridge uniqueness check, but source-coordinate
lineage must remain the immutable fallback for future workbook versions.

The special values are real text/code values, not NULL markers:

- `Metropolregionen.KMR2025 = "999"` occurs in 152 membership rows.
- `Grenzregionen.KGN2024 = "99"` occurs in 313 membership rows.
- The complete observed `KGN2024` text domain is `10`, `20`, `30`, `40`, `50`,
  `60`, `70`, `80`, `90`, `99`.
- `99` also appears as a valid numeric value in several municipality fields,
  including `GVR2025`, `GZZ2025`, `GZO2025`, `bev25`, and `BWK`.

No rule may translate `99`, `999`, zero, or an empty-looking code into NULL
without a field-specific source rule. All identifiers and region codes remain
Unicode text so that leading zeros and source tokens survive.

### Stage 03 validation result (SSMS runtime verified; 2026-11-25)

Stage 03 completed successfully in SSMS. The retained evidence is the export
set `sql/test/40.csv` through `sql/test/50.csv`. The source identity is
`SourceFileId = 5` with SHA-256
`083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525`.

| Stage 03 check | Result |
|---|---|
| Source version | `PASS`; `SourceFileId = 5` |
| Regional worksheet coverage | `PASS`; `Metropolregionen` 448 rows / 400 districts; `Grenzregionen` 408 rows / 400 districts |
| Exact special-code classification | `PASS`; metropolitan `NO_REGION` 152, border `NO_REGION` 313, unknown or mismatched rows 0 |
| Genuine memberships | `PASS`; metropolitan 296 rows / 248 districts, border 95 rows / 87 districts, 391 total membership rows; all 391 independently cross-checked against the code/name domain |
| Multiple memberships | `PASS`; metropolitan 46 multi-member districts, maximum 3; border 8, maximum 2 |
| Region code/name domain | `PASS`; 25 distinct code/name combinations (15 metropolitan, 10 border), all source frequency totals reconcile to 856 rows, no conflicts |
| `KGN2024` domain | `PASS`; `10,20,30,40,50,60,70,80,90,99`; unknown values 0 |
| Uniqueness | `PASS`; duplicate source coordinates 0, duplicate membership tuples 0, code/name conflicts 0, unknown region rows 0 |
| Non-region-field `99` occurrences | 24,628 occurrences in unrelated BBSR source fields; not regional `NO_REGION` classifications or validation failures |
| Source headers and metadata | `PASS` for both worksheets; preserve original `KGN2024` and its separate 2025 metadata description |

Stage 03 status is `PASS (SSMS runtime verified)`. The exact `99`/`999`
special-code treatment remains text-preserving, and the source rows remain
individually traceable. The overall model remains `REVISE` pending validation
and user approval.

### Stage 04 validation result (SSMS runtime verified; 2026-11-27)

Stage 04 completed successfully in SSMS. Evidence is the 14-result-set export
set `sql/test/51.csv` through `sql/test/64.csv`. The execution context is
`SourceFileId = 5` with registered SHA-256
`083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525`.
The SHA result is a registry equality check; it is not a recomputation of the
workbook SHA-256.

| Stage 04 check | Result |
|---|---|
| Execution context | `PASS` |
| Registered source SHA-256 | `PASS`; registry equality check |
| Worksheet catalog | `PASS`; expected 6, actual 6, correct ordinal/name pairs 6, missing 0, unexpected 0, duplicate IDs/ordinals/names 0 |
| Worksheet catalog details | `PASS`; all six worksheet details |
| RAW coverage | `PASS`; 23,178 RAW rows, 23,154 Data rows, six worksheets, unexpected worksheet rows 0 |
| Tabular source positions | `PASS`; 250 tabular positions and 150 physical RAW positional columns |
| Source-coordinate duplicates | `PASS`; 0 |
| RAW lineage | `PASS`; 23,178 RAW rows checked and all 15 reported error indicators 0 |
| `Nutzungshinweise` row classification | `PASS`; 14 total rows: 10 `Metadata` and 4 `Blank`; all 14 have `ReferenceDate = 2025-12-31` |
| Five tabular worksheet dates | `PASS`; `ReferenceDate` remains `NULL`; no date was inferred or filled |
| Source date evidence | `PASS`; territorial `2025-12-31` / `Gebietsstand 31.12.2025` and workbook status `2026-09-11` / `Stand 11.09.2026` |
| Metadata details | `PASS` for 2 date-evidence rows; 8 unrelated descriptive metadata rows are `REVIEW`, as expected |
| `SourceRowKind` reconciliation | `PASS`; 17 grouped results reconcile exactly to 23,178 RAW rows |

The current verified classification is therefore 10 `Metadata` plus 4
`Blank` rows, not 15 metadata rows. An older source-review note reported
`Metadata=15`; that count is preserved as a historical discrepancy only. The
current classification is supported by the Stage 04 row-kind totals, the
14-row `Nutzungshinweise` coverage, and the all-14-row `ReferenceDate` checks.
Stage 04 status is `PASS (SSMS runtime verified)`.

## Problematic or conditionally mapped fields

There are no missing header mappings. The problematic items are semantic:

| Source field(s) | Problem | Required correction |
|---|---|---|
| `AAB_NAME`, `N2D_NAME`, `AAV_NAME` | Cross-sheet equality is not byte-for-byte; three fields require comparison-only normalization. | VERIFIED: exact field-level counts and comparison rules are now in the mapping matrix; preserve raw source text unchanged. |
| `fl25` | Excel numeric serialization contains more than four textual decimal places and floating-point artifacts. | Strict stage-01 evidence and Stage 06 typed round-trip both pass with `decimal(21,17)`; source differences remain visible and unrounded. |
| `KGN2024` / `KGN_NAME` | The code name says 2024 while the description states the 2025 territorial status. | VERIFIED source naming/metadata; retain `KGN2024` and keep the suffix interpretation PENDING. |
| `BWK_multi` | Earlier flag wording could incorrectly promote a multi-district code to Boolean. | Corrected by stage 02: preserve source text and leading zeros; observed values include `023`, `042`, and `259`; do not model as Boolean. |
| `PLZ_multi` / `GZ22025` | Binary-looking or yes/no descriptions do not by themselves establish Boolean semantics. | Preserve categorical source text; observed `PLZ_multi` values are `0`/`1` and `GZ22025` codes are `1`/`4`; Boolean conversion requires documented semantic justification. |
| `KMR2025` / `KGN2024` mapped to `RegionCode` | A generic alias can hide the source-specific code family. | PROPOSED: store `RegionType` and `RegionSourceField` (`KMR2025` versus `KGN2024`) alongside the preserved source text. |
| Relationship `KRS_NAME` | The candidate bridge uses the district FK and does not repeat the canonical district name. | PROPOSED: use `KRS2025` as the FK and retain occurrence text through RAW lineage; add a named source-audit value only if approved. |
| All typed rows | Stage 04 validates the RAW-side coordinates, worksheet/row hashes, and source lineage; Stages 05–06 validate typed-row lineage, composite FKs, uniqueness, and exact round-trip behavior for SourceFileId 5. | PASS: retain the runtime reports; future source versions remain independently version-gated. |

## Pre-approval disposition

1. **VERIFIED:** the three name fields are identified and mapped to explicit
   comparison-only rules; no source or RAW rewrite is allowed.
2. **PROPOSED / PENDING:** use the evidence-supported `fl25` type and execute
   SQL conversion, numeric round-trip, overflow, and reconciliation checks.
3. **VERIFIED / PENDING:** preserve `KGN2024` and its source metadata; do not
   infer the historical meaning of the suffix.
4. **VERIFIED / PROPOSED:** preserve `99`/`999` as text and classify exact
   no-region pairs as `NO_REGION`; verify the report filter live.
5. **PENDING:** require unique `(SourceFileId, GEM2025)` and
   `(SourceFileId, KRS2025)` targets before composite foreign keys.
6. **PENDING:** validate membership uniqueness by source coordinate first and
   never collapse rows solely on a descriptive membership tuple.
7. **PASS / PENDING:** the pre-implementation RAW/source gates, including
   source-version, `fl25` original-value precision, 250-position, NULL/date,
   key/cardinality, lineage, and RAW double-counting checks, are evidenced by
   Stages 01–04. Only after separate approval and creation of the proposed
   tables, run the post-implementation typed-to-RAW lineage, data-coverage,
   foreign-key, typed-cardinality, and typed double-counting checks.

## Read-only SQL limitation

This audit's earlier read-only `sqlcmd` connection attempt to
`localhost\SQLEXPRESS` / `GermanyEVCharging` failed with an
encryption/credential/provider error. No write-capable SQL command was
executed, and no schema or data modification was attempted. A subsequent SSMS
runtime execution of the RAW-only Stage 04 validator is evidenced by
`sql/test/51.csv` through `sql/test/64.csv` and is recorded above. Typed-table
lineage, foreign-key enforcement, and typed data integrity remain **PENDING**;
the connection failure is not a claimed failure of the source data.

## Corrected finding closure record

This section supersedes the earlier conditional wording in this document. It
records what is now evidenced, what is proposed, and what remains pending. No
RAW value, source workbook, SQL object, or Power BI artifact was changed.

### 1. `fl25` precision

**Finding / root cause.** The source contains Excel numeric text with binary
floating-point artifacts, so `decimal(18,4)` and the former wording “parse exact
decimal” were not supported by evidence.

**Verified evidence.** The approved workbook was profiled on its Data rows:

| Worksheet/field | Data rows | Parsed | Failed | Max integer digits | Max decimal places | Observed maximum-scale example |
|---|---:|---:|---:|---:|---:|---|
| `Administrativ.fl25` | 10,949 | 10,949 | 0 | 3 | 17 | `0.56000000000000005` |
| `Gemeindereferenz.fl25` | 10,949 | 10,949 | 0 | 3 | 17 | same values as `Administrativ` by the 16-field exact duplicate check |
| `Kreisreferenz.fl25` | 400 | 400 | 0 | 4 | 15 | `2083.5300000000002` |

The corresponding `bev25` values are all parseable integers with maximum seven
integer digits and zero conversion failures in `Administrativ`,
`Gemeindereferenz`, and `Kreisreferenz`. Historical quantization to four
decimal places changed 1,294 municipality values and 44 district values; the
largest observed deltas were `3E-14` and `2E-13`, respectively. Those figures
are historical evidence only and do not authorize quantization. RAW text is
the authoritative lexical value. The replacement SQL gate compares exact
decimal values, reports `EXACT_MATCH`, `SOURCE_VALUES_DIFFER`, or
`INVALID_OR_MISSING`, and never repairs a source difference.

**Proposed correction.** Preserve the original `fl25` field name in the typed
contract and use `decimal(21,17)` as the minimum candidate type supported by
the observed maximum of four integer digits plus 17 decimal places. A wider
`decimal(38,17)` is also safe if the implementation standardizes a common
numeric type, subject to the arithmetic scale checks in script 01. A
four-decimal value is historical comparison evidence, not a replacement for
the source value. `bev25` may remain a nullable `bigint` candidate. No final
SQL type is approved until the original-value gates, exact decimal arithmetic,
and future-version overflow checks are executed.

**Status: VERIFIED source profile / PROPOSED typed type / PENDING final
round-trip and type approval.**

### 2. Comparison-only normalization

**Finding / root cause.** Three repeated district-name fields are not byte
equal between `Gemeindereferenz (inkl. Kreise)` and `Kreisreferenz`; the
differences are source representation differences, not geographic-key
differences.

**Verified evidence.** The completed 10,949-row comparison and related code
checks produced:

| Field | Exact | Comparison-only difference | Exact source examples | Related code mismatches |
|---|---:|---:|---|---:|
| `AAB_NAME` | 8,854 | 2,095 `U+0096` vs `U+2013` dash character | `Braunschweig  Goslar` vs `Braunschweig – Goslar` | 0 |
| `N2D_NAME` | 10,694 | 255 leading/trailing whitespace only | `Tübingen` vs ` Tübingen` | 0 |
| `AAV_NAME` | 0 | 10,949 trailing-whitespace-only | `großstädtische Bezirke mit überdurchschnittlicher Arbeitslosigkeit und hohen Anteilen der Großbetriebe` vs the same value plus one trailing `U+0020` | 0 |

The exact counts are retained in `sql/test/19.csv`; representative source
pairs and their comparison results are retained in `sql/test/20.csv`.

**Proposed correction.** For comparison only, apply Unicode NFC, replace the
observed `U+0096` with `U+2013`, collapse Unicode whitespace runs to one space,
and trim only at the comparison boundary. This function is intentionally
non-reversible. It must never overwrite a source value, alter a geographic key,
or be applied to other names without field-specific evidence. Keep both source
occurrences and their RAW coordinates; choose the `Kreisreferenz` value as the
canonical district-grain value only after the comparison gate passes.

**Status: VERIFIED comparison result / PROPOSED comparison function / RAW
preservation VERIFIED.**

### 3. `KGN2024` semantics

**Finding / root cause.** The source field name contains `2024`, while the
workbook is the 2025 reference workbook and its metadata describes the border
classification as 2025.

**Verified evidence.** The original workbook header is `KGN2024`; its row-2
description is `Grenzregionen - Nachbarländer (2025) Kennziffer`, paired with
`KGN_NAME`. `Nutzungshinweise` states the territorial status is `31.12.2025`
and the workbook status is `11.09.2026`. Observed values include `10`, `20`,
`50`, `60`, `70`, `90`, and `99`; the source contains both border-region labels
and the explicit no-region label. There is no independent workbook statement
that changes the source field name or explains whether `2024` is the
classification vintage.

**Proposed correction.** Retain `KGN2024` exactly in RAW and in the source
mapping. If a unified bridge alias `RegionCode` is exposed, retain
`RegionType='Grenzregion'` and a source-field indicator `KGN2024`; do not
rename it to `KGN2025`. Preserve the workbook version/reference metadata.

**Status: VERIFIED source naming and metadata / PENDING interpretation of the
`2024` suffix.**

### 4. Special region codes

**Finding / root cause.** `99` and `999` are source classifications, not
generic missing-value sentinels.

**Verified evidence.** The source has no NULL or blank code/name among the
observed regional Data rows. `Grenzregionen` contains 408 rows: 313 rows with
`KGN2024='99'` and `KGN_NAME='keine Grenzregion'`, plus 95 actual border-region
membership rows covering 87 districts. `Metropolregionen` contains 448 rows:
152 rows with `KMR2025='999'` and `KMR_NAME='keine Metropolregion'`, plus 296
actual membership rows covering 248 districts. The remaining actual membership
rows include multiple memberships for 8 border-region districts and 46
metropolitan-region districts. Duplicate full membership tuples are zero.
The original regional rows and values are retained in RAW; the observed counts
are also represented in `sql/test/21.csv`.

**Proposed correction.** Retain every source row and source code as Unicode
text. The proposed bridge carries a derived `MembershipStatus`:
`NO_REGION` only for the exact worksheet-specific pairs (`99`,
`keine Grenzregion`) and (`999`, `keine Metropolregion`), `MEMBER` for other
validated region codes, and `REVIEW_UNKNOWN` for future blank/unrecognized
values. Reporting must filter `MEMBER` rows for region-membership counts and
must aggregate district/municipality facts before joining the bridge. A code
of `99` in another BBSR field is not automatically a no-region value.

**Status: VERIFIED source classification / PROPOSED reporting guard / PENDING
live report/cardinality validation.**

### 5. Live lineage, cardinality, and mapping validation

The read-only attempt against `localhost\\SQLEXPRESS`, database
`GermanyEVCharging`, failed before a query could execute with the local ODBC
encryption/credential/provider error. Therefore no live typed-model result is
claimed. The existing RAW import/reconciliation evidence remains valid and is
not a substitute for typed-promotion validation.

The former inline batch is retired from the execution instructions. It used a
single-row source lookup and combined RAW and typed checks, so it could both
silently select an identity and make validation depend on tables that were not
approved for creation. The executable hand-off is only the six-script pack in
[`../sql/bbsr_validation/README.md`](../sql/bbsr_validation/README.md): scripts
01–04 are pre-implementation RAW/source gates, while scripts 05–06 are
post-implementation typed gates. Every script has an exact-one source identity
fail-fast and every result must be recorded as `PASS` or `FAIL`, not inferred
from row counts.

### Validation pack correction disposition

The first pre-implementation script now profiles the original `fl25` text,
not only the value after conversion. It reports the original fractional-digit
count, non-zero digits beyond scale 17, significant integer digits beyond the
four places available in `decimal(21,17)`, and the resulting decimal arithmetic
types/scales. It has an independent worksheet-coverage gate for exactly three
`fl25` groups and 22,298 source rows: `Administrativ` 10,949,
`Gemeindereferenz (inkl. Kreise)` 10,949, and `Kreisreferenz` 400. The
expected-set detail is left joined so a missing worksheet remains a visible
`FAIL`, and unexpected or duplicate source scope is reported explicitly. Its
district result keeps all 400 rows and classifies exact matches, genuine source
differences, and invalid/missing values separately; a converted-decimal
round-trip alone cannot produce a lossless `PASS`.

The pack also separates RAW lexical evidence from proposed typed numerical
preservation. `RawText` null/blank measures describe the retained RAW lexical
evidence, while exact-preservation failure counts describe only numerical
behavior of the proposed decimal value. No typed table is approved merely
because the source-value evidence passes.

The RAW membership assessment was corrected independently of the worksheet
gate. District population and area facts are profiled at the district base
grain, region references without a district are identified, membership totals
are calculated with an `EXISTS` semi-join, and naive totals are calculated from
raw membership rows. The result reports distinct covered districts, row
multiplication, and population/area overcounting, with row-level evidence for
orphan references and multiply referenced districts. A comparison of two
equivalent joins is not used as a `PASS`; valid multiple memberships remain
valid and are measured.

### Recorded validation stage 02 result

Stage 02 execution was `SUCCESS`. The evidence is retained in
`sql/test/33.csv` (250 field profiles), `sql/test/34.csv` (source version), and
`sql/test/35.csv` (156,461 complete distinct-value domain rows).

| Stage 02 check | Result |
|---|---|
| Source version | `PASS`; `SourceFileId = 5` |
| Field coverage | `PASS`; 250/250 positions |
| Candidate type safety | `PASS`; 250/250 profiles |
| Total source field occurrences | 1,851,358 |
| NULL / non-NULL occurrences | 21,862 / 1,829,496 |
| Explicit blank values | 0 |
| Reported numeric conversion failures | 0 |
| Domain semantics | `PENDING_REVIEW`; all 250 profiles |

The Stage 02 candidate type-safety result is a technical profiling result, not
proof that a shortened field-specific `nvarchar` width is safe. Final lengths
and SQL types remain subject to exact field-level MaxLength evidence and explicit
user approval; no blanket `nvarchar(2000)` promotion is implied.

The source-domain correction is explicit. `BWK_multi` has 18 non-NULL values
and 10,931 NULL values in each municipality worksheet, with observed values
including `023`, `042`, and `259`; it remains original text with leading zeros
and is not Boolean. `PLZ_multi` retains categorical values `0` and `1`.
`GZ22025` retains categorical codes `1` and `4`. No categorical code may be
converted to Boolean without documented semantic justification. Numeric source
values remain exact, with no rounding, truncation, or tolerance rules.

### Recorded strict stage-01 evidence

The supplied stage-01 evidence (`sql/test/30.csv`, `31.csv`, `32.csv`, plus the
SSMS source/worksheet screenshot) records `SourceFileId = 5`, all three
worksheet groups `PASS`, 22,298 area source rows, zero NULL/blank values, zero
numeric conversion failures, zero precision-loss failures, and
`decimal(21,17) = PASS`. The exact district output covers 400 rows: 131
`EXACT_MATCH`, 269 `SOURCE_VALUES_DIFFER`, zero `INVALID_OR_MISSING`, with
maximum absolute difference `0.00000000000020600`.

The RAW regional output records 856 source rows, 391 genuine membership rows,
465 explicit `NO_REGION` rows, 301 covered districts, 90 extra naive-join rows,
population overcount `24934121`, and exact area overcount
`66209.28000000000019600`. Record these as numeric preservation `PASS`,
district comparison `131 MATCH / 269 SOURCE DIFFERENCES`, and RAW regional
cardinality `PASS`. This evidence does not authorize rounding, tolerance,
source-value repair, or typed-table promotion.

Stage 01 remains `PASS`, Stage 02 technical safety remains `PASS` with domain
semantics `PENDING_REVIEW`, and Stages 03–06 are `PASS (SSMS runtime
verified)`. The typed-to-RAW lineage, materialized coverage, foreign-key, and
typed double-counting results are retained in the Stage 05/06 runtime reports.

## Final implementation closeout

**VERIFIED — IMPLEMENTED AND RUNTIME-VALIDATED.**

The committed model is the three-table projection implemented by
[`../sql/migrations/20261127_01_create_bbsr_typed_model.sql`](../sql/migrations/20261127_01_create_bbsr_typed_model.sql):
10,949 municipalities, 400 districts, and 856 regional rows. It is bound to
the approved `SourceFileId=5` workbook and exact SHA-256
`083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525`.

Stage 05 and Stage 06 both report `FailureCount=0 PASS`. Stage 06 proves zero
lineage/text/numeric round-trip failures across 157 reviewed fields, 131 exact
and 269 genuine district-area differences, and no safe-grain aggregation
double counting. The earlier `REVISE` recommendation is historical evidence
of the pre-deployment state, not the current implementation status.

## Hardened post-deployment acceptance validation — 2026-11-27 UTC — v2026-11-27.1

The original Stage 05/06 runtime reports remain preserved. The superseding
read-only evidence is
[`../reports/bbsr-stage05-runtime-20261127-hardened.txt`](../reports/bbsr-stage05-runtime-20261127-hardened.txt)
and
[`../reports/bbsr-stage06-runtime-20261127-hardened.txt`](../reports/bbsr-stage06-runtime-20261127-hardened.txt).
The migration committed before these separate runtime checks; this closeout
does not rewrite that historical execution order.

Stage 05: `PASS`, final `FailureCount=0`. Stage 06: final
`FailureCount=0`, status `PASS_WITH_LINEAGE_LIMITATION`. Exact text proof
covered 157/157 materialized fields with NULL equivalence, DATALENGTH equality,
and complete VARBINARY(MAX) equality, including `Bez_KRS`; mismatch rows were
zero. The mapping proof covered all 250 original positions and distinguished
161 mapped source occurrences from 89 RAW-only occurrences.

The independent exact-decimal aggregation proof returned original RAW totals
for 400 districts of population `83467117` and area
`357675.51000000000046700`; distinct eligible totals for 301 districts of
population `67584608` and area `256888.72000000000051400`; identical safe
`EXISTS` totals; and naive totals from 391 membership rows of population
`92518729` and area `323098.00000000000071000`. The exact naive overcounts were
`24934121` and `66209.28000000000019600` with no tolerance or rounding.

The remaining limitation is structural: the three typed tables do not have a
canonical RAW-coordinate FK. The district's existing RAW FK points to the
separate `Bez_KRS` source coordinate. Live joins proved the typed lineage and
all `Bez_KRS` fields, but RAW/ctl unchanged is inferred solely from the
read-only task and Excel-to-RAW fidelity was not independently rechecked.

## Stage 07 independent Excel-to-RAW audit - 2026-11-27 UTC

Stage 07 is `PASS`. The new evidence is
[`../reports/bbsr-stage07-excel-to-raw-integrity-audit-20261127.json`](../reports/bbsr-stage07-excel-to-raw-integrity-audit-20261127.json)
and
[`../reports/bbsr-stage07-excel-to-raw-integrity-audit-20261127.md`](../reports/bbsr-stage07-excel-to-raw-integrity-audit-20261127.md).
It independently inspected the original OOXML and compared it with the
existing reader output and `GermanyEVCharging` RAW state. The exact source was
`C:\PowerBI\EVChargingRaw\bbsr\raumgliederungen-referenzen-2025.xlsx`,
`8768335` bytes, SHA-256
`083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525`,
registered as `SourceFileId = 5`.

All six worksheets, `23,178` retained rows, `1,851,872` source positions, and
`3,476,700` RAW storage positions were compared. Exact reader-to-RAW
UTF-16/NULL/empty-string comparisons had zero mismatches. The independent
OOXML cross-check had zero logical or lexical differences; all `719,223`
stored numeric lexemes were preserved exactly, with no numeric, Unicode,
whitespace, blank, or unexplained/lossy conversion differences. Independent
row hashes and presence masks matched the corresponding RAW values for all
`23,178` rows. Source date/metadata checks passed for
`Gebietsstand 31.12.2025` and the separate `Stand 11.09.2026` text.

As with the prior read-only validations, this proves only the source and
database values observed during this run; it does not prove historical
RAW/ctl immutability. The three previously reported missing canonical
RAW-coordinate foreign keys remain a separate unresolved limitation.

## Stage 08 - RAW coordinate foreign-key readiness audit - 2026-11-27 UTC

The runtime evidence is
[`../reports/bbsr-stage08-raw-coordinate-fk-readiness-20261127-runtime.json`](../reports/bbsr-stage08-raw-coordinate-fk-readiness-20261127-runtime.json)
with the companion Markdown report. This was a SELECT-only metadata and
coordinate audit against `GermanyEVCharging`; it performed no DDL, DML,
migration, or import.

The actual RAW referenced key is the unique, enabled, trusted
`UQ_raw_BbsrRows_SourceCoordinate` on
`(SourceFileId, SourceWorksheetId, SourceRowNumber)`. SQL Server metadata
confirmed compatible `BIGINT/BIGINT/INT` types, non-nullability, the RAW
unique index, and matching typed clustered source-coordinate primary keys.

All 10,949 municipality, 400 district, and 856 membership coordinates matched
RAW exactly. Missing coordinates, duplicate coordinates, invalid coordinates,
and referenced RAW rows whose `SourceRowKind` was not `Data` were all zero.
Each proposed FK is therefore recommended `READY`; the implementation field
remains `NOT_IMPLEMENTED`, and the overall state is
`READY_FOR_CONSTRAINT_REVIEW`, not `PASS`.

The existing `FK_BbsrDistrict_BezKrsRawCoordinate` was separately inspected
and verified as the `Bez_KRS` provenance relationship, not canonical district
lineage. The database uses read-committed locking with snapshot options off;
future trusted FK creation needs a maintenance/locking plan and must preserve
RAW-first loading and typed-before-RAW deletion ordering.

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
