# Full original-source import closure

Status as of 2026-11-20 UTC: the approved SchemaTest full import and the
separate production RAW import are complete, and both independent
reconciliations are `PASS`. The preserved SchemaTest report is
[`reports/full-original-source-import.json`](../reports/full-original-source-import.json),
SHA-256
`09f695c3db9799624144df2ffadc6c32912f1a2f67a814566ee670f2ea3077bf`.

The historical operator result was `EXIT_CODE: 1`. This does not indicate a
data or validation failure. The confirmed defect was in
`tools/run_full_original_source_import.py`: `main()` returned `1` for every
report status except `PREPARED_NOT_EXECUTED`, so `raise SystemExit(main())`
propagated `1` even when the completed report had status `PASS`. Report
creation, JSON printing/Unicode handling, connection cleanup, report
freshness, and post-report exceptions were not the cause. The preserved
report and its historical exit code were not changed.

The runner now returns exit code `0` for `PASS` and
`PREPARED_NOT_EXECUTED`, while every other status remains nonzero. Offline
regression coverage is `2/2 PASS` for the successful `PASS` contract and for
preserving `1` on a genuine failure. The full offline Python suite is
`143/143 PASS`.

## Reconciled result

- Four source hashes matched and all 61 worksheets reached source EOF.
- All four loader outcomes were `PASS`.
- `ctl.SourceFiles`, `ctl.SourceFileHashes`, and `ctl.SourceFileLocations`: 4 each.
- `ctl.SourceWorksheets` and `ctl.IngestionWorkItems`: 61 each.
- `ctl.IngestionBatches`: 4; `ctl.IngestionCheckpoints`: 940.
- `raw.BnetzaRows`: 117,673; `raw.KbaRows`: 62,181.
- BNetzA: 117,673 retained rows, 117,662 Data rows, 2,797,764 populated cells.
- KBA: 62,181 retained rows, 61,173 Data rows, 450,990 populated cells.
- Total RAW records: 179,854; total database records: 180,932.
- Payload mismatches, duplicate coordinates, and lineage failures: 0.

The reconciled result above is the SchemaTest evidence. Production is closed
separately below; BBSR remains a separate source scope and is review-ready in
[`docs/bbsr-source-review.md`](bbsr-source-review.md).

## Read-only resource measurement

The following values are the current post-import state measured on 2026-11-20
UTC. They are not historical peak-usage measurements:

| Measurement | Value |
|---|---:|
| RAW rows | `179,854` |
| Total records | `180,932` |
| MDF allocated | `200 MiB` |
| MDF used | `172.38 MiB` |
| MDF free | `27.62 MiB` |
| LDF allocated | `136 MiB` |
| Total allocated | `336 MiB` |
| SQL Server physical memory in use | `1,064,784 KiB` |
| SQL Server large-page allocations | `0 KiB` |
| SQL Server locked-page allocations | `0 KiB` |
| SQL Server memory utilization | `99%` |
| SQL Server physical-memory low | `0` |
| SQL Server virtual-memory low | `0` |
| System physical memory | `8,383,188 KiB` |
| System available memory | `1,599,548 KiB` |
| System memory state | `Available physical memory is high` |
| C: free space | `89,641 MiB` |
| Full import duration | `00:09:20.6639386` |

The initial local `sqlcmd` attempt failed during server-certificate
validation. A local-only retry with `-C` (trust the server certificate)
succeeded. `-C` is recorded as a diagnostic exception for this local
SchemaTest endpoint; it is not an acceptable production certificate policy.
The successful read-only retry command was:

```powershell
sqlcmd -S 'localhost\SQLEXPRESS' -E -C -d 'GermanyEVCharging_SchemaTest' -W -s '|' -Q "SET NOCOUNT ON; SELECT N'FILE_SIZES' AS Measurement, DB_NAME() AS DatabaseName, name AS FileName, type_desc AS FileType, physical_name AS PhysicalName, CAST(size * 8.0 / 1024 AS decimal(18,2)) AS SizeMB, CAST(CASE WHEN type_desc = N'ROWS' THEN FILEPROPERTY(name, 'SpaceUsed') * 8.0 / 1024 END AS decimal(18,2)) AS UsedMB FROM sys.database_files ORDER BY file_id; SELECT N'DATABASE_USED_SPACE' AS Measurement, DB_NAME() AS DatabaseName, CAST(SUM(CASE WHEN type_desc = N'ROWS' THEN FILEPROPERTY(name, 'SpaceUsed') ELSE 0 END) * 8.0 / 1024 AS decimal(18,2)) AS UsedMB FROM sys.database_files; SELECT N'SQL_SERVER_MEMORY' AS Measurement, physical_memory_in_use_kb, large_page_allocations_kb, locked_page_allocations_kb, memory_utilization_percentage, process_physical_memory_low, process_virtual_memory_low FROM sys.dm_os_process_memory; SELECT N'SYSTEM_MEMORY' AS Measurement, total_physical_memory_kb, available_physical_memory_kb, system_memory_state_desc FROM sys.dm_os_sys_memory; EXEC master.sys.xp_fixeddrives;"
```

This command is SELECT-only and targets SchemaTest; it does not change
resource settings or database state.

## Production RAW ingestion review — review only

The recommended approach is to reuse the verified four-workbook procedure and
its existing loader contract only after a separate production authorization:
preserve the original files and approved SHA-256 identities, preflight the
exact target identity and current state, load one verified workbook at a time
with the fixed batch size of `200`, resume only from confirmed checkpoints, and
run independent SELECT-only reconciliation before accepting the result. The
production target must use a trusted server certificate, explicit production
allow-list values for server/machine/instance/database/login, least-privilege
write permissions, an explicit operator confirmation, source retention and
recovery evidence, and a defined policy for any existing target rows. A target
state must never be reset or inferred to be empty.

Expected full-source reconciliation, if separately approved and implemented,
is:

- 4 source files and 61 worksheets;
- 4 `ctl.SourceFiles`, `ctl.SourceFileHashes`, and `ctl.SourceFileLocations`;
- 61 `ctl.SourceWorksheets` and `ctl.IngestionWorkItems`;
- 4 `ctl.IngestionBatches` and 940 `ctl.IngestionCheckpoints`;
- 117,673 retained BNetzA rows, including 117,662 `Data` rows and 2,797,764 populated cells;
- 62,181 retained KBA rows, including 61,173 `Data` rows and 450,990 populated cells;
- 179,854 total RAW rows, 180,932 total database records, zero payload mismatches,
  zero duplicate coordinates, and zero lineage failures.

At that historical review point, no approved production implementation or
production operator command existed in this repository. The existing command
below is explicitly SchemaTest-only and
must not be changed by substituting `GermanyEVCharging` for its target:

```powershell
& 'C:\Users\saeed\AppData\Local\Python\pythoncore-3.13-64\python.exe' `
  tools\run_full_original_source_import.py `
  --source-root 'C:\PowerBI\EVChargingRaw' `
  --batch-size 200 `
  --confirm-schematest-write `
  --report reports\full-original-source-import.json
```

The only currently available operator command for production review is the
no-SQL source preflight below. It verifies the four approved source identities
and expected worksheet/row totals, and does not enable production writes:

```powershell
& 'C:\Users\saeed\AppData\Local\Python\pythoncore-3.13-64\python.exe' `
  tools\run_full_original_source_import.py `
  --source-root 'C:\PowerBI\EVChargingRaw' `
  --batch-size 200 `
  --dry-run `
  --report reports\full-original-source-import-production-review-dry-run.json
```

This section prepares review only. It does not authorize or enable production
writes, make schema or memory changes, repeat the SchemaTest import, or promote
RAW data to typed staging, Core, or Power BI.

## Production RAW import authorization and preparation (2026-11-20)

Prompt 53 explicitly authorizes the production RAW import preparation and
implementation. The new guarded path is separate from the preserved
SchemaTest command. It requires `--confirm-production-write`, checks the exact
server/database/machine/instance/login identity, the approved schema contract,
an empty nine-table production baseline, source-hash/name conflicts, and
available database-volume space before any DML. The same checks are repeated
on the write session. Production TLS uses normal certificate validation and
does not use `TrustServerCertificate=yes`.

The offline preparation report is
[`reports/production-raw-import.json`](../reports/production-raw-import.json).
It derives fresh batch-200 boundaries from the four current source scans:
4 source files, 61 worksheets, 940 checkpoints, 179,854 RAW rows, and
180,932 expected total database records. No production connection or write was
opened by Codex; the operator command is intentionally ready to run only from
the approved Windows identity.

## Production TLS retry correction (2026-11-20)

The first production attempt reached ODBC Driver 18 but failed before
authentication with SQLSTATE `08001` because the local server certificate chain
was not trusted. Its report remains byte-for-byte unchanged at
[`reports/production-raw-import.json`](../reports/production-raw-import.json),
and its preserved archive is
[`reports/archive/production-raw-import/production-raw-import.json`](../reports/archive/production-raw-import/production-raw-import.json).
The preserved SHA-256 is
`b16a39f85bbcb442c4702c23b20668f62ed39d2eaaed65a18d20d708ca08e89c`.

The corrected runner keeps `Encrypt=yes` and enables
`TrustServerCertificate=yes` only when the explicit
`--trust-local-server-certificate` flag is supplied. The exception is accepted
only for the exact local production target (`localhost\SQLEXPRESS`, machine
`ws2025`, instance `SQLEXPRESS`, database `GermanyEVCharging`, login
`ws2025\saeed`); the process machine is checked before any connection opens.
The same policy is passed to the production read-only preflight, write session,
and independent read-only reconciliation. Normal certificate validation remains
the default, there is no automatic fallback, and remote targets are rejected.

The separate retry report is
[`reports/production-raw-import-retry1.json`](../reports/production-raw-import-retry1.json).
It is the preserved successful production execution report. The exact command
used from the approved `ws2025\saeed` identity was:

```powershell
& 'C:\Users\saeed\AppData\Local\Python\pythoncore-3.13-64\python.exe' `
  tools\run_full_original_source_import.py `
  --source-root 'C:\PowerBI\EVChargingRaw' `
  --batch-size 200 `
  --confirm-production-write `
  --trust-local-server-certificate `
  --report reports\production-raw-import-retry1.json
```

A failed connection now reports `phase_status` as
`FULL_ORIGINAL_IMPORT_FAILED`, never as a completed import. All existing
authorization, identity, schema, empty-baseline, source-hash, disk-space,
transaction/checkpoint, batch-size, and independent reconciliation safeguards
remain active. No SQL was executed by Codex for this documentation closeout.

## Production RAW import closeout (2026-11-20)

The successful live production report is
[`reports/production-raw-import-retry1.json`](../reports/production-raw-import-retry1.json),
SHA-256
`ca3b5af76e627e0eabab294bcb39eb316a9828913e7a2985814cff68c1329186`.
It records `status=PASS`, `phase_status=FULL_ORIGINAL_IMPORT_EXECUTED`,
`EXIT_CODE: 0`, total duration `00:09:16.4561512`, and internal execution time
of `504.042` seconds against `GermanyEVCharging`.

Production preflight, independent validation, and all four source hashes
passed. All 61 worksheets reached source EOF. The final counts are:

- 4 source files, 4 source hashes, 4 source locations, 61 worksheets, 4
  ingestion batches, 61 work items, and 940 checkpoints;
- 117,673 `raw.BnetzaRows` and 62,181 `raw.KbaRows`;
- 179,854 RAW rows and 180,932 total database records;
- 117,662 BNetzA Data rows / 2,797,764 populated cells;
- 61,173 KBA Data rows / 450,990 populated cells;
- zero payload mismatches, duplicate coordinates, lineage failures, incomplete
  worksheets, and unknown commit outcomes.

The original TLS failure and its successful retry are both preserved. The
temporary certificate exception is local-only: `Encrypt=yes` remains enabled;
`TrustServerCertificate=yes` is enabled only by the explicit
`--trust-local-server-certificate` flag, only on `ws2025`, and only for
`localhost\SQLEXPRESS / GermanyEVCharging / ws2025\saeed`. Normal certificate
validation remains the default, there is no automatic fallback, and remote
targets are rejected. No certificate or trust-store change was made.

Production RAW ingestion is now closed. The immediate next review is the
BBSR source and minimal extension proposal in
[`docs/bbsr-source-review.md`](bbsr-source-review.md); it does not authorize a
BBSR schema deployment or load.
