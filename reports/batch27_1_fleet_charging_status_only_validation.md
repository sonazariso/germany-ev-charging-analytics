# Batch 27.1 — Report 04 Status-Only Redesign Validation

**Status: `PASS`**

## Objective and scope

Batch 27.1 supersedes the active Batch 27 Report 04 simulator design. The
`#fleet-charging` route now describes observed regional distribution only. It
does not expose expansion scenarios, target inputs, proposed-addition
calculations, or infrastructure recommendations.

The redesign preserves the three national KPI cards, the 16-state comparison,
linked state highlighting, keyboard interactions, green palette, compact
layout, source-date badges, and no-map boundary.

## Active implementation

- `web/src/pages/FleetChargingView.tsx` derives BEV share, charging-point
  share, and `BEV share − charging-point share` in percentage points from the
  validated state arrays.
- The main chart defaults to a zero-baseline diverging percentage-point bar
  chart and toggles to the `CONTEXT_ONLY` BEVs-per-point ratio.
- The sortable table retains the previous state counts, ratio, fast-point share,
  and BEV penetration columns and adds BEV share, charging-point share, and the
  signed percentage-point difference.
- The visible methodology is one concise limitation plus a collapsible
  **Methodology & Data Limitations** section.
- `web/src/components/EChart.tsx` keeps chart instances stable while changing
  options, so the share-gap and ratio views both render after toggling.
- `web/scripts/prepare-data.mjs` and `web/scripts/test-report04.mjs` validate
  the active 16-state status-only calculation contract.

## Data validation

The implementation uses the actual validated dashboard export and does not
hardcode dashboard values. The required reconciliation is:

| Contract | Result |
|---|---:|
| State rows | 16 |
| BEV stock | 2,362,218 |
| Charging points | 211,253 |
| BEV shares | 100% within floating-point tolerance |
| Charging-point shares | 100% within floating-point tolerance |
| Percentage-point differences | Approximately 0 |
| Nordrhein-Westfalen difference | +2.66376825 pp |
| Berlin difference | −1.31392344 pp |
| KBA reference date | 2026-07-01 |
| BNetzA reference date | 2026-09-30 |

No `Deutschland` or `Sonstige` row is added to the 16-state comparison.

## Validation commands

Run from `web/`:

| Command | Result |
|---|---|
| `npm run prepare:data` | PASS |
| `npm run test:report04` | PASS |
| `npm run check` | PASS |
| `npm run build` | PASS; existing non-blocking chunk-size warning |
| `git diff --check` | PASS |

## Browser visual QA

Production preview QA was completed in native Chrome at 100% zoom against
`http://127.0.0.1:4173/#fleet-charging`. The following were confirmed:

- status-only title, three KPI cards, both source-date badges, and no
  simulator controls or scenario copy;
- the default diverging chart, the rendered BEVs-per-point toggle, signed
  labels, and chart/table
  state highlighting;
- all 16 table rows, new share/difference columns, sorting, clear selection,
  and Space/Enter row activation;
- the concise limitation and expanded/collapsed methodology section; and
- no horizontal page overflow at the reviewed desktop viewport; the wide
  table remains contained in its internal scroller.

Screenshots were captured during the review for the default share-gap view, the
ratio toggle, linked Nordrhein-Westfalen selection, and the expanded
methodology section. The captures are included in the task handoff transcript.

## Documentation and history boundary

The active design contract is [`docs/report04_fleet_charging_design.md`](../docs/report04_fleet_charging_design.md).
The former Batch 27 simulator report and decision remain in the repository as
historical evidence and are marked superseded; they are not active runtime
requirements.

## Remaining issues

No Batch 27.1 implementation issue remains. Publication is still governed by
the separate Batch 28 gates: owner approval for workflow/history/licensing and
Pages settings, plus the existing ECharts and Vite advisory review. No remote,
upload, deployment, database, raw-data, or dependency action was taken.
