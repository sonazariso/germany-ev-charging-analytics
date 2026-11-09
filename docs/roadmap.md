# Roadmap

## Batch 45 charging operator landscape — 2026-11-09

- [x] Implement the approved local `#operators` Report 07 route at exact raw
  operator-label × federal-state × BNetzA snapshot-date grain; preserve raw
  labels internally and do not merge corporate entities by name similarity.
- [x] Add the privacy-safe operator export and fixed
  `Withheld individual operators` suppression bucket before public CSV/JSON
  generation; keep personal names and row-level identifiers out of public
  artifacts.
- [x] Reconcile 117,662 equipment rows and 211,253 point slots, including
  156,155 normal and 55,098 fast points, with zero duplicate/orphan/mismatch
  keys and exact 16-state totals.
- [x] Add KPI formulas, methodology, architecture, user-guide, data-quality,
  status, changelog, decision and private Persian reference updates; describe
  concentration only within the published BNetzA register.
- [x] Validate `npm run check`, production build, local desktop/browser route
  behavior and responsive presentation. Reports 06/08, dependency upgrades,
  push and deployment remain out of scope.

## Batch 44 regional EV adoption dynamics — 2026-11-09

- [x] Implement the owner-approved local `#ev-adoption` Report 05 route using
  the existing validated KBA state export and national history.
- [x] Validate 16 named states at `2026-01-01`, `2026-04-01`, and `2026-07-01`,
  chronological keys, no duplicates, 16-state totals, official Germany,
  `Sonstige` residuals, interval/cumulative formulas, and contribution sums.
- [x] Add dated KPI cards, quarterly development, absolute-versus-percentage
  comparison, state ranking, penetration change, state selector, sortable
  table, clear/reset behavior, responsive layout and stock-language caveats.
- [x] Document the source scope, denominator rules, reconciliation boundary,
  KPI statuses and limitations in the English and private Persian references.
- [x] Keep the existing ECharts `5.6.0` dependency, raw XLSX files, DuckDB
  objects, and export schemas unchanged; do not implement Report 07.
- [x] Complete the production build and local desktop/mobile browser QA, then
  create the focused local commit. No push, deployment or publication is
  implied by this local batch.

## Batch 43 geographic drill-down and data-quality extension — 2026-11-09

- [x] Add the district drill-down inside the existing `#geographic` view using
  the validated 400-row historical BBSR export and preserve the 16-state map,
  state selection, equipment/point grains, source-aware joins and mobile
  behavior.
- [x] Add the unnumbered `#quality` Data Quality & Methodology section with
  source inventory, date roles, reconciliation, coverage, mapping, privacy,
  KPI definitions and explicit status labels.
- [x] Preserve the no-KBA-ratio, no-unverified-geometry and shared-Trier
  boundaries; keep the 24 provisional mappings visible and do not claim that
  BNetzA is a complete public-charger inventory.
- [x] Reuse the existing DuckDB/BBSR validated layer and dashboard export; no
  new DuckDB view, raw-source change, crosswalk edit, or export schema was
  created.
- [x] Validate `npm run check`, the production build, all five local routes,
  desktop interactions, 390×616 Chrome responsive emulation and route-change
  console behavior. No real-device QA or deployment is claimed.
- [x] Prepare the future handoff for Reports 05 and 07 only. Reports 05/07
  remain unimplemented, and Reports 06/08 are outside this batch.

## Batch 42 public documentation follow-up — 2026-11-05

- [x] Reconcile the public portfolio README with the verified sanitized
  release, including objectives, sources, method, four views, technologies,
  setup, limitations, and attribution links.
- [x] Correct public snapshot status and separate ChatGPT generation,
  Adobe publish-kit/export evidence, exact file identity, and contractual
  terms without inventing missing generation history.
- [x] Preserve all approved branding hashes, screenshot/icon exclusions,
  ECharts `5.6.0`, source/KPI values, and dashboard design.
- [x] Record the documentation-only follow-up in the original English release
  records and private Persian reference outside Git.
- [ ] Push the local public documentation commit and manually rerun Pages
  only after review; revisit the accepted ECharts risk by `2026-12-04`.

This roadmap distinguishes established work from planned work. A planned item is not presented as complete.

## Batch 29 dependency security remediation and validation

- [x] Reproduce the dependency baseline with Node.js `22.23.4`, npm `10.9.9`,
  `npm ci`, full/production-only `npm audit`, `npm ls`, and registry/upstream
  compatibility evidence.
- [x] Update only the non-major Vite security remediation from `7.1.7` to
  `7.3.7` and its required locked `esbuild` dependency from `0.25.12` to
  `0.28.2`.
- [x] Validate TypeScript/data checks, root and Pages-base builds, four routes,
  key interactions at 100% browser zoom, HTTP assets and deterministic data
  fingerprints without changing dashboard code, design or data.
- [x] Update the dependency inventory, reproducibility/setup, publication,
  release, status, changelog and private Persian references.
- [ ] Obtain owner approval for the ECharts `5.6.0` production advisory. The
  only patched version is `6.1.0`, a major release requiring a separate
  compatibility and visual-QA pass.
- [ ] Obtain the separate history/privacy, source/asset licensing, Pages
  settings, workflow correction, push and manual dispatch approvals.

## Batch 28 publication readiness and blocker resolution

- [x] Establish the baseline and identify the current four local routes and
  their publication boundary.
- [x] Audit reachable Git history for the five known personal-path exposure
  points without printing secrets or rewriting history.
- [x] Review authoritative source/license evidence and keep unresolved
  redistribution and owner-supplied asset approvals explicit.
- [x] Audit the manual Pages workflow and remove the stale hero-file assertion
  with the smallest workflow-only correction.
- [x] Update the release/status/publication documentation and private Persian
  reference outside Git.
- [x] Run `npm ci`, `npm audit --json`, `npm run check` and `npm run build` in a
  Node.js 22 clean checkout; the check/build commands passed for both root and
  Pages-base builds, while the audit recorded one moderate ECharts and one high
  Vite advisory for owner risk/remediation review.
- [ ] Obtain owner approval for history remediation, source/asset licensing,
  dependency risk, Pages settings, push and manual workflow dispatch.

## Batch 26 documentation-only audit

- [x] Reconcile the active English documentation with the four real web
  reports, their hash routes, source inputs, KPI definitions, and limitations.
- [x] Set the active stack to Python/DuckDB → React/TypeScript → Vite/Apache
  ECharts → GitHub Pages, with Pages explicitly marked as not deployed.
- [x] Keep Tableau semantic, authoring, and validation material as historical
  archive evidence rather than a current or future delivery platform.
- [x] Record the public repository URL, the unverified/404 Pages candidate,
  the manual GitHub Desktop/Pages workflow, and the stale hero-file guard.
- [x] Review links, private-path exposure, licensing notes, and reproducibility
  commands; update the private Persian reference outside the public repository.
- [ ] Resolve publication gates: owner-approved workflow correction, history
  privacy decision, source/asset licensing, dependency review, clean-checkout
  evidence, and explicit Pages dispatch approval.

## Established project history

- Source discovery and profiling: manifest-driven retrieval/verification, checksums, full worksheet profiling, and source-preservation rules.
- DuckDB ingestion and validation: raw workbook rows, normalized charging equipment and point tables, KBA state/district/postcode/municipality tables, and initial analytics views.
- Data-quality investigations: equipment-to-point reconciliation, KBA grain and subtotal cautions, connector-power parsing, coordinate review, and the source-aware state-view issue.
- Charging and BEV analytical exploration: point-power thresholds, equipment nominal power, KBA snapshot comparison, state aggregates, and date/coverage caveats.
- Batch 01: live read-only DuckDB baseline validation.
- Batch 02: charging-power and geographic-readiness analysis.
- Batch 03: versioned BNetzA-to-KBA crosswalk and reusable read-only Batch Analysis Runner.
- Batch 04: professional English documentation, project governance files, safe local Git setup, and the local baseline commit.
- Batch 05: read-only pre-integration geographic validation and permanent-layer design.
- Batch 06: verified-backup deployment of the permanent geographic layer and source-aware state-view correction.
- Batch 07: authoritative evidence review of the 24 provisional crosswalk rows.
- Batch 08: independent code-system and boundary verification for the 22 aliases, Trier, Hanau, and the 400-code model.
- Batch 10: acquired and validated the latest suitable official BBSR reference, preserved source provenance, and built a separate four-category Kreis CSV without changing DuckDB or the Crosswalk.
- Batch 11: completed a read-only BBSR/KBA compatibility and coverage audit for all 400 KBA regions, with explicit non-operational statuses and no production integration.
- Batch 12: completed a read-only two-path BBSR compatibility investigation, with a conditional charging-only Path A assessment, a no-go Path B assessment, full denominators, and no production integration.
- Batch 13: deployed the approved source-grain BBSR charging-only bridge and category views with 399 verified classifications, two visible unclassified districts, full charging reconciliation, and no KBA stock integration.
- Batch 13.1: deployed the separate owner-approved Hanau/Main-Kinzig analytical scenario with a two-row override reference, 401 classified source districts, zero scenario-unclassified districts, and no change to the official Batch 13 baseline.
- Batch 13.2: audited the BBSR 68-versus-67 discrepancy, corrected the Kassel city/county join only in a new layer, and deployed a historical Hanau/Main-Kinzig BBSR 2025 harmonization with 401 source components, 400 target units, and full national reconciliation.
- Batch 14: completed a read-only statistical analysis of the harmonized BBSR charging layer, including category KPIs, within-unit distributions, weighted/unweighted comparisons, concentration/outlier screens, evidence-labelled interpretations, and a historical presentation-candidate evaluation. No database objects were changed.
- Batch 15: completed a read-only KBA FZ 27 stock, growth, geography, ownership, worksheet-capability and historical-series analysis with deterministic outputs and explicit national/state/`Sonstige`/400-region scopes.
- Batch 16: completed a read-only 16-state comparison of KBA July 2026 passenger-car stock versus BNetzA September 2026 charging infrastructure, with deterministic reconciliation, cross-source ratios, outlier screens, descriptive correlations and KPI evaluation. No database objects were changed.
- Batch 17: completed a read-only temporal-validity audit of the Batch 16 cross-source KPIs, including commissioning-date quality, published-versus-survivor cohort sensitivity, 16-state ranking/outlier comparison, fixed-denominator vehicle-stock illustration and KPI publication decisions. No database objects were changed.
- Batch 18: completed the source-readiness review, canonical 59-row KPI register, historical-panel feasibility decision, Tableau candidate assessment, concise narrative recommendation and decision register. No database objects, source files, Tableau assets or new datasets were changed.
- Batch 23: completed the local static web dashboard, deterministic JSON
  preparation, local 16-state map integration, responsive two-page design and
  browser validation. No database objects, source files, Tableau assets or
  remote publication were changed.
- Batch 24: completed the documentation and publication-readiness pass for the
  local dashboard, added a manual-only GitHub Pages workflow draft, reconciled
  the public KPI/source/limitation documentation, and added privacy/licensing
  review gates. Publication remains blocked pending owner-approved code/data
  licensing, final attribution review, and explicit deployment approval.
- Batch 25: completed the third local dashboard page for the historical BBSR
  urban/rural charging comparison, including deterministic exclusive-band
  derivation, interaction/accessibility QA, documentation and a local visual
  validation report. No KBA join, database/source mutation or publication was
  performed.
- Batch 25 migration: finalized the active web-only stack, moved validated
  exports to `data/exports/dashboard/` without changing bytes, installed the
  approved exact-recolor branding, and recorded publication blockers without
  pushing or dispatching Pages.
- Batch 25.1: removed the shared photographic hero/banner and unused asset,
  tightened the compact desktop layout while preserving the validated data
  contract and interactions, and recorded exact before/after visual QA. Added
  the design-only Report 04 proposal; its implementation was deferred to
  Batch 27.
- Batch 27.1: superseded the Report 04 expansion simulator with a status-only
  16-state distribution view, signed share-difference chart, metric toggle,
  expanded sortable table, concise limitation treatment, deterministic
  calculation tests, and updated active documentation.

These are project milestones supported by local artifacts. They are not historical Git commits unless a local commit is explicitly identified in the handoff.

### Batch 25 urban/rural dashboard

- [x] Add the `#urban-rural` route and “Urban vs. Rural Charging
  Infrastructure” page without redesigning the existing executive pages.
- [x] Validate the four historical BBSR type rows: 400 target units, 401
  source components, 211,253 points and the exact Type 1–4 counts/shares.
- [x] Derive and validate mutually exclusive normal, fast-below-150,
  high-power and ultra-fast bands without changing source exports or DuckDB.
- [x] Add KPI cards, zero-baseline absolute bars, 100% stacked technology mix,
  comparison table, findings, limitations, confined tooltips and linked
  keyboard-accessible category selection.
- [x] Run `npm run prepare:data`, `npm run check`, `npm run build` and exact
  local browser QA at 1440×900 and 1920×1080 at 100% scale.
- [x] Record the result in
  `reports/batch25_urban_rural_dashboard_validation.md` and update the private
  Persian KPI reference outside Git.

### Batch 25.1 layout and Report 04 boundary

- [x] Remove the shared image hero/banner and its unused repository asset while
  retaining the compact report title, source-date and methodology treatment.
- [x] Tighten shared spacing for 100% desktop viewing without fixed-height
  content hiding, horizontal overflow, or changes to KPI/data logic.
- [x] Capture before/after screenshots and page-height measurements at
  1440×900, 1920×1080 and 2560×1600 for the active routes.
- [x] Add the Report 04 regional-alignment and expansion-scenario design
  proposal with explicit dates, `CONTEXT_ONLY` ratio language, no default
  sufficiency threshold, and preserved Trier/provisional mapping rules.
- [x] Carry the Report 04 scope, KBA coverage, input bounds and disclaimer
  boundary into the Batch 27 implementation.

### Batch 27.1 Report 04 status-only redesign

- [x] Keep the `#fleet-charging` route and three national cards for BEV stock,
  charging points, and BEVs per point.
- [x] Make the main chart a diverging BEV-share-minus-point-share chart in
  percentage points, with a toggle to the `CONTEXT_ONLY` BEVs-per-point view.
- [x] Preserve linked state highlighting, keyboard row activation, sortable
  table behavior, source-date badges, the green palette, compact layout, and
  no-map boundary; add BEV share, charging-point share, and the difference to
  the table.
- [x] Replace the lengthy visible methodology with one concise limitation and
  a collapsible Methodology & Data Limitations section.
- [x] Add state-share reconciliation assertions and
  `npm run test:report04`; validate 16 states, 2,362,218 BEVs, 211,253 points,
  100% shares, near-zero difference sum, NRW +2.66 pp, and Berlin −1.31 pp.
- [x] Complete final 100% browser visual QA, documentation consistency review,
  and local commit after successful build validation.

The former Batch 27 simulator report and formulas remain in the repository as
superseded historical evidence.

### Historical Batch 27 Report 04 fleet and charging dashboard (superseded)

- [x] Add the `#fleet-charging` route and the historical
  “EV Fleet & Charging Infrastructure Alignment” page using the validated
  state comparison and charging extracts; this design is superseded by
  Batch 27.1.
- [x] Show all 16 federal states in a sortable, keyboard-accessible regional
  ranking/table with the 91-day source-date context and `CONTEXT_ONLY` ratio
  labeling.
- [x] Add the blank-by-default, positive-number-only expansion simulator with
  all-state and one-state scope, `CEIL`/`MAX(0, …)` derivation, and explicit
  no-official-threshold wording. This implementation is superseded by Batch
  27.1 and is retained for historical traceability only.
- [x] Validate the page with `npm run check`, `npm run build`, and native
  Chrome interaction checks for target 10, Saarland scope, reset, invalid
  input, sorting, and keyboard selection.
- [x] Record the implementation and validation evidence in
  `reports/batch27_fleet_charging_dashboard_validation.md`.

## Batch 06 completion

- [x] Document current architecture and data lineage.
- [x] Document source metadata, checksums, worksheet coverage, and licenses from the manifest and profiles.
- [x] Document actual DuckDB schemas and important fields.
- [x] Create a KPI catalog with formula, denominator, grain, date, status, and limitations.
- [x] Separate verified findings, exploratory results, and open questions.
- [x] Record crosswalk methodology, provisional aliases, and Trier handling.
- [x] Approve and deploy the minimum geographic DuckDB integration design.
- [x] Create and validate a pre-deployment backup before the approved schema change.
- [x] Build and validate permanent geographic reference and aggregate objects.
- [x] Correct and validate the source-aware state view.
- [x] Establish persistent project instructions and tracking files.
- [x] Initialize Git locally without a remote.

## Batch 07 and Batch 08 completion

- [x] Review every provisional crosswalk row against dated administrative and KBA evidence.
- [x] Distinguish row-level five-digit key evidence from universal AGS/ARS equivalence.
- [x] Verify Hanau's 2026 administrative separation in BNetzA and all three local KBA FZ 27.15 snapshots.
- [x] Verify the combined Trier registration-region stock and aggregate-before-join treatment.
- [x] Re-run structural geographic validations without changing source data or operational statuses.
- [x] Document unresolved code-system and historical-vintage gaps for owner review.

## Planned next stages

### Batch 24 publication-readiness boundary

- [x] Document the current React/Vite/ECharts output and keep Tableau as past
  exploration rather than claiming a workbook or live URL.
- [x] Add reproducible web setup, user-guide, KPI-summary, limitations,
  attribution, contribution, security, and release-checklist documents.
- [x] Add a manual-only Pages workflow draft using `web/package-lock.json` and
  the real `npm run build` script.
- [x] Make the build and local asset loading compatible with a Pages project
  subpath.
- [ ] Obtain the owner’s code-license confirmation and source-derived data
  redistribution approval; do not change licenses by assumption.
- [ ] Complete the final browser/viewport/accessibility evidence and run the
  release checklist from a clean checkout.
- [ ] Obtain explicit owner approval before any manual Pages dispatch.

- [ ] Decision on the final treatment and display of shared Trier/Trier-Saarburg registration code 07211.
- [ ] Decide whether a historical boundary-vintage note and additional pre-2026 KBA snapshots are required before older or cross-product regional trends.
- [ ] Reconcile KBA district versus state-level Sonstige and national-total differences.
- [ ] Decide whether maximum-per-point power parsing becomes a reusable view or core field.
- [x] Assess BBSR four-category suitability, boundary vintages, and licensing in Batch 09; no implementation or complete INKAR download.
- [x] Acquire and build the versioned BBSR four-category administrative reference in Batch 10; preserve raw source outside Git and keep it separate from KBA classification.
- [x] Audit BBSR/KBA compatibility, Hanau/Main-Kinzig vintage conflict, Trier mixed coverage, Kreisregion relationships, and full-denominator coverage in Batch 11; keep statuses non-operational.
- [x] Evaluate separate BNetzA-to-BBSR and KBA-to-administration-to-BBSR paths in Batch 12; preserve Path A/Path B evidence statuses and keep all outputs non-operational.
- [x] Approve and deploy the separate BNetzA-source-grain charging-only BBSR bridge and category views; preserve mixed/unresolved status, Hanau treatment, and no Trier allocation.
- [x] Deploy the owner-approved 2026 Hanau/Main-Kinzig scenario as a separate, versioned charging-only layer; preserve the official BBSR 2025 five-row baseline and explicit non-official provenance.
- [x] Independently explain the 68-versus-67 discrepancy, document official Hanau boundary evidence, and deploy the historical BBSR 2025 target-unit harmonization without changing Batch 13, Batch 13.1, KBA, or Crosswalk objects.
- [x] Run the Batch 14 read-only harmonized-layer analysis and produce the report plus deterministic type/district diagnostic CSVs.
- [x] Reconcile Batch 14 national totals, source fingerprints, duplicate/orphan checks, category counts, and maximum-per-point power bands.
- [x] Evaluate and record a small historical presentation KPI set without deploying views or BBSR/KBA ratios.
- [x] Run Batch 15 read-only KBA FZ 27 stock, growth, geography, ownership, worksheet-capability and historical-series analysis with deterministic CSV/report outputs.
- [x] Reconcile national, 16-state, `Sonstige` and 400 KBA-region passenger-car/BEV/PHEV scopes; preserve Trier `07211` as one shared registration region.
- [x] Document FZ 27.5 owner residuals, FZ 27.16/27.17 alternative grains, national quarterly history, and the exploratory 1,000-BEV percentage-growth threshold.
- [x] Run the Batch 16 state EV stock versus charging alignment analyzer and produce the report plus state, reconciliation and association CSVs.
- [x] Reconcile BNetzA infrastructure totals, KBA national/16-state/`Sonstige`/400-region totals, exact 16-state joins, source fingerprints, power bands, statuses, safe denominators and unchanged DuckDB bytes.
- [x] Document the 16-state benchmark, separate published-national benchmark, both snapshot dates, outliers, large-state sensitivity and non-causal interpretation safeguards.
- [x] Run the Batch 17 temporal-validity analyzer with the actual equipment commissioning-date field and produce deterministic cohort, state-sensitivity, KPI-decision and vehicle-stock-sensitivity outputs.
- [x] Reconcile published September infrastructure, the inclusive July cutoff cohort, the post-cutoff complement, all four point-power bands, equipment statuses and KBA January/April/July denominator scopes.
- [x] Document the distinction between published cross-snapshot comparison, retrospective September-survivor cohort and unavailable true historical infrastructure snapshots.
- [x] Decide that BEVs per point is secondary `CONTEXT_ONLY`, power-normalized/share/ranking/correlation measures are `EXPLORATORY_SENSITIVITY`, and adequacy/shortage/surplus is `NOT_SUPPORTED`.
- [ ] Approve a dated BBSR/KBA compatibility bridge before any KBA-level BBSR classification or vehicle-stock ratio.
- [ ] Decide whether a post-2026 BBSR vintage, a product-specific KBA bridge, or historical KBA snapshots are required; no universal prefix rule or Trier allocation is approved. The current product remains web-only and Tableau work is not on the active roadmap.
- [x] Review Batch 15 findings and complete the Batch 16 state-level denominator/date review before the web dashboard implementation.
- [ ] Approve whether a contemporaneous infrastructure panel or product-specific geographic bridge is needed for future cross-source trends.
- [x] Prepare compact neutral dashboard exports and source-date metadata.
- [x] Develop a Germany-wide overview, state view and historical BBSR urban/rural dashboard.
- [ ] Complete code, dependency, data, licensing, and screenshot review.
- [ ] Obtain explicit user approval for any remote or GitHub publication.

## Batch 18 readiness boundary

- [x] Finalize the canonical publication statuses and machine-readable KPI readiness register.
- [x] Separate headline-ready, date-labelled, context-only, exploratory and unsupported measures.
- [x] Confirm the supported state, KBA registration-region, BNetzA source-grain and historical BBSR charging-only geographies.
- [x] Decide that genuine historical infrastructure-panel development is `BLOCKED` with the current single BNetzA snapshot.
- [x] Identify source outputs, grain relationships, dates and join risks without creating a backend or live dashboard query.
- [x] Define the web dashboard narrative while keeping publication owner-approval gated.
- [x] Complete the Batch 19/21 export and dashboard implementation under the neutral web-only path.

## Batch 19 completion

- [x] Prepare deterministic national/state BNetzA charging extracts with
  source date and separate equipment/point measures.
- [x] Prepare charging-only historical BBSR district/type extracts from the
  Batch 13.2 401-to-400 harmonized layer.
- [x] Prepare KBA state and registration-region stock extracts for the three
  validated 2026 dates, plus the validated national history.
- [x] Reuse and validate the Batch 16 state comparison and Batch 17 temporal
  sensitivity calculations without changing their formulas or statuses.
- [x] Publish export contracts, manifest, checksums and measured validation
  report; verify byte-identical second execution and source/database
  immutability.

Batch 19 did not create a historical infrastructure panel, add a KBA-to-BBSR
vehicle join, download new data, build Tableau assets or publish remotely.

## Batch 20 completion

- [x] Inventory the nine Batch 19 exports using manifest filenames, actual
  columns, data types and measured row counts.
- [x] Design separate logical Fact/Dimension models for charging, historical
  BBSR charging, KBA stock, state comparison and temporal sensitivity.
- [x] Evaluate and reject the initial multi-fact relationship model in favor of
  separate subject data sources.
- [x] Document relationship keys, cardinality assumptions, valid/invalid filter
  paths, date roles, geographic exceptions and duplicate-measure safeguards.
- [x] Map all 59 Batch 18 KPI IDs to facts, dimensions, formulas, calculation
  locations, filters, dates, risks and readiness.
- [x] Run read-only key, relationship, reconciliation, manifest, fingerprint,
  documentation and DuckDB immutability checks.
- [x] Update the English design documentation and the private Persian
  reference outside Git.

Batch 20 did not create physical Fact/Dimension tables, Tableau workbooks or
extracts, schema changes, source changes, new datasets, or a KBA-to-BBSR
vehicle bridge.

## Historical Tableau archive status — not an active roadmap stage

Batch 21 prepared historical Tableau subject-source contracts from the existing
exports. Batches 22.5 and 22.6 tested the local GUI route and recorded that the
current host could not capture the Tableau window body or expose worksheet
controls needed for safe visual interaction; the screenshot route is
`NO-GO`. The resulting specifications and diagnostics are preserved as
history. They do not create a current authoring task or release dependency.
Keep historical infrastructure, KBA-to-BBSR vehicle integration, adequacy
interpretation, and remote publication outside scope until their evidence and
approval gates are separately resolved.

## Batch 21 completion

- [x] Validate the actual Batch 19 manifest, all nine export headers/rows/
  checksums and all manifest-listed source/reference fingerprints.
- [x] Reconcile national equipment, points, nested power thresholds, nominal
  MW, national KBA July stock, 16-state KBA July stock, and the `Sonstige`
  distinction.
- [x] Create deterministic four-band power-mix and equipment-status CSVs with
  source documentation and hashes.
- [x] Write the two-page Tableau implementation specification with field
  mappings, aggregations, calculations, colors, layout and manual steps.
- [x] Confirm read-only DuckDB access and unchanged database/source/export
  fingerprints.
- [x] Close the historical native-workbook experiment without creating a
  workbook; the current product remains the web dashboard.
- [ ] Verify all 16 official map geometries and capture final screenshots.
- [ ] Review licensing and obtain separate approval before any publication.

## Batch 22.3 external authoring bridge status

- [x] Verify the exact Tableau 2026.3 user preference domain, key, value type
  and physical plist.
- [x] Back up and validate the exact preference file outside Git.
- [x] Attempt the owner-approved integer enablement and graceful restart.
- [x] Run the actual MCP `list-instances` and headless `list-templates` checks.
- [x] Restore the original disabled preference after Tableau reverted the
  enablement during startup.
- [ ] Establish an officially supported Desktop configuration that keeps the
  External Client API enabled and produces a live discovery file.
- [ ] Run live workbook field/metadata readback before authoring either
  Executive Overview dashboard.

## Batch 22.4 external authoring bridge diagnosis

- [x] Confirm the startup reset sequence after the owner-approved preference
  write and graceful launch.
- [x] Correlate the reset with the local `FreeEditionActive` startup state and
  verify that the API libraries are present.
- [x] Check user, system, ByHost, managed-preference, MDM, MCP-config and
  discovery-file alternatives without changing them.
- [x] Review the pinned official MCP contract and official Tableau licensing,
  edition and release documentation.
- [x] Document the supported-activation finding, GUI fallback feasibility,
  privacy/permission constraints and least-interaction owner decision.
- [ ] Obtain an owner-approved supported paid Desktop configuration/support
  answer, or approve an isolated GUI host with the required macOS permissions.
- [ ] Run the live MCP handshake or the disposable GUI native-save smoke test;
  do not author the two dashboards before one path passes its readback gates.

## Batch 22.5 local GUI automation capability check

- [x] Identify the exact VS Code/Codex process hosting local shell automation.
- [x] Verify effective System Events/Accessibility and Screen Recording
  capabilities without changing macOS privacy settings.
- [x] Detect the running Tableau Desktop process and accessible window title.
- [x] Inspect the bounded native Accessibility tree and record the exposed
  start-pane controls.
- [x] Test the built-in screenshot command and clean up its temporary output.
- [x] Close the disposable blank Tableau window without saving a workbook.
- [ ] Verify actual worksheet tabs, field-pane controls, field interaction,
  dashboard layout and native save/reopen in an explicitly approved GUI smoke
  test.
- [ ] Do not author the two Executive Overview dashboards until a supported
  MCP handshake or disposable GUI smoke test passes its readback gates.

## Batch 22.6 Tableau worksheet visual capture

- [x] Read the Batch 22.5 report and current project status before the probe.
- [x] Activate the existing Tableau Desktop window without editing the
  workbook.
- [x] Capture the full visible display with native `/usr/sbin/screencapture`.
- [x] Attempt native window-targeted capture and capture the exact window
  rectangle as a control.
- [x] Compare the captures and inspect the bounded Accessibility/menu state.
- [x] Record the exact limitation: the on-screen Tableau window reports
  CoreGraphics sharing state `0`, so its body is omitted from capture.
- [x] Record `CANVAS_VISIBLE: NO` and `NO-GO` for screenshot-based local GUI
  interaction; update the English and private Persian documentation.
- [ ] Obtain a supported API readback or a separately approved host with
  verified Tableau-window capture before reconsidering visual automation.
- [ ] Do not author the two Executive Overview dashboards through blind
  coordinate interaction.

## Batch 23 local web dashboard

- [x] Create the React/TypeScript/Vite application shell and two hash-routed
  pages: National Summary and Geographic View.
- [x] Build deterministic data preparation from the validated Batch 19/21
  exports with manifest hash, row-count, date, state-membership and total
  reconciliation checks.
- [x] Preserve exact national, state, KBA-history, power-band and equipment
  status values; keep source dates and cross-snapshot caveats visible.
- [x] Add interactive ECharts visuals, cross-panel state selection, sortable
  comparison table, keyboard-accessible rows, responsive layout and local
  fallback-free map rendering.
- [x] Add the 16-state GeoJSON asset with source, license, attribution and
  checksum record.
- [x] Run TypeScript checks, the Vite production build and live browser QA for
  both routes; record the result as `WEB_DASHBOARD_PASS`.
- [x] Keep the local web dashboard as the active presentation product; a native
  Tableau workbook is archived history and is not implied by Batch 23.
