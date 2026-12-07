# KBA numeric lexical precision review

Review date: 2026-12-06 UTC  
Status: **`HISTORICAL_ROOT_CAUSE_EVIDENCE`**; superseded by
[`kba-postcommit-validation-20261206.md`](kba-postcommit-validation-20261206.md),
which records **`KBA_TECHNICAL_SEPARATION_COMPLETE`**.

## 1. Exact root cause of 51221

The confirmed deployment output was:

```text
KBA_TYPED_DEPLOYMENT ROLLEDBACK 51221
KBA numeric lexical precision or locale semantics are not independently verified.
```

The exact predicate at migration lines 736-737 was:

```sql
IF EXISTS
(
    SELECT 1
    FROM dbo.KbaFz27FieldOccurrence
    WHERE SourceValueDisposition IN ('InvalidNumeric','UnverifiedLocaleNumeric')
)
    THROW 51221, ...;
```

The preceding sidecar classifier labeled a value `InvalidNumeric` whenever it
contained only `[0-9.+-]` but failed the dot/sign grammar or
`TRY_CONVERT(decimal(38,17), ...)`. That classifier had no source context for
the literal period placeholder or the FZ 27.9 date-label column. The guard
therefore failed on text that should never have been offered as a numeric
candidate.

There were no `UnverifiedLocaleNumeric` values in the approved source replay.
The failure is not caused by a comma-to-decimal interpretation or by a
`DECIMAL(38,17)` overflow.

## 2. SQL defect or source limitation?

This is a SQL classifier defect producing a false-positive validation failure,
not a genuine limitation of the approved numeric target type. The original
source text remains representable as text with a NULL numeric sidecar. No
source observation is discarded, and no numeric value is rounded or truncated.

The correction is deliberately narrow:

- literal `.` is classified as `Text`;
- `FZ 27.9`, `col_b`, valid `dd.mm.yyyy` labels are classified as `Text` using
  explicit style `104` only for classification;
- all other malformed numeric-like text remains `InvalidNumeric`;
- comma-bearing numeric-looking text remains `UnverifiedLocaleNumeric`;
- the `DECIMAL(38,17)` precision guard remains unchanged.

## 3. Complete source-replay mismatch counts

The approved source workbooks were read independently through the existing
XML-first reader using the migration's 60 worksheet boundaries:

| Measure | Actual | Expected |
|---|---:|---:|
| Source versions | 3 | 3 |
| Worksheets | 60 | 60 |
| Semantic observations | 61,193 | 61,193 |
| Field occurrences | 917,895 | 917,895 |
| Historical 51221 failures | 43,309 | 0 after correction |
| `InvalidNumeric` historical failures | 43,309 | 0 after correction |
| `UnverifiedLocaleNumeric` failures | 0 | 0 |
| Literal `.` false positives | 43,213 | 0 after correction |
| FZ 27.9 date-label false positives | 96 | 0 after correction |

The 43,213 literal periods are in FZ 27.16/FZ 27.17 numeric positions. The
96 date labels are 32 historical labels repeated across three source versions
in FZ 27.9 `col_b`.

These are source-replay results, not live SQL result rows. The new read-only SQL
diagnostic reports the complete live counts and representative records without
sampling the totals.

## 4. Actual-versus-expected examples

| OriginalText | Context | Historical disposition | Corrected disposition | UTF-16 bytes | Hex |
|---|---|---|---|---:|---|
| `.` | FZ 27.16/FZ 27.17 numeric position | `InvalidNumeric` | `Text` | 2 | `2e00` |
| `01.01.2026` | FZ 27.9 `col_b` | `InvalidNumeric` | `Text` | 20 | `300031002e00300031002e003200300032003600` |
| `2.2999999999999998` | Numeric measure | `NumericExact` | `NumericExact` | 36 | preserved; within scale 17 |

The last row is an example of a numeric lexeme that remains decimal text and
is parsed directly with `TRY_CONVERT(decimal(38,17), ...)`; it is not routed
through FLOAT or REAL.

## 5. All remaining migration guards

The complete 51200-51229 and catch-block audit, including each predicate,
invariant, failure mode, source evidence, and live-verification status, is in
[`kba-migration-guard-audit-20261206.md`](../docs/kba-migration-guard-audit-20261206.md).

The prior 51220 ordinal-correlation correction remains in place. The new
51221 correction does not disable or weaken 51221; it corrects only two proven
source-text classifications.

## 6. Corrections made

- Updated the migration classifier in
  `sql/migrations/20261201_02_create_kba_typed_model.sql`.
- Added the exact composite `ctl.SourceWorksheets` join needed by the
  source-context classifier.
- Added read-only diagnostic
  [`05_diagnose_kba_numeric_lexical_precision.sql`](../sql/kba_validation/05_diagnose_kba_numeric_lexical_precision.sql).
- Added the complete guard audit and preserved the historical 51220 report and
  logs.
- Added offline `unittest` regression coverage for the two false positives and
  negative cases for malformed numerics, comma locale values, and precision
  overflow.

No migration execution, retry, production-data modification, or typed-target
creation was performed.

## 7. Tests actually executed

- Read-only original-workbook replay: **PASS**; 61,193 observations and
  917,895 field occurrences, with the counts above.
- Focused `python -m unittest tests.test_kba_numeric_validation_static -v`:
  **PASS**, 10 tests.
- Full `python -m unittest discover -s tests -p 'test_*.py' -v`:
  **PASS**, 216 tests.
- Microsoft SQL Server ScriptDom `TSql170Parser`: **PASS**, zero syntax errors
  for the migration and diagnostics 03, 04, and 05.
- Live SQL diagnostic and rollback check: **NOT AVAILABLE** under the current
  `ws2025\CodexSandboxOffline` identity; the approved identity is
  `ws2025\saeed`.

## 8. Approved read-only SQL commands

Run the following only as `ws2025\saeed`; do not run the migration first:

```powershell
$ErrorActionPreference = 'Stop'
if ([System.Security.Principal.WindowsIdentity]::GetCurrent().Name -cne 'ws2025\saeed') { throw 'Refusing live KBA validation: identity must be ws2025\saeed.' }
$root = 'C:\PowerBI\GermanyEVCharging'
$sqlcmd = 'C:\Program Files\Microsoft SQL Server\Client SDK\ODBC\180\Tools\Binn\SQLCMD.EXE'
$stamp = [DateTime]::UtcNow.ToString('yyyyMMddTHHmmssZ')
& $sqlcmd -S 'lpc:.\SQLEXPRESS' -d 'GermanyEVCharging' -E -C -b -y 0 -Y 0 -i (Join-Path $root 'sql\kba_validation\05_diagnose_kba_numeric_lexical_precision.sql') -o (Join-Path $root "reports\kba-lexical-diagnostic-$stamp.stdout.txt") 2> (Join-Path $root "reports\kba-lexical-diagnostic-$stamp.stderr.txt")
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $sqlcmd -S 'lpc:.\SQLEXPRESS' -d 'GermanyEVCharging' -E -C -b -y 0 -Y 0 -i (Join-Path $root 'sql\kba_validation\04_verify_kba_rollback_state.sql') -o (Join-Path $root "reports\kba-rollback-state-$stamp.stdout.txt") 2> (Join-Path $root "reports\kba-rollback-state-$stamp.stderr.txt")
exit $LASTEXITCODE
```

## 9. Remaining blockers

1. Run and review the timestamped SQL diagnostic under `ws2025\saeed`.
2. Run and review the rollback-state check; do not infer rollback absence from
   the 51221 message alone.
3. At the time of this historical report, do not retry deployment or claim
   completion; its status was **`REVIEW_REQUIRED`**. The report is retained as
   root-cause evidence and is superseded by the final post-commit closeout.
