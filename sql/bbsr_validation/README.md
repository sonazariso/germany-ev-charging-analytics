# BBSR final SSMS validation pack

Stage 01 remains `PASS` from its retained strict evidence. Stage 02
(`02_all_field_type_domain_length.sql`) execution: `SUCCESS`; its technical
safety is `PASS` and domain semantics remain `PENDING_REVIEW`. Stage 03 is
`PASS (SSMS runtime verified)`. Stage 04 is now `PASS (SSMS runtime verified)`
from the retained SSMS evidence `../test/51.csv` through `../test/64.csv`.
Stage 02 evidence is retained in
`../test/33.csv`, `../test/34.csv`, and `../test/35.csv`; Stage 03 evidence is
retained in `../test/40.csv` through `../test/50.csv`. The typed
post-implementation pack is now executed and retained in
`../reports/bbsr-stage05-runtime.txt` and
`../reports/bbsr-stage06-runtime.txt`.

Status summary: Stage 01 is `PASS` for strict numeric preservation, with 131
exact district matches and 269 source-value differences; Stage 02 technical
profiling is `PASS` for 250/250 positions while domain semantics are
`PENDING_REVIEW`; and Stages 03 and 04 are `PASS (SSMS runtime verified)`.
Stages 05 and 06 are `PASS (SSMS runtime verified)` against the committed
typed model. The model is implemented for this source snapshot; historical
candidate-status statements below are superseded by the final implementation
closeout at the end of this document.

All scripts are read-only. They use database selection, variable declarations,
CTEs, metadata reads, and result-producing queries only. They do not change
RAW, source workbooks, ETL, typed tables, or Power BI artifacts.

## Strict `fl25` policy

Script 01 is the lossless RAW gate. It preserves the original source text and
does not round, truncate, approximate, or silently replace any numeric value.
It keeps municipality and district `fl25` values as independent source facts;
typed conversion is acceptable only when lexical precision, conversion,
overflow, arithmetic scale, and exact decimal equality checks prove that
`decimal(21,17)` loses nothing. A genuine district source-value difference is
reported as `SOURCE_VALUES_DIFFER`, not repaired and not treated as a SQL
execution error.

The earlier four-decimal comparison is historical evidence only. It is not an
accepted reconciliation rule for the final model, and no tolerance-based
comparison is permitted.

Candidate widths mentioned by the pre-implementation profile are not proven
final field-specific SQL widths. Exact MaxLength evidence and explicit user
approval are required before selecting a shortened `nvarchar` length; the
profile does not authorize blanket `nvarchar(2000)` promotion.

## Source identity and execution phases

The approved BBSR source is selected only by this SHA-256:

`083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525`

Each script must find exactly one matching `ctl.SourceFiles` row. A zero or
duplicate match emits a `FAIL` result and stops before later validation. There
is no `MIN(SourceFileId)` fallback and no mixing of source versions.

- **PRE — scripts 01–04:** RAW-only source identity, original-value numeric
  preservation, field/type/domain profiling, source keys, worksheet shape,
  lineage, special-code semantics, and RAW aggregation safety.
- **POST — scripts 05–06:** typed-table lineage, coverage, foreign keys,
  cardinality, and typed aggregation. Run these only after separately
  approving and creating the proposed typed tables.

## Recorded validation stage 02 result

The corrected script 02 completed successfully and produced the complete
profile and domain result sets. The source version resolved to exactly one
matching row, `SourceFileId = 5`.

| Stage 02 result | Status/value |
|---|---|
| Execution | `SUCCESS` |
| Source version | `PASS`; `SourceFileId = 5` |
| Field coverage | `PASS`; 250/250 positions |
| Candidate type safety | `PASS`; 250/250 profiles |
| Total source field occurrences | 1,851,358 |
| NULL / non-NULL occurrences | 21,862 / 1,829,496 |
| Explicit blank values | 0 |
| Reported numeric conversion failures | 0 |
| Distinct-value domain export | 156,461 rows; complete export retained |
| Domain semantics | `PENDING_REVIEW`; all 250 profiles |

The domain correction is binding for downstream design. `BWK_multi` must remain
text, not Boolean: each municipality worksheet has 18 non-NULL values and
10,931 NULL values, including observed values `023`, `042`, and `259`. Preserve
the original text and leading zeros. `PLZ_multi` has observed values `0` and
`1`; `GZ22025` has observed codes `1` and `4`. Do not convert categorical
codes to Boolean without documented semantic justification. All source numeric
values remain exact; rounding, truncation, and tolerance rules are prohibited.

## Script 01 contract

`01_fl25_precision_lossless.sql` validates:

- six expected worksheet catalog entries and five Data worksheets;
- exact `fl25` Data counts of 10,949 for `Administrativ`, 10,949 for
  `Gemeindereferenz (inkl. Kreise)`, and 400 for `Kreisreferenz`;
- exact `fl25` total of 22,298 source rows;
- missing/unexpected worksheets, wrong widths, duplicate coordinates, and
  invalid control/work-item/checkpoint lineage;
- NULL/blank RAW values, lexical numeric syntax, decimal(38,17) conversion,
  decimal(21,17) overflow, original integer/fractional precision, non-zero
  digits beyond scale 17, and exact decimal equality;
- result precision and scale for SUM, subtraction, population overcount, and
  area overcount expressions, using checked `decimal(30,17)` intermediates so
  SQL Server cannot silently reduce the required scale 17;
- all 400 district rows classified as `EXACT_MATCH`,
  `SOURCE_VALUES_DIFFER`, or `INVALID_OR_MISSING`, with exact differences and
  maximum absolute difference;
- raw `Metropolregionen` and `Grenzregionen` rows, explicit `NO_REGION`
  classifications for `999` and `99`, orphan references, valid multiple
  memberships, naive join multiplication, and safe totals from an independent
  `EXISTS` semi-join.

Every result set has a `CheckId` and an explicit `Status` or classification.
Export every result set to CSV, especially the numeric failure detail and the
complete district reconciliation detail.

## Recorded strict stage-01 evidence

The supplied stage-01 evidence (`sql/test/30.csv`, `31.csv`, `32.csv`, plus the
SSMS source/worksheet screenshot) records `SourceFileId = 5`, three of three
worksheet groups `PASS`, 22,298 area source rows, zero NULL/blank values, zero
numeric conversion failures, zero precision-loss failures, and
`decimal(21,17) = PASS`.

The exact district result is 400 rows checked: 131 `EXACT_MATCH`, 269
`SOURCE_VALUES_DIFFER`, zero `INVALID_OR_MISSING`, and maximum absolute
difference `0.00000000000020600`. The regional result is 856 source rows, 391
genuine membership rows, 465 `NO_REGION` rows, 301 covered districts,
90 extra naive-join rows, population overcount `24934121`, and exact area
overcount `66209.28000000000019600`. These are recorded separately as numeric
preservation `PASS`, district comparison `131 MATCH / 269 SOURCE DIFFERENCES`,
and RAW regional cardinality `PASS`; source differences are not conversion
failures and are not repaired.

## Stage 03 contract and verified source correction

Stage 03 (`03_kgn2024_special_codes.sql`) completed successfully in SSMS.
The runtime evidence is `sql/test/40.csv` through `sql/test/50.csv`, for
`SourceFileId = 5` and SHA-256
`083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525`. The
verified result is:

| Worksheet | Total rows | `NO_REGION` rows | `MEMBER` rows | Distinct member districts | Districts with multiple memberships | Maximum memberships per district | Distinct district codes |
|---|---:|---:|---:|---:|---:|---:|---:|
| `Metropolregionen` | 448 | 152 | 296 | 248 | 46 | 3 | 400 |
| `Grenzregionen` | 408 | 313 | 95 | 87 | 8 | 2 | 400 |

All 391 genuine membership rows were independently cross-checked against the
code/name domain. There are 25 distinct region code/name combinations (15
metropolitan, 10 border), all source frequency totals reconcile exactly to
856 rows, and there are no code/name conflicts. The observed `KGN2024` domain
is `10,20,30,40,50,60,70,80,90,99`; unknown values are 0. Duplicate source
coordinates, duplicate membership tuples, code/name conflicts, and unknown
region rows are all 0. The 24,628 occurrences of `99` in unrelated BBSR
source fields are not regional `NO_REGION` classifications or validation
failures. Both worksheet headers and metadata passed; preserve the original
`KGN2024` field name and the separate 2025 metadata description.

The previous metropolitan expectation of 250 member districts was incorrect.
The corrected aggregation first groups the unaggregated source membership rows
by worksheet and exact source-text `KRS2025`, then counts groups whose member
count is greater than one. The source rows remain individually exportable and
are not collapsed for preservation or lineage.

The complete observed `KGN2024` text domain is `10`, `20`, `30`, `40`, `50`,
`60`, `70`, `80`, `90`, `99`. The script keeps `KGN2024` as source text and
does not rename it to `KGN2025`. It classifies only the exact pairs
`99` / `keine Grenzregion` and `999` / `keine Metropolregion` as `NO_REGION`;
unknown or mismatched pairs are review failures. Header and row-2 metadata
are validated as separate gates, including the 2025 metadata description.
Binary text keys are used for exact comparisons and duplicate checks so
SQL Server trailing-space comparison behavior cannot hide source mismatches.

The Stage 03 SQL is RAW-only and read-only: it contains no DDL, DML,
rounding, numeric coercion of geographic codes, source-value replacement,
database execution evidence, RAW/Excel changes, or Power BI changes. That
paragraph describes the pre-implementation Stage 03 handoff; the current
overall BBSR model status is `VERIFIED — IMPLEMENTED AND RUNTIME-VALIDATED`.

## Stage 03 Msg 156 correction

The Stage 03 `REGION_SOURCE_UNIQUENESS` query had SQL Server Msg 156 syntax
errors because `RowCount` is a SQL Server keyword and was used as an unquoted
CTE alias and in aggregate references. The duplicate-coordinate count now
uses `DuplicateCoordinateOccurrences`, and the duplicate-membership count now
uses `DuplicateMembershipOccurrences`; the two `SUM()` expressions reference
those descriptive aliases. All remaining `RowCount` identifiers in the script
were reviewed, and none remain. Stage 03 is `PASS (SSMS runtime verified)`;
the runtime exports are `../test/40.csv` through `../test/50.csv`.

## Stage 04 source lineage and reference-date validation

`04_source_lineage_reference_dates.sql` completed successfully in SSMS. The
retained evidence is the 14-result-set export set `../test/51.csv` through
`../test/64.csv`, for `SourceFileId = 5` and registered SHA-256
`083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525`.
The SHA result is a registry equality check, not a recomputation of the
workbook SHA-256. The changes and checks are read-only and are limited to the
Stage 04 validator:

- Replaced the standalone `RowCount` aliases with descriptive names,
  including `DuplicateCoordinateOccurrences` and `WorksheetRowCount`.
- Kept the two source dates separate. The territorial `ReferenceDate` is
  checked as the exact date `2025-12-31`; the workbook status date is checked
  separately as `2026-09-11` from the actual `Nutzungshinweise` metadata text
  `Stand 11.09.2026`.
- Scans all `Nutzungshinweise` Metadata rows and reports their source row
  numbers, text, widths, hashes, and evidence class. It does not hardcode a
  metadata row location, and it does not fill NULL `ReferenceDate` values on
  tabular Data rows. The territorial evidence is the source text containing
  `Gebietsstand 31.12.2025`.
- Added worksheet-catalog checks for exactly six expected worksheets, no
  unexpected worksheets, documented workbook order, `SourceWorksheetId`,
  `WorksheetName`, `WorksheetOrdinal`, and selected `SourceFileId`.
- Corrected the worksheet-catalog aggregation scope. `SOURCE_WORKSHEET_CATALOG`
  is now a one-row workbook-wide summary that checks the six-row count, all
  expected names, ordinal/name pairs, missing/unexpected records, and duplicate
  IDs, ordinals, and names. `SOURCE_WORKSHEET_CATALOG_DETAIL` is a separate
  six-row per-worksheet result whose status compares only that worksheet's own
  expected identity; it no longer compares a grouped worksheet row with the
  workbook-wide total of six.
- Added exact coverage gates for 23,178 RAW rows and 23,154 Data rows, the
  five tabular widths totaling 250 positions, documented per-worksheet row
  counts, and row-kind totals.
- Added explicit NULL and invalid checks for `SourceColumnCount`,
  `SourceColumnPresenceMask`, mask lengths, source widths, and row-hash
  lengths. A NULL or invalid mask/width cannot pass by becoming NULL in a
  comparison.
- Extended the lineage gate for the source file ID/hash, source worksheet ID,
  worksheet name/order, source row number/identifier, non-NULL 32-byte row
  SHA-256 values, and presence masks. The script states that it compares the
  registered SHA-256 and does not recompute the workbook hash.
- Revised the final `WorksheetName` / `SourceRowKind` classification so a
  tabular Metadata row with the documented NULL `ReferenceDate` is `PASS`, an
  unsupported structural row is `REVIEW`, and a date violating its
  worksheet-specific rule is `FAIL`.
- Existing source profiling evidence in
  `../../reports/bbsr-import-dry-run.json` and
  `../../reports/bbsr-import-production-postmigration-20261124.json` records
  `Nutzungshinweise` as 14 retained RAW rows with exactly 10 `Metadata` and 4
  `Blank` rows. The same evidence records its worksheet `ReferenceDate` as
  `2025-12-31`; the read-only `BBSR_TERRITORIAL_REFERENCE_DATE` query still
  verifies every retained row, while `BBSR_METADATA_DATE_EVIDENCE` exposes the
  10 metadata rows and the separate `Stand 11.09.2026` workbook-status text.
  The territorial date and workbook status date remain separate, and no source
  date is modified.
- An older narrative line in `../../docs/bbsr-source-review.md` reports
  `Metadata=15`. This is retained as a historical discrepancy and is corrected
  by the current Stage 04 evidence: 14 rows total, 10 `Metadata`, and 4
  `Blank`. The current classification is supported by the `SourceRowKind`
  totals, all-14-row `ReferenceDate` checks, and the separate date-evidence
  result. The eight unrelated metadata rows are expected descriptive
  `REVIEW` rows, not failures.

The retained SSMS result sets record the following Stage 04 results:

| Stage 04 check | Result |
|---|---|
| Execution context | `PASS`; `SourceFileId = 5` |
| Registered source SHA-256 | `PASS`; registry equality check only |
| Worksheet catalog | `PASS`; expected 6, actual 6, correct ordinal/name pairs 6, missing 0, unexpected 0, duplicate IDs/ordinals/names 0 |
| Worksheet catalog details | `PASS`; all six details |
| RAW coverage | `PASS`; 23,178 RAW rows, 23,154 Data rows, six worksheets, unexpected worksheet rows 0 |
| Tabular source positions | `PASS`; 250 positions and 150 physical RAW positional columns |
| Source-coordinate duplicates | `PASS`; 0 |
| RAW lineage | `PASS`; 23,178 rows checked and all 15 reported error indicators 0 |
| `Nutzungshinweise` classification | `PASS`; 14 rows, 10 `Metadata` and 4 `Blank`; all 14 `ReferenceDate = 2025-12-31` |
| Five tabular worksheet dates | `PASS`; `ReferenceDate` remains `NULL`; no date inferred or filled |
| Source date evidence | `PASS`; territorial `2025-12-31` / `Gebietsstand 31.12.2025`; workbook status `2026-09-11` / `Stand 11.09.2026` |
| Metadata details | 2 date-evidence rows `PASS`; 8 unrelated descriptive rows `REVIEW` as expected |
| `SourceRowKind` reconciliation | `PASS`; 17 grouped results reconcile exactly to 23,178 RAW rows |

Stage 04 status: `PASS (SSMS runtime verified)`.

## Remaining limitations

- Stages 01 and 02 results and the Stages 03 and 04 runtime results above are
  recorded evidence.
- Scripts 01–04 cannot prove typed-column lineage, materialized-table
  coverage, foreign-key enforcement, or downstream model behavior.
- Scripts 05–06 are read-only post-implementation gates for the committed
  tables `dbo.BbsrMunicipality`, `dbo.BbsrDistrict`, and
  `dbo.BbsrDistrictRegionMembership`.
- `decimal(21,17)` is the deployed area sidecar type. The original `fl25` text
  remains authoritative and the runtime gate proved exact conversion for all
  10,949 municipality rows and 400 district rows.
- Historical four-decimal evidence must not be used to declare final-model
  equality or to hide a genuine source-value difference.

## Script 02 syntax correction

Script 02's complete domain-evidence query groups the raw value as
`CONVERT(nvarchar(4000), c.RawText)`. Its `ORDER BY` uses that same grouped
expression instead of the ungrouped `c.RawText`, resolving SQL Server Msg 8127
without changing grouping, calculations, source values, validation behavior,
or the complete positional-field coverage. The corrected script was then
executed successfully; field safety passed, while domain semantics remain
`PENDING_REVIEW`.

## Final implementation closeout — 2026-11-27 UTC

This section supersedes earlier pre-implementation and approval-pending
language in this document. The migration
[`../sql/migrations/20261127_01_create_bbsr_typed_model.sql`](../sql/migrations/20261127_01_create_bbsr_typed_model.sql)
committed one transactional deployment from the approved immutable RAW slice:

| Table | Rows | Grain | Source worksheet(s) |
|---|---:|---|---|
| `dbo.BbsrMunicipality` | 10,949 | one municipality Data row | `Gemeindereferenz (inkl. Kreise)` / 64 |
| `dbo.BbsrDistrict` | 400 | one district Data row | `Kreisreferenz` / 65 |
| `dbo.BbsrDistrictRegionMembership` | 856 | one regional membership or explicit no-region Data row | `Metropolregionen` / 66; `Grenzregionen` / 67 |

Deployment was gated to `SourceFileId=5`, BBSR, the exact workbook name, and
SHA-256 `083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525`.
The migration did not mutate `raw` or `ctl`; it creates source-coordinate
primary keys, source-version natural keys, composite source worksheet FKs,
district FKs, and the explicit `Bez_KRS` provenance coordinate.

The deployed contract preserves every source field as binary-collated Unicode
text. `bev25` and `fl25` remain source text; `Population2025 bigint` and
`AreaKm2_2025 decimal(21,17)` are checked numeric sidecars. Source identifiers,
leading zeroes, blanks, NULLs, `ReferenceDate`, region code/name pairs, and
the `99`/`999` no-region classifications are not normalized or rounded.

Stage 05 runtime: source identity, natural/source-coordinate uniqueness,
municipality-to-district and membership-to-district FKs, source worksheet
lineage, and regional cardinalities all `PASS`; region counts are
296/152 Metropolregion MEMBER/NO_REGION and 95/313 Grenzregion
MEMBER/NO_REGION.

Stage 06 runtime: 156 canonical source-position mappings plus the explicit
`Bez_KRS` provenance mapping were checked; 157 exact text fields had zero
mismatch rows. Numeric sidecars had zero failures. District reconciliation
returned 400 rows, 0 missing facts, 0 population differences, 131 exact area
matches, and 269 genuine source-area differences. Grain-safe regional
aggregation preserved 67,584,608 population and 256,888.72000000000051400
area; the intentionally naive membership multiplication would produce
92,518,729 population and 323,098.00000000000071000 area.

## Hardened post-deployment acceptance validation — 2026-11-27 UTC — v2026-11-27.1

This section supersedes the earlier Stage 05/06 runtime statements above. The
original migration committed before the separate runtime checks; the new
validators are post-deployment acceptance checks and do not rerun or modify
the migration or any table.

Runtime evidence:

- [`../reports/bbsr-stage05-runtime-20261127-hardened.txt`](../reports/bbsr-stage05-runtime-20261127-hardened.txt)
- [`../reports/bbsr-stage06-runtime-20261127-hardened.txt`](../reports/bbsr-stage06-runtime-20261127-hardened.txt)

Stage 05 final result: `FailureCount=0`, `PASS`. Stage 06 final result:
`FailureCount=0`, `PASS_WITH_LINEAGE_LIMITATION`.

Stage 06 exact-byte coverage is complete for 157 materialized target text
columns: 76 municipality canonical fields, 76 district canonical fields, four
membership fields, and one independent `Bez_KRS` field. Each comparison
requires exact NULL equivalence, identical `DATALENGTH`, and identical full
`VARBINARY(MAX)` content. The runtime result is 0 mismatch rows. The mapping
audit distinguishes 250 original worksheet-local positions from 157 target
text columns, with 161 mapped source occurrences and 89 remaining RAW-only
occurrences. No `LEN`, ROUND, tolerance, or floating point is used.

The independent exact-decimal aggregation result is:

| Measure | Result |
|---|---:|
| Original RAW district rows | 400 |
| Original RAW district population | `83467117` |
| Original RAW district area | `357675.51000000000046700` |
| Distinct eligible districts | 301 |
| Distinct eligible population / area | `67584608` / `256888.72000000000051400` |
| Safe `EXISTS` population / area | `67584608` / `256888.72000000000051400` |
| Naive membership rows | 391 |
| Naive population / area | `92518729` / `323098.00000000000071000` |
| Exact population / area overcount | `24934121` / `66209.28000000000019600` |

All mandatory data failures are included in the final `FailureCount`; the
runtime reported zero text, numeric, lineage, classification, reconciliation,
and aggregation failures. The validators also report that none of the three
typed tables has a canonical RAW-coordinate foreign key. The existing district
RAW FK is only for the separate `Bez_KRS` provenance coordinate; this is the
remaining structural provenance limitation and is surfaced as
`RawCoordinateForeignKeyLimitations=3` rather than hidden as a PASS.

The read-only execution infers, but does not independently prove with
before/after snapshots, that RAW and ctl were unchanged. The original workbook
was not rechecked, so Excel-to-RAW fidelity is not independently claimed by
this task.

## Stage 07 independent Excel-to-RAW integrity audit - 2026-11-27 UTC

Stage 07 is `PASS` for the present-day read-only source-to-RAW comparison.
The standalone implementation is
[`../../tools/audit_bbsr_excel_to_raw.py`](../../tools/audit_bbsr_excel_to_raw.py).
Evidence is retained in
[`../../reports/bbsr-stage07-excel-to-raw-integrity-audit-20261127.json`](../../reports/bbsr-stage07-excel-to-raw-integrity-audit-20261127.json)
and
[`../../reports/bbsr-stage07-excel-to-raw-integrity-audit-20261127.md`](../../reports/bbsr-stage07-excel-to-raw-integrity-audit-20261127.md).

The exact approved workbook was verified at
`C:\PowerBI\EVChargingRaw\bbsr\raumgliederungen-referenzen-2025.xlsx`,
`8768335` bytes, SHA-256
`083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525`, matching
the manifest and `ctl.SourceFileId = 5` before and after the audit. All six
worksheets were checked in order: `23,178` retained rows, `23,154` Data rows,
`1,851,872` worksheet-local positions, and `1,830,006` populated source cells.
The SQL comparison additionally checked `3,476,700` RAW storage positions,
including NULL in every column outside a worksheet's defined width.

Reader-to-RAW exact NULL/empty-string/UTF-16 length/binary comparisons had
`0` mismatches. OOXML-to-reader logical and lexical differences, numeric
representation differences, Unicode differences, whitespace differences,
blank/presence discrepancies, row metadata differences, row-hash differences,
presence-mask differences, duplicate/missing/extra coordinates, and
unexplained conversions were all `0`. The independent OOXML breakdown found
`1,110,783` shared-string cells and `719,227` default numeric cells, including
four style-only missing cells; all `719,223` actual numeric lexemes survived
exactly and no formulas were present. The distinct territorial and workbook
status date evidence was preserved as `Gebietsstand 31.12.2025` and
`Stand 11.09.2026`.

This is not a historical immutability proof: RAW/ctl unchanged is established
only for the values observed by this read-only run. The three previously
reported missing canonical RAW-coordinate foreign keys remain a separate
unresolved limitation.

## Stage 08 - RAW coordinate FK readiness - 2026-11-27 UTC

The new read-only runtime report is
[`../../reports/bbsr-stage08-raw-coordinate-fk-readiness-20261127-runtime.json`](../../reports/bbsr-stage08-raw-coordinate-fk-readiness-20261127-runtime.json)
with the companion Markdown summary. It inspected live SQL Server metadata,
trusted/disabled FK state, exact typed-to-RAW coordinates, and locking options;
it issued no DDL/DML and did not rerun a migration or import.

The actual referenced key is the unique trusted/enabled
`UQ_raw_BbsrRows_SourceCoordinate` on
`raw.BbsrRows(SourceFileId, SourceWorksheetId, SourceRowNumber)`. The key
types are `BIGINT, BIGINT, INT`; all referenced and child columns are
`NOT NULL`; and each typed table has a matching enabled clustered source-key
primary index.

Runtime results: `BbsrMunicipality` 10,949/10,949 exact matches,
`BbsrDistrict` 400/400, and `BbsrDistrictRegionMembership` 856/856. Missing,
duplicate, invalid, and non-Data counts were zero for all three tables. Each
proposed FK recommendation is `READY`, but the overall state is
`READY_FOR_CONSTRAINT_REVIEW` and no constraint is `IMPLEMENTED`.

The existing `FK_BbsrDistrict_BezKrsRawCoordinate` was verified separately
against its `BezKrsSourceWorksheetId`/`BezKrsSourceRowNumber` columns and must
not be confused with canonical district lineage. Trusted FK creation still
requires an explicit maintenance/locking plan: the observed session was
`READ_COMMITTED` with snapshot options off, and existing `NO_ACTION` behavior
means typed dependents must be handled before deleting referenced RAW source
versions.

## Stage 09 final evidence reconciliation - 2026-11-27 UTC

Stage 09 is `COMPLETE`. This is a read-only documentation and evidence
closeout; it does not authorize or execute a migration, import, DDL, or DML.

Evidence checked:

- [`../../reports/bbsr-stage07-local-20261127-130601.json`](../../reports/bbsr-stage07-local-20261127-130601.json)
- [`../../reports/bbsr-stage07-local-20261127-130601.md`](../../reports/bbsr-stage07-local-20261127-130601.md)
- [`../../reports/bbsr-stage08-raw-coordinate-fk-readiness-20261127-local.json`](../../reports/bbsr-stage08-raw-coordinate-fk-readiness-20261127-local.json)
- [`../../reports/bbsr-stage08-raw-coordinate-fk-readiness-20261127-local.md`](../../reports/bbsr-stage08-raw-coordinate-fk-readiness-20261127-local.md)
- [`../../reports/bbsr-stage09-validation-20261127T125024Z.json`](../../reports/bbsr-stage09-validation-20261127T125024Z.json)
- [`../../reports/bbsr-stage09-validation-20261127T125024Z.md`](../../reports/bbsr-stage09-validation-20261127T125024Z.md)
- [`../../reports/bbsr-stage09-validation-20261127.json`](../../reports/bbsr-stage09-validation-20261127.json)
- [`../../reports/bbsr-stage09-validation-20261127.md`](../../reports/bbsr-stage09-validation-20261127.md) (cross-checked because the Stage 07/08 evidence embeds that path)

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
[`../../tools/run_bbsr_stage10_migration.ps1`](../../tools/run_bbsr_stage10_migration.ps1):
report-directory initialization no longer evaluates `$PSScriptRoot` in the
parameter default, and native commands use Windows PowerShell-compatible
`System.Diagnostics.Process` capture with separate stdout/stderr and the
actual process exit code. Informational `sqlcmd` stderr therefore does not
become a false failure, while nonzero exits remain failures and full
diagnostics are retained. The read-only handoff is
[`../../tools/run_bbsr_stage10_verification.ps1`](../../tools/run_bbsr_stage10_verification.ps1).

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
[`../../reports/bbsr-stage10-verification-20261201T123927Z.json`](../../reports/bbsr-stage10-verification-20261201T123927Z.json)
and
[`../../reports/bbsr-stage10-verification-20261201T123927Z.txt`](../../reports/bbsr-stage10-verification-20261201T123927Z.txt).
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

Final evidence: [`bbsr-stage10-verification-20261201T132442Z.json`](../../reports/bbsr-stage10-verification-20261201T132442Z.json)
and [`bbsr-stage10-verification-20261201T132442Z.txt`](../../reports/bbsr-stage10-verification-20261201T132442Z.txt).
The earlier blocked, failed, and pre-deployment reports remain preserved. The
complete automated suite passed with `186` tests and one safety skip; the
focused Stage 10 module passed with `6` tests and one safety skip.
