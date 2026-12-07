# KBA numeric sidecar failure and correction report

Review date: 2026-12-06 UTC  
Status: **`HISTORICAL_ROOT_CAUSE_EVIDENCE`**; superseded by
[`kba-postcommit-validation-20261206.md`](kba-postcommit-validation-20261206.md),
which records **`KBA_TECHNICAL_SEPARATION_COMPLETE`**.

## 1. Exact failing SQL condition

The reported deployment failure is `Msg 51220` from
`sql/migrations/20261201_02_create_kba_typed_model.sql`, lines 717-733:

```sql
WHERE f.SourceValueDisposition = 'NumericExact'
  AND (v.SourceValueText IS NULL
    OR TRY_CONVERT(decimal(38,17), v.SourceValueText) IS NULL
    OR f.NumericValue <> TRY_CONVERT(decimal(38,17), v.SourceValueText))
```

The sidecar insert immediately before it assigns `NumericValue` with the same
`TRY_CONVERT(decimal(38,17), v.SourceValueText)` expression. The migration
also has separate guards: 51219 for binary source-text loss, 51221 for
unverified comma-bearing locale values, and 51225 for lexical precision or
scale exceeding `DECIMAL(38,17)`.

## 2. Is the root cause proven?

Yes, the source-level defect is proven. The historical 51220 query
`CROSS APPLY`-expanded all 15 RAW fields but did not correlate
`f.SourceColumnOrdinal` with `v.SourceColumnOrdinal`. A NumericExact field
could therefore be compared with an unrelated NULL or other field from the
same source row. The exact triggering source coordinate and live count are
not available in the repository yet.

## 3. Smallest correction

The migration now adds:

```sql
AND f.SourceColumnOrdinal = v.SourceColumnOrdinal
```

to the 51220 predicate. This preserves the existing numeric classifier,
`DECIMAL(38,17)` conversion, NULL semantics, precision checks, and THROW
51220. No RAW value, target type, rounding rule, or suppression rule changed.
The migration was not retried.

## 4. Diagnostic added

[`03_diagnose_kba_numeric_sidecars.sql`](../sql/kba_validation/03_diagnose_kba_numeric_sidecars.sql)
reproduces the approved 60-worksheet semantic selection, 15-field RAW
unpivot, numeric classifier, `DECIMAL(38,17)` conversion, target text cast,
and all three 51220 OR terms. It also reproduces the historical uncorrelated
field join and reports `ComparedFieldOrdinal` so the source-level defect is
auditable. It returns the complete mismatch count,
grouped violation counts, and coordinate-level details including original
text, UTF-16 byte length, hex representation, eligibility, parsed value,
target precision/scale, violation, and explanation. It is read-only and reads
only RAW and control objects.

The diagnostic also checks source-version mapping, worksheet mapping, RAW
presence-mask semantics, locale separators, lexical precision, and target
text truncation. These are reported as evidence; no business rule is changed.

## 5. Rollback-state check added

[`04_verify_kba_rollback_state.sql`](../sql/kba_validation/04_verify_kba_rollback_state.sql)
checks both `dbo.KbaFz27Observation` and `dbo.KbaFz27FieldOccurrence` without
modifying the database. It reports object existence, persisted row counts,
and `PASS_ROLLBACK_ABSENT` only when both objects are absent.

## 6. Approved counts and preserved source evidence

- Approved observations: **61,193**.
- Approved field occurrences: **917,895**.
- Original RAW source text and source coordinates: unchanged by this review.
- Historical deployment logs, including the 51220 stdout/stderr, preserved.
- Existing post-failure validation reported that the two target objects were
  not both present; it did not establish the exact rollback object state.
- No production data was modified.

## 7. Files changed

- `sql/kba_validation/03_diagnose_kba_numeric_sidecars.sql`
- `sql/kba_validation/04_verify_kba_rollback_state.sql`
- `docs/kba-numeric-sidecar-diagnostic.md`
- `docs/kba-typed-model-separation.md`
- `tests/test_kba_numeric_validation_static.py`
- `sql/migrations/20261201_02_create_kba_typed_model.sql` (ordinal-correlation
  correction only)
- This report.

## 8. Tests and actual results

The new tests are offline/static `unittest` guards. The actual checks for this
review were:

- Microsoft SQL Server ScriptDom `TSql170Parser`: **PASS**, zero syntax errors
  for the new diagnostic, rollback check, and unchanged migration.
- PowerShell static-equivalent safety/contract checks: **PASS**; 3 source
  mappings, 60 worksheet mappings, zero write statements, zero `EXEC` lines,
  and zero target-table references in the diagnostic.
- Focused `python -m unittest tests.test_kba_numeric_validation_static -v`:
  **NOT EXECUTED** because `python.exe` is inaccessible in this environment.
- Full `python -m unittest discover -s tests -p 'test_*.py' -v`:
  **NOT EXECUTED** for the same environment limitation.

The live SQL diagnostic, rollback check, migration, and production data were
not executed by this review. The approved live diagnostic command is in
[`kba-numeric-sidecar-diagnostic.md`](../docs/kba-numeric-sidecar-diagnostic.md).

## 9. Remaining blockers

1. Run the numeric diagnostic as `ws2025\saeed` and preserve its timestamped
   stdout, stderr, and JSON metadata report.
2. Run the rollback-state check as `ws2025\saeed`; do not infer object absence
   from the rollback message alone.
3. Review every mismatch and only then decide whether a smallest justified
   migration correction exists.
4. At the time of this historical report, do not mark KBA deployment complete;
   its status was **`REVIEW_REQUIRED`**. The report is retained as root-cause
   evidence and is superseded by the final post-commit closeout.
