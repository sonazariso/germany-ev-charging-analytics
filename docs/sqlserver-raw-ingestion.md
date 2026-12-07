# SQL Server Phase 1 raw ingestion

Status as of 2026-11-24: the schema-equivalence milestone, transaction
integration, and the approved four-workbook full original-source import are
`PASS`. The preserved full-import report and its independent reconciliation are
closed; the historical operator exit-code discrepancy is documented separately
in [`docs/full-original-source-import-closure.md`](full-original-source-import-closure.md).
Earlier connection and syntax-failure notes remain historical context; see
`docs/sql-loader-connection-validation.md` *(OWNER_REVIEW HRAW-19: Mac-local historical artifact; not proposed for publication in this merge.)*.
The separately approved BBSR production RAW import is also closed `PASS` with
phase status `BBSR_IMPORT_RECONCILED`; its actual combined RAW total is 203,032
rows and its reconciliation evidence is recorded in
`reports/bbsr-import-production-postmigration-20261124.json` *(KEEP_LOCAL_AND_USE_TEXT_REFERENCE HRAW-04: historical Mac-local evidence; not proposed for publication in this merge.)*.

## Phase 1C-B1 read-only validation result

The approved targets were `localhost\SQLEXPRESS` (primary) and its verified
`ws2025\SQLEXPRESS` alias, database `GermanyEVCharging_SchemaTest`, using
Windows login `ws2025\saeed`.
`Trusted_Connection=yes`, `Encrypt=yes`, `TrustServerCertificate=yes`, and
`ApplicationIntent=ReadOnly`, and `Connection Timeout=5` are used. The original
adapter omitted the timeout. The corrected connection attempt failed with ODBC
`08001`:
`Encryption not supported on the client`, `No credentials are available in the
security package`, and `Client unable to establish a connection`.

The task supplied successful standalone probes for both endpoint aliases,
returning database `GermanyEVCharging_SchemaTest`, login `ws2025\saeed`,
machine `ws2025`, and instance `SQLEXPRESS`. The current shell runs as
`ws2025\codexsandboxoffline`; its direct probes and corrected adapter both
fail before authentication. This execution-identity mismatch is the remaining
blocker. The adapter now accepts either alias but still fails closed on the
actual machine, instance, database, or login.

The Codex sandbox account is not authorized to receive SQL permissions and no
permission change was made. Verified interactive-account evidence reports
machine `ws2025`, instance `SQLEXPRESS`, database
`GermanyEVCharging_SchemaTest`, login `ws2025\saeed`, `9/9 PASS` tables,
`9/9 PASS` primary keys, `14/14 PASS` unique constraints, `11/11 PASS` foreign
keys, `30/30 PASS` check constraints, and zero rows in all nine tables. This
evidence is recorded as supplied evidence, not as execution of the new runner.

The SELECT-only catalog script is
`sql/test/04_validate_schematest_catalog_readonly.sql` *(KEEP_LOCAL_AND_USE_TEXT_REFERENCE HRAW-13: historical Mac-local validation artifact; not proposed for publication in this merge.)*.
The executable runner is
`tools/validate_adapter_readonly.py` *(KEEP_LOCAL_AND_USE_TEXT_REFERENCE HRAW-15: historical Mac-local validator artifact; not proposed for publication in this merge.)*.
It reuses the real adapter and identity gate, compares detailed catalog
metadata to the reviewed DDL contract, validates registrations and all nine
row counts, and closes the connection reliably. A first execution under the
verified interactive account reached SQL Server but failed on the row-count
query; the corrected runner still requires a manual rerun.

## Read-only runner SQL syntax correction

The supplied first live command was `python tools/validate_adapter_readonly.py`
under `ws2025\saeed`. It returned:

```text
status: FAIL
SQLSTATE: 42000
SQL Server error: 156
Incorrect syntax near keyword 'RowCount'
EXIT_CODE: 1
```

The exact failing query in `tools/validate_adapter_readonly.py` was:

```sql
SELECT N'ctl.SourceFiles' AS QualifiedTableName, COUNT_BIG(*) AS ActualRowCount FROM ctl.SourceFiles
UNION ALL SELECT N'ctl.SourceFileHashes', COUNT_BIG(*) FROM ctl.SourceFileHashes
UNION ALL SELECT N'ctl.SourceFileLocations', COUNT_BIG(*) FROM ctl.SourceFileLocations
UNION ALL SELECT N'ctl.SourceWorksheets', COUNT_BIG(*) FROM ctl.SourceWorksheets
UNION ALL SELECT N'ctl.IngestionBatches', COUNT_BIG(*) FROM ctl.IngestionBatches
UNION ALL SELECT N'ctl.IngestionWorkItems', COUNT_BIG(*) FROM ctl.IngestionWorkItems
UNION ALL SELECT N'ctl.IngestionCheckpoints', COUNT_BIG(*) FROM ctl.IngestionCheckpoints
UNION ALL SELECT N'raw.BnetzaRows', COUNT_BIG(*) FROM raw.BnetzaRows
UNION ALL SELECT N'raw.KbaRows', COUNT_BIG(*) FROM raw.KbaRows
ORDER BY QualifiedTableName;
```

SQL Server treats `ROWCOUNT` as a reserved keyword when used as an unquoted
alias. The runner now uses `COUNT_BIG(*) AS ActualRowCount`; its dependent
Python lookup and mock result set use `ActualRowCount` as well. The standalone
catalog SQL was corrected to match. This preserves the same nine-table
catalog validation and expected values. Other catalog aliases and
multi-source column references were reviewed; no additional exact reserved
aliases or ambiguous unqualified references were found.

The regression test asserts the complete corrected query shape and the mock
catalog contract exercises the updated result-column lookup. Compilation
passed, the full Python suite passed `48/48` at the time of this dated record,
and a static search found no remaining reserved row-count alias. The later
supplied live result records the post-fix `PASS` under `ws2025\saeed`.

The host diagnostics observed `ws2025`, a running `MSSQL$SQLEXPRESS` service,
stopped SQL Browser, disabled TCP endpoints, and no SQL Server TCP listener.
No service, database, or network configuration was changed.

## Current Phase 1 status

- Prior project status records completed schema deployment in both the production database `GermanyEVCharging` and the test database `GermanyEVCharging_SchemaTest`; this audit did not recheck it.
- Supplied verified SchemaTest evidence records 9/9 tables, 9/9 primary keys, 14/14 unique constraints, 11/11 foreign keys, and 30/30 check constraints.
- Supplied verified SchemaTest evidence records zero rows in each of the nine `ctl`/`raw` tables.
- Prior project status records a read-only `sys.columns` comparison using `EXCEPT` with zero differences; this audit did not rerun it.
- The Phase 1C-A run performed no SQL source registration or raw insert. It did perform the separate read-only loader DRY-RUN; no live loader execution occurred.
- The Phase 1C-B1 adapter/configuration tests and mock runner tests passed `48/48`; no automated test opened SQL Server.
- The exact pending manual command is `& 'C:\Users\saeed\AppData\Local\Python\pythoncore-3.13-64\python.exe' tools\validate_adapter_readonly.py`, to be run under `ws2025\saeed`.
- The verified definition-level comparison is now recorded below and in `docs/schema-comparison-results.md` *(KEEP_LOCAL_AND_USE_TEXT_REFERENCE HRAW-18: historical Mac-local result artifact; not proposed for publication in this merge.)*. It closes schema validation; it does not validate ingestion.

The static DDL comparison found that the production and SchemaTest DDL files are identical after normalizing only the target database name and the SchemaTest fail-fast guard. The verified read-only catalog comparison now confirms the deployed schema definitions also match for the seven reported categories. Production import remains out of scope until the separate ingestion gates pass.

## Verified schema comparison milestone

The supplied verified database results compare production `GermanyEVCharging` with test `GermanyEVCharging_SchemaTest` using the definition-level comparison scope. Every category returned `PASS` with zero differences:

| Schema validation category | Result | Differences |
|---|---|---:|
| Primary Keys | `PASS` | 0 |
| Unique Constraints | `PASS` | 0 |
| Foreign Keys | `PASS` | 0 |
| Check Constraints | `PASS` | 0 |
| Default Constraints | `PASS` | 0 |
| Index Definitions | `PASS` | 0 |
| Column Collation / Computed Columns | `PASS` | 0 |

This closes the schema-validation milestone: the compared catalog definitions are equivalent for these seven areas. It does not prove that the approved XLSX files were read correctly, that source hashes were verified at load time, that 47 BNetzA or 15 KBA positions were preserved, that all 60 KBA worksheets were retained, or that any raw rows were inserted and reconciled. Those are ingestion-validation gates and remain open. The complete result record, scope, and evidence boundary are in `docs/schema-comparison-results.md` *(KEEP_LOCAL_AND_USE_TEXT_REFERENCE HRAW-18: historical Mac-local result artifact; not proposed for publication in this merge.)*.

## Schema comparison collation remediation

The original runtime attempt to execute `sql/test/03_compare_schema_definitions.sql` *(KEEP_LOCAL_AND_USE_TEXT_REFERENCE HRAW-12: historical Mac-local SQL artifact; not proposed for publication in this merge.)* failed with `Msg 4191, Level 16, State 9, Line 118: Cannot resolve collation conflict for not equal to operation.` The exact failing expression was the primary-key definition comparison:

```sql
ISNULL(p.DefinitionText, CONVERT(nvarchar(max), N'<NULL>'))
    <> ISNULL(st.DefinitionText, CONVERT(nvarchar(max), N'<NULL>'))
```

The conflicting operands were `p.DefinitionText`, built from text metadata in `[GermanyEVCharging].sys.*`, and `st.DefinitionText`, built from text metadata in `[GermanyEVCharging_SchemaTest].sys.*`; the fallback `N'<NULL>'` expressions could also inherit the invoking database context. Those are the source-collation boundaries: production catalog metadata, SchemaTest catalog metadata, and the caller's literal collation, respectively. The effective catalog-expression collations were not guaranteed to be identical across that boundary, even though the two databases were reported as `SQL_Latin1_General_CP1_CI_AS`. Because the runtime check exposed `NULL` in `sys.databases.collation_name` under `AUTO_CLOSE`, this static task does not claim independently queried effective catalog collations.

The runtime information also confirmed that both databases were `ONLINE`, had `AUTO_CLOSE = ON`, and reported `NULL` for `sys.databases.collation_name`. The `NULL` values are associated with the `AUTO_CLOSE` state and are not a reason to change either database. No database collation or `AUTO_CLOSE` setting was changed.

The SQL correction applies `COLLATE Latin1_General_100_BIN2` to every definition projection, object-key join, definition inequality, catalog text filter, difference-detail value, and PASS/FAIL status union operand. This is an explicit, case- and accent-sensitive comparison policy that preserves meaningful identifier and definition differences; it does not normalize or suppress them. The script remains strictly read-only. The script contains no `EXCEPT` operator; the previously recorded read-only `sys.columns` `EXCEPT` comparison was not changed.

Static correction is complete, and the verified seven-category result now closes the schema-equivalence gate. Reader and mock-loader validation are recorded separately; SchemaTest ingestion validation remains pending and is not implied by the schema result.

## SQL Server `Msg 209` alias-resolution audit

The static audit addressed the reported `Msg 209, Level 16: Ambiguous column name 'object_id'` at the four Production expressions originally reported at lines 689, 700, 704, and 714 of `sql/test/03_compare_schema_definitions.sql` *(KEEP_LOCAL_AND_USE_TEXT_REFERENCE HRAW-12: historical Mac-local SQL artifact; not proposed for publication in this merge.)*. The same query shape existed in the SchemaTest branch at lines 762, 773, 777, and 787 and was corrected symmetrically.

Root cause: each key-column CTE joined `sys.index_columns ic` to `sys.columns c`. Both catalog views expose `object_id`, so the unqualified `object_id` in the CTE `SELECT` list and `GROUP BY` was ambiguous. `ic.object_id` is the correct semantic key because the CTE aggregates rows from `sys.index_columns` and later joins those aggregates to the corresponding index by `(object_id, index_id)`; `c.object_id` is used only to resolve the column name. `index_id` was also qualified for consistent scope binding, although only `sys.index_columns` supplied that name in these scopes.

Exact before/after changes, with line numbers unchanged because the edits were substitutions only:

| Branch / CTE | Before | After |
|---|---|---|
| ProductionKeyColumns, line 689 | `SELECT object_id, index_id,` | `SELECT ic.object_id, ic.index_id,` |
| ProductionKeyColumns, line 700 | `GROUP BY object_id, index_id` | `GROUP BY ic.object_id, ic.index_id` |
| ProductionIncludedColumns, line 704 | `SELECT object_id, index_id,` | `SELECT ic.object_id, ic.index_id,` |
| ProductionIncludedColumns, line 714 | `GROUP BY object_id, index_id` | `GROUP BY ic.object_id, ic.index_id` |
| SchemaTestKeyColumns, line 762 | `SELECT object_id, index_id,` | `SELECT ic.object_id, ic.index_id,` |
| SchemaTestKeyColumns, line 773 | `GROUP BY object_id, index_id` | `GROUP BY ic.object_id, ic.index_id` |
| SchemaTestIncludedColumns, line 777 | `SELECT object_id, index_id,` | `SELECT ic.object_id, ic.index_id,` |
| SchemaTestIncludedColumns, line 787 | `GROUP BY object_id, index_id` | `GROUP BY ic.object_id, ic.index_id` |

Static verification outcome: the entire 956-line comparison script was reviewed by query scope. All catalog-column references in the `SELECT`, `JOIN`/`ON`, `WHERE`, `GROUP BY`, `HAVING`, `ORDER BY`, correlated subquery, and CTE areas are now qualified wherever a scope exposes more than one possible source. The eight corrected expressions are the only previously unqualified catalog references found. The seven comparison categories, both database branches, `Latin1_General_100_BIN2` handling, corrected FK aggregation, referenced candidate-key semantics, detailed PASS/FAIL output, and read-only behavior remain present. This documentation update did not execute SQL; the supplied verified comparison result is recorded above. SchemaTest ingestion validation is still pending.

## Schema comparison aggregation correction

The next runtime attempt exposed `Msg 8120, Level 16, State 1, Line 288`: `GermanyEVCharging.sys.foreign_keys.key_index_id` was invalid in the `SELECT` list because it was neither aggregated nor included in the `GROUP BY`. The same unaggregated expression existed in the symmetric SchemaTest FK query.

The root cause was that the FK query correctly grouped one result row per foreign key while aggregating the multi-column `sys.foreign_key_columns` mapping, but also projected the referenced index's database-local numeric `key_index_id`. Adding that number to `GROUP BY` would remove the immediate error but would incorrectly compare physical catalog identifiers across databases.

The exact correction in `sql/test/03_compare_schema_definitions.sql` *(KEEP_LOCAL_AND_USE_TEXT_REFERENCE HRAW-12: historical Mac-local SQL artifact; not proposed for publication in this merge.)* is symmetric in both database branches:

- Added `ProductionReferencedKeys` and `SchemaTestReferencedKeys` grouped catalog CTEs that aggregate ordered referenced index columns and retain candidate-key semantics (`is_unique`, primary-key/unique-constraint flags, disabled state, filter state, and filter definition).
- Joined each FK to its referenced key using `key_index_id` only as an intra-database lookup.
- Removed `ReferencedKeyIndexId` from the compared definition text. The FK definition now emits the semantic `ReferencedKeyColumns` and referenced-key metadata through grouping-safe aggregates, alongside the ordered source-to-referenced mapping, update/delete actions, and disabled/untrusted/replication flags.
- Reviewed every other grouped catalog query. The primary-key, unique-key, and index-column aggregations already grouped all non-aggregate columns; no additional Msg 8120 correction was required.

The explicit `Latin1_General_100_BIN2` collation corrections remain in place, all seven comparison categories and PASS/FAIL/difference outputs remain present, and the script remains read-only. Static validation found no remaining direct `ReferencedKeyIndexId` projection and only same-database `key_index_id` lookup joins. The verified result closes schema validation; runtime SchemaTest ingestion validation remains pending.

## Final audit record

The following files were read completely for this audit:

- [`sql/01_create_raw_schema.sql`](../sql/01_create_raw_schema.sql)
- `sql/test/01_create_raw_schema_schematest.sql` *(KEEP_LOCAL_AND_USE_TEXT_REFERENCE HRAW-11: historical Mac-local SQL artifact; not proposed for publication in this merge.)*
- [`sql/02_validate_raw_ingestion.sql`](../sql/02_validate_raw_ingestion.sql)
- [`docs/sqlserver-raw-ingestion.md`](sqlserver-raw-ingestion.md)
- `docs/raw-loader-design.md` *(OWNER_REVIEW HRAW-17: Mac-local historical design artifact; not proposed for publication in this merge.)*

The comparison artifact is `sql/test/03_compare_schema_definitions.sql` *(KEEP_LOCAL_AND_USE_TEXT_REFERENCE HRAW-12: historical Mac-local SQL artifact; not proposed for publication in this merge.)*. It is strictly read-only and compares catalog definitions rather than object counts. It covers primary-key and unique-key column order, foreign-key mappings and actions, check/default definitions, disabled/untrusted status, index keys and included columns, and column collation/computed definitions. The verified result supplied for this milestone reports all seven categories as `PASS` with zero differences; this documentation update did not execute the script.

Static audit result: the nine-table DDL shape is internally consistent with the documented 47 BNetzA positional columns, 15 KBA positional columns, six-byte/two-byte presence masks, lineage foreign keys, and source-coordinate unique keys. The Phase 1C-A foundation now implements the specified mappings, parameterized commands, target gate, mock transactions, checkpoint lineage, retries, and conflicts; SQL Server/ODBC behavior remains unverified until SchemaTest integration.

### Loader-to-schema write contract

The actual `NOT NULL` fields that a loader must supply or allow its defaults to fill are:

| Table | Required fields from the DDL | Audit result |
|---|---|---|
| `ctl.SourceFiles` | `SourceSystemCode`, `SourceFileName`, `SourceFileSha256`, `RegisteredUtc` (default) | Mapped by the design; manifest identity still needs implementation. |
| `ctl.SourceFileHashes` | `SourceFileId`, `HashAlgorithm` (default), `HashValue`, `IsVerified` (default), `HashCapturedUtc` (default) | Mapped, but canonical-hash equality is application-enforced. |
| `ctl.SourceFileLocations` | `SourceFileId`, `OriginalPath`, `LocationPathSha256`, `LocationType`/`ObservedUtc`/`IsCurrent` (defaults) | Mapped, but path-hash canonicalization is not defined. |
| `ctl.SourceWorksheets` | `SourceFileId`, `WorksheetName`, `WorksheetOrdinal`, `WorksheetKind` (default) | Mapped; all worksheet inventory cases still require runtime proof. |
| `ctl.IngestionBatches` | `SourceFileId`, `BatchStatus`/`RowsRead`/`RowsWritten` (defaults) | Mapped; status/counter transitions are not database-enforced. |
| `ctl.IngestionWorkItems` | `IngestionBatchId`, `SourceFileId`, `SourceWorksheetId`, `WorkItemOrdinal`, status and counters (defaults) | Mapped; restart ownership is implemented and mock-tested; live SQL ownership remains unverified. |
| `ctl.IngestionCheckpoints` | `IngestionWorkItemId`, `CheckpointSequence`, `CheckpointRowNumber`, `RowsRead`, `RowsWritten`, timestamp/token (defaults) | The checkpoint must be inserted before raw rows in the same transaction. Monotonicity is loader/validator logic. |
| `raw.BnetzaRows` | five lineage IDs, coordinate-derived `SourceIdentifier`, `SourceRowNumber`, `SourceRowKind` (default), `SourceColumnPresenceMask`, `IngestedUtc` (default) | The 47 positional columns are nullable; the first reader slice supplies the non-null coordinate token for every retained row. |
| `raw.KbaRows` | five lineage IDs, coordinate-derived `SourceIdentifier`, `WorksheetName`, `SourceRowNumber`, `SourceRowKind` (default), `SourceColumnPresenceMask`, `IngestedUtc` (default) | The 15 positional columns and `ReferenceDate` mapping are represented; exact copied worksheet name and coordinate token must be enforced. |

The identity columns are generated by SQL Server. Nullable fields include source-file size/timestamp/note, worksheet date/boundaries/count/formula metadata, row hashes, and KBA `ReferenceDate`. Defaults must not be mistaken for a valid classification: the loader should explicitly provide `SourceRowKind`, presence masks, and all lineage values for every raw row.

### Historical blockers before full-import closeout

1. **Phase 1C-B1 has a live connection blocker.** The adapter is target-safe and read-only, and the timeout/endpoint correction is covered by tests, but ODBC Driver 18 cannot establish the approved encrypted local endpoint in the current `ws2025\\codexsandboxoffline` execution identity. The supplied standalone success belongs to `ws2025\\saeed`; the catalog script has not executed.
2. **Phase 1C-A has mock-loader evidence but no live ingestion evidence.** Hashing/preflight reuse, parameterized raw inserts, transaction recovery, reconciliation hooks, DRY-RUN isolation, and target checks are implemented and covered by the fake-adapter test suite; SQL Server write behavior and live row validation remain unverified.
3. **The locked row-hash and path-hash encodings are implemented and fixture-tested.** The reader owns the `raw-row.v1` bytes and path identity; loader conflict and duplicate-registration tests pass. Live SQL collation/driver behavior remains unverified.
4. **Source-hash evidence is application-enforced.** The schema checks that both hash columns are 32 bytes, but does not constrain `ctl.SourceFileHashes.HashValue` to equal `ctl.SourceFiles.SourceFileSha256`, nor does it enforce the approved manifest. The loader and pre-load validator must enforce those relationships without updating immutable evidence.
5. **Formula fidelity remains bounded by the schema.** The schema records only `HasFormulaCells`; it does not store formula expressions, cached-value provenance, or formatting. The no-cache formula policy is fail-closed, and the XML reader plus cached-value decision must be proven with fixtures.
6. **Explicit blank versus missing remains a reader qualification gate.** The SQL representation is defined (`N''` plus bit 1 versus `NULL` plus bit 0), but the XML reader must prove that style-only, explicit-empty, absent, shared-string, error, and formula cells are distinguished without silent collapse.
7. **All-KBA-worksheet SQL preservation is unproven.** The read-only approved-source DRY-RUN enumerated the three workbooks and all 60 worksheets with zero errors; only a future SchemaTest write/validation run can prove SQL registration and raw-row preservation.
8. **8 GB memory behavior is unbenchmarked.** Streaming iteration, shared-string lookup, XML scanning, maximum row width, and bounded error/report buffers have not been measured against the largest approved workbook.
9. **SQL Server Express capacity is unbenchmarked.** There is no measured data-file/log budget, free-space requirement, LOB/index overhead estimate, batch-size limit, timeout policy, or recovery procedure for the nine wide tables. SchemaTest load and crash-recovery tests are required before production authorization.
10. **Live concurrency and crash recovery remain unverified.** The foundation has a process lock, SQL `sp_getapplock` command, coordinate uniqueness checks, checkpoint transactions, retry behavior, and fault-tested rollback in the fake adapter. SchemaTest must verify lock timing, commit tokens, ODBC errors, and actual recovery.
11. **Metadata immutability and cross-table consistency are not database-enforced.** The schema does not itself prevent updates to registered source metadata, bind a hash observation to the canonical file hash, compare raw KBA `WorksheetName` to `ctl.SourceWorksheets`, or enforce monotonic checkpoint counters. Loader checks, permissions, and read-only validation must cover these gaps.

These blockers are design/release blockers, not evidence that the deployed schema is wrong. No production DDL change is authorized by this audit.

### Remaining verification gates

1. **Schema equivalence — complete:** retain the seven-category result record in `docs/schema-comparison-results.md` *(KEEP_LOCAL_AND_USE_TEXT_REFERENCE HRAW-18: historical Mac-local result artifact; not proposed for publication in this merge.)*; no new DDL is required by this milestone.
2. Resolve the approved local ODBC/TLS endpoint, rerun the identity gate, and execute the SELECT-only catalog script; record actual table, constraint, column, index/default, registration, and nine-table row-count results.
3. Implement the XML-first reader and unit tests for the locked source-identifier, path-hash, row-hash, cell-presence, formula/cache, Unicode, width, row-number, worksheet-order, and date-system rules.
4. Benchmark bounded-memory reading on an 8 GB environment and measure SQL Server Express file/log growth, batch size, timeout, and retry behavior.
5. Preserve the completed DRY-RUN evidence: it created no SQL connection, reported `writes_performed = false`, and passed independently for all four approved workbooks.
6. Load only `GermanyEVCharging_SchemaTest`, one workbook at a time, then run the read-only validator and fault-injection tests for rollback, restart, same-payload retry, conflict rejection, and zero-row revalidation.
7. Verify all required non-null mappings, especially coordinate-derived `SourceIdentifier`, KBA `WorksheetName`, presence masks, checkpoint lineage, and worksheet counts/row-retention boundaries.
8. Document source retention, backup/recovery, production permissions, operator confirmation, and a final approval record before considering production mode.

## Previously recorded SQL Server deployment status

The repository previously recorded successful production and SchemaTest DDL deployments. This audit did not reconnect to either database or rerun those queries. The inventory and row counts below are therefore historical status statements, not new runtime evidence; no ingestion or source import is claimed here.

| Previously recorded item | `GermanyEVCharging` | `GermanyEVCharging_SchemaTest` |
|---|---:|---:|
| Deployment | Successful | Successful |
| Tables | 9 | 9 |
| Primary keys | 9 | 9 |
| Unique constraints | 14 | 14 |
| Foreign keys | 11 | 11 |
| Check constraints | 30 | 30 |
| `raw.BnetzaRows` rows | 0 | 0 |
| `raw.KbaRows` rows | 0 | 0 |

The prior production verification also recorded zero rows in `ctl.SourceFiles`. More generally, the repository status says no source import has been performed in either database. This audit did not query those tables.

The prior status also records a `sys.columns`/`EXCEPT` comparison with zero differences. That establishes matching column metadata only; it does not by itself establish identical constraint expressions, foreign-key column mappings, unique-key definitions, or other definition-level details. Those definition-level details are now covered by the verified seven-category comparison recorded above.

## Scope and files

Phase 1 is a lossless raw landing layer for one verified BNetzA workbook and three verified KBA FZ27 workbooks in SQL Server 2025 Express, database `GermanyEVCharging`.

- [`sql/01_create_raw_schema.sql`](../sql/01_create_raw_schema.sql) contains create-if-absent DDL only.
- [`sql/02_validate_raw_ingestion.sql`](../sql/02_validate_raw_ingestion.sql) contains read-only post-ingestion validation queries only.

The schema creates nine tables: seven in `ctl` (`SourceFiles`, `SourceFileHashes`, `SourceFileLocations`, `SourceWorksheets`, `IngestionBatches`, `IngestionWorkItems`, and `IngestionCheckpoints`) and two in `raw` (`BnetzaRows` and `KbaRows`). It does not create BBSR, typed staging, Core, Fact, Dimension, or Power BI objects.

The original XLSX files remain authoritative. SQL Server stores controlled textual cell values and source coordinates; it does not reproduce Excel formatting, formulas, comments, merged-cell layout, or workbook XML byte-for-byte.

## Source mapping and approved shapes

### BNetzA

`raw.BnetzaRows` uses one wide row per source equipment row. The documented target for `SourceRowKind = 'Data'` is 117,662. The table keeps exactly 47 positional Unicode text columns, `col_a` through `col_au`, including the six repeated connector groups. No connector-count interpretation is made in Phase 1.

The positional sequence is:

`col_a`, `col_b`, `col_c`, `col_d`, `col_e`, `col_f`, `col_g`, `col_h`, `col_i`, `col_j`, `col_k`, `col_l`, `col_m`, `col_n`, `col_o`, `col_p`, `col_q`, `col_r`, `col_s`, `col_t`, `col_u`, `col_v`, `col_w`, `col_x`, `col_y`, `col_z`, `col_aa`, `col_ab`, `col_ac`, `col_ad`, `col_ae`, `col_af`, `col_ag`, `col_ah`, `col_ai`, `col_aj`, `col_ak`, `col_al`, `col_am`, `col_an`, `col_ao`, `col_ap`, `col_aq`, `col_ar`, `col_as`, `col_at`, `col_au`.

`SourceIdentifier` is the coordinate-derived lineage token defined in `docs/raw-loader-design.md` *(OWNER_REVIEW HRAW-17: Mac-local historical design artifact; not proposed for publication in this merge.)*, not a claimed business key. The immutable deduplication coordinate is `(SourceFileId, SourceWorksheetId, SourceRowNumber)`; no source column is silently mapped into the identifier.

### KBA FZ27

`raw.KbaRows` uses one wide row per retained worksheet row and keeps exactly 15 positional Unicode text columns, `col_a` through `col_o`. It preserves worksheet headers, metadata, footnotes, blank rows, suppression markers, notes, and other source text according to the loader’s row-retention policy. The approved scope is three workbooks and 60 worksheets.

KBA suppression symbols and explanatory text remain text. They must not be converted to numeric zero, discarded as parse failures, or silently changed to `NULL`.

Both raw tables retain `SourceFileId`, `SourceWorksheetId`, `IngestionBatchId`, `IngestionWorkItemId`, and `IngestionCheckpointId`. The KBA table also retains `ReferenceDate` and a copied `WorksheetName`; the copied name must equal the registered worksheet name.

## Types and missing-value semantics

- All 47 BNetzA and 15 KBA source columns are `nvarchar(max)`. This preserves Unicode, locale-specific text, suppression markers, and valid source values without an early numeric/date conversion.
- `nvarchar(max)` is not used in any unique key. Raw-row uniqueness uses compact integer lineage columns.
- `SourceRowNumber` is the original one-based Excel row number, not a SQL identity.
- `SourceRowSha256` is the versioned loader-calculated `GermanyEVCharging.raw-row.v1` payload hash for conflict detection and audit; it is not the deduplication key.
- `SourceColumnPresenceMask` is six bytes for BNetzA and two bytes for KBA. Bit 0 is `col_a`, bit 1 is `col_b`, and so on. Unused high bits must be zero.

The mask has one defined interpretation:

| State | Raw value | Presence bit |
|---|---|---:|
| Value | Exact Unicode source text, including intentionally preserved whitespace and symbols | 1 |
| Blank | `N''` for an explicit empty cell | 1 |
| Missing | `NULL` when the cell is outside the extracted row range or unavailable | 0 |

The validator checks that each bit agrees with `NULL` versus non-`NULL` and that unused bits are zero. The reader treats an empty value-bearing string cell as explicit blank; a style-only `<c>` with no formula, value, or string content is absent for this phase because formatting is not landed. If a workbook reader cannot distinguish these states, that limitation must be recorded; the XLSX remains authoritative.

For formula cells, the raw value is the cached/displayed value supplied by the XML-qualified reader, with the presence bit set; a formula without a cached result fails closed before writing. The formula expression is included in the versioned row hash but not reconstructed in the current schema. `ctl.SourceWorksheets.HasFormulaCells` records that formulas were observed.

## Immutable identity, hash evidence, and locations

`ctl.SourceFiles` defines a workbook version by content identity:

- `SourceFileSha256` is a required 32-byte SHA-256 value.
- `(SourceSystemCode, SourceFileSha256)` is unique.
- A path may therefore be reused by later content versions.
- The same content may be observed at multiple paths without creating another version.

`ctl.SourceFileHashes` is an append-only verification-evidence ledger, not a current verification-state table. `IsVerified` describes the individual captured observation; it is not a current flag to be updated in place. The unique observation key de-duplicates an identical observation for a source-file version. The canonical identity remains `ctl.SourceFiles.SourceFileSha256`, and validation reports any observation that differs from it.

`ctl.SourceFileLocations` stores the full observed path in `OriginalPath`. Because that value can be up to 2,048 Unicode characters, its uniqueness key is the separately supplied 32-byte `LocationPathSha256`, not the path text itself. The hash uses the documented Windows lexical canonicalization and `GermanyEVCharging.location.v1` domain prefix; file content identity remains the approved workbook SHA-256.

`ctl.SourceWorksheets` stores every in-scope worksheet. `(SourceFileId, WorksheetName)` and `(SourceFileId, WorksheetOrdinal)` are unique. `ReferenceDate`, header/used-row metadata, row counts, and formula presence are loader observations and may be nullable. When populated, `ReportedRowCount` must use the same row-retention policy as the corresponding raw table so the completeness comparison is meaningful.

## Idempotency, checkpoint transactions, and conflicts

The loader contract is:

1. Hash each original workbook before loading. Register or reuse `ctl.SourceFiles` by `(SourceSystemCode, SourceFileSha256)`, never by path alone.
2. Register the observed location and every worksheet.
3. Create one batch and one work item per worksheet.
4. Read bounded row ranges. Before inserting a coordinate already present, compare `SourceRowSha256` when both hashes are available. An identical coordinate/hash is a retry; a different hash is an immutable-row conflict and must fail the work item for review.
5. In one transaction, insert the checkpoint boundary, insert the new raw rows with its `IngestionCheckpointId`, update work-item and batch counters, and commit. The raw rows and checkpoint are linked by foreign key; a rollback removes both.
6. On restart, resume after the last committed checkpoint. The source-coordinate unique constraint is the final duplicate guard.
7. Mark work items and batches `Completed` only after all intended rows and worksheets pass validation.

`RowsWritten` is cumulative for a work item. A revalidation batch may write zero new rows because all source coordinates already exist. That is valid. The validator therefore reconciles the immutable total in `raw` with worksheet metadata and committed row boundaries; it does not compare the latest attempt’s zero `RowsWritten` with the historical raw total.

The schema does not silently overwrite a raw row. The unique source-coordinate constraints reject a second version, and the loader must reject a different incoming row hash before insert. The static conflict query in `02_validate_raw_ingestion.sql` must return no rows; a rejected incoming conflict is not allowed to become a second raw version.

## Validation workflow

Run the read-only queries in `02_validate_raw_ingestion.sql` only after the loader has completed. The validator is deliberately scoped to four independent manifest entries:

1. `Ladesaeulenregister_BNetzA_2026-09-30.xlsx`
2. `fz27_202601.xlsx`
3. `fz27_202604.xlsx`
4. `fz27_202607.xlsx`

The finalized manifest is embedded in `02_validate_raw_ingestion.sql`:

| Source system | Snapshot date | Filename | SHA-256 |
|---|---|---|---|
| BNETZA | 2026-09-30 | `Ladesaeulenregister_BNetzA_2026-09-30.xlsx` | `1e82c1734b17e17e51092a0f9460a5e204888569fb12aa5940b30e9cdb726342` |
| KBA | 2026-01 | `fz27_202601.xlsx` | `29ab2eaa178a1c6a3463d5cad707fee1e762241304ae6bb08c29702d6e6aea31` |
| KBA | 2026-04 | `fz27_202604.xlsx` | `28fffaa7d2f21ede6d7f6988a717b749b759a308755c472df4d391c73a0653e7` |
| KBA | 2026-07 | `fz27_202607.xlsx` | `d6a26702fa6f8358cc5f0e15e88c04ac6c36527be404058674138dd9571bc803` |

Each 64-character hexadecimal value is converted with SQL Server binary style 2 to `varbinary(32)` and round-tripped for validation. The validator matches each source by `(SourceSystemCode, SourceFileName, SourceFileSha256)` and requires a verified `ctl.SourceFileHashes` observation for that exact version. A missing exact snapshot returns `NOT_LOADED`; a same-name but different snapshot returns `FAIL_HASH_MISMATCH`; and a registered snapshot without a verified observation returns `FAIL_UNVERIFIED`.

The validator reports:

- canonical source hashes and verified hash observations for all four workbooks;
- the BNetzA data-row count of 117,662 in the approved workbook;
- exactly 47 BNetzA and 15 KBA positional columns;
- exactly three approved KBA workbooks and 60 approved KBA worksheets;
- duplicate source coordinates and impossible multi-version row conflicts;
- exact KBA `WorksheetName` versus `ctl.SourceWorksheets` consistency;
- source-file, worksheet, batch, work-item, and checkpoint lineage;
- presence-mask bit/null consistency and unused-mask bits;
- checkpoint/raw-row linkage, monotonic cumulative counters, and checkpoint boundary consistency;
- per-worksheet and per-workbook completeness;
- a non-numeric KBA text review report. Non-numeric text is expected for suppression symbols, notes, labels, and similar source content; it is not an automatic failure.

Historical source versions remain valid records. Counts must always use the four approved `SourceFileId` values resolved from the exact manifest hash matches, never every historical version in `ctl`. A historical row with the same filename cannot satisfy a different expected hash.

## Constraint and lineage inventory

The previously recorded inventory in each database is nine primary keys, 14 unique constraints, 11 foreign keys, and 30 check constraints across nine tables; this audit did not rerun the inventory query. The DDL contains compact source-coordinate unique constraints on both raw tables, unique source-system/hash identity, unique worksheet name/ordinal per file, composite work-item lineage constraints, and checkpoint sequence/row uniqueness. Raw rows retain the original composite lineage foreign key and add a checkpoint/work-item foreign key. Check constraints enforce source-system codes, SHA-256 lengths, nonnegative counters, positive row coordinates, allowed row kinds, and mask/hash lengths.

The inventory count is not a definition comparison. The verified seven-category result in `docs/schema-comparison-results.md` *(KEEP_LOCAL_AND_USE_TEXT_REFERENCE HRAW-18: historical Mac-local result artifact; not proposed for publication in this merge.)* compares actual key columns, foreign-key columns and referenced columns, unique indexes/constraints, default/check expressions, disabled/untrusted status, index definitions, and column collation/computed metadata. The zero-difference result closes schema validation; it does not replace ingestion validation.

The DDL is create-if-absent rather than a migration framework. If any table already exists with an older definition, especially without `IngestionCheckpointId`, the difference must be reviewed and migrated explicitly; the script does not alter an existing object.

## Assumptions and limitations

- Phase 1 covers BNetzA and KBA FZ27 only. BBSR remains deferred until geographic compatibility is validated.
- The 47 and 15 columns are positional source columns. Semantic header mapping belongs in a later reviewed transformation.
- `SourceIdentifier` is a stable coordinate token for the same approved file and worksheet order; it is not asserted to be a business key or a source-system identifier.
- KBA `ReferenceDate` is nullable; no date is inferred from an ambiguous worksheet label.
- The DDL does not enforce immutability through triggers. Production permissions should prevent updates/deletes to approved source identity, hash evidence, coordinates, checkpoints, and committed raw rows.
- The original XLSX files must be retained under controlled storage.
- Charging-point reconciliation to 211,253 belongs to the later Core stage and must not rewrite the Phase 1 BNetzA equipment-row check of 117,662.

## Historical next steps before full-import closeout

1. Treat the verified schema comparison as complete; do not modify production DDL for this milestone.
2. Review `docs/raw-loader-design.md` *(OWNER_REVIEW HRAW-17: Mac-local historical design artifact; not proposed for publication in this merge.)*, including its locked reader decisions, target-database safety gate, first implementation slice, and unresolved risks.
3. Run the existing reader tests, mock loader tests, and connection-safety tests under the pinned Python runtime; the current suite completed with `48/48` tests passing.
4. Run a DRY-RUN against each approved workbook, reconcile every workbook and worksheet independently, and resolve all failures before any write. The Phase 1C-A approved-source run completed `PASS` with `117,662` BNetzA data rows, `60` KBA worksheets, four matching file hashes, zero errors, and no database connection.
5. Load each workbook independently into SchemaTest and run the validator against its approved `SourceFileId` only after reader qualification.
6. Only after raw ingestion approval, build typed staging/Core and then the analytical/Power BI layers.

## SchemaTest database and script

The repository records the following SchemaTest database and verified catalog
evidence on 2026-11-14. The counts and empty-table result were supplied from a
successful read-only connection under `ws2025\saeed`; the new Python runner
still requires manual execution before Phase 1C-B1 can close:

- Database: `GermanyEVCharging_SchemaTest`
- Schema deployment: successful
- Tables: 9
- Primary keys: 9
- Unique constraints: 14
- Foreign keys: 11
- Check constraints: 30
- Raw source rows: 0

The test DDL script is `sql/test/01_create_raw_schema_schematest.sql` *(KEEP_LOCAL_AND_USE_TEXT_REFERENCE HRAW-11: historical Mac-local SQL artifact; not proposed for publication in this merge.)*. It is a static SchemaTest copy of the raw-schema DDL whose execution target is `GermanyEVCharging_SchemaTest`, so the schema can be reviewed or tested separately from production. The test deployment is complete; no source data has been imported.

## Phase 1C-B1 metadata contract correction

The prior `RowCount` syntax failure and correction are recorded above: SQL
Server rejected the unquoted reserved alias, so the read-only row-count query
now uses `ActualRowCount` consistently in the runner and standalone SQL.

The previous confirmed failure was metadata-only and did not authorize a schema
change. `ctl.SourceFiles.SourceFileLastWriteUtc` is declared by the
authoritative DDL as `datetime2(3) NULL`. SQL Server reports the tuple
`('datetime2', 7, 23, 3, True, False, False, None)`, while the old Python
contract incorrectly expected precision 27. The contract now validates type,
byte length, precision, scale, nullability, identity, computed status, and
applicable collation for all 153 columns in all nine `ctl`/`raw` tables. Because
the DDL contains no computed columns or explicit `COLLATE` clauses, computed is
false everywhere and character columns must use the database default collation.

The complete temporal audit found 11 `datetime2(3)` columns, all with
`max_length = 7`, precision 23, scale 3, non-identity, and non-computed:

| Table | Columns | Nullability |
|---|---|---|
| `ctl.SourceFiles` | `SourceFileLastWriteUtc`, `RegisteredUtc` | NULL, NOT NULL |
| `ctl.SourceFileHashes` | `HashCapturedUtc` | NOT NULL |
| `ctl.SourceFileLocations` | `ObservedUtc` | NOT NULL |
| `ctl.IngestionBatches` | `StartedUtc`, `CompletedUtc`, `LastCheckpointUtc` | NULL, NULL, NULL |
| `ctl.IngestionWorkItems` | `LastCheckpointUtc` | NULL |
| `ctl.IngestionCheckpoints` | `CommittedUtc` | NOT NULL |
| `raw.BnetzaRows` | `IngestedUtc` | NOT NULL |
| `raw.KbaRows` | `IngestedUtc` | NOT NULL |

The contract helper explicitly distinguishes `datetime2(0)` as 6 bytes/precision
19/scale 0, `datetime2(3)` as 7 bytes/precision 23/scale 3, and `datetime2(7)`
as 8 bytes/precision 27/scale 7. Regression tests reject incorrect precision,
scale, length, nullability, and identity. The independent test fixture covers
all 153 DDL column definitions. Static audit found no additional DDL mismatch;
the live runner still must prove the deployed catalog agrees.

Executed local validation:

```powershell
& 'C:\Users\saeed\AppData\Local\Python\pythoncore-3.13-64\python.exe' -m py_compile raw_loader/loader.py raw_loader/__init__.py tools/validate_adapter_readonly.py tests/test_raw_loader.py tests/test_raw_reader.py tests/test_validate_adapter_readonly.py
& 'C:\Users\saeed\AppData\Local\Python\pythoncore-3.13-64\python.exe' -m unittest discover -s tests -p 'test_*.py' -v
& 'C:\Users\saeed\AppData\Local\Python\pythoncore-3.13-64\python.exe' tools\validate_adapter_readonly.py --dry-run
```

Compilation passed, the complete suite passed `48/48`, the dry-run reported no
connection and no writes, the generated catalog query remained SELECT-only,
and no reserved row-count alias remains. The manual live command is:

```powershell
& 'C:\Users\saeed\AppData\Local\Python\pythoncore-3.13-64\python.exe' tools\validate_adapter_readonly.py
```

Run it under `ws2025\saeed`. This was the pre-closure gate; the supplied live
result later returned `PASS`. Any genuine deployed-column mismatch must still
be reported as a blocker rather than corrected in the database.

## Current DATE metadata failure and exhaustive catalog audit

The current confirmed live failure is `ctl.SourceWorksheets.ReferenceDate`.
The old Python expectation was
`('date', 3, 0, 0, True, False, False, None)`; the supplied SQL Server result
was `('date', 3, 10, 0, True, False, False, None)`. SQL Server documents
`date` as a fixed 3-byte type with precision 10 and scale 0. The corrected
contract records `(length=3, precision=10, scale=0)` for both DDL `date`
columns, with the existing nullable, identity, computed, and collation rules.
The DDL was not changed.

The full static contract audit covers all 153 columns across nine tables. It
independently verifies the SQL Server metadata rules for every type in the DDL:
numeric-based `bigint`, `int`, `smallint`, and `bit` retain precisions 19, 10,
5, and 1; `date` is 10; `datetime2(3)` is 23 with scale 3; and
`uniqueidentifier`, character, and binary types use precision/scale 0. Lengths
are byte lengths (`nvarchar` is twice its declared character length and
`nvarchar(max)` is -1). Character columns use the database default collation;
non-character columns use NULL; all DDL columns are non-computed. The audit
found no additional static mismatch. These rules are based on Microsoft's
[`sys.columns` documentation](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-columns-transact-sql?view=sql-server-ver17),
the [`date` type reference](https://learn.microsoft.com/en-us/sql/t-sql/data-types/date-transact-sql?view=sql-server-ver17),
and [precision, scale, and length guidance](https://learn.microsoft.com/en-us/sql/t-sql/data-types/precision-scale-and-length-transact-sql?view=sql-server-ver15).

The validator now fetches the entire read-only catalog first and compares all
153 expected columns. It reports every property-level mismatch with table,
column, property, expected value, and actual value; reports missing and
unexpected columns; and continues independent safe catalog checks where their
result sets are available. Query and validation failures are retained rather
than ignored. Any mismatch or error produces `FAIL` and a nonzero exit code,
with connection details sanitized from error output.

The pinned Python 3.13 compilation passed, the full suite passed `48/48`, and
the dry-run confirmed no database connection and no writes. Real SchemaTest
validation is still pending. Run manually under `ws2025\saeed`:

```powershell
& 'C:\Users\saeed\AppData\Local\Python\pythoncore-3.13-64\python.exe' tools\validate_adapter_readonly.py
```

Historical pre-closure instruction; the supplied live result later returned
`PASS`.

## Phase 1C-B1 CHECK metadata correction (2026-11-19)

The latest supplied live results report 30 CHECK constraints and 49
property-level mismatches: 27 for `ParentColumnId` and 22 for
`UsesDatabaseCollation`. All 30 constraints had at least one mismatch. The
database contained zero rows and the run performed no writes.

The parent-ID root cause is now corrected from SQL Server semantics. Although
the DDL places all named CHECKs in table constraint lists, SQL Server records
the 27 checks whose expressions depend on one column with that column's
catalog ordinal. The three expressions that depend on both `RowsRead` and
`RowsWritten` remain table-level with `parent_column_id=0`. The Python contract
now records each DDL dependency set, derives the single-column ID from the
authoritative column order, and validates both `ParentColumnId` and the joined
`ParentColumnName`. Schema/table associations and the full referenced-column
set are also checked.

For the retained row-level evidence:

```text
CK_ctl_SourceFiles_SourceSystem
definition:                 ([SourceSystemCode]='KBA' OR [SourceSystemCode]='BNETZA')
parent_column_id:           2
parent_column_name:         SourceSystemCode
uses_database_collation:    1
is_disabled:                0
is_not_trusted:             0
is_not_for_replication:     0
is_system_named:            0
```

The DDL remains:

```sql
CONSTRAINT CK_ctl_SourceFiles_SourceSystem
    CHECK (SourceSystemCode IN ('BNETZA', 'KBA')),
```

The definition comparator accepts only SQL Server's narrow `IN`-literal-set
to pure equality-`OR` presentation rewrite. It rejects changed literals,
columns, operators, collations, and boolean structure. Status flags remain
strictly checked, and missing, unexpected, duplicate, or wrongly associated
constraints are collected before returning `FAIL`.

The 22 collation mismatches exposed a separate invalid assumption. SQL Server's
`uses_database_collation` is engine-derived dependency metadata; visible text
comparisons and explicit `COLLATE` clauses are not a sufficient predictor. The
reviewed baseline is `sqlserver-check-metadata-v1`, tied to SQL Server 2017+
catalog semantics, database collation `SQL_Latin1_General_CP1_CI_AS`, and the
authoritative `sql/01_create_raw_schema.sql`. It expects 1 for all 30 checks,
consistent with the supplied aggregate and retained row. This is not a blind
copy of live values. The final Results1.csv and Results2.csv artifacts now
provide the exact product build and complete row-level export; the final
binding is recorded in reports/phase-1c-b1-final.json.

The local regression suite covers single-column table-declared CHECKs,
multi-column CHECKs, wrong parent IDs, wrong referenced columns, incorrect
collation dependency, disabled/untrusted checks, altered logical expressions,
missing/unexpected checks, and simultaneous mismatches. The focused validator
tests pass as part of the complete 61/61 suite; compilation also passed. The
validator dry-run confirmed no connection attempt and no writes. No live SQL,
DDL, database configuration,
production database, source XLSX, or Power BI artifact was changed.

Manual verification under `ws2025\saeed`:

```powershell
& 'C:\Users\saeed\AppData\Local\Python\pythoncore-3.13-64\python.exe' tools\validate_adapter_readonly.py
```

The later supplied live evidence supersedes the pending state: the corrected
read-only runner completed `11/11` catalog queries with zero column and CHECK
mismatches, zero validation errors, and zero rows in all nine tables. The
final Results1.csv and Results2.csv evidence below supersedes the earlier
open-build and open-row-export wording before the next write gate.

## Final Phase 1C-B1 closure and limited B2 handoff

The final evidence report is
`reports/phase-1c-b1-final.json` *(KEEP_LOCAL_AND_USE_TEXT_REFERENCE HRAW-06: historical Mac-local evidence; not proposed for publication in this merge.)*. It
records the approved target, live result provenance, all catalog totals,
`sqlserver-check-metadata-v1` binding, local `64/64` mock tests, and the fact
that no writes, DDL, production access, source changes, Power BI changes, or
package installation occurred.

The limited B2 test is intentionally only two disposable sample workbooks:
100 BNetzA equipment rows plus its grouped/header rows, and one KBA `FZ 27.1`
worksheet with one header and one data row. Expected first-load counts are
`102` BNetzA raw rows, `2` KBA raw rows, two source registrations at each
metadata layer, two work items, and two checkpoints. Passing this sample does
not complete any full worksheet or workbook. The detailed plan and command are
in `docs/limited-schematest-import-plan.md` *(OWNER_REVIEW HRAW-16: Mac-local historical plan with unresolved local dependencies; not proposed for publication in this merge.)*.
## Final B1 evidence and full-ingestion metadata handling

The final Results1.csv and Results2.csv evidence supersedes the earlier
baseline-open wording. It binds the CHECK review to SQL Server 2025 Express
64-bit, ProductVersion 17.0.1000.7, ProductLevel RTM, and
SQL_Latin1_General_CP1_CI_AS. Results2.csv contains 30 records, split into
27 column-level and 3 table-level constraints, with all reviewed status flags
zero and UsesDatabaseCollation equal to 1. The two evidence hashes and the
baseline binding are recorded in reports/phase-1c-b1-final.json.

The BNetzA limited sample intentionally excludes the six pre-header Metadata
rows and three Blank rows present in the approved full workbook. Future full
ingestion will re-read the approved workbook and retain those original
coordinates as Metadata or Blank rows. The grouped header remains reader-kind
GroupedHeader and is stored as SQL Header because the current CHECK contract
does not include GroupedHeader. The limited copy's omission is scope
selection, not silent data loss or full-workbook completion.

## Phase 1C-B2 original-source correction

The earlier disposable two-row description is superseded. The approved
dry-run reads the original verified workbooks and selects a contiguous prefix:
BNetzA worksheet `Ladesäulenregister` ordinal 1, Excel rows 1–111 with 100
`Data` rows; KBA worksheet `FZ 27.1` ordinal 4, Excel rows 1–28 with 17
genuine `Data` rows. The KBA structural boundaries are preamble 1–7, header
8, data 9–25, subtotal 26, blank 27, and footnote 28.

The BNetzA source hash is
`1e82c1734b17e17e51092a0f9460a5e204888569fb12aa5940b30e9cdb726342`; the KBA
source hash is
`29ab2eaa178a1c6a3463d5cad707fee1e762241304ae6bb08c29702d6e6aea31`.
Full worksheet metadata, including BNetzA's 117,673 rows and KBA's 28 rows,
is kept distinct from selected and committed counts. The expected first-load
counts are `2/2/2/2/2/2/2/111/28` in the nine-table order, with two
checkpoints at batch size 200.

The bounded path leaves existing work-item and batch status `Running` and
cannot claim full completion. Future full ingestion re-verifies the source
hash and resumes after the committed source boundary. The dry-run report is
`reports/limited-original-source-dry-run.json` *(KEEP_LOCAL_AND_USE_TEXT_REFERENCE HRAW-05: historical Mac-local evidence; not proposed for publication in this merge.)*;
no SQL connection or DML occurred, and the full Python suite passes `86/86`.
## Phase 1C-B2 original-source safety correction (2026-11-19)

The approved first-load contract is fixed at batch size 200 and the original
source scope is unchanged: BNetzA rows 1-111 (111 raw rows, 100 `Data`) and
KBA `FZ 27.1` rows 1-28 (28 raw rows, 17 `Data`). From an empty target the
nine-table counts are:

`ctl.SourceFiles=2`, `ctl.SourceFileHashes=2`,
`ctl.SourceFileLocations=2`, `ctl.SourceWorksheets=2`,
`ctl.IngestionBatches=2`, `ctl.IngestionWorkItems=2`,
`ctl.IngestionCheckpoints=2`, `raw.BnetzaRows=111`, and `raw.KbaRows=28`.

The import wrapper now validates the actual connected identity and the
reviewed schema contract before DML, then requires all nine tables to be
empty. It never deletes or resets records. Each workbook load is persisted as
an independent outcome, including confirmed commits, rollbacks, partial
success, and unknown commit state. A failed run reconciles committed state and
blocks retry.

Before `PASS`, independent SELECTs compare source-derived values with SQL
payloads, masks, row hashes, coordinates, lineage, row-kind distributions,
worksheet metadata, checkpoint boundaries, counters, duplicate coordinates,
and recomputed chains. Stored hash values alone are not accepted as payload
evidence. The bounded KBA worksheet may reach worksheet EOF while the workbook
remains incomplete because 19 worksheets are unprocessed; a later full pass
resumes idempotently without inserting duplicates.

This correction was prepared only. No SQL connection, write, DDL change,
production access, source XLSX modification, or Power BI change occurred.

## Phase 1C-B2 reconciliation correction

The actual first import committed 139 RAW rows: 111 BNetzA rows and 28 KBA
rows. The nine table counts matched expectations, payload round-trip was
`PASS`, recomputed row-hash and presence-mask chains matched, and duplicate
coordinates were zero. The original overall reconciliation report remains
unchanged as historical evidence and contains only KBA lineage failures: one
worksheet, 28 rows, and one checkpoint.

SSMS independently recorded KBA worksheet ordinal/identity `4/2` and work-item
ordinal/identity `4/2`, with batch ID 2, checkpoint ID 2, sequence 1, boundary
28, and 28 rows read/written. The validator’s prior failure was a worksheet
identity-resolution miss that cascaded to row/checkpoint checks; because the
old report omitted comparisons and Python types, it did not demonstrate a
stored-data defect.

The corrected validator now resolves generated IDs through verified file and
worksheet identity plus actual composite control relationships. It never
assumes `WorksheetOrdinal == SourceWorksheetId` or
`WorkItemOrdinal == IngestionWorkItemId`, and it retains strict failures for
bad foreign keys, checkpoint associations, names, dates, payloads, hashes,
masks, counters, and coordinates. Regression tests include nonsequential
identity values and the live KBA ordinal/ID shape.

Committed-state revalidation is a separate read-only operation and does not
require an empty database:

```powershell
& 'C:\Users\saeed\AppData\Local\Python\pythoncore-3.13-64\python.exe' tools\validate_committed_reconciliation_readonly.py `
  --report 'reports\phase-1c-b2-readonly-validation-next.json'
```

## Phase 1C-B2 final closure (2026-11-19)

The approved original-source import completed successfully and is closed PASS.
The committed state is 111 BNetzA rows plus 28 KBA rows (139 RAW rows), with
2 rows in each of the seven control tables and 153 records overall.
`Ladesäulenregister` is worksheet 1; KBA `FZ 27.1` is worksheet 4 with
reference date `2026-01-01`.

The initial live read-only report had 30 KBA lineage failures. The demonstrated
cause was `worksheet = scan.worksheets[0]`, which selected `Deckblatt`/1 rather
than verified `FZ 27.1`/4. The corrected selection is driven by verified source
scope and eliminated every failure without altering committed SQL data. The
successful evidence report is
`reports/phase-1c-b2-readonly-validation-next.json`, SHA-256
`4323a9b97442e27f7ce40329cb2f67a5288fafc15d65a6e25f39116fba4d3b1f`.

Payload round-trip equality, recomputed row-hash and presence-mask chains,
lineage, checkpoint state, and duplicate-coordinate checks pass. Historical
successful and failed evidence remains preserved and is indexed in
`reports/phase-1c-b2-final.json` *(KEEP_LOCAL_AND_USE_TEXT_REFERENCE HRAW-07: historical Mac-local evidence; not proposed for publication in this merge.)*. Full
BNetzA coverage, the other 19 KBA worksheets, and the rollback integration
test remain outstanding. The rollback test is planned only in
`docs/transaction-rollback-test-plan.md` *(OWNER_REVIEW HRAW-20: Mac-local historical plan with unresolved fixture dependencies; not proposed for publication in this merge.)*
and has not been executed.

No live SQL connection was opened by Codex; phase status remains
`COMMITTED_REVALIDATION_PENDING` until the manual validation succeeds.

## Phase 1C-B2 worksheet-selection fix

The demonstrated root cause was the shared pre-fix expression
`worksheet = scan.worksheets[0]` at old line 461 of
`tools/run_limited_schematest_import.py`, plus dependent first-worksheet reads
at old lines 698-699, 718, 738, and 744. It selected KBA `Deckblatt`, ordinal
1, rather than the verified `FZ 27.1`, ordinal 4 selection. That caused the
worksheet lookup to miss and cascaded into row/checkpoint lineage failures.

The corrected path is:

```python
worksheet, selection = _resolve_verified_selected_worksheet(
    scan, selected_rows.get(system, ())
)
```

The resolved source worksheet is used consistently by registration, work-item,
checkpoint, row metadata, and lineage evidence. The selection must be exactly
one verified name/ordinal pair with exactly one scan match. Generated SQL IDs
remain dynamic and are resolved through composite relationships; genuine
relationship defects remain failures.

The legacy-selector regression reproduces worksheet/row/checkpoint failures;
the corrected `Deckblatt`, `Impressum`, `Inhaltsverzeichnis`, `FZ 27.1`
inventory regression passes. Tests also cover arbitrary IDs and wrong source
identity relationships. Existing data remains 111 BNetzA plus 28 KBA rows and
the nine expected counts. No database changes were made.
Compilation and the full Python suite passed: 91/91 tests.

Archived evidence: `reports/archive/phase-1c-b2-worksheet-selection-fix/`
contains the read-only failure (`aba9e795aacda7ae46f84fa2704e4e28cb586f7ac194b5b9cf3cb63f8fe555b8`)
and previous import failure (`76561c8c84cfdc58b723dcb9da15176acb5f751efa9ac1427a96a0ac765f1193`).

Next manual read-only command:

```powershell
& 'C:\Users\saeed\AppData\Local\Python\pythoncore-3.13-64\python.exe' tools\validate_committed_reconciliation_readonly.py `
  --report 'reports\phase-1c-b2-readonly-validation-next.json'
```
## Phase 1C-B3 database clone handoff

The validated SchemaTest state was preserved as the clone source, and the
transaction-test destination `GermanyEVCharging_TransactionTest` has now
passed the guarded read-only validation. Evidence is
`sql/test/07_validate_transactiontest_clone_readonly5.csv` *(OWNER_REVIEW HRAW-14: historical CSV is missing from the Mac checkout; it is not proposed for publication in this merge.)*
with 56/56 checks PASS and zero differences. No production access, SchemaTest
modification, database reset, or live transaction integration execution
occurred during this handoff.
## Phase 1C-B4 preparation boundary

The full original-source runner was prepared with a dry-run default and then
executed by the separately authorized operator against SchemaTest. Its
preserved completion and the exit-code correction are recorded in
[`docs/full-original-source-import-closure.md`](full-original-source-import-closure.md).

## Phase 1C-B7 transaction gate closure (2026-11-20)

The transaction integration gate is now `PASS` and closed as
`TRANSACTION_INTEGRATION_COMPLETED`; the next handoff is
`READY_FOR_FULL_IMPORT`. The authoritative report is
`reports/transaction-integration-final.json` *(KEEP_LOCAL_AND_USE_TEXT_REFERENCE HRAW-10: historical Mac-local evidence; not proposed for publication in this merge.)*,
SHA-256
`f1f7775855a5300b904b3f68678d7256cae6faac5f4f4491b82c56a79e2bff9c`.
It confirms 166 records, 143 RAW rows (111 BNetzA and 32 KBA), three
checkpoints, zero duplicate coordinates, zero relevant locks, zero relevant
transactions, and no final-validation writes. Historical reports and their
statuses remain unchanged, including the documented recovery-session evidence
limitation.

The existing full-source runner was subsequently executed against SchemaTest.
Its historical command was:

```powershell
& 'C:\Users\saeed\AppData\Local\Python\pythoncore-3.13-64\python.exe' `
  tools\run_full_original_source_import.py `
  --source-root 'C:\PowerBI\EVChargingRaw' `
  --batch-size 200 `
  --confirm-schematest-write `
  --report reports\full-original-source-import.json
```

The completed report reconciles 4 workbooks, 61 worksheets, 117,673 retained
BNetzA rows, 117,662 BNetzA Data rows, 62,181 retained KBA rows, 61,173 KBA
Data rows, 450,990 KBA populated cells, 179,854 retained rows, 178,835 Data
rows, and 940 checkpoints. See the full closure for the preserved report hash,
the historical `EXIT_CODE: 1`, the confirmed CLI defect, and the single
read-only resource-measurement command. At that earlier handoff point,
production remained unauthorized; the later production closeout is recorded
below.

## Phase 1C-B8 full-import closeout and production review (2026-11-20)

The full four-workbook SchemaTest import and independent reconciliation are
closed `PASS`. The preserved result is 4 source hashes, 61 worksheets,
117,673 retained BNetzA rows, 62,181 retained KBA rows, 179,854 RAW rows,
180,932 total database records, 940 checkpoints, zero payload mismatches,
zero duplicate coordinates, and zero lineage failures. The historical operator
`EXIT_CODE: 1` remains a preserved CLI result, not an ingestion failure; the
root cause and corrected exit contract are in the full-import closure.

The supplied resource record is current post-import state, not historical peak
usage: MDF `200 MiB` allocated/`172.38 MiB` used, LDF `136 MiB` allocated,
`336 MiB` total allocated, SQL Server physical memory `1,064,784 KiB`, system
available memory `1,599,548 KiB`, and C: free space `89,641 MiB`. The import
took `00:09:20.6639386`. An initial local `sqlcmd` attempt failed during
certificate validation; a local-only retry with `-C` succeeded. Because `-C`
trusts the server certificate, it is permitted only for this local SchemaTest
measurement and is not a production certificate policy.

At that historical review point, production RAW ingestion was a review item,
not an authorized operation.
The existing runner is deliberately SchemaTest-only and rejects the
`GermanyEVCharging` production target. No approved production implementation
or exact production command exists. Before any separate approval, the target
would require a trusted certificate, exact server/machine/instance/database/
login identity checks, explicit production confirmation, least-privilege
permissions, a read-only target-state preflight, controlled source retention
and recovery evidence, fixed batch size `200`, checkpoint-only resume, and
independent reconciliation of all four verified workbooks. Expected results
are 117,673 retained BNetzA rows, 62,181 retained KBA rows, 179,854 RAW rows,
180,932 total records, and 940 checkpoints, with zero payload, coordinate, or
lineage failures. BBSR remains outside this scope.

The only available command for this review is the existing no-SQL source
preflight; it does not authorize or enable production writes:

```powershell
& 'C:\Users\saeed\AppData\Local\Python\pythoncore-3.13-64\python.exe' `
  tools\run_full_original_source_import.py `
  --source-root 'C:\PowerBI\EVChargingRaw' `
  --batch-size 200 `
  --dry-run `
  --report reports\full-original-source-import-production-review-dry-run.json
```

Do not substitute the production database name into the historical SchemaTest
command. No production connection, write, schema change, memory change, or
new ingestion decision is made by this review.

## Phase 1C-B9 production RAW import preparation (2026-11-20)

The separately authorized implementation is now in
`tools/run_full_original_source_import.py`. Production execution is guarded
by `--confirm-production-write` and targets only
`localhost\SQLEXPRESS`, machine `ws2025`, instance `SQLEXPRESS`, database
`GermanyEVCharging`, and Windows login `ws2025\saeed`.

The guarded path validates the connected identity, the reviewed nine-table
schema contract, an empty production baseline, absence of records matching any
of the four approved source hashes/names, and at least 1 GiB free on each
database volume before DML. It repeats the target-state preflight on the
write session. Existing source locks, bounded transactions, checkpoint-only
resume, idempotency, and unknown-commit handling are unchanged. Production
connections use normal certificate validation; `TrustServerCertificate=yes`
and `sqlcmd -C` are not used.

The offline preparation report is
`reports/production-raw-import.json` *(KEEP_LOCAL_AND_USE_TEXT_REFERENCE HRAW-09: canonical historical Mac-local evidence; not proposed for publication in this merge.)*.
It derives fresh checkpoint/control counts from the current scans and retains
the exact operator command. The independent post-import read-only validation
uses the original workbook files and checks payloads, hashes, masks, rows,
data/populated-cell counts, coordinates, lineage, worksheet completion,
duplicates, and unknown commit outcomes.

## Phase 1C-B10 production TLS retry preparation (2026-11-20)

The initial production attempt failed before authentication with SQLSTATE
`08001` because ODBC Driver 18 did not trust the local SQL Server certificate.
The original report is preserved without content changes in
`reports/archive/production-raw-import/production-raw-import.json` *(HRAW-01 archive duplicate maps to canonical HRAW-09 `reports/production-raw-import.json`; neither historical artifact is proposed for publication in this merge.)*;
the separate retry artifact is
`reports/production-raw-import-retry1.json` *(KEEP_LOCAL_AND_USE_TEXT_REFERENCE HRAW-08: historical Mac-local evidence; not proposed for publication in this merge.)*.

The approved temporary exception is available only through
`--trust-local-server-certificate`. It preserves `Encrypt=yes`, adds
`TrustServerCertificate=yes` only for the exact local production target, and
checks the executing machine is `ws2025` before opening any connection. The
same setting is used by the read-only preflight, write session, and independent
read-only final validation. Without the flag, normal certificate validation is
unchanged; there is no automatic fallback and remote targets are rejected.

The corrected failure contract reports `FULL_ORIGINAL_IMPORT_FAILED` when a
TLS connection fails, rather than `FULL_ORIGINAL_IMPORT_EXECUTED`. The retry
subsequently completed successfully; its exact command and evidence are
documented in the closure and in the retry report.

## Phase 1C-B11 production closeout and BBSR handoff (2026-11-20)

The preceding B9/B10 sections preserve the preparation and TLS-correction
history. The approved retry completed live with `EXIT_CODE: 0`. The
authoritative report is
`reports/production-raw-import-retry1.json` *(KEEP_LOCAL_AND_USE_TEXT_REFERENCE HRAW-08: historical Mac-local evidence; not proposed for publication in this merge.)*,
SHA-256
`ca3b5af76e627e0eabab294bcb39eb316a9828913e7a2985814cff68c1329186`.
It records `PASS` for production preflight and independent validation, all four
source hashes, all 61 worksheets, 940 checkpoints, 179,854 RAW rows, 180,932
database records, and zero payload, duplicate-coordinate, lineage,
incomplete-worksheet, or unknown-commit failures.

The temporary TLS exception remains explicitly limited to the local approved
target and flag described above. `Encrypt=yes` remains enabled; normal
certificate validation is still the default, with no automatic fallback and no
certificate/trust-store or SQL Server configuration change.

Production RAW ingestion is closed. The six-worksheet BBSR extension is prepared in [`docs/bbsr-source-review.md`](bbsr-source-review.md), with migration and runner artifacts available for the separately authorized SchemaTest procedure. It preserves the existing reader/loader architecture and does not authorize a live BBSR DDL or load.

## BBSR RAW extension handoff (2026-11-20)

The BBSR RAW extension is offline-ready and deliberately separate from the closed BNetzA/KBA import. The source identity is `BBSR / raumgliederungen-referenzen-2025.xlsx / 083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525`. The approved source inventory is six worksheets, 23,178 retained rows, 1,830,006 populated cells, 10,949 municipality rows, 400 district rows, and zero formulas or source-coordinate duplicates.

The migration adds `raw.BbsrRows` with 150 `nvarchar(max)` positions (`col_a` through `col_et`), exact per-worksheet `SourceColumnCount`, a variable-length mask with a 19-byte maximum, `ReferenceDate`, `WorksheetName`, and the established composite lineage/coordinate checks. The existing source-system CHECK is replaced transactionally only after the verified BNetzA/KBA definition, trust state, and existing values are validated; no historical deployment script was modified.

At batch size 200, checkpoint boundaries are derived from the actual worksheet counts: `1 + 55 + 55 + 3 + 3 + 3 = 120`. The six source registrations add 23,314 database records in total, so the expected post-import database record count is 204,246. These are preparation values; no live BBSR write was performed.

Use the two execution procedures in the BBSR runner/report: SchemaTest migration and import with independent reconciliation first, then production migration and import only after SchemaTest validation and explicit operator authorization. The full dry-run report is `reports/bbsr-import-dry-run.json` *(KEEP_LOCAL_AND_USE_TEXT_REFERENCE HRAW-02: historical Mac-local evidence; not proposed for publication in this merge.)*, and its final offline status is `BBSR_READY_FOR_LIVE_IMPORT`.

## BBSR production import closeout (2026-11-24)

The postmigration production report is `PASS` with phase status
`BBSR_IMPORT_RECONCILED`. It records 23,178 actual `raw.BbsrRows`, six
worksheets, 120 actual reconciled checkpoints, and 23,178 rows both read and
written by the loader. All worksheets reached EOF. Payload mismatches,
duplicate coordinates, lineage failures, incomplete worksheets, and unknown
commit outcomes are zero. The pre-existing BNetzA/KBA counts and SHA-256
payload digests are unchanged before and after the write:

| Source | Actual RAW rows |
|---|---:|
| BNetzA | 117,673 |
| KBA | 62,181 |
| BBSR | 23,178 |
| **Total** | **203,032** |

The planned database-record totals in the earlier dry-run are not treated as
actual measurements. The historical failed production report remains at
`reports/bbsr-import-production-20261124.json` *(KEEP_LOCAL_AND_USE_TEXT_REFERENCE HRAW-03: historical Mac-local evidence; not proposed for publication in this merge.)*.

## BNetzA RAW-to-typed separation preparation - 2026-12-07 UTC

The existing BNetzA RAW load remains the authoritative lossless source layer.
The September 2026 source audit is recorded in
[`../reports/bnetza-source-audit-20261207.json`](../reports/bnetza-source-audit-20261207.json)
and confirms the 47-position worksheet contract, 117,673 retained rows,
117,662 Data rows, 2,797,764 populated cells, 705,972 fixed slot occurrences,
and 211,253 populated point slots. The source row-hash and presence-mask
chains are preserved as audit evidence.

The prepared typed separation is deliberately additive. It promotes only
Data rows into equipment observations and six fixed point-slot occurrences per
source coordinate, while retaining every original source value as nullable
`nvarchar(max)` text. It does not replace RAW, alter CTL, parse or round
numeric-looking text, infer dates, split semicolon-delimited values, deduplicate
coordinates, or change BBSR/KBA structures. The migration and all read-only
gates are under `../sql/migrations/20261207_01_create_bnetza_typed_model.sql`
and `../sql/bnetza_validation/`.

This package is offline-ready but not live-complete. The approved identity,
`ws2025\\saeed`, must run the readiness gate, migration, and independent
validator using `../tools/deploy_bnetza_typed_model.ps1`; the current sandbox
identity is not permitted to connect to SQL Server. Do not replay a committed
migration, and do not claim typed separation complete until the independent
post-commit validation reports PASS.

The deployment runner contract was repaired on 2026-12-07. It now accepts only
one exact `BNETZA_READONLY_SOURCE_READINESS PASS` data row with the documented
scope sentence and SQL exit code zero; it rejects missing, duplicate,
malformed, conflicting, failed, and unrelated PASS output before invoking the
migration. Evidence serialization normalizes captured stdout/stderr as plain
strings, preserves both streams and all evidence fields, and emits diagnostic
fallback JSON without changing the original failure exit code. The offline
repair evidence is [`../reports/bnetza-runner-repair-20261207T144259Z.json`](../reports/bnetza-runner-repair-20261207T144259Z.json). No SQL connection or deployment was performed.

## BNetzA RAW-to-typed separation final closeout - 2026-12-07 UTC

The BNetzA typed separation is now
`BNETZA_TECHNICAL_SEPARATION_COMPLETE`. The approved migration committed under
`ws2025\saeed`; the separate final independent validator exited `0` with
`BNETZA_TYPED_VALIDATION PASS`. The final migration SHA-256 is
`204272a6eaaf36af40f164a8e25189f84006133ccc27a924c46478540d0d2455`, and the
final validator SHA-256 is
`8602713dd54ab7cdd44c1115a85b9fe9d89a802fe21e41a24ee399fd39f35fc8`.

The final validator confirmed 117,673 retained RAW rows, 117,662 RAW Data
rows, 117,662 equipment observations, 705,972 point-slot occurrences, and
211,253 populated point slots against 211,253 declared points. Source-text,
lineage, presence-mask, view-classification, duplicate-key, orphan,
source-metadata, foreign-key, and slot-mapping mismatch counts were all zero.
The final RAW payload fingerprint
`190DD24D760B6735E08A5788EE444BE06C70C3DA3769EDB05D4752BC71026236` and CTL
fingerprint
`F07B780EB117991866A3926EECA2B95D6D256E0A58392321486060FE61BE0FE6` exactly
match the preserved pre-migration baseline. The RAW layer remains authoritative
and was not rewritten or replaced.

The validator's row-hash-chain and presence-mask-chain output lines are literal
SQL `PRINT` constants. They are documented as corroborating values, not as
independent recomputation by the final validator. Independent final scope is
the fingerprint comparison, counts, and all mismatch gates reported by the
validator PASS record. The full technical report is
[`../reports/bnetza-final-technical-separation-20261207T163132Z.md`](../reports/bnetza-final-technical-separation-20261207T163132Z.md).
Downstream typed promotion and Power BI changes remain separate workstreams.
This documentation closeout made no SQL connection and no database writes.

