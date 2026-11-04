# Report 04 — Fleet & Charging Regional Distribution

**Status: IMPLEMENTED IN THE LOCAL WEB DASHBOARD — Batch 27.1**

Report 04 is the status-only `#fleet-charging` route. It describes the
currently observed distribution of registered BEVs and published charging-point
slots across the 16 named German federal states. It does not provide expansion
scenarios, target inputs, proposed-addition calculations, infrastructure
recommendations, or a map.

## Active contract

The page reuses the validated `stateComparison` and `stateCharging` arrays in
`web/public/data/dashboard.json`. It derives all displayed state shares and
totals in the browser; dashboard values are not hardcoded. The scope excludes
the published-national `Deutschland` row and its residual `Sonstige` BEVs.

The source dates remain visible on the page:

- **KBA FZ 27:** registered BEV passenger-car stock dated `2026-07-01`.
- **BNetzA Ladesäulenregister:** published charging-point slots dated
  `2026-09-30`.

The 16-state reconciliation is exactly 2,362,218 BEVs and 211,253 charging
points. The cross-source interval is 91 days, so the page is descriptive and
not contemporaneous.

## Measures

For each state, using the 16-state totals as denominators:

```text
BEV share (%) = 100 × state BEV stock / 2,362,218
Point share (%) = 100 × state charging-point slots / 211,253
Difference (pp) = BEV share − Point share
BEVs per point = state BEV stock / state charging-point slots
```

The three national cards remain BEV stock, charging points, and the weighted
16-state BEVs-per-point ratio. The main chart defaults to a zero-baseline
diverging bar chart of the percentage-point difference. A native metric toggle
offers the dated `CONTEXT_ONLY` BEVs-per-point view. The sortable table keeps
the existing counts, ratio, fast-point share, and BEV penetration and adds BEV
share, charging-point share, and the percentage-point difference.

Positive or negative differences describe the composition of the two observed
state distributions. They do not prove a shortage, surplus, adequacy,
investment need, demand, utilization, accessibility, reliability, energy
delivery, grid capacity, or causality.

State rows remain linked to chart highlighting. Rows are focusable and can be
activated with Enter or Space; native sort buttons expose `aria-sort`, and the
clear-selection control remains available.

## Methodology and data limitations

The visible page shows one concise limitation and a collapsible
**Methodology & Data Limitations** section. The section records the 91-day
source-date gap, registered stock versus demand, incomplete public-register
coverage, private/workplace charging, the distinction between point slots and
equipment/connectors, and the absence of utilization, availability, energy,
grid, adequacy, shortage, surplus, investment, and causal measures.

## Superseded Batch 27 simulator design (historical)

Batch 27 previously implemented a user-selected hypothetical expansion
simulator with a scope selector, target input, `CEIL`/`MAX(0, ...)` arithmetic,
scenario chart, and scenario table. That design and its validation evidence
remain in the historical [Batch 27 validation report](../reports/batch27_fleet_charging_dashboard_validation.md)
and [decision log](decisions.md) for traceability. Batch 27.1 supersedes that
active design: the simulator, target inputs, scenario charts, proposed-addition
calculations, and scenario-only page copy have been removed from the runtime.

No database object, raw source workbook, validated export, dependency, map,
remote, upload, deployment, or other report route changes for this redesign.
