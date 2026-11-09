# Decision log

## Batch 45 approved operator privacy and analytical grain (2026-11-09)

- Decision: Implement Report 07 locally at `/#operators` using exact trimmed
  raw BNetzA `Betreiber` label × federal state × `2026-09-30` snapshot date.
  Preserve raw labels internally; never merge corporate entities or infer unique
  legal entities from name similarity.
- Decision: Apply privacy suppression before every public extract. Publish only
  labels with an explicit organization/legal-form or institutional marker; map
  individual and uncertain labels to the fixed public bucket
  `Withheld individual operators`.
- Decision: Public operator JSON/CSV/frontend data may contain only aggregate
  bucket/state/date fields and equipment/point measures. No personal operator
  names, source IDs, point keys, addresses, coordinates, EVSE IDs, display names
  or Public Keys may appear.
- Decision: Keep equipment and point grains separate and validate the
  source-aware relationship using `source_id + equipment_excel_row`. Reconcile
  all 117,662 equipment rows and 211,253 point slots without double counting.
- Decision: Describe top-ten concentration only as a share within the published
  BNetzA register. It must never be labelled total German market share.
- Status: Approved and implemented locally. Reports 06/08, dependency changes,
  push, deployment and source/DuckDB mutation remain out of scope.
- Evidence: `scripts/22_prepare_operator_export.py`,
  `data/exports/dashboard/operator_charging_2026_09_30.csv`,
  `web/scripts/test-report07.mjs`, `web/src/pages/OperatorView.tsx`, and
  `docs/operator-landscape-methodology.md`.

## Batch 42 documentation-only release boundary (2026-11-05)

- Decision: Describe the published repository as a sanitized dashboard source
  and derived-extract snapshot, not as the complete private upstream analytics
  pipeline.
- Decision: Keep the four approved direct branding files and their exact hashes;
  continue excluding all 34 screenshots and the three unused icon sizes. Do
  not add screenshots or assets in this documentation follow-up.
- Decision: Keep the owner’s ChatGPT generation declaration separate from the
  pre-existing Adobe publish-kit/export byte-match evidence, exact file
  identity, and service terms. Do not invent missing generation history.
- Decision: Keep `echarts@5.6.0` unchanged under the accepted risk boundary
  through `2026-12-04`.
- Status: Documentation-only follow-up after `RELEASE_PUBLIC_VERIFIED`; no
  application, data, KPI, dependency, remote, push, deployment, or history
  change was made.

This log separates approved decisions, implementation details, and pending proposals. A local document entry is not an official data-source decision.

## Pending decisions

### Batch 30 ECharts advisory and v6 compatibility decision (2026-11-04)

- Evidence: The current four reports contain no ECharts series with
  type: 'lines'. Report 01 has only two numeric type: 'line' series, with an
  explicit confined tooltip formatter; Reports 02-04 use map, pie, and bar
  series with explicit formatters. The exact source evidence is recorded in
  [reports/batch30_echarts_compatibility.md](../reports/batch30_echarts_compatibility.md).
- Trial result: A disposable ECharts 6.1.0 worktree passed both audits, the
  data/type checks, root and Pages-base builds, four-route browser QA,
  representative interactions, and desktop plus narrow-layout visual
  comparison. The main dependency and application remain unchanged at ECharts
  5.6.0.
- Recommended decision A: approve a separate dependency-only ECharts 6.1.0
  follow-up after true mobile-width QA and explicit owner approval. ECharts 6
  is a major release, so the trial is evidence for approval, not permission to
  mutate main.
- Interim decision B: if A is not approved immediately, accept the remaining
  npm advisory only as a time-limited risk acceptance through 2026-12-04.
  Reassess sooner if a Lines series, user-authored data names, or an
  unformatted tooltip is introduced. Do not publish while the decision,
  licensing, history, Pages, and deployment gates remain open.
- Status: The owner-approved interim risk boundary supersedes the pending
  choice for this preflight: accept through `2026-12-04` only, with the
  Lines-series condition unchanged. This remains a time-limited risk record,
  not a dependency approval or publication approval.

## Approved decisions

### Batch 33 final publication constraints (2026-11-04)

- Decision: Accept the five documented historical local-path exposures for this
  publication review; do not rewrite Git history in this batch. Any cleanup is
  a separate backup-first project requiring its own authorization.
- Decision: Keep `echarts@5.6.0` and accept its direct moderate advisory only
  through `2026-12-04`, because the active reports do not use a vulnerable
  Lines series. Do not silently extend the date or upgrade the dependency in
  this preflight.
- Decision: Publish only files with verified redistribution rights and
  required attribution. The owner instruction does not by itself prove rights
  for the 34 retained screenshots or seven active branding files.
- Decision: Require real-device mobile QA for all four routes and independent
  desktop-hover evidence before publication. The desktop pass is recorded;
  mobile remains open.
- Decision: Push, Pages configuration, manual workflow dispatch, and live URL
  verification are authorized only after every gate passes; none was performed
  in Batch 33.
- Status: Recorded owner constraints, not a file-level rights approval or a
  deployment approval. The current release result is `RELEASE_NO_GO`.

### Batch 27.1 Report 04 status-only redesign (2026-11-04)

- Decision: Report 04 remains at `#fleet-charging` but describes observed
  regional distribution only. Remove the infrastructure expansion simulator,
  target inputs, scenario charts, proposed-addition calculations, and
  infrastructure recommendations from the active runtime.
- Decision: Keep the three 16-state KPI cards for BEV stock, charging points,
  and the weighted BEVs-per-point context ratio. Make the main chart a
  diverging bar chart of `BEV share − charging-point share` in percentage
  points, with a toggle to the existing BEVs-per-point ratio.
- Decision: Preserve the sortable, linked, keyboard-accessible 16-state table
  and add BEV share, charging-point share, and percentage-point difference.
  Keep both source dates and the no-map compact green design.
- Decision: Show one concise visible limitation and move the remaining
  methodology/data limitations into a collapsible section. Positive and
  negative differences remain descriptive composition measures; they are not
  shortage or surplus evidence.
- Reason: The validated exports support observed distribution and composition
  comparisons, but not expansion need, adequacy, demand, or investment claims.
- Status: Approved and implemented locally. The previous Batch 27 simulator
  design is superseded and retained only as historical evidence.
- Evidence: `web/src/pages/FleetChargingView.tsx`,
  `web/scripts/test-report04.mjs`,
  `docs/report04_fleet_charging_design.md`, and
  `reports/batch27_1_fleet_charging_status_only_validation.md`.

### Batch 27 Report 04 web implementation (2026-11-04)

- Decision: Implement Report 04 as one hash-routed `#fleet-charging` page with
  a 16-state regional ranking/table and a directly adjacent user-selected
  infrastructure expansion simulator. Do not add a map, hero image, oversized
  banner, BBSR vehicle join or KBA registration-region selector.
- Decision: Reuse the validated `stateComparison` and `stateCharging` arrays
  from `dashboard.json`. Derive the 16-state totals 2,362,218 BEVs and
  211,253 charging-point slots in the frontend; keep the 2,829 `Sonstige` BEVs
  outside the state scope.
- Decision: Publish BEVs per charging point only as `CONTEXT_ONLY`, retaining
  KBA `2026-07-01`, BNetzA `2026-09-30` and the 91-day gap. Do not label a
  state adequate, inadequate, underserved, in shortage or in surplus.
- Decision: Start the simulator without a target. After a valid positive input,
  calculate `CEIL(BEV stock / target)` independently for every state and
  `MAX(0, target - existing)` for additional points; sum those state results
  for the all-state scope. Invalid, empty, zero, negative, non-finite and
  numerically unsafe inputs produce no scenario output.
- Reason: The validated data supports a transparent cross-snapshot comparison
  and arithmetic scenario, but not an official infrastructure adequacy
  threshold, demand model or investment recommendation.
- Status: Historical Batch 27 implementation; superseded by Batch 27.1. The
  simulator design remains documented for traceability but is no longer an
  active Report 04 requirement. No export, DuckDB object, dependency, remote,
  upload, deployment or publication changed in Batch 27.
- Evidence: `web/src/pages/FleetChargingView.tsx`,
  `web/public/data/dashboard.json`,
  `reports/batch27_fleet_charging_dashboard_validation.md`.

### Batch 25.1 compact shell and Report 04 boundary (2026-11-04)

- Decision: Remove the shared photographic hero/banner from the active web
  shell and keep report titles, source-date pills, methodology notes, the
  approved palette, and natural document/table scrolling as the visual
  hierarchy. Record Report 04 as a design proposal only until its scope and
  evidence contract are approved.
- Reason: The hero consumed vertical space without adding analytical evidence;
  the future regional-alignment and expansion-scenario surfaces require
  explicit date, grain, mapping and hypothetical-threshold decisions first.
- Consequences: The hero asset and runtime reference are removed; no new
  Report 04 route, simulator, sufficiency threshold, or cross-source join is
  implemented in this batch. The future proposal must retain
  `CONTEXT_ONLY` ratio language, the 91-day KBA/BNetzA date gap, Trier
  aggregate-before-join treatment, and provisional mappings.
- Status: Approved and implemented locally for the shell; Report 04 remains
  `DESIGN PROPOSAL — NOT IMPLEMENTED`.
- Evidence: `docs/report04_fleet_charging_design.md`,
  `reports/batch25_1_visual_qa.md`, `web/src/App.tsx`, `web/src/styles.css`.

### Batch 25 web-only presentation stack (2026-11-04)

- Decision: The supported current presentation product is a static React/TypeScript/Vite/ECharts dashboard backed by validated tracked exports under `data/exports/dashboard/` and deployable as a GitHub Pages static artifact. Tableau design and diagnostic material remains historical archive evidence, not a current runtime dependency.
- Reason: The active deliverable is reproducible in a browser without a workbook authoring session, while historical Tableau work is retained for auditability and lineage.
- Consequences: The browser reads generated JSON only; the preparation pipeline and export contract use neutral dashboard paths; publication remains approval-gated.
- Status: Approved and implemented locally. No remote, upload, deployment or history rewrite was performed.
- Evidence: `web/`, `data/exports/dashboard/`, `docs/web-dashboard-architecture.md`, `reports/batch25_web_only_migration_validation.md`.

### Historical: Python + DuckDB + Tableau Public stack

- Decision: Use Python for ingestion/profiling, DuckDB for local analytical storage, and Tableau Public as the planned reporting layer.
- Reason: The stack is reproducible on the local macOS workflow and supports a compact dashboard extract without a continuously running database.
- Alternatives, if known: Pandas-first processing, a server database, or a cloud warehouse.
- Consequences: The repository must document Python commands, DuckDB read-only analysis, and Tableau extract constraints.
- Status: Historical approved decision; superseded as the active presentation runtime by the Batch 25 web-only decision above. Tableau was planned but not completed.
- Evidence: historical README sections, requirements-phase03.txt, current preparation scripts, `docs/tableau-*`, and `reports/batch21_tableau_overview_validation.md`.

### Full Germany coverage

- Decision: Cover all 16 federal states without arbitrary state exclusions or samples.
- Reason: State and district comparisons require national coverage.
- Consequences: Source row counts and KBA alternative grains must be reconciled rather than reduced.
- Status: Approved and implemented for the current snapshots.
- Evidence: Source profiles and phase validation reports.

### Complete raw-data preservation

- Decision: Preserve original workbooks locally and retain all populated source worksheet rows in DuckDB raw.
- Reason: Reproducibility and auditability require source detail, including footnotes and alternate KBA structures.
- Consequences: Raw data, the DuckDB database, and large exports are excluded from Git.
- Status: Approved and implemented.
- Evidence: scripts/01_download.py, scripts/02_profile_xlsx.py, scripts/03_build_duckdb.py.

### Equipment-versus-point granularity

- Decision: Keep charging equipment and charging-point slots as separate analytical grains.
- Reason: One BNetzA equipment record can represent several points; row count is not point count.
- Consequences: Equipment-level nominal power must not be multiplied by a point join; point-level power is parsed inside each point row.
- Status: Approved and implemented.
- Evidence: core table definitions and 117,662-to-211,253 reconciliation.

### No preemptive RAM or thread limits in the current workflow

- Decision: Do not introduce memory, thread, or disk limits in Batch 04 or the current read-only analysis workflow.
- Reason: The project owner explicitly prohibited adding such limits, and the current build uses DuckDB defaults.
- Consequences: sql/duckdb_initial_settings.sql remains prospective documentation and is not applied by Batch 04.
- Status: Approved boundary; prospective settings require a future decision.
- Evidence: Batch 04 scope and current build behavior.

### Geographic crosswalk approach

- Decision: Use a versioned CSV crosswalk with state-aware and administrative-type-aware matching, explicit aliases, verification status, notes, and evidence URL.
- Reason: BNetzA and KBA district labels differ and name-only matching is unsafe in collision cases.
- Consequences: The crosswalk remains auditable and provisional rows cannot be silently hidden.
- Status: Approved and implemented locally; authoritative review remains pending.
- Evidence: data/reference/bnetza_kba_district_crosswalk_2026.csv and Batch 03 report.

### Trier aggregate-before-join rule

- Decision: Aggregate BNetzA charging metrics by KBA code before joining KBA stock.
- Reason: Trier city and Trier-Saarburg both map to KBA registration code 07211.
- Consequences: A raw source-row join is prohibited for combined vehicle/infrastructure KPIs.
- Status: Approved and implemented in the crosswalk validation logic; permanent DuckDB integration is pending.
- Evidence: Batch 03 aggregate-before-join check.

### Batch 09 owner-approved geographic controls

- Decision: Keep the 22 identity- and code-supported aliases operationally provisional until sufficient code-system equivalence evidence exists.
- Reason: Row-level identity evidence does not establish a universal KBA registration-code = Destatis AGS/ARS relationship.
- Consequences: The 22 aliases remain visibly provisional in the Crosswalk and deployed reference table; no status promotion occurs in Batch 09.
- Status: Approved owner control; documented and unchanged.

- Decision: Use the combined dashboard label **Trier / Trier-Saarburg (gemeinsamer Zulassungsbezirk)** for the shared KBA registration region.
- Reason: KBA FZ 27.15 reports one combined registration row while Destatis and BBSR retain separate administrative rows.
- Consequences: The label must not imply that the KBA stock belongs to either administrative unit alone.
- Status: Approved owner control; display guidance only, with no current view change.

- Decision: Never allocate the shared Trier KBA vehicle stock between Trier city and Trier-Saarburg without a separately approved, defensible allocation method.
- Reason: The available sources provide combined registration-region stock but no validated city/county allocation.
- Consequences: Aggregate charging to KBA code `07211`, join stock once, and retain a mixed/unresolved treatment for future BBSR category rollups.
- Status: Approved owner control; implemented in the existing aggregate-before-join rule.

- Decision: Document geographic boundary-vintage limitations for historical and cross-source comparisons.
- Reason: BNetzA, KBA, Destatis, and BBSR use dated products and do not necessarily share the same effective boundary vintage.
- Consequences: Every future geographic comparison must retain source dates, classification vintage, and incompatibility flags; historical trends require an explicit compatibility check.
- Status: Approved owner control; Batch 09 adds the BBSR/Hanau vintage note.

### Batch 09 research-only scope

- Decision: Conduct the BBSR feasibility assessment as research and documentation only.
- Reason: The owner did not authorize BBSR ingestion, database modification, Crosswalk changes, or KPI changes in this batch.
- Consequences: The official BBSR reference workbook was inspected in temporary storage only; no BBSR object or analytical value was added to the project.
- Status: Approved and completed in Batch 09.

### Batch 10 separate BBSR reference scope

- Decision: Acquire the latest suitable official BBSR reference workbook and build a versioned local four-category Kreis reference outside DuckDB and the existing BNetzA-to-KBA Crosswalk.
- Reason: The owner approved a reproducible BBSR reference while explicitly excluding complete INKAR, KBA classification, shared Trier allocation, KPI changes, and database changes.
- Consequences: The 2025 geographic stand is preserved at one row per BBSR KRS2025 administrative Kreis row, with Kreisregion relationships, source version, reference date, source lineage, and checksums visible. The raw workbook remains ignored by Git.
- Status: Approved and implemented in Batch 10. BBSR-to-KBA compatibility and mixed/unresolved KBA treatment remained pending until the separately approved Batch 13 source-grain charging-only layer.
- Evidence: scripts/10_build_bbsr_reference.py, data/reference/bbsr_settlement_types_2025.csv, data/reference/bbsr_source_manifest.json, and reports/batch10_bbsr_reference_validation.md.

### Batch 11 non-operational BBSR–KBA compatibility audit

- Decision: Keep BBSR-to-KBA compatibility findings in a read-only audit output and do not promote them to the operational Crosswalk or DuckDB.
- Reason: The available evidence contains BBSR administrative/Kreisregion keys, KBA registration-region keys, local BNetzA-to-KBA identity evidence, and source vintages, but no authoritative dated KBA-to-BBSR boundary bridge.
- Consequences: The 400 KBA regions remain visible with explicit audit statuses. The strict result is 0 `EXACT`, 0 `HOMOGENEOUS_COMPOSITE`, 1 `MIXED` for Trier, 2 `VINTAGE_CONFLICT` for Hanau/Main-Kinzig, 397 `UNRESOLVED`, and 0 `CONFLICTING`. Prefix intersections remain diagnostic only.
- Status: Approved for Batch 11 audit scope; operational integration remains **NOT IMPLEMENTED** and requires new owner approval.
- Evidence: scripts/11_audit_bbsr_kba_compatibility.py, reports/batch11_bbsr_kba_compatibility.md, and reports/batch11_bbsr_kba_compatibility_audit.csv.

- Decision: Preserve full KBA denominators and aggregate-before-join treatment while reporting compatibility coverage.
- Reason: Unresolved regions must remain visible, infrastructure is unique at KBA-code grain, and shared Trier stock must not be duplicated or allocated.
- Consequences: Coverage reconciles to 400 KBA regions, 211,253 charging points, and 2,362,218 July BEVs. The result is an audit of classification readiness, not a BBSR KPI.
- Status: Applied in the Batch 11 audit only; no analytical view or KPI formula changed.

### Batch 12 two-path BBSR integration investigation

- Decision: Keep the BNetzA administrative charging path and the KBA registration path separate; do not promote either audit output to the operational Crosswalk or DuckDB.
- Reason: Path A has a usable source-grain identity assessment for 399 rows but still has a 2025/2026 vintage boundary and Hanau gap. Path B has no verified universal, dated KBA-to-administration-to-BBSR bridge and remains strictly unverified for all 400 KBA regions.
- Consequences: Path A is **CONDITIONAL GO** only for a separately labelled, charging-only descriptive enrichment at BNetzA source geography. Path B is **NO-GO** for production BBSR assignment or BBSR-based BEV ratios. Hanau remains unresolved in Path A, Main-Kinzig remains conditional, and KBA `07211` remains mixed with no Trier stock allocation.
- Status: Approved and completed within the Batch 12 read-only investigation scope; any future implementation requires a new owner decision.
- Evidence: [`reports/batch12_bbsr_integration_paths.md`](../reports/batch12_bbsr_integration_paths.md), [`scripts/12_audit_bbsr_integration_paths.py`](../scripts/12_audit_bbsr_integration_paths.py), and the non-operational CSV output.

- Decision: Preserve full denominators and source dates for both Batch 12 paths.
- Reason: Coverage must not be increased by dropping unresolved source districts, assigning a prefix candidate as a code-system bridge, duplicating KBA infrastructure across stock dates, or allocating shared Trier stock.
- Consequences: Path A reports 399 verified rows covering 117,077 equipment records and 210,262 points; Path B reports 0 strict verified regions, points, or July BEVs and retains 397 unresolved regions plus the mixed/vintage exceptions.
- Status: Applied in the Batch 12 audit only; no KPI definition or analytical value changed.

### Batch 13 BBSR charging-only analytics deployment

- Decision: Deploy a separate, versioned BNetzA-to-BBSR bridge and charging-only analytics layer at the original BNetzA state/district grain.
- Reason: Batch 12 Path A independently supports 399 source-grain identities, while Main-Kinzig has a boundary-vintage condition and Hanau is absent from the BBSR 2025 reference. Charging-only analysis does not require a KBA vehicle-stock denominator.
- Consequences: `reference.bnetza_bbsr_district_bridge_2025` has 401 rows; `analytics.charging_by_bbsr_district_2025` has 401 rows; `analytics.charging_by_bbsr_type_2025` has four categories plus `UNCLASSIFIED`. Main-Kinzig and Hanau remain unclassified for category KPIs.
- Controls: Do not modify the KBA Crosswalk, assign BBSR to KBA registration regions, join BEV/PHEV stock, or allocate Trier stock. Keep BNetzA/BBSR dates, status, evidence, and unclassified rows visible.
- Status: Approved and implemented locally after a verified ignored backup, transaction validation, independent read-only checks, and repeat execution.
- Evidence: [`sql/13_bbsr_charging_layer.sql`](../sql/13_bbsr_charging_layer.sql), [`scripts/13_deploy_bbsr_charging_layer.py`](../scripts/13_deploy_bbsr_charging_layer.py), bridge CSV/manifest, and [`reports/batch13_bbsr_charging_deployment.md`](../reports/batch13_bbsr_charging_deployment.md).

### Batch 13.1 owner-approved 2026 BBSR-like scenario

- Decision: Add a separate, versioned owner-override reference and charging-only scenario for Hanau `06415` → category 1 and Main-Kinzig-Kreis `06435` → category 2.
- Reason: The owner approved an analytical scenario for the 2026 boundary context while requiring the official BBSR 2025 baseline to remain unchanged and Hanau's category 1 to remain explicitly non-official.
- Controls: Use the actual BNetzA source identity and existing Crosswalk `kba_district_code` as an identifier only. Set `classification_method` to `OWNER_APPROVED_SCENARIO` for Hanau and `HISTORICAL_BBSR_CARRY_FORWARD` for Main-Kinzig. Keep `official_bbsr_verification = false` for both; expose scenario version, source vintage, boundary vintage, caveat, provenance, evidence URLs, and audit hash.
- Consequences: `reference.bnetza_bbsr_owner_override_2026` has exactly two rows; the scenario district view has 401 rows; the scenario type view has four rows with zero unclassified districts. The official five-row `analytics.charging_by_bbsr_type_2025` summary remains available and unchanged. National charging totals remain 117,662 equipment, 211,253 points, and 9,215.4173 MW.
- Evidence: [`data/reference/bnetza_bbsr_owner_override_2026.csv`](../data/reference/bnetza_bbsr_owner_override_2026.csv), [`sql/13_1_bbsr_scenario.sql`](../sql/13_1_bbsr_scenario.sql), [`scripts/13_1_deploy_bbsr_scenario.py`](../scripts/13_1_deploy_bbsr_scenario.py), and [`reports/batch13_1_bbsr_scenario_classification.md`](../reports/batch13_1_bbsr_scenario_classification.md).

### Batch 13.2 historical BBSR boundary harmonization

- Decision: Add a separate, versioned historical BBSR target-unit layer after independently auditing the BBSR 68-versus-67 discrepancy; preserve the official Batch 13 bridge/views and the Batch 13.1 owner scenario unchanged.
- Reason: Strict anti-joins identify an existing Kassel city/county join error plus the expected Hanau vintage difference. The official Hessian boundary law supports reconstructing the pre-2026 Main-Kinzig target as Hanau plus the remaining Main-Kinzig component.
- Controls: Use raw BBSR `SLK2025` to distinguish city and county, correct Kassel only in the new layer, aggregate Hanau and remaining Main-Kinzig to historical BBSR `06435000` type 2, retain both source dates, and do not claim an official 2026 Hanau BBSR type. Do not use KBA codes as BBSR assignment proof, join vehicle stock, allocate Trier stock, or change the Crosswalk.
- Consequences: 401 BNetzA source components map to 400 historical BBSR target units with type counts 68 / 131 / 98 / 103. National charging totals remain 117,662 equipment, 211,253 points, and 9,215.4173 MW; the Hanau/Main-Kinzig target is 585 equipment and 991 points.
- Status: Approved and implemented locally after a verified ignored backup, transactional deployment, protected-object snapshots, read-only validation, and repeat-safe execution.
- Evidence: [`sql/13_2_hanau_geographic_harmonization.sql`](../sql/13_2_hanau_geographic_harmonization.sql), [`scripts/13_2_deploy_hanau_geographic_harmonization.py`](../scripts/13_2_deploy_hanau_geographic_harmonization.py), versioned reference CSV/manifest, and [`reports/batch13_2_hanau_geographic_harmonization.md`](../reports/batch13_2_hanau_geographic_harmonization.md).

### Batch 06 permanent geographic layer deployment

- Decision: Deploy the approved geographic reference table and two snapshot-specific analytics views to the existing DuckDB file, and correct `analytics.charging_by_state` to use `(source_id, excel_row)` for point aggregation and joins.
- Reason: The Batch 05 read-only validation established the required grains, power-band parser, mapping flags, and aggregate-before-join rule; Batch 06 approval authorized the permanent local implementation.
- Consequences: The reference table preserves all 401 CSV rows and 24 provisional mappings; charging metrics are unique at 400 KBA codes; combined rows retain the BNetzA date and actual KBA stock date; infrastructure values repeat across KBA dates and must not be summed.
- Backup and rollback: Create and independently validate a timestamped ignored backup before database modification; apply the deployment in one transaction; use the verified backup or an approved object-level rollback if restoration is needed.
- Status: Approved and implemented locally in Batch 06. No source workbook or Crosswalk CSV was modified.
- Evidence: `sql/06_geographic_layer.sql`, `scripts/06_deploy_geographic_layer.py`, `scripts/06_validate_geographic_layer.py`, and `reports/batch06_geographic_deployment.md`.

### No premature causal conclusions

- Decision: Treat vehicle-stock growth and infrastructure mix as descriptive comparisons, not causal evidence.
- Reason: The data are snapshots with different dates, incomplete published infrastructure coverage, and no demand or utilization measures.
- Consequences: Combined KPIs are provisional and findings avoid causal language.
- Status: Approved and applied in the KPI catalog and findings.

### Local-first Git workflow

- Decision: Initialize and use Git locally before any publication.
- Reason: Review and history should be established without exposing raw data or incomplete artifacts.
- Consequences: No remote is configured and no push or upload occurs in Batch 04.
- Status: Approved and implemented.

### No GitHub publication until project completion

- Decision: Do not create, modify, or push to a GitHub repository until final review and explicit approval.
- Reason: Licensing, raw-data exclusion, dashboard, and quality checks are incomplete.
- Consequences: The current baseline is local-only.
- Status: Approved and active.

## Implementation details, not new approvals

- DuckDB schemas are raw, core, and analytics.
- The current source-local equipment key is source_id plus Excel row.
- The read-only Batch Analysis Runner accepts named SELECT or WITH queries and can read the crosswalk CSV as a query-scoped relation.
- Current generated reports retain source reference dates and validation results.
- Batch 07 evidence review: 22 of the 24 provisional mappings are independently supported at the row/entity level; the two Trier rows are partially supported as one KBA registration region; no row identity is unresolved. This is an evidence classification, not approval to change operational statuses. Destatis AGS/ARS keys and KBA registration-region keys remain distinct concepts.
- Batch 07 confirmed that the July 2026 KBA FZ 27.15 value of 7,869 BEVs belongs to the combined `07211 TRIER-SAARBURG` row. A common registration authority does not justify splitting that stock between the two administrative units.
- Batch 08 refined the evidence classification: all 22 aliases have direct row-level five-digit key evidence, but no universal KBA-to-AGS/ARS equivalence was found; the two Trier rows remain entity-level combined-region evidence. All 24 operational statuses remain provisional.
- Batch 08 confirmed that the 2026-09-30 BNetzA source and all three local 2026 FZ 27.15 snapshots represent Hanau (`06415`) and Main-Kinzig-Kreis (`06435`) separately. The current 400-code model is defensible as a KBA registration-region model, while historical boundary compatibility remains unmeasured.

## Pending proposals

- Approve whether the 22 row/entity-supported aliases may move out of the operational provisional status; retain the two Trier rows as a combined KBA registration region unless direct allocation evidence is found.
- Replace or supplement the provisional crosswalk with an authoritative KBA-to-administrative reference that explicitly identifies the code system and effective date.
- Decide whether a dated historical-boundary compatibility note and additional pre-2026 KBA snapshots are required before publishing any historical or cross-product regional trend.
- Keep the deployed source-aware `analytics.charging_by_state` definition before any multi-snapshot loading.
- Approve a reusable point-power parser/view.
- Keep the Batch 13 source-grain BBSR category KPIs descriptive; approve any future BBSR-to-KBA bridge or reuse of archived presentation specifications separately.
- Decide whether a post-2026 BBSR reference is required before any Hanau/Main-Kinzig category comparison; do not inherit Main-Kinzig type 2 for Hanau without authoritative evidence.
- Decide whether to commission a product-specific, dated KBA-to-AGS/ARS/KRS bridge investigation; do not approve a universal five-digit prefix rule.
- Reaffirm that KBA `07211` remains the combined Trier/Trier-Saarburg display region and that its 7,869 July BEVs are not allocated between BBSR rows.
- Decide whether historical KBA snapshots are required before publishing pre-2026 or cross-vintage regional trends.
- Approve any new source download, future KBA-level DuckDB object, or new presentation technology separately; no KBA–BBSR integration is authorized by Batch 13.
- Complete source-data redistribution and final public-extract licensing review.

## Batch 14 decision: use the harmonized layer for descriptive BBSR analysis

- Decision: Use only `analytics.charging_by_bbsr_district_2025_harmonized`
  and its four-category summary as the primary Batch 14 analytical baseline.
- Reason: Batch 13.2 is the validated layer that resolves the historical
  Hanau/Main-Kinzig target and the Kassel city/county identity while preserving
  source-component provenance.
- Controls: Keep BNetzA `2026-09-30` and BBSR `2025-12-31` visible; preserve
  `fast >22 kW`, `>=150 kW`, and `>=350 kW` as nested declared-power measures;
  do not use KBA stock or create a BBSR/KBA ratio.
- Decision: Treat category shares, distributions, weighted/unweighted
  comparisons, and concentration rankings as descriptive. Do not call them
  access, demand, quality, utilization, or causal KPIs.
- Decision: Use a 30-point minimum only as an exploratory stability filter for
  share-based outlier rankings. It is not an official statistical standard.
- Consequence: Batch 14 creates a read-only analyzer, report, and diagnostic
  CSVs only. No DuckDB view, table, mapping, source file, or official KPI
  deployment changes.
- Status: Approved and applied for Batch 14; any Tableau deployment still
  requires separate approval.

## Batch 15 — KBA stock analysis decisions (2026-11-03)

- Decision: Use the existing KBA FZ 27.2, FZ 27.5, FZ 27.9, FZ 27.15, FZ
  27.16 and FZ 27.17 objects at their actual published grains; inventory all 20
  worksheets in each of the three local 2026 releases.
- Decision: Keep national `Deutschland`, the 16 named states, `Sonstige`, and
  the 400 KBA registration-region table as separate reporting scopes. Validate
  their residuals explicitly rather than forcing every breakdown to sum at one
  grain.
- Decision: Use mutually exclusive FZ 27.2 fuel rows for passenger-car
  denominators. Do not add `darunter Plug-in` to `Hybrid insgesamt`.
- Decision: Treat BEV/PHEV stock changes as descriptive snapshot changes, not
  sales, registrations, charging demand, utilization, or causal measures.
- Decision: Preserve commercial/private ownership residuals from FZ 27.5 and
  report owner composition only at the published state/residual/national grain;
  do not infer district ownership.
- Decision: Use January BEV stock >=1,000 as an exploratory stability threshold
  for percentage-growth ranking and disclose all excluded regions.
- Decision: Keep KBA `07211 TRIER-SAARBURG` as one registration region and do
  not allocate stock to Trier city or Trier-Saarburg administrative units.
- Consequence: Batch 15 creates one read-only analyzer, one report and five
  diagnostic CSVs. It does not change DuckDB, raw workbooks, references,
  Crosswalks, BBSR objects, charging objects or official KPI deployment.
- Status: Approved and applied for Batch 15; any dated KBA/BBSR bridge,
  cross-source vehicle/charging ratio, Tableau deployment or new source remains
  separately approval-gated.

## Batch 16 — state EV stock and charging alignment decisions (2026-11-03)

- Decision: Use the existing KBA FZ 27.2 July 2026 state-fuel table and the
  existing source-aware BNetzA state/infrastructure objects for a read-only
  16-state comparison. No new DuckDB table, view or permanent KPI object is
  authorized.
- Decision: Calculate one KBA vehicle row and one BNetzA charging row per
  federal state before joining. Keep equipment-grain nominal power and
  point-grain power bands separate; do not join raw equipment, raw points and
  KBA fuel rows together.
- Decision: Reconstruct total passenger cars from the six mutually exclusive
  FZ 27.2 fuel rows. Use `darunter Plug-in` for PHEV only and never add it to
  `Hybrid insgesamt`.
- Decision: Keep published `Deutschland`, the 16-state sum, `Sonstige`, the
  400 KBA registration-region sum and BNetzA's 16-state infrastructure scope
  separate. The primary benchmark is 2,362,218 16-state BEVs / 211,253 points
  = 11.18 BEVs per point; the national benchmark includes 2,829 `Sonstige`
  BEVs and is reported separately.
- Decision: Carry both snapshot dates on every cross-source output. Treat
  BEVs per point, points per 1,000 BEVs, fast/HPC points per 1,000 BEVs and
  BEV-share-minus-point-share as exploratory descriptive indicators, not
  adequacy, shortage, surplus, accessibility, utilization or causal KPIs.
- Decision: Report Pearson and Spearman associations only as descriptive
  16-state diagnostics, include a three-largest-state sensitivity check, and
  do not make significance or causal claims.
- Consequence: Batch 16 creates one analyzer, one Markdown report and three
  deterministic CSV diagnostics. It does not modify DuckDB, raw workbooks, the
  Crosswalk, BBSR layers, dependencies or Tableau assets.
- Status: Approved and applied for Batch 16; any same-date infrastructure
  panel, geographic bridge, Tableau deployment or new source remains
  separately approval-gated.

## Batch 17 — temporal validity and cohort sensitivity decisions (2026-11-03)

- Decision: Use the existing BNetzA snapshot dated `2026-09-30` and KBA FZ
  27.2 stock snapshots dated `2026-01-01`, `2026-04-01` and `2026-07-01` as
  separate source vintages. Use July stock for the primary comparison and keep
  the 91-day date separation visible.
- Decision: Treat `core.charging_equipment.commissioning_date` as an
  equipment-level source field only. Preserve `commissioning_date_raw`; do not
  rename it as point activation, publication date, opening date or verified
  operational availability. The point table has no activation-date field.
- Decision: Define the published full-register perspective as
  **CROSS-SNAPSHOT DESCRIPTIVE COMPARISON** and the date-cutoff perspective as
  **RETROSPECTIVE SEPTEMBER-SURVIVOR COHORT — NOT ACTUAL JULY
  INFRASTRUCTURE**. Select equipment commissioned on or before `2026-07-01`
  inclusively and retain its currently reported September point rows.
- Decision: Keep all equipment statuses, including the 20 `In Wartung` rows,
  in the published and survivor audit. Do not filter status to infer July
  availability.
- Decision: Continue using source-aware equipment-to-point keys and maximum
  valid connector-power token per point. Do not count connectors as points or
  multiply nominal equipment power by point rows.
- Decision: Keep KBA `Deutschland`, the 16-state sum, `Sonstige` and the 400
  KBA registration-region total separate. Do not double-count national and
  state rows, and do not add September infrastructure to January or April as
  observed historical infrastructure.
- Decision: Classify BEVs per registered point and its inverse as
  `CONTEXT_ONLY` secondary context, not a headline adequacy KPI. Classify
  fast/HPC ratios, share gaps, rank comparisons and state correlations as
  `EXPLORATORY_SENSITIVITY`; classify adequacy, shortage and surplus as
  `NOT_SUPPORTED`.
- Consequence: Batch 17 creates one read-only analyzer, one report and four
  deterministic CSV diagnostics. It does not create or modify DuckDB objects,
  source workbooks, references, the Crosswalk, dependencies, Tableau assets,
  remotes or published outputs.
- Status: Approved and applied for Batch 17. A historical infrastructure panel,
  activation/retirement semantics, demand, availability, Tableau deployment or
  Batch 18 remains separately approval-gated.

## Batch 18 — analytics readiness and KPI publication decisions (2026-11-03)

Batch 18's complete register is in
[`reports/batch18_readiness_decisions.md`](../reports/batch18_readiness_decisions.md).
The following decisions are the concise project-log form:

- Decision: Use `HEADLINE_READY`, `HEADLINE_READY_WITH_DATES`, `CONTEXT_ONLY`,
  `EXPLORATORY` and `NOT_SUPPORTED` as the canonical publication statuses.
  The deterministic 59-row register in
  [`reports/batch18_kpi_readiness_register.csv`](../reports/batch18_kpi_readiness_register.csv)
  is authoritative for current status.
- Decision: Publish core BNetzA counts/power composition, same-grain KBA stock
  and penetration, KBA stock changes, the national KBA stock history and
  charging-only historical BBSR composition only with their source dates,
  grain and vintage controls.
- Decision: Keep BEVs per registered point and its inverse `CONTEXT_ONLY`;
  keep temporal survivor metrics and power-normalized cross-source metrics
  `EXPLORATORY`; keep adequacy, shortage, surplus, utilization and demand
  claims `NOT_SUPPORTED`.
- Decision: Treat 16-state comparisons as the supported common cross-source
  grain. Keep KBA registration regions, BBSR historical targets and BNetzA
  source geography separate; do not create a KBA-to-BBSR vehicle join or
  allocate Trier `07211` stock.
- Decision: Mark genuine historical infrastructure-panel development
  `BLOCKED` with current data. Commissioning dates support a cohort profile and
  sensitivity only; they do not reconstruct observed historical stock.
- Historical recommendation: a five-page presentation narrative was outlined
  around the published register, geographic composition, registered EV stock,
  cross-source context, and methods/limitations. Batch 25 superseded that
  delivery concept with the web dashboard, and Batch 27 extended it to the
  active four-report product; ownership, historical evolution, BBSR vehicle
  ratios, and adequacy scorecards remain outside the current product.
- Consequence: Batch 18 adds readiness reports and documentation only. It does
  not create dashboards, extracts, DuckDB objects, source files, new datasets,
  remotes or publication outputs.
- Status: Batch 18 review complete; all implementation recommendations remain
  owner-approval gated for Batch 19.

## Batch 19 — Tableau data-preparation decisions (2026-11-03)

- Decision: Prepare separate deterministic CSV extracts for national/state
  BNetzA infrastructure, charging-only historical BBSR geography, KBA state and
  registration-region stock, the validated state comparison, temporal
  sensitivity and the validated national KBA history.
- Decision: Use `analytics.charging_by_state` only after confirming its
  source-aware `(source_id, equipment_excel_row)` point pre-aggregation;
  independently reconcile state measures to national totals without altering
  the existing view.
- Decision: Use the Batch 13.2 historical BBSR layer as the official charging-
  only export baseline. Do not use the owner-approved Hanau scenario, join KBA
  stock to BBSR, allocate Trier `07211`, or describe BBSR 2025 geography as
  2025 infrastructure.
- Decision: Preserve the existing KPI publication statuses. BEVs per point is
  `CONTEXT_ONLY`; power-normalized and share-gap comparisons are
  `EXPLORATORY_SENSITIVITY`; the temporal survivor cohort is exploratory and
  not actual July infrastructure; adequacy/shortage/surplus remains
  `NOT_SUPPORTED`.
- Decision: Keep national, state, historical BBSR and KBA registration-region
  sources separate in Tableau unless a relationship at the documented grain is
  explicitly reviewed. Do not sum national and state aggregates or precomputed
  percentage fields.
- Consequence: Batch 19 creates no Tableau workbook, extract in Tableau's
  proprietary format, DuckDB object, source/reference modification, download,
  remote, upload or publication. A separate owner-approved implementation
  batch is required for dashboard construction.

## Batch 20 — Tableau semantic architecture (2026-11-03)

- Decision: Select separate Tableau data sources backed by the nine validated
  Batch 19 CSV exports for the initial implementation. Treat the files as
  subject facts, not as nine tables that must be joined.
- Decision: Model the logical facts at their existing grains: national/state
  charging, historical BBSR target/type charging, KBA state/registration-region
  stock, national KBA history, fixed state comparison, and temporal sensitivity.
- Decision: Share `DimState` only where the state grain and source-date context
  are explicit. Keep BNetzA snapshot dates, KBA stock dates, BBSR geographic
  vintage, and commissioning/cohort dates as separate roles.
- Decision: Keep the national aggregate standalone, do not join BBSR 400 units
  to KBA 400 regions, do not allocate `07211`, and do not join the pre-combined
  comparison or temporal facts back to their component facts.
- Decision: Reject the multi-fact relationship model for the first
  implementation because it adds repeated-measure, date-propagation and
  maintenance risks without a required analytical benefit. Reconsider it only
  after versioned shared dimensions and relationship tests exist.
- Consequence: Batch 20 creates design documentation, validation evidence and
  a complete 59-KPI mapping only. No Tableau asset, physical mart, DuckDB
  object, export, source, remote or publication is created.

## Batch 21 — approved two-page Tableau executive overview preparation (2026-11-03)

- Decision: Implement only the two approved pages, `01 — National Summary` and
  `02 — Geographic View`, over the validated Batch 19 exports and two small
  deterministic presentation CSVs.
- Decision: Use separate Tableau data sources for national charging, power
  bands, national KBA history, equipment status, state charging and the fixed
  state comparison. Do not add unapproved Fact-to-Fact relationships.
- Decision: Derive the four charging slices as normal, fast-but-below-150,
  high-power-below-350 and ultra-fast so the donut and bar chart total exactly
  211,253 points. Keep `In Wartung` 20 visible in the status worksheet.
- Decision: Use the national KBA `Deutschland` total for the national cards,
  the fixed 16-state comparison for page two, and preserve the 2,829 BEV
  `Sonstige` difference rather than placing it in a state.
- Decision: The map may use only official Tableau geographic recognition of all
  16 Bundesländer. If recognition fails, leave the map pending; do not create
  fabricated boundaries or copy state values from mockups.
- Consequence: Data preparation and documentation pass, but native workbook
  authoring, screenshots, map verification and a real `.twb`/`.twbx` remain
  manual. No public publication is authorized or attempted.

## Batch 22.1 — Tableau Desktop Authoring MCP feasibility (2026-11-03)

- Decision: Treat the official Tableau Desktop Authoring MCP as the preferred
  native authoring route, but only as a conditional bridge until its local
  build and live Desktop handshake are verified.
- Decision: Use the Desktop build from the official source repository, not the
  Web-only `@tableau/mcp-server` npm package. The Desktop build is the one that
  drives a running local Tableau Desktop instance through the External Client
  API and exposes the required native worksheet, dashboard, calculation,
  template, formatting and workbook save/readback surface.
- Decision: Do not enable UI automation or grant Accessibility, Screen
  Recording or Apple Events permissions for this route. The MCP uses Tableau's
  loopback External Client API; the separate computer-use MCP remains disabled.
- Consequence: No install, Codex configuration, package change, data/source
  change, workbook change or publication occurs in Batch 22.1. Approval is
  still required for an isolated Node.js/npm source build, one local stdio
  entry, a disposable Desktop smoke-test workbook and subsequent real
  authoring.
- Status: Investigation complete with `CONDITIONAL GO`. Exact Tableau Desktop
  2026.3 compatibility, CSV attachment behavior, 16-state map recognition,
  fine styling and native save/readback remain live verification gates.
- Evidence: [`reports/batch22_1_tableau_desktop_mcp_feasibility.md`](../reports/batch22_1_tableau_desktop_mcp_feasibility.md),
  [`docs/tableau-executive-overview.md`](tableau-executive-overview.md), and
  the official Tableau MCP Desktop build documentation.

## Batch 22.2 — Tableau Desktop MCP setup (2026-11-03)

- Decision: Use the official Tableau MCP source build at pinned tag `v5.3.0`
  (`8c0ac37a336cd6c3dcf57f9a3dfc86b6541281f0`) in an isolated local source
  checkout; do not use the Web-only npm package or
  modify the MCP source.
- Decision: Use a local Node.js `v22.23.4` runtime and the supported Codex CLI
  stdio registration named `tableau-desktop`, with
  `PRODUCT_TELEMETRY_ENABLED=false` and no Tableau Cloud credentials.
- Decision: Keep Accessibility, Screen Recording, Apple Events, computer-use
  and mouse automation disabled. The official route depends on Tableau's
  authenticated loopback External Client API.
- Decision: Do not change the existing Tableau preference
  `Settings.ExternalApiEnabled=0` without explicit owner approval. Stop the
  setup at the failed `list-instances` handshake and do not author a workbook
  through an unverified fallback.
- Consequence: The source build, Codex registration, MCP initialization,
  85-tool listing and headless template discovery are verified, but live
  workbook metadata, fields, datasource access, authoring, image export and
  native save/readback remain `AVAILABLE_NOT_YET_VERIFIED`. The project remains
  `TABLEAU_WORKBOOK_NOT_YET_CREATED` and `MCP_SETUP_PARTIAL`.
- Evidence: [`reports/batch22_2_tableau_mcp_setup.md`](../reports/batch22_2_tableau_mcp_setup.md).

## Batch 22.3 — External Client API validation (2026-11-03)

- Decision: Use only the verified user preference domain
  `com.tableau.Tableau-2026.3`, key `Settings.ExternalApiEnabled`, and preserve
  its existing integer type. Back up the exact plist outside Git before any
  controlled change.
- Result: The owner-approved `defaults` write from integer `0` to `1` passed
  immediate readback, but Tableau Desktop 2026.3.0 reverted the setting to
  `0` during startup. No discovery file or live External Client API session
  appeared, and official MCP `list-instances` failed.
- Decision: Leave the original disabled state restored. Do not retry with an
  unverified value, command-line override, binary edit, UI automation,
  Accessibility/Screen Recording permission or alternate MCP.
- Consequence: Headless MCP initialization and the 137-template catalog remain
  available, but live workbook fields, metadata, authoring, image export and
  native save/readback remain unverified. The project remains
  `TABLEAU_WORKBOOK_NOT_YET_CREATED` and `EXTERNAL_API_SETUP_PARTIAL`.
- Evidence: [`reports/batch22_3_tableau_external_api_validation.md`](../reports/batch22_3_tableau_external_api_validation.md).

## Batch 22.4 — External Client API startup-reset diagnosis (2026-11-03)

- Decision: Classify the immediate reset mechanism as confirmed startup
  edition/licensing initialization. Tableau Desktop 2026.3.0 accepts the
  owner-approved integer write, records `FreeEditionActive` during startup,
  restores `Settings.ExternalApiEnabled=0`, and publishes no discovery file.
- Qualification: The exact internal product rule connecting Free Edition to
  this preference is not published in the local logs or official MCP source;
  the documentation must not claim a narrower undocumented licensing rule.
- Decision: Do not retry the preference, use an alternate flag, edit a binary,
  inject code, fabricate credentials, or bypass macOS security. No supported
  method for keeping the External Client API enabled in the current Free
  Edition state was found in official Tableau documentation.
- Decision: Keep the official MCP build and existing disabled preference
  unchanged. The next owner gate is either a supported paid Desktop
  licensing/support decision followed by a fresh read-only handshake, or an
  explicitly approved isolated GUI fallback.
- GUI consequence: Local manual authoring is feasible but untested. Any GUI
  route must use approved Accessibility/visual permissions, a disposable
  workbook, local native save/reopen verification and no publication.
- Consequence: The project remains `TABLEAU_WORKBOOK_NOT_YET_CREATED`; no
  data, schema, export, workbook, screenshot, remote, upload or publication
  changed. The private settings backup remains outside Git.
- Evidence: [`reports/batch22_4_tableau_external_api_diagnosis.md`](../reports/batch22_4_tableau_external_api_diagnosis.md),
  the pinned official [Tableau MCP Desktop documentation](https://github.com/tableau/tableau-mcp/blob/v5.3.0/docs/README.desktop.md),
  and Tableau's [edition comparison](https://help.tableau.com/current/pro/desktop/en-us/desktop_comparison.htm).

## Batch 22.5 — local GUI automation capability check (2026-11-03)

- Decision: Treat the VS Code OpenAI Codex extension's native `codex`
  app-server as the exact local automation host for this workflow. Do not use
  the separate ChatGPT computer-use service or ChatGPT Work for this route.
- Result: Effective System Events/Accessibility and Screen Recording checks
  passed for the current host. The native AX probe read Tableau Desktop
  2026.3.0's process, window, menus and start-pane controls; the screenshot
  primitive produced a valid 2560 × 1600 PNG.
- Qualification: The blank `Tableau - Book1` start pane exposed no worksheet
  tab strip, `AXTab`/`AXTabGroup` roles or field pane. The screenshot did not
  show a rendered worksheet canvas. Worksheet selection, field dragging,
  dashboard layout, native save/reopen and live readback remain untested.
- Decision: Do not create a worksheet merely to complete this probe. Keep the
  no-workbook-edit boundary, the `Settings.ExternalApiEnabled=0` state and the
  official MCP pause unchanged. A disposable GUI worksheet/save smoke test
  requires separate owner approval.
- Consequence: Record `LOCAL_AUTOMATION_PARTIAL`; this result establishes
  host/permission feasibility only and does not authorize the two Executive
  Overview dashboards.
- Evidence: [`reports/batch22_5_local_automation_capability_check.md`](../reports/batch22_5_local_automation_capability_check.md).

## Batch 22.6 — Tableau worksheet visual capture (2026-11-03)

- Decision: Classify the current local screenshot-based GUI route as `NO-GO`
  for authoring. Do not use blind coordinate clicks or drags when the Tableau
  window body cannot be captured.
- Result: `/usr/sbin/screencapture` produced a valid full-display PNG, but the
  visible Tableau window body was absent. The supported window-targeted form
  failed with `could not create image from window`; the exact-bounds control
  capture also contained only the desktop wallpaper.
- Evidence: CoreGraphics listed the on-screen `Tableau - Book10` window as ID
  `8660` with sharing state `0` (`kCGWindowSharingNone`). Accessibility exposed
  window chrome and the `Book10.twb` document image but no canvas, field pane,
  Rows/Columns shelves, Marks card or worksheet tabs. Menu state provided only
  limited worksheet-context evidence through `Sheet 1` and the listed charging
  data source.
- Consequence: `CANVAS_VISIBLE: NO`; no safe visual interaction plan is
  available under the current host. Reconsider only after a supported
  External Client API readback or a separately approved host verifies Tableau
  window capture. The project remains `TABLEAU_WORKBOOK_NOT_YET_CREATED`.
- Evidence: [`reports/batch22_6_tableau_worksheet_visual_capture.md`](../reports/batch22_6_tableau_worksheet_visual_capture.md).
