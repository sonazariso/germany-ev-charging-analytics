# Report 07 — Charging Operator Landscape methodology

Status: implemented locally at `/#operators` in Batch 45 (2026-11-09).
Reports 06 and 08 remain out of scope. This page describes a published-register
view; it is not a total-market, ownership, revenue, utilization, or legal-entity
analysis.

## Scope and grain

The internal analytical grain is one exact trimmed raw BNetzA `Betreiber` label
× federal state × BNetzA snapshot date. Raw labels remain separate. Similar
spelling, shared brands, prefixes, parent-company assumptions, and corporate
relationships are never used to merge labels. A raw label is an observed source
label, not a unique legal entity.

The public CSV is the same grain after the privacy screen:
`operator_public_bucket × state_name × bnetza_reference_date`. It contains
7,139 rows for 5,756 public buckets (5,755 screened organization labels plus
the fixed `Withheld individual operators` bucket), covering all 16 federal
states at `2026-09-30`.

## Privacy boundary

Raw operator labels are read from the private local DuckDB model only inside
the export-preparation process. A label is published only when it contains an
explicit organization/legal-form or institutional marker such as `GmbH`, `AG`,
`e.V.`, `Stadtwerke`, or `Gemeinde`, and does not carry an uncertain compound
label, civil-law partnership, or explicit person/household cue. Labels with
commas, `c/o`, titles, sole-trader markers, and family/person cues are withheld
as uncertain. All other labels, including individual or uncertain identities,
are grouped under exactly:

`Withheld individual operators`

The public CSV and generated `dashboard.json` contain only aggregate counts,
state/date dimensions, the privacy status, and the fixed bucket label. They do
not contain equipment IDs, Excel row numbers, source IDs, raw point keys,
display names, addresses, coordinates, EVSE IDs, Public Keys, or personal
operator names. The conservative screen is a privacy rule, not a legal-entity
classifier.

## KPI definitions

All denominators include both BNetzA equipment statuses in the snapshot.

| KPI | Formula | Boundary |
|---|---|---|
| Registered equipment | Count of equipment rows | Equipment grain; national denominator `117,662` |
| Charging points | Count of point slots after the source-aware equipment-row join | Point grain; national denominator `211,253` |
| Normal points | Point slots whose maximum parsed declared power is `<=22 kW` | Existing validated maximum-token parser |
| Fast points | Point slots whose maximum parsed declared power is `>22 kW` | Existing validated maximum-token parser |
| Equipment share | `operator equipment / 117,662 × 100` | Share within the published BNetzA register |
| Charging-point share | `operator points / 211,253 × 100` | Share within the published BNetzA register |
| Fast-point share | `operator fast points / operator points × 100` | Operator point mix, not availability or utilization |
| Federal-state count | Distinct states with the operator bucket | Coverage of this snapshot only |
| Top-10 concentration | Sum of the ten named published-label counts divided by the relevant register denominator | Register concentration only; never total German market share |

The point relationship uses `source_id + equipment_excel_row` and validates
one point key per source equipment row. Equipment records and point slots are
never multiplied by a raw join.

## Reconciliation and release checks

The export preparation and `web/scripts/test-report07.mjs` require:

- 117,662 equipment rows and 211,253 point slots;
- 156,155 normal and 55,098 fast point slots;
- zero duplicate equipment/point keys, orphan point keys, or declared/populated mismatches;
- 16 federal states with state-level totals matching the existing state contract;
- a fixed withheld aggregate of 12,867 equipment and 19,936 point slots; and
- no identifier fields in the public CSV or JSON operator rows.

The public named-label top ten sums to 23,251 equipment records and 38,880
point slots. These are shares of the published BNetzA register after privacy
screening, not market-share estimates for Germany.

## Browser contract

`web/scripts/prepare-data.mjs` verifies the manifest hash and columns before
writing `web/public/data/dashboard.json`. `OperatorView.tsx` aggregates the
state rows for selectors, charts and the sortable table. The UI distinguishes
exact raw labels from the privacy bucket, keeps the withheld aggregate in all
denominators, and labels concentration as register-only. The browser receives
the prepared aggregate JSON; it never connects to DuckDB or the raw workbook.

## Batch 47 filter QA correction

The state selector now scopes the operator selector to buckets present in that
state. If a selected operator has no row in a newly selected state, the
operator selection is cleared before the state chart is rendered. This avoids
an apparently empty chart caused by intersecting two incompatible filters;
equipment/point aggregation and KPI denominators are unchanged. In the
validated export, `2wcom Systems GmbH` has one equipment record and one point
in Schleswig-Holstein. It is therefore not a valid Bayern × operator
intersection; the corrected UI shows the one-row distribution under its actual
state and prevents the empty incompatible combination.

No source workbook, raw table, DuckDB object, dependency, remote, deployment,
or existing report route is changed by Report 07.
