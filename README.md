# Germany EV Charging Analytics

## Nationwide public-charging infrastructure versus registered electric-vehicle stock

## Repository architecture status — 2026-12-07

The repository now records three deliberately separate lanes. The SQL Server
lane contains recorded, independently validated production RAW evidence and
the bounded lossless BBSR/KBA typed stages; the current dashboard/export lane
continues to use DuckDB and deterministic CSV/JSON outputs; and the Power BI
PBIP remains a valid but empty project skeleton. These facts do not establish
an end-to-end SQL Server reporting replacement or a completed Power BI model.
The BBSR typed evidence covers 10,949 municipalities, 400 districts, and 856
regional memberships. The KBA typed closeout remains bounded by
`KBA_TECHNICAL_SEPARATION_COMPLETE`, 61,193 observations, 917,895 field
occurrences, and zero genuine mismatches. No migration or database write was
performed during this repository reconciliation. The detailed source recovery,
link classification, branch reconciliation, and remaining gates are recorded
in [`docs/repository-reconciliation-audit-20261207.md`](docs/repository-reconciliation-audit-20261207.md).

This portfolio project builds a reproducible, Germany-wide analytical foundation for comparing the published public-charging register with registered passenger-car stock. It preserves the original BNetzA, KBA, and separately versioned BBSR reference workbooks, separates charging equipment from charging points, and keeps snapshot dates visible throughout the workflow.

The current dashboard/export analytical lane is a validated local DuckDB model with a still-provisional KBA geographic layer, separate source-grain BBSR charging-only layers, the Batch 18 KPI readiness register, and validated Batch 19/21 export contracts. The parallel SQL Server lane is documented separately above and does not replace this DuckDB export path. Batch 13.2 corrects the Kassel city/county join only in its new layer and aggregates Hanau with the remaining Main-Kinzig source row; the official baseline, Trier treatment, and source dates remain preserved.

The current runnable presentation layer is a static React/TypeScript/Vite/ECharts dashboard with `#national`, `#geographic`, `#urban-rural`, `#fleet-charging`, `#ev-adoption`, and `#operators` views plus the unnumbered `#quality` Data Quality & Methodology section. The Geographic View includes a charging-only historical BBSR district drill-down without district geometry or a BEV ratio. Report 05 adds dated regional EV adoption dynamics from the validated KBA state snapshots. Report 07 adds a privacy-safe charging-operator landscape from exact raw labels at state/date grain; individual and uncertain labels are grouped under `Withheld individual operators`, and raw labels are not treated as legal entities. It reads only validated tracked exports plus a locally attributed 16-state GeoJSON asset. The shell uses the exact recolored icon under `web/public/` as its project mark; there is no image hero/banner in the active runtime. Batch 46 prepared the independent sanitized candidate at `../germany-ev-charging-analytics-release-candidate-20261105`, commit `9981819f07771440f51c67d3ab5d6b1c9423c03f`; it contains all six approved reports and the quality appendix but has not been pushed or deployed. The earlier four-route public baseline remains recorded at [the canonical dashboard URL](https://sonazariso.github.io/germany-ev-charging-dashboard/) and in [the Batch 41 release report](reports/batch41_release_verification.md).

## Why this matters

Electric-vehicle adoption and charging infrastructure are measured by different official sources, at different grains, and on different dates. A useful analysis must therefore answer both “how much infrastructure is published?” and “how many vehicles are registered?”, while avoiding common errors such as counting equipment rows as charging points, summing KBA subtotals twice, or duplicating vehicle stock for the shared Trier registration region.

## Scope

- All 16 German federal states.
- BNetzA Ladesäulenregister snapshot dated 2026-09-30.
- KBA FZ 27 snapshots dated 2026-01-01, 2026-04-01, and 2026-07-01.
- BBSR Raumgliederungen-Referenzen workbook at geographic stand 2025-12-31, reduced to the four-category Kreisreferenz.
- Complete locally downloaded source workbooks are preserved under data/raw and are not committed to Git.
- Every BNetzA equipment row and populated charging-point slot is retained in DuckDB.
- KBA worksheets, footnotes, alternate breakdowns, and source rows are retained in the raw schema.

The project does not include a BBSR-to-KBA compatibility bridge, Destatis integration, charging sessions, energy delivery, utilization, queue times, reliability, real-time availability, or causal impact analysis. The Batch 13 and Batch 13.2 BNetzA-to-BBSR layers are source-grain and charging-only; they are not KBA bridges. Batch 13.1 remains an explicitly labelled owner override, while Batch 13.2 is a historical BBSR 2025 target reconstruction and does not manufacture an official 2026 Hanau classification.

## Verified local baseline

The values below are measured from the local DuckDB file and source-aware validation queries. They are not claims about all chargers in Germany.

| Measure | Value | Reference |
|---|---:|---|
| BNetzA equipment records | 117,662 | BNetzA snapshot, 2026-09-30 |
| Populated charging-point slots | 211,253 | BNetzA snapshot, 2026-09-30 |
| Retrospective survivor equipment | 114,900 | September records commissioned on or before 2026-07-01; not July infrastructure |
| Retrospective survivor point rows | 206,365 | September point rows attached to that equipment; not a historical July snapshot |
| Post-cutoff equipment / points | 2,762 / 4,888 | Commissioned after 2026-07-01; 2.35% / 2.31% of September totals |
| Declared point count reconciled to populated slots | 211,253 = 211,253 | No equipment-level mismatch in the current snapshot |
| Declared equipment nominal power | 9,215.42 MW | Sum of equipment-level kW field |
| Normal charging points, maximum declared power <=22 kW | 156,155 | 73.92% of point slots |
| Fast charging points, maximum declared power >22 kW | 55,098 | 26.08% of point slots |
| Charging points at least 150 kW | 40,950 | 19.38% of point slots |
| Charging points at least 350 kW | 6,950 | 3.29% of point slots |
| KBA district BEV stock, July 2026 | 2,362,218 | 400 district rows |
| KBA district BEV stock growth, January to July 2026 | +330,348 (+16.26%) | Same 400-district coverage |

Power classifications use the retained connector_power_raw text, split within each point row and classified by the maximum numeric value. The current normalized connector_power_kw_single field intentionally represents only a single numeric value and is null for multi-value text; it must not be used alone for the headline power totals. KBA BEV stock is registered stock, not new sales.

The state-level KBA FZ 27.2 total labelled Deutschland is 2,365,047 BEVs for July 2026. The 2,362,218 district total is the appropriate total for the 400-code district model; the difference is retained as a reconciliation issue rather than silently absorbed.

## Technology stack

- Python and DuckDB for ingestion, validation, local analytical storage, and
  deterministic export preparation.
- React and TypeScript for the browser application.
- Vite and Apache ECharts for the static build and interactive charts.
- GitHub Pages as the owner-controlled static-hosting target; the workflow is
  manual-only and the first public deployment is verified in Batch 41.

## Power BI PBIP repository status

The repository contains a syntactically valid Power BI project skeleton at
`GermanyEVCharging.pbip`, with `GermanyEVCharging.Report` linked to
`GermanyEVCharging.SemanticModel` by the relative PBIP/Report definitions. The
current Report definition contains one blank page and the Semantic Model
definition contains no tables, columns, measures, partitions, relationships,
or data-source expressions. No complete `.pbix` file or fuller Germany PBIP
project was found in the available local search roots, so Power BI report
execution and data loading are not verified. Local `.pbi` settings/cache are
excluded from Git. No SQL Server connection, load, or execution evidence was
found; the verified analytical storage remains read-only DuckDB and the
supported runtime remains the static web dashboard. See
[`docs/powerbi-pbip-status.md`](docs/powerbi-pbip-status.md).

## Current reports and routes

The active application contains exactly six reports. Navigation is hash-based,
so each route works at the local root and at the verified public Pages project
path.

| Report | Route | Runtime inputs | Measures and definitions | Limits |
|---|---|---|---|---|
| National Summary | `/#national` | `national_charging_2026_09_30.csv`, `kba_national_stock_history.csv`, and the two `preparation/` contracts | BNetzA equipment records, populated point slots, declared equipment MW, mutually exclusive maximum-per-point power bands, equipment status, and 33-observation national BEV/PHEV stock history | BNetzA is a published register, status is a snapshot label rather than uptime, and KBA stock is registered stock rather than sales. |
| Geographic View | `/#geographic` | `state_charging_2026_09_30.csv`, `state_ev_charging_comparison_2026.csv`, and `web/public/data/germany-states.geo.json` | Sixteen-state equipment/point counts, fast share, power thresholds, passenger-car/BEV/PHEV stock, and BEV penetration (`BEV stock / passenger-car stock`) | KBA `2026-07-01` and BNetzA `2026-09-30` are 91 days apart; the map is visual geometry only; national `Deutschland` and `Sonstige` are outside the 16-state sum. |
| Urban vs. Rural Charging Infrastructure | `/#urban-rural` | `bbsr_type_charging_2025_geography.csv` plus the BBSR 2025 harmonization provenance | Four BBSR settlement-structural types, historical unit/source-component counts, charging points, fast share, and `>=150`/`>=350 kW` composition | This is charging-only historical BBSR geography paired with the BNetzA 2026-09-30 register. It does not join KBA stock or measure adequacy, demand, accessibility, utilization, availability, or causality. |
| EV Fleet & Charging Regional Distribution | `/#fleet-charging` | `state_charging_2026_09_30.csv` and `state_ev_charging_comparison_2026.csv` through the prepared JSON | 16-state BEV stock, charging points, BEV share, charging-point share, percentage-point difference, `CONTEXT_ONLY` BEVs per point, fast-point share, and BEV penetration | KBA `2026-07-01` and BNetzA `2026-09-30` are 91 days apart. Shares and ratios are descriptive only; no demand, adequacy, shortage, surplus, utilization, accessibility, reliability, energy or grid claim is made. |
| Regional EV Adoption Dynamics | `/#ev-adoption` | `kba_state_ev_stock_2026.csv` plus `kba_national_stock_history.csv` through the prepared JSON | Sixteen-state BEV/PHEV stock at January, April and July 2026; interval and January-to-July change; growth percentages; BEV penetration and percentage-point change; state contribution to 16-state BEV change; official Germany reconciliation | Registered stock is not registrations, sales, demand or causality. The 16-state scope excludes the separately retained `Sonstige` residual; official Germany is shown separately. |
| Charging Operator Landscape | `/#operators` | `operator_charging_2026_09_30.csv` through the prepared JSON | Exact trimmed raw operator label/bucket × federal state × BNetzA date; equipment and point counts; normal/fast mix; register-only shares; sortable/searchable top-ten concentration | Raw labels are not unique legal entities. Individual and uncertain identities are grouped under `Withheld individual operators`; no IDs, addresses, coordinates, EVSE IDs, Public Keys or personal operator names are public. |

The browser reads the generated `web/public/data/dashboard.json`; it does not
connect to DuckDB, raw workbooks, or an external API. Full interaction and
limitation guidance is in the [dashboard user guide](docs/web-user-guide.md).

## Publication status — Batch 41 verified on 2026-11-05

- **Public repository:** [sonazariso/germany-ev-charging-dashboard](https://github.com/sonazariso/germany-ev-charging-dashboard) is public. Its release commit is the independent zero-parent initial commit [`a04ce063b305e60d4b304efb02dc7fdaa7c84eb9`](https://github.com/sonazariso/germany-ev-charging-dashboard/commit/a04ce063b305e60d4b304efb02dc7fdaa7c84eb9), containing 46 files.
- **Deployed dashboard:** [https://sonazariso.github.io/germany-ev-charging-dashboard/](https://sonazariso.github.io/germany-ev-charging-dashboard/) is the canonical public URL for the verified earlier release. Its four published report URLs are [National](https://sonazariso.github.io/germany-ev-charging-dashboard/#national), [Geographic](https://sonazariso.github.io/germany-ev-charging-dashboard/#geographic), [Urban vs. Rural](https://sonazariso.github.io/germany-ev-charging-dashboard/#urban-rural), and [Fleet & Charging](https://sonazariso.github.io/germany-ev-charging-dashboard/#fleet-charging). The local Batch 44 `#ev-adoption` and Batch 45 `#operators` extensions are not claimed as deployed.
- **Public verification:** GitHub Actions run [42016860923](https://github.com/sonazariso/germany-ev-charging-dashboard/actions/runs/42016860923) reports `SUCCESS`. The owner confirmed that all four routes opened on Mac and iPhone; this is owner-confirmed availability, not an independent device or live functional-interaction test.
- **Release inventory:** all 34 audited screenshots and the unnecessary `icon-192.png`, `icon-512.png`, and `icon-1024.png` sizes are excluded. The four direct runtime branding files and required source notices remain in the sanitized release.
- **Pages setup:** `.github/workflows/deploy-pages.yml` remains `workflow_dispatch`-only. The successful run deployed the Pages artifact. Its Node.js/runner warnings are maintenance follow-ups, not release failures.
- **Dependency validation:** Node.js `22.23.4` and npm `10.9.9` are available.
  Batch 29 updated the development-only Vite dependency from `7.1.7` to
  `7.3.7` and its required locked `esbuild` from `0.25.12` to `0.28.2`.
  `npm audit --json` and `npm audit --omit=dev --json` now report only one
  moderate direct production `echarts@5.6.0` advisory
  ([GHSA-fgmj-fm8m-jvvx](https://github.com/advisories/GHSA-fgmj-fm8m-jvvx));
  the patched `echarts@6.1.0` is a major upgrade and remains an owner-approval
  decision. `npm ci`, check/build, root/Pages HTTP smoke tests and browser QA
  passed; `npm audit fix --force` was not run. See the
  [dependency inventory](docs/dependency-inventory.md) and [Batch 29 report](reports/batch29_dependency_security_validation.md).
- **GitHub Desktop:** the owner-controlled push, Pages settings, manual dispatch, and post-deployment URL verification are documented in [the deployment guide](docs/deployment-github-pages.md). No push, dispatch, upload, or deployment was performed.

## Architecture and data flow

~~~mermaid
flowchart LR
    A[Official BNetzA and KBA XLSX] --> B[Download manifest and SHA-256 inventory]
    A2[Official BBSR XLSX] --> B
    B --> C[Streaming workbook profiling]
    C --> D[Read-only schema inspection]
    D --> E[DuckDB raw schema]
    E --> F[DuckDB core schema]
    F --> G[Existing analytics views]
    F --> H[Read-only batch analysis runner]
    H --> I[Versioned geographic crosswalk CSV]
    I --> J[Deployed geographic reference and analytics views]
    A2 --> L[scripts/10_build_bbsr_reference.py]
    L --> M[Versioned BBSR reference CSV and provenance]
    M --> N[Batch 13 BNetzA-to-BBSR bridge]
    N --> O[Charging-only BBSR views]
    O --> P[Python export validators]
    P --> Q[Validated dashboard CSV exports]
    Q --> R[web/scripts/prepare-data.mjs]
    R --> S[web/public/data/dashboard.json]
    F --> T[React + TypeScript + ECharts]
    S --> T
    T --> U[Public GitHub Pages artifact<br/>Batch 41 verified]
~~~

The current architecture is described in [docs/architecture.md](docs/architecture.md). Batch 06 deployed the approved geographic layer to the local DuckDB file; the crosswalk itself remains provisional.

## Core analytical questions

1. How many charging equipment records and charging-point slots are present in the published BNetzA snapshot?
2. How are point-level power bands distributed across Germany and its states?
3. How has registered BEV and PHEV stock changed between the three 2026 KBA snapshots?
4. How do infrastructure counts and vehicle stock compare at state and district-registration-region level?
5. Which comparisons are supported by the source grain and dates, and which require a provisional flag?

## Current implementation status

Completed local work includes source discovery and profiling, schema inspection, lossless raw ingestion, initial core normalization, read-only validation, charging-power exploration, a 401-row BNetzA-to-KBA crosswalk, a reusable read-only batch runner, the validated Batch 06 geographic layer, the Batch 10 BBSR four-category reference build, the Batch 11 read-only compatibility audit for all 400 KBA regions, and the Batch 12 two-path BBSR compatibility investigation.

Batch 04 established the English project documentation, persistent project instructions, tracking files, safe local Git configuration, and the first local baseline commit. Batch 05 validated the pre-integration geographic model. Batch 06 deployed the approved permanent objects after a verified backup and independent validation; source workbooks and the Crosswalk CSV remained unchanged.

Batch 13 completed the approved charging-only Path A deployment: a 401-row versioned bridge, a 401-row source-grain district view, and a five-row settlement-type summary. It validated 399 verified-compatible districts, retained Main-Kinzig as a conditional-vintage unclassified row, retained Hanau as unresolved, and reconciled all national charging totals. The new layer remains separate from the existing Crosswalk and contains no KBA vehicle stock.

Batch 13.1 added a separate two-row owner-override reference, a 401-row scenario district view, and a four-row scenario category view. The scenario assigns Hanau `06415` to analytical category 1 and carries Main-Kinzig-Kreis `06435` forward as category 2. It moves the existing 585 equipment records and 991 charging points from the official baseline `UNCLASSIFIED` group into categories 1 and 2 without changing national totals. Both overrides remain explicitly non-official and are not labelled `VERIFIED_COMPATIBLE`.

Batch 13.2 independently explained the 68-versus-67 discrepancy, corrected the preserved Kassel city/county join only in a new historical layer, and deployed a versioned mapping of 401 current source components to 400 BBSR 2025 target units. Hanau and remaining Main-Kinzig are aggregated to historical BBSR `06435000` type 2; the layer reconciles to 117,662 equipment, 211,253 points, and 9,215.4173 MW. The official baseline and owner scenario remain deployed for comparison.

Batch 14 adds a read-only statistical analysis of the harmonized BBSR layer. It compares absolute infrastructure totals with within-category shares, reports unit-level distributions and weighted versus unweighted measures, identifies descriptive concentration/outlier patterns, evaluates evidence-supported versus untested explanations, and records a historical presentation-candidate review. It does not change DuckDB objects, add a BBSR/KBA vehicle-stock ratio, or claim that any share is accessibility, demand, utilization, or quality.

Batch 15 adds a read-only statistical analysis of the three local KBA FZ 27 releases dated 2026-01-01, 2026-04-01, and 2026-07-01. It reconciles national, 16-state, `Sonstige`, and 400-code registration-region stock; calculates BEV/PHEV growth and same-grain penetration; inspects FZ 27.5 ownership structure; evaluates postcode/municipality capabilities; deduplicates the national quarterly history; and produces a complete worksheet inventory. It uses no BBSR integration, no charging join, no new DuckDB KPI object, and no Trier allocation. January–July national stock growth is +16.26% for BEVs and +9.25% for PHEVs; the 400-region table contains 400 codes per snapshot.

Batch 16 adds a read-only state-level comparison of the July 2026 KBA passenger-car stock and the September 2026 BNetzA charging register. It pre-aggregates one validated vehicle row and one validated infrastructure row per federal state, reconciles all 16 states with `Deutschland`, `Sonstige`, and the 400 KBA registration-region scope, calculates date-labelled cross-source indicators, evaluates descriptive associations with a large-state sensitivity check, and produces deterministic CSV/report outputs. It does not modify DuckDB, raw workbooks, the geographic Crosswalk, or BBSR layers. The primary comparable benchmark is 2,362,218 16-state BEVs / 211,253 registered points = 11.18 BEVs per point; the published-national benchmark is kept separate because `Deutschland` includes 2,829 `Sonstige` BEVs.

Batch 17 adds a read-only temporal-validity and sensitivity analysis for those cross-source measures. It audits the real equipment-level commissioning-date field, compares the full September publication with a retrospective September-survivor cohort commissioned on or before 2026-07-01, preserves the distinction between observed and reconstructed infrastructure, evaluates state rankings/outliers and January/April fixed-denominator illustrations, and records historical publication decisions. All 117,662 commissioning values parse successfully; 2,762 equipment records and 4,888 associated point rows are post-cutoff; the survivor cohort contains 114,900 equipment records and 206,365 point rows. BEVs per point is recommended as `CONTEXT_ONLY`/secondary context, not a headline adequacy KPI. No DuckDB object, raw/reference file, Crosswalk, dependency, remote, or upload changed.

Batch 18 finalizes the publication-readiness boundary without implementing the next analytical phase. It adds a deterministic 59-row KPI readiness register, a historical-infrastructure feasibility decision (`BLOCKED` with current data), historical presentation/source-grain documentation, a question-led narrative recommendation and a decision register. The canonical statuses are `HEADLINE_READY`, `HEADLINE_READY_WITH_DATES`, `CONTEXT_ONLY`, `EXPLORATORY` and `NOT_SUPPORTED`. No DuckDB object, raw/reference file, source fingerprint, dependency, remote, upload or publication changed.

Batch 23 established the local web dashboard described in [docs/web-dashboard-design.md](docs/web-dashboard-design.md). Batch 24 carries that implementation through the approved green visual system, Pages project-path compatibility, documentation, privacy review and publication-readiness gates. Batch 25 completes the current web-only architecture and adds the `#urban-rural` view. Batch 27 adds the `#fleet-charging` Report 04 page. Batch 44 adds the local `#ev-adoption` Report 05 page from the validated KBA state export and official national history. Batch 45 adds the local `#operators` Report 07 page from the privacy-safe operator export. The app reads only validated exports from `data/exports/dashboard/` through a deterministic preparation script, renders all six reports with React/TypeScript/Vite/ECharts, includes the locally attributed 16-state GeoJSON for the Geographic View, and preserves source dates, state scope, methodology notes and selection interactions. It does not modify DuckDB, raw sources or reference data.

Batch 25 adds the third local web view, `#urban-rural`, titled “Urban vs. Rural Charging Infrastructure.” It uses the authoritative historical BBSR 2025 target-unit harmonization with the BNetzA 2026-09-30 charging register, preserves the 400-unit/401-source-component reconciliation, derives four mutually exclusive point-power bands in the frontend preparation contract, and keeps the Hanau/Main-Kinzig, Kassel and Trier boundary notes visible. The page is a descriptive charging-only comparison; it does not join KBA stock, claim adequacy, or change DuckDB, raw workbooks, reference exports or the existing executive pages.

Batch 25.1 removes the shared photographic hero/banner and its unused asset, keeps compact report titles, source-date pills and methodology notes, and tightens shared spacing so the first KPI/chart content appears earlier at 100% desktop scale. It records the Report 04 design boundary later superseded and implemented by Batch 27.1; the measured layout evidence and before/after captures are in [the Batch 25.1 visual QA report](reports/batch25_1_visual_qa.md).

Batch 27.1 supersedes the Batch 27 simulator design in [Report 04](docs/report04_fleet_charging_design.md). The compact `#fleet-charging` page now derives the 16-state baseline from the validated state contracts, shows BEV share, charging-point share and their percentage-point difference, toggles to the dated `CONTEXT_ONLY` BEVs-per-point ratio, and excludes `Deutschland` and `Sonstige`. The old simulator validation remains historical; no target input, scenario chart, proposed-addition calculation, map, BBSR vehicle join, official threshold, raw export, DuckDB object, or investment recommendation is active.

Batch 44 adds Report 05 at the local `#ev-adoption` route. It reads the existing validated `kba_state_ev_stock_2026.csv` contract and the official national history, validates 16 states × three KBA dates, derives interval and January-to-July stock changes, penetration and contribution measures, and keeps official Germany plus the `Sonstige` residual separate from the 16-state scope.

Batch 45 adds Report 07 at the local `#operators` route. It prepares the exact raw operator-label × federal-state × snapshot-date export from read-only DuckDB access, suppresses individual and uncertain labels before public generation, keeps equipment and point grains separate, and validates 117,662 equipment rows, 211,253 point slots, 16-state reconciliation, and register-only concentration. Reports 06 and 08 remain out of scope. No push, deployment, dependency upgrade or source mutation is included.

The current neutral-path preparation records are [`reports/batch19_dashboard_data_validation.md`](reports/batch19_dashboard_data_validation.md) and [`reports/batch21_dashboard_overview_validation.md`](reports/batch21_dashboard_overview_validation.md). The immutable export-version string retains its historical Batch 19 lineage for reproducibility.

Remaining analytical work includes a dated BBSR/KBA compatibility bridge, KBA-level BBSR classification, and genuine historical infrastructure-panel development. Batch 12 Path B remains at zero strict verified KBA regions; Batch 18 explicitly marks historical infrastructure-panel development blocked until multiple dated snapshots and identity/change evidence exist. The first public dashboard release is verified; its source notices, owner-confirmed route availability boundary, and maintenance items are recorded in Batch 41.

## Reproducibility

Run commands from the repository root. The source workbooks are downloaded or manually placed according to config/sources.json.

~~~bash
python3 scripts/00_storage_check.py
python3 scripts/01_download.py
python3 scripts/02_profile_xlsx.py
python3 scripts/03_inspect_schema.py
python3 scripts/10_build_bbsr_reference.py

.venv/bin/python scripts/04_build_geographic_crosswalk.py
.venv/bin/python scripts/batch_analysis.py --demo \
  --report reports/batch03_batch_runner_demo.md

# Approved Batch 06 deployment and independent validation
.venv/bin/python scripts/06_deploy_geographic_layer.py --json
.venv/bin/python scripts/06_validate_geographic_layer.py --json

# Batch 12 read-only two-path BBSR compatibility audit
.venv/bin/python scripts/12_audit_bbsr_integration_paths.py

# Batch 13 charging-only BBSR deployment and repeat-safe validation
.venv/bin/python scripts/13_deploy_bbsr_charging_layer.py --json

# Batch 13.1 owner-approved scenario: read-only preflight, then deployment
.venv/bin/python scripts/13_1_deploy_bbsr_scenario.py --dry-run --json
.venv/bin/python scripts/13_1_deploy_bbsr_scenario.py --json

# Batch 13.2 historical BBSR harmonization: audit, preflight, deployment
.venv/bin/python scripts/13_2_deploy_hanau_geographic_harmonization.py \
  --build-reference-only --json
.venv/bin/python scripts/13_2_deploy_hanau_geographic_harmonization.py \
  --dry-run --json
.venv/bin/python scripts/13_2_deploy_hanau_geographic_harmonization.py \
  --json

# Batch 14 read-only BBSR charging-pattern analysis
.venv/bin/python scripts/14_analyze_bbsr_charging_patterns.py --json

# Batch 15 read-only KBA FZ 27 EV-stock analysis
.venv/bin/python scripts/15_analyze_kba_ev_stock.py --json

# Batch 16 read-only state EV stock versus charging analysis
.venv/bin/python scripts/16_analyze_state_ev_charging_alignment.py --json

# Batch 17 read-only temporal KPI validity and cohort sensitivity analysis
.venv/bin/python scripts/17_analyze_temporal_kpi_validity.py --json

# Validated dashboard export contracts (read-only DuckDB access)
.venv/bin/python scripts/19_prepare_dashboard_data.py
.venv/bin/python scripts/21_prepare_dashboard_overview.py

# Local web dashboard (run from web/)
cd web
npm ci
npm run check
npm run build
# Choose one local server:
npm run dev -- --host 127.0.0.1
# npm run preview
~~~

The DuckDB build command is documented in [docs/reproducibility.md](docs/reproducibility.md) and must only be run when a database rebuild is explicitly approved. The Batch 06 deployment is the approved exception for the permanent geographic objects and creates an ignored local backup before modification.

## Repository structure

~~~text
config/       Official source manifest
data/raw/     Local original XLSX files; ignored by Git
data/reference/
              Curated BNetzA-to-KBA and BNetzA-to-BBSR bridge/reference CSVs
data/exports/dashboard/
              Validated neutral CSV exports and their manifest
data/profiles/
              Source inventories and validation JSON artifacts
docs/         English project documentation
reports/      Human-readable validation reports
scripts/      Download, profile, ingest, crosswalk, deployment, validation, and analysis code
sql/          DuckDB settings and reproducible deployment SQL
web/          Batch 25 React/TypeScript dashboard and deterministic data prep
              (including public/data and public/branding assets)
~~~

The local DuckDB database, virtual environment, raw workbooks, temporary files, and uncontrolled CSV exports are excluded from version control. See [.gitignore](.gitignore), [the security policy](SECURITY.md), and [the release checklist](docs/release-checklist.md).

## Documentation index

- [Project charter](docs/project-charter.md)
- [Architecture](docs/architecture.md)
- [Web dashboard architecture](docs/web-dashboard-architecture.md)
- [Web dashboard design](docs/web-dashboard-design.md)
- [Web setup and reproducibility](docs/setup.md)
- [Web user guide](docs/web-user-guide.md)
- [Regional EV adoption methodology](docs/regional-adoption-methodology.md)
- [GitHub Pages boundary](docs/github-pages.md)
- [GitHub Pages deployment guide](docs/deployment-github-pages.md)
- [Publication readiness](docs/publication-readiness.md)
- [Release checklist](docs/release-checklist.md)
- [Contributing](CONTRIBUTING.md)
- [Security](SECURITY.md)
- [KPI summary and readiness boundary](docs/kpi-summary.md)
- [Limitations](docs/limitations.md)
- [Data sources](docs/data-sources.md)
- [Attribution](docs/attribution.md)
- [License and reuse decision](docs/license-choice.md)
- [Data dictionary](docs/data-dictionary.md)
- [KPI catalog](docs/kpi-catalog.md)
- [Geographic methodology](docs/geographic-methodology.md)
- [Geographic layer design](docs/geographic-layer-design.md)
- [Data quality](docs/data-quality.md)
- [Analysis findings](docs/analysis-findings.md)
- [Reproducibility](docs/reproducibility.md)
- [Web dependency inventory](docs/dependency-inventory.md)
- [Roadmap](docs/roadmap.md)
- [Decision log](docs/decisions.md)
- [Batch 18 analytics readiness review](reports/batch18_analytics_readiness_review.md)
- [Batch 18 KPI readiness register](reports/batch18_kpi_readiness_register.csv)
- [Batch 18 historical data feasibility](reports/batch18_historical_data_feasibility.md)
- [Batch 18 readiness decisions](reports/batch18_readiness_decisions.md)
- [Batch 23 web dashboard validation](reports/batch23_web_dashboard_validation.md)
- [Batch 24 visual refinement/readiness](reports/batch24_web_visual_refinement.md)
- [Batch 24 publication prep and Pages subpath validation](reports/batch24_codex_publish_prep.md)
- [Batch 25 web-only migration validation](reports/batch25_web_only_migration_validation.md)
- [Batch 25 urban/rural dashboard validation](reports/batch25_urban_rural_dashboard_validation.md)
- [Batch 25.1 visual and interaction QA](reports/batch25_1_visual_qa.md)
- [Report 04 fleet and charging status-only contract](docs/report04_fleet_charging_design.md)
- [Batch 27 Report 04 dashboard validation](reports/batch27_fleet_charging_dashboard_validation.md)
- [Batch 27.1 Report 04 status-only validation](reports/batch27_1_fleet_charging_status_only_validation.md)
- [Batch 28 GitHub publication-readiness audit](reports/batch28_publication_readiness.md)
- [Batch 29 dependency security validation](reports/batch29_dependency_security_validation.md)
- [Batch 41 public release verification](reports/batch41_release_verification.md)
- [Batch 44 Report 05 regional EV adoption](reports/batch44_regional_ev_adoption.md)
- [Batch 45 Report 07 charging operator landscape](reports/batch45_charging_operator_landscape.md)
- [Report 07 operator landscape methodology](docs/operator-landscape-methodology.md)
- [Publication readiness](docs/publication-readiness.md)
- [GitHub Pages deployment boundary](docs/github-pages.md)
- [Release checklist](docs/release-checklist.md)
- [GitHub publication checklist](docs/github-publication-checklist.md)
- [Phase validation reports](reports/phase01_data_profile.md), [Phase 02 schema inspection](reports/phase02_schema_inspection.md), [Phase 03 DuckDB validation](reports/phase03_duckdb_validation.md), [Batch 03 crosswalk validation](reports/batch03_crosswalk_validation.md), [Batch 06 geographic deployment](reports/batch06_geographic_deployment.md), [Batch 06.1 KPI documentation audit](reports/batch06-1_kpi_documentation_audit.md), [Batch 09 BBSR feasibility](reports/batch09_bbsr_feasibility.md), [Batch 10 BBSR reference validation](reports/batch10_bbsr_reference_validation.md), [Batch 11 BBSR/KBA compatibility audit](reports/batch11_bbsr_kba_compatibility.md), [Batch 12 two-path BBSR investigation](reports/batch12_bbsr_integration_paths.md), [Batch 13 BBSR charging-only deployment](reports/batch13_bbsr_charging_deployment.md), [Batch 13.1 owner-approved scenario](reports/batch13_1_bbsr_scenario_classification.md), [Batch 13.2 historical harmonization](reports/batch13_2_hanau_geographic_harmonization.md), [Batch 14 BBSR charging analysis](reports/batch14_bbsr_charging_analysis.md), [Batch 15 KBA EV stock analysis](reports/batch15_kba_ev_stock_analysis.md), [Batch 16 state EV/charging alignment](reports/batch16_state_ev_charging_alignment.md), and [Batch 17 temporal KPI validity](reports/batch17_temporal_kpi_validity.md)

## Important limitations

- The BNetzA published register explicitly warns that it does not represent every publicly accessible charger in Germany.
- An equipment row may contain several charging points. A charging-point slot is not a connector count.
- BNetzA infrastructure is dated 2026-09-30; the latest KBA stock snapshot is dated 2026-07-01. Ratios are not contemporaneous.
- The crosswalk has 401 BNetzA combinations and 400 KBA codes because Trier city and Trier-Saarburg share code 07211. Charging metrics must be aggregated by KBA code before joining vehicle stock.
- Twenty-two aliases and the two shared Trier source mappings (24 provisional mappings total) are provisional local-snapshot mappings pending authoritative review.
- The BBSR reference uses the 2025 geographic stand and contains 400 Kreis rows / 362 Kreisregion keys. Batch 13 uses it only in a dated source-grain charging enrichment: 399 verified-compatible rows are classifiable, while Main-Kinzig is conditional-vintage and Hanau unresolved in `UNCLASSIFIED`. It is not a KBA registration-region classification; Trier city/Trier-Saarburg retain types 1 and 3 separately, and Path B remains 0 strict verified KBA regions.
- Batch 13.1 is a separate owner-approved analytical scenario, not an official BBSR 2026 publication. Hanau `06415` is category 1 by explicit owner assumption, and Main-Kinzig `06435` carries forward BBSR 2025 type 2 with the 2026 Hanau-separation caveat. The official Batch 13 five-row summary remains unchanged and available for comparison.
- Batch 13.2 is a historical BBSR 2025 target reconstruction, not an official 2026 Hanau classification. It corrects Kassel city to BBSR `06611000` type 1, combines Hanau and remaining Main-Kinzig into historical BBSR `06435000` type 2, preserves both source dates, and leaves the official Batch 13/13.1 and KBA objects unchanged.
- Batch 14 is a descriptive statistical analysis of that harmonized layer. Its category shares, weighted/unweighted comparisons, concentration measures, and outlier rankings are not accessibility, demand, utilization, quality, or causal KPIs. The report uses a 30-point minimum only as an exploratory share-ranking stability filter.
- Batch 15 is a descriptive analysis of registered stock. Its growth measures are snapshot-to-snapshot stock changes, not registrations or sales. The 400-region denominator excludes the national `Sonstige` residual; FZ 27.5 ownership totals preserve unknown/implausible holder-group residuals; FZ 27.16/27.17 contain missing cells; and the exploratory regional percentage-growth ranking excludes 23 regions below a 1,000-January-BEV baseline.
- Batch 16 compares KBA stock dated 2026-07-01 with BNetzA infrastructure dated 2026-09-30. Its BEVs-per-point, points-per-1,000-BEVs, power-mix-per-1,000-BEVs, share-gap and correlation measures are exploratory cross-snapshot descriptions, not adequacy, shortage, surplus, accessibility, utilization, demand, or causal KPIs. The primary benchmark uses the 16-state sum; the published-national benchmark includes `Sonstige` BEVs and is reported separately.
- Batch 17 confirms that all current equipment commissioning dates parse, but commissioning is equipment-level and does not provide point activation or historical availability. The published September denominator and the retrospective survivor cohort are different analytical perspectives; the latter is not actual July infrastructure. The 2.35% equipment / 2.31% point post-cutoff share produces a +2.37% national 16-state BEVs-per-point sensitivity, so the ratio remains secondary context rather than a headline adequacy KPI.
- The deployed analytics.charging_by_state view uses source_id and equipment Excel row in both the point aggregation and join. The current database still contains one BNetzA infrastructure snapshot; future multi-snapshot loads require re-running the same source-aware validations.
- No source supports utilization, sessions, energy delivered, queue times, reliability, or causality.

## Roadmap

The current roadmap is web-only: maintain the validated Python/DuckDB pipeline,
neutral dashboard exports, deterministic JSON preparation, React/ECharts QA and
the manual GitHub Pages release path. The first public dashboard release is
verified; a dated KBA-to-BBSR bridge and a genuine historical infrastructure
panel remain separate future decisions.
The current BBSR layer remains source-grain and must not be reinterpreted as
KBA integration.

Project code is covered by the existing [MIT license](LICENSE). Official source data retain the licenses and attribution requirements declared in the source manifest; redistribution of derived extracts, identifiers, coordinates, screenshots, and final publication rights require the separate review in [license-choice.md](docs/license-choice.md) and [attribution.md](docs/attribution.md).

The Batch 19 export section below records the validated neutral dashboard
contracts and the current web-only stack.

## Batch 19 validated dashboard exports

Batch 19 prepared and independently validated nine deterministic CSV extracts
under `data/exports/dashboard/`, plus the export manifest and validation report.
Batch 25 moved these files into the current dashboard export path without
changing any CSV bytes or SHA-256 values:

- National and 16-state BNetzA infrastructure at `2026-09-30`.
- Charging-only BBSR historical district/type extracts using the `2025-12-31`
  geographic stand and the 401-to-400 Batch 13.2 harmonization.
- KBA state and 400 registration-region stock at `2026-01-01`, `2026-04-01`
  and `2026-07-01`.
- The validated Batch 16 state comparison and Batch 17 temporal-sensitivity
  extracts, retaining their publication statuses and date warnings.
- The optional validated 33-observation national KBA history.

The deterministic inventory is in [`data/exports/dashboard/export_manifest.json`](data/exports/dashboard/export_manifest.json),
and measured checks are in [`reports/batch19_dashboard_data_validation.md`](reports/batch19_dashboard_data_validation.md).
This batch did not create a workbook or browser backend. State cross-source ratios remain
contextual or exploratory, BBSR remains charging-only, and the 2025 BBSR
geography must not be narrated as 2025 infrastructure.

## Batch 25 urban/rural dashboard

The local dashboard now includes `#urban-rural`, “Urban vs. Rural Charging
Infrastructure,” with the validated 400-unit/401-source-component BBSR
charging-only comparison, exclusive power-band derivation, linked selection,
limitations and exact-size visual evidence in
[`reports/batch25_urban_rural_dashboard_validation.md`](reports/batch25_urban_rural_dashboard_validation.md).
