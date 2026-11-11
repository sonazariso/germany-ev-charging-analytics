# Web dashboard design

## Product intent

The Batch 27.1 dashboard is a compact four-page analytical surface for the
validated local evidence. It answers two questions in sequence:

1. What is the national charging-register picture and how does registered EV
   stock trend over time?
2. How does the current infrastructure and BEV picture differ across the 16
   federal states?
3. How do charging-point totals and declared-power composition differ across
   historical BBSR urban/rural categories?
4. How are registered BEV stock and published charging-point slots distributed
   across the 16 states, and how does each state’s share compare compositionally?

The design keeps exact values, dates, source grain and caveats close to the
visuals. It is deliberately descriptive and does not imply infrastructure
adequacy or utilization. Batches 25–27.1 changed the web presentation and export
path only; the data preparation contract and KPI formulas remain those
validated in Batches 19–24. No browser query reaches DuckDB, and no Tableau
artifact is required by the current product.

## Visual system

The interface uses the approved Batch 24 palette exactly:

- Primary interface: forest `#41653E`, sage `#85AC75`, light sage `#A8C99D`
  and warm cream `#F1EDC6`.
- Chart and accent: deep forest `#183A0B`, medium forest `#37601F`, olive
  green `#98B638` and lime yellow `#E2E049`.
- Neutral support: a very light sage canvas, white panels, muted green-gray
  copy and pale green grid/border lines.

Color roles are stable across all four pages. Deep forest and medium forest carry
headline text, selected states and the strongest series; sage and light sage
carry infrastructure context; olive distinguishes fast/penetration measures;
lime yellow is reserved for ultra-fast power and the small maintenance status.
All four charging-power categories remain visually distinct in the default
state.

Typography is system sans-serif with a strong numeric hierarchy, compact
uppercase eyebrow labels and readable body copy. Cards use white surfaces,
subtle green borders, restrained shadows and compact 11 px corners.

The project identity layer is deliberately separate from analytical content.
The square owner-supplied exact-recolor icon is used in the fixed header and
favicon from `web/public/branding/`. The active shell has no photographic
hero/banner; report titles, source dates, KPI labels and methodology notes are
the first content below the navigation.

## Responsive composition

- The navigation is a compact fixed header (54 px desktop, 58 px narrow
  layout) with active-page indication. Content reserves the header height, so
  the bar remains visible during natural vertical scrolling.
- The wide content frame is capped at 1,480 px. At wide desktop widths the
  national page uses five KPI columns, a compact donut/history row and a
  two-column lower chart row. The geographic page uses a map/ranking row and a
  dense table/penetration row.
- At narrower widths the KPI/highlight cards collapse to three, two and then
  one columns; analytical grids collapse to one column before content becomes
  cramped. Vertical scrolling is allowed; page-level horizontal overflow is
  suppressed.
- The comparison table is dense and bounded with its own native scroll region.
  A compact `16 states · Scroll to view all 16 states` cue makes the full
  scope explicit; all 16 accessible rows, visible data bars and compact sort
  controls remain available without making the whole page excessively tall.
  The table header scrolls naturally with the bounded region so no browser-
  specific sticky-header paint artifact can obscure values.

### Batch 48 mobile chart readability

The National Summary lower horizontal charts retain the desktop composition and
use chart-local ECharts media overrides at widths up to 520px. Power Band
Distribution and Equipment Status use compact numerical `k` ticks, reduced
value-axis density, overlap suppression, tighter grid margins, and mobile-safe
label spacing. Category names remain wrapped/readable, exact tooltip and bar
labels remain unchanged, and both axes retain a meaningful zero baseline. The
small `In Wartung` category remains a 20-record value with its existing minimum
readable bar height; it is not scaled to suggest parity with 117,642 operating
records.

### Batch 49 Report 05 mobile axis readability

The Report 05 `BEV Penetration Change` horizontal bar chart keeps its desktop
composition and exact `pp` tooltip/bar labels. At widths up to 520px, a
chart-local ECharts override reduces the X-axis tick density, suppresses
overlap, tightens the grid, and retains a meaningful zero/negative-aware axis.
The 16 state bars, colors, title, controls, and desktop layout remain
unchanged. Browser and Console validation for the requested viewports remains
open because the browser host was unavailable.

### Batch 50 Report 05 mobile axis corrections

The Report 05 `State Growth Ranking` and `BEV Penetration Change` horizontal
bar charts keep their desktop options unchanged. Their chart-local responsive
media options now round mobile axis bounds to explicit readable intervals from
the current metric range, use compact count or percentage-point labels, and
retain `hideOverlap` only as a secondary safeguard. The normal mobile band
shows three segments/four sparse numeric positions; the chart-width band
through 360px shows two segments/three positions and a narrower but still
readable state-label column. Zero and
valid negative values remain represented, while exact tooltips and bar-end
values remain available. Browser and Console validation remains open.

### Batch 51 Report 05 form accessibility

Report 05’s existing State, Comparison window, and Metric native selects now
have stable unique identifiers and form names. Their visible labels continue
to wrap the controls, so keyboard and pointer behavior, selected values,
reset, spacing, and visual styling are unchanged. This is an accessibility
metadata correction only; no chart, data, KPI, layout, or CSS change was made.
Browser/Console validation at 320×844 and 390×844 remains `NOT VERIFIED`.

### Batch 25.1 compact layout standard

- The shared shell reserves the 54 px desktop navigation bar and uses compact
  main padding (`14px` top, `18px` bottom); the page title/source-date block
  follows immediately, with no image hero or oversized replacement.
- At 100% desktop scale, the national KPI row begins at approximately 150 px
  from the viewport top, the geographic highlight row at 150 px, and the
  urban/rural KPI row at 202 px because its source selector remains visible.
  The first chart begins at approximately 278 px, 262 px and 330 px on those
  routes respectively at 1440 px width.
- The measured before/after document and content footprints, exact viewport
  captures and interaction QA are recorded in
  [`reports/batch25_1_visual_qa.md`](../reports/batch25_1_visual_qa.md).
  Layout height is allowed to grow naturally; no fixed-height container hides
  analytical content or disables the table's native scroll/keyboard behavior.

## Page 1 — National Summary

The page opens with the BNetzA and KBA snapshot pills, then five compact KPI
cards:

- registered charging equipment;
- charging-point slots;
- fast charging points;
- registered BEV stock, with PHEV stock as a compact supplement; and
- declared equipment nominal power.

The next row combines an interactive four-band charging-power donut with the
33-observation BEV/PHEV KBA history. The donut uses the mutually exclusive
normal, fast, high-power and ultra-fast definitions and keeps all four segments
visible by default. Its keyboard-accessible legend uses the exact chart
palette, and selection dims non-selected segments without hiding them. The
history uses a zero baseline with meaningful `0`, `0.5M`, `1.0M`, `1.5M`,
`2.0M` and `2.5M` ticks; BEV is deep forest and PHEV is olive.

The lower row contains the horizontal power-band comparison and the current
equipment-status breakdown. Both charts use zero-based axes and explicit
numeric labels. At narrow widths, the numeric axis switches to compact `k`
notation and fewer ticks so labels remain legible. The status chart preserves
the exact `In Wartung` label and the visible value `20`; the small category is
given a minimum readable bar height and a separate callout, without implying
uptime or exaggerating its scale.

## Page 2 — Geographic View

The page starts with four evidence-led highlights: the 16-state scope, NRW
charging-point scale, Hamburg BEV penetration and Sachsen-Anhalt fast-share
intensity. A selection banner keeps the active state visible and offers a
clear-selection action.

The main analysis row contains:

- a local green Germany choropleth with all 16 Bundesländer;
- a compact horizontal legend below the map geometry, labelled with the
  observed minimum and maximum; and
- a green top-10 charging-point ranking with visible values and clickable
  state context.

The state comparison table is the detailed audit surface. It includes all 16
states, charging points, BEV stock, BEV penetration, fast share and visible
data bars for the primary measures. A sort control changes the table order
without changing the underlying source grain. The final chart compares BEV
penetration by state using the same state key as the map, ranking and table.

## Interaction rules

- Header navigation switches between `#national`, `#geographic`,
  `#urban-rural` and `#fleet-charging` without a server-side route and keeps an
  active underline plus `aria-current`.
- Donut segments and the external power-band legend highlight a selected band;
  a clear action restores the all-visible default.
- Map states, ranking rows, table rows and BEV-penetration bars select a state.
- Selected state rows are keyboard-focusable; Enter/Space activates them.
- Mouse clicks do not leave a persistent focus outline. Keyboard focus uses a
  visible lime-yellow `:focus-visible` treatment.
- Chart tooltip rows use a separated label/value layout, preserve the existing
  number/date formatting, and are confined to the chart region so they remain
  inside the visible viewport and below the fixed navigation where possible.
- The external band legend and exact-value state table remain the keyboard-
  accessible alternatives to canvas-only chart hover tooltips.

## Methodology and accessibility

The visible notes explain maximum-per-point power parsing, registered-stock
meaning, 16-state scope, cross-snapshot timing and the limitation that the
BNetzA register is a published register rather than a utilization feed. The
table remains available as an exact-value alternative to the map and charts.
Buttons, links, selects and selectable rows use native controls or keyboard
handlers. Local assets are used for the map; no external map API is required.

## Page 3 — Urban vs. Rural Charging Infrastructure

Batch 25 adds a third page without changing the information architecture or
visual treatment of the existing Executive Overview pages. The page begins
with the BBSR `2025-12-31` and BNetzA `2026-09-30` source-date pills, then four
equal KPI cards for historical target units, source components, charging
points and the four-category fast-share range.

The main analysis row contains two linked views:

- an absolute, zero-baseline horizontal comparison of charging points by the
  four exclusive historical BBSR types; and
- a 100% stacked horizontal technology mix for normal, fast below 150 kW, high
  power from 150 to below 350 kW, and ultra-fast at least 350 kW.

The exact comparison table repeats the source counts and derived bands. Three
short findings are placed below the table so the narrative remains descriptive
and tied to the visible values. The page uses the existing approved palette;
the power-band colors are shared with the National Summary and the stacked
legend is always visible.

Category selection is intentionally a linked highlight, not a filter: clicking
the bar, stacked segment, legend/category button or table row highlights the
same category in both charts and the table. Clear selection restores the
default. Native buttons, `aria-pressed`, Enter/Space row activation and
visible `:focus-visible` styling provide keyboard access. Tooltips show exact
counts, shares and units and are confined to their chart bounds.

The page states that the BBSR categories are historical 2025 target geography
derived from the charging-only BNetzA register; Hanau/Main-Kinzig is
consolidated to the historical target, Kassel uses the corrected city
classification, and Trier/Trier-Saarburg remain separate. It explicitly says
that no KBA ratio, demand, adequacy, accessibility, utilization, availability
or causal conclusion is supported.

## Page 4 — EV Fleet & Charging Regional Distribution

Batch 27.1 keeps the single `#fleet-charging` page focused on the currently
observed regional distribution. It shows three derived 16-state KPIs (BEV
stock, charging points and the `CONTEXT_ONLY` BEVs-per-point ratio), a compact
zero-baseline diverging bar chart of BEV share minus charging-point share in
percentage points, and a native toggle to the ratio view. `Deutschland` and
`Sonstige` remain outside the state comparison.

The exact-value table keeps all 16 states, sorts every displayed column, adds
BEV share, charging-point share, and percentage-point difference, links row
selection to chart highlighting, provides a clear-selection control, and
supports Enter/Space keyboard activation. The page retains the approved green
palette, source-date badges, compact layout and no-map boundary.

One concise limitation is visible. The remaining source-date, stock-versus-
demand, public-register coverage, private/workplace charging, point-slot
grain, and unmodeled utilization/availability/energy/grid limitations are in a
collapsible Methodology & Data Limitations section. The prior Batch 27
expansion simulator is superseded and retained only in historical validation
and decision records.
