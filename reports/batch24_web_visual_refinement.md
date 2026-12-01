# Batch 24 web visual refinement

Date: 2026-11-04
Result: `VISUAL_REFINEMENT_PASS`

## Scope

Batch 24 applied the requested presentation-only redesign to the local React,
TypeScript and ECharts dashboard. The work covers the two existing routes,
`#national` and `#geographic`; it does not change the data-preparation
contract, source exports, DuckDB objects or KPI formulas.

## Approved palette

| Role | Color |
|---|---|
| Forest | `#41653E` |
| Sage | `#85AC75` |
| Light sage | `#A8C99D` |
| Warm cream | `#F1EDC6` |
| Deep forest | `#183A0B` |
| Medium forest | `#37601F` |
| Olive green | `#98B638` |
| Lime yellow | `#E2E049` |

The primary interface uses the first four colors. Charts and accents use the
last four. Neutral panel/canvas support colors are pale green-gray and white.

## Implemented changes

- Centralized the Batch 24 palette in `web/src/data/theme.ts` and applied it
  to CSS, ECharts series, map fills, ranking bars, data bars and selection
  states.
- Reworked the wide layout into a compact 1,480 px content frame with five
  KPI cards, dense chart cards and bounded table scrolling. Narrow breakpoints
  collapse cards and analytical grids before content becomes cramped.
- Made the header a fixed compact navigation bar with reserved content space,
  active-page indication, `aria-current`, mouse-without-persistent-outline
  behavior and visible keyboard focus.
- Kept all four charging-power donut segments visible by default and added an
  accessible external legend with selection and clear behavior.
- Set EV stock history to a zero baseline with meaningful `0.5M` intervals
  through `2.5M`, retaining all 33 observations and distinct BEV/PHEV series.
- Kept power-band and equipment-status charts zero-based, with exact band
  colors, explicit labels, a readable `In Wartung` bar and a separate
  `In Wartung 20 records` callout.
- Reworked the geographic map to a green sequential hierarchy, retained all
  16 states and moved the compact min/max legend below the map geometry.
- Kept ranking, penetration, table sorting, data bars and state selection on
  the shared state key.

## Numerical contracts checked

The existing preparation validator passed without data changes:

- 117,662 equipment records.
- 211,253 populated charging-point slots.
- 55,098 fast charging points.
- 2,365,047 national BEVs and 1,226,863 national PHEVs at the latest KBA
  observation.
- 33 KBA history observations.
- Four mutually exclusive charging-power bands with exact total 211,253.
- 16 geographic states.
- Equipment status: 117,642 `In Betrieb` and 20 `In Wartung`.

## Browser and viewport QA

The live local dashboard was inspected in Chrome at 100% zoom for route
navigation, donut legend selection/clear, state-row selection, map/legend
placement and scrolled sticky navigation. Exact-size local headless Chrome
captures were then produced with `--force-device-scale-factor=1` at the
requested viewport dimensions.

| Viewport | National | Geographic | Findings |
|---|---|---|---|
| 1440×900 | [national_1440x900.png](batch24_visual_qa/national_1440x900.png) | [geographic_1440x900.png](batch24_visual_qa/geographic_1440x900.png) | Compact desktop composition; no horizontal page overflow; natural vertical scroll continues below the viewport. |
| 1920×1080 | [national_1920x1080.png](batch24_visual_qa/national_1920x1080.png) | [geographic_1920x1080.png](batch24_visual_qa/geographic_1920x1080.png) | National Summary fits through methodology/footer in one viewport; Geographic View remains intentionally scrollable because the 16-row audit surface continues below the first viewport. |
| 2560×1600 | [national_2560x1600.png](batch24_visual_qa/national_2560x1600.png) | [geographic_2560x1600.png](batch24_visual_qa/geographic_2560x1600.png) | Wide layout remains bounded and balanced; no clipping or page-level horizontal overflow. |

Native 100%-zoom captures from the live Chrome window are also preserved:

- [national_top_100pct.jpg](batch24_visual_qa/national_top_100pct.jpg)
- [national_lower_sticky_100pct.jpg](batch24_visual_qa/national_lower_sticky_100pct.jpg)
- [geographic_top_100pct.jpg](batch24_visual_qa/geographic_top_100pct.jpg)
- [geographic_lower_sticky_100pct.jpg](batch24_visual_qa/geographic_lower_sticky_100pct.jpg)

The lower captures show the fixed navigation remaining visible during natural
scroll. The geographic lower capture shows the bounded dense table beside the
penetration chart, while the map legend is separated from the geometry by a
border and remains below it. No card overlap, chart clipping or persistent
mouse focus outline was observed.

## Interaction QA

- Header buttons switched between both routes and retained the active state.
- The custom charging-band legend changed `aria-pressed` state, created a
  visible clear action and restored all four segments after clearing.
- A geographic table row selected Hamburg and exposed the selection banner;
  the clear action returned to the unselected state.
- The state table exposed all 16 rows, a native sort control, a sort-direction
  button and keyboard guidance for Enter/Space selection.
- Keyboard-visible focus is implemented with `:focus-visible`; mouse clicks do
  not leave a persistent outline.

## Validation commands

Run from `web/` with the repository's explicit Node 22 runtime because the
shell `npm` command is not globally installed:

```text
PATH="<local-node-bin>:$PATH" <local-node-bin>/npm run check
PATH="<local-node-bin>:$PATH" <local-node-bin>/npm run build
```

Both commands passed. The check regenerated the deterministic dashboard artifact
and confirmed 16 states, 33 KBA observations and four mutually exclusive
bands. The production build passed with only the existing non-blocking ECharts
chunk-size advisory.

No raw/reference file, Batch 19 export, DuckDB object, presentation asset, KPI
formula, remote, upload or publication changed.

## Publication-readiness addendum

- `WEB_DASHBOARD_VERIFIED`: the exact-size screenshots and native 100% scroll
  captures listed above exist and were visually inspected; live Chrome also
  confirmed both hash routes, donut selection, geographic sorting, and
  cross-panel state highlighting.
- `GITHUB_DOCS_PARTIAL`: the public documentation kit and manual-only Pages
  workflow are present, but owner/legal license and attribution approvals plus
  clean-checkout release evidence remain open.
- `PUBLICATION_NOT_READY`: no live URL, deployment, upload, or public release
  is claimed. The workflow was not dispatched.
- The current-tree privacy scan found no credentials, raw workbooks,
  DuckDB/WAL files, large binaries, or real personal paths. Five reachable
  historical commits retain personal-path strings in earlier operational
  reports; owner-approved history cleanup with a separately verified backup is
  required before publication. No history rewrite was attempted.
- An existing `origin` remote is configured, but no remote action was taken.
