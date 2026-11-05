# Batch 35 — Report 03 mobile responsiveness QA

**Date:** 2026-11-05
**Result:** `BATCH35_MOBILE_RESPONSIVE_PASS`
**Browser status:** `BATCH35_BROWSER_RESPONSIVE_PASS`
**Real-device status:** `PASSED — owner-confirmed iPhone QA`

## Objective and scope

Fix only the mobile layout defects reported for Report 03, **Urban vs. Rural
Charging Infrastructure**. Preserve the desktop layout, data, KPI values,
category definitions, chart semantics, selection behavior, dependencies and
build/deployment configuration. Reports 01, 02 and 04 were not redesigned.

## Owner-confirmed real-device QA — 2026-11-05

The owner completed real-device testing of all four dashboard reports on an
iPhone and explicitly approved all five Batch 35 mobile QA checklist items.
The owner confirmed:

- all four dashboard reports opened successfully;
- the Absolute Charging Points chart was readable;
- the Charging Technology Mix legend and percentages did not overlap;
- the BBSR comparison table scrolled horizontally and all columns were
  accessible;
- there was no unintended page-level horizontal scrolling; and
- touch interactions and filters worked correctly.

This physical-device status is based on the owner's confirmation. No
additional device tests or screenshots are claimed.

## Root causes

The two ECharts options in `web/src/pages/UrbanRuralView.tsx` used desktop
plot margins at every width:

- The absolute chart reserved `286px` for full y-axis labels and `100px` on
  the right for bar values. At a 390–400px chart width, the remaining plot
  area was only a narrow strip, so the numeric x-axis ticks overlapped.
- The technology-mix chart used the same `286px` left margin and started its
  full-text legend at `left: 286`. The legend was clipped, and the narrow
  stacked bars left too little room for percentage labels.
- The BBSR table intentionally kept a wide minimum width inside an
  `overflow: auto` wrapper. Its right-hand columns were therefore outside the
  initial mobile viewport, but not missing. The wrapper had no explicit
  mobile instruction to swipe horizontally.

## Implemented changes

The implementation uses a Report 03-only `max-width: 520px` branch:

- The charts use compact mobile plot margins and display `Type 1`–`Type 4`
  on the y-axis. The underlying category names remain unchanged, and the
  selector, tooltip formatters and comparison table retain the full BBSR
  names.
- The mobile technology-mix legend keeps the same four full series names and
  semantics but formats their visible canvas labels as `Normal`, `Fast`, `High
  power` and `Ultra-fast`. The chart note and tooltips retain the full power
  definitions. Axis and inside-label overlap protection is enabled only on
  mobile.
- The BBSR table keeps its wide, complete column set and existing row
  interaction. The mobile hint now says “Swipe horizontally to view all
  columns”, and the Report 03 wrapper has touch/overscroll rules for the
  horizontal scroll gesture.
- The desktop option branch retains the previous grid margins, full axis
  category labels, full legend text and existing label thresholds.

No source CSV, JSON, KPI calculation, category definition, dependency,
configuration or shared chart component changed.

## Validation commands

| Command/check | Result |
|---|---|
| `npm run check` from `web/` | PASS — data preparation, Report 04 assertions and TypeScript validation |
| `VITE_BASE_PATH=/germany-ev-charging-analytics/ npm run build` from `web/` | PASS — 13-file Pages-base artifact; existing large-JavaScript-chunk advisory only |
| `git diff --check` | PASS |
| HTTP base/asset smoke on port 4181 | PASS — base HTML, JS, CSS, dashboard JSON, GeoJSON, attribution, favicon and all six branding PNGs returned HTTP 200 |
| `web/public/data/dashboard.json` diff after checks | Unchanged |

The existing path-aware preview remained on `0.0.0.0:4181` (PID 3812). No
process on another port was terminated.

## Browser rendering QA

Chrome loaded the fresh artifact at:

`http://127.0.0.1:4181/germany-ev-charging-analytics/`

The correct repository base path was used. DevTools reported zero Console
messages after the fresh load.

### Mobile emulation

At 400px × 625px and a final 390px × 625px responsive viewport:

- Absolute Charging Points showed `Type 1`–`Type 4`, readable bars and values,
  and separate `0`, `30,000`, `60,000`, and `90,000` ticks.
- Charging Technology Mix showed a readable four-item legend, four full-width
  stacked bars, readable 0–100% ticks, and no overlapping visible percentage
  labels. The full power-band definitions remained visible in the chart note.
- The selector and table retained full BBSR category names.
- The table displayed its mobile swipe instruction. DevTools measured the
  table wrapper at `clientWidth: 356`, `scrollWidth: 831`; setting the
  scroll position to `scrollLeft: 475` exposed the right-hand columns and
  their values (`Charging points`, `Fast-point share`, `≥150 kW share`, and
  `≥350 kW share`). This confirms the columns are accessible through the
  scroll container.

The browser emulation and physical-device sign-off are separate evidence
layers. The physical-device status above is based on the owner's confirmation;
no screenshot or independent physical-device measurement was supplied.

### Desktop

At the full desktop viewport, Report 03 retained its two-column chart grid,
full category names, full power-band legend, bar values, table columns and
existing visual design. No desktop-only option values were changed.

### Route smoke

All four active routes rendered from the same fresh artifact:

| Route | Rendered content |
|---|---|
| `#national` | National Summary, KPI cards, charging mix, stock history, power-band and equipment-status charts |
| `#geographic` | Geographic View, Germany state map, ranking, table and BEV penetration chart |
| `#urban-rural` | Urban vs. Rural Charging Infrastructure, four BBSR categories, both charts and comparison table |
| `#fleet-charging` | EV Fleet & Charging Regional Distribution, share-difference chart and regional table |

## Working local QA URLs

The current preview listener is bound to `0.0.0.0:4181`:

- Mac loopback: `http://localhost:4181/germany-ev-charging-analytics/#urban-rural`
- Owner phone on the same Wi-Fi: `http://192.168.178.67:4181/germany-ev-charging-analytics/#urban-rural`

The LAN URL was provided for owner-operated phone verification. The Mac did
not claim independent proof of its own LAN-IP hairpin path, and no public
deployment or sharing URL was created.

## Changed files and purpose

| File | Purpose |
|---|---|
| `web/src/pages/UrbanRuralView.tsx` | Report 03-only responsive chart options, mobile labels/legend, and table scroll cue |
| `web/src/styles.css` | Report 03 mobile scroll affordance and touch/overscroll behavior |
| `reports/batch35_mobile_responsive_qa.md` | This implementation and browser QA record |
| `PROJECT_STATUS.md` | Current Batch 35 result and real-device QA gate |
| `CHANGELOG.md` | Batch 35 milestone and validation summary |

The private Persian KPI reference was updated outside Git only to record the
owner-confirmed QA status. No KPI definition, denominator, grain, data value or
analytical decision changed. No remote was added; nothing was pushed, uploaded,
dispatched or deployed.
