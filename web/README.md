# Germany EV Charging Analytics — web dashboard

This is the Batch 25 React/TypeScript/Vite implementation of the approved
three-page executive overview:

- `#national` — National Summary
- `#geographic` — Geographic View
- `#urban-rural` — Urban vs. Rural Charging Infrastructure

## Run locally

```bash
npm install
npm run dev
```

The app serves the compact frontend bundle under `public/data/`. To rebuild it
from the approved repository exports:

```bash
npm run prepare:data
npm run check
npm run build
npm run preview
```

Run `npm run preview` after `npm run build` to serve the production bundle
locally for a final browser check.

`prepare:data` reads only these validated inputs:

- `data/exports/dashboard/national_charging_2026_09_30.csv`
- `data/exports/dashboard/state_charging_2026_09_30.csv`
- `data/exports/dashboard/state_ev_charging_comparison_2026.csv`
- `data/exports/dashboard/kba_national_stock_history.csv`
- `data/exports/dashboard/preparation/power_band_distribution_2026_09_30.csv`
- `data/exports/dashboard/preparation/equipment_status_breakdown_2026_09_30.csv`
- `data/exports/dashboard/bbsr_type_charging_2025_geography.csv`

It verifies the historical Batch 19 manifest checksums and row/column contracts
for the neutral dashboard export directory, validates the Batch 21 presentation rows, validates the
historical BBSR type export and its 400/401/211,253 reconciliation, checks the
required national/state/history reconciliations, and writes
`public/data/dashboard.json`.
No DuckDB object, raw source workbook, or source export is modified.

## Data and interaction boundaries

- National and state sources remain separate facts; the pre-combined state comparison is used for the fixed KBA July 2026 / BNetzA September 2026 table and penetration chart.
- The four charging power bands are derived as mutually exclusive rows from the validated nested thresholds: normal, fast below 150 kW, high power below 350 kW, and ultra-fast.
- State selection highlights the map, ranking, table, and penetration chart. Sorting changes table order only; it never changes totals.
- Urban/rural category selection highlights both charts and the comparison
  table without filtering or changing totals; clear-selection restores the
  default and route navigation resets transient selection state.
- The urban/rural page remains charging-only and descriptive. It uses BBSR
  historical target geography and does not join KBA stock or claim adequacy,
  demand, accessibility, utilization or availability.
- The map geometry is local and attribution is in [`public/data/geo-attribution.md`](public/data/geo-attribution.md).

The exact approved recolored icon sizes and favicon are local files in
[`public/branding/`](public/branding/). The active shell has no photographic
hero/banner; Batch 25.1 removed that asset and tightened shared spacing. The
remaining icon runtime URLs use Vite's `import.meta.env.BASE_URL`, so the same
branding works at the local root and at `/germany-ev-charging-analytics/` on
GitHub Pages.

For the project-level publication boundary, source licenses, reproducibility
notes, and the manual-only GitHub Pages workflow, see the [root README](../README.md)
and its linked publication documents.

The dashboard is descriptive. It does not present charger adequacy, demand,
utilization, availability, historical infrastructure stock, or causality. The
urban/rural page presents historical BBSR target geography, not a dated
infrastructure time series.
