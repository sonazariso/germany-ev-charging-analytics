# Project roadmap

## Repository architecture reconciliation — 2026-12-07

Status: `PR_READY_MAIN_PENDING`. The integration branch preserves the current
DuckDB/static-web implementation, adds the authentic RAW/BBSR reproducibility
sources recovered from the available Windows workspace, and records the
bounded SQL Server RAW/BBSR/KBA typed evidence. The default `main` branch is
not changed by this worktree until review and merge.

| Lane | Verified state | Next gate |
|---|---|---|
| SQL Server RAW + BBSR/KBA typed | Recorded production and typed-stage evidence is preserved; KBA is bounded by `KBA_TECHNICAL_SEPARATION_COMPLETE`, and BBSR typed counts are 10,949/400/856. | Review the integration PR; do not rerun migrations or infer full reporting parity. |
| DuckDB → CSV/JSON → static web | Current dashboard/export path remains active and its source-grain/KPI caveats remain in force. | Preserve dataset, privacy, licensing, and browser/release gates. |
| Power BI PBIP | Valid project skeleton with blank page and empty semantic model. | Implement and independently validate connector, model, visuals, refresh, and Desktop rendering. |
| Tableau | No current tracked artifacts; only historical Git evidence remains. | Do not reintroduce Tableau without a separate approved scope. |

The full SQL analytical reporting migration and Power BI replacement remain
future implementation gates. See
[`docs/repository-reconciliation-audit-20261207.md`](repository-reconciliation-audit-20261207.md)
for source hashes, link disposition, and the branch reconciliation record.

## BBSR strict validation policy

The BBSR final model is `VERIFIED — IMPLEMENTED AND RUNTIME-VALIDATED` for the
approved 2025 source snapshot.
No rounding, truncation, approximation, tolerance-based reconciliation, or
silent numeric repair is permitted. Municipality and district `fl25` values
remain independent source facts, original source text stays in RAW, and typed
conversion requires proof of exact preservation. The earlier four-decimal
comparison is historical evidence only and is not a final-model rule.

Status as of 2026-12-07 UTC.

| Workstream | Status | Next gate |
|---|---|---|
| BNetzA/KBA XML-first reader and RAW loader | PASS | Maintain the validated contract |
| BNetzA typed separation | `BNETZA_TECHNICAL_SEPARATION_COMPLETE` | Preserve the final migration and independent-validation evidence; do not rerun the committed migration. Downstream staging/Core/Power BI promotion remains separate. |
| KBA FZ27 lossless typed separation | `KBA_TECHNICAL_SEPARATION_COMPLETE` | Preserve the committed migration and final live evidence; do not rerun migration. |
| SchemaTest full original-source import | PASS and closed | Preserve the report; do not rerun |
| Production BNetzA/KBA RAW import | PASS and closed | Preserve live report and TLS exception evidence |
| BBSR source review | PASS for source/RAW evidence; stage 02 technical PASS; stages 03–04 PASS; domain semantics pending | Preserve the source hash, inventory, complete domain export, and SSMS Stage 03/04 exports; review the corrected categorical mappings and obtain approval for the candidate typed model |
| BBSR Stage 03 special-code validation | PASS (SSMS runtime verified) | Preserve the `40.csv` through `50.csv` evidence, exact `KGN2024` text domain, and source-field `99` distinction; no DDL/DML or source/model change is authorized |
| BBSR Stage 04 source-lineage validation | PASS (SSMS runtime verified) | Preserve the `51.csv` through `64.csv` evidence, six-worksheet catalog, 23,178/23,154 RAW/Data coverage, source dates, and 10 Metadata + 4 Blank classification; typed promotion remains separate |
| BBSR RAW schema migration and production import | PASS; `BBSR_IMPORT_RECONCILED` | Maintain the validated immutable RAW contract and source lineage |
| BBSR municipality profiling and AGS join validation | PASS; complete for the two 2025 municipality worksheets | Preserve the validation scope; compare other attributes only under separate review; no BNetzA/KBA geographic join is approved |
| BBSR population reconciliation | Stage 01 and typed numeric sidecars `PASS` | Preserve both independent municipality/district `fl25` values and exact differences; 131 district matches and 269 source-value differences remain distinct outcomes; the prior four-decimal comparison is historical evidence only and is not a final-model rule; do not treat aggregate evidence as row-level lineage validation or approval of a BNetzA/KBA geographic join |
| BNetzA/BBSR municipality candidate matching | PASS; preliminary analysis documented for `Köln` and `Rhein-Erft-Kreis` only | Review 52 rows; validate postal/geographic evidence and approve any AGS assignment separately |
| BNetzA equipment and coordinate profiling | PASS; verified for the Kerpen-Sindorf sample in the September 2026 BNetzA snapshot | Preserve row-level identifier evidence; do not deduplicate by coordinates or claim full-dataset ID uniqueness |
| BNetzA/BBSR cross-source district KPI | PASS; verified at district grain for `Köln` and `Rhein-Erft-Kreis` | Preserve the explicit two-district mapping and 2025/2026 reference-date qualification; do not treat points per 1,000 residents or points per 100 km² as accessibility or adequacy measures |
| Typed staging/Core/Power BI promotion | Review only | Separate downstream design and authorization |
| BBSR analytical model final audit (current disposition) | VERIFIED — IMPLEMENTED AND RUNTIME-VALIDATED | Stage 01 `PASS`; Stage 02 technical safety `PASS` with domain semantics `PENDING_REVIEW`; Stages 03–06 `PASS (SSMS runtime verified)`; typed model is committed for SourceFileId 5 |

The final implementation closeout below supersedes the earlier
pre-implementation status notes in this roadmap.

Current validation disposition: Stage 01 is `PASS`; Stage 02 technical safety
is `PASS` with domain semantics `PENDING_REVIEW`; and Stages 03–06 are `PASS
(SSMS runtime verified)`. The typed model is implemented and its source
lineage, cardinality, exact text round-trip, numeric sidecars, reconciliation,
and anti-double-counting checks are retained in the runtime reports.
| BBSR field-level data-model review | VERIFIED — IMPLEMENTED AND RUNTIME-VALIDATED | Stage 02 coverage and candidate type safety are PASS; the committed three-table model and Stages 05–06 exactness/cardinality gates are retained; semantic domain interpretation remains documented as `PENDING_REVIEW` |

The BBSR validation handoff is now explicitly phased. Pre-implementation
scripts 01–04 are RAW-only and include the exact-one source identity gate,
original-value `fl25` precision checks, source keys/cardinality, and a RAW
double-counting assessment. Post-implementation scripts 05–06 are conditional
on separate approval and creation of the proposed typed tables; their
typed-to-RAW lineage, coverage, foreign-key, and materialized-table checks are
not prerequisites that can be evaluated against absent tables.

The targeted correction to `sql/bbsr_validation/01_fl25_precision_lossless.sql`
now enforces strict lossless preservation. It adds exact source identity and
full worksheet/control-lineage gates; the three `fl25` worksheet groups
(`Administrativ` 10,949, `Gemeindereferenz (inkl. Kreise)` 10,949, and
`Kreisreferenz` 400) must total exactly 22,298 Data rows. It profiles original
RAW text before conversion, inspects decimal arithmetic result scales, keeps
the original text in failure output, and reports exact district differences
without rounding or tolerance. Its RAW membership check establishes district
facts independently, distinguishes `NO_REGION` rows from genuine memberships,
uses an `EXISTS` semi-join for safe totals, and reports naive row/population/
area multiplication as expected membership evidence. This Stage 01 change has
already been executed and validated with the retained `30.csv` through `32.csv`
exports; stage 02 execution is recorded separately below, and no typed-table
approval is claimed.

The supplied strict stage-01 evidence (`sql/test/30.csv`, `31.csv`, `32.csv`,
plus the SSMS source/worksheet screenshot) records `SourceFileId = 5`, 3/3
worksheet groups `PASS`, 22,298 area source rows, zero NULL/blank values, zero
numeric conversion failures, zero precision-loss failures, and
`decimal(21,17) = PASS`. The exact district result is 400 rows: 131
`EXACT_MATCH`, 269 `SOURCE_VALUES_DIFFER`, zero `INVALID_OR_MISSING`, with
maximum absolute difference `0.00000000000020600`. The regional result is 856
source rows, 391 genuine membership rows, 465 `NO_REGION` rows, 301 covered
districts, 90 extra naive-join rows, population overcount `24934121`, and
exact area overcount `66209.28000000000019600`. Record these separately as
numeric preservation `PASS`, district comparison `131 MATCH / 269 SOURCE
DIFFERENCES`, and RAW regional cardinality `PASS`; they do not authorize
rounding, tolerance, source-value repair, or typed-table promotion.

Validation stage 02 was then executed successfully. Evidence is retained in
`sql/test/33.csv`, `sql/test/34.csv`, and `sql/test/35.csv`:

| Stage 02 result | Status/value |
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

The corrected source-domain mapping is part of the roadmap gate: `BWK_multi`
is preserved as text, not Boolean; each municipality worksheet has 18 non-NULL
values and 10,931 NULL values, including observed values `023`, `042`, and
`259`. `PLZ_multi` retains `0`/`1` categorical values and `GZ22025` retains
codes `1`/`4`; Boolean conversion requires documented semantic justification.
No rounding, truncation, or tolerance rule is permitted for source numerics.
Stage 02 candidate type safety is technical profiling evidence only; it does not
prove shortened field-specific `nvarchar` widths or approve final SQL types.
Exact MaxLength evidence and explicit user approval remain required.

The BBSR implementation, migration result, production import, and review are recorded in
[`docs/bbsr-source-review.md`](bbsr-source-review.md). It preserves all six
worksheets and reuses the existing reader, loader, checkpoints, lineage, and
reconciliation logic. The authoritative production report is
`reports/bbsr-import-production-postmigration-20261124.json` (local-only evidence; retained outside public Git).
It reports 23,178 actual BBSR RAW rows, six worksheets, 120 reconciled
checkpoints, zero payload mismatches, duplicate coordinates, lineage failures,
incomplete worksheets, or unknown commit outcomes. The historical failed
import report remains preserved.

The default original import scope remains exactly four workbooks; BBSR is a
separate completed RAW scope. The final combined actual RAW counts are
117,673 BNetzA, 62,181 KBA, and 23,178 BBSR, for 203,032 total RAW rows.
The existing BNetzA/KBA counts and payload digests are unchanged before and
after the BBSR write. Typed staging/Core/Power BI promotion remains a separate
review and authorization gate.

The completed BBSR field-level review is documented in
[`docs/bbsr-target-model-design.md`](bbsr-target-model-design.md) and
[`docs/bbsr-field-mapping.md`](bbsr-field-mapping.md). The proposal maps all
250 tabular source fields to a candidate analytical disposition and preserves
the metadata-only `Nutzungshinweise` sheet through existing control/RAW
lineage. It proposes `BbsrMunicipality`, `BbsrDistrict`, and
`BbsrDistrictRegionMembership` as three candidate tables. Stage 02 candidate
type safety is `PASS`; domain semantics remain pending for all 250 profiles.
No table is approved.

### BBSR Stage 04 runtime evidence

Stage 04 completed successfully in SSMS. The retained evidence comprises the
14 result sets `sql/test/51.csv` through `sql/test/64.csv`, for `SourceFileId =
5` and registered SHA-256
`083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525`.
The SHA check confirms registry equality; it does not recompute the workbook
SHA-256.

| Stage 04 check | Result |
|---|---|
| Execution context and worksheet catalog | `PASS`; six expected and six actual worksheets, all ordinal/name pairs correct, no missing/unexpected worksheets or duplicate IDs/ordinals/names; all six catalog details pass |
| RAW coverage and source shape | `PASS`; 23,178 RAW rows, 23,154 Data rows, six worksheets, no unexpected worksheet rows, 250 tabular positions, 150 physical RAW positional columns |
| Source coordinates and lineage | `PASS`; zero coordinate duplicates, 23,178 RAW rows checked, all 15 reported lineage error indicators 0 |
| Dates and row kinds | `PASS`; `Nutzungshinweise` has 14 rows (10 `Metadata`, 4 `Blank`) and all 14 have `ReferenceDate = 2025-12-31`; five tabular worksheets retain `ReferenceDate = NULL` |
| Date evidence | `PASS`; `Gebietsstand 31.12.2025` / `2025-12-31` and `Stand 11.09.2026` / `2026-09-11` |
| Metadata details and reconciliation | 2 date-evidence rows `PASS`; 8 unrelated descriptive rows are expected `REVIEW`; 17 `SourceRowKind` groups reconcile to 23,178 RAW rows |

An older source-review note reported 15 metadata rows. That historical
discrepancy is preserved, while the current 10 `Metadata` + 4 `Blank`
classification is supported by the Stage 04 row-kind results, 14-row coverage,
and all-14-row date checks. The current roadmap status is
`VERIFIED — IMPLEMENTED AND RUNTIME-VALIDATED` for the approved source
snapshot.

The independent final audit is recorded in
[`docs/bbsr-model-final-audit.md`](bbsr-model-final-audit.md). It confirms all
250 header positions and the sufficiency of the three analytical grains. The
audit corrections now document the exact comparison-only rules for
`AAB_NAME`, `N2D_NAME`, and `AAV_NAME`; the observed `fl25` numeric boundary and
candidate type; the source-preserving `KGN2024` interpretation; and explicit
`99`/`999` no-region reporting semantics; the corrected Stage 03 regional
counts and the complete ten-code `KGN2024` observed domain. The model remains `REVISE — AWAITING
VALIDATION AND USER APPROVAL` because typed SQL lineage, cardinality,
round-trip, domain-semantic approval, and cross-version checks remain pending.
No
DDL, ETL, or Power BI promotion is authorized by the audit.

The completed municipality profiling milestone covers `Administrativ` and
`Gemeindereferenz (inkl. Kreise)`. Each worksheet has 10,949 Data rows,
10,949 distinct AGS values, 10,949 distinct ARS values, and zero missing or
invalid AGS/ARS values. The live FULL OUTER JOIN on AGS returned 10,949 total
joined rows, 10,949 matched municipalities, zero rows on either side only,
and zero differing ARS values. This supports a one-to-one AGS join for these
two 2025 source worksheets only. Other attributes were not compared, and no
BNetzA/KBA geographic join is approved.

The historical population reconciliation compared municipality-grain
`Administrativ` rows with district-grain `Kreisreferenz` rows using exact
`KRS2025` keys and `bev25` sums. Historical evidence showed zero population
differences; area was compared after four-decimal reporting-scale. That
historical area result is not an accepted final-model reconciliation rule;
comparison rounding. Representative results include Köln, Stadt (1
municipality; 1,025,523 population), Rhein-Erft-Kreis (10; 476,913),
Rheinisch-Bergischer Kreis (8; 283,775), and Rhein-Sieg-Kreis (19; 603,456).
This is an aggregate check only and does not establish row-level membership
correctness, typed lineage, or a BNetzA/KBA geographic join.

The verified preliminary BNetzA/BBSR municipality candidate matching analysis
is limited to `Köln` and `Rhein-Erft-Kreis` and counts charging-equipment rows,
not charging points. Across 1,904 rows, 1,852 are exact-name candidates,
52 need review, there are zero ambiguous exact-name candidates, and overall
candidate coverage is 97.27%. `Köln` contributes 1,477 total rows, 1,433
exact-name candidates, 44 needing review, and 14 unmatched name variants;
`Rhein-Erft-Kreis` contributes 427 total rows, 419 exact-name candidates, 8
needing review, and 6 unmatched name variants. The BBSR reference year is 2025
and the BNetzA snapshot is September 2026. These are preliminary candidates,
not approved AGS assignments; postal addresses and geographic evidence remain
unvalidated. RAW data remains unchanged.

The verified BNetzA equipment and coordinate profiling covers three
Kerpen-Sindorf equipment rows with three distinct equipment IDs and six
declared charging points. All three rows share one coordinate group at six
decimal places (`50.911672`, `6.683405`). Shared coordinates do not establish
a single physically verified site; equipment, charging-point, and site counts
remain distinct measures. The result is not a full-dataset equipment-ID
uniqueness claim, and coordinates must not be used for deduplication alone.

The verified cross-source district KPIs combine BNetzA September 2026
`raw.BnetzaRows` with BBSR 2025 `raw.BbsrRows` / `Kreisreferenz` population and
area.
The explicit mapping is `Köln` to BBSR `KRS_NAME = Köln, Stadt` and
`Rhein-Erft-Kreis` to BBSR `KRS_NAME = Rhein-Erft-Kreis`. At district grain,
`Köln` has 1,477 equipment rows, 2,711 charging points, and population
1,025,523, producing 2.64 points per 1,000 residents; its 405.02 km² area
produces 669.35 points per 100 km². `Rhein-Erft-Kreis` has 427 equipment rows,
781 charging points, and population 476,913, producing 1.64 points per 1,000
residents; its 704.70 km² area produces 110.83 points per 100 km². Equipment,
charging points, population, and area are absolute counts or measures; the
relative calculations are `charging points / population * 1,000` and
`charging points / area in km² * 100`, each rounded to two decimals.

These KPIs combine a September 2026 BNetzA snapshot with BBSR 2025 population
and area references (`2025-12-31` / `Gebietsstand 31.12.2025`), so they are not
same-date measures. They are descriptive two-district density indicators only:
they do not measure accessibility or adequacy because they omit spatial
distribution, travel distance, intra-district concentration, availability,
charging power or speed, utilization and demand, vehicle fleet size, private
charging, and cross-district travel. No nationwide BNetzA-to-BBSR geographic
join is approved by this result.

## BBSR final-audit gate status

| Finding | Status | Current disposition |
|---|---|---|
| `AAB_NAME`, `N2D_NAME`, `AAV_NAME` | VERIFIED / PROPOSED | Exact counts and comparison-only Unicode/whitespace rules are documented; source values and RAW lineage are preserved |
| `fl25` precision | VERIFIED / RUNTIME PASS | Source text remains authoritative beside `decimal(21,17)`; strict evidence and Stage 06 record zero numeric failures, with 131 exact matches and 269 genuine source-value differences |
| `KGN2024` | VERIFIED / PENDING | Original header and 2025 row-2/source metadata are preserved; interpretation of the `2024` suffix remains open |
| `99` / `999` region codes | VERIFIED / PROPOSED / PENDING | Explicit no-region classifications are distinguished from membership; live report/cardinality enforcement is pending |
| Stage 03 regional validation | PASS (SSMS runtime verified) | Exports `40.csv` through `50.csv` verify 448/408 rows, 400 district codes per worksheet, exact `NO_REGION` classifications, 296/248 and 95/87 member row/district counts, 46/8 multi-membership districts, maxima 3/2, zero duplicate coordinates/tuples, no conflicts, and the complete ten-code `KGN2024` domain |
| Stage 04 source lineage/reference dates | PASS (SSMS runtime verified) | Exports `51.csv` through `64.csv` verify source identity, six worksheets, 23,178 RAW / 23,154 Data rows, 250/150 source positions, zero coordinate duplicates, zero lineage indicators, 14 `Nutzungshinweise` rows, NULL tabular dates, both date-evidence checks, expected descriptive-metadata review rows, and 17 reconciled `SourceRowKind` groups |
| Live typed lineage/cardinality | PASS (SSMS runtime verified) | Stage 05/06 reports verify source-coordinate lineage, composite FKs, uniqueness, exact text/numeric round-trip, and safe grain-aware aggregation |
| Three-table model | IMPLEMENTED | `dbo.BbsrMunicipality`, `dbo.BbsrDistrict`, and `dbo.BbsrDistrictRegionMembership` are committed by the target-gated migration |

## Final implementation closeout — 2026-11-27 UTC

Migration [`../sql/migrations/20261127_01_create_bbsr_typed_model.sql`](../sql/migrations/20261127_01_create_bbsr_typed_model.sql)
committed 10,949 municipality rows, 400 district rows, and 856 regional
membership rows for `SourceFileId=5` and SHA-256
`083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525`.
The migration is target-gated and transactional; RAW/ctl remain unchanged.
Stage 05 and Stage 06 runtime reports both finish `FailureCount=0 PASS`.

Final and overall BBSR model status is `VERIFIED — IMPLEMENTED AND
RUNTIME-VALIDATED`. The remaining `PENDING_REVIEW` label applies only to
semantic interpretation of source domains; it does not mean that the verified
typed schema or its runtime gates are pending.


## Hardened post-deployment BBSR validation — 2026-11-27 UTC — v2026-11-27.1

The current evidence files are
`reports/bbsr-stage05-runtime-20261127-hardened.txt` (local-only evidence; retained outside public Git)
and
`reports/bbsr-stage06-runtime-20261127-hardened.txt` (local-only evidence; retained outside public Git).
The migration's commit occurred before these separate Stage 05/06 checks and
is preserved as historical fact. No migration rerun or table modification was
performed.

Stage 05 final `FailureCount=0`, `PASS`. Stage 06 final `FailureCount=0`,
`PASS_WITH_LINEAGE_LIMITATION`: 157 exact-byte text mappings passed with zero
mismatches, 250/250 original source positions were covered, and all 856
membership rows passed row-level derived-field checks. Exact decimal
aggregation returned 400 source districts, 301 eligible districts, 391
membership rows, and the known overcounts `24934121` population and
`66209.28000000000019600` area.

The Stage 06 limitation is structural and documented: the typed tables lack
canonical RAW-coordinate foreign keys; the one existing district-to-RAW FK is
for the separate `Bez_KRS` provenance coordinate. RAW/ctl unchanged is inferred
from the read-only validation operation, not independently proven by snapshots.
The workbook was not rechecked, so Excel-to-RAW fidelity is not claimed.

## Stage 07 - Independent BBSR Excel-to-RAW Lossless Integrity Audit

Stage 07 completed with overall status `PASS`. The standalone audit script is
[`../tools/audit_bbsr_excel_to_raw.py`](../tools/audit_bbsr_excel_to_raw.py).
Evidence is retained in
`reports/bbsr-stage07-excel-to-raw-integrity-audit-20261127.json` (local-only evidence; retained outside public Git)
and
`reports/bbsr-stage07-excel-to-raw-integrity-audit-20261127.md` (local-only evidence; retained outside public Git).

The approved workbook identity passed before and after reading: exact path
`C:\PowerBI\EVChargingRaw\bbsr\raumgliederungen-referenzen-2025.xlsx`, size
`8768335` bytes, SHA-256
`083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525`, and
`SourceFileId = 5`. The audit compared all six worksheets, `23,178` retained
rows, `23,154` Data rows, `1,851,872` worksheet-local positions, and
`3,476,700` RAW storage positions. Exact reader-to-RAW text/UTF-16 comparisons,
independent OOXML logical/lexical checks, row hashes, presence masks, source
identifiers, row kinds, dates, and widths all passed with zero mismatches or
unexplained conversions. The source contained `1,830,006` populated cells,
`719,223` exact numeric lexemes, and no formulas.

The result does not prove historical RAW/ctl immutability. The three
previously reported missing canonical RAW-coordinate foreign keys remain a
separate unresolved limitation.

## Stage 08 - BBSR RAW coordinate FK readiness - 2026-11-27 UTC

The new runtime evidence is
`reports/bbsr-stage08-raw-coordinate-fk-readiness-20261127-runtime.json` (local-only evidence; retained outside public Git)
with a companion Markdown summary. This was a read-only metadata and
coordinate audit; no database object/data, source workbook, migration, or
import was modified or rerun.

The actual parent key is the trusted/enabled unique constraint
`UQ_raw_BbsrRows_SourceCoordinate` on
`raw.BbsrRows(SourceFileId, SourceWorksheetId, SourceRowNumber)`. Metadata
confirmed compatible `BIGINT/BIGINT/INT` definitions, `NOT NULL` columns, and
matching typed clustered primary-key indexes.

| Proposed FK parent | Exact matches | Missing | Duplicate | Invalid | Non-Data RAW | Recommendation |
|---|---:|---:|---:|---:|---:|---|
| `dbo.BbsrMunicipality` | 10,949 | 0 | 0 | 0 | 0 | `READY` |
| `dbo.BbsrDistrict` | 400 | 0 | 0 | 0 | 0 | `READY` |
| `dbo.BbsrDistrictRegionMembership` | 856 | 0 | 0 | 0 | 0 | `READY` |

The overall state is `READY_FOR_CONSTRAINT_REVIEW`, not Stage 08 `PASS`, and
all three relationships remain `NOT_IMPLEMENTED`. The existing
`FK_BbsrDistrict_BezKrsRawCoordinate` is only the separate `Bez_KRS`
provenance relationship. Trusted creation may take schema/data locks; the
observed database used read committed with snapshot options off. Preserve
RAW-first ingestion and typed-before-RAW deletion/source-version retirement
ordering before authorizing any DDL.

## Stage 09 final evidence reconciliation - 2026-11-27 UTC

Stage 09 is `COMPLETE`. This is a read-only documentation and evidence
closeout; it does not authorize or execute a migration, import, DDL, or DML.

Evidence checked:

- `reports/bbsr-stage07-local-20261127-130601.json` (local-only evidence; retained outside public Git)
- `reports/bbsr-stage07-local-20261127-130601.md` (local-only evidence; retained outside public Git)
- `reports/bbsr-stage08-raw-coordinate-fk-readiness-20261127-local.json` (local-only evidence; retained outside public Git)
- `reports/bbsr-stage08-raw-coordinate-fk-readiness-20261127-local.md` (local-only evidence; retained outside public Git)
- `reports/bbsr-stage09-validation-20261127T125024Z.json` (local-only evidence; retained outside public Git)
- `reports/bbsr-stage09-validation-20261127T125024Z.md` (local-only evidence; retained outside public Git)
- `reports/bbsr-stage09-validation-20261127.json` (local-only evidence; retained outside public Git)
- `reports/bbsr-stage09-validation-20261127.md` (local-only evidence; retained outside public Git) (cross-checked because the Stage 07/08 evidence embeds that path)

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
`reports/bbsr-stage10-verification-20261201T123927Z.json` (historical evidence unavailable; no substitute fabricated)
and
`reports/bbsr-stage10-verification-20261201T123927Z.txt` (historical evidence unavailable; no substitute fabricated).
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

## KBA FZ27 analytical separation handoff - 2026-12-01 UTC

The three approved KBA FZ27 workbooks are inventoried read-only across all 60
worksheets. The audit records 62,181 retained RAW rows, 61,173 RAW `Data`
rows, 61,193 semantically promoted rows, 450,990 populated source cells, and
917,895 positional field occurrences. Source hashes, worksheet ordinals,
coordinates, presence masks, exact UTF-16 capacities, and source row hashes
remain anchored to the existing RAW evidence.

The consolidated migration is
[`../sql/migrations/20261201_02_create_kba_typed_model.sql`](../sql/migrations/20261201_02_create_kba_typed_model.sql).
The read-only validator is
[`../sql/kba_validation/01_validate_kba_typed_model.sql`](../sql/kba_validation/01_validate_kba_typed_model.sql),
and the approved-identity runner is
[`../tools/run_kba_typed_model.ps1`](../tools/run_kba_typed_model.ps1).
The runner was executed as `ws2025\saeed`; the committed migration and final
read-only validation evidence are recorded below. The BBSR model and
validation evidence are unchanged.

### KBA semantic-row audit closure - 2026-12-01 17:36 UTC

The final read-only KBA semantic audit is closed with status
`READY_FOR_APPROVED_DEPLOYMENT`. The approved source audit was regenerated
without changing XLSX, RAW, control, or typed data, and an independent second
scan reconciled all three workbooks and all 60 worksheets.

- Retained RAW rows: `62,181`; RAW `Data` rows: `61,173`.
- Semantic observations: `61,193`; exact positional field occurrences:
  `917,895`.
- Worksheet deltas: positive `+312`, negative `-292`, net `+20`.
- Workbook net deltas: January `+5`, April `+7`, July `+8`.
- Selected coordinates: `61,193` unique; duplicates `0`; missing `0`.
- Included `Subtotal` rows: `432`, all within approved statistical
  boundaries. Excluded rows: `988`, each assigned a documented reason.
- FZ 27.13 remains RAW-only after direct inspection of its chart/diagram
  structure; its five populated cells are not a statistical table.
- Historical RAW evidence remains PASS with `62,181` KBA rows, zero payload
  mismatches, and zero duplicate coordinates; metadata and excluded rows were
  not removed from `raw.KbaRows`.

The complete worksheet table, row-kind distribution, preservation evidence,
and remaining prerequisites are in
[`../docs/kba-semantic-row-audit-20261201.md`](kba-semantic-row-audit-20261201.md).
The exact generated evidence is
[`../reports/kba-analytical-source-inventory-20261201T173216Z.json`](../reports/kba-analytical-source-inventory-20261201T173216Z.json)
and
[`../reports/kba-semantic-reconciliation-20261201T173558Z.json`](../reports/kba-semantic-reconciliation-20261201T173558Z.json).
At the time of this 2026-12-01 handoff entry, the migration remained
unexecuted and production deployment still required the separate
approved-operator migration and post-deployment read-only validator. The
later post-commit state is recorded below.

## KBA post-commit validation review - 2026-12-06 UTC

The KBA typed migration subsequently **committed** under the approved identity
with the confirmed target counts of 61,193 observations and 917,895 field
occurrences. The independent post-commit validator failed with Msg 51310.
The exact cause was a validator predicate that expanded all 15 RAW fields but
omitted `f.SourceColumnOrdinal = v.SourceColumnOrdinal`; the committed
migration's corresponding 51220 guard already contains that correlation.

The validator was corrected with that smallest ordinal join, and the same
proven missing-ordinal pattern was corrected in the suppression-marker guard
51312. No migration rerun, rollback, DDL, or data write occurred during this
review. The SELECT-only committed-table diagnostic is
[`06_diagnose_kba_postcommit_numeric.sql`](../sql/kba_validation/06_diagnose_kba_postcommit_numeric.sql).

At the time of this historical handoff entry, live independent mismatch counts
and source-coordinate examples were still pending execution as
`ws2025\saeed`; no live pass was claimed in that entry. The final closeout
below supersedes that status.

### KBA post-commit runtime-defect correction - 2026-12-06 UTC

The committed KBA migration remains unchanged. The read-only validator now
uses safe `INT` worksheet arithmetic, explicitly rejects metadata/chart and
other unexpected worksheet ordinals in guard `51318`, and rethrows all runtime
errors before its PASS result. The independent numeric diagnostic now carries
the derived `TypedFz27Number` alias from the actual committed `Fz27Number`
column through every CTE scope. No migration, DDL, DML, RAW/CTL change,
source change, or re-import is authorized or required.

Regression and ScriptDom results are recorded in
[`../reports/kba-postcommit-validation-20261206.md`](../reports/kba-postcommit-validation-20261206.md).
The approved-identity live independent read-only validation is now complete;
the final closeout is recorded below.

## KBA technical separation closeout - 2026-12-06 UTC

Project status: **`KBA_TECHNICAL_SEPARATION_COMPLETE`**.

The approved migration report
[`kba-typed-migration-20261206T203828Z.json`](../reports/kba-typed-migration-20261206T203828Z.json)
records `COMMITTED` under `ws2025\saeed` with 61,193 observation rows and
917,895 field-occurrence rows. The final validator output
[`kba-live-final-20261206T212136Z.INDEPENDENT_VALIDATION.stdout.txt`](../reports/kba-live-final-20261206T212136Z.INDEPENDENT_VALIDATION.stdout.txt)
reports `62181 / 61173 / 450990 / 61193 / 917895` and `PASS`, with zero
reported validation failures.

The final numeric diagnostic
[`kba-live-final-20261206T212136Z.NUMERIC_DIAGNOSTIC.stdout.txt`](../reports/kba-live-final-20261206T212136Z.NUMERIC_DIAGNOSTIC.stdout.txt)
reports zero actual precision, classification, parse, sidecar, lineage,
source-text, presence, source-version, suppression, and unexpected-occurrence
mismatches. Its 356,745 historical 51310 uncorrelated-join false positives
are explicitly separated from actual data defects.

The source text remains canonical beside the exact `DECIMAL(38,17)` numeric
sidecar, and versioned source coordinates remain the lineage contract. The
migration SQL, validator SQL, diagnostics, tests, RAW/CTL tables, committed
typed tables, and source Excel files were not changed during this documentation
closeout. The complete transfer and evidence inventory is in
[`../reports/kba-postcommit-validation-20261206.md`](../reports/kba-postcommit-validation-20261206.md).

## BNetzA lossless RAW-to-typed separation handoff - 2026-12-07 UTC

The BNetzA September 2026 source audit and typed-model package are prepared
offline with status `BNETZA_TYPED_READY_FOR_APPROVED_DEPLOYMENT`. The approved
source is `C:\PowerBI\EVChargingRaw\bnetza\Ladesaeulenregister_BNetzA_2026-09-30.xlsx`
with SHA-256
`1e82c1734b17e17e51092a0f9460a5e204888569fb12aa5940b30e9cdb726342`.
The independent source audit records 117,673 retained RAW-shaped rows,
117,662 Data rows, 2,797,764 populated cells, 705,972 fixed six-slot
occurrences, and 211,253 populated point slots. The complete 47-position
source-to-typed mapping is documented in
[`bnetza-typed-model-separation.md`](bnetza-typed-model-separation.md).

The prepared migration creates only `dbo.BnetzaEquipmentObservation`,
`dbo.BnetzaPointSlotOccurrence`, and
`dbo.vBnetzaPopulatedPointSlot`. All target values remain nullable
`nvarchar(max)` source text; source coordinates, row hashes, presence masks,
worksheet metadata, and the original six slot groups are preserved. Existing
RAW, CTL, BBSR, and KBA objects/data are not modified, and no BBSR/KBA
migration is rerun.

The source audit, ScriptDom parse, 10 focused static tests, 23 synthetic
negative contract tests, and the complete 233-test shared unittest suite pass
offline. The historical KBA documentation assertion was corrected by restoring
the historically accurate `REVIEW_REQUIRED` marker in
`docs/kba-numeric-sidecar-diagnostic.md`; the original failed-run report remains
preserved as historical evidence. Live SQL execution and independent
post-commit validation remain pending because the current identity is
`ws2025\\codexsandboxoffline`; the runner permits live work only as
`ws2025\\saeed`. No technical-completion claim is made until the approved live
deployment and independent validator both pass.

## BNetzA deployment runner repair - 2026-12-07 UTC

The BNetzA runner review findings are closed in the offline package. The
readiness parser now matches the exact terminal
`BNETZA_READONLY_SOURCE_READINESS PASS` data row, requires SQL exit code zero,
and rejects missing, duplicate, malformed, explicit FAIL, contradictory, and
unrelated PASS output before the migration call. The JSON reporting path now
normalizes captured text, centralizes evidence serialization, preserves stdout
and stderr separately, and provides diagnostic fallback JSON without masking
the original SQL/readiness failure.

Runner fixtures pass `12/12`, focused BNetzA tests pass `12/12`, negative
contract tests pass `23/23`, focused KBA tests pass `37/37`, and the complete
repository suite passes `235/235`. Existing six-file BNetzA SQL parser evidence
remains zero-error and all six SQL SHA-256 values are unchanged. The repair
evidence is [`../reports/bnetza-runner-repair-20261207T144259Z.json`](../reports/bnetza-runner-repair-20261207T144259Z.json).

Status remains `BNETZA_TYPED_READY_FOR_APPROVED_DEPLOYMENT`: no SQL connection,
migration, DDL, DML, workbook, RAW, CTL, BBSR, KBA, or Power BI change was
made. Live execution and independent post-commit validation remain pending
under the approved `ws2025\\saeed` identity. The exact operator command is
`.\tools\deploy_bnetza_typed_model.ps1`.

## BNetzA SQL Server collation-error repair - 2026-12-07 UTC

The historical BNetzA deployment attempt under the approved identity returned
Msg 468 at reported SQL Server line `538`, did not commit, and passed the
rollback absence check. The original deployment report and migration
stdout/stderr remain preserved. The exact cause was the cross-table
`SourceRowKind` inequality between typed columns declared
`Latin1_General_100_BIN2` and RAW columns inheriting
`SQL_Latin1_General_CP1_CI_AS`.

The migration now applies the smallest expression-level correction to both
lineage guards:

```sql
e.SourceRowKind <> r.SourceRowKind COLLATE Latin1_General_100_BIN2
p.SourceRowKind <> r.SourceRowKind COLLATE Latin1_General_100_BIN2
```

The correction preserves exact case-sensitive source comparison semantics and
does not change column types, schemas, keys, cardinalities, source values,
RAW/CTL data, hashes, presence masks, transaction guards, or resource guards.
No global `DATABASE_DEFAULT` replacement was made. The six-file
`TSql170Parser` validation passes with zero errors; focused BNetzA tests pass
`14/14`, negative contracts pass `23/23`, and the full offline unittest suite
passes `237/237`.

The timestamped repair report is
[`../reports/bnetza-collation-repair-20261207T154313Z.json`](../reports/bnetza-collation-repair-20261207T154313Z.json),
and the updated readiness report is
[`../reports/bnetza-deployment-readiness-20261207.json`](../reports/bnetza-deployment-readiness-20261207.json).
This is an offline repair state only: `BNETZA_TYPED_READY_FOR_APPROVED_DEPLOYMENT`.
It is not a technical-separation completion claim. No migration execution,
retry, database write, or Git push was performed during the repair.

## BNetzA independent post-commit validator repair - 2026-12-07 UTC

The migration commit is preserved, and the independent validator’s original
post-commit evidence recorded `21/22` checks passed with the only failure being
`EquipmentLineageMismatchCount = 11`. The 11 rows were the intentional
non-Data RAW rows: 3 Blank, 2 Header, and 6 Metadata. All 117,662 Data rows
had matching typed equipment records.

The defect was in the validator’s source relation, which joined
`dbo.BnetzaEquipmentObservation` directly to all `raw.BnetzaRows` rows. The
repair adds a `RawDataRows` CTE with `r.SourceRowKind = 'Data'` before the
equipment `FULL OUTER JOIN`. Bidirectional missing/unexpected detection and
the exact binary/BIN2, NULL, hash, presence-mask, coordinate, and 47-field
contracts remain intact. The repair report is
[`../reports/bnetza-validator-repair-20261207T161730Z.json`](../reports/bnetza-validator-repair-20261207T161730Z.json),
and the new validator SHA-256 is
`8602713dd54ab7cdd44c1115a85b9fe9d89a802fe21e41a24ee399fd39f35fc8`.

Offline gates pass: focused BNetzA `15/15`, runner fixtures `12/12`, negative
contracts `23/23`, TSql170Parser `0` errors across six SQL files, and full
unittest regression `238/238`. No database connection, DDL, DML, migration
retry, RAW/CTL/BBSR/KBA modification, or Git push occurred. That section
records the pre-final state and is superseded by the closeout below.

## BNetzA technical separation final closeout - 2026-12-07 UTC

`BNETZA_TECHNICAL_SEPARATION_COMPLETE` is now supported by the preserved
approved-user migration commit and a separate successful independent validator
event. The migration ran under `ws2025\saeed`, exited `0`, emitted
`COMMITTED_PENDING_INDEPENDENT_VALIDATION`, and has final SHA-256
`204272a6eaaf36af40f164a8e25189f84006133ccc27a924c46478540d0d2455`.
The independent validator then exited `0` with `BNETZA_TYPED_VALIDATION PASS`
and SHA-256
`8602713dd54ab7cdd44c1115a85b9fe9d89a802fe21e41a24ee399fd39f35fc8`.

Final verified counts are 117,673 RAW rows, 117,662 RAW Data rows, 117,662
equipment observations, 705,972 point-slot occurrences, and 211,253 populated
point slots against 211,253 declared charging points. All reported source-text,
lineage, presence-mask, view-classification, duplicate-key, orphan,
source-metadata, foreign-key, and slot-mapping mismatch counts are zero.
The final RAW payload and CTL fingerprints exactly match the preserved
pre-migration baseline: `190DD24D760B6735E08A5788EE444BE06C70C3DA3769EDB05D4752BC71026236`
and `F07B780EB117991866A3926EECA2B95D6D256E0A58392321486060FE61BE0FE6`.

The final technical report is
[`../reports/bnetza-final-technical-separation-20261207T163132Z.md`](../reports/bnetza-final-technical-separation-20261207T163132Z.md),
and the final readiness record is
[`../reports/bnetza-deployment-readiness-final-20261207T163132Z.json`](../reports/bnetza-deployment-readiness-final-20261207T163132Z.json).
The validator's printed row-hash and presence-mask chain lines are documented
as literal SQL `PRINT` constants; they are not claimed as independently
recomputed by that final validator. The closeout verifies the fingerprints,
counts, and all validator mismatch gates independently reported by the final
PASS record. No database connection or write was performed while producing
this documentation closeout, and all earlier failed deployment and test
evidence remains preserved.
