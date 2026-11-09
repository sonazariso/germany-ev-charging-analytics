# Local setup and reproducibility

## Prerequisites

- Python 3 and the project environment for the analytical scripts;
- Node.js 22 (the Pages workflow runtime) and npm;
- the approved local source/reference inputs described in
  [`docs/data-sources.md`](data-sources.md).

Raw XLSX workbooks and the DuckDB database are local, ignored artifacts. They
are not required by the browser at runtime; the web build consumes the
validated, tracked dashboard exports under `data/exports/dashboard/`.

## Run the dashboard locally

From the repository root:

```bash
cd web
npm ci
npm run check
npm run build
npm run preview -- --host 127.0.0.1
```

The local preview uses the root base path. Open:

- `http://127.0.0.1:4173/#national`
- `http://127.0.0.1:4173/#geographic`
- `http://127.0.0.1:4173/#urban-rural`
- `http://127.0.0.1:4173/#fleet-charging`
- `http://127.0.0.1:4173/#ev-adoption`

Batch 29 reproduced `npm ci`, `npm run check`, the root build, and the
`/germany-ev-charging-analytics/` Pages-base build with Node.js `22.23.4` and
npm `10.9.9`. Vite was updated from `7.1.7` to `7.3.7` with locked `esbuild`
`0.28.2`. The full and production-only audits now report only the moderate
direct production `echarts@5.6.0` advisory; its `6.1.0` fix is a major upgrade
requiring owner approval. See the [dependency inventory](dependency-inventory.md)
and [Batch 29 validation report](../reports/batch29_dependency_security_validation.md).

For development with hot reload, use `npm run dev -- --host 127.0.0.1`.

`npm run check` runs `prepare:data` and TypeScript validation. `npm run build`
repeats those checks and creates `web/dist/`. The preparation step writes only
the deterministic `web/public/data/dashboard.json`; it does not write DuckDB,
raw workbooks, source exports, or reference files.

## Inputs and contracts

`web/scripts/prepare-data.mjs` reads these approved exports:

- `data/exports/dashboard/national_charging_2026_09_30.csv`;
- `data/exports/dashboard/state_charging_2026_09_30.csv`;
- `data/exports/dashboard/state_ev_charging_comparison_2026.csv`;
- `data/exports/dashboard/kba_national_stock_history.csv`;
- `data/exports/dashboard/kba_state_ev_stock_2026.csv`;
- `data/exports/dashboard/bbsr_type_charging_2025_geography.csv`;
- `data/exports/dashboard/preparation/power_band_distribution_2026_09_30.csv`;
- `data/exports/dashboard/preparation/equipment_status_breakdown_2026_09_30.csv`.

It verifies manifest hashes, row/column counts, dates, 16-state membership,
national/state/history reconciliations, four mutually exclusive power bands,
and the 16-feature local GeoJSON. The normalized artifact records source
hashes, source dates, validation values, and map provenance.

The five reports are documented in the [web dashboard user guide](web-user-guide.md).
The browser does not connect to DuckDB or the raw workbooks after the JSON
artifact has been prepared.

## Clean-checkout review

For a release review, run `npm ci` rather than `npm install`, then capture the
output of `npm run check` and `npm run build`. Review the resulting Git diff:
the generated JSON should change only when its deterministic inputs or
preparation version changes. Run the commands in
[`docs/release-checklist.md`](release-checklist.md) before any publication.
