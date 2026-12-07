# Web dashboard user guide

## Batch 51 Report 05 form accessibility — 2026-11-11

The Report 05 State selector, Comparison window selector, and ranking Metric
selector retain their existing visible labels and interaction behavior while
now exposing stable form identifiers and names. Selecting a state, choosing
Jan → Apr / Apr → Jul / Jan → Jul, changing the ranking metric, and using
Reset work through the same controls and values. Browser/Console checks at
320×844 and 390×844 could not be completed because the browser host was
unavailable; no visual or clean-refresh Chrome Issues PASS is claimed.

## Batch 50 Report 05 mobile axes — 2026-11-11

On narrow screens, Report 05’s `State Growth Ranking` and `BEV Penetration
Change` charts use explicit sparse value-axis intervals derived from the
displayed metric range. Count axes use compact labels such as `10k`; the
penetration chart retains readable `pp` labels. Zero and valid negative values
remain represented, while tooltips and bar-end labels retain exact values and
all 16 states remain available. The state selector, Jan → Apr, Apr → Jul and
Jan → Jul comparison windows, highlighting, and Reset behavior are unchanged.
Browser and Console checks at 320px, 390×844, 430px, and desktop could not be
completed because the browser host was unavailable.

## Batch 49 Report 05 mobile axis readability — 2026-11-10

On narrow screens, Report 05’s `BEV Penetration Change` chart uses fewer
percentage-point X-axis ticks and overlap suppression while retaining the `pp`
unit. Tooltips and bar-end labels keep exact percentage-point values, all 16
states remain in the chart, and the state/period controls and reset behavior
are unchanged. Browser and Console checks at 320px, 390×844, 430px, and
desktop could not be completed because the browser host was unavailable.

## Batch 48 mobile chart readability — 2026-11-10

On narrow screens, the Report 01 Power Band Distribution and Equipment Status
charts use compact `k` value-axis labels and fewer ticks. Category names remain
available beside the bars, while tooltips and bar-end labels retain exact
counts. The change is presentation-only: source dates, equipment-versus-point
grain, zero baselines, KPI values, colors, titles, and interactions are
unchanged. Interactive visual validation at 320px, 390px, 430px, and desktop
could not be completed in this session because the browser host was
unavailable.

## Batch 47 QA-corrected candidate status — 2026-11-09

The local release candidate contains six numbered reports and the unnumbered
`#quality` section. Its routes are `#national`, `#geographic`, `#urban-rural`,
`#fleet-charging`, `#ev-adoption`, `#operators`, and `#quality`. The browser
reads only the prepared JSON and local geometry; it does not connect to raw
workbooks, DuckDB, or an external API. The earlier four-route public baseline
remains unchanged until owner-approved publication.

The active application has six hash-addressed reports plus one unnumbered
quality section. The browser loads the
generated `web/public/data/dashboard.json` and local state geometry; it does not
connect to DuckDB, raw workbooks, or an external API.

## Report map

| Report | Route | Source inputs | Visible KPIs and definitions | Main limitations |
|---|---|---|---|---|
| National Summary | `/#national` | `national_charging_2026_09_30.csv`; `kba_national_stock_history.csv`; both `preparation/` contracts | Equipment records; populated point slots; declared equipment MW; four mutually exclusive maximum-per-point power bands; equipment status; 33 dated national BEV/PHEV stock observations | BNetzA is a published register rather than a complete census. Equipment and points are different grains. KBA values are registered stock, not sales. Status is a snapshot label, not uptime. |
| Geographic View | `/#geographic` | `state_charging_2026_09_30.csv`; `state_ev_charging_comparison_2026.csv`; `web/public/data/germany-states.geo.json` | Sixteen-state equipment/point totals; fast-point share; `>=150 kW` and `>=350 kW` shares; passenger-car, BEV, and PHEV stock; BEV penetration (`BEV stock / passenger-car stock`) | KBA `2026-07-01` and BNetzA `2026-09-30` are 91 days apart. National `Deutschland` and `Sonstige` are not part of the 16-state sum. Geometry is visual recognition only. |
| Urban vs. Rural Charging Infrastructure | `/#urban-rural` | `bbsr_type_charging_2025_geography.csv`; BBSR 2025 harmonization provenance in the prepared metadata | Four historical BBSR settlement-structural types; historical target-unit and BNetzA source-component counts; charging points; fast share; `>=150 kW` and `>=350 kW` shares; national point share | BBSR stand `2025-12-31` is paired with BNetzA `2026-09-30` charging data. It is charging-only, does not join KBA stock, and does not support adequacy, demand, accessibility, utilization, availability, or causal claims. |
| EV Fleet & Charging Regional Distribution | `/#fleet-charging` | `state_charging_2026_09_30.csv`; `state_ev_charging_comparison_2026.csv` through `dashboard.json` | Sixteen-state BEV stock `2,362,218`; published point slots `211,253`; BEV share; charging-point share; percentage-point difference; `CONTEXT_ONLY` BEVs per point; fast-point share; BEV penetration | KBA `2026-07-01` and BNetzA `2026-09-30` are 91 days apart. The shares and ratio are descriptive and do not establish demand, adequacy, shortage, surplus, or investment need. |
| Regional EV Adoption Dynamics | `/#ev-adoption` | `kba_state_ev_stock_2026.csv`; `kba_national_stock_history.csv` through `dashboard.json` | Sixteen-state BEV/PHEV stock at three 2026 KBA dates; interval and January-to-July changes; growth percentages; BEV penetration and change in percentage points; state contribution to 16-state BEV change; separate official Germany reconciliation | Registered stock is not registrations, sales, demand or causality. `Deutschland` and `Sonstige` remain outside the 16-state state scope. |
| Charging Operator Landscape | `/#operators` | `operator_charging_2026_09_30.csv` through `dashboard.json` | Exact raw operator-label/bucket × state × date; equipment and point counts; normal/fast mix; register-only shares; top-ten concentration; sortable/searchable table | Raw labels are not legal entities. Individual and uncertain labels are grouped under `Withheld individual operators`; no operator IDs or row-level identifiers are public. |
| Data Quality & Methodology | `/#quality` | `dashboard.json` quality metadata, source inventory and local attribution records | Source dates, reconciliation, coverage, mapping, identifier and limitation checks with `PASS`, `WARNING`, `NOT VERIFIED` and `NOT APPLICABLE` statuses | Unnumbered evidence section; it supports Reports 01–05 and 07 and is not a numbered report. |

The preparation script validates hashes, row counts, dates, state membership,
and national reconciliations before writing the JSON artifact from the ten
dashboard CSV inputs, including the Batch 45 operator export.

## National Summary

The KPI cards state the source dates and distinguish equipment records from
populated charging-point slots. Power is classified from the maximum parsed
declared power in each point:

- normal: `<=22 kW`;
- fast: `>22 and <150 kW`;
- high power: `>=150 and <350 kW`;
- ultra-fast: `>=350 kW`.

The four bands total exactly 211,253 point slots. Select a donut segment, bar,
or legend button to highlight a band; selection changes emphasis only and does
not filter or change totals. The KBA history contains 33 dated observations of
registered BEV/PHEV passenger-car stock. The equipment-status chart keeps the
small `In Wartung` category visible; it is not a live availability measure. On
narrow screens, its value axis uses compact `k` ticks and reduced density, but
the exact `20` tooltip/bar label and the 117,642 operating-record scale remain
unchanged.

## Geographic View

The map shows all 16 federal states using the local attributed GeoJSON. Its
colors represent charging-point count from the validated state CSV; values are
not calculated from geometry. Selecting a state links the map, top-ten point
ranking, exact-value table, and BEV-penetration chart. Sorting changes table
order only.

The table is the exact-value alternative to the map. It has a bounded native
scroll region, a visible 16-state cue, data bars for scale, keyboard-reachable
rows, and a sort control for BEV penetration, BEV stock, charging points, or
fast-point share. State selection is a highlight state, not a data filter.

The displayed comparison is descriptive. It keeps BNetzA `2026-09-30` and KBA
`2026-07-01` visible and does not label any state adequate, underserved, or
short of infrastructure.

### District drill-down

Choose a federal state in the district control to show its historical BBSR
target units. Search by district name, choose a table sort, and use **Reset**
to clear the state and search. The ranking and table show equipment records,
charging-point slots, fast points and fast-point share; equipment and points
are not interchangeable. The section is charging-only and non-geometric: it
uses the BNetzA `2026-09-30` snapshot against the BBSR `2025-12-31` stand,
retains the 400-target/401-source reconciliation, and does not publish a KBA
stock ratio. The shared Trier registration stock is not allocated or duplicated,
and the 24 provisional mappings remain caveats.

## Data Quality & Methodology

Open `/#quality` from the header to review the source inventory, date roles,
reconciliation controls, KPI definitions and limitations. The status chips
distinguish `PASS`, `WARNING`, `NOT VERIFIED` and `NOT APPLICABLE`. The page
explicitly says that the BNetzA snapshot is not a complete public-charger
census, that Public Key values are not exposed in the public joined view, and
that district BEV-to-charger ratios are not published.

## Urban vs. Rural Charging Infrastructure

The report uses the four historical BBSR categories exactly as labelled in the
prepared data:

1. Type 1 — Independent urban districts;
2. Type 2 — Urban districts;
3. Type 3 — Rural districts with concentration approaches;
4. Type 4 — Sparsely populated rural districts.

The absolute chart answers “how many points are present?” while the 100%
stacked chart answers “what is the within-category power composition?” Category
selection highlights both charts and the exact comparison table without
filtering totals. The 400 historical BBSR target units come from 401 BNetzA
source components; source-component count is provenance, not a second
denominator.

The historical harmonization retains the Hanau/Main-Kinzig, Kassel, and
Trier/Trier-Saarburg boundary notes. It must not be read as an official 2026
Hanau classification or as a KBA registration-region classification.

## EV Fleet & Charging Regional Distribution

The page uses exactly the 16 named federal states. It sums the validated
`stateComparison`/`stateCharging` rows to derive 2,362,218 BEVs, 211,253
published charging-point slots, and approximately 11.18 BEVs per point. The
last ratio is labelled `CONTEXT_ONLY` because KBA stock is dated 1 July 2026
and BNetzA points are dated 30 September 2026; `Deutschland` and residual
`Sonstige` are not added to the 16-state comparison.

The main chart defaults to a zero-baseline diverging bar chart of each state’s
BEV share minus its charging-point share, in percentage points. A native metric
toggle switches to the dated `CONTEXT_ONLY` BEVs-per-point ratio. Tooltips
expose counts, both shares, the selected metric, and both source dates.

The comparison table has all 16 states, the existing stock/point/ratio/
fast-share/penetration columns, and the added BEV share, point share, and
percentage-point difference. Every displayed column remains sortable. Linked
state highlighting, the clear-selection control, and Enter/Space row
activation are preserved.

The share difference is a descriptive composition measure. Positive and
negative values must not be read as proven infrastructure shortages or
surpluses. The page shows one concise visible limitation and a collapsible
**Methodology & Data Limitations** section covering the source-date gap,
registered stock versus demand, public-register coverage, private/workplace
charging, point-slot grain, and unmodeled utilization, availability, energy,
grid, adequacy, shortage, surplus, investment, and causal claims. The former
Batch 27 expansion simulator is superseded and retained only in the historical
Batch 27 validation record.

## Regional EV Adoption Dynamics

Report 05 uses the validated KBA state contract at the three available snapshot
dates: `2026-01-01`, `2026-04-01`, and `2026-07-01`. It shows BEV and PHEV
stock, interval change for January–April and April–July, and cumulative change
from January to July. Percentage change uses the earlier stock as the
denominator; the January baseline is used for the cumulative measure.

BEV penetration is `BEV stock / passenger-car stock × 100`. Its change is
reported in percentage points, not percent growth. State contribution is
`state BEV change / total 16-state BEV change × 100` for the selected interval
or cumulative period. The 16-state total is calculated from the 16 named state
rows only. Official `Deutschland` is displayed separately, and `Sonstige` is
the retained residual between official Germany and the named-state scope; it
is not distributed to a state.

The page includes a period selector, state selector, KPI cards, a dated
16-state versus official-Germany development chart, absolute-versus-percentage
growth comparison, sortable contribution/growth ranking, penetration-change
view, and a sortable all-state table. Clear/reset returns to the default
January-to-July view. Null or zero denominators remain null in the preparation
contract, and the page does not call stock changes registrations, sales,
demand, adequacy, or causal effects.
The selected period also controls the interval labels beside the KPI cards and
selected-state detail; the comparison chart continues to show all three
validated windows. Ranking axes start at zero for all-nonnegative values and
retain valid negative values when present.

## Charging Operator Landscape

Open `/#operators` for the privacy-safe Report 07 view of the published BNetzA
register. The internal grain is exact trimmed raw `Betreiber` label × federal
state × `2026-09-30`. Similar names are not merged, and a raw label is not
treated as a unique legal entity.

The page includes operator and state selectors, a label search, reset, sortable
table, equipment/point-share toggle, normal-versus-fast composition, and a
state distribution chart. Equipment share uses `equipment / 117,662`; point
share uses `points / 211,253`; fast share uses `fast points / operator points`.
The withheld aggregate remains in all denominators. Top-ten concentration is
described only within the published BNetzA register, never as total German
market share.

The public contract publishes organization-marker labels only. Individual and
uncertain identities are shown as `Withheld individual operators`. Public JSON,
CSV and frontend data contain aggregate fields only; equipment IDs, point keys,
addresses, coordinates, display names, EVSE IDs, Public Keys and personal
operator names are not exposed. The full formula and privacy boundary are in
the [Report 07 methodology](operator-landscape-methodology.md). The operator
selector follows the selected federal state; changing to a state without the
currently selected operator clears that incompatible selection instead of
rendering an empty state distribution.

## Keyboard and navigation

The header buttons navigate between all six report routes and the unnumbered
quality section. Native buttons,
select controls, table rows, and clear controls are keyboard reachable. State
rows and BBSR category rows can be focused and activated with Enter or Space.
The Report 04 state rows use the same keyboard behavior; its metric toggle and
collapsible methodology use native controls.
Visible `:focus-visible` indicators identify keyboard focus. Chart legends and
exact-value tables provide non-canvas alternatives for users who cannot use
hover interactions.

## Sharing and publication

The earlier public release is recorded as `RELEASE_PUBLIC_VERIFIED` and remains
the current public baseline. The Batch 46 seven-route candidate is local only
and has not been pushed or deployed.

- Repository: <https://github.com/sonazariso/germany-ev-charging-dashboard>
- Canonical dashboard: <https://sonazariso.github.io/germany-ev-charging-dashboard/>
- National Summary: <https://sonazariso.github.io/germany-ev-charging-dashboard/#national>
- Geographic View: <https://sonazariso.github.io/germany-ev-charging-dashboard/#geographic>
- Urban vs. Rural: <https://sonazariso.github.io/germany-ev-charging-dashboard/#urban-rural>
- Fleet & Charging: <https://sonazariso.github.io/germany-ev-charging-dashboard/#fleet-charging>

The candidate-only routes are `#ev-adoption`, `#operators`, and `#quality`.
They are not included in the published link list above; no live deployment or
publication of Reports 05/07 or the quality section is claimed.

The owner confirmed that all four routes in the earlier public release opened successfully on Mac and
iPhone. This is owner-confirmed live availability, not an independently
performed device or live functional-interaction test. Previous local mobile
functional QA remains documented in
[`reports/batch35_mobile_responsive_qa.md`](../reports/batch35_mobile_responsive_qa.md).

The Pages workflow remains manual-only. The successful deployment run and
release limitations are recorded in the
[Batch 41 verification report](../reports/batch41_release_verification.md).

For canonical KPI statuses, formulas, denominators, source dates, and
unsupported interpretations, see the [KPI summary](kpi-summary.md),
[geographic methodology](geographic-methodology.md), and
[limitations](limitations.md).
