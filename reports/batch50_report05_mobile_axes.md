# Batch 50 — Report 05 mobile X-axis readability

Date: 2026-11-11

Project: `/Users/admin/dev/germany-ev-charging-analytics`

Sanitized release candidate: `/Users/admin/dev/germany-ev-charging-analytics-release-candidate-20261105`

## Scope and result

Batch 50 addresses the two owner-approved Report 05 mobile chart defects:

1. `State Growth Ranking`
2. `BEV Penetration Change`

Current result: `LOCAL_IMPLEMENTATION_VALIDATED; CANDIDATE_SYNC_VALIDATED; BROWSER_QA_UNVERIFIED`.

The change is presentation-only. No source workbook, prepared export, KPI
formula, denominator, source date, dependency, shared ECharts default, Report
06/08 surface, or privacy rule changed.

## Investigation and root cause

### State Growth Ranking

Batch 49 did not modify this chart. It retained a desktop-oriented
`left: 154px` / `right: 92px` ECharts grid at mobile widths and used the full
count formatter for a value axis. Once card padding and the 16-state label
column were accounted for, the remaining plot was too narrow for the default
value-axis tick labels. The chart’s data, sorting, selection, highlighting,
and reset behavior were not the cause.

### BEV Penetration Change

Batch 49’s `maxWidth: 520` media rule is evaluated by ECharts against the chart
instance width, and ECharts also reevaluates it during `resize`. The rule was
therefore a valid responsive mechanism. It was insufficient because
`splitNumber: 2` is an approximate tick-count hint, not an exact interval;
the chart also supplied explicit padded `min`/`max` bounds. ECharts could still
choose a denser “nice” interval, while `hideOverlap` only suppresses labels
after layout and does not guarantee a sparse, edge-safe tick sequence. The
fixed mobile grid also left less plot width than necessary.

## Exact implementation

`web/src/pages/EvAdoptionView.tsx` now contains:

- a compact count-axis formatter producing `k`/`M` labels for mobile ranking
  axes;
- a percentage-point formatter that renders zero as `0` and keeps the `pp`
  unit for nonzero ticks;
- a small axis-interval helper that derives a readable `1/2/3/5/10 × 10^n`
  interval from the current data range and rounds the mobile bounds to it;
- explicit mobile `min`, `max`, and `interval` values for both charts;
- three segments/four sparse tick positions through chart widths of 520px and
  two segments/three positions through 360px, with corresponding chart-local
  grid/state-label margins; and
- `hideOverlap` as a secondary safety net rather than the primary correction.

The desktop options remain the existing base options. The mobile data arrays
are the same 16 state rows, sorted by the selected metric. Tooltips and
bar-end labels continue to use the existing exact count, percentage, and
two-decimal percentage-point formatters. The lower bound remains zero for
nonnegative values; valid negative values expand the lower bound below zero.

## Validation

### Development repository

From `web/`:

- `npm run check` — PASS: deterministic preparation, Report 04, Report 05,
  Report 07, and TypeScript validation.
- `npm run build` — PASS: Vite `7.3.7`; the existing large JavaScript chunk
  warning remains non-blocking.
- `git diff --check` — PASS.

Prepared values remained unchanged: 117,662 equipment records, 211,253
charging-point slots, 55,098 fast charging points, 48 Report 05 state/date
rows, and 7,139 privacy-safe Report 07 rows. ECharts remains `5.6.0` and no
dependency was upgraded.

### Browser and visual QA

The computer-use browser host was unavailable. The following are therefore
`NOT VERIFIED`, with no visual PASS claimed:

| Viewport | Result |
|---|---|
| 320 × 844 | NOT VERIFIED |
| 390 × 844 | NOT VERIFIED |
| 430 × 844 | NOT VERIFIED |
| Desktop width | NOT VERIFIED |

Pending browser checks include axis overlap/clipping, state-name readability,
all 16 visible bars, exact tooltip/bar-end values, metric selector, all three
comparison windows, highlighting, Reset, horizontal overflow, Console output,
and desktop visual preservation.

### Candidate, reconciliation, and privacy

The sanitized candidate contains only the approved `web/src/pages/EvAdoptionView.tsx`
change and release-facing README/status text. It passed:

- `npm run check`;
- `npm run build`;
- `VITE_BASE_PATH=/germany-ev-charging-dashboard/ npm run build`;
- the production artifact allow-list and Pages-root asset guard;
- the static privacy-boundary scan;
- KPI reconciliation for 117,662 equipment, 211,253 charging points, 55,098
  fast charging points, 48 Report 05 rows, and 7,139 Report 07 rows; and
- local HTTP smoke for the root, Pages-base shell, dashboard JSON, GeoJSON,
  attribution notice, and favicon.

The candidate’s pre-existing untracked `web/dist/` and `web/node_modules/`
directories were not staged. No push, upload, workflow dispatch, deployment,
or publication is authorized or performed.

## Remaining blockers and recommendation

Complete owner/browser QA at all requested widths, including the Jan → Apr,
Apr → Jul, and Jan → Jul windows. Until that happens, the recommendation is
`NO-GO FOR PUBLICATION`; this batch stops before any remote action.
