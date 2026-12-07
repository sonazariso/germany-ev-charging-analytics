# Germany EV Charging Analytics — web dashboard

Batch 51 adds stable unique `id`/`name` attributes to the three existing
Report 05 selectors (state, comparison window, and ranking metric). Their
wrapped labels, values, handlers, reset behavior, layout, charts, KPIs, and
data contracts are unchanged. The Report 05 check verifies the exact pairs and
uniqueness without adding a DOM-test dependency. Browser/Console QA at 320px
and 390px remains unverified because the browser host was unavailable.

This is the Batch 48 mobile-readability update to the Report 01 frontend. The
Power Band Distribution and Equipment Status charts use local responsive
ECharts options at widths up to 520px: compact `k` value-axis labels, fewer
ticks, overlap suppression, and adjusted chart margins. Exact tooltip/data
labels, zero baselines, source data, KPI values, and interactions are
unchanged. Browser visual QA for the requested widths was unavailable in this
session.

This is the Batch 47 React/TypeScript/Vite implementation of the approved
five-report executive overview plus one unnumbered quality section:

- `#national` — National Summary
- `#geographic` — Geographic View
- `#urban-rural` — Urban vs. Rural Charging Infrastructure
- `#fleet-charging` — EV Fleet & Charging Regional Distribution
- `#ev-adoption` — Regional EV Adoption Dynamics
- `#quality` — Data Quality & Methodology (unnumbered)

The Batch 47 QA correction keeps Report 05 interval labels synchronized with
the selected period, uses a zero lower bound for all-nonnegative growth
rankings, and prevents incompatible Report 07 state/operator selections from
producing an empty state chart. It does not change prepared KPI values or the
privacy contract.

## Run locally

```bash
npm ci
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
- `data/exports/dashboard/kba_state_ev_stock_2026.csv`
- `data/exports/dashboard/preparation/power_band_distribution_2026_09_30.csv`
- `data/exports/dashboard/preparation/equipment_status_breakdown_2026_09_30.csv`
- `data/exports/dashboard/bbsr_type_charging_2025_geography.csv`
- `data/exports/dashboard/bbsr_district_charging_2025_geography.csv`

It verifies the historical Batch 19 manifest checksums and row/column contracts
for the neutral dashboard export directory, validates the Batch 21 presentation rows, validates the
historical BBSR type export and its 400/401/211,253 reconciliation, checks the
required national/state/history reconciliations, and writes
`public/data/dashboard.json`.
No DuckDB object, raw source workbook, or source export is modified.

## Data and interaction boundaries

- National and state sources remain separate facts; the pre-combined state comparison is used for the fixed KBA July 2026 / BNetzA September 2026 table and penetration chart.
- The four charging power bands are derived as mutually exclusive rows from the validated nested thresholds: normal, fast below 150 kW, high power below 350 kW, and ultra-fast.
- Report 05 uses registered KBA passenger-car stock at `2026-01-01`, `2026-04-01`, and `2026-07-01` for all 16 named states. It derives BEV/PHEV interval and January-to-July changes, growth percentages, BEV penetration (`BEV stock / passenger-car stock`), penetration-point changes, and state contribution to the 16-state BEV change. Official `Deutschland` and `Sonstige` are reconciled separately and are never added to the 16-state sum.
- Report 05 describes stock dynamics only. It does not label stock changes registrations, sales, demand, adequacy, or causal effects. Zero or missing passenger-car denominators yield `null` percentage measures rather than fabricated zeros.
- The National Summary uses BNetzA `2026-09-30` charging totals and KBA
  `2026-07-01` national stock; the Geographic View uses the same BNetzA date
  plus the fixed 16-state KBA comparison. BEV penetration is
  `bevPassengerCarStock / passengerCarStock`, and fast share is fast points
  divided by charging points.
- State selection highlights the map, ranking, table, and penetration chart. Sorting changes table order only; it never changes totals.
- Urban/rural category selection highlights both charts and the comparison
  table without filtering or changing totals; clear-selection restores the
  default and route navigation resets transient selection state.
- Fleet & Charging Regional Distribution derives its 16-state BEV stock, charging-point total, BEV
  share, charging-point share, percentage-point difference, and `CONTEXT_ONLY`
  BEVs-per-point ratio from the validated state contracts. Its chart/table use
  all named states only; `Deutschland` and `Sonstige` are not added to the
  state scope.
- The fleet page is status-only. Its main chart defaults to a diverging
  `BEV share − charging-point share` view and toggles to BEVs per point. It
  exposes no target input, simulator, scenario chart, proposed-addition
  calculation, or infrastructure recommendation.
- The urban/rural page remains charging-only and descriptive. It uses BBSR
  historical target geography and does not join KBA stock or claim adequacy,
  demand, accessibility, utilization or availability.
- The Geographic View district drill-down reuses the validated historical BBSR
  target-unit export: 400 targets from 401 source components. It is
  charging-only, has no district geometry or KBA vehicle join, does not publish
  a district BEV ratio, and does not allocate shared Trier stock.
- The Data Quality section is unnumbered and documents evidence/statuses; it
  does not invent completeness metrics, raw records, local paths or sensitive
  identifiers.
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
infrastructure time series. Report 04 share differences and BEVs-per-point
ratios are composition/context measures only; the former Batch 27 simulator is
superseded and retained in historical validation documentation.

The local routes are `/#national`, `/#geographic`, `/#urban-rural`,
`/#fleet-charging`, `/#ev-adoption` and `/#quality`. The current public release
record predates the Batch 43 and Batch 44 local extensions; no deployment of
those extensions is claimed here.

## Publication status checked on 2026-11-04

The public repository is reachable at
`https://github.com/sonazariso/germany-ev-charging-analytics`, but the candidate
Pages address `https://sonazariso.github.io/germany-ev-charging-analytics/`
returned HTTP 404. No live dashboard or sharing URL is claimed. The Pages
workflow is manual-only; Batch 28 removed the obsolete
`dist/assets/ev-charging-hero.png` assertion locally, but the workflow was not
pushed or dispatched. Batch 29 updated development-only Vite from `7.1.7` to
`7.3.7`; its required locked `esbuild` moved from `0.25.12` to `0.28.2`.
`npm audit --json` and `npm audit --omit=dev --json` now report only the
moderate direct production `echarts@5.6.0` advisory
([GHSA-fgmj-fm8m-jvvx](https://github.com/advisories/GHSA-fgmj-fm8m-jvvx)).
The patched `echarts@6.1.0` is a major upgrade with compatibility and visual
QA implications, so it remains an owner-approval decision. Root and
project-subpath previews returned HTTP 200 for the four previously published
hash URLs and the local data, map, favicon, and icon assets; Batch 44 adds a
local fifth report route that is not claimed as published. Browser QA passed
at 100% zoom. No deployment is claimed. Exact versions are listed in the
[dependency inventory](../docs/dependency-inventory.md).
