# BNetzA RAW-to-typed separation — 2026-12-07

Status: `BNETZA_TECHNICAL_SEPARATION_COMPLETE`

The migration committed under the approved identity `ws2025\saeed`, and the
separate final independent post-commit validator passed with exit code `0`.
The final technical closeout is recorded in
[`bnetza-final-technical-separation-20261207T163132Z.md`](../reports/bnetza-final-technical-separation-20261207T163132Z.md)
and the final readiness record is
[`bnetza-deployment-readiness-final-20261207T163132Z.json`](../reports/bnetza-deployment-readiness-final-20261207T163132Z.json).

## SQL Server collation error 468 repair - 2026-12-07 UTC

The original approved-user deployment attempt is preserved as historical
evidence. It returned Msg 468 at reported SQL Server line `538`, rolled back,
and the rollback check reported `PASS_TARGETS_ABSENT`; no successful commit was
recorded. The preserved evidence is
[`bnetza-typed-deployment-20261207T153216Z.json`](../reports/bnetza-typed-deployment-20261207T153216Z.json),
[`bnetza-migration-20261207T153216Z.stdout.txt`](../reports/bnetza-migration-20261207T153216Z.stdout.txt),
and [`bnetza-migration-20261207T153216Z.stderr.txt`](../reports/bnetza-migration-20261207T153216Z.stderr.txt).

The reported line is the `IF EXISTS` lineage-validation block. Its original
failing comparison was:

```sql
e.SourceRowKind <> r.SourceRowKind
```

`e.SourceRowKind` is the typed `varchar(20)` column declared with
`Latin1_General_100_BIN2`; `r.SourceRowKind` is the RAW `varchar(20)` column
that inherits the database collation `SQL_Latin1_General_CP1_CI_AS`. SQL Server
therefore could not bind the inequality. The analogous slot-lineage guard had
the same defect in `p.SourceRowKind <> r.SourceRowKind`.

The minimal correction is applied to only the RAW expressions:

```sql
e.SourceRowKind <> r.SourceRowKind COLLATE Latin1_General_100_BIN2
p.SourceRowKind <> r.SourceRowKind COLLATE Latin1_General_100_BIN2
```

This preserves the intended exact, case-sensitive BIN2 comparison and changes
neither source values nor schema. No `DATABASE_DEFAULT` substitution was
introduced. Source identifiers, presence masks, row hashes, and all typed-text
round-trip checks remain binary-based; source-only and typed-only literal
checks do not compare two differently collated columns. Static checks cannot
prove runtime catalog binding, so approved deployment and independent
read-only validation remain required.

The repair evidence is [`bnetza-collation-repair-20261207T154313Z.json`](../reports/bnetza-collation-repair-20261207T154313Z.json).

## Deployment runner repair — 2026-12-07 UTC

The approved runner was repaired and re-tested offline. The readiness SQL emits
`sqlcmd` data rows without column headers, so the valid terminal contract is
the single exact row:

```text
BNETZA_READONLY_SOURCE_READINESS PASS No RAW, CTL, typed, workbook, dashboard, or export data were modified.
```

The runner now requires SQL exit code `0`, exactly one anchored copy of that
record, the correct check identifier, and the documented scope sentence. It
rejects missing, duplicate, malformed, explicit `FAIL`, contradictory, and
unrelated `PASS` records. The migration call remains after the baseline and
readiness gates and is not reachable when either gate fails. Validator,
diagnostic, commit, and rollback records are also matched against their
documented `sqlcmd` data-row contracts.

The JSON defect was isolated to captured `Get-Content -Raw` values entering
Windows PowerShell 5.1's nested `ConvertTo-Json` path. Captured stdout and
stderr are now normalized as plain `System.String` values with
`File.ReadAllText`. Evidence serialization and report writing are centralized;
the fallback preserves the original status, the complete evidence tree, and
the serialization error, while report errors cannot replace the original SQL
exit code. Stdout and stderr remain separate files and separate JSON fields.

The repair evidence is [`bnetza-runner-repair-20261207T144259Z.json`](../reports/bnetza-runner-repair-20261207T144259Z.json), with the deployment-readiness summary in [`bnetza-deployment-readiness-runner-repair-20261207.json`](../reports/bnetza-deployment-readiness-runner-repair-20261207.json). No SQL connection, migration, DDL, DML, workbook change, RAW/CTL change, BBSR/KBA change, or Power BI change was made.

## Source audit

The source is `C:\PowerBI\EVChargingRaw\bnetza\Ladesaeulenregister_BNetzA_2026-09-30.xlsx`.

| Evidence | Observed result |
|---|---:|
| Source system/version | `BNETZA` / `2026-09-30` |
| Source SHA-256 | `1e82c1734b17e17e51092a0f9460a5e204888569fb12aa5940b30e9cdb726342` |
| Worksheet | `Ladesäulenregister`, ordinal `1` |
| Header/data boundary | Excel row `11` / row `12` |
| Retained RAW-shaped rows | `117,673` |
| Data rows promoted | `117,662` |
| Non-Data rows retained only in RAW | `11` (`Metadata=6`, `Blank=3`, `Header=2` at SQL storage; the source reader observes one `GroupedHeader`) |
| Populated source cells across the entire retained worksheet | `2,797,764` |
| Six fixed slot occurrences | `705,972` |
| Populated point slots | `211,253` |
| Declared charging points | `211,253` |
| Equipment identifiers | non-null and unique in the approved snapshot |
| Coordinates, formulas, width violations | `0`, `0`, `0` |
| Row-hash chain | `655850b9f6431743a9ec5ac6b593f614e3b78ebd95143762822f58d8bcff7896` |
| Presence-mask chain | `bf2e9df15fd09dd22d3bb9a0bf2eadc4cd550c4cc812262e2fe723fd091b72d0` |

The source-reader and independent source-audit evidence are [`bnetza-source-reader-20261207.json`](../reports/bnetza-source-reader-20261207.json), [`bnetza-source-audit-20261207.json`](../reports/bnetza-source-audit-20261207.json), and [`bnetza-source-audit-20261207.md`](../reports/bnetza-source-audit-20261207.md). The reader audit confirms logical cell preservation; it does not claim that SQL RAW reproduces the XLSX binary/XML/formatting byte-for-byte.

The existing SQL RAW classifier stores the source reader’s `GroupedHeader` as SQL `Header` because the established `raw.BnetzaRows` check constraint does not permit a new `GroupedHeader` value. No row was rewritten, dropped, or promoted to make the count pass.

## Complete 47-position mapping

All target value columns are exact nullable `nvarchar(max)` text. `NULL` means the source cell was absent; `N''` means an explicit empty source string. Stored text is never trimmed, lowercased, Unicode-normalized, tokenized, rounded, or replaced.

| Ordinal | RAW column | Source header | Semantic field | Typed grain | Slot |
|---:|---|---|---|---|---:|
| 1 | `col_a` | Ladeeinrichtungs-ID | `EquipmentIdText` | equipment | — |
| 2 | `col_b` | Betreiber | `OperatorNameText` | equipment | — |
| 3 | `col_c` | Anzeigename (Karte) | `DisplayNameText` | equipment | — |
| 4 | `col_d` | Status | `StatusText` | equipment | — |
| 5 | `col_e` | Art der Ladeeinrichtung | `EquipmentTypeText` | equipment | — |
| 6 | `col_f` | Anzahl Ladepunkte | `DeclaredPointCountText` | equipment | — |
| 7 | `col_g` | Nennleistung Ladeeinrichtung [kW] | `EquipmentNominalPowerText` | equipment | — |
| 8 | `col_h` | Inbetriebnahmedatum | `CommissioningDateText` | equipment | — |
| 9 | `col_i` | Straße | `StreetText` | equipment | — |
| 10 | `col_j` | Hausnummer | `HouseNumberText` | equipment | — |
| 11 | `col_k` | Adresszusatz | `AddressAdditionText` | equipment | — |
| 12 | `col_l` | Postleitzahl | `PostalCodeText` | equipment | — |
| 13 | `col_m` | Ort | `CityText` | equipment | — |
| 14 | `col_n` | Kreis/kreisfreie Stadt | `DistrictText` | equipment | — |
| 15 | `col_o` | Bundesland | `StateText` | equipment | — |
| 16 | `col_p` | Breitengrad | `LatitudeText` | equipment | — |
| 17 | `col_q` | Längengrad | `LongitudeText` | equipment | — |
| 18 | `col_r` | Standortbezeichnung | `SiteNameText` | equipment | — |
| 19 | `col_s` | Informationen zum Parkraum | `ParkingInformationText` | equipment | — |
| 20 | `col_t` | Bezahlsysteme | `PaymentMethodsText` | equipment | — |
| 21 | `col_u` | Öffnungszeiten | `OpeningHoursText` | equipment | — |
| 22 | `col_v` | Öffnungszeiten: Wochentage | `OpeningWeekdaysText` | equipment | — |
| 23 | `col_w` | Öffnungszeiten: Tageszeiten | `OpeningTimesText` | equipment | — |
| 24 | `col_x` | Steckertypen1 | `ConnectorTypesText` | point slot | 1 |
| 25 | `col_y` | Nennleistung Stecker1 | `ConnectorPowerText` | point slot | 1 |
| 26 | `col_z` | EVSE-ID1 | `EvseIdText` | point slot | 1 |
| 27 | `col_aa` | Public Key1 | `PublicKeyText` | point slot | 1 |
| 28 | `col_ab` | Steckertypen2 | `ConnectorTypesText` | point slot | 2 |
| 29 | `col_ac` | Nennleistung Stecker2 | `ConnectorPowerText` | point slot | 2 |
| 30 | `col_ad` | EVSE-ID2 | `EvseIdText` | point slot | 2 |
| 31 | `col_ae` | Public Key2 | `PublicKeyText` | point slot | 2 |
| 32 | `col_af` | Steckertypen3 | `ConnectorTypesText` | point slot | 3 |
| 33 | `col_ag` | Nennleistung Stecker3 | `ConnectorPowerText` | point slot | 3 |
| 34 | `col_ah` | EVSE-ID3 | `EvseIdText` | point slot | 3 |
| 35 | `col_ai` | Public Key3 | `PublicKeyText` | point slot | 3 |
| 36 | `col_aj` | Steckertypen4 | `ConnectorTypesText` | point slot | 4 |
| 37 | `col_ak` | Nennleistung Stecker4 | `ConnectorPowerText` | point slot | 4 |
| 38 | `col_al` | EVSE-ID4 | `EvseIdText` | point slot | 4 |
| 39 | `col_am` | Public Key4 | `PublicKeyText` | point slot | 4 |
| 40 | `col_an` | Steckertypen5 | `ConnectorTypesText` | point slot | 5 |
| 41 | `col_ao` | Nennleistung Stecker5 | `ConnectorPowerText` | point slot | 5 |
| 42 | `col_ap` | EVSE-ID5 | `EvseIdText` | point slot | 5 |
| 43 | `col_aq` | Public Key5 | `PublicKeyText` | point slot | 5 |
| 44 | `col_ar` | Steckertypen6 | `ConnectorTypesText` | point slot | 6 |
| 45 | `col_as` | Nennleistung Stecker6 | `ConnectorPowerText` | point slot | 6 |
| 46 | `col_at` | EVSE-ID6 | `EvseIdText` | point slot | 6 |
| 47 | `col_au` | Public Key6 | `PublicKeyText` | point slot | 6 |

The JSON audit also records exact UTF-8/UTF-16LE header bytes, code points, provenance, null/empty counts, distinct-domain counts, semicolon occurrences, numeric-looking lexemes, and maximum character/UTF-16 lengths for every position.

## Typed model

The migration [`20261207_01_create_bnetza_typed_model.sql`](../sql/migrations/20261207_01_create_bnetza_typed_model.sql) creates only these new objects:

- `dbo.BnetzaEquipmentObservation`: one row per approved RAW Data source coordinate, containing the source version, worksheet, row number, source identifier, source row hash, six-byte presence mask, original control `ReferenceDate`, and all 23 equipment-position texts. Its source-coordinate primary key is authoritative; `equipment_id` is not a typed primary key.
- `dbo.BnetzaPointSlotOccurrence`: exactly six rows per equipment coordinate, with all four original texts for each fixed source slot, source-position ordinals 24–47, and the same lineage metadata. Its composite primary key is source coordinate plus slot ordinal.
- `dbo.vBnetzaPopulatedPointSlot`: read-only classification of a slot when any of its four texts is non-empty after trimming for classification only. The stored source values remain unchanged.

The source-coordinate FKs point to `ctl.SourceFiles`, `ctl.SourceWorksheets`, `raw.BnetzaRows`, and the equipment parent as appropriate. No constraint, column, value, or row in existing RAW/CTL/BBSR/KBA data is changed.

The two typed grains represent `117,662 × 23 + 117,662 × 6 × 4 = 5,530,114` Data-position occurrences. This is different from the `2,797,764` populated-cell count, which counts only non-NULL cells across all `117,673` retained source rows. It is also different from `211,253` populated point slots. A connector type list, semicolon-delimited value, connector count, charging-point slot, simultaneous charging capacity, and physical charging equipment are not interchangeable concepts.

No numeric/date/geolocation sidecars are included. The source audit found numeric-looking and date-looking values, multi-value power text, and Unicode text; the safe lossless decision is to keep the original text authoritative and defer parsing to a separately approved follow-up.

## Validation and deployment gates

| Gate | Result in this execution |
|---|---|
| Source reader | `PASS`, read-only, no SQL connection |
| Independent source audit | `PASS`, read-only, no SQL connection |
| SQL ScriptDom syntax parse | `0` parser errors across the migration and all five validation scripts |
| Focused BNetzA static tests | `15/15` passed, including the two Msg 468 and validator-lineage regressions |
| Negative contract cases | `23/23` rejected as intended; runner exit code `0` |
| Focused KBA tests | `37/37` passed |
| Shared repository unittest suite | `238/238` passed; prior reports and historical failed-run evidence remain preserved. |
| Live SQL identity/resource/source gates | `PASS` under the approved `ws2025\saeed` execution |
| Typed target writes | Approved migration committed `117,662` equipment rows and `705,972` point-slot rows; `0` writes during this documentation closeout |
| RAW/CTL/BBSR/KBA writes | `0` during this documentation closeout; RAW/CTL fingerprints preserved |
| Independent live post-commit validation | `PASS`, separate exit-0 event after migration commit |

The readiness, baseline, independent validator, position/slot diagnostic, and rollback-state scripts are under [`sql/bnetza_validation`](../sql/bnetza_validation). The approved-identity runner is [`deploy_bnetza_typed_model.ps1`](../tools/deploy_bnetza_typed_model.ps1). The runner refuses any identity other than `ws2025\saeed`, captures stdout/stderr separately, compares pre/post RAW/CTL fingerprints, and never reports technical completion from a migration exit code alone.

Required operator invocation, only after reviewing all evidence and signing into the approved identity:

```powershell
Set-Location C:\PowerBI\GermanyEVCharging
.\tools\deploy_bnetza_typed_model.ps1
```

Do not retry or replay the migration after a committed result. If the migration fails, the runner executes the separate read-only rollback-state check and reports whether the new target objects are actually absent. If the migration commits but independent validation fails, the state is `BNETZA_TYPED_DEPLOYMENT_COMMITTED_PENDING_VALIDATION`, not complete.

There are no BBSR/KBA migration reruns, geographic joins, crosswalks, dashboard KPI changes, Power BI implementation claims, or claims that SQL Server has replaced DuckDB web exports in this task.

## Evidence and handoff

- Source reader: [`reports/bnetza-source-reader-20261207.json`](../reports/bnetza-source-reader-20261207.json)
- Source audit: [`reports/bnetza-source-audit-20261207.json`](../reports/bnetza-source-audit-20261207.json) and [`reports/bnetza-source-audit-20261207.md`](../reports/bnetza-source-audit-20261207.md)
- Negative tests: [`reports/bnetza-negative-tests-20261207.json`](../reports/bnetza-negative-tests-20261207.json)
- Runner repair and fixture tests: [`reports/bnetza-runner-repair-20261207T144259Z.json`](../reports/bnetza-runner-repair-20261207T144259Z.json)
- Runner-repair negative tests: [`reports/bnetza-negative-tests-runner-repair-20261207.json`](../reports/bnetza-negative-tests-runner-repair-20261207.json)
- Collation repair and exact-expression evidence: [`reports/bnetza-collation-repair-20261207T154313Z.json`](../reports/bnetza-collation-repair-20261207T154313Z.json)
- Collation-repair negative tests: [`reports/bnetza-negative-tests-collation-repair-20261207.json`](../reports/bnetza-negative-tests-collation-repair-20261207.json)
- Prepared deployment state: [`reports/bnetza-deployment-readiness-20261207.json`](../reports/bnetza-deployment-readiness-20261207.json)
- Deployment readiness after runner repair: [`reports/bnetza-deployment-readiness-runner-repair-20261207.json`](../reports/bnetza-deployment-readiness-runner-repair-20261207.json)
- RAW baseline state: [`reports/bnetza-raw-baseline-20261207.json`](../reports/bnetza-raw-baseline-20261207.json)
- Windows-to-Mac/Git transfer manifest: [`reports/bnetza-mac-transfer-manifest-20261207.md`](../reports/bnetza-mac-transfer-manifest-20261207.md)

Git was not initialized or used. The transfer manifest names every new/modified artifact and its SHA-256 so the existing Mac repository can publish only this scoped package; it does not merge or alter the main/development branch relationship.

## Independent post-commit validator repair - 2026-12-07 UTC

The committed migration and the original failed validator evidence are
preserved in
[`bnetza-typed-deployment-20261207T155053Z.json`](../reports/bnetza-typed-deployment-20261207T155053Z.json),
[`bnetza-validator-20261207T155053Z.stdout.txt`](../reports/bnetza-validator-20261207T155053Z.stdout.txt),
and [`bnetza-validator-20261207T155053Z.stderr.txt`](../reports/bnetza-validator-20261207T155053Z.stderr.txt).
The validator passed 21 of 22 checks; its sole failure was
`EquipmentLineageMismatchCount = 11`. The RAW row-kind inventory was 3 Blank,
117,662 Data, 2 Header, and 6 Metadata rows, and all 117,662 Data rows had
matching typed equipment records.

The exact root cause was the original equipment comparison joining directly to
all RAW rows:

```sql
FROM dbo.BnetzaEquipmentObservation AS e
FULL OUTER JOIN raw.BnetzaRows AS r
```

Its predicates retained the 11 non-Data RAW rows in the comparison. The repair
places `r.SourceRowKind = 'Data'` in the `RawDataRows` CTE before the
`FULL OUTER JOIN`. Missing Data rows, unexpected typed rows, incorrect source
coordinates, and incorrect typed row kinds still fail; no post-join filter or
subtraction is used. Binary/BIN2 comparisons, NULL handling, hashes, presence
masks, source coordinates, and all 47 source fields are unchanged.

Offline verification passed: the focused BNetzA suite is `15/15`, runner
fixtures `12/12`, negative contracts `23/23`, TSql170Parser checks `0` errors
across six SQL files, and the full unittest suite `238/238`. The timestamped
repair evidence is
[`bnetza-validator-repair-20261207T161730Z.json`](../reports/bnetza-validator-repair-20261207T161730Z.json).
The repaired validator SHA-256 is
`8602713dd54ab7cdd44c1115a85b9fe9d89a802fe21e41a24ee399fd39f35fc8`.

At the time of this repair evidence the state was
`BNETZA_TYPED_DEPLOYMENT_COMMITTED_PENDING_VALIDATION`; that historical state
is superseded by the final independent validation recorded below. No live
database connection, migration retry, DDL, DML, RAW/CTL/BBSR/KBA change, or
Git push was performed during the repair.

## BNetzA final technical separation closeout - 2026-12-07 UTC

The final evidence supports `BNETZA_TECHNICAL_SEPARATION_COMPLETE`. The source
identity is `C:\PowerBI\EVChargingRaw\bnetza\Ladesaeulenregister_BNetzA_2026-09-30.xlsx`
with source SHA-256
`1e82c1734b17e17e51092a0f9460a5e204888569fb12aa5940b30e9cdb726342`.

The approved migration event is preserved in
[`bnetza-typed-deployment-20261207T155053Z.json`](../reports/bnetza-typed-deployment-20261207T155053Z.json)
and its separate stdout/stderr evidence. It ran under `ws2025\saeed`, exited
`0`, and emitted `BNETZA_TYPED_DEPLOYMENT COMMITTED_PENDING_INDEPENDENT_VALIDATION`.
The exact final migration SHA-256 is
`204272a6eaaf36af40f164a8e25189f84006133ccc27a924c46478540d0d2455`.

The independent validator then ran as a separate read-only event. Its final
stdout is [`bnetza-postcommit-validation-20261207-163132.stdout.txt`](../reports/bnetza-postcommit-validation-20261207-163132.stdout.txt),
its stderr is [`bnetza-postcommit-validation-20261207-163132.stderr.txt`](../reports/bnetza-postcommit-validation-20261207-163132.stderr.txt),
and the validator SHA-256 is
`8602713dd54ab7cdd44c1115a85b9fe9d89a802fe21e41a24ee399fd39f35fc8`.
The validator emitted `BNETZA_TYPED_VALIDATION ... PASS`, all mismatch fields
were zero, stderr was empty, and the final exit code was `0`.

The verified final counts are:

| Check | Result |
|---|---:|
| RAW rows | `117,673` |
| RAW Data rows | `117,662` |
| Populated RAW cells | `2,797,764` |
| Equipment observations | `117,662` |
| Point slot occurrences | `705,972` |
| Populated point slots | `211,253` |
| Declared charging points | `211,253` |
| Source-text, lineage, presence-mask, view, duplicate-key, orphan, metadata, FK, and slot-mapping mismatches | `0` |

The final RAW payload fingerprint
`190DD24D760B6735E08A5788EE444BE06C70C3DA3769EDB05D4752BC71026236` and CTL
fingerprint
`F07B780EB117991866A3926EECA2B95D6D256E0A58392321486060FE61BE0FE6` exactly
match the preserved pre-migration baseline in
[`bnetza-baseline-before-20261207T155053Z.stdout.txt`](../reports/bnetza-baseline-before-20261207T155053Z.stdout.txt).
This verifies preservation of the scoped RAW/CTL logical fingerprint across
the migration; it does not claim byte identity for unrelated database state.

The final validator output also contains row-hash-chain
`655850b9f6431743a9ec5ac6b593f614e3b78ebd95143762822f58d8bcff7896` and
presence-mask-chain
`bf2e9df15fd09dd22d3bb9a0bf2eadc4cd550c4cc812262e2fe723fd091b72d0`.
Those two lines are literal `PRINT` constants in the validator SQL, not a
fresh chain recomputation by that validator. They are retained as corroborating
values matching the preserved source-audit evidence. The independently
verified scope is the final RAW/CTL fingerprint comparison, all final counts,
and the validator's row-level text, lineage, mask, classification, key,
metadata, foreign-key, and slot-mapping mismatch checks.

Historical failures and resolutions are preserved: the runner's loose readiness
parser and nested JSON serialization path were repaired offline; the first
approved migration attempt failed with Msg 468 and rolled back; the corrected
migration committed; and the first validator run's 11 non-Data lineage rows
were excluded in a source CTE before the full join while bidirectional Data-row
detection remained intact. The failed deployment, failed validator, repair
reports, stdout, stderr, and earlier test evidence were not deleted.

Remaining limitations are outside this closeout: source text remains the
authoritative typed value, numeric/date/geolocation sidecars are not approved,
and downstream staging/Core/Power BI promotion is a separate workstream. This
documentation closeout performed no SQL connection and no database writes.
