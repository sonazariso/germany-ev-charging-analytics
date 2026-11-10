# Batch 48 — Mobile chart readability corrections

Date: 2026-11-10

Project: `/Users/admin/dev/germany-ev-charging-analytics`

Sanitized release candidate: `/Users/admin/dev/germany-ev-charging-analytics-release-candidate-20261105`

## Scope and result

Batch 48 addresses two confirmed Report 01 — National Summary mobile
readability defects:

1. Power Band Distribution
2. Equipment Status

Result: `LOCAL_IMPLEMENTATION_VALIDATED; CANDIDATE_SYNC_VALIDATED; BROWSER_QA_UNVERIFIED`.

The implementation is limited to the two chart options in
`web/src/pages/NationalSummary.tsx`. No shared chart default, dataset,
aggregation, KPI formula, color, chart title, dependency, source workbook, or
original source data changed.

## Original defects and root cause

At narrow widths, both charts used a value x-axis with the shared full numeric
axis-label style and ECharts’ default value-axis tick density. The Power Band
chart also reserved a desktop-sized `left: 220` / `right: 84` grid, and the
Equipment Status chart reserved `left: 92` / `right: 120`. Those fixed margins
left too little plot width in the 320–390px layout after the chart card/body
padding. Full comma-formatted tick labels therefore crowded one another and
became unreadable.

This was not a data or aggregation defect. The charts use the existing
equipment/charging-point contracts, and the 20-record `In Wartung` category is
intentionally shown against the fixed 120,000 equipment-axis maximum with its
existing minimum readable bar height.

## Exact implementation

`web/src/pages/NationalSummary.tsx` now contains:

- `formatCompactAxis`, used only by the narrow-screen value axes, producing
  labels such as `20k`, `40k`, `60k` and compact million notation when needed;
- an ECharts `media` override for each affected chart at `maxWidth: 520`;
- `splitNumber: 4`, `hideOverlap: true`, a smaller axis font, and increased
  label margin for the mobile x-axes;
- smaller mobile grids (`left: 150/right: 56` for Power Band Distribution and
  `left: 72/right: 64` for Equipment Status);
- mobile category-label widths/line height that preserve readable power-band
  names; and
- slightly tighter bar-end label spacing without changing the existing exact
  `formatCount` formatter.

The existing `min: 0` baselines, Equipment Status `max: 120000`, exact tooltip
formatters, exact data-label formatters, selection click handler, colors, bar
data, and `barMinHeight: 6` remain unchanged. Desktop behavior remains the
base option because the responsive override applies only through 520px.

## Validation

### Deterministic development checks

From `web/`:

- `npm run check` — PASS: data preparation, Report 04, Report 05, Report 07,
  and TypeScript validation.
- `npm run build` — PASS: Vite `7.3.7`; the existing large JavaScript chunk
  warning remains non-blocking.
- `git diff --check` — PASS.

Prepared values remained unchanged, including 117,662 equipment records,
211,253 charging-point slots, 117,642 operating records, and 20 maintenance
records. `echarts@5.6.0` and all dependency versions remain unchanged.

### Candidate checks

The synchronized candidate passed:

- `npm run check`;
- `VITE_BASE_PATH=/germany-ev-charging-dashboard/ npm run build`;
- the production artifact allow-list and root-relative asset guard;
- static privacy scans for private paths, raw workbooks/DuckDB, operator
  identifiers, and identifying fields; and
- national reconciliation checks for equipment, point slots, power bands, and
  status values.

The candidate’s pre-existing untracked `web/dist/` and `web/node_modules/`
directories were left uncommitted; only approved tracked source/documentation
paths were synchronized.

### Requested viewport matrix

| Viewport | Result | Evidence |
|---|---|---|
| 320px | NOT VERIFIED | Browser host unavailable; responsive configuration covers `maxWidth: 520`. |
| 390px × 844 primary reference | NOT VERIFIED | Browser host unavailable; no screenshot claimed. |
| 430px | NOT VERIFIED | Browser host unavailable; responsive configuration covers `maxWidth: 520`. |
| Desktop width | NOT VERIFIED | Browser host unavailable; desktop option remains the unchanged base configuration. |

No before/after screenshots were available or added to the public release.
The requested browser/device checks, Console review, tooltip interaction, bar
visibility, and horizontal-overflow inspection remain publication QA items.

### Other reports

I inspected the other report chart options for value-axis/fixed-grid patterns.
Other horizontal bar charts use either already mobile-aware geometry, bounded
percentage/ratio ranges, or separate report-specific layouts. No additional
confirmed axis-overlap defect was identified from static inspection, and no
other report was changed. Browser validation of those surfaces is likewise not
claimed.

## Release candidate and privacy boundary

Only the approved frontend change and sanitized release-facing documentation
were synchronized into the independent candidate. No raw workbook, DuckDB/WAL,
private reference, screenshot, new public asset, dependency, or original Git
history was copied. The operator privacy suppression remains unchanged,
including the `Withheld individual operators` bucket and absence of row-level
identifiers.

No push, upload, workflow dispatch, deployment, or publication was performed.

## Remaining blockers

- Complete interactive browser QA at 320px, 390px × 844, 430px, and desktop
  widths, including tooltip/data-label checks, horizontal-overflow inspection,
  Console review, and route smoke.
- Complete or owner-confirm real-device QA before publication.
- Obtain the separate owner-authorized publication decision; this batch stops
  before push/deployment.
