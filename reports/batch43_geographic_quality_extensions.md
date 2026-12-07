# Batch 43 — Geographic district drill-down and Data Quality & Methodology

Date: 2026-11-09  
Status: `LOCAL_IMPLEMENTATION_PASS; PUBLIC_DEPLOYMENT_NOT_REQUESTED`

## Scope

Batch 43 implements exactly two presentation extensions:

1. a district drill-down inside the existing Geographic View; and
2. an unnumbered Data Quality & Methodology dashboard section.

Reports 05 and 07 are future handoff items only. Reports 06 and 08 were not
implemented. The existing four numbered reports, green visual system,
typography, mobile behavior, local map and `echarts@5.6.0` were preserved.

No new DuckDB view, raw workbook transformation, crosswalk row, dependency,
or dashboard export schema was created. The existing validated dashboard
export is regenerated with two browser-contract additions: `districts` and
`meta.quality`.

## Extension A — District Drill-down

### Implemented behavior

- The existing 16-state choropleth, state ranking, comparison table,
  penetration chart and selection behavior remain available.
- A selected state exposes the historical BBSR target units in a searchable,
  sortable table with equipment records, point slots, fast points and fast
  share, plus a top-ten point ranking.
- A reset control clears the state and district search. The controls are
  responsive and use native select/search/button elements.
- The section is explicitly non-geometric. No unverified district map or
  boundary rendering was introduced.

### Data and controls

- Source: existing `data/exports/dashboard/bbsr_district_charging_2025_geography.csv`
  and `analytics.charging_by_bbsr_district_2025_harmonized` lineage.
- 400 historical BBSR target units from 401 BNetzA source components.
- Infrastructure date: `2026-09-30`; BBSR geographic stand: `2025-12-31`.
- Equipment and point slots remain separate grains. The validated source-aware
  `source_id` plus equipment Excel-row join is retained.
- KBA vehicle stock is not joined. No district BEV-to-charger ratio is shown.
- The 24 provisional crosswalk mappings remain a warning. Shared KBA code
  `07211` is not allocated or duplicated; July shared Trier stock remains
  counted once in the KBA layer.

### Validation

The preparation script checks 400 unique district targets, 401 source
components, 117,662 equipment rows, 211,253 point slots, 55,098 fast points,
zero unclassifiable power rows, and state-level reconciliation to the existing
16-state export. `npm run prepare:data` passed.

## Extension B — Data Quality & Methodology

The new `/#quality` section is unnumbered and does not represent Report 05. It
uses the prepared aggregate metadata and records:

| Status | Current checks |
|---|---|
| `PASS` | Equipment/point reconciliation, maximum-token connector-power parsing, and KBA code/date key uniqueness |
| `WARNING` | BNetzA coverage boundary, 24 provisional mappings, cross-source date/vintage mismatch, and identifier/privacy boundary |
| `NOT VERIFIED` | District BEV-to-charger ratio |
| `NOT APPLICABLE` | Utilization, service performance, queueing, energy and uptime measures absent from the inputs |

The page inventories BNetzA, KBA, BBSR and local GeoJSON attribution with
source dates. It does not claim that BNetzA covers all public chargers, does
not expose raw records or local paths, and excludes Public Key from the public
joined analytics view.

## Verification

Completed checks:

- `npm run check` — pass (`prepare:data`, Report 04 test, TypeScript check).
- `npm run build` — pass; existing large-bundle advisory only.
- `echarts@5.6.0` — unchanged; review boundary remains `2026-12-04`.
- Chrome desktop — all four numbered routes and `#quality` rendered; district
  selection, search, sort and reset were exercised.
- Chrome responsive emulation at 390×616 — navigation, Geographic View and
  quality cards/source dates/status chips were inspected with no horizontal
  overflow in the inspected views.
- Route-transition console review — the ECharts disposal warning was removed
  with a lifecycle guard in the shared wrapper; only existing dev-time
  performance notices remained.

No real-device QA, push, publication, Pages deployment, or live URL update is
claimed by this batch.

## Handoff and remaining limitations

The district drill-down is ready as a descriptive charging-only extension.
Future Report 05 Regional EV Adoption Dynamics and Report 07 Charging Operator
Landscape may use this handoff after separate source, KPI and implementation
approval. This batch does not implement either report and does not implement
Reports 06 or 08. A future implementation must retain the visible source-date,
boundary-vintage, coverage and attribution controls documented here.
