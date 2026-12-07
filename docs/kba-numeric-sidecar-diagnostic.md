# KBA numeric-sidecar diagnostic

Status: **`KBA_TECHNICAL_SEPARATION_COMPLETE`**

## Scope

The historical production attempt of
`sql/migrations/20261201_02_create_kba_typed_model.sql` reported `Msg 51220`
and rolled back. This document records that root cause and the source-level
contract. The later corrected migration committed successfully; the final
live evidence is recorded below.

The diagnostic is
[`03_diagnose_kba_numeric_sidecars.sql`](../sql/kba_validation/03_diagnose_kba_numeric_sidecars.sql).
It reads only `raw.KbaRows`, `ctl.SourceFiles`, and `ctl.SourceWorksheets`.
It does not read or create the typed target tables and does not execute the
migration.

## Exact failing contract

The migration classifies a field as `NumericExact` only when the original RAW
text is not NULL, empty, or a suppression marker; contains no comma or other
non-numeric characters; has no malformed sign/dot pattern; and succeeds with
`TRY_CONVERT(decimal(38,17), OriginalText)`.

The sidecar insert is:

```sql
CASE WHEN d.SourceValueDisposition = 'NumericExact'
     THEN TRY_CONVERT(decimal(38,17), v.SourceValueText)
     ELSE NULL END
```

Msg 51220 then evaluates, for `NumericExact` rows:

```sql
v.SourceValueText IS NULL
OR TRY_CONVERT(decimal(38,17), v.SourceValueText) IS NULL
OR f.NumericValue <> TRY_CONVERT(decimal(38,17), v.SourceValueText)
```

The diagnostic labels the three OR terms separately as
`51220_NumericSidecarUnexpectedlyNULL`, `51220_InvalidConversion`, and
`51220_NumericValueMismatch`, and also emits `51220_ExactPredicate` as the
literal combined predicate. It preserves the original text and source
coordinate. It also models the target `SourceValueText nvarchar(39)` cast and
reports the distinct 51219 text-loss condition.

## Interpretation rules

- `OriginalText` is the unnormalized RAW value. `OriginalTextHex` and
  `OriginalTextUtf16Bytes` distinguish source text from derived values.
- `ExpectedNumericEligibility` is the exact canonical numeric contract;
  `ActualNumericEligibility` is the migration's full disposition classifier.
- `ParsedNumericValue` is the direct `TRY_CONVERT` result. No FLOAT, REAL,
  rounding, locale substitution, suppression-to-zero conversion, or text
  trimming is used.
- `51221_LocaleSeparator` identifies comma-bearing values whose decimal and
  thousands meaning is not verified. Leading/trailing whitespace remains
  text under the current no-normalization contract.
- `51225_PrecisionOrScaleExceeded` identifies more than 17 fractional digits
  or more than 21 significant integer digits. It is not silently rounded.
- Empty string is present text and remains distinct from NULL. `-`, en dash,
  em dash, and `...` remain suppression markers.

The result includes a complete mismatch total, grouped counts by
`ViolationType`, and at most 2,000 detail records. The total is not sampled.

## Approved read-only command

Run only as `ws2025\saeed`. The identity guard prevents a different Windows
identity from opening SQL Server. The command keeps stdout, stderr, and a
JSON metadata report timestamped in `reports`; it never invokes the
migration.

```powershell
$ErrorActionPreference = 'Stop'
if ([System.Security.Principal.WindowsIdentity]::GetCurrent().Name -cne 'ws2025\saeed') { throw 'Refusing live KBA diagnostic: identity must be ws2025\saeed.' }
$stamp = [DateTime]::UtcNow.ToString('yyyyMMddTHHmmssZ')
$root = 'C:\PowerBI\GermanyEVCharging'
$reportDir = Join-Path $root 'reports'
$sql = Join-Path $root 'sql\kba_validation\03_diagnose_kba_numeric_sidecars.sql'
$stdout = Join-Path $reportDir "kba-numeric-diagnostic-$stamp.stdout.txt"
$stderr = Join-Path $reportDir "kba-numeric-diagnostic-$stamp.stderr.txt"
$report = Join-Path $reportDir "kba-numeric-diagnostic-$stamp.json"
New-Item -ItemType Directory -Force -Path $reportDir | Out-Null
& sqlcmd.exe -S 'lpc:.\SQLEXPRESS' -d 'GermanyEVCharging' -E -C -b -y 0 -Y 0 -i $sql -o $stdout 2> $stderr
$exitCode = $LASTEXITCODE
$status = if ($exitCode -eq 0) { 'COMPLETED_READ_ONLY' } else { 'FAILED_READ_ONLY_DIAGNOSTIC' }
[ordered]@{ status = $status; identity = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name; server = 'lpc:.\SQLEXPRESS'; database = 'GermanyEVCharging'; sql = $sql; stdout = $stdout; stderr = $stderr; report = $report; process_exit_code = $exitCode; utc = [DateTime]::UtcNow.ToString('o') } | ConvertTo-Json | Set-Content -LiteralPath $report -Encoding UTF8
if ($exitCode -ne 0) { exit $exitCode }
```

After the numeric diagnostic, run the separate rollback-state check from
[`04_verify_kba_rollback_state.sql`](../sql/kba_validation/04_verify_kba_rollback_state.sql)
and preserve its timestamped stdout/stderr. Do not retry deployment while
either result is unresolved.

## Historical 51220 evidence

The historical 51220 stdout/stderr and migration report remain retained. The
source-level root cause was the predicate's cross-join of each `NumericExact`
field occurrence to all 15 RAW fields because it omitted
`f.SourceColumnOrdinal = v.SourceColumnOrdinal`. The committed migration
contains that smallest ordinal-correlation correction.

Historical status: **`REVIEW_REQUIRED`**. This status applied to the failed
pre-commit validation incident and is retained here as historical evidence.
Final status: **`KBA_TECHNICAL_SEPARATION_COMPLETE`**. The historical review
was resolved by the successful approved-identity independent live validation;
its zero genuine mismatch result is recorded in the final evidence below.

## Msg 51221 lexical correction - 2026-12-06 UTC

The later deployment attempt failed with `Msg 51221`, not 51220. The exact
guard was the existence check for `InvalidNumeric` or
`UnverifiedLocaleNumeric` field dispositions. A read-only replay of the
approved source workbooks, using the same 60 worksheet boundaries and
61,193-row semantic selection, found 43,309 historical 51221 candidates:

- 43,213 literal `.` values in FZ 27.16/FZ 27.17 numeric positions; and
- 96 `dd.mm.yyyy` date labels in FZ 27.9 `col_b`.

No comma-bearing locale candidates were found, and the source audit maximums
remain within `DECIMAL(38,17)`. The generic classifier was therefore producing
a false-positive validation failure. The smallest correction classifies the
literal period and the explicitly mapped FZ 27.9 date labels as `Text`. It
does not convert them, trim them, replace them, or change the raw source. A
malformed numeric-like value such as `1.2.3` still fails 51221, a comma value
such as `1,2` remains unapproved, and 51225 still rejects precision that would
require rounding.

The complete read-only follow-up diagnostic is
[`05_diagnose_kba_numeric_lexical_precision.sql`](../sql/kba_validation/05_diagnose_kba_numeric_lexical_precision.sql).
It reports complete evaluated/failure totals, counts by failure category,
source version and worksheet, and representative records with original text,
UTF-16 bytes, binary hex, disposition, parsed decimal, lexical round-trip,
exactness, and failure reason. It also exposes the historical 51221 predicate
separately from the corrected disposition.

The systematic review of every remaining migration guard is
[`kba-migration-guard-audit-20261206.md`](kba-migration-guard-audit-20261206.md).
The source replay was local and read-only. The migration subsequently committed
with the approved target counts, but the independent post-commit validator
failed at Msg 51310 because its predicate omitted the field-ordinal join. The
validator and its matching suppression guard were corrected without touching
data. The committed-table diagnostic is now
[`06_diagnose_kba_postcommit_numeric.sql`](../sql/kba_validation/06_diagnose_kba_postcommit_numeric.sql),
and its final live counts are retained in the final evidence prefix below.

## Final live result - 2026-12-06 UTC

The final approved-identity numeric diagnostic is
[`kba-live-final-20261206T212136Z.NUMERIC_DIAGNOSTIC.stdout.txt`](../reports/kba-live-final-20261206T212136Z.NUMERIC_DIAGNOSTIC.stdout.txt)
with empty stderr. It evaluated 917,895 typed field occurrences and
356,745 exact numeric occurrences. Every actual mismatch category is zero,
including numeric precision, classification, independent parsing,
NULL/sidecar, source text, presence, source version, worksheet mapping, row
lineage, suppression disposition, and unexpected occurrence. The diagnostic
separately reports 356,745 historical 51310 uncorrelated-join false positives;
those are validator-history evidence, not data defects.

The source lexeme remains canonical in `SourceValueText`. `NumericValue` is
only the exact `DECIMAL(38,17)` sidecar for the same `NumericExact` field
occurrence, with versioned source coordinates preserved. No source text is
replaced, normalized, or converted to a different canonical value.
