# Batch 49 — Report 05 mobile axis readability

Date: 2026-11-10

Project: `/Users/admin/dev/germany-ev-charging-analytics`

Sanitized release candidate: `/Users/admin/dev/germany-ev-charging-analytics-release-candidate-20261105`

## Scope and result

Batch 49 addresses the confirmed mobile readability defect in Report 05 —
Regional EV Adoption Dynamics:

- affected chart: `BEV Penetration Change`;
- approved scope: presentation-only responsive correction; and
- excluded scope: source data, prepared values, KPI formulas, denominators,
  source dates, dependencies, Reports 06/08, and unrelated dashboard surfaces.

Result: `LOCAL_IMPLEMENTATION_VALIDATED; CANDIDATE_SYNC_VALIDATED; BROWSER_QA_UNVERIFIED`.

## Observed defect and root cause

At the 390 × 844 responsive viewport, the horizontal penetration chart kept a
desktop-oriented `left: 154px` / `right: 92px` ECharts grid. After the mobile
card and body padding, only a narrow value-axis plot remained. The default
value-axis tick selection then placed several one-decimal labels such as
`0.0 pp`, `0.1 pp`, and `0.2 pp` into that small plot, producing overlap and
possible edge clipping. This was a chart-layout issue, not a data or
calculation issue.

## Exact correction

`web/src/pages/EvAdoptionView.tsx` now:

- keeps the existing desktop penetration option as the base;
- adds a chart-local ECharts `media` override at `maxWidth: 520`;
- uses a tighter mobile grid (`left: 150`, `right: 56`, `top: 12`,
  `bottom: 28`), fewer approximate value-axis ticks (`splitNumber: 2`),
  `hideOverlap: true`, a compact axis font/margin, and the existing `pp`
  formatter;
- keeps the 16-state category data and exact two-decimal tooltip/bar-end
  formatters; and
- extends the existing presentation bounds helper so zero remains visible for
  nonnegative values and padded negative values remain visible if supported by
  the data. Current Report 05 penetration changes are all nonnegative, so the
  desktop bounds are unchanged.

No shared ECharts defaults or `web/src/components/EChart.tsx` code changed.

## Files modified

Development repository:

- `web/src/pages/EvAdoptionView.tsx`
- `reports/batch49_ev_adoption_mobile_axis.md`
- `PROJECT_STATUS.md`
- `CHANGELOG.md`
- `docs/web-dashboard-architecture.md`
- `docs/web-dashboard-design.md`
- `docs/regional-adoption-methodology.md`
- `docs/web-user-guide.md`

The private Persian project reference was updated outside Git at
`/Users/admin/dev/germany-ev-charging-analytics-private/Germany_EV_Charging_KPI_Catalog_FA.md`.

Sanitized candidate synchronization is limited to its matching
`web/src/pages/EvAdoptionView.tsx` frontend change and release-facing
`README.md`, `SNAPSHOT_STATUS.md`, and `web/README.md` status text. No internal
report, private reference, raw source, generated screenshot, or new asset was
copied into the candidate.

## Validation

### Development repository

From `web/`:

- `npm run check` — PASS: deterministic preparation, Report 04, Report 05,
  Report 07, and TypeScript validation.
- `npm run build` — PASS; the existing Vite large-JavaScript-chunk warning is
  non-blocking.
- `git diff --check` — PASS.

The Report 05 contract remained 48 rows (16 states × three dates), with the
existing formulas, contribution reconciliation, and Germany/16-state totals.

### Requested viewport matrix

| Viewport | Result | Evidence |
|---|---|---|
| 320 × 844 | NOT VERIFIED | Browser access host unavailable; no screenshot claimed. |
| 390 × 844 | NOT VERIFIED | Browser access host unavailable; no screenshot claimed. |
| 430 × 844 | NOT VERIFIED | Browser access host unavailable; no screenshot claimed. |
| Desktop width | NOT VERIFIED | Browser access host unavailable; unchanged base option reviewed statically. |

Browser interaction checks for state selection, comparison-window controls,
reset, exact tooltips/data labels, all 16 visible bars, horizontal overflow,
and Console output are `NOT VERIFIED`. Real-device QA is also not claimed.

### Other Report 05 charts

The quarterly development chart, three-window growth comparison, ranking chart,
sortable 16-state table, and controls were inspected statically. The first two
charts use only three category labels on their X axes, and the table/controls
are outside the confirmed defect. The ranking chart shares a fixed-grid/value-
axis pattern and is a potential sibling mobile readability risk, but no visual
confirmation was possible in this pass. It remains separately reported and
unchanged because the approved implementation scope is the confirmed
penetration chart only.

## Data, dependency, privacy, and release reconciliation

The existing contracts remain unchanged:

- equipment: 117,662;
- charging points: 211,253;
- fast charging points: 55,098;
- Report 05: 48 state/date rows; and
- Report 07: 7,139 privacy-safe rows.

KPI definitions, source-date distinctions, operator privacy suppression,
public-export restrictions, and ECharts `5.6.0` remain unchanged. The
sanitized candidate passed its deterministic checks, Pages-base build, artifact
allow-list, static privacy scan, national/data reconciliation, and local HTTP
smoke. The candidate keeps untracked generated `web/dist/` and
`web/node_modules/` out of Git.

## Browser, console, risks, and publication decision

The computer-use browser host was unavailable, so the requested visual,
interaction, Console, and real-device checks are unverified. The potential
ranking-chart sibling risk should be reviewed in the same future browser pass;
no additional code change is approved by this batch. The accepted ECharts
`5.6.0` maintenance boundary remains through 2026-12-04.

Recommendation: `NO-GO FOR PUBLICATION` until interactive browser/Console QA
and owner-controlled release approval are complete. This batch stops before
push, upload, workflow dispatch, deployment, or publication.
