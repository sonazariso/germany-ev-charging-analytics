# Web dashboard user guide

The dashboard has two hash-addressed pages:

- `#national` — the national charging-register snapshot and KBA stock history;
- `#geographic` — the 16-state infrastructure and registered-BEV comparison.

## National Summary

The KPI cards state the source dates and distinguish equipment from charging
points. The charging-power donut and horizontal bars use the four mutually
exclusive bands. Select a donut segment or legend button to highlight a band;
the tooltip supplies the exact count and share. The KBA history has 33 dated
observations, separate BEV/PHEV series, and fixed million-scale ticks. The
equipment-status view retains the small `In Wartung` category instead of
visually exaggerating it.

## Geographic View

The map shows all 16 federal states using the local attributed GeoJSON. Hover
or select a state to connect the map, ranking, table, and BEV-penetration
chart. The compact legend below the map describes the sequential point-count
scale; it is not a geographic boundary source.

The table is the exact-value alternative to the map. Its compact header states
that all 16 states are available and that the bounded region can be scrolled;
use the native table scroll to reach the lower rows. Use the sort control to
change row order, use the row buttons/keyboard focus to select a state, and
use the visible data bars as a quick comparison cue. Sorting does not change
the underlying totals.

Chart tooltips keep labels and values in separate columns and stay confined to
their chart region. The band legend and state table provide exact keyboard-
accessible alternatives when a canvas tooltip is not available.

## Keyboard and navigation

The header buttons navigate between the two hash pages. Native buttons and
select controls are keyboard reachable. State rows can be focused and
activated with Enter or Space. `:focus-visible` outlines are shown for
keyboard navigation; mouse-only focus does not add a permanent outline.

## Reading the caveats

Keep the BNetzA 2026-09-30 and KBA 2026-07-01 dates in view. The cross-source
comparison is descriptive and date-labelled, not an adequacy measure. For
definitions and unsupported interpretations, see the [KPI summary](kpi-summary.md)
and [limitations](limitations.md).
