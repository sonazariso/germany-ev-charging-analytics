# Batch 30 — ECharts advisory exposure and isolated v6 compatibility trial

Date: 2026-11-04
Result: BATCH30_PARTIAL

## Executive result

The main application remains unchanged at ECharts 5.6.0. A fresh audit still reports
one moderate direct-production advisory, GHSA-fgmj-fm8m-jvvx / CVE-2026-45249,
whose patched release is ECharts 6.1.0. The current four-report code does not
contain the vulnerable Lines-series preconditions: there is no series with
type: 'lines', and the only type: 'line' series use numeric data arrays and an
explicit custom tooltip formatter.

An isolated disposable worktree upgraded only ECharts to 6.1.0 and passed clean
installation, both audits, the type/data checks, root and GitHub Pages-base
builds, all four route renders, representative interactions, and visual
comparison. No visual difference was observed in the tested desktop or narrow
layout states. The result remains PARTIAL because this environment did not expose
a true device-width/mobile viewport or an independent pointer-hover capture for
the ECharts tooltip layers.

The recommended next decision is A: approve a follow-up ECharts 6.1.0
dependency-only change after true mobile-width QA and owner approval. Until that
approval is recorded, the current dependency alert is an interim, time-limited
risk acceptance through 2026-12-04. Publication remains blocked.

## Safety and scope

- Read AGENTS.md, PROJECT_STATUS.md, the Batch 27/27.1 validation reports, the
  Batch 28 publication report, the Batch 29 dependency report, and the approved
  dashboard design documents before testing.
- Main HEAD was 5e02f53 (Batch 29) with a clean worktree.
- The trial ran in disposable worktree
  /private/tmp/germany-ev-charging-analytics-batch30-echarts6 at the exact
  Batch 29 commit. Its only tracked changes were web/package.json and
  web/package-lock.json.
- The main application source, CSS, assets, data, KPI calculations, workflows,
  history, remote state, and publication state were not changed. Nothing was
  pushed, dispatched, uploaded, deployed, force-pushed, or rewritten.

## Advisory and exact exposure findings

The GitHub advisory reports a moderate XSS issue in the built-in tooltip
rendering for an ECharts Lines series before 6.1.0 when all of these conditions
are present: a Lines series, a tooltip without a user formatter, and a
series.data[i].name value that can contain raw HTML. The advisory recommends
6.1.0 as the patched version. See the
[GHSA/CVE advisory](https://github.com/advisories/GHSA-fgmj-fm8m-jvvx). The
ECharts 6 upgrade guide documents breaking changes including the default theme,
legend placement, axis-label overflow handling, and rich-text inheritance; see
the [ECharts 6 upgrade guide](https://echarts.apache.org/handbook/en/basics/release-note/v6-upgrade-guide/).

The exact repository evidence is:

| Surface | Exact evidence | Exposure conclusion |
| --- | --- | --- |
| Shared wrapper | web/src/components/EChart.tsx:3, 17-21 imports and registers BarChart, LineChart, MapChart, and PieChart; no LinesChart. The wrapper initializes ECharts at lines 50-51 and applies options at lines 63-65. | No Lines-series registration exists. |
| Report 01 National | web/src/pages/NationalSummary.tsx:18-25 defines the HistoryTooltip formatter. Lines 103-111 set trigger axis, confine true, and formatter HistoryTooltip. Lines 132-150 contain exactly two series with type line at lines 135 and 144; both data arrays are numeric maps of BEV/PHEV stock. | Not the vulnerable type lines. The axisPointer type line at line 106 is a pointer style, not a series type. |
| Report 02 Geographic | web/src/pages/GeographicView.tsx:33-38 builds the map tooltip from validated state rows; lines 47-54 set confine and formatter; lines 67-84 define the map series. Lines 94-115 and 124-145 define bar series with explicit formatters. | No Lines series; names are local validated state labels and every tooltip path is formatted. |
| Report 03 Urban/Rural | web/src/pages/UrbanRuralView.tsx:33-46 defines validated-row tooltip builders. Lines 53-60 and 101-112 set explicit confined formatters; lines 81-97 and 143-171 define only bar series. | No Lines series; category names come from validated local rows. |
| Report 04 Fleet/Charging | web/src/pages/FleetChargingView.tsx:88-114 defines the confined regional tooltip; lines 133-166 define a bar series whose names are validated state labels. | No Lines series; no unformatted built-in tooltip path. |

Repository-wide source scans across web/src/components, web/src/pages, and
web/src/scripts found zero type: 'lines' occurrences, two type: 'line'
occurrences (the National BEV and PHEV series), and no dangerouslySetInnerHTML or
innerHTML usage. The line-series point data contains numbers, not per-point
name-bearing objects. Tooltip HTML is manually assembled from local
source-derived labels and formatted numeric values; the current dashboard does
not accept runtime user-authored chart data.

This is an exposure assessment, not a claim that the dependency alert is
resolved. The npm advisory remains present until the main dependency is upgraded
or the owner records the interim risk decision.

## Main dependency audit

Fresh command: npm audit --json from web, exit status 1.

| Field | Result |
| --- | --- |
| Total vulnerabilities | 1 |
| Severity | 1 moderate; 0 low, high, or critical |
| Direct dependency | echarts |
| Affected range | <6.1.0 |
| Main version | 5.6.0 |
| Other alerts | None; Vite 7.3.7 and esbuild 0.28.2 advisories remain absent |

The production-only audit reported the same single ECharts finding. The current
main dependency state is intentionally unchanged.

## Isolated ECharts 6.1.0 trial

The disposable worktree executed npm install --save-exact echarts@6.1.0 without
--force, followed by npm ci. The trial changed only ECharts 5.6.0 to 6.1.0 and
its transitive zrender 5.6.1 to 6.1.0; Vite 7.3.7 and esbuild 0.28.2 were
unchanged.

| Validation | Result |
| --- | --- |
| npm ci | PASS; 73 packages installed |
| npm audit --json | PASS; 0 vulnerabilities |
| npm audit --omit=dev --json | PASS; 0 vulnerabilities |
| npm ls echarts vite esbuild --all | PASS; echarts 6.1.0, Vite 7.3.7, esbuild 0.28.2 |
| npm run check | PASS; data preparation, Report 04 status-only calculations, and TypeScript |
| npm run build | PASS; root-base Vite build |
| VITE_BASE_PATH=/germany-ev-charging-analytics/ npm run build | PASS; Pages-base build |
| Browser route QA | PASS for #national, #geographic, #urban-rural, and #fleet-charging |
| Data identity | PASS; dashboard.json SHA-256 remained b89c39c1653ea3dbd942bb5ce2e2a88a4071756b2a1fd004d2a48ba78124496e in main and trial |

Both builds emitted only the existing non-blocking large-JavaScript-chunk
warning. The trial produced a roughly 943 kB main JavaScript chunk; no runtime
build error or audit finding appeared.

## Browser and visual comparison

Baseline captures were taken from the current main source server at 100% desktop
zoom before the trial. The trial was then served locally from port 4181 and
captured at the same desktop zoom. All four routes rendered with the approved
green palette, fixed navigation, source-date pills, KPI values, charts, table
structure, map, local assets, and Report 04 status-only language. The observed
values remained:

- National: 117,662 equipment records, 211,253 points, 55,098 fast points,
  2,365,047 BEVs, 1,226,863 PHEVs, and 9,215.4 MW.
- Geographic: 16 states, Nordrhein-Westfalen at 41,536 points, Hamburg at
  5.97% BEV penetration, and Sachsen-Anhalt at 39.89% fast-point share.
- Urban/Rural: Type 1 69,863, Type 2 77,986, Type 3 32,342, and Type 4 31,062.
- Fleet/Charging: 2,362,218 BEVs, 211,253 points, and 11.18
  CONTEXT_ONLY BEVs per point.

The same four routes were checked with the recorded 150% browser-zoom
responsive-layout proxy. This is not a true mobile device viewport. The proxy
showed the National KPI row reflowing to 3+2, Geographic highlights and the map
remaining visible, Urban/Rural controls and KPI cards wrapping, and Fleet
controls and KPI cards remaining visible without apparent overflow.

Representative ECharts 6 interactions passed:

- National band selection changed the donut/bar emphasis and exposed a clear
  action; clearing restored the default state.
- Geographic table sort reversed the BEV-penetration order, and a canvas click
  selected Nordrhein-Westfalen, showing the linked selection banner and
  highlighting related views.
- Urban/Rural Type 2 selection changed the linked chart emphasis while leaving
  totals and denominators unchanged.
- Fleet switched to the BEVs-per-point chart and expanded the methodology
  disclosure with the 91-day source-date limitation.

The available native UI control exposed no independent pointer-move/hover action,
so tooltip hover was verified structurally through source formatters, confined
tooltip configuration, and rendered chart presence rather than by a separate
pointer-hover screenshot.

## Decision and remaining blockers

Recommended decision A: approve ECharts 6.1.0 for a separate dependency-only
follow-up after true mobile-width browser QA and explicit owner approval. The
isolated trial provides strong compatibility evidence, but this Batch 30 does
not silently apply a major dependency upgrade to main.

Interim decision B: until A is approved, accept the remaining dependency alert
only as a time-limited, evidence-backed risk acceptance through 2026-12-04.
Do not publish or dispatch during that interval. Reassess at the deadline or
earlier if any chart begins consuming user-authored names, Lines series, or an
unformatted tooltip.

Independent publication blockers remain: source-derived and map/brand licensing,
owner-approved history/privacy remediation, GitHub Pages settings and deployment
evidence, CI/publication approval, and the unresolved main-tree npm advisory
decision. No publication readiness is claimed.

## Documentation changed

- reports/batch30_echarts_compatibility.md
- docs/decisions.md
- docs/publication-readiness.md
- PROJECT_STATUS.md
- CHANGELOG.md
- The private Persian KPI reference outside Git was updated separately and
  remains untracked.

No README change was necessary. No application, design, asset, data, or
dependency file in main was changed.
