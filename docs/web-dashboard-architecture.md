# Web dashboard architecture

## Status and boundary

### Batch 51 Report 05 form accessibility — 2026-11-11

The three existing native selectors in `EvAdoptionView.tsx` now expose stable
unique `id`/`name` pairs for state, comparison window, and ranking metric. They
remain wrapped by their existing visible labels, preserving implicit label
association without redundant ARIA or markup restructuring. The dependency-free
Report 05 contract test checks the three exact pairs and uniqueness from the
source; no DOM-rendering dependency was introduced. Values, handlers, reset and
period behavior, chart/table/KPI contracts, CSS, ECharts `5.6.0`, and the
privacy boundary remain unchanged. Browser/Console QA is not claimed because
the browser host was unavailable; the `new-tab-page` navigation warning is a
browser-level residual outside project scope.

### Batch 50 Report 05 mobile axes — 2026-11-11

Report 05’s `State Growth Ranking` and `BEV Penetration Change` charts retain
their desktop ECharts options as the base and own chart-local responsive media
overrides through 520px. The mobile options calculate explicit rounded
`min`/`max`/`interval` values from the current chart data instead of relying
only on the approximate `splitNumber` hint. They use compact count and `pp`
formatters, three segments/four sparse labels through 520px, two segments at
chart widths up to 360px, overlap suppression, and tighter state-label/grid geometry. The
shared `EChart` component, data preparation, ranking values, and other reports
remain unchanged. Browser, Console, and real-device QA are not claimed because
the browser host was unavailable.

### Batch 49 Report 05 mobile axis readability — 2026-11-10

Report 05’s `BEV Penetration Change` chart retains its desktop ECharts option
as the base and adds a chart-local `media` override through 520px. The narrow
configuration reduces value-axis tick density, enables axis-label overlap
suppression, tightens the grid, and keeps the `pp` formatter and exact
tooltip/data-label formatters. Its bounds keep zero visible for the current
nonnegative values and preserve padded negative values if they occur. The
shared `EChart` component, data preparation, and other chart defaults remain
unchanged. Browser, Console, and real-device QA were unavailable and are not
claimed.

### Batch 48 mobile chart readability corrections — 2026-11-10

Report 01’s Power Band Distribution and Equipment Status charts keep their
desktop ECharts options as the base and add chart-local `media` overrides for
viewports up to 520px. The mobile override compacts numerical value-axis labels
to `k` notation, requests fewer ticks, enables axis-label overlap suppression,
and reduces the horizontal grid footprint while retaining readable category
labels and the exact tooltip/data-label formatters. The shared `EChart`
component and other chart defaults remain unchanged. Browser visual QA could
not be run because the computer-use browser host was unavailable; this batch
does not claim 320px, 390px, 430px, desktop, Console, or real-device visual
success.

### Batch 46 sanitized candidate — 2026-11-09

The independent local candidate at
`../germany-ev-charging-analytics-release-candidate-20261105` contains the
current seven-route static presentation layer: six approved numbered reports
and the unnumbered `#quality` section. It is committed locally as
`9981819f07771440f51c67d3ab5d6b1c9423c03f`; the earlier four-route public
baseline remains unchanged. The candidate uses only sanitized prepared
extracts and local geometry, preserves the Pages base path and
`echarts@5.6.0`, and does not publish raw workbooks, DuckDB/WAL files,
private paths, source-preparation modules, screenshots, or unused icons.

The deterministic preparation/check path and production build passed. Pages
base HTTP smoke and static privacy checks passed; interactive browser and
Console QA remain unverified because the computer-use browser host was
unavailable. No push, deployment, workflow dispatch, remote change, or
history rewrite was performed.

Batch 27.1 maintains a local, static web dashboard for the validated Batch 19
dashboard export contracts and Batch 21 presentation preparation. The export
version retains its historical Batch 19 identifier for lineage, but the active
storage path and browser contract are neutral and web-only. It is a presentation
layer, not a replacement for the DuckDB model and not a new analytical source.
The browser does not connect to DuckDB, the official workbooks, or an external
API.

Batch 43 extends the existing presentation layer with a district drill-down
inside `/#geographic` and an unnumbered `/#quality` Data Quality & Methodology
section. Both consume the existing validated dashboard export contracts and
metadata. No DuckDB view, raw workbook, reference crosswalk, or new export
schema was created for these extensions.

Batch 44 adds the local `/#ev-adoption` Report 05 page. It consumes the
existing validated KBA state export and national history, derives dated stock
changes in the preparation layer, and keeps the official Germany total and
`Sonstige` residual separate from the 16-state scope. No DuckDB view, raw
workbook, dependency, or new export schema was created.

Batch 45 adds the local `/#operators` Report 07 page. It reads the new
privacy-screened `operator_charging_2026_09_30.csv` export at the exact raw
operator-label × state × snapshot-date grain. Raw labels are retained only
inside the local preparation process; the public JSON/CSV contains aggregate
operator buckets, including the fixed `Withheld individual operators` bucket,
and no row-level identifiers or personal operator names. Labels carrying GbR or
explicit person/household cues remain withheld even when a legal-form marker is
present.

The build is deterministic:

1. `web/scripts/prepare-data.mjs` reads the ten approved dashboard CSV
   inputs, including the validated historical BBSR district and type exports.
2. It verifies Batch 19 manifest hashes, row counts, column counts, dates,
   state membership, national/state reconciliations, the 33-row history, and
   the four mutually exclusive power bands.
3. It writes one normalized artifact at
   `web/public/data/dashboard.json`, including source checksums, source dates,
   validation results, and map provenance.
4. Vite serves the React application and the browser reads only that JSON and
   the local GeoJSON asset.

The Vite base is `/` for local development and is supplied as
`VITE_BASE_PATH=/<repository-name>/` by the manual-only Pages workflow. Runtime
data and geometry URLs use `import.meta.env.BASE_URL`, so the same build works
at a GitHub Pages project-site path. Navigation remains hash-based; no server
rewrite is required for `#national`, `#geographic`, `#urban-rural`,
`#fleet-charging`, `#ev-adoption`, `#operators` and `#quality`. The first public Pages release is verified at
`https://sonazariso.github.io/germany-ev-charging-dashboard/`; the owner
confirmed the four routes on Mac and iPhone. This is owner-confirmed
availability, not an independent device/functional test. The earlier public
release contains four routes; the Batch 46 independent candidate contains
Reports 05 and 07 plus the quality section, but does not claim those additions
as deployed.

```mermaid
flowchart LR
    A[Batch 19 validated CSV exports] --> B[Batch 21 presentation CSVs]
    A2[Historical BBSR 2025 type export] --> C
    A --> C[web/scripts/prepare-data.mjs]
    B --> C
    C --> D[web/public/data/dashboard.json]
    E[Local Germany state GeoJSON] --> F[React + ECharts map]
    D --> G[National Summary]
    D --> H[Geographic View]
    D --> H2[Urban vs. Rural]
    D --> H3[Fleet & Charging Distribution]
    D --> H4[Regional EV Adoption Dynamics]
    D --> H5[Charging Operator Landscape]
    F --> H
    G --> I[Local Vite build]
    H --> I
```

## Runtime structure

- `web/src/App.tsx` provides the hash-based six-report shell plus the
  unnumbered quality section, header navigation,
  loading/error states, base-aware brand mark, source-date footer and page
  routing. The active shell has no image hero/banner.
- `web/src/pages/NationalSummary.tsx` renders the national cards, interactive
  power-band mix, KBA stock history, and equipment status view. Its two
  horizontal lower charts own their mobile-only value-axis readability
  overrides; these are deliberately not shared defaults.
- `web/src/pages/GeographicView.tsx` renders the local 16-state map, ranking,
  comparison table, BEV-penetration chart, historical BBSR district drill-down
  and cross-panel selection state. Districts use no geometry.
- `web/src/pages/FleetChargingView.tsx` joins the validated state contracts in
  memory, derives the 16-state observed distribution and owns the linked
  chart/table metric presentation. It does not add a map, simulator, or new
  export.
- `web/src/pages/EvAdoptionView.tsx` renders Report 05 from the prepared
  dated state-stock rows, with period/state controls, development charts,
  rankings, penetration change, and a sortable all-state table. The
  penetration chart owns its narrow-screen value-axis readability override. It
  does not recalculate source KPIs or join charging infrastructure.
- `web/src/pages/OperatorView.tsx` renders Report 07 from the privacy-safe
  state-grain export, derives named-label register shares, keeps the withheld
  bucket in denominators, and provides sortable/searchable controls.
- `web/src/pages/DataQualityView.tsx` renders the unnumbered source inventory,
  reconciliation checks, status labels, KPI definitions and limitations from
  the prepared metadata.
- `web/src/components/EChart.tsx` owns ECharts registration, resize handling,
  disposal and option updates; chart components receive no raw CSV input.
- `web/src/data/theme.ts` and `web/src/styles.css` define the approved Batch 24
  palette: forest `#41653E`, sage `#85AC75`, light sage `#A8C99D`, warm cream
  `#F1EDC6`, and the stronger chart colors deep forest `#183A0B`, medium forest
  `#37601F`, olive `#98B638`, and lime yellow `#E2E049`.

The pages intentionally use separate semantic components for KPI cards, chart
cards, date/source labels and selection banners. This keeps source dates and
methodology notes attached to the views that need them rather than hiding them
in a global legend.

## Active report contract

The runtime routes and their validated inputs are:

| Report | Hash route | Inputs | KPI boundary |
|---|---|---|---|
| National Summary | `/#national` | `national_charging_2026_09_30.csv`, `kba_national_stock_history.csv`, and the two preparation CSVs | BNetzA equipment/point counts, declared equipment MW, mutually exclusive maximum-per-point power bands, status, and national KBA history. |
| Geographic View | `/#geographic` | `state_charging_2026_09_30.csv`, `state_ev_charging_comparison_2026.csv`, and the local 16-feature GeoJSON | Sixteen-state charging counts and declared-power shares, KBA passenger-car/BEV/PHEV stock, and BEV penetration. The comparison is KBA `2026-07-01` versus BNetzA `2026-09-30`. |
| Urban vs. Rural Charging Infrastructure | `/#urban-rural` | `bbsr_type_charging_2025_geography.csv` and its provenance metadata | Four historical BBSR types, 400 target units from 401 source components, charging points, fast share, and `>=150`/`>=350 kW` composition. No KBA join. |
| EV Fleet & Charging Regional Distribution | `/#fleet-charging` | `state_charging_2026_09_30.csv` and `state_ev_charging_comparison_2026.csv` through `dashboard.json` | Sixteen-state BEV stock, published point slots, BEV share, charging-point share, percentage-point difference, `CONTEXT_ONLY` BEVs per point, and sortable comparison. No simulator, KBA registration-region or BBSR join. |
| Regional EV Adoption Dynamics | `/#ev-adoption` | `kba_state_ev_stock_2026.csv` and `kba_national_stock_history.csv` through `dashboard.json` | Sixteen-state BEV/PHEV stock at three KBA dates, interval/cumulative changes, safe percentage changes, BEV penetration and percentage-point changes, contribution to 16-state BEV change, and official Germany reconciliation. |
| Charging Operator Landscape | `/#operators` | `operator_charging_2026_09_30.csv` through `dashboard.json` | Exact trimmed raw operator label/bucket × federal state × BNetzA date; equipment, point, normal/fast counts, register-only shares and sortable concentration view. Privacy screen suppresses individual/uncertain labels. |
| Data Quality & Methodology | `/#quality` | Prepared `dashboard.json` metadata, validated source dates and local attribution links | Unnumbered quality appendix with source inventory, reconciliation, coverage caveats, KPI definitions, and limitations. It is not a numbered report. |

All six reports are descriptive. The quality section documents evidence and
limitations; it is not a numbered report. Equipment rows and point slots remain
separate; the state report keeps `Deutschland`/`Sonstige` outside the 16-state
sum; and the BBSR report keeps its 2025 geographic vintage visible. No report
measures adequacy, demand, utilization, availability, queueing, or causality.

## Project identity assets

The shell serves the exact approved recolored icon from
`web/public/branding/icon-64.png` as the header mark and
`web/public/branding/favicon.ico` as the favicon. The photographic hero/banner
was removed in Batch 25.1, so the active runtime has no large image asset.
All URLs are derived from `import.meta.env.BASE_URL` or `%BASE_URL%` so they
work at `/` during local development and at the GitHub Pages project path.

## Data and relationship rules

The dashboard preserves the existing contracts:

- equipment rows and charging-point slots remain different grains;
- charging power is classified by the maximum declared power per point;
- the four displayed power bands are mutually exclusive and sum to 211,253;
- KBA stock is registered passenger-car stock, not sales;
- the national KBA total and the 16-state KBA total remain visibly distinct;
- the state comparison is explicitly cross-snapshot: KBA 2026-07-01 versus
  BNetzA 2026-09-30;
- the urban/rural page uses historical BBSR 2025 target units and BNetzA
  2026-09-30 charging-only source components; it does not join KBA;
- the district drill-down uses the existing historical BBSR target-unit export,
  keeps equipment and point slots at separate grains, and exposes only
  charging-only district metrics; it does not join KBA stock or publish a
  district BEV ratio;
- the 401 BNetzA source components reconcile to 400 historical BBSR targets;
  source-aware `source_id` plus equipment-row lineage is preserved, shared
  KBA Trier stock is not allocated or duplicated, and the 24 provisional
  crosswalk mappings remain visible as a caveat;
- the fleet page derives BEV share, charging-point share, and their
  percentage-point difference from the 16-state totals, labels BEVs per point
  `CONTEXT_ONLY`, and does not introduce an adequacy, utilization, demand,
  shortage, surplus, or causal KPI.
- Report 05 uses one row per named state and KBA reference date for the three
  snapshots `2026-01-01`, `2026-04-01`, and `2026-07-01`. BEV/PHEV stock
  changes use the earlier snapshot for interval growth; cumulative changes use
  January as the baseline. BEV penetration is `BEV stock / passenger-car stock`
  and penetration change is in percentage points. State contribution is the
  state's BEV change divided by the total 16-state BEV change. Zero or missing
  denominators produce null percentage fields. Official `Deutschland` and
  `Sonstige` are reconciled separately and never distributed across states.
- Batch 47 keeps Report 05 comparison-window labels synchronized with the
  selected interval and uses a zero lower axis bound for all-nonnegative
  rankings while preserving valid negative values.
- Batch 47 scopes Report 07 operator choices to the selected state and clears
  incompatible operator selections before rendering the federal-state chart;
  no KPI aggregation, denominator, or privacy field changes.

No database, raw workbook, reference crosswalk, or new dashboard export schema
is written by the web preparation script. Batch 47 regenerates the existing
`dashboard.json` presentation artifact with the validated district,
`evAdoption`, privacy-safe operator, and quality members.

## Geographic asset

The map uses the local low-resolution federal-state GeoJSON asset at
`web/public/data/germany-states.geo.json`. It contains 16 named features with
the `DE-XX` state codes used by the dashboard. The source, license, access
date, checksum, and GIS-DATA/DIVA-GIS attribution are recorded in
`web/public/data/geo-attribution.md` and are shown in the page footer.

The geometry is used only for visual state recognition. All displayed metrics
come from validated CSV exports and are joined by the explicit state name/code
contract in the prepared JSON; values are never inferred from geometry.

## Local operation

From `web/`:

```bash
npm ci
npm run prepare:data
npm run check
npm run build
npm run preview
npm run dev -- --host 127.0.0.1
```

The local routes are `/#national`, `/#geographic`, `/#urban-rural`,
`/#fleet-charging`, `/#ev-adoption`, `/#operators` and `/#quality`.
`npm run check` rebuilds
the JSON artifact and runs TypeScript validation. `npm run build` performs the
production Vite build, and `npm run preview` serves that built bundle locally.
For a Pages-path rehearsal, run
`VITE_BASE_PATH=/germany-ev-charging-analytics/ npm run build` and serve
`dist/` below that same path.

## Batch 25 data contract and state

The preparation script reads
`data/exports/dashboard/bbsr_type_charging_2025_geography.csv` and verifies its
manifest row/column contract and expected Type 1–4 values before constructing
the `urbanRural` array in `dashboard.json`. The source rows contain nested
normal, fast, `>=150 kW` and `>=350 kW` point counts. The browser contract
derives the exclusive bands as:

```text
normal = normal
fast below 150 kW = fast - >=150 kW
high power 150–<350 kW = >=150 kW - >=350 kW
ultra-fast >=350 kW = >=350 kW
```

The result reconciles to the national 211,253 point total and to each of the
four historical type totals. No source CSV, raw workbook or DuckDB object is
rewritten by this step. The metadata records the BBSR and BNetzA dates,
historical unit/source-component counts, the source hash and the validation
totals.

Report 04 is implemented at `/#fleet-charging` as a single status-only page. It
reuses the validated state arrays in `dashboard.json`, derives the two state
shares and their percentage-point difference from the 16-state totals, and
offers a toggle to the dated context ratio. No target input, simulator,
proposed-addition calculation, official sufficiency threshold, map,
registration-region selector or BBSR/KBA join is exposed. The former Batch 27
simulator is retained only as superseded historical evidence.

`web/src/pages/UrbanRuralView.tsx` owns the page-level selection state and
renders the KPI cards, both charts, exact comparison table, findings and
methodology notes. Selection is a highlight state only; it is not a data
filter. Returning to the route recreates the deterministic default state, so
navigation does not leak a prior category selection.
