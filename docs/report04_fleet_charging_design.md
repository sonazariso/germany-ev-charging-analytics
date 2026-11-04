# Report 04 — Fleet and Charging Infrastructure Alignment

**Status: DESIGN PROPOSAL — NOT IMPLEMENTED**

This document defines a possible fourth dashboard report. It does not add a
route, data export, DuckDB view, simulator, threshold, API, or production
calculation to the current application. The existing three routes remain
unchanged by this proposal.

## Purpose and boundary

Report 04 would put registered battery-electric vehicle stock and the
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

The state-level comparison would provide three coordinated surfaces:

- a 16-state map for one selected measure at a time;
- a ranking view for BEV stock, charging points, or the
  `CONTEXT_ONLY` ratio; and
- an exact-value comparison table with both source dates, denominators,
  point counts, BEV counts, and the context-only status.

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

The user could select one scope:

- Germany / the validated 16-state total;
- one of the 16 federal states; or
- an optional KBA registration-region scope, only where the existing
  registration-region aggregation and mapping rules support it.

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

An unsupported or provisional mapping must be shown as such or excluded from
the optional KBA selector. It must never be duplicated to make a scenario
total appear complete.

## Proposed implementation contract

If approved later, implementation should reuse the existing validated
state/KBA exports and metadata, add a separate Report 04 preparation contract,
and add tests for date labels, scope reconciliation, `ceil` behavior, zero and
non-positive results, and unsupported mappings. It should not alter the
current national, geographic, or urban/rural calculations.

Implementation approval should also resolve the intended KBA registration
region coverage, treatment of missing/provisional mappings, input bounds and
formatting, and the wording of the scenario disclaimer. Until those decisions
are approved, Report 04 remains design-only.
