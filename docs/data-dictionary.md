# Data dictionary

## Parallel source-of-truth lanes — 2026-12-07

The SQL Server and DuckDB artifacts are not duplicate claims about one
completed migration. SQL Server preserves the recorded production RAW lineage
and the validated typed BBSR/KBA stages. DuckDB remains the active local
analytical/export store used to produce the current static dashboard inputs.
Power BI has no populated semantic model in this repository, and no Tableau
artifact is current. A typed observation is not automatically a dashboard KPI
or a reporting fact: source grain, reference date, geography, suppression
markers, exact text, and numeric sidecars remain explicit for each lane.

The bounded typed evidence is 10,949 municipalities, 400 districts, and 856
regional memberships for BBSR, plus 61,193 KBA observations and 917,895 KBA
field occurrences. These counts do not establish a BBSR-to-KBA bridge,
DuckDB-to-SQL Server KPI parity, or a completed Power BI model.

## Tracked BBSR reference (outside DuckDB)

Batch 10 adds a separately versioned, source-derived CSV reference. The CSV
remains outside DuckDB and does not replace the BNetzA-to-KBA Crosswalk. Batch
13 consumes it only through a separate BNetzA-source-grain bridge for
charging-only descriptive KPIs; it is not a KBA enrichment.

| Artifact | Grain | Rows | Reference |
|---|---|---:|---|
| data/reference/bbsr_settlement_types_2025.csv | One row per BBSR KRS2025 administrative Kreis row | 400 | Geographic stand 2025-12-31; 362 distinct Kreisregion keys |

| CSV column | Meaning and source | Rule |
|---|---|---|
| source_version | Preserved workbook/sheet/version description | Keep beside every derived row |
| bbsr_reference_date | BBSR geographic stand | Do not overwrite with a KBA or BNetzA date |
| source_sheet_name, source_excel_row | Original worksheet lineage | Retain for reproducibility; source row is not a geographic key |
| administrative_district_code, administrative_district_name | Original KRS2025 / KRS_NAME | Codes remain strings; names are original BBSR text |
| federal_state_code, federal_state_name | Original BLD2025 / BLD_NAME | Two-digit state codes remain strings; names are original BBSR text |
| kreisregion_code, kreisregion_name | Original KKR2025 / KKR_NAME | Multiple administrative rows may share one Kreisregion; do not collapse them silently |
| settlement_type_code, settlement_type_name_de | Original KTU2025 / KTU_NAME compact four-category classification | Code domain is 1–4; differentiated five-category fields are not used |

The source workbook, response metadata, complete original sheet/column inventory,
source checksum, derived checksum, and validation evidence are recorded in
data/reference/bbsr_source_manifest.json. The raw workbook is intentionally
excluded from Git.

## Batch 13 BNetzA-to-BBSR bridge

`data/reference/bnetza_bbsr_bridge_2025.csv` and
`reference.bnetza_bbsr_district_bridge_2025` have one row per original BNetzA
state/district combination. The bridge preserves source dates, BBSR KRS and
Kreisregion identifiers, evidence references, and the Path A compatibility
status. The database table uses a unique composite BNetzA source key; BBSR
codes are VARCHAR and are deliberately not globally unique.

| Column | Meaning | Rule |
|---|---|---|
| bridge_version | Batch 13 bridge version | Keep fixed for repeat-safe deployment |
| bnetza_source_id / bnetza_reference_date | BNetzA source lineage | Current source is `bnetza_charging_2026_09_30`, dated `2026-09-30` |
| bnetza_state_name / bnetza_district_name / bnetza_admin_type | Original source geography | Grain and join key; no KBA code is used as proof |
| bbsr_reference_date / bbsr_source_version | BBSR vintage and source | `2025-12-31` geographic stand remains visible |
| bbsr_administrative_district_code / bbsr_kreisregion_code | BBSR identifiers | VARCHAR; leading zeroes retained; multiple source rows may share a Kreisregion |
| bbsr_settlement_type_code / bbsr_settlement_type_name_de | Four-category type | Populated only for 399 verified rows; NULL for Main-Kinzig and Hanau |
| geographic_compatibility_status | Path A status | 399 `VERIFIED_COMPATIBLE`, one `CONDITIONAL_VINTAGE`, one `UNRESOLVED` |
| evidence_method / evidence_source_reference / validation_notes | Provenance and safeguards | Preserve the independent Batch 12 evidence and explicit no-allocation rules |

Main-Kinzig retains its pre-change BBSR administrative/Kreisregion code as
evidence but no settlement type. Hanau has no separate BBSR 2025 row. Neither
row may inherit a type from the other.

## Batch 13.1 owner-override reference

`data/reference/bnetza_bbsr_owner_override_2026.csv` and
`reference.bnetza_bbsr_owner_override_2026` contain exactly two rows at the
original BNetzA source state/district grain. They are a versioned analytical
scenario, not an official BBSR reference.

| Column | Meaning and rule |
|---|---|
| scenario_version | Fixed owner-scenario identifier; current value is `batch13.1-2026-11-02-owner-approved-hanau-main-kinzig` |
| scenario_source_vintage | Visible BNetzA, KBA-code, and BBSR source vintages; do not collapse them into one date |
| bnetza_source_id / bnetza_reference_date | Actual normalized BNetzA source identifier and `2026-09-30` date |
| bnetza_state_name / bnetza_district_name / bnetza_admin_type | Actual source columns and source-grain identity used for the overlay join |
| geographic_code_system / geographic_code | Existing Crosswalk `kba_district_code` identifier (`KBA_DISTRICT_CODE`), `06415` or `06435`; identifier only, not BBSR proof |
| kba_reference_date | Crosswalk code snapshot date `2026-07-01`; no KBA stock is joined |
| analytical_category_code / analytical_category_name_de | Owner scenario category 1–4; only 1 for Hanau and 2 for Main-Kinzig |
| classification_method | `OWNER_APPROVED_SCENARIO` for Hanau; `HISTORICAL_BBSR_CARRY_FORWARD` for Main-Kinzig |
| official_bbsr_verification | Boolean false for both owner rows; neither is `VERIFIED_COMPATIBLE` |
| official_bbsr_2025_type | NULL for Hanau; `2` for the Main-Kinzig historical BBSR row |
| boundary_vintage / boundary_compatibility_caveat | Explicit `2026` scenario vintage and Hanau-separation caveat |
| override_provenance / population_evidence_note | Owner approval, non-official status, and Hanau population-context note |
| evidence_source_urls | Semicolon-separated evidence URLs retained with each row |
| source_audit_version / source_audit_sha256 | Batch 12 Path A lineage and immutable audit checksum |

The official `data/reference/bbsr_settlement_types_2025.csv` and the Batch 13
bridge remain separate and unchanged. The complete manifest records the CSV
checksum and the distinction between the official baseline and this scenario.

## Database inventory

The current local database is data/analytics/ev_charging.duckdb. It contains four schemas and the following objects. Counts are read-only observations from the current file.

| Schema | Object | Type | Current rows |
|---|---|---|---:|
| raw | bnetza_rows | table | 117,670 |
| raw | kba_rows | table | 61,797 |
| core | charging_equipment | table | 117,662 |
| core | charging_point | table | 211,253 |
| core | kba_state_fuel_stock | table | 378 |
| core | kba_district_ev_stock | table | 1,200 |
| core | kba_postcode_ev_stock | table | 24,586 |
| core | kba_municipality_ev_stock | table | 32,229 |
| reference | bnetza_kba_district_crosswalk_2026 | table | 401 |
| reference | bnetza_bbsr_district_bridge_2025 | table | 401 |
| analytics | charging_by_state | view | 16 state rows |
| analytics | charging_point_public | view | 211,253 joined point rows |
| analytics | kba_national_quarterly_stock | view | historical observations |
| analytics | charging_by_kba_district_2026_09_30 | view | 400 KBA district rows |
| analytics | kba_district_charging_vs_bev_2026 | view | 1,200 KBA code/date rows |
| analytics | charging_by_bbsr_district_2025 | view | 401 BNetzA source districts |
| analytics | charging_by_bbsr_type_2025 | view | 5 settlement/reporting groups |

All columns are nullable according to the current DuckDB information schema. Nullability in this document therefore describes the database definition; the quality section reports observed null or exception counts.

## SQL Server BNetzA typed separation (Batch 54)

The verified BNetzA SQL Server migration adds a lossless typed separation while
leaving existing `raw.*`, `ctl.*`, BBSR, KBA, and dashboard/export objects
unchanged. The source-coordinate grain is authoritative:
`(SourceFileId, SourceWorksheetId, SourceRowNumber)`. The Mac integration
contains the definitions and handoff evidence; no SQL Server connection or
migration execution was performed on Mac.

| Object | Grain | Important fields and rules |
|---|---|---|
| `dbo.BnetzaEquipmentObservation` | One row per approved RAW `Data` source coordinate | Source version, worksheet, row number, source identifier, source-row SHA-256, six-byte presence mask, original control reference date, and the 23 lossless equipment-position text values (`col_a`–`col_w`) |
| `dbo.BnetzaPointSlotOccurrence` | Six fixed slot rows per equipment source coordinate | Four lossless source texts for each slot (`col_x`–`col_au`), source-position ordinals 24–47, and the same lineage metadata; empty slots are retained |
| `dbo.vBnetzaPopulatedPointSlot` | Read-only classification of a point-slot occurrence | Includes a slot when any of its four texts is non-empty after trimming for classification only; stored source values are unchanged |

The migration and complete 47-position mapping are documented in
[`sql/migrations/20261207_01_create_bnetza_typed_model.sql`](../sql/migrations/20261207_01_create_bnetza_typed_model.sql)
and [`docs/bnetza-typed-model-separation.md`](bnetza-typed-model-separation.md).
The typed model keeps original text authoritative: it does not add numeric,
date, geolocation, connector, or other parsed sidecars. Equipment records,
point-slot occurrences, connector values, and physical charging equipment
remain distinct concepts.

## Raw schemas

### raw.bnetza_rows

Grain: one populated physical row from the one BNetzA worksheet, identified by source_id and excel_row. The table has source_id VARCHAR, excel_row INTEGER, and col_a through col_au VARCHAR. The generic columns preserve the workbook layout before header mapping:

- col_a through col_w: equipment-level fields from equipment ID through opening times.
- col_x through col_au: six repeated charging-point groups, each with connector types, connector power, EVSE ID, and Public Key.

The raw table includes title, legal-note, update-date, header, and equipment rows. The normalized equipment table keeps rows with Excel row number at least 12.

### raw.kba_rows

Grain: one populated physical row from any KBA worksheet and source snapshot. Columns are source_id VARCHAR, reference_date DATE, sheet_name VARCHAR, excel_row INTEGER, and col_a through col_o VARCHAR. The generic fields are deliberate: KBA worksheets use different headers and column meanings. Sheet name and source row must be retained when interpreting a value.

## Core tables

### core.charging_equipment

Grain: one BNetzA equipment record from the 2026-09-30 snapshot. Source-local identity is source_id plus excel_row; equipment_id is the source identifier.

| Column | Type | Meaning and source | Quality, relationship, and business rule |
|---|---|---|---|
| source_id | VARCHAR | Manifest source identifier | Required for source-aware joins; one current BNetzA snapshot |
| excel_row | INTEGER | Original BNetzA worksheet row | Preserves source lineage; part of equipment row identity |
| equipment_id | VARCHAR | Ladeeinrichtungs-ID | No missing or duplicate values observed in the current snapshot |
| operator_name | VARCHAR | Betreiber | Source text; may contain spelling or legal-name variation |
| display_name | VARCHAR | Map display name | Source text; not a geographic key |
| status | VARCHAR | BNetzA equipment status | Current values are In Betrieb and In Wartung; no status is silently filtered |
| equipment_type | VARCHAR | Normalladeeinrichtung or Schnellladeeinrichtung | Equipment-level classification; not a substitute for point-level power parsing |
| declared_point_count | INTEGER | BNetzA Anzahl Ladepunkte | Sums to 211,253 and reconciles to populated point rows in the current snapshot |
| equipment_nominal_power_kw | DOUBLE | BNetzA Nennleistung Ladeeinrichtung [kW] | Sum is 9,215.42 MW when aggregated from equipment rows; not delivered energy |
| commissioning_date_raw | VARCHAR | Original date/serial text | Retained for traceability |
| commissioning_date | DATE | Parsed commissioning date | Parsed from Excel serial or date text; all current rows are populated and within the snapshot range |
| street, house_number, address_addition | VARCHAR | Source address fields | Address detail; not used as a primary join key |
| postal_code | VARCHAR | Source postal code | All current equipment rows populated; codes are source text |
| city_name | VARCHAR | Source locality | Display and quality field; not the KBA district key |
| district_name | VARCHAR | BNetzA Kreis/kreisfreie Stadt | Input to the state-aware crosswalk; name normalization never replaces administrative-type checks |
| state_name | VARCHAR | BNetzA Bundesland | Sixteen distinct current values; input to the crosswalk |
| latitude, longitude | DOUBLE | Parsed source coordinates | All current rows populated; one row is outside a broad Germany bounding check and remains uncorrected |
| site_name | VARCHAR | Standortbezeichnung | Source text |
| parking_information | VARCHAR | Information zum Parkraum | Source text |
| payment_methods | VARCHAR | Bezahlsysteme | Source text; no payment KPI is currently approved |
| opening_hours, opening_weekdays, opening_times | VARCHAR | Availability and schedule text | Descriptive only; does not establish real-time availability |

### core.charging_point

Grain: one populated charging-point slot from one equipment row. Point identity for validation is source_id, equipment_excel_row, and point_number.

| Column | Type | Meaning and source | Quality, relationship, and business rule |
|---|---|---|---|
| source_id | VARCHAR | Manifest source identifier | Joins to the equipment source |
| equipment_excel_row | INTEGER | Original equipment row number | Foreign-key-like relationship to charging_equipment source_id plus excel_row |
| equipment_id | VARCHAR | Copied source equipment ID | Retained for traceability; not sufficient alone for multi-source joins |
| point_number | INTEGER | Repeated BNetzA slot number 1 through 6 | Slot number within one equipment row |
| connector_types | VARCHAR | Steckertypen text | A semicolon-separated connector description remains one point value |
| connector_power_raw | VARCHAR | Original Nennleistung Stecker text | Can contain several semicolon-separated numeric values within one point |
| connector_power_kw_single | DOUBLE | Parsed only when the raw text is a single numeric value | Null for the current multi-value strings; not the complete power-classification field |
| evse_id | VARCHAR | EVSE-ID for the slot | Source identifier; not used as the equipment foreign key |
| public_key | VARCHAR | Public Key for the slot | Preserved in core, excluded from charging_point_public |

The complete point-power classification uses connector_power_raw, splits within the point row, parses each token, and uses the maximum declared numeric value. It does not explode the point into connector rows.

### core.kba_district_ev_stock

Grain: one KBA district code and reference date from FZ 27.15. There are 400 rows for each of the three dates.

| Column | Type | Meaning and source | Quality, relationship, and business rule |
|---|---|---|---|
| source_id | VARCHAR | KBA workbook identifier | Preserves snapshot lineage |
| reference_date | DATE | 2026-01-01, 2026-04-01, or 2026-07-01 | Must be carried into every vehicle KPI |
| excel_row | INTEGER | FZ 27.15 source row | Source lineage |
| state_name | VARCHAR | KBA state label | State grouping field |
| district_code | VARCHAR | Five-digit KBA statistical registration code | Unique within each reference date; join key to the crosswalk |
| district_name | VARCHAR | KBA Zulassungsbezirk label | Display and local-snapshot validation field |
| passenger_cars | BIGINT | FZ 27.15 Anzahl insgesamt | Confirmed denominator for district BEV share |
| bev_cars | BIGINT | FZ 27.15 davon Elektro (BEV) | Registered BEV stock, not new sales |
| phev_cars | BIGINT | FZ 27.15 Plug-in-Hybrid | Registered PHEV stock |

### core.kba_state_fuel_stock

Grain: one KBA state or aggregate label, fuel category, and reference date from FZ 27.2. The current table has 378 rows: 18 labels, 7 categories, and 3 dates.

| Column | Type | Meaning and source | Quality, relationship, and business rule |
|---|---|---|---|
| source_id | VARCHAR | KBA workbook identifier | Preserves snapshot lineage |
| reference_date | DATE | KBA stock date | Must not be treated as the BNetzA date |
| excel_row | INTEGER | FZ 27.2 source row | Source lineage |
| state_name | VARCHAR | State, Deutschland, or Sonstige | Deutschland includes the KBA national total; Sonstige is not a normal federal state |
| fuel_type | VARCHAR | Benzin, Diesel, Gas insgesamt, Elektro (BEV), Hybrid insgesamt, darunter Plug-in, or Sonstige | Category is not a mutually additive vehicle table across all worksheets |
| passenger_cars | BIGINT | FZ 27.2 passenger-car count for the category | Use the precise fuel label and geography filter; do not add alternate KBA tables |

### core.kba_postcode_ev_stock

Grain: one source postcode and reference date from FZ 27.16.

Columns are source_id, reference_date, excel_row, postal_code, commercial_total_cars, commercial_bev, commercial_phev, private_total_cars, private_bev, and private_phev. Counts are BIGINT except the identifiers, which are VARCHAR. Commercial and private totals are alternative ownership breakdowns; they must not be added to an unrelated district total without a defined reconciliation.

### core.kba_municipality_ev_stock

Grain: one municipality source row and reference date from FZ 27.17. Columns are source_id, reference_date, excel_row, state_name, district_label, municipality_name, commercial_total_cars, commercial_bev, commercial_phev, private_total_cars, private_bev, private_phev, district_code, and possible_total_row.

possible_total_row flags municipality labels containing zusammen or insgesamt. It is a quality flag, not permission to sum every row. The district code is carried from the source district label and is not an independently verified spatial join.

## Analytics views

### analytics.charging_point_public

Grain: one joined charging-point slot. It exposes equipment_id, point_number, state_name, district_name, city_name, postal_code, latitude, longitude, operator_name, status, equipment_type, commissioning_date, equipment_nominal_power_kw, connector_types, connector_power_raw, and connector_power_kw_single. It intentionally does not expose public_key.

### analytics.charging_by_state

Grain: one row per current BNetzA state_name. Columns are state_name VARCHAR, equipment_rows BIGINT, declared_points HUGEINT, and populated_point_slots HUGEINT.

Batch 06 corrected the point subquery to group by `(source_id, equipment_excel_row)` and to join on both fields. The output column names, order, 16-state grain, and current metrics remain unchanged.

### reference.bnetza_kba_district_crosswalk_2026

Grain: one row per BNetzA source snapshot, state/district combination, and crosswalk version. The 401-row table preserves every CSV field and adds `bnetza_source_id` for source lineage. `kba_district_code` is VARCHAR so leading zeroes are preserved. The source-geography key is unique across `(crosswalk_version, bnetza_source_id, bnetza_state_name, bnetza_district_name)`; KBA code `07211` intentionally occurs twice for Trier and Trier-Saarburg. `mapping_status`, `mapping_method`, `verification_status`, `mapping_note`, and `evidence_url` are audit fields; provisional rows remain provisional.

### analytics.charging_by_kba_district_2026_09_30

Grain: one row per KBA district code after aggregating the BNetzA 2026-09-30 equipment and point relations. Equipment and point metrics are aggregated separately before they are combined. The view retains `bnetza_reference_date`, equipment count, populated and declared point counts, maximum-per-point power bands, percentage fields, equipment nominal power in kW and MW, and mapping-quality fields (`mapping_status`, `mapping_verification_status`, `source_geography_rows`, `provisional_mapping_rows`, and `unmapped_source_geography_rows`). `points_without_valid_power` is an explicit unknown-power count and is not silently placed in a power band.

### analytics.kba_district_charging_vs_bev_2026

Grain: one KBA district code per actual KBA stock reference date. The view joins the unique KBA-code charging result to `core.kba_district_ev_stock` by district code after charging aggregation. It exposes KBA state/district names, `kba_reference_date`, `bnetza_reference_date`, passenger-car/BEV/PHEV stock, infrastructure metrics, `bev_per_registered_charging_point`, and the geographic quality fields. The current grain is 400 codes × three dates = 1,200 rows. Infrastructure measures repeat beside each KBA date and must not be summed across dates.

### analytics.charging_by_bbsr_district_2025

Grain: one original BNetzA state/district combination. The view carries the
BNetzA infrastructure date, BBSR 2025 reference date, BBSR administrative and
Kreisregion identifiers, settlement type fields, geographic compatibility
status, provenance, equipment/point counts, maximum-per-point power bands,
nominal equipment power in kW/MW, and within-district fast/high-power shares.

Equipment metrics are aggregated from `core.charging_equipment` before points
are joined. Point metrics are aggregated from `core.charging_point` using
`source_id + equipment_excel_row + point_number`; semicolon-separated
`connector_power_raw` tokens are parsed with decimal-comma normalization and the
maximum valid value is used once per point. `unclassifiable_power_point_count`
is explicit. All equipment statuses remain included and are exposed in
`equipment_statuses_present`.

This view never joins `core.kba_district_ev_stock`, the KBA Crosswalk, BEV, or
PHEV measures. Hanau and Main-Kinzig remain visible with NULL BBSR settlement
type fields.

### analytics.charging_by_bbsr_type_2025

Grain: one settlement category. It emits codes 1–4 and `UNCLASSIFIED`.
Category fast/high-power shares are within-category percentages. The
`share_of_all_registered_charging_points_pct` field uses all 211,253 charging
points, including unclassified source districts, and
`point_share_denominator_scope` states that denominator explicitly. The view
contains no KBA vehicle-stock measures and does not calculate BEV-per-point.

### reference.bnetza_bbsr_owner_override_2026

This is the two-row owner-approved scenario reference described above. It is a
new table and does not overwrite `reference.bnetza_bbsr_district_bridge_2025`.
Its `geographic_code` values are Crosswalk identifiers for the observed
BNetzA rows; they do not turn the scenario into a KBA-to-BBSR bridge.

### analytics.charging_by_bbsr_district_2026_scenario

Grain: one original BNetzA state/district combination. The view retains the
official Batch 13 baseline category/status fields and adds the scenario
category, version, source vintage, boundary vintage, override provenance,
official-verification flag, evidence URLs, and audit hash. It has 401 rows and
zero rows with a NULL scenario category.

Charging measures are inherited from the validated Batch 13 source-aware view:
equipment rows and point rows remain separate, and each point is classified
once using the maximum valid semicolon-separated `connector_power_raw` token.
No KBA stock or BEV/PHEV measure is present.

### analytics.charging_by_bbsr_type_2026_scenario

Grain: one owner-scenario analytical category, codes 1–4. The four-row view
reports district/equipment/point counts, normal and fast points, points at
least 150/350 kW, fast/high-power shares, declared nominal equipment power,
national point share, owner-override counts, and the explicit zero
`unclassified_district_count`. Its scenario version and source-vintage fields
remain visible in every row.

### reference.bnetza_bbsr_historical_harmonization_2025

Grain: one current BNetzA 2026-09-30 source state/district component per row,
mapped to one historical BBSR 2025 administrative target. The table preserves
the infrastructure and BBSR reference dates, source/target names and codes,
raw BBSR city/county form evidence, source-component role, mapping method,
boundary-compatibility status, evidence reference, and validation notes.

Hanau and the remaining Main-Kinzig source row both target historical BBSR
`06435000` type 2. The table does not assert a 2026 BBSR type for Hanau. City
Kassel targets `06611000 Kassel, documenta-Stadt` type 1; Landkreis Kassel
targets `06633000 Kassel` type 2. The versioned unique key is
`(harmonization_version, bnetza_source_id, bnetza_state_name,
bnetza_district_name)`.

### analytics.charging_by_bbsr_district_2025_harmonized

Grain: one historical BBSR 2025 target administrative unit after aggregating
the current BNetzA source components. It exposes `source_component_count` and
`source_component_names`, `historical_boundary_basis`, mapping/evidence fields,
both source dates, equipment and charging-point measures, maximum-per-point
power bands, equipment nominal power, and status metadata. It has 400 rows from
401 source components. Hanau plus remaining Main-Kinzig is one target with 585
equipment and 991 points.

The view is charging-only. It does not read KBA vehicle stock, the KBA
Crosswalk, BEV, or PHEV measures. Source rows remain unchanged in the core
tables and original Batch 13/13.1 views.

### analytics.charging_by_bbsr_type_2025_harmonized

Grain: one historical BBSR compact settlement type, codes 1–4. It reports the
historical target count separately from the current source-component count and
reconciles to the national BNetzA totals. The target counts are 68 / 131 / 98 /
103; source components are 68 / 132 / 98 / 103 because Hanau and remaining
Main-Kinzig are two current components of one historical type-2 target. There
is no unclassified target row. National point shares use all 211,253 charging
points.

### analytics.kba_national_quarterly_stock

Grain: one retained national historical stock observation per stock_date after de-duplicating overlapping report snapshots. Columns are source_id, report_snapshot, excel_row, stock_date, passenger_bev, passenger_phev, and passenger_cars_total.

## Keys and business rules

- Preserve source_id and source row identifiers in all joins.
- Aggregate BNetzA metrics by KBA district code before joining KBA stock.
- Use district_code and reference_date together for KBA district facts.
- Treat equipment counts, populated point slots, connector-power classes, and declared equipment power as different measures.
- Treat KBA district, postcode, municipality, state, and national tables as alternative grains, not additive partitions.
- Keep the 2026-09-30 BNetzA date and KBA dates in every combined output.
- Keep BBSR `KRS` and `Kreisregion` codes as strings and do not require BBSR codes to be globally unique across BNetzA source rows.
- Treat the official Batch 13 BBSR category KPIs as descriptive measures of 399 verified-compatible BNetzA source districts; keep Main-Kinzig and Hanau in the official baseline `UNCLASSIFIED` group.
- Treat Batch 13.1 scenario category KPIs as a separate owner-approved analytical scenario. Hanau category 1 is not an official BBSR 2025/2026 classification; Main-Kinzig category 2 is a historical carry-forward with a 2026 boundary caveat; both override rows have `official_bbsr_verification = false`.
- Treat Batch 13.2 as a separate historical BBSR 2025 target-unit harmonization. It corrects Kassel city only in the new layer and combines current Hanau with remaining Main-Kinzig to historical BBSR `06435000` type 2; it is not an official 2026 Hanau classification.
- Preserve both BNetzA `2026-09-30` and BBSR `2025-12-31` dates in Batch 13.2 outputs, and retain source-component names/counts so target-unit aggregation is auditable.
- Do not join BBSR views to KBA vehicle stock or infer a BBSR type for KBA registration regions.
- Do not infer utilization, energy delivery, or causality from these tables.

## Batch 15 read-only analytical outputs

Batch 15 does not add a DuckDB table or view. It writes deterministic report
CSV files from the existing raw/core/history objects:

| Output | Grain | Important fields and rules |
|---|---|---|
| `batch15_kba_national_trends.csv` | KBA release date | National, 16-state, `Sonstige`, and 400-region passenger-car/BEV/PHEV totals; BEV/PHEV shares and changes from the preceding snapshot |
| `batch15_kba_state_metrics.csv` | State or `Sonstige` × release date | Passenger-car denominator from mutually exclusive FZ 27.2 fuel rows; BEV/PHEV stock, penetration, combined plug-in penetration, January-to-date changes, and national-growth contribution |
| `batch15_kba_district_metrics.csv` | KBA registration-region code | One row per 400-code region with January/April/July stock, same-grain penetration and national/400-region shares; January–July change and percentage growth |
| `batch15_kba_ownership_metrics.csv` | FZ 27.5 geography × release date | Commercial/private BEV/PHEV counts, observed-owner shares, published-total shares, and unallocated/unknown residuals |
| `batch15_kba_worksheet_capabilities.csv` | Source release × worksheet | Published title, raw row span, analytical grain, dimensions, subtotal behavior, coverage and aggregation suitability |

The district table retains KBA code `07211` as the single published
`TRIER-SAARBURG` registration region. It must not be split into Trier city and
Trier-Saarburg administrative units. The percentage-growth ranking flag is
true only when January BEV stock is at least 1,000; the threshold is an
exploratory stability filter and does not remove the underlying row.

The ownership output uses the actual FZ 27.5 grain. Published `zusammen` and
`Deutschland insgesamt` totals include vehicles with missing or implausible
holder-group data, so commercial plus private counts are reported separately
from the residual and are not forced to equal a complete ownership allocation.
FZ 27.16 and FZ 27.17 remain alternative postcode/municipality grains and are
not additive partitions of FZ 27.15.

## Batch 18 readiness outputs

Batch 18 does not add a DuckDB table or view. Its machine-readable readiness
assessment is:

| Output | Grain | Rule |
|---|---|---|
| `reports/batch18_kpi_readiness_register.csv` | One row per stable KPI/candidate ID | 59 rows; 19 fields; canonical publication status, exact formula, numerator/denominator, source scope, grain, dates and historical presentation treatment. |
| `reports/batch14_bbsr_district_metrics.csv` | One historical BBSR target unit | 400 rows; charging-only; BNetzA `2026-09-30` applied to BBSR stand `2025-12-31`. |
| `reports/batch14_bbsr_type_metrics.csv` | One historical BBSR type | Four rows; category totals and within-category declared-power shares. |
| `reports/batch16_state_comparison.csv` | One federal state | 16 state rows; KBA `2026-07-01` and BNetzA `2026-09-30` carried together. |
| `reports/batch15_kba_district_metrics.csv` | One KBA registration region | 400 rows with three KBA dates; no BBSR equivalence and no Trier allocation. |
| `reports/batch17_state_temporal_sensitivity.csv` | One federal state | Published September versus retrospective survivor sensitivity; not a historical July stock. |

The source relationships are not implied by shared names. State comparisons join
one pre-aggregated KBA row to one pre-aggregated BNetzA row for the 16 named
states. KBA registration-region outputs retain `07211` as one combined
Trier-Saarburg registration region. BBSR historical outputs retain source
component count/name and both source dates and contain no KBA vehicle measure.
The repeated infrastructure values in the existing combined KBA view must not
be summed across its three KBA dates.

## Batch 19 dashboard export schemas

Batch 19 writes the machine-readable dashboard extracts described in the
[`reports/batch19_dashboard_data_validation.md`](../reports/batch19_dashboard_data_validation.md).
The CSVs are outputs, not new DuckDB relations. They retain explicit dates and
grains:

| Export | Grain | Rows | Key |
|---|---|---:|---|
| `national_charging_2026_09_30.csv` | Germany × BNetzA snapshot | 1 | `geography_name` |
| `state_charging_2026_09_30.csv` | Bundesland × BNetzA snapshot | 16 | `state_name` |
| `bbsr_district_charging_2025_geography.csv` | Historical BBSR unit × BNetzA snapshot | 400 | `historical_bbsr_administrative_district_code` |
| `bbsr_type_charging_2025_geography.csv` | BBSR type × BNetzA snapshot | 4 | `bbsr_settlement_type_code` |
| `kba_state_ev_stock_2026.csv` | Bundesland × KBA date | 48 | `state_name, kba_reference_date` |
| `kba_registration_region_ev_stock_2026.csv` | KBA registration region × KBA date | 1,200 | `kba_registration_region_code, kba_reference_date` |
| `state_ev_charging_comparison_2026.csv` | Bundesland cross-source comparison | 16 | `state_name` |
| `state_temporal_sensitivity_2026.csv` | Bundesland published/survivor sensitivity | 16 | `state_name` |
| `kba_national_stock_history.csv` | National stock date | 33 | `stock_date` |

Charging exports use explicit equipment/point fields, count units, declared
equipment nominal MW and numeric percentage fields. KBA exports preserve
registration-region codes as strings, keep `Deutschland`/`Sonstige` out of
state rows, and keep PHEV as nested `darunter Plug-in` detail. The BBSR exports
include historical BBSR identifiers, source-component provenance and both
geographic/infrastructure dates; they contain no KBA vehicle fields. Blank
cells are NULLs, not zeros.

## Current web dashboard artifact

`web/public/data/dashboard.json` is a deterministic presentation artifact
generated from the ten dashboard CSV inputs. It is not a new DuckDB object,
source dataset, or independent KPI calculation layer. The browser loads its
arrays and derives the Report 04 status-only shares and percentage-point
difference in memory:

| JSON member | Grain / role | Current report use |
|---|---|---|
| `national`, `powerBands`, `equipmentStatus`, `history` | Germany snapshot, power-band/status categories, and national stock-date rows | National Summary |
| `stateCharging` | One named federal state × BNetzA `2026-09-30` snapshot | Geographic View and Fleet & Charging Regional Distribution |
| `stateComparison` | One named federal state with KBA `2026-07-01` and BNetzA `2026-09-30` fields | Geographic View and Fleet & Charging Regional Distribution |
| `districts` | One historical BBSR target unit paired with BNetzA charging metrics | District drill-down inside Geographic View |
| `urbanRural` | Four BBSR historical types paired with BNetzA charging metrics | Urban vs. Rural Charging Infrastructure |
| `evAdoption` | One named federal state × KBA reference date; 16 states × 3 dates with prepared interval and cumulative fields | Regional EV Adoption Dynamics |
| `operators` | One screened raw-operator bucket × named federal state × BNetzA snapshot date; aggregate counts only | Charging Operator Landscape |
| `meta` | Source hashes, dates, validation totals, map provenance, and quality checks | All six reports and the unnumbered quality section |
| `meta.quality` | Aggregate reconciliation, crosswalk, date, identifier and exception counts | Data Quality & Methodology |

The `districts` member reuses the validated 400-row
`bbsr_district_charging_2025_geography.csv` export. Its aggregate-safe fields
retain the historical BBSR stand `2025-12-31`, BNetzA snapshot date
`2026-09-30`, source-component count, boundary status, equipment count, point
counts, and maximum-per-point power measures. Source component names, raw
records, file paths and Public Key values are not exposed in the browser
artifact. District rows never contain KBA vehicle stock or a district BEV
ratio.

## Report 07 operator contract

The `operators` member is prepared from
`operator_charging_2026_09_30.csv` at the exact trimmed raw `Betreiber` label ×
state × date grain. The public artifact distinguishes `PUBLISHED_LABEL` from
`WITHHELD_INDIVIDUAL_LABELS`; the latter always uses the fixed label
`Withheld individual operators`. The member contains only
`operatorLabel`, `operatorPrivacyStatus`, `bnetzaReferenceDate`, `stateName`,
`equipmentCount`, `chargingPointCount`, `normalChargingPointCount`, and
`fastChargingPointCount`. It contains no row-level source identifiers or
personal operator names. Raw labels are not unique legal entities, and similar
names are not merged.

The preparation contract reconciles the operator rows to the national and
state charging contracts before writing JSON: 117,662 equipment rows, 211,253
point slots, 156,155 normal points and 55,098 fast points. Operator
concentration is calculated only against the published BNetzA register
denominators, never as total German market share.

`meta.quality` records the already validated quality evidence used by the
unnumbered page: 117,670 populated BNetzA rows, 117,662 normalized equipment
rows, 211,253 point slots, 401 mapped source geographies, 400 KBA codes, 24
provisional mappings, 1,200 KBA code/date rows, one coordinate exception, and
the shared Trier handling. These values document the current snapshot; they do
not claim complete public-charger coverage.

Report 04 sums only the 16 named state rows, keeps `Deutschland`/`Sonstige`
outside that scope, labels BEVs per point `CONTEXT_ONLY`, and derives BEV share,
charging-point share, and their percentage-point difference in the browser
without writing back to the artifact or analytical database. The former Batch
27 target/additional-point simulator is superseded and is retained only in the
historical validation record.

## Report 05 regional EV adoption contract

The `evAdoption` member is prepared from the validated
`kba_state_ev_stock_2026.csv` export and the official national rows in
`kba_national_stock_history.csv`. It contains exactly 16 named federal states
at each of the KBA reference dates `2026-01-01`, `2026-04-01`, and
`2026-07-01`. `Deutschland` and `Sonstige` are not state rows and remain
outside the state array; official Germany is retained in `history` for a
separate reconciliation display.

| Field family | Definition | Null / scope rule |
|---|---|---|
| Passenger-car, BEV and PHEV stock | KBA registered passenger-car stock, `Elektro`, and `darunter Plug-in` values | Stock is not registrations or sales; one row per state/date |
| Combined plug-in stock | `BEV stock + PHEV stock` | Derived only when both source values are present |
| BEV/PHEV change from previous | Current stock minus the immediately previous KBA snapshot | January has no previous interval and remains null |
| BEV/PHEV growth from previous | `100 × change / previous stock` | Null when the earlier stock is zero or missing |
| BEV penetration | `100 × BEV stock / passenger-car stock` | Passenger-car stock is the denominator; null when zero/missing |
| BEV penetration change | Current penetration minus previous penetration | Percentage points; null for January or missing values |
| Change from January | Current stock minus January stock | Cumulative January baseline; January is zero |
| Growth from January | `100 × change from January / January stock` | Null when the January baseline is zero/missing |
| State contribution | `100 × state BEV change / total 16-state BEV change` | Interval or January-to-July denominator; null when total change is zero/missing |

The preparation step validates the exact 16-state totals against the KBA
state-level `Deutschland`/`Sonstige` distinction and checks official Germany
history separately. The browser does not infer metrics from geometry, join
charging infrastructure, call stock changes registrations, or make demand,
adequacy, shortage, surplus, utilization, or causal claims. No DuckDB object or
new dashboard CSV schema was added for this contract.

## Historical Batch 20 semantic fact and dimension contracts

Batch 20 adds no DuckDB schema. It documents logical historical facts and
dimensions over the existing exports. The current fact grains are Germany ×
BNetzA snapshot, state × BNetzA snapshot, historical BBSR target × BNetzA
snapshot × BBSR vintage, BBSR type × the same date roles, KBA state or
registration region × KBA date, national stock date, fixed state comparison,
and fixed temporal sensitivity context.

Actual source keys remain the current fields: `state_name`,
`historical_bbsr_administrative_district_code`,
`bbsr_settlement_type_code`, `kba_registration_region_code`,
`kba_reference_date`, `stock_date`, and `bnetza_reference_date`. Candidate
surrogate keys are explicitly conceptual and have not been added to DuckDB or
the CSV exports. `core.charging_equipment` and `core.charging_point` remain
separate; equipment nominal power must be aggregated before any point-level
relationship.

See the [KPI catalog](kpi-catalog.md) and [data sources](data-sources.md) for
actual DuckDB types, attributes, vintage semantics, null rules, related facts,
cardinality, filter behavior, expected unmatched records and prohibited paths.

## Batch 21 dashboard presentation contracts

Batch 21 adds two derived CSV contracts under
`data/exports/dashboard/preparation/`. They are presentation shapes, not DuckDB
tables and not replacements for the Batch 19 exports.

| File | Grain / key | Fields and units | Derivation |
|---|---|---|---|
| `power_band_distribution_2026_09_30.csv` | one row per mutually exclusive power band; `power_band_order` | `power_band`, `bnetza_reference_date`, `charging_point_count` (point slots), `charging_point_share_pct` (percentage points) | normal = normal; fast <150 = fast - >=150; high power <350 = >=150 - >=350; ultra-fast = >=350 |
| `equipment_status_breakdown_2026_09_30.csv` | one row per published equipment status; `status_order` | `equipment_status`, `bnetza_reference_date`, `equipment_count` (equipment records), `equipment_share_pct` (percentage points) | read-only `COUNT(*)` grouped by `core.charging_equipment.status` |

The four power bands total exactly 211,253 and do not treat nested threshold
counts as independent categories. The status file contains `In Betrieb`
117,642 and `In Wartung` 20. The script and measured validation are in
[`scripts/21_prepare_dashboard_overview.py`](../scripts/21_prepare_dashboard_overview.py)
and [`reports/batch21_dashboard_overview_validation.md`](../reports/batch21_dashboard_overview_validation.md).
