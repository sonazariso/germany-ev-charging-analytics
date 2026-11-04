# Batch 24.1 final UI polish

Date: 2026-11-04
Result: `BATCH_24_1_PASS`

## Objective and scope

Batch 24.1 applied three narrowly scoped interaction fixes to the two existing
React dashboard routes, `#national` and `#geographic`:

1. make chart tooltip labels and values readable and keep tooltips inside their
   visible chart region;
2. remove mouse-only focus rectangles while preserving keyboard focus
   indicators; and
3. make the bounded 16-state table's native scrolling explicit.

No DuckDB object, raw/reference dataset, Batch 19 export, KPI formula,
geographic mapping, approved palette or dashboard information architecture was
changed.

## Implementation results

### Tooltip correction

- Added a shared CSS label/value treatment for the existing `.tooltip-row`
  markup: flex alignment, an explicit gap, right-aligned numeric values and
  tabular-number formatting.
- Added `confine: true` to all seven ECharts tooltip configurations: four on
  National Summary and three on Geographic View. This keeps the tooltip within
  the chart region and below the fixed navigation where possible.
- Existing `formatCount`, `formatPercent`, `formatExactDate` and source-date
  strings remain unchanged.
- Live browser QA displayed the geographic penetration value as a separated
  `BEV penetration 5.28%`; the previous concatenated appearance is corrected.

### Navigation focus correction

- Removed the global `outline: none` reset and the table-row `outline: none`
  rule.
- Focus now has a transparent baseline and a visible lime-yellow
  `:focus-visible` outline for keyboard navigation.
- Mouse navigation to `Geographic View` did not leave a persistent yellow
  rectangle; Tab focus on a state row produced the visible keyboard ring.
- Active navigation underline and `aria-current` behavior remain intact.

### State-table scrolling

- Added `16 states` and `Scroll to view all 16 states` above the table and
  connected the cue with `aria-describedby`.
- Preserved the compact `max-height: 352px; overflow: auto` native scroll
  region, sorting, data bars, row selection, clear-selection behavior and all
  16 rows.
- During QA, the browser's sticky-header rendering showed body values painting
  over the header at an inner-scroll position. The header now scrolls naturally
  with the table body so the scroller remains visually clean; the explicit cue
  remains outside the scroll region.

## Numerical and source-date checks

The deterministic data contract remained unchanged:

| Check | Result |
|---|---:|
| Equipment records | 117,662 |
| Charging-point slots | 211,253 |
| Fast charging points | 55,098 |
| National BEV / PHEV | 2,365,047 / 1,226,863 |
| Historical KBA observations | 33 |
| Federal states | 16 |
| Equipment status | 117,642 `In Betrieb`; 20 `In Wartung` |
| Source dates | BNetzA 30 September 2026; KBA 1 July 2026 |

## Validation commands

Run from `web/` with Node.js `v22.23.4`:

```text
npm run check   PASS
npm run build   PASS
```

`npm run check` regenerated the deterministic dashboard artifact and validated
16 states, 33 KBA observations and four mutually exclusive charging bands.
`npm run build` completed successfully. Vite emitted only the existing
non-blocking advisory that the minified ECharts chunk exceeds the default
500 kB warning threshold.

## Browser and visual QA

Live local Chrome interaction QA was performed at the current native 100%
display for both hash routes. It covered:

- mouse navigation between National Summary and Geographic View;
- mouse state selection and clear-selection;
- sort-direction change and reordered state rows;
- keyboard Tab focus with a visible `:focus-visible` ring;
- keyboard Space state selection;
- inner table scrolling to lower state rows;
- chart tooltip display and the separated label/value treatment; and
- fixed navigation during natural page scrolling.

Exact viewport captures used device scale factor 1, equivalent to browser zoom
100%:

- [National Summary — 1440×900](batch24_1_visual_qa/national_1440x900.png)
- [Geographic View — 1440×900](batch24_1_visual_qa/geographic_1440x900.png)
- [National Summary — 1920×1080](batch24_1_visual_qa/national_1920x1080.png)
- [Geographic View — 1920×1080](batch24_1_visual_qa/geographic_1920x1080.png)

Findings:

- Both routes load and retain their active navigation indicator.
- No page-level horizontal overflow, clipped map legend or card overlap was
  observed.
- National Summary uses natural vertical scrolling at 1440×900 and fits the
  complete compact composition through the methodology/footer at 1920×1080.
- Geographic View remains intentionally scrollable because the 16-state audit
  table continues below the first viewport; the cue and native scroller make
  that scope explicit.
- All 16 states remain exposed in the accessibility tree and reachable by
  table scrolling; sorting changes order without changing values.
- No unexpected layout shift was observed after route navigation, selection,
  clearing or sorting.

## Documentation and Git hygiene

Updated:

- `docs/web-dashboard-design.md`
- `docs/web-user-guide.md`
- `docs/reproducibility.md`
- `PROJECT_STATUS.md`
- `CHANGELOG.md`
- `reports/batch24_1_final_ui_polish.md`
- `reports/batch24_1_visual_qa/`

Updated outside Git:

- `/Users/admin/dev/germany-ev-charging-analytics-private/Germany_EV_Charging_KPI_Catalog_FA.md`

No remote was configured, and no push, upload, deployment or publication was
performed. No unrelated worktree changes were present at the start of the
batch.

## Remaining issues

- The production build retains the existing non-blocking ECharts chunk-size
  advisory. It does not affect correctness or the requested UI fixes.
- Publication remains outside scope and is still blocked by the project’s
  previously documented licensing/attribution approvals and historical-path
  cleanup gate.
