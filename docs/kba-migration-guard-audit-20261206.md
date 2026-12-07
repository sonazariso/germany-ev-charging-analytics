# KBA migration guard audit

Status: **`KBA_TECHNICAL_SEPARATION_COMPLETE`**. This is a read-only/static audit of every
numbered `THROW` in
[`20261201_02_create_kba_typed_model.sql`](../sql/migrations/20261201_02_create_kba_typed_model.sql).
The migration committed successfully on 2026-12-06 and was not rerun. The
historical post-commit validator failure at Msg 51310, its root cause, and the
smallest read-only correction remain recorded below.

The source evidence below is independent of SQL Server: the approved three
XLSX files were read through the repository's XML-first reader, restricted to
the migration's 60 worksheet boundaries and semantic rows. It produced
61,193 observations and 917,895 field occurrences. Live SQL verification is
still required for catalog identity, rollback state, and all predicates that
depend on generated `SourceWorksheetId` values or target objects.

| Error | Predicate / inputs | Invariant | Failure mode | Evidence and live requirement |
|---:|---|---|---|---|
| 51200 | `DB_NAME()` | Database is `GermanyEVCharging` | Wrong database | Static predicate is explicit; live execution still required. |
| 51201 | `SERVERPROPERTY('ServerName')` | Server is `WS2025\SQLEXPRESS` | Wrong SQL Server | Not source evidence; live check required. |
| 51202 | `OBJECT_ID` for both targets | Deployment is first-run | Existing typed targets | `04_verify_kba_rollback_state.sql` must run under the approved identity. |
| 51203 | `ctl.SourceFiles` joined by ID, KBA system, binary filename, SHA-256 | Three approved source identities | Wrong file/version/hash | Source manifest proves expected values; live catalog check required. |
| 51204 | Current Original location by `SourceFileId` | Approved original paths | Wrong/missing lineage path | Manifest proves expected paths; live catalog check required. |
| 51205 | Verified SHA-256 observation | Hash evidence is verified | Unverified/mismatched source | Manifest proves source bytes; live `ctl` evidence required. |
| 51206 | KBA source ID count for `(2,3,4)` | Exactly three source files | Missing/extra KBA source | Independent source scan has three; live count required. |
| 51207 | Worksheet ID/name/kind/boundary and expected rows | Exact 60-sheet inventory | Renamed, shifted, or drifted sheet | Independent scan proves the contract; live `ctl` check required. |
| 51208 | KBA worksheet count | Exactly 60 worksheets | Missing/extra worksheet | Independent scan proves 60; live count required. |
| 51209 | RAW rows, Data rows, populated cells by source/worksheet | Per-sheet RAW inventory | Import loss or count drift | Independent scan supports the contract; live RAW aggregate required. |
| 51210 | Semantic row range, kind, blank-row and boundary checks | Approved semantic selection | Wrong row inclusion or role | Independent scan supports 61,193 rows; live RAW check required. |
| 51211 | Version-aware header row/column and binary text | 48 approved headers | Header spelling/position drift | Source audit proves July `Fahrzeugart`; live RAW check required. |
| 51212 | Source file 2/3/4 worksheet 4 row 6 `col_b` contains date evidence | Reference-date lineage | Wrong date row/value | Source workbooks prove the expected text; live RAW check required. |
| 51213 | RAW worksheet name, coordinate identifier, row hash, mask width/high bits | Coordinate lineage is lossless | Corrupt or mismatched lineage | Reader evidence supports it; live RAW check required. |
| 51214 | Presence mask versus NULL/non-NULL source text | Missing and present-empty semantics agree | Presence-mask corruption | Reader evidence supports it; live RAW check required. |
| 51215 | Per-column UTF-16 capacity checks | Text fits profiled target widths | Truncation risk | Source audit profiles the widths; live RAW check required. |
| 51216 | Pre-transaction RAW row/Data/populated totals | Global RAW baseline is fixed | Source changed before create | Independent counts are 62,181 / 61,173 / 450,990; live check required. |
| 51217 | Typed observation/field row counts | 61,193 / 917,895 targets | Missing/extra target rows | Commit report confirms the target counts; independent post-commit evidence is still required. |
| 51218 | Observation coordinate joined to RAW | One exact RAW lineage row | Wrong coordinate or payload lineage | Independent post-commit diagnostic `06_diagnose_kba_postcommit_numeric.sql` now checks this direction. |
| 51219 | NULL, `DATALENGTH`, and binary source-text comparison | Original text is unchanged | Text loss/truncation | Predicate is statically complete; target-dependent live check required. |
| 51220 | NumericExact field joined to RAW by all three coordinates **and ordinal** | Sidecar is the exact decimal conversion of the same field | Wrong field correlation, NULL, or mismatch | The prior missing ordinal was corrected. Static scope check passes; target-dependent live check required. |
| 51221 | Historical disposition in `InvalidNumeric` / `UnverifiedLocaleNumeric` | Ambiguous numeric-looking text must fail closed | False-positive classifier or unapproved locale | Source replay found 43,309 historical false positives: 43,213 `.` placeholders and 96 FZ 27.9 date labels; the narrow classifier correction preserves the guard for genuine cases. |
| 51225 | Numeric lexical integer/fraction capacity versus `DECIMAL(38,17)` | No rounding/truncation | Genuine unrepresentable numeric | Source audit maximums are within the target; live SQL diagnostic must confirm. |
| 51222 | Analytical row role and additive flag, excluding FZ 27.13 | Totals/subtotals are non-additive | Double-counting promotion | Depends on target rows; not currently evaluable. |
| 51223 | RAW totals rechecked during transaction | RAW is unchanged during migration | Concurrent/source mutation | Predicate is explicit; target transaction/live check required. |
| 51226 | Unique indexes on the observation target | Only approved source-coordinate key | Unapproved natural key | Depends on target catalog; not currently evaluable. |
| 51227 | Worksheet ordinal to analytical grain mapping | Approved grain mapping | Wrong grain assignment | Depends on target rows; not currently evaluable. |
| 51228 | Source version, file hash, reference date, evidence coordinate | Version/lineage evidence preserved | Wrong source mapping | Depends on target rows; not currently evaluable. |
| 51229 | Grouped observation and field-occurrence coordinates | No duplicate source coordinates | Duplicate promotion | Primary keys already provide a database constraint; post-insert guard remains required. |
| 51224 | `sys.foreign_keys.is_disabled/is_not_trusted` | All four lineage FKs are trusted/enabled | Untrusted or disabled FK | Commit created the target objects; the post-commit validator still requires live evidence. |
| bare `THROW` | Catch block after rollback attempt | Error is not hidden | Unknown transaction outcome | The catch rethrows after `ROLLBACK`; the failed deployment log is preserved. |

## Numeric guard correction

The old classifier treated every nonempty value made only of digits, signs,
and periods as numeric-like. Two approved source conventions exposed the
problem:

- A literal `.` occurs 43,213 times in FZ 27.16/FZ 27.17 numeric positions.
  It is preserved as `Text`; it is not converted to zero or a decimal.
- FZ 27.9 `col_b` contains 96 historical labels such as `01.01.2026`.
  Their periods are date separators. They are preserved as `Text` using an
  explicit style-104 date check for classification only.

The migration still raises 51221 for a genuine malformed numeric-like value
such as `1.2.3`, and for comma-bearing values such as `1,2` until a reviewed
locale interpretation exists. It still raises 51225 for a value that would
require rounding or truncation to fit `DECIMAL(38,17)`.

The complete read-only numeric report is
[`05_diagnose_kba_numeric_lexical_precision.sql`](../sql/kba_validation/05_diagnose_kba_numeric_lexical_precision.sql).
The earlier 51220 diagnostic remains historical evidence and is not replaced.

## Historical verification state

The earlier static review used `ws2025\CodexSandboxOffline`, not the approved
`ws2025\saeed`; its pending state is historical. The exact approved command is documented in
[`kba-postcommit-validation-20261206.md`](../reports/kba-postcommit-validation-20261206.md)
and the final live evidence is linked in the completion record below.

Historical status: **`REVIEW_REQUIRED`**. This status applied to the earlier
pre-commit and post-commit review state and remains retained as historical
evidence. Final status: **`KBA_TECHNICAL_SEPARATION_COMPLETE`**. The historical
review was resolved by the successful approved-identity independent live
validation recorded in the completion section below.

## Validator guard audit — post-commit review

The validator's 51310 predicate omitted
`f.SourceColumnOrdinal = v.SourceColumnOrdinal`, while the final committed
migration's 51220 predicate includes it. This is the exact cause of the
post-commit false-positive failure. Validator 51312 had the same proven
missing-ordinal pattern and was corrected with the same strict correlation.
The full independent read-only diagnostic is
[`06_diagnose_kba_postcommit_numeric.sql`](../sql/kba_validation/06_diagnose_kba_postcommit_numeric.sql).
Its complete mismatch counts and source-coordinate examples remain pending
approved-identity execution in that historical review. The later final
approved-identity result is recorded in the completion section below.

The related static regression failure was confirmed to be test-only: the test
uppercased the validator text but searched for a mixed-case,
whitespace-sensitive literal. The corrected test strips comments, isolates the
executable `THROW 51310` guard, and matches
`f.SourceColumnOrdinal = v.SourceColumnOrdinal` case-insensitively with
whitespace tolerance. It still fails when that predicate is absent, so a
comment or unrelated SQL cannot satisfy the guard check. No migration or live
SQL validation was executed; focused and full unittest results remain pending
because Python was inaccessible in that earlier environment.

That pending statement is historical evidence from the earlier review. The
current correction run has Python unittest results of `25/25` focused and
`223/223` full-suite PASS. ScriptDom also parsed the changed validator, the
post-commit diagnostic, and the committed migration with zero errors. These
checks were offline/static only; the approved-identity live result is recorded
below.

## Validator runtime defect correction - 2026-12-06 UTC

The post-commit validator review found and corrected two additional runtime
defects. The `51318` guard previously evaluated
`CONVERT(tinyint, sw.WorksheetOrdinal - 3)`, which overflows for metadata
worksheets 1 and 2. It now uses `CONVERT(int, o.Fz27Number)` versus
`CONVERT(int, sw.WorksheetOrdinal) - CONVERT(int, 3)` and explicitly rejects
ordinals other than `4..15` and `17..20`. This preserves the complete grain
mapping and the existing `THROW 51318`; it does not hide unexpected rows by
filtering them from the check.

The entire validator is now inside `BEGIN TRY` / `BEGIN CATCH`, and the catch
rethrows with bare `THROW`. This closes the historical false-success path in
which Msg 220 and SQLCMD exit code 1 were followed by a printed PASS row.
The original output is preserved and remains historical failure evidence.

The post-commit numeric diagnostic's `TypedFz27Number` alias is now projected
from the real committed `dbo.KbaFz27Observation.Fz27Number` column through
`TypedFields` and `FieldEvidence` into `EvidenceFlags`; its matching worksheet
arithmetic was also widened to `INT`. No committed table or physical column
was changed.

The static syntax, alias-resolution, and regression results in this section
are historical review evidence. The approved-identity live result is recorded
below.

The cross-file narrowing audit finds no remaining worksheet-ordinal narrowing
in `sql/kba_validation`. The only remaining textual occurrence is the
`CONVERT(tinyint, sw.WorksheetOrdinal - 3)` expression in the already-committed
migration; it was intentionally left untouched and is not executed by this
post-commit review.

## Final guard disposition - 2026-12-06 UTC

The final guard disposition is **`KBA_TECHNICAL_SEPARATION_COMPLETE`**.
The committed deployment report is
[`kba-typed-migration-20261206T203828Z.json`](../reports/kba-typed-migration-20261206T203828Z.json),
and the final live evidence prefix is
`kba-live-final-20261206T212136Z`.

The independent validator stored at
[`kba-live-final-20261206T212136Z.INDEPENDENT_VALIDATION.stdout.txt`](../reports/kba-live-final-20261206T212136Z.INDEPENDENT_VALIDATION.stdout.txt)
reports:

```text
KBA_TYPED_VALIDATION 62181 61173 450990 61193 917895 0 0 0 0 0 PASS
```

The final numeric diagnostic stored at
[`kba-live-final-20261206T212136Z.NUMERIC_DIAGNOSTIC.stdout.txt`](../reports/kba-live-final-20261206T212136Z.NUMERIC_DIAGNOSTIC.stdout.txt)
reports 356,745 `NumericExact` occurrences and zero actual mismatches in
precision, classification, independent parsing, typed-field coverage,
NULL/sidecar values, target metadata, worksheet mapping, row lineage, source
column position/presence, source text, source version, suppression
disposition, and unexpected typed occurrences. It reports 356,745
`Historical51310UncorrelatedJoinFalsePositive` rows separately. That category
is the known historical missing-ordinal join defect and is not a data-loss
finding.

The source and typed contracts remain unchanged: `SourceValueText` is the
canonical source lexeme; `NumericValue` is only an exact
`DECIMAL(38,17)` sidecar for the same `NumericExact` field occurrence; and
the versioned source-file, worksheet, row, and column coordinates define
lineage. No SQL migration was rerun and no database write was performed for
this documentation closeout.
