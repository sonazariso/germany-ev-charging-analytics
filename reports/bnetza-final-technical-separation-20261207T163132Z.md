# BNetzA final technical separation report - 2026-12-07 UTC

Final status: `BNETZA_TECHNICAL_SEPARATION_COMPLETE`

This report records the successful approved migration commit and the separate
independent post-commit validation event. It does not authorize a migration
rerun or any downstream staging, Core, or Power BI promotion.

## Source and execution identity

- Source: `C:\PowerBI\EVChargingRaw\bnetza\Ladesaeulenregister_BNetzA_2026-09-30.xlsx`
- Source SHA-256: `1e82c1734b17e17e51092a0f9460a5e204888569fb12aa5940b30e9cdb726342`
- Approved identity: `ws2025\saeed`
- Database: `GermanyEVCharging` on `ws2025\SQLEXPRESS`
- Approved runner: `tools/deploy_bnetza_typed_model.ps1`

## Separate live events

1. Migration commit: `reports/bnetza-typed-deployment-20261207T155053Z.json`
   records approved identity `ws2025\saeed`, migration exit code `0`, and
   `BNETZA_TYPED_DEPLOYMENT COMMITTED_PENDING_INDEPENDENT_VALIDATION`.
   The final migration SHA-256 is
   `204272a6eaaf36af40f164a8e25189f84006133ccc27a924c46478540d0d2455`.
2. Independent validation: `reports/bnetza-postcommit-validation-20261207-163132.stdout.txt`
   and its separate empty stderr file record exit code `0` and
   `BNETZA_TYPED_VALIDATION ... PASS`. This is a separate event after the
   migration commit; it is not inferred from the migration exit code.
   Validator errors: `0`; all reported mismatch checks are zero and stderr is
   empty.
3. The repaired validator SHA-256 is
   `8602713dd54ab7cdd44c1115a85b9fe9d89a802fe21e41a24ee399fd39f35fc8`.

## Final validation scope

The final `BNETZA_TYPED_VALIDATION` record verified:

| Measure | Result |
|---|---:|
| RAW rows | `117,673` |
| RAW Data rows | `117,662` |
| Populated RAW cells | `2,797,764` |
| Equipment observations | `117,662` |
| Point slot occurrences | `705,972` |
| Populated point slots | `211,253` |
| Declared charging points | `211,253` |
| Source-text mismatch rows | `0` |
| Lineage mismatch rows | `0` |
| Presence-mask mismatch rows | `0` |
| View-classification mismatch rows | `0` |
| Duplicate-key groups | `0` |
| Orphan point rows | `0` |
| Wrong source metadata rows | `0` |
| Untrusted foreign keys | `0` |
| Wrong slot mappings | `0` |

## RAW/CTL fingerprint preservation

The preserved pre-migration baseline is
`reports/bnetza-baseline-before-20261207T155053Z.stdout.txt`. The final
independent validator reported the same values:

| Fingerprint | Pre-migration baseline | Final validation | Result |
|---|---|---|---|
| RAW payload | `190DD24D760B6735E08A5788EE444BE06C70C3DA3769EDB05D4752BC71026236` | `190DD24D760B6735E08A5788EE444BE06C70C3DA3769EDB05D4752BC71026236` | `MATCH` |
| CTL | `F07B780EB117991866A3926EECA2B95D6D256E0A58392321486060FE61BE0FE6` | `F07B780EB117991866A3926EECA2B95D6D256E0A58392321486060FE61BE0FE6` | `MATCH` |

This verifies the scoped logical RAW and CTL fingerprints across the
migration. It is not a claim about unrelated database objects.

## Row-hash and presence-mask chain evidence boundary

The final stdout contains:

- row-hash chain: `655850b9f6431743a9ec5ac6b593f614e3b78ebd95143762822f58d8bcff7896`
- presence-mask chain: `bf2e9df15fd09dd22d3bb9a0bf2eadc4cd550c4cc812262e2fe723fd091b72d0`

The validator SQL emits these two values as literal `PRINT` constants. This
report therefore does not claim that the final validator independently
recomputed either chain from the live rows. The independently verified scope
is the final RAW/CTL fingerprint comparison, all final counts, and the
validator's row-level text, lineage, presence-mask, classification, key,
metadata, foreign-key, and slot-mapping mismatch checks.

## Historical failures and resolutions

- The readiness runner originally searched for loose `FinalStatus PASS` text;
  it now requires one exact documented readiness PASS record and a zero SQL
  exit code.
- The runner's nested Windows PowerShell `ConvertTo-Json` failure was repaired
  by normalizing captured stdout/stderr and adding centralized serialization
  with diagnostic fallback evidence.
- The first approved migration attempt failed with SQL Server Msg 468 because
  typed and RAW `SourceRowKind` operands had incompatible collations. The two
  lineage expressions were corrected with explicit `Latin1_General_100_BIN2`
  on the RAW expression; the corrected migration then committed.
- The first independent validator run passed 21 of 22 checks. Its equipment
  join included 11 intentional non-Data RAW rows. A `RawDataRows` CTE now
  filters to `SourceRowKind = 'Data'` before the `FULL OUTER JOIN`; missing Data
  rows, unexpected typed rows, and all lineage checks remain fail-closed.

The historical failed deployment, failed validator, repair reports, stdout,
stderr, and earlier test evidence are preserved, including:

- `reports/bnetza-typed-deployment-20261207T153216Z.json`
- `reports/bnetza-migration-20261207T153216Z.stdout.txt`
- `reports/bnetza-migration-20261207T153216Z.stderr.txt`
- `reports/bnetza-typed-deployment-20261207T155053Z.json`
- `reports/bnetza-validator-20261207T155053Z.stdout.txt`
- `reports/bnetza-validator-20261207T155053Z.stderr.txt`
- `reports/bnetza-collation-repair-20261207T154313Z.json`
- `reports/bnetza-validator-repair-20261207T161730Z.json`

## Offline verification

- PowerShell runner syntax parse: `PASS`
- Focused BNetzA unittest suite: `15/15 PASS`
- Focused KBA unittest suites: `37/37 PASS`
- Negative contract tests: `23/23 rejected as intended; PASS`
- Full unittest suite: `238/238 PASS`, exit code `0`
- Preserved TSql170Parser evidence: `0` parser errors across six BNetzA SQL files

All tests were offline. No SQL Server connection was made by this
documentation closeout, the migration was not rerun, and no database writes
were performed by this task. No source workbook, RAW, CTL, BBSR, KBA, or
Power BI data/model was changed. The historical approved migration did perform
the intended writes to the new typed targets; the RAW/CTL fingerprints show
that the scoped existing source/control state was preserved.

## Remaining limitations

Source text remains authoritative. Numeric, date, and geolocation sidecars are
not approved, and downstream staging/Core/Power BI promotion is outside this
technical separation. The literal chain-print limitation above remains part of
the evidence boundary.
