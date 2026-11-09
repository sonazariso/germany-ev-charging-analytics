# Batch 44 — Report 05 regional EV adoption dynamics

Date: 2026-11-09
Scope: local dashboard implementation and validation only
Status: local implementation complete; publication and deployment are not claimed

## Scope decision

Batch 44 implements the owner-approved Report 05, Regional EV Adoption
Dynamics, at the local `#ev-adoption` hash route. Report 07 was not
implemented. Reports 06 and 08 remain out of scope. Existing Reports 01–04,
the Geographic View district drill-down, and the unnumbered Data Quality &
Methodology section remain available.

At the start of the batch, the two Batch 43 commits and clean-tree baseline
were verified:

- `80c2e8e24d0c2099fcf0b15361502d7543af1f7b` — geographic district drill-down;
- `d269430197dee8486f6f840b732d14e7e4f68705` — dashboard quality appendix.

The existing validated KBA state export was sufficient. No new DuckDB view,
model, export schema, source XLSX, dependency, Report 07 page, push, or
deployment was needed.

## Source and scope contract

Report 05 uses:

- `data/exports/dashboard/kba_state_ev_stock_2026.csv` — 48 rows, exactly 16
  named states at `2026-01-01`, `2026-04-01`, and `2026-07-01`;
- `data/exports/dashboard/kba_national_stock_history.csv` — official Germany
  history, used separately for reconciliation and the comparison series; and
- the existing KBA FZ 27 source lineage documented in `docs/data-sources.md`.

The regional scope excludes the official `Deutschland` and `Sonstige` labels.
Official Germany is retained as a separate series, and `Sonstige` is the
residual between official Germany and the named-state sum. It is not assigned
to a state. Current July residuals are 51,855 passenger cars, 2,829 BEVs and
1,622 PHEVs.

## Implemented measures

The prepared `evAdoption` contract stores state/date stock and derived values:

- BEV, PHEV and combined plug-in stock;
- BEV/PHEV absolute and percentage change for January–April and April–July;
- cumulative January–July stock change and growth percentage;
- BEV penetration as `BEV stock / passenger-car stock × 100`;
- BEV penetration change in percentage points; and
- each state's contribution to the 16-state BEV change as `state BEV change /
  total 16-state BEV change × 100`.

January has no previous interval. Zero or missing denominators produce null
percentage/contribution fields. Stock changes are labelled registered-stock
changes only; the dashboard does not call them registrations, sales, demand,
adequacy, utilization, or causal effects.

The page includes KPI cards, quarterly development with separate 16-state and
official-Germany series, absolute-versus-percentage growth comparison, state
growth ranking, penetration-change chart, state and period selectors,
clear/reset, and a sortable 16-state table. The layout preserves the existing
dashboard shell and responsive behavior.

## Reconciled values

| Scope / date | Passenger cars | BEVs | PHEVs | BEV penetration |
|---|---:|---:|---:|---:|
| 16 states · Jan 2026 | 49,436,020 | 2,031,870 | 1,121,516 | 4.1101% |
| 16 states · Apr 2026 | 49,494,647 | 2,167,111 | 1,165,933 | 4.3785% |
| 16 states · Jul 2026 | 49,644,855 | 2,362,218 | 1,225,241 | 4.7582% |
| Official Germany · Jul 2026 | 49,696,710 | 2,365,047 | 1,226,863 | — |

BEV stock changes are +135,241 (+6.66%) for January–April, +195,107
(+9.00%) for April–July, and +330,348 (+16.26%) for January–July. PHEV
changes are +44,417 (+3.96%), +59,308 (+5.09%), and +103,725 (+9.25%),
respectively. State contribution sums to 100% for each non-zero period.

## Validation

Passed:

- `npm run check` in `web/`, including `prepare:data`, existing Report 04
  tests, `test:report05`, and `tsc --noEmit`;
- `npm run build` in `web/` with Vite `7.3.7`; the build completed and emitted
  the production bundle. Vite reported only the existing large-chunk advisory;
- Report 05 contract validation: 48 rows, 16 states, three dates, unique
  state/date keys, exact totals, official Germany reconciliation, non-negative
  residuals, interval/cumulative formulas, penetration, contribution sums and
  zero/missing denominator guards;
- desktop Chrome QA using the local production preview at
  `http://127.0.0.1:4173/#ev-adoption`: route render, KPI values, period
  selector, state selector, state detail, percentage toggle, reset, and
  navigation through Reports 01–04 plus `#quality`;
- responsive Chrome emulation at 390×616: stacked controls/cards, compact
  icon-only navigation, scrollable table region, methodology note, and no
  visible horizontal page overflow; and
- DevTools Console showed 0 messages during the local browser pass. The
  browser also surfaced the pre-existing ECharts 5.6.0 advisory boundary; the
  dependency remains unchanged.

No real-device QA, owner device verification, Pages deployment, publication,
or live public-URL verification is claimed for Batch 44.

## Documentation and handoff

Updated project documentation covers the new route, data contract, formulas,
source/reconciliation rules, quality copy, setup, roadmap, status, changelog,
KPI catalog, data dictionary, architecture, user guide, and the private
Persian KPI reference outside Git. The dedicated methodology is
[`docs/regional-adoption-methodology.md`](../docs/regional-adoption-methodology.md).

Pending approvals are limited to the existing publication gates: owner review
of local changes, any future push/deployment, and the already recorded
ECharts/source/Pages decisions. Report 07 is ready for a separate future
scope decision because the current contract and route boundary leave it
unimplemented; this batch does not pre-approve it.
