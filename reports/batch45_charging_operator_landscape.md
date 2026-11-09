# Batch 45 — Charging Operator Landscape

Date: 2026-11-09
Status: `IMPLEMENTED_LOCALLY; PRIVACY_SAFE_EXPORT_PASS`

## Scope boundary

Batch 45 is scoped to Report 07, Charging Operator Landscape, at the local
`#operators` route. Reports 06 and 08 remain out of scope. The owner approved
the exact raw-operator-label × federal-state × snapshot-date grain and the
privacy requirements. The implementation uses read-only DuckDB access and
preserves the original source data and existing report routes. No dependency,
remote, push, deployment, or public release was changed.

The implementation adds a public aggregate export and a privacy gate before
the route receives any operator data. Raw labels stay internal to preparation;
public output contains only approved organization labels and the fixed withheld
bucket. Compound labels with commas, `c/o`, titles, sole-trader wording, or
family/person cues remain withheld as uncertain, even when a legal-form marker
is present.

## Phase 1 — source and operator audit

The audit used the read-only DuckDB database at
`data/analytics/ev_charging.duckdb`, the BNetzA source profile, and the
validated Batch 19/21 export lineage. The BNetzA workbook is
`data/raw/bnetza/Ladesaeulenregister_BNetzA_2026-09-30.xlsx` with reference date
`2026-09-30`.

### Source field mapping

| BNetzA source field | Source location | Current normalized field | Intended Report 07 use |
|---|---|---|---|
| Ladeeinrichtungs-ID | Column A | `core.charging_equipment.equipment_id` | Equipment identity and reconciliation |
| Betreiber | Column B | `core.charging_equipment.operator_name` | Raw operator label; privacy-screened before public export |
| Anzeigename (Karte) | Column C | `core.charging_equipment.display_name` | Audited only; not required for Report 07 |
| Status | Column D | `core.charging_equipment.status` | Coverage audit; all source statuses remain in counts |
| Art der Ladeeinrichtung | Column E | `core.charging_equipment.equipment_type` | Source audit and quality context |
| Anzahl Ladepunkte | Column F | `core.charging_equipment.declared_point_count` | Equipment-level declared-point reconciliation |
| Bundesland | Column O | `core.charging_equipment.state_name` | State distribution and selector |

Point-level power is retained in `core.charging_point.connector_power_raw`.
The validated classification splits each point's semicolon-separated values,
parses numeric tokens, and uses the maximum declared value once per point.
Point joins must use both `source_id` and `equipment_excel_row`; `equipment_id`
alone is not the relationship key.

### Reconciliation and coverage

| Check | Result |
|---|---:|
| Equipment rows | 117,662 |
| Distinct equipment IDs | 117,662 |
| Declared charging points | 211,253 |
| Populated point rows | 211,253 |
| Equipment/point mismatches | 0 |
| Orphan point equipment keys | 0 |
| Duplicate equipment keys `(source_id, excel_row)` | 0 |
| Duplicate point keys `(source_id, equipment_excel_row, point_number)` | 0 |
| Missing operator names | 0 |
| Distinct raw operator labels | 11,790 |
| Distinct trimmed operator labels | 11,784 |
| Distinct case/space-normalized labels | 11,776 |
| Observed formatting/case variant groups | 8 |
| Equipment type: Normalladeeinrichtung | 86,154 equipment / 151,744 declared points |
| Equipment type: Schnellladeeinrichtung | 31,508 equipment / 59,509 declared points |

The eight observed formatting/case variant groups cover 777 equipment rows and
1,965 declared points. They are evidence of label variation, not evidence that
the labels represent the same legal entity.

### Status coverage

The register contains two equipment status values:

| Status | Equipment | Declared points |
|---|---:|---:|
| In Betrieb | 117,642 | 211,214 |
| In Wartung | 20 | 39 |

The Report 07 proposal retains both statuses in the registered-register
denominator. Status is a snapshot label and is not an uptime or availability
measure.

### Federal-state distribution

The state audit retains raw operator-label counts only as an audit diagnostic;
these counts do not imply legal-entity uniqueness.

| Federal state | Equipment | Charging points | Distinct raw labels | In operation | In maintenance |
|---|---:|---:|---:|---:|---:|
| Bayern | 23,063 | 40,215 | 2,549 | 23,048 | 15 |
| Nordrhein-Westfalen | 22,666 | 41,536 | 2,446 | 22,665 | 1 |
| Baden-Württemberg | 19,018 | 35,437 | 1,874 | 19,017 | 1 |
| Niedersachsen | 11,654 | 21,113 | 1,528 | 11,654 | 0 |
| Hessen | 9,040 | 16,240 | 904 | 9,040 | 0 |
| Berlin | 4,999 | 7,644 | 191 | 4,999 | 0 |
| Rheinland-Pfalz | 4,572 | 8,092 | 715 | 4,572 | 0 |
| Schleswig-Holstein | 4,395 | 8,120 | 611 | 4,395 | 0 |
| Sachsen | 3,875 | 7,223 | 606 | 3,873 | 2 |
| Hamburg | 3,419 | 6,141 | 143 | 3,419 | 0 |
| Brandenburg | 3,050 | 5,035 | 430 | 3,049 | 1 |
| Thüringen | 2,342 | 4,255 | 345 | 2,342 | 0 |
| Sachsen-Anhalt | 2,001 | 3,785 | 353 | 2,001 | 0 |
| Mecklenburg-Vorpommern | 1,875 | 3,298 | 328 | 1,875 | 0 |
| Bremen | 892 | 1,600 | 99 | 892 | 0 |
| Saarland | 801 | 1,519 | 161 | 801 | 0 |

The state totals reconcile to 117,662 equipment rows and 211,253 point slots.

### Raw-label ranking audit

The following ranking uses exact raw `Betreiber` labels, with no legal-entity
normalization. It is an audit result; the public ranking applies the approved
privacy screen and uses the same source-aware measures.

| Rank | Raw operator label | Equipment | Charging points | Equipment share | Point share |
|---:|---|---:|---:|---:|---:|
| 1 | EnBW mobility+ AG und Co.KG | 5,442 | 11,346 | 4.63% | 5.37% |
| 2 | Tesla Germany GmbH | 3,950 | 3,950 | 3.36% | 1.87% |
| 3 | E.ON Drive Germany GmbH | 3,203 | 3,932 | 2.72% | 1.86% |
| 4 | EWE Go GmbH | 1,751 | 3,318 | 1.49% | 1.57% |
| 5 | Qwello Deutschland GmbH | 1,670 | 1,972 | 1.42% | 0.93% |
| 6 | BP Europa SE | 1,579 | 3,131 | 1.34% | 1.48% |
| 7 | Wirelane Public 1 GmbH | 1,523 | 2,967 | 1.29% | 1.40% |
| 8 | Servipark Deutschland GmbH | 1,388 | 1,450 | 1.18% | 0.69% |
| 9 | Allego GmbH | 1,383 | 2,729 | 1.18% | 1.29% |
| 10 | Mercedes-Benz AG | 1,362 | 2,665 | 1.16% | 1.26% |
| **Top 10** |  | **23,251** | **37,460** | **19.76%** | **17.73%** |

The concentration denominators are the published BNetzA register totals, not
the total German market. The figures do not imply revenue, ownership,
utilization, profitability, customer demand, or legal-entity control.

The table is the raw-label audit ranking. After the approved privacy screen,
the public named-label equipment top ten remains 23,251 records (19.76% of
the register), while the public named-label point top ten is 38,880 slots
(18.40% of the register). The two rankings can differ because unsafe labels
are withheld before public generation; neither is a total-market share.

### Personal-name and privacy finding

The raw `Betreiber` field contains many labels formatted as identifiable
individual names, including labels with ordinary first-name plus surname
patterns. A conservative privacy screening signal matched 2,142 trimmed labels
covering 2,707 equipment rows and 3,157 declared point slots. This is a
heuristic screening count, not a legal classification or a claim that every
matched label is a private individual. A broader person-shaped/no-entity
screening upper bound was 3,011 labels, 3,759 equipment rows and 4,542 point
slots.

Raw personal-name labels should not be included in the public dashboard or a
public aggregate export. The safe implementation is to retain their counts in
a non-identifying suppressed bucket so that national and state totals still
reconcile, while not exposing the source names, IDs, addresses, coordinates,
EVSE IDs or Public Keys.

## Phase 2 — approved data model and implementation

### Approved normalization and privacy policy

Use exact trimmed raw `Betreiber` labels as separate internal operator labels.
Do not merge names based on shared brands, prefixes, corporate groups, or
similar spelling. Apply the privacy screen before every public extract:

1. publish a label only when it passes the approved organization-label rule;
2. map labels that are identifiable personal names or cannot be safely
   verified as organization labels to the fixed public label
   `Withheld individual operators`;
3. retain the suppressed counts in that bucket for reconciliation; and
4. exclude the bucket from named-operator legal-entity interpretation.

This preserves the source's observed label grain and avoids silently inferring
relationships. The privacy screen is intentionally conservative and may group
small sole proprietorships with personal-name labels.

### Normalization options

| Option | Treatment | Benefit | Risk / decision impact |
|---|---|---|---|
| A — exact raw label, approved | Trim outer whitespace; keep labels separate; suppress unsafe personal labels | Highest traceability; no legal-entity inference | Visible spelling/case variants fragment rankings |
| B — formatting-only key | Trim, collapse internal whitespace and case-fold for grouping; retain a display label and collision flag | Removes the eight observed formatting/case variant groups | Can merge labels without confirming legal identity; needs deterministic display-label rule |
| C — legal/brand normalization | Map related companies or brands to a parent/operator group | Fewer rows and a simpler narrative | Requires external legal evidence and owner approval; explicitly disallowed for this batch without that evidence |

Examples of collisions and non-collisions:

- Formatting variants include `CUBOS Service GmbH` / `Cubos Service GmbH`,
  `Orange Charging B.V.` / `Orange  Charging B.V.`, and `Nonoxx Pro GmbH` /
  `nonoxx pro GmbH`.
- `Tesla Germany GmbH` and `Tesla Manufacturing Brandenburg SE` remain
  separate labels.
- `E.ON Drive Germany GmbH` and `E.ON Drive Infrastructure GmbH` remain
  separate labels.

Similar names are not evidence of the same legal entity.

### Implemented public export contract

`data/exports/dashboard/operator_charging_2026_09_30.csv`

Grain: one `operator_public_bucket × Bundesland × BNetzA reference date` row.

| Column | Type | Definition |
|---|---|---|
| `operator_label` | string | Exact approved public label, or the fixed suppressed bucket label |
| `operator_privacy_status` | string | `PUBLISHED_LABEL` or `WITHHELD_INDIVIDUAL_LABELS` |
| `bnetza_reference_date` | ISO date | `2026-09-30` |
| `state_name` | string | One of the 16 named federal states |
| `equipment_count` | integer | Count of equipment rows at equipment grain |
| `charging_point_count` | integer | Count of joined point slots at point grain |
| `normal_charging_point_count` | integer | Point slots with maximum parsed declared power ≤22 kW |
| `fast_charging_point_count` | integer | Point slots with maximum parsed declared power >22 kW |

The export contains no raw equipment IDs, Excel row numbers, raw personal
operator labels, display names, addresses, coordinates, EVSE IDs or Public
Keys. Compound labels, GbR labels and explicit person/household cues remain
withheld even when they carry a legal-form marker. The frontend would aggregate
this state-grain contract for the operator
ranking and calculate the published-register shares with fixed denominators:

- equipment share = operator equipment count / 117,662 × 100;
- charging-point share = operator point count / 211,253 × 100;
- fast-point share = fast point count / operator point count × 100;
- federal-state count = distinct states with operator equipment; and
- top-10 concentration = sum of the ten named-operator counts / the relevant
  published-register denominator × 100.

The fast-point classification remains the existing validated maximum-token
classification. Equipment and point measures remain separate, and all source
statuses remain in scope.

## Implementation and validation status

The owner-approved model is implemented by
`scripts/22_prepare_operator_export.py`. It writes the privacy-safe CSV,
updates the dashboard export manifest, and validates the source-aware
equipment/point relationship before writing any public artifact.

Measured implementation output:

| Output | Result |
|---|---:|
| Public operator export rows | 7,139 |
| Operator buckets | 5,756 = 5,755 published labels + 1 withheld bucket |
| Federal states | 16 |
| Withheld equipment / points | 12,867 / 19,936 |
| Equipment / points | 117,662 / 211,253 |
| Normal / fast points | 156,155 / 55,098 |
| Duplicate, orphan, mismatch point keys | 0 / 0 / 0 |

The browser contract is prepared by `web/scripts/prepare-data.mjs`; the
dedicated `web/scripts/test-report07.mjs` verifies the public field allowlist,
privacy statuses, state reconciliation, fixed denominators and named-label
concentration. `npm run test:report07` passes. The local route and responsive
presentation are verified in the Batch 45 handoff; no real-device QA, push,
deployment, Reports 06/08, or dependency upgrade is included.
