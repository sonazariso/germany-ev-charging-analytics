# Report 04 — Fleet and Charging Infrastructure Alignment

**Status: IMPLEMENTED IN THE LOCAL WEB DASHBOARD — Batch 27**

This document records the approved Report 04 contract and its Batch 27
implementation as one interactive page at `#fleet-charging`. It reuses the
validated dashboard JSON contract; it does not add a DuckDB view, raw-data
join, API, or new export. The page contains the two sections defined below and
does not add a map, hero image, or oversized banner.

Batch 27 intentionally narrows the earlier design concept: the regional
section uses the ranking chart and exact-value table, and the simulator offers
the validated 16-state scope only. The `BEVs per charging point` ratio remains
`CONTEXT_ONLY`, and the simulator has no default or official sufficiency
threshold.

## Purpose and boundary

Report 04 puts registered battery-electric vehicle stock and the
published public-charging register into one explicitly date-labelled planning
surface. The comparison is descriptive and scenario-oriented. It must not be
presented as a measure of charger sufficiency, utilization, demand, queueing,
accessibility, or investment need.

The current evidence uses different source dates and grains:

- **KBA FZ 27, 2026-07-01:** registered BEV stock, including the 400-code
  district-registration-region scope and the 16 federal-state scope.
- **BNetzA Ladesäulenregister, 2026-09-30:** published public charging points
  and the point-level power-band preparation used by the current dashboard.
- **BBSR Raumgliederungen, geographic stand 2025-12-31:** historical target
  geography used by the current charging-only urban/rural view; it is not a
  KBA compatibility bridge.

The cross-source interval is 91 days. Any ratio combining the KBA July
snapshot with the BNetzA September snapshot must retain both dates in the
label and metadata.

## 04A — Regional Alignment

### Decision question

How do registered BEV stock and the published charging register vary across
the 16 federal states, with a transparent context measure for the different
source dates?

### Proposed scope and measures

The default scope is exactly the 16 German federal states. The proposed
measure set is:

1. registered BEV stock from KBA FZ 27 dated 2026-07-01;
2. BNetzA charging-point slots from the 2026-09-30 register;
3. BEVs per published charging point, calculated as `BEV stock / charging
   points` and labelled **`CONTEXT_ONLY`** on every view; and
4. optional descriptive point-power shares from the existing mutually
   exclusive bands, retaining the BNetzA date.

The implemented state-level comparison provides two coordinated surfaces:

- a horizontal ranking view for the `CONTEXT_ONLY` ratio across all 16 states;
  and
- an exact-value comparison table with sortable columns, linked state
  highlighting, keyboard interaction, both source dates, denominators, point
  counts, BEV counts, and the context-only status.

No geographic map is used in Report 04. The existing `#geographic` report
retains the project-wide state map.

The ratio must not receive an “adequate/insufficient”, target, shortage, or
performance interpretation. A national row may be shown only when its scope
is explicit: the 16-state total is distinct from the KBA published-national
`Deutschland` total that includes `Sonstige`.

### Required validation

Before implementation, the 16 state rows must reconcile to the existing
validated totals: 2,362,218 district-scope BEVs in the 400-region model and
211,253 BNetzA charging points. State totals, labels, dates, and the existing
power-band definitions must be reused rather than recomputed from raw browser
inputs.

## 04B — Infrastructure Expansion Simulator

### Decision question

Given a user-selected hypothetical BEV-per-point target, how many additional
published charging points would be required by a simple arithmetic scenario?

This is a planning calculator, not a forecast or a claim about real
infrastructure need.

### Proposed controls and calculation

The user can select one scope:

- all 16 named federal states; or
- one of the 16 federal states.

The implementation does not expose a KBA registration-region selector and does
not use a BBSR geography join.

The user would enter a hypothetical positive target in **BEVs per charging
point**. There is deliberately **no default established sufficiency
threshold**. The input must be visibly described as user-selected and
hypothetical.

For a selected scope, the scenario arithmetic would be:

```text
scenario target points = ceil(BEV stock / user-selected target ratio)
additional scenario points = max(0, scenario target points - existing points)
```

The output would show the existing BEV stock, existing published points,
current `CONTEXT_ONLY` ratio, user-selected target, scenario target points,
and additional scenario points. Every output would carry a “scenario only —
not actual infrastructure need” label. It must not imply that the BNetzA
register is complete, that all points are equally accessible, or that a ratio
target is policy-approved.

### Geographic and mapping guardrails

The simulator must preserve the established grain rules:

- aggregate charging records to the KBA registration region before any KBA
  stock join;
- preserve the combined Trier / Trier-Saarburg registration region `07211`
  and never allocate its stock between the two administrative units;
- keep the 22 code/name aliases and the two Trier rows visibly provisional;
- do not silently convert the provisional BBSR mappings into KBA mappings; and
- keep the BBSR 2025 target geography as a separate charging-only layer.

The 16-state selector excludes the optional registration-region and BBSR
mapping paths. No unsupported or provisional mapping is duplicated or used to
make a scenario total appear complete.

## Implemented web contract

The page reuses the existing validated `stateComparison` and `stateCharging`
arrays in `web/public/data/dashboard.json`. It derives the 16-state BEV total,
charging-point total, weighted ratio, state ranking and table values in the
frontend without hardcoding live KPI values. The simulator calculates each
state independently with `ceil`, applies `max(0, target - existing)`, and sums
the state-level results for the all-state scope. Empty, zero, negative,
non-finite and numerically unsafe inputs produce no scenario output.

The page does not alter the national, geographic, or urban/rural calculations.
The visible methodology note carries the required scenario disclaimer, source
date gap, register-coverage limitation, private/workplace charging limitation,
unmodeled utilization/accessibility/reliability/energy/grid constraints, and
the absence of an official adequacy threshold.
