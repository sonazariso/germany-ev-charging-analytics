# Power BI PBIP status

## Superseding repository reconciliation — 2026-12-07

The SQL Server status is now documented as a parallel, bounded source/typed
lane: recorded production RAW evidence and validated BBSR/KBA typed stages are
preserved, including BBSR 10,949/400/856 row counts and the KBA closeout
evidence. This does not make Power BI SQL-connected or make the full DuckDB
reporting layer complete on SQL Server.

The PBIP status remains unchanged in substance. The project is still an empty
semantic-model/report skeleton: no SQL connector, query expressions, tables,
measures, relationships, visuals, refresh, Desktop render, or report parity has
been verified. The current static dashboard continues to consume the validated
DuckDB-derived CSV/JSON path. The earlier `SQL_SERVER_NOT_VERIFIED` wording in
the dated section below is retained as historical inventory for the 2026-12-01
snapshot, not silently deleted.

## Batch scope

This note records the repository state inspected for the 2026-12-01 Power BI
update. It distinguishes a valid PBIP project structure from a complete,
data-connected report and does not claim a data load, refresh, or report run
that was not observed.

## Verified project structure

| Path | Verified role | Result |
|---|---|---|
| `GermanyEVCharging.pbip` | Project entry point | Valid JSON; points to `GermanyEVCharging.Report` |
| `GermanyEVCharging.Report/definition.pbir` | Report-to-model binding | Valid JSON; points to `../GermanyEVCharging.SemanticModel` |
| `GermanyEVCharging.Report/definition/` | Report definition | Valid JSON; one page metadata file and one blank page definition |
| `GermanyEVCharging.SemanticModel/definition/` | TMDL model definition | Valid TMDL; no tables, columns, measures, partitions, relationships, or source expressions |
| `GermanyEVCharging.SemanticModel/diagramLayout.json` | Model diagram layout | Valid JSON; no table nodes |
| `GermanyEVCharging.Report/StaticResources/SharedResources/` | Shared report theme | Valid JSON theme resource |

All repository-eligible JSON definitions passed syntax validation. The
relative references are internally consistent. The `.pbi/` directories contain
local settings/editor state and `cache.abf`; they are not project source and
are excluded from Git.

## Availability boundary

No complete `.pbix` file or fuller Germany PBIP project was found in the
available local search roots. The only other `.pbip` found was the unrelated
`cologne-public-transport-intelligence/powerbi/CologneTransitIntelligence.pbip`
project. The missing essential content is the actual semantic model tables,
data-source/query definitions, and report visuals; the current repository
contains only the valid skeleton described above.

Power BI data loading, refresh, report rendering, and publication were not
verified. No source workbook, DuckDB file, raw data, local cache, personal
settings, or confidential connection material was added to Git.

## SQL Server status

No SQL Server connection configuration, connector definition, credential, load
log, or successful execution evidence was found in the repository or the
inspected local project paths. SQL Server is therefore `NOT VERIFIED` and is
not an active runtime dependency. The verified analytical path remains
read-only DuckDB → validated dashboard exports → static React/TypeScript/Vite/
ECharts dashboard.

No new approved architecture decision or KPI definition was made in this
batch. Accordingly, `docs/decisions.md`, `docs/kpi-catalog.md`, and
`docs/data-dictionary.md` were not semantically changed.
