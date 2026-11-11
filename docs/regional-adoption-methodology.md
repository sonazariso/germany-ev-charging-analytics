# Report 05 — Regional EV Adoption Dynamics methodology

## Scope

Report 05 is the local `/#ev-adoption` dashboard view for dated registered
passenger-car stock dynamics. It covers the 16 named German federal states at
the three available KBA FZ 27 snapshots:

| Snapshot | State rows | Scope |
|---|---:|---|
| 2026-01-01 | 16 | Named federal states only |
| 2026-04-01 | 16 | Named federal states only |
| 2026-07-01 | 16 | Named federal states only |

The regional source is the validated
`data/exports/dashboard/kba_state_ev_stock_2026.csv` contract, derived from
KBA FZ 27.2. Official national history comes from
`data/exports/dashboard/kba_national_stock_history.csv` and is retained as a
separate Germany series. `Deutschland` is not substituted for the 16-state
sum. The `Sonstige` residual is preserved as a reconciliation difference and
is not assigned to a named state.

## Measures and formulas

For state `s` and snapshot `t`, the source measures are passenger-car stock
`P[s,t]`, BEV stock `B[s,t]`, and PHEV stock `H[s,t]`. The prepared contract
also stores the combined plug-in stock `B[s,t] + H[s,t]`.

For an interval from earlier snapshot (a) to later snapshot (b):

- BEV absolute change = `B[s,b] - B[s,a]`
- PHEV absolute change = `H[s,b] - H[s,a]`
- BEV growth percentage = `100 × (B[s,b] - B[s,a]) / B[s,a]`
- PHEV growth percentage = `100 × (H[s,b] - H[s,a]) / H[s,a]`
- BEV penetration = `100 × B[s,t] / P[s,t]`
- BEV penetration change = current penetration − earlier penetration, in
  percentage points
- state contribution to 16-state BEV change = `100 × (B[s,b] - B[s,a]) /
  sum(B[j,b] - B[j,a]) for the 16 named states`

The same formulas are applied to the cumulative January-to-July period using
January as the baseline. January rows have no previous interval; their previous
interval fields are null and their cumulative changes are zero. If a required
denominator is zero or missing, the percentage or contribution is null. The
preparation script validates the resulting values rather than letting the
browser invent a fallback.

## Reconciliation controls

The preparation contract checks:

1. exactly 48 state/date rows, with 16 unique states at each date;
2. no duplicate `(stateName, kbaReferenceDate)` keys;
3. chronological ordering of January, April and July;
4. 16-state passenger-car, BEV and PHEV totals against the validated KBA
   state contract;
5. official national Germany passenger-car, BEV and PHEV history separately;
6. non-negative `Sonstige` residuals between official Germany and the named
   state sum; and
7. interval/cumulative changes, penetration, percentage-point changes and
   contribution percentages, including a 100% contribution reconciliation for
   non-zero BEV-change periods.

The current validated headline totals are:

| Scope / date | Passenger cars | BEVs | PHEVs | BEV penetration |
|---|---:|---:|---:|---:|
| 16 states · Jan 2026 | 49,436,020 | 2,031,870 | 1,121,516 | 4.1101% |
| 16 states · Apr 2026 | 49,494,647 | 2,167,111 | 1,165,933 | 4.3785% |
| 16 states · Jul 2026 | 49,644,855 | 2,362,218 | 1,225,241 | 4.7582% |
| Official Germany · Jul 2026 | 49,696,710 | 2,365,047 | 1,226,863 | — |
| July `Sonstige` residual | 51,855 | 2,829 | 1,622 | — |

The 16-state BEV change is +135,241 from January to April, +195,107 from
April to July, and +330,348 from January to July. These are changes in
registered stock. They are not registrations, sales, flows, demand estimates,
or causal effects.

## Dashboard behavior

The page provides:

- KPI cards for the selected period and current 16-state/official-Germany
  context;
- a dated quarterly development chart with solid 16-state and dashed official
  Germany series;
- absolute-versus-percentage growth comparison for BEV and PHEV;
- a state growth ranking with selectable measure;
- BEV penetration and percentage-point change views;
- a state selector, period selector, clear/reset control, and sortable
  16-state table; and
- visible source and methodology notes.

Selection and sorting change emphasis or row order only. They do not change
the denominators, totals, reconciliation scope, or prepared values.

## Batch 47 QA corrections

The selected comparison window is now the single presentation source for the
interval labels shown in the Report 05 KPI cards and selected-state detail.
Choosing April–July therefore cannot leave a stale January–July annotation
beside an April–July value. The comparison chart still retains all three
validated windows (January–April, April–July, and January–July) so interval and
cumulative context remain available.

The state-growth ranking axis uses zero as its lower bound whenever all valid
ranking values are nonnegative. If a valid negative value exists, the lower
bound is padded below that value so it remains visible. This is a presentation
correction only; it does not clip or transform the prepared values.

## Batch 49 mobile axis readability

The `BEV Penetration Change` chart uses the same validated percentage-point
values at every width. Through 520px, its chart-local responsive option shows
fewer X-axis ticks, suppresses overlapping labels, and keeps the `pp` unit;
tooltips and bar-end labels retain the exact two-decimal values. The current
data remains zero-based because all valid changes are nonnegative. If a valid
negative change is present, the axis bounds retain zero and pad below that
value so the bar is not clipped. This is a presentation-only correction; the
16-state rows, formulas, denominators, and controls are unchanged.

## Batch 50 mobile axis corrections

The `State Growth Ranking` and `BEV Penetration Change` charts use chart-local
responsive value-axis options through 520px. The mobile axis interval is
calculated from the displayed values and the padded presentation bounds, then
rounded so ECharts receives explicit `min`, `max`, and `interval` values. The
normal mobile chart uses three segments/four sparse tick positions; at chart
widths up to 360px it uses two segments/three positions and a smaller grid
footprint. Counts use compact
labels such as `10k` and `20k`; penetration changes retain the `pp` unit with
labels such as `0`, `0.2 pp`, and `0.4 pp` when that interval fits the data.

The existing zero-baseline rule for all-nonnegative rankings remains in force,
and a valid negative value expands the lower bound below zero rather than being
clipped. This is presentation-only: prepared values, formulas, denominators,
16-state scope, ranking order, exact tooltips/bar-end labels, and controls are
unchanged. The explicit interval is required because ECharts `splitNumber` is
approximate and `hideOverlap` alone does not guarantee a sparse axis.

## Interpretation boundary

The KBA measures are aggregate registered stock. Report 05 must not use stock
changes as a proxy for registrations, sales, demand, charging utilization,
infrastructure adequacy, shortage, surplus, or causality. The three snapshots
are quarterly points, not a continuous time series. The 16-state sum and the
official Germany series answer different scope questions, and `Sonstige` is not
a state-level allocation.

No new DuckDB object, model, source workbook, dependency, or dashboard CSV
schema was introduced for Report 05. Report 07 remains a separate future
approval and implementation decision.
