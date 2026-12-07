# KBA post-commit independent validation review

Review date: 2026-12-06 UTC  
Final status: **`KBA_TECHNICAL_SEPARATION_COMPLETE`**

## Deployment state

- Migration: **`COMMITTED`**.
- Deployment evidence: [`kba-typed-migration-20261206T203828Z.json`](kba-typed-migration-20261206T203828Z.json).
- Confirmed committed target counts: `dbo.KbaFz27Observation = 61193` and
  `dbo.KbaFz27FieldOccurrence = 917895`.
- Historical validator attempt: **`FAILED`** with `Msg 51310`; the corrected
  final approved-identity validator: **`PASS`**.
- Historical status: **`POST_COMMIT_VALIDATION_REVIEW_REQUIRED`** for the
  failed post-commit validator attempt; the issue was resolved by the
  corrected ordinal-correlated validator and successful independent live
  validation recorded below.
- No rollback of the committed migration has occurred.
- No RAW, CTL, or committed typed data was modified by this review.

The prior failure log is preserved at
[`kba-postcommit-validation-20261206T204013Z.stdout.txt`](kba-postcommit-validation-20261206T204013Z.stdout.txt).
The final approved-identity outputs are retained under the prefix
`kba-live-final-20261206T212136Z`.

## Exact root cause

The failing predicate in
[`01_validate_kba_typed_model.sql`](../sql/kba_validation/01_validate_kba_typed_model.sql)
expanded all 15 RAW fields for the matched source row but did not correlate
the expanded RAW ordinal to the committed field occurrence:

```sql
WHERE f.SourceValueDisposition = 'NumericExact'
  AND (v.SourceValueText IS NULL
    OR TRY_CONVERT(decimal(38,17), v.SourceValueText) IS NULL
    OR f.NumericValue IS NULL
    OR f.NumericValue <> TRY_CONVERT(decimal(38,17), v.SourceValueText))
```

The final committed migration contains the required same-field predicate:

```sql
AND f.SourceColumnOrdinal = v.SourceColumnOrdinal
```

Without that predicate, a valid numeric sidecar can be compared with an
unrelated NULL, suppression marker, text value, or differently valued numeric
field in the same source row. The validator was therefore incorrect for this
predicate. This is a false-positive validation defect; it is not evidence of
stored numeric precision loss.

The same proven ordinal-correlation defect was found in validator `51312`,
which checked suppression markers. The smallest correction adds the same
ordinal predicate there. Suppression validation remains fail-closed.

## Independent diagnostic and evidence boundary

[`06_diagnose_kba_postcommit_numeric.sql`](../sql/kba_validation/06_diagnose_kba_postcommit_numeric.sql)
was added as a SELECT-only diagnostic over the committed targets, RAW rows,
and control metadata. It independently reconstructs the approved 60-sheet
semantic field set, uses exact `(SourceFileId, SourceWorksheetId,
SourceRowNumber, SourceColumnOrdinal)` coordinates, and FULL OUTER JOINs the
RAW and typed field sets in both directions.

It reports complete totals for compared fields, independently eligible numeric
fields, actual numeric precision mismatches, classification mismatches,
NULL/sidecar mismatches, source text/presence/position/lineage mismatches,
source-version and worksheet counts, and all failure categories including
explicit zero counts. Detail rows include source coordinates, original RAW
text, typed text, dispositions, stored and independently parsed decimals,
target metadata, and failure reason. Representative details are capped at 25
rows per category; category totals are complete.

The diagnostic also reports
`Historical51310UncorrelatedJoinFalsePositive` separately. Those rows
demonstrate the historical validator defect and are not counted as actual
committed-data discrepancies.

### Counts and examples

The final approved-identity diagnostic is retained at
[`kba-live-final-20261206T212136Z.NUMERIC_DIAGNOSTIC.stdout.txt`](kba-live-final-20261206T212136Z.NUMERIC_DIAGNOSTIC.stdout.txt)
with empty stderr. It evaluated 917,895 typed field occurrences and 356,745
exact numeric occurrences. Every actual mismatch category is zero, including
precision, classification, independent parse, missing typed occurrence,
NULL/sidecar, target metadata, worksheet mapping, row lineage, source-column
position/presence, source text, source version, suppression disposition, and
unexpected typed occurrence.

The diagnostic separately reports 356,745
`Historical51310UncorrelatedJoinFalsePositive` rows. Those are historical
false positives from the missing source-column-ordinal join and are not
committed-data discrepancies. The historical source replay that recorded
713,490 rows for the uncorrelated predicate remains retained as source-level
root-cause evidence; it is not substituted for the final live result.

The final validator output is
[`kba-live-final-20261206T212136Z.INDEPENDENT_VALIDATION.stdout.txt`](kba-live-final-20261206T212136Z.INDEPENDENT_VALIDATION.stdout.txt),
with empty stderr, and reports:

```text
KBA_TYPED_VALIDATION 62181 61173 450990 61193 917895 0 0 0 0 0 PASS
```

The deployment JSON records process exit code `0`; the task handoff records
exit code `0` for both final read-only commands. No actual data loss or
validated source mismatch was found.

## Validator guard audit

The remaining numbered conditions in `01_validate_kba_typed_model.sql` were
reviewed for key scope, NULL semantics, binary comparisons, source version
mapping, row lineage, FK trust, and SQL Server type behavior.

| Guard | Result |
|---:|---|
| 51300-51306 | Explicit database/server/object/source inventory and row-count gates; no new false-positive defect found. |
| 51307-51309 | Lineage, coordinate, and binary source-text checks remain strict; the new diagnostic covers the independent expected-RAW direction. |
| 51310 | **Fixed** by correlating `f.SourceColumnOrdinal = v.SourceColumnOrdinal`; genuine NULL, conversion, and decimal inequality failures remain fatal. |
| 51311 | Retains fail-closed rejection of unapproved numeric dispositions. |
| 51312 | **Fixed** by correlating the suppression marker to the same field ordinal. |
| 51313-51318 | Additive-role, worksheet/grain, version/date, FK-trust, and duplicate-coordinate checks remain strict; no additional proven false-positive defect found. |

One residual design risk remains documented: `51314` filters `sys.tables` by
table name rather than schema name. The current committed object names are in
`dbo`, but no change was made without live catalog evidence because this task
requires the smallest proven correction.

## Tests and verification state

- Static regression tests were added for the historical uncorrelated join and
  for a genuine changed `DECIMAL(38,17)` sidecar value.
- The new diagnostic is checked to be SELECT-only, to read both committed
  target tables, to use the exact composite coordinate join, and to emit zero
  categories explicitly.
- ScriptDom syntax validation: **PASS**, zero parse errors for the final
  migration, validator, and new diagnostic. This is static syntax evidence
  only.
- Focused and full Python unittest commands were **not executed** because this
  environment exposes an inaccessible Windows App `python.exe` alias and no
  Python runtime.
- The earlier direct SQLCMD attempt with the sandbox identity failed before
  connection (`Encryption not supported on the client` / no credentials); that
  output is historical and is superseded by the final approved-identity
  evidence above. ScriptDom syntax validation remains static evidence only.

## Approved read-only verification command

Run only as `ws2025\saeed`; this command never invokes the migration:

```powershell
$ErrorActionPreference = 'Stop'
if ([System.Security.Principal.WindowsIdentity]::GetCurrent().Name -cne 'ws2025\saeed') { throw 'Refusing live KBA diagnostic: identity must be ws2025\saeed.' }
$stamp = [DateTime]::UtcNow.ToString('yyyyMMddTHHmmssZ')
$root = 'C:\PowerBI\GermanyEVCharging'
$reportDir = Join-Path $root 'reports'
$sql = Join-Path $root 'sql\kba_validation\06_diagnose_kba_postcommit_numeric.sql'
$stdout = Join-Path $reportDir "kba-postcommit-numeric-$stamp.stdout.txt"
$stderr = Join-Path $reportDir "kba-postcommit-numeric-$stamp.stderr.txt"
New-Item -ItemType Directory -Force -Path $reportDir | Out-Null
& sqlcmd.exe -S 'lpc:.\SQLEXPRESS' -d 'GermanyEVCharging' -E -C -b -y 0 -Y 0 -i $sql -o $stdout 2> $stderr
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
```

Do not rerun the migration. The live diagnostic has returned zero genuine
mismatch categories and the evidence is recorded above.

## Runtime defect correction - 2026-12-06 UTC

The post-commit validator review found and corrected the remaining runtime
defects without rerunning the committed migration or modifying RAW, CTL,
source workbooks, or committed KBA tables.

1. `01_validate_kba_typed_model.sql` no longer narrows
   `WorksheetOrdinal - 3` to `tinyint`. `51318` compares both operands as
   `INT` and explicitly rejects ordinals outside `4..15` and `17..20`, which
   includes metadata worksheets 1, 2, and 3 and chart worksheet 16. The
   complete FZ27 mapping and `THROW 51318` were preserved.
2. The validator is enclosed in `TRY/CATCH` and the catch uses bare `THROW`.
   A runtime error therefore terminates before the PASS `SELECT`; no PASS can
   be emitted after a SQL failure.
3. `06_diagnose_kba_postcommit_numeric.sql` now carries the derived
   `TypedFz27Number` projection from the actual committed
   `o.Fz27Number` column through `TypedFields` and `FieldEvidence`. No
   physical column was invented or added, and its corresponding worksheet
   comparison also uses safe `INT` arithmetic.

Regression tests cover ordinals 1, 2, 3, all valid statistical ordinals,
unexpected ordinals, the derived projection chain, and PASS suppression after
a runtime error. Focused Python unittest coverage passed `25/25`; the full
Python unittest suite passed `223/223`. ScriptDom reported zero parse errors
for `01_validate_kba_typed_model.sql`,
`06_diagnose_kba_postcommit_numeric.sql`, and the committed migration. These
are offline/static results; no SQL statement was executed. The historical Msg 220 output remains
preserved at
[`kba-independent-validation-20261206T210728Z.stdout.txt`](kba-independent-validation-20261206T210728Z.stdout.txt).

A static alias audit resolved all 41 distinct `EvidenceFlags` `e.` references
against the `FieldEvidence` projection, including `TypedFz27Number`; no
unresolved alias names remained.

The cross-file narrowing audit found no remaining worksheet-ordinal narrowing
in `sql/kba_validation`. The pre-existing occurrence in the committed
migration was not changed and was not executed, in accordance with the
post-commit no-migration restriction.

The pending status in the earlier sections is historical. The final
approved-identity validation returned exit code `0` and `PASS`; the final
status is **`KBA_TECHNICAL_SEPARATION_COMPLETE`**.

## Final handoff and transfer set

This is the scoped KBA typed-separation transfer set. It excludes unrelated
BBSR, BNetzA, loader, transaction-fixture, and Power BI files.

### Migration, runner, source audit, and diagnostics

- `sql/migrations/20261201_02_create_kba_typed_model.sql`
- `tools/run_kba_typed_model.ps1`
- `tools/audit_kba_analytical_source.py`
- `tools/reconcile_kba_semantic_rows.py`
- `sql/kba_validation/01_validate_kba_typed_model.sql`
- `sql/kba_validation/02_diagnose_kba_header_validation.sql`
- `sql/kba_validation/03_diagnose_kba_numeric_sidecars.sql`
- `sql/kba_validation/04_verify_kba_rollback_state.sql`
- `sql/kba_validation/05_diagnose_kba_numeric_lexical_precision.sql`
- `sql/kba_validation/06_diagnose_kba_postcommit_numeric.sql`

### Tests

- `tests/test_kba_separation.py`
- `tests/test_kba_typed_model_static.py`
- `tests/test_kba_numeric_validation_static.py`

### Documentation updated for completion

- `docs/kba-typed-model-separation.md`
- `docs/kba-migration-guard-audit-20261206.md`
- `docs/kba-numeric-sidecar-diagnostic.md`
- `docs/project-roadmap.md`
- `reports/kba-postcommit-validation-20261206.md`

The source and semantic closure document remains part of the supporting
handoff context:
`docs/kba-semantic-row-audit-20261201.md`.

### Final validation evidence

- `reports/kba-typed-migration-20261206T203828Z.json`
- `reports/kba-typed-migration-20261206T203828Z.stdout.txt`
- `reports/kba-typed-migration-20261206T203828Z.stderr.txt`
- `reports/kba-live-final-20261206T212136Z.NUMERIC_DIAGNOSTIC.stdout.txt`
- `reports/kba-live-final-20261206T212136Z.NUMERIC_DIAGNOSTIC.stderr.txt`
- `reports/kba-live-final-20261206T212136Z.INDEPENDENT_VALIDATION.stdout.txt`
- `reports/kba-live-final-20261206T212136Z.INDEPENDENT_VALIDATION.stderr.txt`

### Historical evidence to retain

Retain the six failed migration attempt triplets, because they preserve the
root-cause sequence and rollback outcomes:

- `reports/kba-typed-migration-20261206T183715Z.{json,stdout.txt,stderr.txt}`
- `reports/kba-typed-migration-20261206T184038Z.{json,stdout.txt,stderr.txt}`
- `reports/kba-typed-migration-20261206T185733Z.{json,stdout.txt,stderr.txt}`
- `reports/kba-typed-migration-20261206T191525Z.{json,stdout.txt,stderr.txt}`
- `reports/kba-typed-migration-20261206T193455Z.{json,stdout.txt,stderr.txt}`
- `reports/kba-typed-migration-20261206T201054Z.{json,stdout.txt,stderr.txt}`

Also retain the static and diagnostic root-cause records:

- `reports/kba-typed-migration-static-review-20261206T185235Z.json`
- `reports/kba-typed-migration-column-resolution-review-20261206.json`
- `reports/kba-header-mismatch-20261206T192419Z.json`
- `reports/kba-numeric-sidecar-failure-correction-20261206.md`
- `reports/kba-numeric-lexical-precision-20261206.md`
- `reports/kba-postcommit-validation-20261206T204013Z.stdout.txt`
- `reports/kba-independent-validation-20261206T210728Z.stdout.txt`
- `reports/kba-independent-validation-20261206T210728Z.stderr.txt`
- `reports/kba-postcommit-review-20261206T205838Z.FULL.stdout.txt`
- `reports/kba-postcommit-review-20261206T205838Z.FULL.stderr.txt`
- `reports/kba-postcommit-review-20261206T205838Z.FOCUSED.stdout.txt`
- `reports/kba-postcommit-review-20261206T205838Z.FOCUSED.stderr.txt`
- `reports/kba-postcommit-final-20261206T210526Z.FULL.stdout.txt`
- `reports/kba-postcommit-final-20261206T210526Z.FULL.stderr.txt`
- `reports/kba-postcommit-final-20261206T210526Z.FOCUSED.stdout.txt`
- `reports/kba-postcommit-final-20261206T210526Z.FOCUSED.stderr.txt`
- `reports/kba-postcommit-final-20261206T210526Z.NUMERIC_DIAGNOSTIC.stdout.txt`
- `reports/kba-postcommit-final-20261206T210526Z.NUMERIC_DIAGNOSTIC.stderr.txt`

No GitHub push is claimed. Git is not installed in this Windows workspace, so
the list above is a filesystem handoff inventory rather than a Git diff.
