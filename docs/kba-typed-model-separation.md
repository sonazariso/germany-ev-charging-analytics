# KBA FZ27 typed-model separation

Status: **`KBA_TECHNICAL_SEPARATION_COMPLETE`**. The KBA migration committed
under the approved identity, and the final approved-identity independent
validation completed with `PASS` and zero genuine mismatch categories.

The source-side analytical separation and fail-closed SQL migration are
complete. The committed model contains 61,193 observations and 917,895 typed
field occurrences. The final evidence is read-only validation evidence; this
documentation closeout does not rerun SQL or modify the database.

## Approved source and reused evidence

The three approved source versions are present under
`C:\PowerBI\EVChargingRaw\kba\` and their SHA-256 values match the control
contract:

| SourceFileId | Workbook | SHA-256 | Source evidence date |
|---:|---|---|---|
| 2 | `fz27_202601.xlsx` | `29ab2eaa178a1c6a3463d5cad707fee1e762241304ae6bb08c29702d6e6aea31` | `1. Januar 2026` |
| 3 | `fz27_202604.xlsx` | `28fffaa7d2f21ede6d7f6988a717b749b759a308755c472df4d391c73a0653e7` | `1. April 2026` |
| 4 | `fz27_202607.xlsx` | `d6a26702fa6f8358cc5f0e15e88c04ac6c36527be404058674138dd9571bc803` | `1. Juli 2026` |

The existing verified XLSX-to-RAW evidence was reused; the original import was
not rerun. It proves 20 worksheets per workbook, 62,181 retained KBA rows,
61,173 reader-classified `Data` rows, 450,990 populated cells, unique source
coordinates, exact source hashes, presence masks, row hashes, and complete
control/RAW lineage. The regenerated source audit is
[`reports/kba-analytical-source-inventory-20261201T173216Z.json`](../reports/kba-analytical-source-inventory-20261201T173216Z.json),
and the independent semantic-row closure is documented in
[`docs/kba-semantic-row-audit-20261201.md`](kba-semantic-row-audit-20261201.md)
with evidence at
[`reports/kba-semantic-reconciliation-20261201T173558Z.json`](../reports/kba-semantic-reconciliation-20261201T173558Z.json).

## One-pass source inventory

The new read-only audit streamed all 60 worksheets and verified the three
workbook hashes before and after parsing.

| Result | Count |
|---|---:|
| Workbooks | 3 |
| Worksheets audited | 60 |
| Retained RAW rows | 62,181 |
| Reader `Data` rows | 61,173 |
| Semantically promoted rows | 61,193 |
| Populated cells | 450,990 |
| Explicit empty strings | 9 |
| Suppression-marker occurrences in promoted rows | 11,155 |
| Positional source fields | 15 (`col_a`–`col_o`) |
| Promoted field occurrences | 917,895 (`61,193 × 15`) |

`Deckblatt`, `Impressum`, and `Inhaltsverzeichnis` were inspected and remain
RAW-only metadata. FZ 27.13 was inspected and remains RAW-only because its five
populated cells are chart/diagram artifacts rather than a statistical table.
This is why the promoted row count is not the same as the reader `Data` count.

The audit records source row numbers, row-kind counts, header hierarchy, title
evidence, per-position domains, NULL/empty-string frequencies, duplicate
candidate counts, exact UTF-16 capacities, suppression markers, and numeric
lexical precision for every source version and worksheet. The independent
closure records exact inclusion/exclusion status by source row kind, every
worksheet delta, every selected source coordinate, and the actual FZ 27.13
chart-only structure. Layout drift is retained in the report: FZ 27.8,
FZ 27.9, FZ 27.11, FZ 27.12, FZ 27.14, FZ 27.16, and FZ 27.17 change row counts
between snapshots while their semantic boundaries remain independently
verified.

## Verified statistical grains

The model does not merge unlike worksheets or impose source natural keys.
`KbaFz27Observation.AnalyticalGrainCode` records the verified worksheet family:

| Worksheets | Grain | Treatment of source totals |
|---|---|---|
| FZ 27.1–27.7 | `StateVehicle` | State/category observations, source subtotals, and Germany totals retained with row roles |
| FZ 27.8–27.10 | `NationalVehicle` | Vehicle-class, quarter, and segment rows; national source rows retained as non-additive when identified |
| FZ 27.11–27.12 | `BrandVehicle` | Brand observations and source-specific change measures |
| FZ 27.14 | `ModelVehicle` | Model-series observations and the `Alternativer Antrieb insgesamt` source total |
| FZ 27.15 | `DistrictVehicle` | Registration-district observations |
| FZ 27.16 | `PostalCodeVehicle` | Postal-code observations |
| FZ 27.17 | `MunicipalityVehicle` | Municipality observations nested under district and state text |

Source rows are not re-aggregated across worksheets, versions, or hierarchy
levels. `Observation`, `SourceSubtotal`, and `SourceTotal` are explicit row
roles; only `Observation` is marked `IsAdditiveComponent=1`. This retains the
publisher's totals without making them additive facts alongside their
components.

## Minimal target model

The migration creates only two tables:

1. `dbo.KbaFz27Observation` — one row per semantically promoted source row,
   keyed by `(SourceFileId, SourceWorksheetId, SourceRowNumber)`. It preserves
   source version, filename, SHA-256, worksheet identity, source coordinate,
   row kind, row hash, presence mask, verified reference date, analytical grain,
   and additive/source-total role.

2. `dbo.KbaFz27FieldOccurrence` — exactly 15 rows for every observation,
   keyed by `(SourceFileId, SourceWorksheetId, SourceRowNumber,
   SourceColumnOrdinal)`. It preserves each original source value, including
   NULL, empty string, leading zeros, trailing spaces, Unicode, and suppression
   markers. It also records an explicit disposition and an exact numeric
   sidecar where the source lexeme is independently safe to convert.

This avoids a separate table per worksheet and avoids duplicating statistical
facts. The field-occurrence table is a source-only lineage/typing sidecar; its
`NumericValue` never replaces `SourceValueText`.

## Exact type policy

- Text uses Unicode `NVARCHAR` with `Latin1_General_100_BIN2` comparisons.
- The target field-occurrence text capacity is `nvarchar(39)`, based on the
  observed maximum of 78 UTF-16 bytes across promoted positions. The migration
  separately gates the exact per-position maxima: 1, 39, 34, 36, 39, 8, 18,
  18, 18, 19, 8, 19, 8, 8, and 6 characters for `col_a`–`col_o`.
- Numeric sidecars use `DECIMAL(38,17)`. The migration rejects unverified
  locale comma lexemes, invalid numeric lexemes, overflow, and more than 17
  fractional digits. No FLOAT, REAL, rounding, tolerance, or source-text
  replacement is used.
- `-`, `–`, `—`, and `...` remain exact source text with disposition
  `Suppressed`; they are never converted to zero or NULL.
- Source identifiers, postal codes, statistical codes, and other categorical
  values remain text even when a comparison-only numeric sidecar exists.

## Complete source-to-target disposition

Every promoted field occurrence has one of these dispositions:

| Disposition | Meaning |
|---|---|
| `NULL` | Missing source position; the presence mask is also preserved |
| `EmptyString` | Explicit empty source string; not changed to NULL |
| `Suppressed` | Exact source suppression marker |
| `NumericExact` | Exact `DECIMAL(38,17)` sidecar with original text retained |
| `Text` | Exact source text that is not independently numeric |
| `InvalidNumeric` / `UnverifiedLocaleNumeric` | Fail-closed review states; the migration refuses to commit either |

The 15 positional columns are mapped by worksheet-specific header hierarchy in
the inventory report. Original German headers remain in RAW and in the audit
evidence; the analytical grain table records which worksheet-specific mapping
applies. Introductory rows and FZ 27.13 are explicitly documented as RAW-only,
not silently omitted.

## Keys, lineage, and validation

No unverified business key is promoted. The only required uniqueness is the
verified source coordinate, plus one field occurrence per coordinate and
position. Foreign keys are checked and trusted:

- observation → `ctl.SourceFiles`;
- observation → `ctl.SourceWorksheets`;
- observation → `raw.KbaRows` at the exact source coordinate;
- field occurrence → observation.

The migration validates database/server identity, all three source hashes and
original locations, all 60 worksheet names/ordinals/kinds/boundaries/counts,
RAW populated-cell counts, header anchors, source-date title evidence, source
coordinates, row hashes, presence masks, exact text capacities, semantic row
boundaries, numeric precision, object collisions, target counts, source-text
binary equality, additive-role separation, and FK trust before commit. Any
failure throws and rolls back.

The read-only validator is
[`sql/kba_validation/01_validate_kba_typed_model.sql`](../sql/kba_validation/01_validate_kba_typed_model.sql).
The approved-identity runner is
[`tools/run_kba_typed_model.ps1`](../tools/run_kba_typed_model.ps1).

## Runtime status and limitations

The approved deployment was committed as `ws2025\saeed` on
`lpc:.\SQLEXPRESS` in `GermanyEVCharging`. The final independent validator
reported the expected RAW and typed counts, zero source-text mismatches, zero
numeric conversion failures, zero invalid foreign keys, zero duplicate keys,
and `PASS`. The final numeric diagnostic independently reported zero actual
precision, classification, parse, sidecar, lineage, source-text, presence,
version, suppression, and unexpected-occurrence mismatches.

The exact command for approved execution is:

```powershell
& 'C:\PowerBI\GermanyEVCharging\tools\run_kba_typed_model.ps1'
```

It connects to `lpc:.\SQLEXPRESS` with Windows integrated authentication,
`-C`, `-b`, `-y 0`, and `-Y 0`, and captures stdout/stderr separately. The
runner must be executed as `ws2025\saeed`; it does not bypass that gate.

No BBSR validation was rerun. Original Excel files, RAW, control tables, BBSR,
BNetzA, credentials, and database settings were not changed by this closeout.

## KBA migration syntax correction and retry candidate - 2026-12-06 UTC

The approved-identity retry attempt on 2026-12-06 reached SQL Server and failed
before target-table creation with `Msg 156, Level 15, State 2, Line 71:
Incorrect syntax near the keyword 'CONSTRAINT'.` The reported SQL batch line is
the physical line in this no-`GO` batch: line 71 is the named constraint in the
`@ExpectedWorksheets` table-variable declaration. SQL Server table-variable
definitions support the inline `PRIMARY KEY` form, but do not support a named
table-level `CONSTRAINT` declaration there, as documented in Microsoft's
[`table` Transact-SQL reference](https://learn.microsoft.com/en-us/sql/t-sql/data-types/table-transact-sql?view=sql-server-ver17).
The target-table constraint syntax was not the cause and was not redesigned.

The minimum correction was to replace:

```sql
CONSTRAINT PK_ExpectedKbaWorksheets PRIMARY KEY (SourceFileId, WorksheetOrdinal)
```

with:

```sql
PRIMARY KEY (SourceFileId, WorksheetOrdinal)
```

All target table designs, constraint declarations, source classifications,
lineage checks, binary comparisons, row-preservation checks, transaction
handling, and approved identity/sqlcmd runner options remain unchanged. The
previous failed-attempt evidence is preserved at
[`kba-typed-migration-20261206T183715Z.json`](../reports/kba-typed-migration-20261206T183715Z.json),
[`kba-typed-migration-20261206T183715Z.stderr.txt`](../reports/kba-typed-migration-20261206T183715Z.stderr.txt),
[`kba-typed-migration-20261206T184038Z.json`](../reports/kba-typed-migration-20261206T184038Z.json),
and [`kba-typed-migration-20261206T184038Z.stdout.txt`](../reports/kba-typed-migration-20261206T184038Z.stdout.txt);
none was overwritten.

The offline static review is covered by
[`tests/test_kba_typed_model_static.py`](../tests/test_kba_typed_model_static.py).
It checks the table-variable grammar defect, both target designs and keys,
60-worksheet inventory, the 61,193/917,895 row contracts, binary text
comparisons, RAW/control write isolation, transaction rollback structure, and
the runner's `-b -y 0 -Y 0` compatibility contract. The installed
`Microsoft.SqlServer.TransactSql.ScriptDom.TSql170Parser` parsed the corrected
script in memory with zero errors; parsing a synthetic pre-fix copy reproduced
one line-71 `CONSTRAINT` error. No SQL statement was executed, and no database
or source data was changed. The complete review record is
[`kba-typed-migration-static-review-20261206T185235Z.json`](../reports/kba-typed-migration-static-review-20261206T185235Z.json).

This correction was a deployment candidate only. It did not claim production
completion. The later column-resolution review below supersedes its handoff
status; an approved operator must still run the existing runner and then the
read-only typed-model validator.

## KBA column-resolution correction and comprehensive SQL review - 2026-12-06 UTC

The approved-identity attempt reached SQL Server and failed before target-table
creation with `Msg 207, Level 16, State 1, Line 526: Invalid column name
'SourceVersionCode'.` The preserved failed-deployment record is
[`kba-typed-migration-20261206T185733Z.json`](../reports/kba-typed-migration-20261206T185733Z.json),
with the server output in
[`kba-typed-migration-20261206T185733Z.stdout.txt`](../reports/kba-typed-migration-20261206T185733Z.stdout.txt).
The earlier `Msg 156` table-variable syntax failure remains preserved above and
was not overwritten.

The exact root cause was alias scope, not a missing database column. In the
observation INSERT, `@ExpectedSources` is aliased as `s` and
`@ExpectedWorksheets` is aliased as `e`. `SourceVersionCode` is declared only
by `@ExpectedSources`; `@ExpectedWorksheets` has no such column. The correction
is therefore the single projection change from `e.SourceVersionCode` to
`s.SourceVersionCode`. No RAW/control column was added and the two-table model
was not redesigned. The value remains the approved derived source-version
contract; it is not fabricated from a RAW value.

The complete migration was reviewed against the repository's actual
`ctl.SourceFiles`, `ctl.SourceFileLocations`, `ctl.SourceFileHashes`,
`ctl.SourceWorksheets`, and `raw.KbaRows` definitions in
[`sql/01_create_raw_schema.sql`](../sql/01_create_raw_schema.sql), plus both
new target-table declarations and all table-variable, APPLY, CTE, INSERT,
JOIN, WHERE, GROUP BY, HAVING, ORDER BY, constraint, foreign-key, and
post-insert validation scopes. The qualified-column regression audit now
rejects the old `e.SourceVersionCode` projection and checks every recognized
qualified reference against its declared repository scope. The audit found no
additional invalid columns, unsupported table-variable constraints, invalid
foreign-key targets, INSERT projection/count mismatch, collation conflict,
or RAW/control write.

Validation is explicitly separated:

- **A - T-SQL syntax:** the corrected migration parses with zero
  `TSql170Parser` errors in memory. A synthetic pre-fix alias copy also parsed
  with zero errors, demonstrating why syntax parsing alone missed this defect;
  no migration SQL was executed.
- **B - SQL name/metadata resolution:** the repository-schema and alias-scope
  audit passes, including the exact `SourceVersionCode` failure guard. A live
  name-resolution execution was not claimed.
- **C - runtime data validation:** not executed. The planned analytical counts
  remain 61,193 observations and 917,895 field occurrences; RAW and control
  data remain unchanged by this review.

The installed `TSql170Parser` reports zero errors, and the independent
PowerShell implementation of the repository-schema/alias audit scanned 556
qualified references with zero recognized scope errors. The required Python
commands could not run because the environment exposes only nonfunctional
Windows App execution aliases for `python.exe`/`py.exe`; no Python runtime was
found. Remaining risks therefore include rerunning the focused KBA and shared
regression suites in a Python-enabled environment, followed by approved live
deployment and the read-only post-deployment validator. SQL Server must still
resolve the live catalog and validate the preserved source counts, hashes,
text, precision, foreign keys, and row-level lineage under the approved
identity. The next approved deployment command remains:

```powershell
& 'C:\PowerBI\GermanyEVCharging\tools\run_kba_typed_model.ps1'
```

This historical review status was `REVIEW_REQUIRED`; it did not claim
deployment success. The later completion record supersedes it.

## KBA Msg 51211 header validation correction - 2026-12-06 UTC

The subsequent read-only comparison isolated the reported `Msg 51211` to one
header anchor. The migration keyed `@ExpectedHeaders` only by worksheet ordinal
and applied `Fahrzeugklasse` to `FZ 27.8` in all three source versions. The
source inventory records the approved January and April values as
`Fahrzeugklasse`, but the approved July workbook records `Fahrzeugart` at row 8,
column B. The source audit therefore proves a version-specific source spelling,
not a damaged RAW value or a bad row/column coordinate.

| SourceFileId | Version | Worksheet | Source row | Column | Previous expected | Actual | UTF-16 bytes | Row-kind evidence |
|---:|---|---|---:|---:|---|---|---:|---|
| 4 | `2026-07` | `FZ 27.8` | 8 | 2 | `Fahrzeugklasse` | `Fahrzeugart` | 28 vs 22 | `Subtotal` by the existing source-reader classification |

The exact historical mismatch count is **1** across 3 source versions and 60
worksheets (48 approved tabular header anchors; FZ 27.13 is chart-only).
January and April remain
`Fahrzeugklasse`; July is `Fahrzeugart`. The primary header position remains
`row=8;column=2` in both the expected and actual evidence. There is no detected
wrong row, wrong column, Unicode-normalization, whitespace, NULL/empty-string,
worksheet, or source-version join error.

The smallest correction was applied to
[`20261201_02_create_kba_typed_model.sql`](../sql/migrations/20261201_02_create_kba_typed_model.sql):
the header contract now includes `SourceFileId`, records the 48 version-aware
header anchors, and compares the declared header column with an exact binary
Unicode comparison. Counts, source values, semantic inclusion rules, and the
two-table target model were not changed. The read-only diagnostic is
[`02_diagnose_kba_header_validation.sql`](../sql/kba_validation/02_diagnose_kba_header_validation.sql),
and the audit-derived evidence is preserved in
[`kba-header-mismatch-20261206T192419Z.json`](../reports/kba-header-mismatch-20261206T192419Z.json).

Regression results are PASS: the focused KBA suite ran 12 tests with zero
failures, the full unittest suite ran 206 tests with zero failures, and
Microsoft SQL Server ScriptDom reported zero syntax errors for both the
migration and the diagnostic. The tests were offline/static; no migration SQL
was executed.

The runner remains migration-only: it captures stdout/stderr and exits with
the SQL process code; it does not invoke post-deployment validation after a
failure. The migration remains unexecuted and no deployment success is
claimed. The live diagnostic still requires the approved `ws2025\saeed`
identity to populate the generated `SourceWorksheetId` and confirm the live
RAW row kind before retry.

## KBA validation test-only case-sensitive false positive - 2026-12-06 UTC

The focused regression `test_candidate_key_and_negative_case_contracts_are_explicit`
initially failed before any SQL execution because it uppercased the validator
text and then searched for a mixed-case, whitespace-sensitive literal. The
executable `51310` numeric-sidecar guard did contain the required predicate as
`F.SOURCECOLUMNORDINAL = V.SOURCECOLUMNORDINAL`; this was a test-only false
positive, not a missing SQL predicate.

The test now strips SQL comments, isolates the executable `IF EXISTS` guard
ending in `THROW 51310`, and checks the predicate case-insensitively while
allowing harmless whitespace around the aliases, column references, and
operator. A missing predicate still fails the assertion, and a comment cannot
satisfy it. This correction changed only the regression test; no migration SQL,
RAW/CTL table, or committed KBA data was modified, and no migration was
executed.

Python was not accessible in the earlier environment because the available
Windows Python aliases could not be launched. Focused and full unittest
results and live post-commit SQL validation were pending at that historical
point; the later completion record supersedes it.

## KBA numeric sidecar failure - 2026-12-06 UTC

The approved deployment attempt at `ws2025\SQLEXPRESS` reported and rolled
back with `Msg 51220`:

```text
KBA numeric sidecar conversion is missing, invalid, or precision-changing.
```

The exact condition is the `EXISTS` query at migration lines 717-733. For a
field occurrence whose disposition is `NumericExact`, it raises 51220 when
the corresponding RAW text is NULL, `TRY_CONVERT(decimal(38,17), RAW text)`
is NULL, or the stored `NumericValue` differs from that same conversion.
The insert at lines 617-623 assigns `NumericValue` with that same
`TRY_CONVERT(decimal(38,17), v.SourceValueText)` expression. The proven defect
was that the 51220 validation expanded all 15 RAW fields but omitted
`f.SourceColumnOrdinal = v.SourceColumnOrdinal`; a numeric field could be
compared with an unrelated NULL or other field in the same row. The smallest
correction adds that exact ordinal correlation. The triggering source
coordinate still requires live diagnostic output.

The read-only reproduction is
[`03_diagnose_kba_numeric_sidecars.sql`](../sql/kba_validation/03_diagnose_kba_numeric_sidecars.sql).
It uses the approved source IDs, version mapping, 60 worksheet boundaries,
15 RAW fields, exact migration classifier, target `DECIMAL(38,17)` metadata,
and the three 51220 OR terms. It also reports the separate 51219 text-loss,
51221 locale, 51225 lexical precision, source-presence, worksheet-mapping,
and source-version-mapping conditions without modifying RAW or ctl.
The diagnostic retains the historical uncorrelated predicate so the failed
condition can be counted separately from the corrected predicate.

The separate read-only rollback check is
[`04_verify_kba_rollback_state.sql`](../sql/kba_validation/04_verify_kba_rollback_state.sql).
Until that check is run under the approved identity, the absence of target
objects is not claimed from the rollback message alone. Observations remain
61193 and field occurrences remain 917895 as approved target counts; the
existing post-failure validator only reported that the two target objects were
not both present, so the exact object state still requires the new check.

The historical status was **`REVIEW_REQUIRED`**. The later committed and
validated state is recorded in the final completion record below; the
migration must not be retried.

## KBA post-commit independent validation review - 2026-12-06 UTC

The production KBA migration is now **`COMMITTED`**. The preserved deployment
report confirms 61,193 observation rows and 917,895 field-occurrence rows.
The independent post-commit validator failed with `Msg 51310` at its numeric
sidecar predicate. The exact false-positive root cause was a missing
`f.SourceColumnOrdinal = v.SourceColumnOrdinal` correlation while the
validator expanded all 15 RAW fields. The final migration already contains
that ordinal correlation in its 51220 guard.

The smallest validator correction adds the missing ordinal predicate and keeps
the existing NULL, `TRY_CONVERT(decimal(38,17))`, and exact inequality checks.
The same proven missing-ordinal pattern was corrected in the validator's
51312 suppression-marker guard. No migration, rollback, table DDL, RAW/CTL
write, or committed typed-data write was performed by this review.

The new SELECT-only diagnostic is
[`06_diagnose_kba_postcommit_numeric.sql`](../sql/kba_validation/06_diagnose_kba_postcommit_numeric.sql).
It independently compares both directions using the full source coordinate,
preserves NULL/empty/Unicode/binary semantics, reports numeric eligibility and
exact decimal sidecars, and emits complete zero-inclusive failure-category,
source-version, worksheet, and representative-detail results.

No successful live run of the new diagnostic was available at that historical
review point; the sandbox SQLCMD attempt failed before connection because the
identity was not approved. The resulting status was
**`POST_COMMIT_VALIDATION_REVIEW_REQUIRED`**. The later approved-identity
diagnostic and validator outputs supersede that pending state and are recorded
in the final completion record below. Do not rerun the migration.

## KBA Msg 51221 lexical correction - 2026-12-06 UTC

The subsequent deployment attempt reached the numeric lexical guard and
rolled back with `Msg 51221`. The complete source replay of the approved
three workbooks and 60 worksheets evaluated 917,895 field occurrences. The
historical classifier produced 43,309 failures: 43,213 literal `.` source
placeholders and 96 FZ 27.9 `col_b` date labels. No comma-locale candidates
were found.

The root cause was a false-positive SQL classifier, not an unrepresentable
numeric value. The classifier treated every nonempty value made only of
digits, signs, and periods as a numeric candidate. The migration now keeps
the literal period and the explicitly mapped `dd.mm.yyyy` FZ 27.9 labels as
`Text`, with their original bytes unchanged. The guard remains fail-closed for
genuine malformed numeric-like text, unapproved comma locale semantics, and
precision that would require rounding. `DECIMAL(38,17)` remains unchanged.

The new read-only diagnostic is
[`05_diagnose_kba_numeric_lexical_precision.sql`](../sql/kba_validation/05_diagnose_kba_numeric_lexical_precision.sql).
The complete review of all migration guards is
[`kba-migration-guard-audit-20261206.md`](kba-migration-guard-audit-20261206.md),
and the detailed report is
[`kba-numeric-lexical-precision-20261206.md`](../reports/kba-numeric-lexical-precision-20261206.md).

The source replay was read-only. Live SQL diagnostic and rollback verification
remain blocked by the required `ws2025\saeed` identity. This section records
the pre-commit lexical correction; the later committed/post-commit state is
recorded in the review section below.

## KBA post-commit validation runtime defect correction - 2026-12-06 UTC

The remaining validator defects were corrected in the read-only validation
scripts. The committed migration, RAW rows, control tables, source workbooks,
and committed KBA target tables were not changed and the migration was not
rerun.

The `51318` worksheet/grain guard in
[`01_validate_kba_typed_model.sql`](../sql/kba_validation/01_validate_kba_typed_model.sql)
now compares `Fz27Number` and `WorksheetOrdinal - 3` as `INT` values. It also
explicitly rejects every worksheet ordinal outside the approved statistical
set `(4..15,17..20)`, including metadata ordinals 1, 2, and 3 and the chart
ordinal 16. The complete FZ27-to-grain CASE mapping and `THROW 51318` remain
in place; unexpected worksheets are not filtered out.

The validator is now enclosed in SQL Server `TRY/CATCH`, with a bare
`THROW` in the catch block. Consequently a conversion, name-resolution, or
other runtime error exits the batch and cannot be followed by the final
`KBA_TYPED_VALIDATION ... PASS` row. The historical evidence showing Msg 220,
SQLCMD exit code 1, and the incorrectly emitted PASS remains preserved in
[`kba-independent-validation-20261206T210728Z.stdout.txt`](../reports/kba-independent-validation-20261206T210728Z.stdout.txt).

In
[`06_diagnose_kba_postcommit_numeric.sql`](../sql/kba_validation/06_diagnose_kba_postcommit_numeric.sql),
the actual committed `o.Fz27Number` column is projected as the derived alias
`TypedFz27Number` in `TypedFields` and carried through `FieldEvidence` before
`EvidenceFlags` consumes it. Its corresponding worksheet comparison also uses
safe `INT` arithmetic. No physical `TypedFz27Number` column was added.

Regression coverage now includes worksheet ordinals 1, 2, and 3, every valid
statistical ordinal, unexpected ordinal detection, the derived-column
projection chain, and the no-PASS-after-runtime-error control-flow contract.
Focused Python unittest coverage is 25/25 PASS, the full unittest suite is
223/223 PASS, and ScriptDom reports zero parse errors for both changed
validation scripts and the committed migration. At the time of this static
review, live independent validation was pending under `ws2025\saeed`; the
subsequent final evidence below supersedes that pending status. The static
alias audit resolved all 41 distinct `EvidenceFlags` references against
`FieldEvidence`.

## Final completion record - 2026-12-06 UTC

The final technical status is **`KBA_TECHNICAL_SEPARATION_COMPLETE`**.

The exact deployment evidence is
[`kba-typed-migration-20261206T203828Z.json`](../reports/kba-typed-migration-20261206T203828Z.json),
with stdout/stderr at
[`kba-typed-migration-20261206T203828Z.stdout.txt`](../reports/kba-typed-migration-20261206T203828Z.stdout.txt)
and
[`kba-typed-migration-20261206T203828Z.stderr.txt`](../reports/kba-typed-migration-20261206T203828Z.stderr.txt).
The JSON records `COMMITTED`, `ws2025\saeed`, database
`GermanyEVCharging`, and process exit code `0`. Its committed counts are
61,193 observations and 917,895 field occurrences.

The final approved-identity evidence is the
[`kba-live-final-20261206T212136Z.INDEPENDENT_VALIDATION.stdout.txt`](../reports/kba-live-final-20261206T212136Z.INDEPENDENT_VALIDATION.stdout.txt)
and its empty stderr file, together with the complete
[`kba-live-final-20261206T212136Z.NUMERIC_DIAGNOSTIC.stdout.txt`](../reports/kba-live-final-20261206T212136Z.NUMERIC_DIAGNOSTIC.stdout.txt)
and empty stderr file. The validator line is:

```text
KBA_TYPED_VALIDATION 62181 61173 450990 61193 917895 0 0 0 0 0 PASS
```

The numeric diagnostic reports 356,745 exact numeric occurrences and zero for
every actual mismatch category: precision, classification, independent parse,
missing typed occurrence, NULL/sidecar, target metadata, worksheet mapping,
row lineage, source-column position, source-column presence, source text,
source version, suppression disposition, and unexpected typed occurrence.
It separately reports **356,745 `Historical51310UncorrelatedJoinFalsePositive`**
rows. Those are historical validator false positives caused by the omitted
source-column-ordinal correlation; they are not data defects and are not
included in the actual mismatch totals.

The source text remains canonical in `KbaFz27FieldOccurrence.SourceValueText`.
For `NumericExact` fields only, `NumericValue` is the exact
`DECIMAL(38,17)` conversion of that same source lexeme and retains the source
text beside it. NULL, empty string, suppression markers, categorical values,
and unverified numeric forms are not replaced by a numeric value. The versioned
source-file, worksheet, row, and column coordinates remain the lineage
contract; no claim is made beyond the checks represented by the stored SQL
evidence.

The earlier failed attempts and root causes remain historical evidence. In
particular, the Msg 156 table-variable syntax failure, Msg 207 alias-scope
failure, Msg 51211 version-specific header mismatch, Msg 51220 uncorrelated
numeric-sidecar predicate, Msg 51221 classifier false positives, Msg 51310
validator false positive, and Msg 220 runtime overflow are not overwritten or
reclassified as data defects. See the final handoff and retained-evidence list
in [`reports/kba-postcommit-validation-20261206.md`](../reports/kba-postcommit-validation-20261206.md).

The final prefix contains timestamped stdout/stderr rather than a separate
JSON wrapper for the two read-only live commands. The stored stdout shows the
complete numeric summary and validator `PASS`; both final stderr files are
empty. The task handoff records exit code `0` for both final commands.
