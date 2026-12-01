# Power BI PBIP status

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

## Tableau boundary

The current tree contains no Tableau workbook, extract, or active `Analytics`
directory. Existing `docs/tableau-*` files and historical Tableau reports are
retained as archive evidence because they document prior design, validation,
and diagnostic work. No shared source, SQL, KPI, export, or data-quality file
was removed merely because it mentions Tableau. Historical references to the
former `data/exports/tableau/` path describe the completed Batch 25 migration;
they are not active runtime dependencies.

No new approved architecture decision or KPI definition was made in this
batch. Accordingly, `docs/decisions.md`, `docs/kpi-catalog.md`, and
`docs/data-dictionary.md` were not semantically changed.
