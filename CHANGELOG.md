# Changelog

This changelog records project milestones and local repository changes. Historical Batch 01–03 entries describe work evidenced by local reports; they do not imply historical Git commits or inferred dates.

## 2026-12-01 — Batch 52 Power BI PBIP repository inventory

- Inventoried the valid `GermanyEVCharging.pbip` skeleton, its Report-to-
  SemanticModel relative reference, the blank Report page, the empty TMDL
  model, the empty model diagram, and the shared theme resource.
- Added only repository-eligible PBIP definitions; excluded local `.pbi`
  settings/editor state and `cache.abf` from Git, and added ignore rules for
  Power BI local state and binary `.pbix` containers.
- Recorded that no complete `.pbix` or fuller Germany PBIP project was
  available in the inspected local search roots. Power BI loading, refresh,
  rendering, and execution remain unverified; no SQL Server connection or
  execution evidence was found.
- Confirmed that no active Tableau workbook, extract, or `Analytics`
  directory exists in the current tree. Historical Tableau design/diagnostic
  records and shared analytical files were preserved; no push, upload, or
  remote synchronization occurred.
- Removed the obsolete active `tableau` directory probe from
  `scripts/00_storage_check.py`; historical Tableau lineage and archive
  references remain unchanged.
- Added `docs/powerbi-pbip-status.md` and updated the README, architecture,
  and project status without changing KPI definitions, schemas, SQL, source
  workbooks, DuckDB objects, or validated exports.

## 2026-11-11 — Batch 51 Report 05 form accessibility

- Added stable unique `id` and meaningful `name` attributes to Report 05’s
  existing State, Comparison window, and Metric selectors. The selectors keep
  their wrapped visible labels, selected values, handlers, reset behavior,
  layout, charts, KPIs, data contracts, and ECharts `5.6.0` unchanged.
- Added a dependency-free Report 05 source contract that checks the exact
  three `id`/`name` pairs and their uniqueness; no DOM-test dependency was
  added because the current stack has no DOM renderer.
- Development/candidate checks and builds, Pages-base build, artifact/privacy/
  reconciliation/HTTP validation passed. Browser/Console QA is unverified
  because the browser host is unavailable; the residual `new-tab-page`
  navigation warning is browser-level and out of scope. Release remains
  `NO-GO` pending owner browser QA/approval. No push or deployment occurred.

## 2026-11-11 — Batch 50 Report 05 mobile axes

- Corrected the approved Report 05 mobile X-axis defects in both `State Growth
  Ranking` and `BEV Penetration Change`. Chart-local ECharts media options now
  use compact count/percentage-point labels, explicit rounded mobile bounds and
  intervals, sparse ticks, overlap suppression, and narrower grid geometry at
  chart widths through 520px and 360px.
- Preserved zero baselines for nonnegative metrics, valid negative values,
  exact tooltips/bar-end labels, all 16 states, ranking/order, state selection,
  all three comparison windows, reset behavior, KPI/data contracts, ECharts
  `5.6.0`, and the unchanged desktop base options.
- Development and sanitized-candidate check/build, Pages-base build,
  artifact/privacy/HTTP validation, and KPI reconciliation passed.
  Browser/Console/real-device QA is unverified because the browser host is
  unavailable. No push or deployment occurred.

## 2026-11-10 — Batch 49 Report 05 mobile axis readability

- Corrected the confirmed narrow-screen X-axis overlap in Report 05’s `BEV
  Penetration Change` chart with a chart-local ECharts `media` override through
  520px: fewer percentage-point ticks, overlap suppression, tighter grid
  margins, and preserved `pp` labels.
- Kept the desktop configuration, zero/negative-aware presentation bounds,
  exact tooltip and bar-end values, 16-state data, selection/period/reset
  interactions, colors, title, KPI definitions, source dates, dependencies,
  and privacy contract unchanged.
- Development and sanitized-candidate checks/builds, artifact/privacy/HTTP
  validation, and data reconciliation passed. Browser/Console/real-device QA
  remains unverified because the browser host was unavailable; no push or
  deployment occurred.

## 2026-11-10 — Batch 48 mobile chart readability corrections

- Added chart-local responsive ECharts options for Report 01’s Power Band
  Distribution and Equipment Status charts: compact `k` axis labels, reduced
  mobile tick density, overlap suppression, adjusted grid margins, and safe
  label spacing at widths up to 520px.
- Preserved the desktop configuration, exact tooltip and data-label values,
  zero baselines, equipment-versus-point grain, the 20-record maintenance
  scale, colors, titles, and existing interactions. No shared chart defaults,
  source data, aggregation, KPI formulas, or dependencies changed.
- Passed development and sanitized-candidate checks/builds, artifact/privacy
  validation, and reconciliation checks. Browser visual QA was unavailable in
  this session and remains explicitly open; no push or deployment occurred.

## 2026-11-09 — Batch 47 QA corrections

- Corrected Report 05 interval presentation so the selected comparison window
  drives KPI-card and selected-state labels; the comparison chart retains all
  three validated windows. Ranking axes now start at zero for all-nonnegative
  values and retain valid negative values with padded bounds.
- Investigated the Report 07 `2wcom Systems GmbH` federal-state chart case and
  identified an incompatible state/operator filter as the root cause. The
  current export has one equipment record and one point for this operator in
  Schleswig-Holstein. State-scoped operator options and incompatible-selection
  clearing prevent an empty chart without changing KPI aggregation.
- Updated the Data Quality section from `Reports 01–07` to `Reports 01–05 and
  07` and added Report 07 definitions for equipment share, point share,
  top-ten register concentration, and the privacy-suppressed bucket.
- Updated methodology, architecture, KPI catalog, user-guide, data-quality,
  status, and private Persian reference documentation. Existing Report 04/05/07
  contracts passed; no source workbook, DuckDB object, dependency, raw data,
  remote, push, deployment, or privacy contract changed.

## 2026-11-09 — Batch 46 updated sanitized public release candidate

- Prepared the independent 55-file candidate commit
  `9981819f07771440f51c67d3ab5d6b1c9423c03f` with all six approved numbered
  reports: `#national`, `#geographic`, `#urban-rural`, `#fleet-charging`,
  `#ev-adoption`, and `#operators`, plus the unnumbered `#quality` section.
- Added the approved district, regional EV-adoption, and privacy-safe operator
  contracts and deterministic Report 05/07 checks. The sanitized manifest
  omits raw-source, DuckDB, private-path, internal-report, and history metadata.
- Preserved the approved design, navigation, branding, map, Pages base path,
  dependency versions, and `echarts@5.6.0`. Reports 06 and 08 remain absent.
- Reconciled 117,662 equipment records and 211,253 charging-point slots;
  retained the `Withheld individual operators` suppression bucket without
  exposing individual/uncertain labels or identifying operator fields.
- Passed `npm ci`, `npm run check`, production build, Pages-base artifact/HTTP
  smoke, and static privacy scans. The computer-use browser host was
  unavailable, so interactive desktop/mobile/console QA remains open.
- No push, upload, workflow dispatch, deployment, source-workbook change,
  original-remote change, or history rewrite was performed. The public
  baseline remains the earlier four-route release.

## 2026-11-09 — Batch 45 Report 07 charging operator landscape

- Implemented the local `#operators` Report 07 route at the approved exact
  trimmed raw operator-label × federal-state × BNetzA snapshot-date grain.
  Raw labels remain separate and are never merged into inferred corporate or
  legal entities.
- Added the read-only `scripts/22_prepare_operator_export.py` pipeline and
  privacy-safe `operator_charging_2026_09_30.csv` contract. Organization-marker
  labels may be shown only after the privacy screen; compound labels, GbR and
  explicit person/household cues remain withheld, and individual/uncertain
  labels are grouped under the fixed `Withheld individual operators` bucket
  before public JSON/CSV generation. The contract contains 7,139 rows across
  5,756 buckets.
- Reconciled 117,662 equipment records, 211,253 point slots, 156,155 normal
  points and 55,098 fast points across all 16 states with zero duplicate,
  orphan or mismatch keys. Added `test:report07` to the dashboard check.
- Added operator KPI, methodology, architecture, data dictionary, data-quality,
  user-guide, status, roadmap, decision, README and private Persian reference
  updates. Concentration is documented only as a share within the published
  BNetzA register, never as total German market share.
- No Reports 06/08, dependency upgrade, push, deployment or source/DuckDB
  mutation was performed.

## 2026-11-09 — Batch 44 Report 05 regional EV adoption dynamics

- Added the local `#ev-adoption` Report 05 route with dated 16-state KBA
  regional EV stock dynamics for January, April and July 2026. Report 07 was
  not implemented; Reports 06 and 08 remain out of scope.
- Added prepared BEV/PHEV interval and January-to-July stock changes, safe
  percentage changes, passenger-car-denominator BEV penetration, penetration
  changes in percentage points, and state contribution to 16-state BEV change.
  The page also shows official Germany separately and preserves the `Sonstige`
  residual rather than assigning it to a named state.
- Added state/period selectors, clear/reset, KPI cards, development and
  absolute-versus-percentage charts, ranking, penetration-change view, and a
  sortable 16-state table with responsive styling and explicit stock-language
  limitations.
- Added the deterministic `evAdoption` browser contract and
  `npm run test:report05`; the preparation/check path validates 48 rows, 16
  states, three dates, reconciliations, formulas, contributions and
  zero/missing denominator handling. No DuckDB view, source XLSX, dependency,
  export schema, push, or deployment changed.

## 2026-11-09 — Batch 43 geographic drill-down and data-quality extension

- Added the charging-only historical BBSR district drill-down inside the
  existing `#geographic` route with state selection, search, sort, ranking,
  reset and responsive table behavior. The 16-state map and existing state
  interactions remain unchanged; no district geometry or district BEV ratio
  was added.
- Added the unnumbered `#quality` Data Quality & Methodology section with
  source inventory, source dates, reconciliation, coverage/mapping caveats,
  KPI definitions, privacy boundary and explicit status labels.
- Reused the validated 400-target/401-source BBSR export and existing
  dashboard preparation contract. Shared Trier stock remains unallocated, 24
  provisional mappings remain visible, and BNetzA is not described as a
  complete public-charger inventory.
- Added only `districts` and `meta.quality` to the browser JSON contract; no
  DuckDB view, crosswalk, raw workbook, export schema or dependency changed.
  Reports 05/07 are future handoff only; Reports 06/08 remain out of scope.
- Passed `npm run check`, production build, desktop/browser route QA and
  390×616 Chrome responsive emulation. `echarts@5.6.0` remains unchanged
  through `2026-12-04`; no push or deployment was performed.

## 2026-11-05 — Batch 42 public portfolio README and release-status follow-up

- Rewrote the public README as a professional Data Analyst portfolio README
  covering the project objective, analytical questions, official German data
  sources, preparation/validation approach, four interactive views, actual
  technologies, live dashboard, references, limitations, setup commands, and
  license/attribution links.
- Corrected the public `SNAPSHOT_STATUS.md` to `RELEASE_PUBLIC_VERIFIED` and
  reviewed `ATTRIBUTION.md` so the verified public repository is no longer
  described as an unpublished candidate. Preserved the four approved branding
  files, exact image hashes, the 34 screenshot exclusion, and the three unused
  icon exclusions.
- Kept the owner declaration that branding was generated with ChatGPT separate
  from the pre-existing Adobe publish-kit/export byte-match evidence, exact
  file identity, and contractual terms. No missing generation history was
  invented.
- Updated the original release documentation and private Persian reference to
  record this documentation-only public follow-up. No application source,
  KPI, dataset, asset, dependency, redesign, remote state, push, deployment,
  or history rewrite changed. The accepted `echarts@5.6.0` boundary remains
  unchanged through `2026-12-04`.

## 2026-11-05 — Batch 41 verified public release

- Recorded the first public release as `RELEASE_PUBLIC_VERIFIED` at the
  canonical dashboard URL
  `https://sonazariso.github.io/germany-ev-charging-dashboard/` and linked the
  public repository, release commit, successful Actions run, and all four
  report URLs in [`reports/batch41_release_verification.md`](reports/batch41_release_verification.md).
- Independently verified the public repository’s sanitized 46-file,
  zero-parent initial commit
  `a04ce063b305e60d4b304efb02dc7fdaa7c84eb9` and the specified GitHub Actions
  run `42016860923`, which completed successfully.
- Recorded the owner’s explicit confirmation that `#national`, `#geographic`,
  `#urban-rural`, and `#fleet-charging` opened successfully on Mac and iPhone.
  This is owner-confirmed availability, not an independent device or live
  interaction test.
- Confirmed that the public release contains no audited screenshots and no
  unnecessary `icon-192.png`, `icon-512.png`, or `icon-1024.png` files. No
  dashboard source, design, KPI, data, dependency, or history changed.
- Preserved the accepted `echarts@5.6.0` risk boundary through 2026-12-04;
  the Actions Node.js/runner warnings and the ECharts review are maintenance
  follow-ups.

## 2026-11-05 — Batch 40 final clean GitHub Pages repository preparation

- Prepared the validated 46-file release candidate at
  `../germany-ev-charging-analytics-release-candidate-20261105` as an
  independent local Git repository on `main` with the single root commit
  `a04ce063b305e60d4b304efb02dc7fdaa7c84eb9` and no configured remote.
- Adapted only the candidate Pages workflow and release guidance to
  `VITE_BASE_PATH=/germany-ev-charging-dashboard/` for the proposed
  `sonazariso/germany-ev-charging-dashboard` repository. The workflow now
  rejects unexpected generated artifacts and excludes the three unused icon
  sizes from the production artifact.
- Verified the exact 46-file staged/committed manifest, four approved branding
  hashes, absence of all 34 screenshots, private material, secrets, generated
  output, and original Git history. Application source, data/KPI values, map
  geometry, chart design, branding bytes, and dependency versions remain
  unchanged.
- Passed candidate `npm ci`, `npm run check`, the fresh Pages-base build,
  artifact/HTTP smoke, four-route Chrome rendering, 390px responsive checks,
  and Console review with only the known ECharts `5.6.0` listener advisories.
- Added [`reports/batch40_final_publication_preparation.md`](reports/batch40_final_publication_preparation.md)
  and updated publication/status/checklist documentation plus the private
  Persian reference. Publication remains `RELEASE_NO_GO`; no GitHub remote,
  push, Pages dispatch, upload, deployment, or live URL verification occurred.

## 2026-11-05 — Batch 39 public release blocker resolution

- Applied the owner decisions from `prompts/39.md`: keep ECharts `5.6.0`
  through `2026-12-04`, preserve the approved design and four routes, exclude
  all 34 screenshots and the three unused icon sizes, and do not publish the
  original local Git history.
- Restored the four directly used branding files to the sanitized candidate
  with their exact approved SHA-256 values. The owner’s declaration that all
  branding images were AI-generated for this project, the prior Adobe
  publish-kit byte-match record, current Adobe terms, and the no-apparent-mark
  visual check are recorded without inventing missing product/account metadata.
- Documented the exact 46-file candidate inventory, BNetzA/KBA/BBSR/GeoJSON
  source notices, required changed/derived statements, local hashes, and the
  official BBSR workbook usage evidence. No separate permission gate was added
  for source terms that already permit transformation/combination with the
  required notices.
- Re-ran source and isolated-candidate check/build validation. The candidate
  four-file branding guard passed; no screenshots, unused icons, raw
  workbooks, private files, local paths, Git history, `node_modules`, or
  generated `dist` entered the candidate. The release remains `RELEASE_NO_GO`
  because no remote, public repository, Pages dispatch, deployment, or live
  public-route verification is authorized or performed.
- Added [`reports/batch39_public_release_blockers.md`](reports/batch39_public_release_blockers.md)
  and updated the release/status, attribution, license, checklist, Pages, and
  private Persian reference records. The private reference remains outside Git.

## 2026-11-05 — Batch 38 sanitized public release preparation

- Validated the owner-approved Batch 35 responsive diff and committed only
  `web/src/pages/UrbanRuralView.tsx` and `web/src/styles.css` as
  `405fccae07e7be77aae9b799dc20d83c84ee58a0`.
- Prepared the independent blocked candidate at
  `../germany-ev-charging-analytics-release-candidate-20261105` with 42
  history-free files, minimal dashboard inputs, source notices, and a
  four-file Pages guard. It contains no screenshots, branding files, raw
  workbooks, private docs, secrets, local paths, `node_modules`, or `dist`.
- Recorded the owner’s AI-generation declaration for the branding, visual
  inspection findings, exact evidence gaps, and the decision not to infer
  legal clearance solely from AI generation. All 34 screenshots and all seven
  branding files are excluded from the candidate; four direct files remain a
  rights blocker and three unused sizes are excluded after dependency review.
- Rechecked BNetzA, KBA/DL-DE, BBSR, and GeoJSON attribution boundaries;
  preserved data values, dates, KPIs, analytic semantics, and `echarts@5.6.0`.
  The result remains `RELEASE_NO_GO`; no push, dispatch, deployment, or
  history rewrite was performed. Full evidence is in
  [`reports/batch38_sanitized_public_release.md`](reports/batch38_sanitized_public_release.md).

## 2026-11-05 — Batch 37 publication asset owner decision package

- Converted the Batch 36 inventory into a complete owner decision table for
  all 34 screenshots and seven branding files, with path, provenance evidence,
  runtime use, outgoing-history status, proposed action, and exact remaining
  evidence.
- Identified all 34 screenshots as safe exclusion candidates and the three
  unreferenced icon sizes as exclusion candidates after workflow-guard review;
  the four directly used branding files still require exact permission or
  cleared replacements.
- Traced the 19 outgoing commits against `origin/main`: the current remote
  contains only the older `web/public/favicon.svg`, while the outgoing history
  would newly expose the 41 current assets and the deleted hero/source-icon
  blobs. No history rewrite was performed.
- Recorded a sanitized snapshot/new-repository recommendation, the separate
  Batch 35 two-file validation/commit sequence, and the remaining source,
  dependency, Pages, and owner gates. No application, asset, dependency,
  remote, push, deployment, or history change was made.
- Added [`reports/batch37_publication_asset_decisions.md`](reports/batch37_publication_asset_decisions.md)
  and updated the publication, attribution, license, release-checklist,
  GitHub checklist, Pages boundary, project status, and private Persian
  reference records. The private reference remains outside Git.

## 2026-11-05 — Batch 36 asset-rights and publication-readiness audit

- Completed the read-only Git, outgoing-commit, dependency, source-notice and
  GitHub Pages workflow audit requested for public-release preparation. The
  owner-confirmed Batch 35 commit `f925a892ed4e78859eeede727769240490aced70`
  was the pre-audit `HEAD` and remains an ancestor of the documentation
  commit; only the two unstaged Batch 35 application paths remain
  uncommitted.
- Inventoried all 34 tracked visual-QA screenshots and seven active branding
  files with exact paths, file types/purposes, SHA-256 values, provenance
  evidence, runtime/artifact use, outgoing-commit status, rights evidence and
  next actions. All 41 remain `UNVERIFIED`; no image was deleted or replaced.
- Confirmed that screenshots are not in the Pages artifact, while the branding
  set is active in that artifact. The supplied branding archive establishes
  byte identity but not creator or redistribution permission. The release
  remains `RELEASE_NO_GO` until the exact asset inventory and source-derived
  release notices are approved or cleared.
- Rechecked the existing dependency boundary: Vite `7.3.7` is clear, direct
  ECharts `5.6.0` retains one moderate finding, and the prior owner acceptance
  remains bounded through `2026-12-04`. No dependency or application source
  changed. No push, upload, dispatch, deployment or history rewrite occurred.
- Added [`reports/batch36_asset_rights_publication_audit.md`](reports/batch36_asset_rights_publication_audit.md)
  and updated publication/status records plus the private Persian reference
  outside Git. The documentation-only changes are committed separately; the
  two application paths remain untouched and unstaged.

## 2026-11-05 — Batch 35 Report 03 mobile responsiveness fix

- Diagnosed Report 03’s mobile defects as desktop-sized ECharts plot margins
  and legend placement consuming nearly all of the narrow chart width. The
  existing BBSR table was horizontally scrollable, but its wide layout was
  visually clipped without a mobile scroll cue.
- Added a Report 03-only narrow-viewport branch: compact `Type 1`–`Type 4`
  axis labels with full names retained in the selector, tooltips and table;
  readable axis margins/ticks; a compact four-item mobile power-band legend;
  mobile label overlap protection; and an explicit horizontal table-scroll
  affordance. The desktop branch and all data/KPI/chart contracts remain
  unchanged.
- Passed `npm run check`, the Pages-base build, HTTP smoke for the 13-file
  artifact, 390px/400px browser emulation, desktop rendering, table scroll to
  the right-hand columns, and all four routes. On 2026-11-05, the owner then
  confirmed on an iPhone that all four reports opened, the Report 03 charts
  were readable without overlap, the BBSR table exposed all columns through
  horizontal scrolling, no unintended page-level horizontal scrolling was
  present, and touch interactions and filters worked correctly. All five
  Batch 35 mobile QA checklist items were explicitly approved, so the
  real-device status is now `PASSED` based on owner confirmation. No
  additional device tests or screenshots are claimed.
- Added `reports/batch35_mobile_responsive_qa.md` and updated project status.
  The private Persian KPI reference was updated outside Git only to record the
  owner-confirmed QA status; no KPI or data definition changed. No dependency,
  configuration, remote, push, upload, dispatch or deployment changed.

## 2026-11-04 — Batch 34 local preview repair and four-route QA

- Diagnosed the white page as a preview-mount mismatch: the Pages-base
  artifact correctly referenced `/germany-ev-charging-analytics/`, while the
  existing port 4180 Vite preview served `dist` at `/`. Chrome consequently
  failed to load the project-prefixed JavaScript module and React did not
  mount. Port 4178 was an already-running path-aware server and was preserved.
- Rebuilt with
  `VITE_BASE_PATH=/germany-ev-charging-analytics/ npm run build`, ran
  `npm run check`, and started a clean path-aware local preview on
  `0.0.0.0:4181`. HTML, JavaScript, CSS, JSON, GeoJSON, attribution, favicon,
  and all six branding assets returned HTTP 200.
- Chrome rendered `#national`, `#geographic`, `#urban-rural`, and
  `#fleet-charging`; the rebuilt page reported zero Console messages. The
  Mac LAN-IP hairpin check remained inconclusive, so real-device mobile QA is
  still owner-operated.
- Updated `reports/batch34_local_preview_validation.md`, project status, and
  the private Persian KPI reference. No application source, data, KPI,
  dependency, design, remote, push, upload, dispatch, or deployment changed.

## 2026-11-04 — Batch 33 final publication preflight

- Recorded `RELEASE_NO_GO` after reviewing the exact tracked inventory and the
  13-file Pages artifact. The four local routes, production smoke checks,
  deterministic check, root/Pages-base builds, current-tree/artifact privacy
  scan, and independent desktop hover pass are verified.
- Recorded the owner decisions to accept the documented historical paths, to
  accept the direct ECharts `5.6.0` moderate advisory only through
  `2026-12-04`, and to authorize publication only for assets with verified
  rights and attribution after all QA gates pass.
- Re-verified BNetzA, KBA, BBSR, and GeoJSON source-term evidence. Real-device
  mobile QA remains open; rights evidence remains open for 34 retained
  screenshots and seven active branding files. No app, data, dependency,
  history, remote, push, Pages dispatch, upload, or deployment changed.
- Started the LAN production preview at
  `http://192.168.178.67:4178/germany-ev-charging-analytics/` for owner mobile
  QA and updated the publication, attribution, license, checklist, decision,
  status, and private Persian reference records.

## 2026-11-04 — Batch 32 final public-release gate

- Prepared `BATCH32_READY_FOR_OWNER_SIGNOFF` with a definitive local gate
  matrix for the four actual hash routes: `#national`, `#geographic`,
  `#urban-rural`, and `#fleet-charging`. The result is still **NO-GO** for a
  shared public link until the unfilled owner decisions are resolved.
- Re-ran Node `22.23.4`/npm `10.9.9`, `npm ci`, `npm run check`, the default
  production build, the exact GitHub Pages project-subpath build, production
  route/asset smoke, the generated-file guard, and the current ECharts source
  scan. No application, dependency, data, KPI, or asset file changed.
- Confirmed public `origin/main` at `1d63919bcf0…` versus the validation
  baseline local `main` at `f06c6f8c33…` (13 local commits ahead), then created
  the local Batch 32 documentation commit; the current local branch is 14
  commits ahead. The manual-only workflow name, permissions, base path and
  artifact contract remain local, and the candidate Pages URL is HTTP 404.
- Rechecked source rights and active-asset scope. BNetzA/KBA/GeoJSON terms are
  documented; BBSR availability was inconsistent (web source check HTTP 503;
  direct Node link probe HTTP 200); exact derived-data, coordinate, map,
  screenshot and branding release approval remains pending. The former hero is
  absent from the active artifact.
- Classified the five historical path exposures, found zero high-confidence
  secret-format matches and zero sensitive filenames across 40 reachable
  revisions, and redacted the remaining disposable Batch 30 worktree path.
  No history rewrite or force-push was performed.
- Updated the final gate report, publication/readiness/checklist, attribution,
  license, limitations, status, changelog, and the private Persian KPI
  reference outside Git. No push, workflow dispatch, upload or deployment was
  performed.

## 2026-11-04 — Batch 31 publication sign-off, mobile QA & ECharts decision

- Recorded `BATCH31_PARTIAL` and a grounded publication `NO-GO`: the exact
  four local routes, current `HEAD`/Batch 30 commit, workflow contract, source
  boundaries, clean-checkout builds, root/Pages-base preview smoke, and fresh
  Node/npm validation were rechecked.
- Rechecked BNetzA, KBA, BBSR local-record, map, code-license, derived-data,
  screenshot, and branding scopes. BNetzA/KBA/map terms and the preserved BBSR
  record are documented, while exact release-asset redistribution and source
  notice approval remain open; the BBSR page returned HTTP 503 during the
  current external check.
- Reclassified the five reachable historical path exposures: no credential
  pattern or sensitive source-file name was found, but personal/private paths
  remain owner-decision-required. The least disruptive proposed route is a
  separately backed-up isolated rewrite; no rewrite or force-push was run.
- Kept main `echarts@5.6.0` unchanged. Fresh `npm audit --json` still reports
  exactly one moderate finding. The isolated Batch 30 `6.1.0` result remains
  evidence only; the proposed risk-acceptance deadline remains
  `2026-12-04` and is not automatically approved or extended.
- Added the Batch 31 report and updated current attribution, license,
  publication-checklist, status, changelog, and the private Persian KPI
  reference outside Git. Real mobile and independent desktop hover/click QA
  remain unverified; no source-code push, Pages dispatch, deployment, or local
  commit was performed.

## 2026-11-04 — Batch 30 ECharts advisory exposure and compatibility trial

- Recorded `BATCH30_PARTIAL`. The main tree remains on
  `echarts@5.6.0` with one moderate direct-production advisory; source review
  found no `type: 'lines'` series or other current Lines-series preconditions
  in the four reports.
- Tested `echarts@6.1.0` only in a disposable worktree. `npm ci`, full and
  production-only audits, `npm run check`, root and Pages-base builds, four
  route renders, representative interactions, data identity and desktop visual
  comparison passed with no observed design change.
- The available browser UI supplied a 150% responsive-layout proxy rather than
  a true device-width/mobile viewport, and did not expose an independent
  pointer-hover capture. The proposed decision is owner-approved v6.1.0 as a
  separate dependency-only follow-up; interim risk acceptance is time-limited
  through 2026-12-04.
- Added the Batch 30 report and updated the decision/publication registers,
  project status and private Persian reference outside Git. No main
  application, design, CSS, asset, data, dependency, remote, push, upload or
  deployment changed.

## 2026-11-04 — Batch 29 dependency security remediation and validation

- Reproduced the dependency security baseline with Node.js `22.23.4`, npm
  `10.9.9`, `npm ci`, full and production-only JSON audits, `npm ls`, registry
  metadata and upstream advisory/release evidence.
- Updated only the direct development dependency Vite from `7.1.7` to `7.3.7`
  and its required locked `esbuild` transitive dependency from `0.25.12` to
  `0.28.2`. The Vite findings no longer appear in `npm audit`.
- Kept production `echarts@5.6.0` unchanged because its only audited fix is
  `6.1.0`, a major release with breaking visual/option behavior. The remaining
  `GHSA-fgmj-fm8m-jvvx` / `CVE-2026-45249` moderate finding is recorded for
  owner approval and a separate compatibility/visual-QA pass.
- `npm run check`, root build, Pages-base build, four-route browser QA at 100%
  zoom, root/Pages HTTP asset probes and deterministic dashboard/export
  fingerprints passed. The full and production-only audits remain non-zero
  with exactly one moderate ECharts finding; result: `BATCH29_PARTIAL`.
- Updated the dependency inventory, active setup/reproducibility/publication
  documents, roadmap, status, changelog, the Batch 29 report and the private
  Persian reference outside Git. No dashboard code, design, CSS, assets, data,
  workflow, remote, push, upload or deployment changed.

## 2026-11-04 — Batch 27.1 Report 04 status-only redesign

- Superseded the active Batch 27 expansion simulator and changed Report 04 to
  an observed regional-distribution view only. The simulator, target inputs,
  scenario charts, proposed-addition calculations, and recommendation copy are
  removed from the runtime; the old Batch 27 report and decision remain as
  historical evidence.
- Kept the three national KPI cards, 16-state scope, linked state highlighting,
  keyboard-accessible sortable table, source-date badges, compact green design,
  and no-map boundary. Added BEV share, charging-point share, and signed
  percentage-point difference to the state table.
- Replaced the main chart with a zero-baseline diverging share-difference chart
  and added a toggle to the dated `CONTEXT_ONLY` BEVs-per-point ratio. Replaced
  the long visible methodology with one concise limitation and a collapsible
  Methodology & Data Limitations section.
- Added preparation assertions and `npm run test:report04` for 16 states,
  2,362,218 BEVs, 211,253 points, 100% shares, near-zero difference sum,
  Nordrhein-Westfalen `+2.66 pp`, Berlin `−1.31 pp`, and both source dates.
- Local `npm run check`, `npm run build`, data reconciliation, browser QA at
  100% zoom, and `git diff --check` passed. No raw source, DuckDB, database
  schema, dependency, remote, upload, deployment, or unrelated route change was
  made.

## 2026-11-04 — Batch 28 publication-readiness and blocker resolution

- Audited the current Batch 27 handoff, verified that local commit `9d86cea4`
  is the parent of the local Batch 27 commit `b2eed1d`, and found no
  uncommitted Batch 27 application or documentation files at audit start; the
  four committed routes are the publication baseline. Separate concurrent
  Report 04 application/test changes appeared later and were preserved outside
  the Batch 28 commit.
- Audited all reachable Git history and the five previously identified
  personal-path exposure points. No credential, API token, private key, raw
  workbook, DuckDB/WAL or private-project file was found in reachable objects;
  history cleanup remains an owner-approved, backup-first decision.
- Reviewed authoritative source/license evidence for BNetzA, KBA, BBSR and
  the local GeoJSON, while keeping derived-extract, coordinate, screenshot and
  owner-supplied icon redistribution approval open. MIT remains distinct from
  source-data terms.
- Removed only the stale
  `dist/assets/ev-charging-hero.png` assertion from the manual Pages workflow;
  permissions, Node 22 setup, repository base path, source-data inputs and
  current branding guards remain unchanged.
- Node.js `22.23.4` and npm `10.9.9` were found at `/usr/local/bin`. In a
  disposable clean clone, `npm ci`, `npm run check`, the root build, and the
  `/germany-ev-charging-analytics/` Pages-base build passed. `npm audit --json`
  reports one moderate direct `echarts@5.6.0` advisory and one high direct
  `vite@7.1.7` advisory. No dependency, React/TypeScript/CSS, asset, data,
  remote, push, upload or deployment change was made by Batch 28;
  `npm audit fix --force` was not run. The concurrent Report 04 paths were not
  authored, staged or validated by this batch.
- Root and project-subpath preview smoke checks returned HTTP 200 for all four
  hash URLs and the local dashboard JSON, GeoJSON, favicon and icon assets.
- Updated the active publication documents and the private Persian reference
  outside Git. Result: `BATCH28_PARTIAL`; no live Pages URL is claimed.

## 2026-11-04 — Batch 27 Report 04 fleet and charging dashboard (superseded by Batch 27.1)

- Added the hash-routed `#fleet-charging` page, “EV Fleet & Charging
  Infrastructure Alignment,” as one compact page with Regional Infrastructure
  Comparison and Hypothetical Infrastructure Expansion Simulator sections.
- Reused the validated `stateComparison` and `stateCharging` contracts to
  derive the 16-state totals 2,362,218 BEVs, 211,253 charging-point slots and
  the approximately 11.18 `CONTEXT_ONLY` BEVs-per-point ratio. `Deutschland`
  and `Sonstige` remain outside the state scope.
- Added a zero-baseline all-state ratio ranking, exact tooltip labels, linked
  sortable/keyboard-accessible comparison table and clear-selection behavior.
- Added an empty-by-default simulator with all-state/one-state scope, positive
  target validation, reset, independently calculated `CEIL`/`MAX(0, ...)`
  state arithmetic, scenario ranking and detail table. No official adequacy
  threshold, map, BBSR vehicle join, raw export, DuckDB object or investment
  claim was added.
- Updated the active Report 04 design contract, dashboard architecture, user
  guide, reproducibility/publication routes, KPI/decision records, README,
  project status and this changelog. `npm run check`, `npm run build`, local
  Chrome interaction QA and `git diff --check` passed. No remote, upload,
  deployment or publication occurred.

## 2026-11-04 — Batch 26 documentation-only audit

- Audited the active three-report React/TypeScript/Vite/Apache ECharts product
  against the implementation: `#national`, `#geographic` and `#urban-rural`,
  with exact source inputs, snapshot dates, KPI definitions, interactions and
  limitations recorded in the active documentation.
- Reconciled README, architecture, methodology, reproducibility, user-guide,
  roadmap, status, release and publication documents with the current web-only
  delivery path; retained Tableau material only as labeled historical evidence.
- Recorded the public repository check, candidate Pages HTTP 404, manual-only
  workflow, stale hero-file guard, GitHub Desktop review flow and the absence of
  a verified live sharing URL. No push, dispatch or deployment occurred.
- Updated the private Persian KPI reference outside Git. No application code,
  styles, assets, dependencies, workflow, source data, KPI value or remote
  state changed.

## 2026-11-04 — Batch 25.1 hero removal, layout optimization and Report 04 design

- Removed the shared photographic hero/banner from the React shell and deleted
  the unused `web/public/assets/ev-charging-hero.png` asset. The header icon,
  compact report titles, source-date pills and methodology notes remain.
- Tightened shared desktop spacing without changing KPI formulas, validated
  dashboard data, BBSR charging-only logic, state mappings, palette or chart
  interactions. The first KPI/chart regions now begin about 156–161 px earlier;
  route content footprints reduce by 184–191 px.
- Added [`docs/report04_fleet_charging_design.md`](docs/report04_fleet_charging_design.md)
  as a **DESIGN PROPOSAL — NOT IMPLEMENTED** for 04A regional alignment and
  04B user-selected hypothetical expansion scenarios. No route, simulator,
  threshold, data join or new export was added.
- Captured before/after screenshots and exact-size local QA measurements in
  [`reports/batch25_1_visual_qa.md`](reports/batch25_1_visual_qa.md). `npm run
  check`, `npm run build`, data reconciliation and `git diff --check` passed;
  no remote, upload, deployment or publication occurred.

## 2026-11-04 — Batch 25 web-only architecture and branding migration

- Finalized the active stack as Python/DuckDB → validated dashboard CSV exports
  → deterministic JSON → React/TypeScript/Vite/Apache ECharts → manual
  GitHub Pages. The browser does not query DuckDB and Tableau is retained only
  as explicitly labeled historical evidence.
- Migrated the nine Batch 19 export contracts and two Batch 21 presentation
  files from `data/exports/tableau/` to `data/exports/dashboard/`; all copied
  files matched their source-relative SHA-256 values and the historical export
  version identifier was preserved.
- Renamed the active generators to
  `scripts/19_prepare_dashboard_data.py` and
  `scripts/21_prepare_dashboard_overview.py`, updated the web preparation path,
  and added neutral validation reports without changing source values.
- Installed the supplied exact color-only icon recoloring under
  `web/public/branding/` and kept the approved hero photograph unchanged.
  Updated base-aware favicon/header references and the manual Pages artifact
  guard for the full branding set.
- Added the GitHub Desktop/Pages deployment guide and recorded remaining
  history, licensing, dependency-audit, Pages-settings and owner-approval
  blockers. No push, force-push, dispatch, deployment or upload occurred.

## 2026-11-04 — Batch 25 urban/rural charging dashboard

- Added the hash-routed `#urban-rural` React page, “Urban vs. Rural Charging
  Infrastructure,” alongside the existing National Summary and Geographic View.
- Added a deterministic frontend contract for the historical BBSR 2025
  harmonization: 400 target units, 401 BNetzA source components and 211,253
  charging points, with exact Type 1–4 counts and fast-share values.
- Derived the four exclusive point-power bands from the validated nested
  thresholds and added KPI cards, absolute/100%-stacked charts, comparison
  table, findings, limitations, confined tooltips and linked keyboard-accessible
  selection.
- Passed `npm run prepare:data`, `npm run check`, `npm run build` and local
  browser/viewport QA at 1440×900 and 1920×1080. No DuckDB, raw source,
  reference export, KBA join, remote, upload, deployment or publication changed.
- Added the Batch 25 validation report and updated the project/design/
  architecture/KPI/roadmap/dashboard documentation. The private Persian KPI
  reference was updated outside Git and was not staged.

## 2026-11-04 — Batch 24 Codex publication preparation

- Integrated the owner-supplied charging hero and project icon under
  `web/public/assets/`; the icon is used in the header/favicon and the hero is
  a cropped, decorative top-page banner with verified HTML copy.
- Rehearsed the root and `/germany-ev-charging-analytics/` Vite builds, served
  the latter under its matching local subpath, and verified HTTP 200 responses
  for both dashboard JSON files and both brand assets.
- Replaced the Pages workflow with the supplied `workflow_dispatch`-only
  workflow, including `npm ci`, `npm run check`, subpath build and generated
  file guards. No workflow dispatch, upload or deployment was performed.
- Audited the five historical personal-path change points, redacted the one
  current report reference, and documented the required owner-approved
  history cleanup, source/asset licensing review and npm audit findings.
- Preserved the validated KPI values, source dates, geographic mappings,
  DuckDB, raw sources and Batch 19 exports. No remote or publication action
  occurred.

## 2026-11-04 — Batch 24.1 executive UI polish

- Corrected chart tooltip presentation across both dashboard routes: labels and
  numerical values now occupy separate readable columns, including the
  `BEV penetration 5.28%` case, and all seven ECharts tooltips are confined to
  their chart regions so they do not escape into the fixed navigation or
  viewport.
- Replaced the global focus reset with a transparent mouse-focus baseline and
  preserved visible lime-yellow `:focus-visible` indicators for keyboard users;
  active navigation styling remains unchanged.
- Added an explicit `16 states · Scroll to view all 16 states` cue linked to the
  exact-value table and kept the native bounded scroller, sorting, data bars and
  keyboard state selection intact. The table header scrolls naturally to avoid
  a browser-specific sticky-header paint artifact found during QA.
- Passed `npm run check` and `npm run build`. Live local Chrome interaction QA
  and exact 100%-scale captures at 1440×900 and 1920×1080 found no page-level
  horizontal overflow or unexpected layout shift. The existing non-blocking
  ECharts chunk-size advisory remains.
- Updated the design, user-guide, reproducibility and project-status documents;
  added the final report and four exact-size QA captures. No source data,
  DuckDB object, KPI formula, Batch 19 export, remote, upload, deployment or
  publication changed.

## 2026-11-04 — Batch 24 web visual refinement

- Applied the approved green visual system across the local React dashboard:
  forest `#41653E`, sage `#85AC75`, light sage `#A8C99D`, warm cream
  `#F1EDC6`, deep forest `#183A0B`, medium forest `#37601F`, olive green
  `#98B638` and lime yellow `#E2E049`.
- Tightened the responsive layout for desktop widths, kept navigation visible
  during natural scrolling, removed page-level horizontal overflow, and made
  the state table dense with bounded scrolling, keyboard selection, sorting and
  visible data bars.
- Corrected chart readability without changing source values: all four donut
  segments are visible by default, EV history uses explicit 0.5M ticks through
  2.5M, power/status charts use zero baselines, and `In Wartung` remains
  visible at exactly 20 records.
- Added the compact below-map green legend and retained all 16 federal states,
  shared state selection and accessible focus behavior.
- Added `reports/batch24_web_visual_refinement.md` and exact-size local browser
  captures under `reports/batch24_visual_qa/` for 1440×900, 1920×1080 and
  2560×1600, plus native 100% scrolled-state evidence.
- Passed `npm run check`, `npm run build`, numerical contract validation and
  local Chrome interaction/visual QA. No raw/reference data, Batch 19 export,
  DuckDB object, KPI formula, Tableau asset, remote, upload or publication
  changed.
- Added the public setup, user-guide, KPI-summary, limitations, attribution,
  license-choice, GitHub Pages, release-checklist, publication-readiness,
  contribution and security documents, plus a manual-only Pages workflow.
- Recorded `GITHUB_DOCS_PARTIAL`, `WEB_DASHBOARD_VERIFIED`, and
  `PUBLICATION_NOT_READY`. The current-tree privacy scan found no credentials,
  raw workbooks, DuckDB/WAL files, large binaries or real personal paths; five
  reachable historical commits retain personal-path strings and require an
  owner-approved cleanup plan with a separately verified backup before
  publication. The existing `origin` remote was not changed; no fetch, push,
  upload, deployment or publication occurred.

## 2026-11-03 — Batch 23 local web dashboard

- Added the local React/TypeScript/Vite dashboard under `web/` with `#national`
  and `#geographic` routes, responsive layout, Lucide icons, ECharts charts,
  interactive power-band and state selection, a local 16-state choropleth,
  ranking, comparison table and keyboard-accessible state rows.
- Added `web/scripts/prepare-data.mjs`, which validates the six approved Batch
  19/21 CSV inputs, reconciles exact totals and writes deterministic
  `web/public/data/dashboard.json` with source hashes, dates and provenance.
- Added the locally verified GeoJSON asset and attribution record under
  `web/public/data/`, plus the dashboard package/lockfile and development
  instructions.
- Added `docs/web-dashboard-architecture.md`,
  `docs/web-dashboard-design.md`, and
  `reports/batch23_web_dashboard_validation.md`; updated the README, project
  status, architecture, KPI/geographic methodology, reproducibility and
  roadmap documentation.
- Passed data preparation, TypeScript, Vite production build and local Chrome
  inspection of both routes. The ECharts chunk-size notice is non-blocking.
  No DuckDB object, source/reference file, Batch 19 export, Tableau asset,
  remote, upload or publication changed.

## 2026-11-03 — Batch 22.6 Tableau worksheet visual capture

- Added [`reports/batch22_6_tableau_worksheet_visual_capture.md`](reports/batch22_6_tableau_worksheet_visual_capture.md), documenting the read-only activation of the existing `Tableau - Book10` window, full-display capture, native window-targeted capture failure, exact-bounds control capture, Accessibility/menu inspection and ScreenCaptureKit fallback result.
- Validated `CANVAS_VISIBLE: NO`: `/usr/sbin/screencapture` produced a valid 2560 × 1600 display PNG, but the Tableau window body was absent; CoreGraphics reported the on-screen window's sharing state as `0` (`kCGWindowSharingNone`), and `screencapture -l` returned `could not create image from window`.
- Recorded limited worksheet-context evidence (`Window → Sheet 1` and listed `national_charging_2026_09_30` data source) without claiming visual canvas visibility. Rows/Columns shelves, Marks card, Data pane, fields and worksheet tabs remain unavailable for safe visual grounding; recommendation is `NO-GO` for the current local GUI capture route.
- Updated the project status, roadmap, reproducibility guide, Tableau handoff, root README, decision log and private Persian reference outside Git. No workbook, worksheet, data source, preference, permission, MCP configuration, source, export, database object, remote, upload or publication changed.

## 2026-11-03 — Batch 22.5 Local Tableau GUI automation capability check

- Added [`reports/batch22_5_local_automation_capability_check.md`](reports/batch22_5_local_automation_capability_check.md), documenting the exact VS Code/Codex automation host, built-in macOS automation options, effective Accessibility/Screen Recording/Automation results, Tableau window detection, Accessibility-tree findings, screenshot test and safe cleanup.
- Recorded `LOCAL_AUTOMATION_PARTIAL`: the current VS Code Codex host can read Tableau UI state and capture the screen, but the blank `Tableau - Book1` start pane exposed no worksheet-tab strip or field pane, so tab selection, field dragging, dashboard layout and native save/reopen remain untested.
- Updated the project status, architecture, decision log, roadmap and Tableau handoff. No ChatGPT Work/CUA operation, permission change, MCP retry, preference write, workbook, datasource, source, export, database object, remote, upload or publication changed.

## 2026-11-03 — Batch 22.4 Tableau External Client API diagnosis

- Added [`reports/batch22_4_tableau_external_api_diagnosis.md`](reports/batch22_4_tableau_external_api_diagnosis.md), documenting the read-only source, preference, plist-precedence, startup-log, discovery and official-documentation evidence.
- Confirmed the immediate startup reset sequence: Tableau Desktop 2026.3.0 initializes `FreeEditionActive`, restores `Settings.ExternalApiEnabled=0`, and publishes no External Client API discovery file. The exact undocumented internal product rule is explicitly qualified.
- Recorded that no supported Free Edition method for keeping this API enabled was found. Preference retries, binary changes, credential fabrication and security bypasses remain prohibited; a supported paid Desktop decision or approved GUI fallback is the next owner gate.
- Updated the README, project status, architecture, decision log, roadmap and Tableau handoff documentation. No project data, schema, export, workbook, screenshot, remote, upload or publication changed.

## 2026-11-03 — Batch 22.3 (partial)

- Added [`reports/batch22_3_tableau_external_api_validation.md`](reports/batch22_3_tableau_external_api_validation.md), documenting the exact Tableau preference domain, validated backup, enablement attempt, restart, discovery checks, MCP results, rollback and blocker.
- The owner-approved `Settings.ExternalApiEnabled` integer write read back as `1` immediately, but Tableau Desktop 2026.3.0 reverted it to `0` during startup. No External Client API discovery file or live Desktop session appeared; headless template discovery remained available.
- Recorded `EXTERNAL_API_SETUP_PARTIAL`. No authoring tool, workbook, database, CSV export, source crosswalk, screenshot, remote, upload or publication changed.

## 2026-11-03 — Batch 22.2 (partial)

- Added [`reports/batch22_2_tableau_mcp_setup.md`](reports/batch22_2_tableau_mcp_setup.md), documenting the official Tableau MCP `v5.3.0` source build, local Node.js runtime, Codex stdio registration, tool discovery and the blocked live Desktop handshake.
- Completed `npm ci`, `npm run build:desktop`, and the headless MCP initialize/tools/template checks. The live `list-instances` check stopped because Tableau Desktop 2026.3.0 has `Settings.ExternalApiEnabled=0` and publishes no External Client API discovery file.
- Recorded `MCP_SETUP_PARTIAL`; no authoring call, workbook, database, export, source crosswalk, screenshot, remote, upload or publication changed. No local documentation commit was created because the live validation did not pass.

## 2026-11-03 — Batch 22.1

- Added [`reports/batch22_1_tableau_desktop_mcp_feasibility.md`](reports/batch22_1_tableau_desktop_mcp_feasibility.md), a read-only investigation of the official Tableau Desktop Authoring MCP, its native worksheet/dashboard/calculation/template/save surface, macOS External Client API behavior, local runtime/configuration state, compatibility uncertainty and limitations for the two approved dashboards.
- Recorded a `CONDITIONAL GO`: the official Desktop MCP is the preferred native authoring route, but Node.js/npm >=22.7.5, an isolated source build, one local Codex stdio entry, a running Tableau Desktop 2026.3 session and a live capability/readback smoke test still require approval.
- Updated the Tableau executive-overview specification, Tableau handoff README, architecture, decision log, project status and root README with the conditional route, safety boundaries and exact verification sequence.
- Confirmed that no package, Codex setting, macOS permission, database object, source/reference file, Tableau workbook, screenshot, remote, upload or publication changed.

## 2026-11-03 — Batch 21

- Added `scripts/21_prepare_tableau_overview.py`, a deterministic read-only preparation and validation script for the approved `01 — National Summary` and `02 — Geographic View` dashboards.
- Added the mutually exclusive four-band presentation contract at `data/exports/tableau/preparation/power_band_distribution_2026_09_30.csv` and the published equipment-status contract at `data/exports/tableau/preparation/equipment_status_breakdown_2026_09_30.csv`.
- Added `docs/tableau-executive-overview.md` with exact source files, worksheet definitions, fields, aggregations, calculations, design tokens, dashboard geometry, geographic safeguards and manual Tableau Desktop steps.
- Added `reports/batch21_tableau_overview_validation.md` with `DATA_PREPARATION_PASS`, source/export checksums, national and 16-state reconciliations, actual 33-row KBA history validation, derived hashes and screenshot/workbook status.
- Confirmed 117,662 equipment, 211,253 points, all four mutually exclusive power bands, 9,215.4173 MW, national July BEV/PHEV 2,365,047/1,226,863, sixteen-state July BEV/PHEV 2,362,218/1,225,241, and the 2,829 `Sonstige` BEV distinction.
- Confirmed no Batch 19 CSV, DuckDB, raw source, reference crosswalk, backup, remote, upload or publication changed. Tableau Desktop is installed, but no approved authoring bridge was available; no `.twb`, `.twbx` or screenshot is claimed.
- Updated the README, project status, architecture, Tableau semantic/relationship documents, KPI catalog, data dictionary, decisions, roadmap, reproducibility guide, data-source notes, Tableau handoff README and the private Persian reference outside Git.

## 2026-11-03 — Batch 20

- Added the design-only Tableau semantic model specification in `docs/tableau-semantic-model.md`, with separate subject models, date roles, measure behavior, alternative-model evaluation, and future implementation prerequisites.
- Added `docs/tableau-fact-dimension-catalog.md` and `docs/tableau-relationship-design.md`, including logical fact/dimension grains, actual source keys and fields, relationship contracts, cardinality assumptions, filter paths, and Mermaid diagrams.
- Added `reports/batch20_kpi_model_mapping.csv` with exactly one mapping row for each of the 59 Batch 18 KPI IDs, preserving publication status and documenting facts, dimensions, formula, calculation location, filters, dates, risks, and readiness.
- Added `reports/batch20_semantic_model_validation.md` and `reports/batch20_architecture_decision.md` with measured export/key/reconciliation/fingerprint validation and the recommendation to use separate validated Tableau data sources initially.
- Updated the README, architecture, data dictionary, KPI catalog, decision log, roadmap, reproducibility guide, and project status. Updated the private Persian reference outside the repository with the Batch 20 fact/dimension and relationship guidance.
- Confirmed no DuckDB object/schema/data, Batch 19 CSV, raw source, Crosswalk, Tableau asset, dependency, dataset, remote, or upload changed. No private Persian file is tracked or staged.

## 2026-11-03 — Batch 19

- Added `scripts/19_prepare_tableau_data.py`, a deterministic read-only exporter that inspects required DuckDB objects, protects approved source fingerprints, keeps equipment and point grains separate, validates expected grains, and fails on unsafe or missing inputs.
- Added nine Tableau-ready CSVs under `data/exports/tableau/`: national/state charging, historical BBSR district/type charging, KBA state/registration-region stock, the validated state comparison, temporal sensitivity, and the optional 33-observation national KBA history.
- Added `data/exports/tableau/export_manifest.json`, `reports/batch19_tableau_export_contracts.md`, and `reports/batch19_tableau_data_validation.md` with row grains, keys, columns, dates, checksums, publication statuses, relationship rules, measured reconciliation and limitations.
- Validated 117,662 equipment records, 211,253 point slots, all power bands, 9,215.4173 MW, 16 states, 400 BBSR historical units from 401 source components, 48 KBA state/date rows, 1,200 KBA registration-region/date rows, 16 temporal rows and 33 national-history rows.
- Preserved Hanau/Main-Kinzig historical consolidation, corrected Kassel city category, separate Trier charging components, and the no-allocation rule for KBA `07211`. No KBA stock was joined to BBSR.
- Confirmed the DuckDB SHA-256 remained `5d2dc0b3c5800499bf3d2e41fd82a899315bcb713c267572ade7dc1b4c6a66d3`, all approved input fingerprints matched, and the second export execution was byte-identical. No dependency, dataset, DuckDB object, source workbook, reference table, remote, upload, Tableau asset or publication changed.
- Updated the English documentation and private Persian KPI catalog outside Git. Existing canonical KPI readiness statuses remain unchanged.

## 2026-11-03 — Batch 18

- Added `reports/batch18_analytics_readiness_review.md`, `reports/batch18_kpi_readiness_register.csv`, `reports/batch18_historical_data_feasibility.md`, `reports/batch18_tableau_analysis_candidates.md`, and `reports/batch18_readiness_decisions.md`.
- Consolidated the validated Batches 01–17 evidence into a deterministic 59-row KPI readiness register with `HEADLINE_READY`, `HEADLINE_READY_WITH_DATES`, `CONTEXT_ONLY`, `EXPLORATORY`, and `NOT_SUPPORTED` statuses.
- Preserved the distinction between equipment records, populated charging-point slots, declared maximum connector-power classes, KBA registered stock, BBSR historical target geography, and the published-register coverage limitation.
- Decided that BEVs per registered charging point is `CONTEXT_ONLY`, temporal survivor-cohort metrics are `EXPLORATORY`, and adequacy/shortage/surplus, utilization, demand and causal claims are `NOT_SUPPORTED`.
- Decided that genuine historical infrastructure-panel development is `BLOCKED` with the current single BNetzA snapshot; documented the multiple-snapshot, identity, removal, attribute-history and completeness prerequisites without implementing a panel.
- Documented the supported Tableau source grains, state/KBA/BBSR join risks, five-page question-led narrative recommendation, distinctive analytical candidates and deferred work. No Tableau asset or extract was created.
- Updated the README, KPI catalog, data sources, data dictionary, data quality, analysis findings, geographic methodology, decisions, roadmap, reproducibility guide, project status and the private Persian KPI catalog outside Git.
- Verified the required Batch 17 commit `ed0320fc956ad5da733bf933c88dec22dcb7f4c7`, clean initial worktree, absent remote, unchanged source/reference fingerprints, read-only DuckDB access and unchanged database hash. No dependency, dataset, raw source, reference crosswalk or remote publication changed.

## 2026-11-03 — Batch 17

- Added `scripts/17_analyze_temporal_kpi_validity.py`, a deterministic read-only analyzer for temporal compatibility between KBA registered passenger-car stock and the BNetzA September charging register.
- Added `reports/batch17_temporal_kpi_validity.md`, `reports/batch17_equipment_commissioning_cohorts.csv`, `reports/batch17_state_temporal_sensitivity.csv`, `reports/batch17_kpi_publication_decisions.csv`, and `reports/batch17_vehicle_stock_denominator_sensitivity.csv`.
- Audited the actual equipment-level commissioning-date field and preserved raw values: 117,662 nonblank values, 0 parsing failures, 0 future dates, 2,762 equipment and 4,888 point rows after the inclusive 2026-07-01 cutoff, and 80 equipment records exactly on the cutoff.
- Reconciled the full 2026-09-30 publication with the retrospective September-survivor cohort: 117,662 equipment / 211,253 points published versus 114,900 equipment / 206,365 retained survivor points; maximum-per-point bands and all equipment statuses remain visible.
- Documented the 91-day KBA/BNetzA mismatch, the absence of point-level activation dates, state ranking/outlier sensitivity, fixed-September vehicle-stock illustration, unsupported historical interpretations, and chart warning labels. BEVs per point is `CONTEXT_ONLY` secondary context; power/ranking/share/correlation comparisons are `EXPLORATORY_SENSITIVITY`; adequacy/shortage/surplus is `NOT_SUPPORTED`.
- Validated exact KBA January/April/July and July national/16-state/`Sonstige`/400-region scopes, source-aware point integrity, six source fingerprints, unchanged DuckDB bytes, and deterministic outputs. No source workbook, Crosswalk, DuckDB object, dependency, remote, upload, Tableau asset, or publication changed.
- Updated the README, findings, KPI catalog, data quality, data sources, geographic methodology, decision log, roadmap, project status, reproducibility documentation, and the private Persian KPI catalog outside Git.

## 2026-11-03 — Batch 16

- Added `scripts/16_analyze_state_ev_charging_alignment.py`, a deterministic read-only analyzer that pre-aggregates KBA FZ 27.2 July 2026 passenger-car stock and BNetzA September 2026 infrastructure separately at the 16-state grain before joining.
- Added `reports/batch16_state_ev_charging_alignment.md`, `reports/batch16_state_comparison.csv`, `reports/batch16_national_reconciliation.csv`, and `reports/batch16_state_associations.csv` with the complete state KPI comparison, national/16-state/`Sonstige`/400-region reconciliation, outlier tables, descriptive Pearson/Spearman associations, denominator safeguards, KPI evaluation, and source fingerprints.
- Reconciled 117,662 equipment records, 211,253 declared/populated points, 156,155 normal points, 55,098 fast points, 40,950 points >=150 kW, 6,950 points >=350 kW, and 9,215.4173 MW; reconciled July KBA national, 16-state, `Sonstige`, and 400-region passenger-car/BEV/PHEV totals.
- Documented the primary 16-state benchmark of 2,362,218 BEVs / 211,253 registered points = 11.18 BEVs per point and kept the published-national 2,365,047-BEV benchmark separate because it includes 2,829 `Sonstige` BEVs.
- Verified exactly 16 state joins, maximum-per-point power definitions, equipment statuses, safe ratio denominators, unchanged source fingerprints, unchanged DuckDB bytes, and byte-identical second-run outputs. No DuckDB object, raw workbook, geographic Crosswalk, BBSR layer, dependency, remote, upload, Tableau asset, or publication changed.
- Updated the English README, findings, KPI catalog, data-quality, geographic-methodology, decision, roadmap and project-status documentation, plus the private Persian KPI catalog outside Git.

## 2026-11-03 — Batch 15

- Added `scripts/15_analyze_kba_ev_stock.py`, a deterministic read-only analyzer for the three local KBA FZ 27 releases dated 2026-01-01, 2026-04-01, and 2026-07-01.
- Added `reports/batch15_kba_ev_stock_analysis.md` and five diagnostic CSVs covering worksheet capabilities, national trends, federal-state metrics, 400 KBA registration-region metrics, and FZ 27.5 ownership composition.
- Reconciled national, 16-state, `Sonstige`, and 400-region passenger-car/BEV/PHEV totals; confirmed 400 region codes per snapshot and preserved the shared Trier code `07211` without allocation.
- Documented national January–July growth of +16.26% for BEVs and +9.25% for PHEVs, same-grain penetration measures, 23 low-baseline percentage-growth exclusions, ownership residuals, postcode/municipality limitations, and the 33-observation national quarterly history.
- Updated the README, project status, data sources, data dictionary, KPI catalog, data quality, findings, geographic methodology, decision log, roadmap, and reproducibility documentation. Updated the private Persian KPI catalog outside Git.
- No DuckDB object, raw workbook, reference file, Crosswalk, BBSR layer, charging object, dependency, remote, upload, or publication changed.

## 2026-11-03 — Batch 14

- Added `scripts/14_analyze_bbsr_charging_patterns.py`, a deterministic read-only analyzer whose primary source is the Batch 13.2 harmonized BBSR district/type layer.
- Added `reports/batch14_bbsr_charging_analysis.md`, `reports/batch14_bbsr_type_metrics.csv`, and `reports/batch14_bbsr_district_metrics.csv` with category KPIs, distributions, weighted/unweighted comparisons, concentration statistics, outlier screens, evidence labels, KPI evaluation, source fingerprints, and validation results.
- Validated 400 historical BBSR target units from 401 BNetzA source components; reconciled 117,662 equipment rows, 211,253 points, all four power bands, and 9,215.4173 MW of declared equipment nominal power.
- Documented that type 2 has the largest absolute point/fast-point totals while type 4 has the highest within-category fast share; the national weighted fast share is 26.08% versus a 31.25% unweighted unit mean.
- Recommended a small future Tableau set and explicitly excluded BBSR-based BEV-to-charger ratios, accessibility, utilization, and causal interpretations. No DuckDB table/view, raw data, reference, Crosswalk, KBA object, dependency, or source file changed.
- Updated English findings, KPI, data-quality, decision, reproducibility, roadmap, README, and project-status documentation plus the private Persian KPI catalog outside Git. No remote was added and nothing was uploaded or published.

## Historical project milestones before the local Git baseline

- Source discovery and profiling: created the source manifest, downloaded or verified the BNetzA 2026-09-30 workbook and three KBA FZ 27 2026 workbooks, preserved hashes, and profiled every worksheet.
- DuckDB ingestion and validation: preserved raw worksheet rows and built the initial normalized equipment, charging-point, and KBA tables with validation artifacts.
- Data-quality investigations: reconciled equipment rows to charging-point slots, inspected KBA alternative grains, investigated connector-power text, and documented data-quality exceptions.
- Charging and BEV analytical exploration: calculated declared-power bands, equipment nominal power, state-level summaries, and KBA stock comparisons.
- Batch 01: completed live read-only DuckDB baseline validation.
- Batch 02: completed charging-power analysis and geographic-crosswalk readiness review.
- Batch 03: created the versioned BNetzA-to-KBA crosswalk, aggregate-before-join validation, and reusable read-only Batch Analysis Runner.

## 2026-11-02 — Batch 04

- Added professional English project documentation under docs/.
- Reworked README.md into a GitHub-ready landing page without claiming Tableau or BBSR completion.
- Added AGENTS.md, PROJECT_STATUS.md, and this changelog.
- Updated .gitignore for local databases, raw sources, temporary data, uncontrolled exports, and internal working notes while allowing the curated crosswalk.
- Added local Git metadata and prepared the first reviewed baseline commit.
- Preserved source workbooks and DuckDB outside the commit.
- No GitHub remote was added and nothing was uploaded.

## 2026-11-02 — Batch 05

- Validated the pre-integration geographic model with one read-only DuckDB connection and SELECT/CTE queries.
- Recomputed KBA-code regional power bands from all semicolon-separated connector-power tokens using the maximum valid value per point.
- Confirmed source-aware equipment-to-point retention, 401 BNetzA combinations, 400 KBA codes, 24 explicit provisional mappings, and 1,200 KBA code/date rows.
- Documented the proposed permanent reference table and analytical views, including source dates, mapping flags, Trier handling, the existing state-view join correction, and backup/rollback requirements.
- Added the Batch 05 pre-integration review report and updated geographic, KPI, and data-quality documentation.
- Did not modify the Crosswalk CSV, source workbooks, or DuckDB; no remote was added and nothing was uploaded.

## 2026-11-02 — Batch 06

- Created and verified a byte-preserving pre-deployment DuckDB backup before the approved database change.
- Deployed `reference.bnetza_kba_district_crosswalk_2026`, `analytics.charging_by_kba_district_2026_09_30`, and `analytics.kba_district_charging_vs_bev_2026`.
- Corrected `analytics.charging_by_state` to aggregate and join charging points on `(source_id, equipment_excel_row)` while preserving the 16-state baseline output.
- Added reproducible deployment SQL, controlled deployment code, and an independent read-only validation suite.
- Documented the deployed grains, source dates, provisional mappings, shared Trier treatment, backup evidence, and remaining limitations.
- Did not modify source workbooks or the Crosswalk CSV; no remote was added and nothing was uploaded.

## 2026-11-02 — Batch 06.1

- Audited the English KPI catalog against the 16 requested metric domains and the validated local reports/source fields.
- Preserved the 20 existing numbered KPI definitions and added explicit state/district distribution and data-quality coverage definitions.
- Added status distinctions for validated, provisional, exploratory, defined-but-not-validated, proposed, and unsupported measures.
- Recorded PHEV candidate measures, city/county, operator, descriptive source-field, KBA ownership/postcode/municipality, BBSR, and unsupported real-time domains without promoting unapproved analyses.
- Added `reports/batch06-1_kpi_documentation_audit.md` and generated the private Persian KPI reference outside the Git worktree.
- Did not modify source workbooks, DuckDB objects, the Crosswalk CSV, or raw data; no remote was added and nothing was uploaded or published.

## 2026-11-02 — Batch 06.2

- Relocated the complete local project into the established `dev` development root, preserving `.git`, the ignored source workbooks, DuckDB database and backups, `.venv`, reports, scripts, SQL, documentation, and configuration.
- Relocated the private Persian KPI catalog into the sibling `../germany-ev-charging-analytics-private/` directory, completely outside the Git repository.
- Verified before/after inventories and hashes, Git history, clean status, absent remotes, read-only database and backup integrity, Crosswalk integrity, and the independent Batch 06 validator after relocation.
- Updated the local DBeaver connection/output paths and VS Code workspace record to the relocated project; these machine-local settings remain outside Git.
- Documented the project-relative reproducibility workflow and the preserved `.venv` portability caveat; no dependency installation or recreation was performed.
- Did not change source workbooks, DuckDB schemas or objects, analytical logic, or the Crosswalk CSV; no remote was added and nothing was uploaded or published.

## 2026-11-02 — Batch 07

- Reviewed all 24 provisional BNetzA-to-KBA crosswalk rows against the Destatis GV-ISys Q3 2026 administrative classification and official KBA FZ 27.15 July 2026 evidence.
- Classified 22 mappings as independently supported at the row/entity level, two Trier mappings as partially supported shared KBA-registration-region mappings, and zero row identities as unresolved.
- Confirmed the distinction between Destatis AGS/ARS and KBA registration-district keys; no universal code-system equivalence was inferred.
- Confirmed that KBA FZ 27.15 reports 7,869 July 2026 BEVs for combined row `07211 TRIER-SAARBURG`; preserved aggregate-before-join and did not allocate the stock to either administrative unit.
- Added the Batch 07 evidence report and updated geographic methodology, data-quality, decision-log, and project-status documentation.
- Did not modify the Crosswalk CSV, DuckDB reference table, analytics views, KPIs, source workbooks, Python environment, dependencies, or datasets; no remote was added and nothing was uploaded or published.

## 2026-11-02 — Batch 08

- Independently verified all 22 identity-supported aliases with dated Destatis and local KBA FZ 27.15 evidence, distinguishing row-level five-digit key evidence from universal AGS/ARS equivalence.
- Confirmed that Hanau and Main-Kinzig-Kreis are separate in the 2026-09-30 BNetzA source and in the 2026-01-01, 2026-04-01, and 2026-07-01 KBA FZ 27.15 snapshots.
- Confirmed that Trier city and Trier-Saarburg remain one combined KBA registration region, with July 2026 BEV stock of 7,869 joined once after KBA-code aggregation.
- Added `reports/batch08_geographic_code_verification.md` and updated geographic methodology, data-quality, findings, decisions, roadmap, and project-status documentation.
- Preserved all 24 operational provisional statuses and all verified metrics; no source workbook, Crosswalk CSV, DuckDB object, view, KPI formula, or raw data was changed.
- No remote was added and nothing was uploaded or published.

## 2026-11-02 — Batch 09

- Researched the official BBSR four-category settlement-structural district typology, current reference-table downloads, Kreis/Kreisregion distinction, Umsteigeschlüssel, INKAR context, Destatis key definitions, and licensing.
- Identified `raumgliederungen-referenzen-2025.xlsx` and its `Kreisreferenz` sheet as the smallest suitable current official reference artifact found; documented its 31.12.2025 geographic stand, 400 Kreis rows, 362 Kreisregion keys, compact type codes 1–4, and attribution requirements.
- Performed a read-only KBA/BBSR prefix compatibility screen and documented the Hanau vintage gap, mixed Trier types, smaller-city Kreisregion groups, Berlin/Hamburg/Bremen/Bremerhaven, and special administrative structures.
- Compared direct, controlled administrative, and separate-detail integration strategies; recommended a conditional future Strategy C with visible `mixed_or_unresolved` and `vintage_mismatch` statuses.
- Added `reports/batch09_bbsr_feasibility.md` and updated project geography, data sources, architecture, KPI candidates, data quality, findings, decisions, roadmap, README, project status, and charter documentation.
- Kept BBSR integration NOT IMPLEMENTED: no complete INKAR download, source-manifest entry, Crosswalk change, DuckDB change, KPI value/formula change, Trier allocation, remote, upload, or publication.

## 2026-11-02 — Batch 10

- Rechecked the official BBSR reference-download page and selected the latest suitable listed workbook, `raumgliederungen-referenzen-2025.xlsx`; no 2026 workbook was listed at the check time, and the complete INKAR database was not downloaded.
- Downloaded and preserved the original BBSR workbook under the ignored `data/raw/bbsr/` path with its URL, workbook geographic stand `2025-12-31`, workbook stand `2026-09-11`, response metadata, actual size, UTC download timestamp, and SHA-256.
- Added `scripts/10_build_bbsr_reference.py`, which inspects all six sheets, validates the exact `Kreisreferenz` source fields, preserves string codes and original names, extracts compact BBSR types 1–4, and fails on missing fields, categories, duplicate grain keys, inconsistent relationships, or silent row loss.
- Added `data/reference/bbsr_settlement_types_2025.csv`, `data/reference/bbsr_source_manifest.json`, `data/profiles/bbsr_reference_profile.json`, and `reports/batch10_bbsr_reference_validation.md`; the deterministic derived reference contains 400 Kreis rows and 362 Kreisregion keys.
- Documented the Hanau vintage mismatch, separate Trier type 1/type 3 rows, Berlin/Hamburg/Bremen/Bremerhaven fixtures, 36 multi-district Kreisregion groups, licensing, attribution, and the continued prohibition on direct KBA assignment or shared Trier allocation.
- Updated the source workflow so separately profiled reference workbooks are ignored by the DuckDB rebuild script; no DuckDB object, Crosswalk row, KPI formula/value, dependency, remote, upload, or publication was changed.

## 2026-11-02 — Batch 11

- Added `scripts/11_audit_bbsr_kba_compatibility.py`, a deterministic read-only audit of all 400 KBA FZ 27.15 registration regions against the separate BBSR 2025 four-category Kreis reference.
- Added `reports/batch11_bbsr_kba_compatibility.md` and the clearly non-operational `reports/batch11_bbsr_kba_compatibility_audit.csv` with source identities, candidate components, evidence types, vintage flags, status recommendations, and charging/BEV coverage.
- Validated strict audit results: 0 `EXACT`, 0 `HOMOGENEOUS_COMPOSITE`, 1 `MIXED` Trier region, 2 `VINTAGE_CONFLICT` Hanau/Main-Kinzig regions, 397 `UNRESOLVED`, and 0 `CONFLICTING`.
- Confirmed full-denominator reconciliation to 211,253 charging points and 2,362,218 July 2026 BEVs without duplicating Trier or summing infrastructure across KBA dates; strict BBSR classification coverage remains zero.
- Updated geographic methodology, data-quality, decisions, roadmap, project status, and this changelog. BBSR-to-KBA integration remains **NOT IMPLEMENTED**; no source CSV, DuckDB object, KPI formula, dependency, remote, upload, or publication was changed.

## 2026-11-02 — Batch 12

- Added `scripts/12_audit_bbsr_integration_paths.py`, a deterministic read-only investigation of the separate BNetzA administrative-to-BBSR and KBA-to-administration-to-BBSR paths.
- Added `reports/batch12_bbsr_integration_paths.md` and the clearly non-operational `reports/batch12_bbsr_integration_paths_audit.csv`, preserving 401 Path A source districts and 400 Path B KBA regions with dates, candidate identifiers, evidence statuses, and coverage fields.
- Validated Path A as 399 `VERIFIED_COMPATIBLE`, one `CONDITIONAL_VINTAGE` Main-Kinzig-Kreis row, and one `UNRESOLVED` Hanau row; verified rows cover 99.502813% of equipment and 99.530894% of charging points.
- Confirmed Path B remains 0 strict verified regions, points, or July BEVs: 1 `MIXED` Trier region, 2 `VINTAGE_CONFLICT` Hanau/Main-Kinzig rows, 397 `UNRESOLVED`, and 0 `CONFLICTING`.
- Reviewed official Destatis, BBSR, Federal Employment Agency, KBA, Hessen, and Trier documentation; no universal dated KBA-to-AGS/ARS/KRS/BBSR bridge was verified. Path A is **CONDITIONAL GO** only for a separate charging-only descriptive path; Path B is **NO-GO** for production BBSR assignment or BBSR-based BEV ratios.
- Updated geographic methodology, data-quality, decisions, roadmap, project status, and README. No DuckDB object, Crosswalk row, BBSR CSV, KPI definition, dependency, dataset download, remote, upload, or publication was changed.

## 2026-11-02 — Batch 13

- Added `scripts/13_deploy_bbsr_charging_layer.py` and `sql/13_bbsr_charging_layer.sql` for repeat-safe, transaction-based deployment with read-only preflight, verified backup validation, source fingerprints, and existing-KBA integrity checks.
- Added the reproducible `data/reference/bnetza_bbsr_bridge_2025.csv` and deterministic provenance manifest. The bridge keeps one row per BNetzA state/district, preserves string BBSR codes, and records 399 `VERIFIED_COMPATIBLE`, one `CONDITIONAL_VINTAGE` Main-Kinzig-Kreis, and one `UNRESOLVED` Hanau row.
- Deployed `reference.bnetza_bbsr_district_bridge_2025`, `analytics.charging_by_bbsr_district_2025`, and `analytics.charging_by_bbsr_type_2025` without changing the KBA Crosswalk or any existing KBA/state object.
- Implemented charging-only BBSR KPIs with separate equipment/point aggregation, composite source-local keys, maximum-per-point semicolon-token power parsing, explicit unknown-power reporting, all equipment statuses, and a five-group national reconciliation.
- Validated 117,662 equipment rows, 211,253 points, 156,155 normal points, 55,098 fast points, 40,950 points >=150 kW, 6,950 points >=350 kW, and 9,215.4173 MW. `UNCLASSIFIED` contains Hanau and Main-Kinzig: 585 equipment and 991 points.
- Added `reports/batch13_bbsr_charging_deployment.md` and updated the English documentation and private Persian KPI reference. No new dataset, dependency, remote, upload, or publication was added.

## 2026-11-02 — Batch 13.1

- Added the reproducible two-row `data/reference/bnetza_bbsr_owner_override_2026.csv` and deterministic manifest. The rows use the actual BNetzA source identities and existing Crosswalk `kba_district_code` identifiers: Hanau `06415` → category 1 and Main-Kinzig-Kreis `06435` → category 2.
- Added `scripts/13_1_deploy_bbsr_scenario.py` and `sql/13_1_bbsr_scenario.sql` with read-only preflight, lock/WAL checks, timestamped verified backup, transactional deployment, official-object snapshots, independent reconciliation, and repeat-safe execution.
- Deployed only `reference.bnetza_bbsr_owner_override_2026`, `analytics.charging_by_bbsr_district_2026_scenario`, and `analytics.charging_by_bbsr_type_2026_scenario`. The official BBSR 2025 CSV, original bridge, Crosswalk, raw/core data, and Batch 13 baseline views remain unchanged.
- Applied Hanau's category 1 as `OWNER_APPROVED_SCENARIO` and Main-Kinzig's category 2 as `HISTORICAL_BBSR_CARRY_FORWARD`; both remain `official_bbsr_verification = false` and are not labelled `VERIFIED_COMPATIBLE`.
- Reclassified the database-derived 585 equipment records and 991 charging points from the official baseline `UNCLASSIFIED` group into scenario categories 1 and 2. The scenario covers 401 districts with zero unclassified districts and reconciles all national charging totals.
- Added `reports/batch13_1_bbsr_scenario_classification.md` and updated the English documentation plus the private Persian KPI reference outside the Git worktree. No KBA stock integration, Trier allocation, Tableau work, remote, upload, or publication was performed.

## 2026-11-02 — Batch 13.2

- Added the independent strict and semantic bidirectional audit explaining the BBSR 68-versus-67 discrepancy: the preserved Batch 13 bridge maps Kassel city to the county row, while Hanau is the genuine current-versus-2025 vintage difference; Kreis versus Kreisregion does not explain the mismatch.
- Added official Hanau boundary evidence and a documented historical union rule: Hanau and the remaining Main-Kinzig source row aggregate to historical BBSR `06435000` type 2; the layer does not claim an official 2026 Hanau BBSR classification.
- Added the deterministic `data/reference/bnetza_bbsr_historical_harmonization_2025.csv` and manifest, using raw BBSR `SLK2025` to independently preserve city/county form and correcting Kassel city to `06611000` type 1 only in the new layer.
- Added `scripts/13_2_deploy_hanau_geographic_harmonization.py` and `sql/13_2_hanau_geographic_harmonization.sql` with read-only preflight, anti-join checks, lock/WAL checks, verified backup, transactional deployment, protected-object snapshots, national reconciliation, and repeat-safe validation.
- Deployed only the new Batch 13.2 reference table and historical district/type views. The official Batch 13 baseline, Batch 13.1 scenario, Crosswalk, KBA objects, raw/core data, and Trier handling remain unchanged.
- Added `reports/batch13_2_hanau_geographic_harmonization.md` and updated the English documentation plus the private Persian KPI reference outside the Git worktree. No remote, upload, publication, vehicle-stock join, or source workbook modification was performed.
