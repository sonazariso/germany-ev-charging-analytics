# Batch 25 urban/rural dashboard validation

Date: 2026-11-04
Result: `BATCH_25_PASS`

## Objective and scope

Batch 25 adds the third local React/TypeScript/Vite/ECharts page,
`#urban-rural`, titled “Urban vs. Rural Charging Infrastructure.” The two
existing Executive Overview pages, `#national` and `#geographic`, were not
redesigned. The page is a descriptive charging-only presentation of the
historical BBSR 2025 target geography harmonized to the BNetzA 2026-09-30
charging register.

No KBA join, vehicle denominator, Report 04, adequacy interpretation, DuckDB
change, raw-source change, source-export rewrite, remote action, upload,
deployment or publication was performed.

## Source and reconciliation

The page reads the validated tracked export
`data/exports/dashboard/bbsr_type_charging_2025_geography.csv`. Its manifest
contract and exact Type 1–4 values are checked by `web/scripts/prepare-data.mjs`
before the frontend JSON is generated. The authoritative reconciliation is:

| BBSR type | Historical units | BNetzA source components | Charging points | Fast share |
|---|---:|---:|---:|---:|
| 1 — Independent urban districts | 68 | 69 | 69,863 | 18.75% |
| 2 — Urban districts | 131 | 132 | 77,986 | 26.82% |
| 3 — Rural districts with concentration approaches | 98 | 98 | 32,342 | 32.63% |
| 4 — Sparsely populated rural districts | 103 | 103 | 31,062 | 33.88% |
| **National total** | **400** | **401** | **211,253** | **26.08%** |

The harmonization controls remain visible in the page methodology note:
Hanau and remaining Main-Kinzig are consolidated to the historical BBSR target,
the Kassel city classification uses the corrected historical layer, and Trier
and Trier-Saarburg remain separate. The page does not use the KBA crosswalk or
the Batch 13.1 hypothetical classifications.

## Exclusive power-band derivation

The source export contains nested point counts. The preparation script derives
the mutually exclusive display bands without changing the source export:

```text
normal = normal (<=22 kW)
fast below 150 kW = fast - points_ge_150_kw (>22 and <150 kW)
high power 150–<350 kW = points_ge_150_kw - points_ge_350_kw
ultra-fast >=350 kW = points_ge_350_kw
```

| BBSR type | Normal | Fast <150 kW | High 150–<350 kW | Ultra-fast >=350 kW | Sum |
|---|---:|---:|---:|---:|---:|
| 1 | 56,761 | 3,409 | 8,515 | 1,178 | 69,863 |
| 2 | 57,069 | 5,421 | 12,869 | 2,627 | 77,986 |
| 3 | 21,788 | 2,677 | 6,431 | 1,446 | 32,342 |
| 4 | 20,537 | 2,641 | 6,185 | 1,699 | 31,062 |
| **National total** | **156,155** | **14,148** | **34,000** | **6,950** | **211,253** |

The preparation validation rejects negative exclusive bands and checks both
the national sum and every category sum. No KBA data is needed for this
derivation.

## Implemented page

- Four type-specific KPI cards show exact charging-point counts, fast-point
  share and national point share.
- The absolute horizontal bar chart uses a zero baseline, exact point labels,
  national shares and historical-unit counts in the confined tooltip.
- The 100% stacked horizontal chart shows normal, fast below 150 kW, high power
  150–<350 kW and ultra-fast composition. Its tooltip reports share, exact
  count and category total.
- The comparison table includes BBSR type, historical geographic units,
  charging points, fast-point share, `>=150 kW` share and `>=350 kW` share.
- Three findings cover absolute scale, relative fast mix and high-power
  composition. They remain descriptive and explicitly avoid adequacy claims.
- Category selection is linked across the two charts and table. Selection is a
  highlight only; it does not filter totals. Clear selection restores the
  default. Chart clicks, native category buttons, table-row clicks and
  Enter/Space row activation are supported; `aria-pressed` and visible
  keyboard focus states are present.
- Source dates and limitations state the charging-only scope, distinct
  equipment/point grains, BBSR/BNetzA dates, historical boundary handling, no
  KBA ratio, and no adequacy/demand/accessibility/utilization/availability or
  causal claim.

## Validation commands

Run from `web/` with a temporary official Node 22 runtime because the system
PATH did not provide `node` or `npm`:

```text
npm run prepare:data   PASS
npm run check          PASS
npm run build          PASS
```

The build completed with Vite 7.1.7. It emitted only the existing non-blocking
warning that the minified ECharts chunk exceeds the default 500 kB advisory
threshold.

## Browser and visual QA

The browser connector was unavailable in this environment, so a fresh local
Google Chrome window was used for the interactive checks. The route loaded at
`http://127.0.0.1:4174/#urban-rural` and the accessibility tree exposed the
four cards, both charts, all four table rows, findings and limitations.

Verified interactions:

- navigation from Urban vs. Rural to Geographic View and back;
- category selection with `aria-pressed` state and visible clear-selection
  controls;
- clear selection returning all category controls to the unselected state;
- route navigation recreating the default selection state; and
- existing Geographic View content remaining available after navigation.

Exact local captures were rendered at device scale factor 1, equivalent to
browser zoom 100%, and reviewed at both requested viewport sizes:

- [Urban vs. Rural — 1440×900](batch25_visual_qa/urban_rural_1440x900.png)
- [Urban vs. Rural — 1920×1080](batch25_visual_qa/urban_rural_1920x1080.png)

The captures show the fixed navigation, four KPI cards, zero-baseline bar
chart, green 100% stacked legend, and responsive chart/table layout without
overlap or page-level horizontal overflow. The 1440×900 view naturally places
the table below the chart row; the 1920×1080 view exposes the table header and
first rows. Tooltip configurations use confined placement so chart overlays do
not escape their chart regions.

## Files and hygiene

Implementation files:

- `web/src/pages/UrbanRuralView.tsx`
- `web/src/data/types.ts`
- `web/src/App.tsx`
- `web/src/components/SourceDates.tsx`
- `web/scripts/prepare-data.mjs`
- `web/src/styles.css`
- regenerated `web/public/data/dashboard.json`

Documentation and evidence were updated in the root README, project status,
changelog, dashboard design/architecture/KPI/roadmap docs, `web/README.md`,
this report and the two visual captures. The private Persian KPI catalog was
updated outside Git and was not staged. Source exports, raw workbooks,
reference files and DuckDB were unchanged.

## Remaining boundary

This page compares published charging counts and composition by historical BBSR
type. It is not a historical infrastructure time series, an official 2026
administrative classification, a BBSR/KBA vehicle-stock bridge, or a measure
of service adequacy or utilization. Publication remains subject to the
project's existing licensing, attribution, history-cleanup and explicit
deployment approvals.
