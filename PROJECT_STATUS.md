# Project status

## Current Batch

## Batch 52 — Power BI PBIP repository inventory and Tableau boundary — 2026-12-01

Result: `PBIP_SKELETON_INVENTORIED; FULL_POWER_BI_REPORT_NOT_AVAILABLE; SQL_SERVER_NOT_VERIFIED; TABLEAU_RUNTIME_CLEANUP_NOT_APPLICABLE`.

This Batch verified the `origin` destination, inspected the pre-existing local
worktree, created the local branch `batch52-powerbi-repository-update`, and
preserved all pre-existing user changes, including the manual `README.md`
state and the untracked Power BI/reporting work. No reset, clean, stash,
bulk-add, fetch, push, upload, or remote synchronization was performed.

The repository contains the valid PBIP skeleton
`GermanyEVCharging.pbip`, `GermanyEVCharging.Report/`, and
`GermanyEVCharging.SemanticModel/`. The root PBIP points to the Report and
`definition.pbir` points to the Semantic Model by relative path. JSON syntax
validation passed. The Report has one blank page, the Semantic Model has no
tables or source expressions, and the diagram has no table nodes. The local
`.pbi` settings/editor state and `cache.abf` remain outside Git. No complete
`.pbix` or fuller Germany PBIP project was available in the inspected local
search roots; Power BI load, refresh, render, and execution are therefore not
verified.

No SQL Server connection, connector, credential, load log, or successful
execution evidence was found. The active verified path remains read-only
DuckDB → validated exports → static React/TypeScript/Vite/ECharts dashboard.

The current tree has no Tableau workbook, extract, or active `Analytics`
directory. Existing Tableau design/diagnostic documents and historical
references remain archive evidence; no shared source, SQL, KPI, export, or
data-quality file was removed. The former `data/exports/tableau/` path appears
only in historical migration documentation and is not an active dependency.

Batch 52 does not change KPI definitions, denominators, grains, schemas,
source workbooks, DuckDB objects, SQL logic, or validated exports. The exact
inventory and availability boundary are recorded in
[`docs/powerbi-pbip-status.md`](docs/powerbi-pbip-status.md).

## Batch 51 — Report 05 form accessibility / Chrome Issues — 2026-11-11

Result: `LOCAL_IMPLEMENTATION_VALIDATED; CANDIDATE_SYNC_VALIDATED; BROWSER_QA_UNVERIFIED; RELEASE_NO_GO`.

The three existing native selectors on `#ev-adoption` now have stable unique
`id`/`name` pairs: `ev-adoption-state`, `ev-adoption-window`, and
`ev-adoption-metric`. Each remains inside its existing visible `<label>`, so
the implicit label association, selected values, state handlers, filtering,
period logic, reset behavior, charts, table, KPIs, layout, CSS, ECharts
`5.6.0`, and privacy boundary are unchanged. The Report 05 contract test now
checks that each expected pair occurs once and that the three IDs and names
are unique. No DOM-rendering dependency was added because the current test
stack has no DOM renderer.

Development and candidate checks, root and Pages-base production builds,
candidate artifact allow-list, static privacy scan, Report 04/05/07
reconciliation, and root/Pages-base HTTP smoke passed. The browser access host
was unavailable, so 320×844 and 390×844 keyboard/mouse, Reset, clean-refresh
Chrome Issues, screenshot, and Console QA are `NOT VERIFIED`. The residual
`new-tab-page` navigation-chain warning is browser-level and remains out of
project scope. Release remains `NO-GO` pending owner browser QA and approval.

Development implementation commit: `36e5dd7c4b88d80fbb54494df7df99a666761695`.
Sanitized candidate implementation commit: `7710e203cea3cd696487020f1fde7bbe9e1de737`.

## Batch 50 — Report 05 mobile axes — 2026-11-11

Result: `LOCAL_IMPLEMENTATION_VALIDATED; CANDIDATE_SYNC_VALIDATED; BROWSER_QA_UNVERIFIED`.

Report 05’s `State Growth Ranking` and `BEV Penetration Change` charts now
derive explicit mobile value-axis intervals from their displayed data range.
Through 520px, the charts use compact count/percentage-point labels, rounded
mobile bounds, three readable segments (four sparse tick positions), overlap
suppression, and tighter chart grids. At chart widths up to 360px, the value
axis is reduced to two segments and the state-label column is narrowed without
changing the 16-row
scope. The ranking axis remains zero-based for nonnegative metrics and keeps
valid negative values visible; penetration keeps the `pp` unit and the same
negative-aware bounds.

The Batch 49 `maxWidth: 520` rule was active in ECharts in principle, but its
`splitNumber` value was only an approximate tick-density hint. Because the
axis had explicit padded bounds, ECharts could still choose a dense interval;
`hideOverlap` was only a post-layout fallback. Batch 50 makes the interval and
mobile bounds explicit and adds the previously uncovered ranking chart. Exact
tooltips/bar-end labels, sorting, state selection, comparison windows, reset,
prepared values, KPI definitions, dependencies, and desktop base options are
unchanged.

Development and sanitized-candidate checks/builds pass, including the Pages
base build, artifact allow-list, static privacy scan, KPI reconciliation, and
local HTTP smoke. Browser access is unavailable in this session, so no visual
PASS is claimed for the requested viewports.

## Batch 49 — Report 05 mobile axis readability — 2026-11-10

Result: `LOCAL_IMPLEMENTATION_VALIDATED; CANDIDATE_SYNC_VALIDATED; BROWSER_QA_UNVERIFIED`.

Report 05’s `BEV Penetration Change` chart now uses a chart-local ECharts
responsive override through 520px. Narrow layouts use a smaller grid, fewer
percentage-point ticks, overlap suppression, and the existing `pp` formatter;
the desktop option remains the base configuration. The exact tooltip and
bar-end percentage-point values, 16-state series, state selection, period
controls, colors, title, and reset behavior are unchanged. Axis bounds retain
zero for the current nonnegative data and accommodate padded negative values
if a valid negative change is present.

The development and sanitized-candidate checks/builds, artifact allow-list,
static privacy scan, HTTP smoke, and data reconciliations passed. Browser and
Console QA at 320px, 390×844, 430px, desktop, and real-device QA remain
unverified because the computer-use browser host was unavailable. No source
workbook, data model, KPI formula, dependency, remote, upload, push,
deployment, or Report 06/08 surface changed.

## Batch 48 — mobile chart readability corrections — 2026-11-10

Result: `LOCAL_IMPLEMENTATION_VALIDATED; CANDIDATE_SYNC_VALIDATED; BROWSER_QA_UNVERIFIED`.

Report 01’s Power Band Distribution and Equipment Status horizontal bar charts
now have chart-local ECharts responsive overrides at widths up to 520px. The
mobile configuration uses compact `k` axis labels, four approximate value-axis
intervals, overlap suppression, tighter grid margins, and narrower category
label geometry while retaining zero baselines, exact tooltips/data labels, all
bars, existing colors, titles, and interactions. Desktop options remain the
base configuration; the shared `EChart` component and other reports were not
changed.

The development `npm run check` and production build passed. The sanitized
candidate was synchronized and passed its checks, Pages-base build, artifact
allow-list, static privacy scan, and national reconciliation checks. The
computer-use browser host was unavailable, so 320px, 390px, 430px, desktop,
Console, and real-device visual QA remain open and are not claimed. No source
workbook, aggregation, KPI formula, dependency, remote, upload, push, or
deployment changed.

## Batch 47 — QA corrections — 2026-11-09

Result: `LOCAL_QA_CORRECTIONS_VALIDATED; CANDIDATE_SYNC_VALIDATED`.

Report 05 now derives interval annotations from the selected comparison window,
so April–July selections do not retain stale January–July labels in KPI cards
or selected-state detail. Its growth-ranking x-axis starts at zero when all
values are nonnegative and preserves valid negative values with padded bounds.

Report 07 QA identified an incompatible-filter condition, not a rendering,
axis-scaling, aggregation, or privacy defect. The validated export places
`2wcom Systems GmbH` in Schleswig-Holstein with one equipment record and one
charging point. The operator selector is now scoped to the selected state, and
changing to a state without the selected operator clears that selection before
the federal-state chart renders. KPI values, aggregation rules, denominators,
and the `Withheld individual operators` contract are unchanged.

The Data Quality section now says `Reports 01–05 and 07` and documents Report
07 equipment share, charging-point share, top-ten register concentration, and
the privacy-suppressed operator bucket. Local Report 04/05/07 contracts and
TypeScript/build validation passed. The sanitized candidate sync and its
independent validation passed. The development commit is
`0b21a47fd77b6a77df07003d9a85722a973d1dee`; the sanitized candidate sync is
`3580495a2b046c45573efea6b315f5b7719ad2bf`. Interactive browser/device QA is
not claimed.

## Batch 46 — updated sanitized public release candidate — 2026-11-09

Result: `LOCAL_RELEASE_CANDIDATE_READY; PUBLIC_BASELINE_UNCHANGED`.

The independent candidate at
`../germany-ev-charging-analytics-release-candidate-20261105` now contains the
six approved numbered reports and the unnumbered `#quality` Data Quality &
Methodology section:

`#national`, `#geographic`, `#urban-rural`, `#fleet-charging`, `#ev-adoption`,
`#operators`, and `#quality`.

The candidate preserves the existing design, navigation, four approved
branding files, local 16-state geometry, GitHub Pages base path, dependency
versions, and ECharts `5.6.0`. It contains 55 tracked files in an independent
local commit `9981819f07771440f51c67d3ab5d6b1c9423c03f`; the candidate is ahead
of the public baseline but has not been pushed or deployed.

The release candidate uses only the approved validated public extracts and a
sanitized manifest. It excludes raw workbooks, DuckDB/WAL files, private
reference material, internal reports, source-preparation modules, secrets,
local paths, screenshots, and unused icon sizes. The operator contract keeps
the approved `Withheld individual operators` bucket and exposes no individual
or uncertain operator labels or identifying operator fields.

Validation passed for 117,662 equipment records, 211,253 charging-point slots,
48 Report 05 state/date rows, 400 BBSR target units from 401 source components,
33 KBA history observations, 7,139 privacy-safe operator rows, and 16 map
features. `npm run check`, the production build, artifact/HTTP smoke, and
static privacy scans passed. Interactive browser QA could not be independently
completed because the computer-use browser host was unavailable in this
session; this is the remaining release gate.

No source workbook, original repository remote, original Git history, remote
push, upload, workflow dispatch, or deployment was changed by Batch 46. The
public repository and Pages site therefore remain at the earlier verified
four-route baseline until a separate owner-approved publication step.

## Batch 45 — Charging Operator Landscape (Report 07) — 2026-11-09

Batch 45 implements the approved local `#operators` route using the exact
trimmed raw BNetzA `Betreiber` label × federal-state × snapshot-date grain. Raw
labels remain separate internally; the project does not merge corporate names
or present raw labels as unique legal entities.

The read-only `scripts/22_prepare_operator_export.py` process validates the
source-aware equipment/point relationship, then applies the privacy screen
before generating public output. Only labels with an explicit
organization/legal-form or institutional marker and no uncertain compound,
GbR, or explicit person/household cue remain visible. Individual and uncertain
labels become the fixed `Withheld individual operators` bucket. The
public CSV and `dashboard.json` contain aggregate counts and state/date fields
only; no personal operator names, IDs, addresses, coordinates, display names,
EVSE IDs or Public Keys are present.

The generated contract contains 7,139 rows across 5,756 buckets and 16 states,
including 12,867 withheld equipment records and 19,936 withheld point slots.
It reconciles 117,662 equipment rows, 211,253 point slots, 156,155 normal
points and 55,098 fast points with zero duplicate, orphan or mismatch keys.
Top-ten concentration is labelled only as a share within the published BNetzA
register, never as total German market share.

`npm run test:report07` passes the field, privacy, grain, concentration and
state-reconciliation contract. Reports 06 and 08 are not implemented. No
dependency upgrade, push, deployment, source workbook change or DuckDB
mutation was performed.

## Batch 44 — Regional EV Adoption Dynamics (Report 05) — 2026-11-09

Batch 44 implements the owner-approved local Report 05 route,
`#ev-adoption`, without implementing Report 07. The page uses the existing
validated `kba_state_ev_stock_2026.csv` contract and official national history
for KBA snapshots dated 2026-01-01, 2026-04-01, and 2026-07-01. The prepared
browser contract contains exactly 16 states × three dates, validates
chronological keys and duplicate prevention, and keeps official Germany plus
the `Sonstige` residual separate from the 16-state sum.

The page exposes BEV/PHEV stock, interval and January-to-July changes, safe
percentage changes, BEV penetration and percentage-point change, state
contribution to 16-state BEV change, official-Germany comparison, a state and
period selector, ranking/table controls, and responsive charts/tables. All
derived fields are prepared once; zero or missing denominators remain null.
Stock changes are explicitly not labelled registrations, sales, demand,
adequacy, or causal effects.

Validated totals include 16-state BEV stock of 2,031,870 / 2,167,111 /
2,362,218 for January / April / July, PHEV stock of 1,121,516 / 1,165,933 /
1,225,241, July official Germany BEV/PHEV stock of 2,365,047 / 1,226,863,
and July `Sonstige` residuals of 2,829 / 1,622. The January–July 16-state BEV
change is +330,348 (+16.26%).

`npm run check` and `npm run build` passed, including the dedicated Report 05
contract test and TypeScript validation. Chrome desktop QA covered the new
controls and all existing routes; 390×616 responsive emulation covered the
stacked layout, table containment and methodology note, with zero console
messages. No real-device QA, owner device verification, push or deployment is
claimed. No DuckDB view, source XLSX, dependency, export schema, or Report 07
page changed.

## Batch 43 — geographic district drill-down and Data Quality & Methodology — 2026-11-09

Batch 43 adds two scoped presentation extensions to the local dashboard. The
existing `#geographic` map, state selection and state-level interactions remain
intact; its new non-geometric district section reuses the validated
`bbsr_district_charging_2025_geography.csv` export and the historical BBSR
harmonized layer. It exposes 400 historical target units from 401 source
components, keeps equipment records separate from point slots, preserves the
source-aware equipment-row join, and does not publish KBA stock, a district BEV
ratio, or unverified district geometry. Shared Trier code `07211` is not
allocated or duplicated, and 24 provisional mappings remain visible.

The unnumbered `#quality` section records source inventory, dates, reconciliation,
coverage, mapping, identifier/privacy boundaries, KPI definitions and
limitations with `PASS`, `WARNING`, `NOT VERIFIED` and `NOT APPLICABLE` statuses.
It explicitly does not claim complete BNetzA public coverage and is not Report
05. The preparation contract adds only validated `districts` and `meta.quality`
members to the existing `dashboard.json`; no DuckDB view, crosswalk, raw
workbook, dependency, export schema or source calculation changed. Reports 05
and 07 are future handoff only; Reports 06 and 08 were not implemented.

`npm run check` and `npm run build` passed. Chrome desktop and 390×616
responsive-emulation QA covered all five local routes, district selection,
search, sort, reset, and route transitions. The known ECharts `5.6.0` boundary
is unchanged through `2026-12-04`; no push, deploy or real-device QA is claimed.

## Batch 42 — public portfolio README and release-status follow-up — 2026-11-05

Batch 42 is a documentation-only follow-up to the verified Batch 41 public
release. The public repository was inspected at the start of the batch with a
clean `main` worktree, the expected `origin` remote, and release commit
`a04ce063b305e60d4b304efb02dc7fdaa7c84eb9` at both local `HEAD` and
`origin/main`. No remote, application source, dashboard extract, KPI, map
asset, dependency, or deployment state was changed by the documentation work.

The public release-facing documents now describe the published repository as a
sanitized dashboard snapshot containing React/TypeScript source and derived
extracts, not the complete private upstream analytics pipeline. The public
`README.md` records the portfolio objective, analytical questions, official
German sources, preparation and validation controls, four interactive views,
actual technologies, live links, limitations, setup commands, and license /
attribution references. `ATTRIBUTION.md` and `SNAPSHOT_STATUS.md` now record
`RELEASE_PUBLIC_VERIFIED` rather than candidate/unpublished status.

The attribution record preserves all four approved branding files and their
SHA-256 hashes, the exclusion of all 34 screenshots and the three unused icon
sizes, the owner's declaration that the branding was generated with ChatGPT,
and the separate pre-existing Adobe publish-kit byte-match/export evidence.
Generation, export/editing evidence, exact file identity, and contractual
terms are explicitly distinguished; no missing product, account, date, prompt,
session, or generation history is invented. `echarts@5.6.0` remains unchanged
under the accepted risk boundary through `2026-12-04`.

The original English release records and the private Persian project reference
were updated to record this follow-up. Existing Batch 40/39 `RELEASE_NO_GO`
sections remain historical records and are not current release status. The
local documentation commits require an explicit future push if the follow-up
documents are to be published; no automatic push or workflow dispatch was
performed.

## Batch 41 — record verified public release — 2026-11-05

Batch 41 records the first public release as `RELEASE_PUBLIC_VERIFIED`. The
sanitized public repository is
[`sonazariso/germany-ev-charging-dashboard`](https://github.com/sonazariso/germany-ev-charging-dashboard)
and its canonical dashboard is
[`https://sonazariso.github.io/germany-ev-charging-dashboard/`](https://sonazariso.github.io/germany-ev-charging-dashboard/).
The complete evidence is in
[`reports/batch41_release_verification.md`](reports/batch41_release_verification.md).

The public release commit is
[`a04ce063b305e60d4b304efb02dc7fdaa7c84eb9`](https://github.com/sonazariso/germany-ev-charging-dashboard/commit/a04ce063b305e60d4b304efb02dc7fdaa7c84eb9).
It is the independent zero-parent initial commit containing 46 files. The
specified [GitHub Actions run](https://github.com/sonazariso/germany-ev-charging-dashboard/actions/runs/42016860923)
completed with `SUCCESS` and deployed the Pages artifact.

The four canonical report routes are `#national`, `#geographic`,
`#urban-rural`, and `#fleet-charging`. The owner explicitly confirmed that
all four opened successfully on both a Mac and an iPhone. This is recorded as
`OWNER_CONFIRMED_LIVE_AVAILABILITY`, not as an independently performed device
or live functional-interaction test. Previous local mobile functional QA is
preserved in Batch 35.

The public repository contains the sanitized 46-file inventory and no 34
visual-QA screenshots or three unnecessary icon sizes (`icon-192.png`,
`icon-512.png`, `icon-1024.png`). No dashboard source, design, KPI, data,
dependency, or Git history was changed in Batch 41. `echarts@5.6.0` remains
unchanged under the accepted security-risk boundary through 2026-12-04. The
Actions Node.js/runner warnings and the ECharts review date are the remaining
maintenance items.

## Batch 40 — final clean GitHub Pages repository preparation — 2026-11-05

Batch 40 completed the isolated release-candidate repository preparation in
[`reports/batch40_final_publication_preparation.md`](reports/batch40_final_publication_preparation.md).
The candidate is
`../germany-ev-charging-analytics-release-candidate-20261105` and contains
exactly 46 approved tracked files, including the four directly used branding
assets. All 34 screenshots, the three unused icon sizes, private material,
secrets, generated validation output, and the original project Git history are
absent.

Only the isolated candidate was adapted for the proposed repository
`sonazariso/germany-ev-charging-dashboard`: its manual Pages workflow now uses
`/germany-ev-charging-dashboard/` and allow-lists only the intended static
production artifact. The original Vite configuration, application source,
data/KPI values, chart design, branding bytes, dependency versions, and local
project configuration remain unchanged. The candidate passed `npm ci`,
`npm run check`, the fresh Pages-base build, HTTP asset smoke, four-route
Chrome rendering, 390px responsive validation, and Console review with only
the known ECharts 5.6.0 listener advisories.

The candidate is now an independent Git repository on `main` with one clean
root commit, `a04ce063b305e60d4b304efb02dc7fdaa7c84eb9`, no parent commits, and
no configured remote. The original repository remains unconnected to that
candidate repository. Public status is still `RELEASE_NO_GO`: no GitHub remote
repository, push, Pages configuration, Actions dispatch, deployment, or live
URL verification occurred. The owner must approve the exact candidate and
source notices, then create the proposed repository and perform the one-time
publication sequence documented in the Batch 40 report. Revisit the accepted
ECharts 5.6.0 risk before 2026-12-04.

## Batch 39 — resolve public release blockers — 2026-11-05

Batch 39 applied the owner decisions from [`prompts/39.md`](prompts/39.md) and
recorded the evidence in
[`reports/batch39_public_release_blockers.md`](reports/batch39_public_release_blockers.md).
The result is `RELEASE_NO_GO` for publication, with the independent sanitized
candidate cleared for owner review.

The candidate is
`../germany-ev-charging-analytics-release-candidate-20261105` and now contains
46 files: the prior 42 history-free source files plus the four directly used
branding files. Their exact SHA-256 values are recorded in the Batch 39 report
and the candidate `ATTRIBUTION.md`. The owner declared that all branding
images were AI-generated by the owner for this project. Adobe is identifiable
as the service-level provenance in the earlier publish-kit record; no exact
product, account, generation date, prompt/session record, or embedded metadata
was found. The owner declaration and exact-hash identity clear the four files
for this project candidate; the three unused icon sizes and all 34 screenshots
remain excluded.

The exact candidate data/GeoJSON inventory and required modification notices
are now documented. BNetzA CC BY 4.0, KBA DL-DE/by-2.0, the official BBSR
workbook usage note, and the GeoJSON Unlicense support the transformed or
combined files when their source notes are retained. The BBSR page returned
HTTP 503 on the current external recheck, but the official workbook usage
record supplies the dataset-specific license and recommended attribution; no
unrelated permission gate was added.

Source and isolated-candidate `npm run check`, Pages-base builds, the four-file
branding guard, candidate inventory scan, and the existing four-route,
desktop/mobile responsive evidence passed. `echarts@5.6.0` remains unchanged
under the owner’s risk boundary through 2026-12-04. No data, KPI, design,
dependency, original history, remote, push, upload, dispatch, or deployment
changed. A sanitized candidate is ready for a future owner-authorized public
repository step; the current local Git history must not be pushed.

## Batch 38 — sanitized public release preparation — 2026-11-05

Batch 38 validated and separately committed the approved Batch 35 responsive
fixes as `405fccae07e7be77aae9b799dc20d83c84ee58a0`.
`npm run check`, the Pages-base production build, current artifact HTTP smoke,
and the isolated candidate check/build all passed. The four report routes,
charts, map, navigation, attribution, mobile table scroll, and category
interaction were browser-validated. `echarts@5.6.0` remains unchanged under
the owner’s acceptance boundary through 2026-12-04.

The independent candidate is
`../germany-ev-charging-analytics-release-candidate-20261105` and contains 42
files, zero images, zero screenshots, zero branding paths, no Git history,
private workbooks, local paths, secrets, `node_modules`, or `dist`. All 34
screenshots are excluded. The three unused branding sizes are excluded after
runtime/workflow review; the four direct branding files are withheld pending
exact AI tool/account/terms evidence and owner permission for their exact
hashes. The owner’s AI-generation declaration is recorded, but it is not
treated as legal clearance. The candidate’s four-file branding guard is
expected to remain blocked until that evidence is supplied.

BNetzA, KBA/DL-DE, BBSR, and GeoJSON notices are preserved and reviewed; the
BBSR official page returned HTTP 503 during the current external recheck, and
exact source-derived release approval remains open. No dataset values, dates,
KPIs, analytical semantics, original assets, history, remote, push, upload,
dispatch, deployment, or dependency was changed. The release status remains
`RELEASE_NO_GO`. The full evidence is in
[`reports/batch38_sanitized_public_release.md`](reports/batch38_sanitized_public_release.md).

Batch 37 converted the Batch 36 asset audit into the owner decision package
in [`reports/batch37_publication_asset_decisions.md`](reports/batch37_publication_asset_decisions.md).
The current public `origin/main` image-like tree contains only the older
`web/public/favicon.svg`; none of the 34 screenshots or seven current
branding files is public on that remote. However, the existing 19 outgoing
commits contain those 41 files plus the deleted history-only hero and source
icon, so pushing the current history would newly expose them.

The recommended release path is a sanitized public snapshot/new repository or
a separately approved, backup-first isolated history cleanup. The default
owner decisions are to exclude all 34 screenshots, exclude the three
unreferenced icon sizes after a workflow-guard review, and obtain exact
permission or cleared replacements for the four directly used branding files.
The release remained `RELEASE_NO_GO` at Batch 37 close; no asset, history,
remote, push, deployment, or dependency was changed in that batch. Batch 38
later validated and committed the two Batch 35 application paths separately.

## Batch 36 baseline

Batch 36 completed the final asset-rights and publication-readiness audit.
The exact inventory contains 34 retained visual-QA screenshots and seven
active branding files. Every one is currently classified `UNVERIFIED`: the
screenshots are tracked/outgoing but absent from the Pages artifact, while the
branding files are tracked/outgoing and copied into the local Pages artifact.
The owner-supplied branding archive proves byte provenance only; no
file-specific redistribution permission or creator/account license record was
found. No screenshot was deleted or branding asset replaced.

The owner-confirmed Batch 35 commit
`f925a892ed4e78859eeede727769240490aced70` was the pre-audit `HEAD` and
remains an ancestor of the Batch 36 documentation commit. The worktree still
has exactly two unstaged Batch 35 application paths,
`web/src/pages/UrbanRuralView.tsx` and `web/src/styles.css`; Batch 36 did not
stage or commit them. Local `main` remains ahead of the read-only remote
`origin/main` at `1d63919bcf0abba381449a126d7c7974d4e9c8c1`; the exact current
outgoing count and commit list are recorded in the Batch 36 handoff. No fetch,
push, upload, workflow dispatch, deployment, dependency change, or history
rewrite occurred.

The existing dependency decision remains unchanged: `vite@7.3.7` has no
remaining audit finding, while direct `echarts@5.6.0` still has one moderate
finding accepted only through `2026-12-04`. The Batch 35 real-device iPhone QA
gate remains `MOBILE_QA_VERIFIED`; the publication result is still
`RELEASE_NO_GO` because exact asset rights, source-derived release approvals,
the dirty application source, and Pages/CI/push/deployment gates remain open.
The full file-by-file evidence is in
[`reports/batch36_asset_rights_publication_audit.md`](reports/batch36_asset_rights_publication_audit.md).

## Batch 35 baseline

Batch 35 corrected the Report 03 mobile chart and table layout defects. Its
overall result is `BATCH35_MOBILE_RESPONSIVE_PASS`; the browser evidence is
`BATCH35_BROWSER_RESPONSIVE_PASS`: at 390px and 400px emulated
mobile widths, the absolute chart uses readable `Type 1`–`Type 4` labels and
non-overlapping numeric ticks, the technology-mix legend and visible values
are readable, and the BBSR table reaches its right-hand columns through its
horizontal scroll container. Full category names remain available in the
selector, tooltips, and comparison table. The desktop layout remains on its
original option branch.

Batch 35 ran `npm run check` and
`VITE_BASE_PATH=/germany-ev-charging-analytics/ npm run build`; the fresh
13-file Pages-base artifact passed HTTP asset smoke and Chrome rendered all
four routes. On 2026-11-05, the owner completed testing on an iPhone and
explicitly confirmed all five Batch 35 mobile QA checklist items: all four
reports opened, the Report 03 charts were readable without overlap, the BBSR
table scrolled to all columns, there was no unintended page-level horizontal
scrolling, and touch interactions and filters worked correctly. Real-device
mobile QA is therefore `PASSED` based on owner confirmation. No additional
device tests or screenshots are claimed. The full evidence is in
[`reports/batch35_mobile_responsive_qa.md`](reports/batch35_mobile_responsive_qa.md).

The current mobile QA gate is `MOBILE_QA_VERIFIED`; the publication state
remains `RELEASE_NO_GO` / `PUBLICATION_NOT_READY` because the other independent
publication blockers remain open.

Only `web/src/pages/UrbanRuralView.tsx` and the Report 03-specific rules in
`web/src/styles.css` changed for the implementation. Source data, KPIs,
category definitions, chart semantics, dependencies, build/deployment
configuration, remote state, push, upload, dispatch, and deployment were not
changed. The private Persian KPI reference was updated outside Git only to
record the owner-confirmed QA status; no KPI definition, denominator, grain,
value, or data changed.

## Batch 34 baseline

Batch 34 repaired and verified the local Pages-base preview. Its result is
`LOCAL_PREVIEW_PATH_PASS`: the exact root cause was a Pages-base artifact being
served by the existing port 4180 Vite preview at `/` instead of below
`/germany-ev-charging-analytics/`. The artifact was rebuilt with the existing
Vite configuration, a clean path-aware preview is listening on
`0.0.0.0:4181`, and Chrome rendered all four hash routes with zero Console
messages. Real-device mobile access remains owner-operated because the Mac
cannot prove its own LAN-IP hairpin request.

Batch 34 ran `npm run check` and
`VITE_BASE_PATH=/germany-ev-charging-analytics/ npm run build`; HTML,
JavaScript, CSS, JSON, GeoJSON, attribution, favicon, and branding asset
smoke checks passed. No application source, data, KPI calculation, design,
dependency, remote, push, upload, dispatch, or deployment changed. The full
evidence is in
[`reports/batch34_local_preview_validation.md`](reports/batch34_local_preview_validation.md).

The current implementation contains four routes:
`#national`, `#geographic`, `#urban-rural`, and `#fleet-charging`. The desktop
hover pass verified representative tooltips on all four. The owner mobile-QA
preview is available at
`http://192.168.178.67:4178/germany-ev-charging-analytics/`; this LAN URL is
not a public deployment and the Mac host cannot independently prove its own
LAN hairpin path.

At the Batch 34 baseline, publication statuses were `RELEASE_NO_GO`,
`PUBLIC_REPOSITORY_VERIFIED`, `LOCAL_BUILD_VERIFIED`,
`WORKFLOW_GUARD_CORRECTED_LOCALLY`, `ROUTE_ASSET_SMOKE_PASS`,
`NPM_VALIDATION_PARTIAL`, `HISTORY_OWNER_ACCEPTED`, `SOURCE_TERMS_VERIFIED`,
`SCREENSHOT_RIGHTS_NOT_VERIFIED`, `BRANDING_RIGHTS_NOT_VERIFIED`,
`MOBILE_QA_NOT_VERIFIED`, `DESKTOP_HOVER_QA_VERIFIED`, `PAGES_NOT_DEPLOYED`,
and `PUBLICATION_NOT_READY`. Fresh `npm ci`, `npm run check`, root build, and
Pages-base build passed. Full and production-only audits report exactly one
moderate direct ECharts finding, accepted only through the owner decision date.

The generated Pages artifact contains 13 files and passed route/asset smoke.
The current tracked tree and artifact contain no high-confidence secrets,
private paths, raw workbooks, databases, or uncontrolled export matches. The
BNetzA, KBA, BBSR, and GeoJSON source terms are recorded; BBSR had one
transient web retrieval inconsistency, while direct page/workbook evidence was
rechecked. The full matrix is in
[`reports/batch33_final_publication_preflight.md`](reports/batch33_final_publication_preflight.md).
The private Persian reference was updated outside this repository and must
remain outside Git.

## Batch 33 baseline

Batch 32 was the prior final public-release gate. It was
`BATCH32_READY_FOR_OWNER_SIGNOFF`: local route/build/asset/workflow evidence
and the unfilled owner decision form are complete, but the release remains
NO-GO pending source and asset redistribution approval, historical-path
treatment, the ECharts decision, real mobile and independent desktop hover
evidence, workflow approval, Pages settings, CI, and deployment. The main
application remains on `echarts@5.6.0` with one moderate direct-production
audit finding. Batch 30's isolated `echarts@6.1.0` trial is evidence for a
separate follow-up, not permission to mutate main. The proposed interim risk
acceptance remains expressly pending through `2026-12-04` and must not be
silently extended. Node.js `22.23.4` and npm `10.9.9` remain available. No
push, dispatch, upload, deployment, dependency upgrade, or history rewrite
occurred.

The current implementation contains four routes:
`#national`, `#geographic`, `#urban-rural`, and `#fleet-charging`. The first
three routes retain their validated contracts. The fourth route now uses the
existing state comparison and charging extracts to derive state shares and a
percentage-point difference, with an alternative context-ratio view. It has
no simulator, target inputs, proposed-addition calculations, map, BBSR join,
registration-region selector or official adequacy threshold. Tableau is
historical archive evidence, not the current delivery path.

Current publication statuses are `BATCH32_READY_FOR_OWNER_SIGNOFF`,
`PUBLIC_REPOSITORY_VERIFIED`, `LOCAL_BUILD_VERIFIED`,
`WORKFLOW_GUARD_CORRECTED_LOCALLY`, `ROUTE_ASSET_SMOKE_PASS`,
`NPM_VALIDATION_PARTIAL`, `HISTORY_OWNER_APPROVAL_REQUIRED`,
`LICENSING_NEEDS_EXTERNAL_VERIFICATION`,
`MOBILE_HOVER_QA_NOT_VERIFIED`, `PAGES_NOT_DEPLOYED`,
`GITHUB_DOCS_PARTIAL`, `WEB_DASHBOARD_VERIFIED` and `PUBLICATION_NOT_READY`.
The public repository
`https://github.com/sonazariso/germany-ev-charging-analytics` was reachable
anonymously on 2026-11-04 at `origin/main` commit `1d63919bcf0…`; after the
local Batch 32 documentation commit, local `main` is 14 commits ahead and no
remote state changed. The candidate Pages URL
`https://sonazariso.github.io/germany-ev-charging-analytics/` returned HTTP 404,
so no live dashboard or sharing URL is claimed. No push, dispatch, upload or
deployment occurred.

Other open gates are owner-approved history remediation, source-derived and
map/brand redistribution licensing, the ECharts dependency decision, Pages
settings, real-device/browser evidence, and explicit owner approval before
pushing or dispatching the manual workflow. The workflow-only stale hero-file
guard was corrected locally by Batch 28 and has not been pushed or dispatched.

The full Batch 32 gate matrix, owner decision form and conditional publication
steps are in
[`reports/batch32_final_release_gate.md`](reports/batch32_final_release_gate.md).
The Batch 31 baseline sign-off remains in
[`reports/batch31_publication_signoff.md`](reports/batch31_publication_signoff.md).
The four exact active routes are `#national`, `#geographic`, `#urban-rural`,
and `#fleet-charging`; the active report names and contracts are not inferred
from historical Tableau material.

The private Persian KPI reference was updated outside this repository and
must remain outside Git. At the start of the Batch 28 audit, the uncommitted
paths were the workflow and documentation changes only. During the handoff,
separate concurrent Report 04 implementation, design and handoff changes
appeared in `docs/architecture.md`, `docs/kpi-catalog.md`, `docs/kpi-summary.md`,
`docs/report04_fleet_charging_design.md`, `docs/web-user-guide.md`,
`reports/batch27_fleet_charging_dashboard_validation.md`,
`reports/batch27_1_fleet_charging_status_only_validation.md`,
`web/package.json`, `web/scripts/prepare-data.mjs`,
`web/scripts/test-report04.mjs`, `web/src/data/format.ts`,
`web/src/pages/FleetChargingView.tsx` and `web/src/styles.css`; they are
owner work, were excluded from the Batch 28 commit, and have now been
validated locally by Batch 27.1. Batch 28 did not author or validate those
changes; its clean-clone validation used the committed `b2eed1d` application
state. Batch 28 did not modify application
code, styles, assets, dependencies, source data, DuckDB, KPI values or remote
state. Detailed Batch 27 implementation evidence is in
[`reports/batch27_fleet_charging_dashboard_validation.md`](reports/batch27_fleet_charging_dashboard_validation.md).
Detailed Batch 28 audit evidence is in
[`reports/batch28_publication_readiness.md`](reports/batch28_publication_readiness.md).

Detailed Batch 29 dependency evidence is in
[`reports/batch29_dependency_security_validation.md`](reports/batch29_dependency_security_validation.md),
with exact manifest versions in
[`docs/dependency-inventory.md`](docs/dependency-inventory.md).

## Batch 30 ECharts advisory exposure and compatibility trial

The current code has no Lines-series preconditions for
GHSA-fgmj-fm8m-jvvx / CVE-2026-45249. The shared wrapper registers LineChart,
not LinesChart; Report 01 uses only numeric type: 'line' data with a custom
confined tooltip; Reports 02-04 use map, pie and bar series with explicit
formatters. No dangerouslySetInnerHTML or innerHTML usage was found. This
removes the advisory's current code-path preconditions but does not make the
dependency audit green.

The isolated ECharts 6.1.0 worktree changed only web/package.json and
web/package-lock.json. Both full and production-only audits returned zero
vulnerabilities; npm run check, root build, Pages-base build, four-route
browser QA, representative interactions and data identity passed. No main
application, CSS, asset, data, KPI or dependency file changed.

The recommended decision is A: after owner approval and true mobile-width QA,
make a separate dependency-only ECharts 6.1.0 change. Interim decision B is a
time-limited risk acceptance through 2026-12-04; publication remains blocked
until the decision and the independent licensing, history/privacy, Pages, CI
and deployment gates are cleared. Full evidence is in
[reports/batch30_echarts_compatibility.md](reports/batch30_echarts_compatibility.md).

## Batch 29 dependency security remediation

The direct development dependency `vite` moved to `7.3.7`; the
`@vitejs/plugin-react` peer range accepts Vite 7, and the Vite advisories no
longer appear in either audit. `echarts` remains `5.6.0` because the audited
fix is the major `6.1.0` release. Both full and production-only audits
therefore remain non-zero with exactly one moderate ECharts finding. The
generated dashboard JSON fingerprint and aggregate validated-export fingerprint
are unchanged. No `web/src/**`, CSS, asset, workflow, script, source data,
DuckDB object or KPI calculation was changed.

## Batch 27.1 status-only implementation

Report 04 is implemented as one page at `#fleet-charging` titled “EV Fleet &
Charging Regional Distribution.” It derives the exact 16-state totals
2,362,218 BEVs and 211,253 BNetzA charging-point slots from the validated
arrays, calculates BEV share, charging-point share, and their signed
percentage-point difference, and keeps the weighted 11.18 BEVs-per-point ratio
as `CONTEXT_ONLY`. The main chart defaults to a zero-baseline diverging gap
view and toggles to the ratio view.

The sortable table retains all 16 states, linked highlighting, clear selection,
and Enter/Space activation while adding the two shares and the percentage-point
difference. One concise limitation is visible, with the remaining methodology
and data limitations in a collapsible section. The old Batch 27 simulator is
removed from the runtime and retained as superseded historical evidence in its
validation report and decision record. Active validation evidence is in
[`reports/batch27_1_fleet_charging_status_only_validation.md`](reports/batch27_1_fleet_charging_status_only_validation.md).

## Batch 27 simulator implementation (historical; superseded)

Batch 27 previously implemented the user-selected expansion simulator and
passed its own validation. Its target/additional-point formulas and browser
evidence remain in [`reports/batch27_fleet_charging_dashboard_validation.md`](reports/batch27_fleet_charging_dashboard_validation.md)
for traceability only; they are no longer active Report 04 behavior.

## Batch 26 documentation-only audit (historical)

Batch 26 audited the active web dashboard and its publication records with
`DOCS_ONLY_PASS`. The four-report status above supersedes its former
three-report description; the publication blockers and the local Pages status
remain unchanged.

## Batch 25.1 implementation handoff (historical)

Batch 25.1 — hero removal, compact desktop layout optimization and Report 04
design proposal completed with `BATCH_25_1_PASS`. Batch 25 web-only migration
and urban/rural dashboard completed with
`WEB_ONLY_MIGRATION_PASS`; Batch 24.1 executive UI polish remains
`BATCH_24_1_PASS`; the prior Batch 24 web visual refinement remains
`VISUAL_REFINEMENT_PASS`. The dashboard keeps the validated Batch 23 data
contract while applying the approved green palette, compact responsive layout,
fixed navigation, readable zero-based charts, accessible band/state selection
and a dense bounded state table. Batch 24.1 adds separated/confined chart
tooltips, mouse-safe `:focus-visible` behavior and an explicit all-16-states
scroll cue. Exact-size local Chrome captures were reviewed at 1440×900 and
1920×1080, with native 100% display captures covering scrolled states and
keyboard focus. `npm run check` and `npm run build` passed. Batch 25 also moved
the active export path to `data/exports/dashboard/` without changing CSV bytes
and installed the exact recolored icon set under `web/public/branding/`.
Batch 25.1 removed the shared hero/banner component and
`web/public/assets/ev-charging-hero.png`, retained the compact title/source-date
treatment, and reduced shared vertical spacing. At 100% scale, the first
KPI/chart regions move up about 156–161 px; content footprints reduce by
184–191 px depending on route and viewport. The before/after captures and exact
measurements are in
[`reports/batch25_1_visual_qa.md`](reports/batch25_1_visual_qa.md). No DuckDB
object, raw/reference file, source CSV/JSON contract, remote or publication
changed.

## Batch 25.1 design boundary (historical; superseded by Batch 27.1)

[`docs/report04_fleet_charging_design.md`](docs/report04_fleet_charging_design.md)
was the design proposal that preceded the Batch 27 implementation. Its former
04B expansion-scenario scope is superseded by Batch 27.1. The active page now
uses the status-only 04A regional distribution contract with explicit KBA July
2026 / BNetzA September 2026 dates, `CONTEXT_ONLY` ratio labelling, share-gap
limits, and no new export or data join.

## Batch 25 urban/rural dashboard

Batch 25 adds the third React/TypeScript/Vite/ECharts page, `#urban-rural`,
without redesigning `#national` or `#geographic`. The page is titled “Urban vs.
Rural Charging Infrastructure” and is built from the authoritative historical
BBSR 2025 target-unit export joined only to the BNetzA charging-only register
grain. The validated reconciliation is 400 historical BBSR units, 401 source
components and 211,253 charging points.

The page includes four KPI cards, a zero-baseline absolute comparison chart, a
100% stacked mutually exclusive power-band mix, the required comparison table,
three concise findings, confined tooltips, linked category highlighting,
keyboard-accessible selection/clear controls and visible source/limitation
notes. The frontend derives `normal <=22 kW`, `fast >22 and <150 kW`,
`high power >=150 and <350 kW`, and `ultra-fast >=350 kW` from the validated
nested BBSR export thresholds; source exports, DuckDB and raw workbooks remain
unchanged.

`npm run prepare:data`, `npm run check`, and `npm run build` passed using the
temporary official Node runtime available for this local QA. Native Chrome
route/selection/state-restoration checks passed, and exact 100%-scale local
captures were reviewed at 1440×900 and 1920×1080. The production build retains
only the existing non-blocking ECharts chunk-size advisory. No KBA join,
Report 04, remote action, upload, deployment or publication was performed.

The dashboard evidence is in
[`reports/batch25_urban_rural_dashboard_validation.md`](reports/batch25_urban_rural_dashboard_validation.md).
The migration evidence is in
[`reports/batch25_web_only_migration_validation.md`](reports/batch25_web_only_migration_validation.md).

## Batch 24 publication preparation (superseded by Batch 25.1)

The local publication-prep pass remains `PUBLICATION_NOT_READY`. Batch 25.1
removed the decorative hero from the active artifact and retained only the
exact recolored icon sizes/favicon under `web/public/branding/`; the older
hero-bearing capture below is historical Batch 24 evidence, not a current
runtime requirement.
Both root and `/germany-ev-charging-analytics/` production builds passed. A
matching local subpath server returned the HTML, dashboard JSON, map GeoJSON
and brand assets; Chrome loaded all three hash routes and verified geographic
state selection/clear/sorting plus urban/rural category selection/clear without
changing any KPI.

The supplied Pages workflow is manual-only (`workflow_dispatch`) and includes
the locked install, data/type check, repository-subpath build and generated
file guard. The guard still names the removed
`dist/assets/ev-charging-hero.png`, so it is a publication blocker until an
owner-approved workflow update. It was not dispatched. The current working
tree has no absolute local paths after redacting the Batch 24.1 report
reference, but five historical path-change commits remain in reachable
history. Owner-approved history cleanup with a verified backup,
source/data/map/brand licensing approval, Pages settings approval and
dependency audit review remain required. No remote, push, upload or deployment
occurred.

## Batch 24.1 deliverables

- `web/src/pages/NationalSummary.tsx` and
  `web/src/pages/GeographicView.tsx` — confined ECharts tooltips for all seven
  charts and the explicit 16-state table scroll cue with table description.
- `web/src/styles.css` — separated tooltip label/value layout, targeted
  focus-visible behavior without global `outline: none`, and compact table
  scroll-hint styling; the bounded table keeps native scrolling without a
  browser-specific sticky-header paint artifact.
- `docs/web-dashboard-design.md`, `docs/web-user-guide.md`, and
  `docs/reproducibility.md` — updated interaction, accessibility, scrolling
  and verification guidance.
- `reports/batch24_1_final_ui_polish.md` and
  `reports/batch24_1_visual_qa/` — final report plus exact 1440×900 and
  1920×1080 national/geographic captures.

## Batch 24 deliverables

- `web/src/data/theme.ts`, `web/src/pages/NationalSummary.tsx`,
  `web/src/pages/GeographicView.tsx` and `web/src/styles.css` — approved
  palette, compact responsive composition, chart readability and interaction
  refinements; `web/src/App.tsx` carries the Batch 24 handoff label.
- `docs/web-dashboard-design.md` — responsive visual system, exact palette,
  chart roles, map legend and accessibility rules.
- `reports/batch24_web_visual_refinement.md` — implementation, numerical and
  browser QA handoff.
- `reports/batch24_visual_qa/` — exact-size local browser captures plus native
  100% scrolled-state evidence.
- `docs/setup.md`, `docs/web-user-guide.md`, `docs/kpi-summary.md`,
  `docs/limitations.md`, `docs/attribution.md`, `docs/license-choice.md`,
  `docs/github-pages.md`, `docs/release-checklist.md`, and
  `docs/publication-readiness.md` — public setup, usage, analytical,
  attribution, licensing and release boundaries.
- `CONTRIBUTING.md`, `SECURITY.md`, and `.github/workflows/deploy-pages.yml` —
  contribution/security policy and manual-only Pages workflow draft.

## Batch 23 deliverables

- `web/` — Vite/React/TypeScript application with two dashboard pages,
  interactive charts, local map, keyboard-accessible state selection and
  responsive styling.
- `web/scripts/prepare-data.mjs` — deterministic source validation and JSON
  preparation from the approved Batch 19/21 exports.
- `web/public/data/dashboard.json` — normalized, checksum-bearing dashboard
  artifact with exact national, state and history reconciliations.
- `web/public/data/germany-states.geo.json` and
  `web/public/data/geo-attribution.md` — local 16-state geometry and
  provenance.
- `docs/web-dashboard-architecture.md`, `docs/web-dashboard-design.md`, and
  `reports/batch23_web_dashboard_validation.md` — implementation, design and
  validation handoff.

## Previous Tableau diagnostic

Batch 22.6 — Tableau worksheet visual capture completed with
`CANVAS_VISIBLE: NO` and `VISUAL_INTERACTION_NO_GO`. The existing
`Tableau - Book10` window can be activated and its menu state gives limited
worksheet-context evidence (`Sheet 1` and the listed charging data source),
but the native display capture contains only the Tableau menu bar over the
desktop wallpaper. The window-targeted capture fails because the on-screen
window reports CoreGraphics sharing state `0`; no canvas, shelves, Marks card,
Data pane or field controls can be visually grounded. No supported API
activation was retried; no Tableau workbook or authoring change was made. No
DuckDB object, raw/reference file, Crosswalk, BBSR layer, charging object,
Batch 19 export or official KPI deployment changed.

## Last completed Batch

Batch 24 — web visual refinement completed after Batch 23's local dashboard
implementation and Batch 22.6's
Tableau worksheet visual capture, Batch 22.5's
local GUI automation capability check and Batch 22.4's Tableau Desktop
External Client API startup-reset diagnosis,
Batch 22.3's controlled preference validation and Batch 21's
approved two-page Tableau executive overview preparation,
Batch 20's semantic model design, Batch 19's data preparation and export validation, Batch 18's
source-readiness review and Batch 17's
temporal-validity audit, Batch 16's state-level EV
stock versus charging infrastructure comparison and Batch 15's KBA FZ 27
stock, growth, geography and ownership analysis and the Batch 14 BBSR
charging infrastructure statistical analysis,
Batch 13.2's historical BBSR 2025 boundary harmonization, the Batch 13.1
owner-approved scenario, the Batch 13 charging-only layer, Batch 12 two-path
BBSR compatibility investigation, Batch 11 BBSR–KBA audit, Batch 10 reference
build, Batch 09 feasibility assessment, and Batch 08 geographic verification.

## Previous completed Batch

Batch 22.6 — Tableau worksheet visual capture completed before Batch 23 and
after Batch 22.5's local GUI automation capability check. The current host
could activate Tableau and inspect limited menu state, but window capture
reported `CANVAS_VISIBLE: NO`; no workbook authoring was attempted.

## Earlier completed Batch

Batch 21 — approved two-page Tableau executive overview preparation completed
before Batch 22.1 and after Batch 20's semantic model design. It produced
validated presentation CSVs, a two-page implementation specification and
read-only validation, but no native workbook.

Batch 20 — Tableau semantic model and Fact/Dimension architecture design
completed before Batch 21 and after Batch 19's export validation. It produced
the separate-source architecture, relationship contracts and 59-KPI mapping.

Batch 17 — temporal validity and cross-source KPI sensitivity analysis
completed before Batch 18 and after Batch 16's state-level EV stock versus
charging infrastructure comparison and Batch 15's KBA FZ 27 stock, growth,
geography and ownership analysis.

## Historical completed Batch

Batch 13.2 — historical BBSR 2025 boundary harmonization completed after the
Batch 13.1 owner-approved scenario, Batch 13 charging-only layer, Batch 12
two-path compatibility investigation, Batch 11 BBSR–KBA audit, Batch 10
reference build, Batch 09 feasibility assessment, and Batch 08 geographic
verification.

## Latest validated metrics

The latest local DuckDB validation uses BNetzA 2026-09-30 and KBA snapshots 2026-01-01, 2026-04-01, and 2026-07-01.

| Metric | Validated value |
|---|---:|
| BNetzA equipment rows | 117,662 |
| BNetzA populated charging-point slots | 211,253 |
| Declared point count | 211,253 |
| Equipment point-count mismatches | 0 |
| Orphan charging points | 0 |
| Duplicate equipment/point keys | 0 / 0 |
| Declared equipment nominal power | 9,215.4173 MW |
| KBA district rows | 1,200 |
| KBA district codes per snapshot | 400 |
| July 2026 KBA district BEV stock | 2,362,218 |
| Crosswalk rows / distinct KBA codes | 401 / 400 |
| Explicit provisional mappings | 24 = 22 aliases + 2 Trier rows |
| Combined KBA code/date rows | 1,200 = 400 × 3 |
| BBSR Kreis rows / distinct Kreisregion keys | 400 / 362 |
| BBSR compact type row counts | 68 / 131 / 98 / 103 for codes 1 / 2 / 3 / 4 |
| Batch 12 Path A statuses | 399 verified / 1 conditional vintage / 1 unresolved / 0 mixed / 0 conflicting |
| Batch 12 Path A verified coverage | 117,077 / 117,662 equipment = 99.502813%; 210,262 / 211,253 points = 99.530894% |
| Batch 12 Path B statuses | 0 exact / 0 homogeneous / 1 mixed / 2 vintage / 397 unresolved / 0 conflicting |
| Strict KBA-to-BBSR classification coverage | 0 KBA regions / 0 charging points / 0 July BEVs |
| Batch 13 BNetzA-to-BBSR bridge | 401 rows = 399 verified / 1 conditional vintage / 1 unresolved; 399 typed / 2 unclassified |
| Batch 13 unclassified charging coverage | 585 equipment / 991 points = 0.497187% / 0.469106% of national totals |
| Batch 13 BBSR category summary | 5 rows; points and all national charging bands reconcile |
| Batch 13.1 scenario category districts | 68 / 132 / 98 / 103 for codes 1 / 2 / 3 / 4; 401 total; 0 unclassified |
| Batch 13.1 owner override contributions | Hanau 146 equipment / 251 points; Main-Kinzig 439 / 740; 585 / 991 moved from official baseline `UNCLASSIFIED` |
| Batch 13.2 historical target units | 400 BBSR 2025 targets from 401 current BNetzA source components; type counts 68 / 131 / 98 / 103 |
| Batch 13.2 Hanau/Main-Kinzig target | Historical BBSR `06435000`, type 2; 585 equipment / 991 points; no official 2026 Hanau type claimed |
| Batch 13.2 Kassel correction | City `06611000`, type 1; county `06633000`, type 2; official Batch 13 bridge preserved unchanged |

| Batch 14 analysis outputs | 400 historical units; category counts 68 / 131 / 98 / 103; point-weighted fast share 26.08%; unweighted unit mean 31.25%; 30-point share filter excluded 0 units |
| Batch 15 national stock growth | National BEV +330,787 (+16.26%) and PHEV +103,905 (+9.25%), 2026-01-01 to 2026-07-01 |
| Batch 15 KBA regional coverage | 400 codes per snapshot; 1,200 source rows; 0 identity changes, numeric NULLs, or zero denominators |
| Batch 15 percentage-growth ranking | 377 regions eligible at January BEV >=1,000; 23 disclosed exclusions |
| Batch 15 ownership scope | FZ 27.5: commercial/private × BEV/PHEV at 16 states, Sonstige and national grain; 54 wide diagnostic rows |
| Batch 15 historical series | 33 deduplicated national observations from 2018-07-01 through 2026-07-01 |
| Batch 16 state rows | 16 distinct state rows; 0 missing or duplicated state joins |
| Batch 16 primary benchmark | 2,362,218 16-state BEVs / 211,253 points = 11.181938 BEVs per point |
| Batch 16 published-national benchmark | 2,365,047 Deutschland BEVs / 211,253 points = 11.195330 BEVs per point; includes 2,829 Sonstige BEVs |
| Batch 16 state associations | BEV stock/points Pearson 0.991; Spearman 0.985; descriptive only |
| Batch 16 deterministic outputs | 1 report + 3 CSVs; second execution byte-identical |
| Batch 17 commissioning-date quality | 117,662 rows; 0 raw NULL/blank; 0 parsing failures; 0 dates after 2026-09-30 |
| Batch 17 inclusive cutoff | 80 equipment / 136 points exactly on 2026-07-01; 2,762 equipment / 4,888 points after cutoff |
| Batch 17 survivor cohort | 114,900 equipment / 206,365 points; 152,981 normal / 53,384 fast / 39,543 >=150 / 6,335 >=350 kW |
| Batch 17 16-state ratio sensitivity | 11.181938 published vs 11.446796 survivor BEVs/point; +2.37%; survivor is not actual July infrastructure |
| Batch 17 ranking sensitivity | BEVs/point rank changed for 0 / 16 states; fast points/1,000 BEVs rank changed for 4 / 16 |
| Batch 17 KPI publication decision | BEVs/point `CONTEXT_ONLY`; power/ranking/share/correlation `EXPLORATORY_SENSITIVITY`; adequacy `NOT_SUPPORTED` |
| Batch 17 deterministic outputs | 1 report + 4 CSVs; database/source fingerprints unchanged |
| Batch 18 KPI readiness register | 59 rows; 16 `HEADLINE_READY`, 11 `HEADLINE_READY_WITH_DATES`, 8 `CONTEXT_ONLY`, 17 `EXPLORATORY`, 7 `NOT_SUPPORTED` |
| Batch 18 historical infrastructure feasibility | `BLOCKED` with current single BNetzA snapshot; commissioning cohort retained as exploratory only |
| Batch 18 Tableau readiness | Existing state, KBA-only, BBSR charging-only and temporal outputs suitable for separate extract planning; no Tableau asset created |

The deployed maximum-per-point parser classifies 156,155 points at or below 22 kW, 55,098 above 22 kW, 40,950 at or above 150 kW, and 6,950 at or above 350 kW. These are declared-power classifications, not utilization measures.

## Implemented components

- Source manifest and four primary plus one BBSR reference XLSX inventory.
- Streaming source profiling and schema inspection.
- DuckDB raw, core, reference, and analytics layers.
- Charging equipment and charging-point normalization.
- KBA state, district, postcode, municipality, and national-history structures.
- Versioned crosswalk CSV and Batch 03 validation report.
- Read-only named-query Batch Analysis Runner.
- English project documentation, KPI catalog, data dictionary, and geographic methodology.
- Batch 05 read-only regional power-band and aggregate-before-join validation.
- Batch 06 permanent `reference.bnetza_kba_district_crosswalk_2026` table.
- Batch 06 `analytics.charging_by_kba_district_2026_09_30` regional view.
- Batch 06 `analytics.kba_district_charging_vs_bev_2026` combined view.
- Source-aware `analytics.charging_by_state` view with unchanged baseline metrics.
- Reproducible deployment SQL, controlled deployment script, independent validator, and verified ignored backup.
- Batch 06.1 English KPI documentation audit and comparison report.
- Batch 06.1 status vocabulary separating validated, provisional, exploratory, not-yet-validated, proposed, and unsupported measures.
- Private Persian KPI reference maintained outside the Git worktree.
- Batch 06.2 complete local relocation with before/after inventory and hash verification.
- Batch 06.2 post-relocation database, backup, crosswalk, Git, and Python/DuckDB runtime checks.
- Local DBeaver connection/output settings and the VS Code workspace record updated to the relocated project outside Git.
- Batch 07 authoritative evidence review of all 24 provisional crosswalk rows.
- Batch 07 evidence classification: 22 independently supported row/entity mappings, 2 partially supported shared Trier-region mappings, and 0 unresolved row identities; all 24 remain operationally provisional.
- Batch 07 Trier finding: KBA FZ 27.15 reports 7,869 July 2026 BEVs for combined row `07211 TRIER-SAARBURG`; Destatis separately identifies Trier city `07211` and Trier-Saarburg `07235`.
- Batch 08 geographic code verification report with a complete 22-alias evidence matrix, dated Hanau checks, Trier stock treatment, source limitations, and owner decisions.
- Batch 08 finding: all 22 aliases have direct row-level five-digit key evidence, but no universal KBA-to-AGS/ARS equivalence was found; the two Trier rows remain entity-level combined-region evidence and all 24 operational statuses remain provisional.
- Batch 08 finding: Hanau and Main-Kinzig-Kreis are separate in BNetzA 2026-09-30 and KBA FZ 27.15 on all three 2026 dates; no current coverage mismatch was measured.
- Batch 09 BBSR feasibility report: official four-category BBSR reference workbook identified; 400 Kreis rows, 362 Kreisregion keys, compact codes 1–4, licensing, Umsteigeschlüssel, strategy comparison, and KPI suitability documented without integration.
- Batch 09 finding: a read-only five-digit prefix screen found 399 intersections between the 400 July 2026 KBA codes and the BBSR 2025 Kreis table; Hanau `06415` is absent from the 2025 BBSR vintage, Trier-Saarburg `07235` is absent from KBA's 400-code table, and KBA `07211` is a mixed BBSR-type registration region.
- Batch 10 BBSR reference: official 2025 workbook preserved with source/derived checksums; six sheets inspected; deterministic 400-row CSV built from Kreisreferenz with 362 Kreisregion keys and 36 multi-district groups; source rows retained without KBA assignment.
- Batch 10 BBSR compatibility review: Hanau remains absent from the 2025 BBSR vintage; Main-Kinzig-Kreis is type 2; Trier city is type 1 and Trier-Saarburg type 3 in separate rows; no shared KBA stock is allocated.
- Batch 11 BBSR/KBA compatibility audit: all 400 KBA regions are represented in a deterministic non-operational output; no `EXACT` or `HOMOGENEOUS_COMPOSITE` status is supported without an authoritative dated bridge; Trier is `MIXED`, Hanau/Main-Kinzig are `VINTAGE_CONFLICT`, and the remaining 397 regions are `UNRESOLVED`.
- Batch 11 coverage: status denominators reconcile to 211,253 charging points and 2,362,218 July BEVs; unresolved rows remain in the denominator and no BBSR category KPI is calculated.
- Batch 11 reproducibility: read-only DuckDB integrity checks, source fingerprints, syntax checks, deterministic repeat, and audit CSV coverage all passed.
- Batch 12 two-path BBSR investigation: Path A retained all 401 BNetzA source districts and found 399 verified-compatible rows, one Main-Kinzig vintage condition, and one unresolved Hanau row; Path B retained all 400 KBA regions and found no strict verified classification coverage.
- Batch 12 Path A coverage: verified rows represent 117,077 equipment records and 210,262 charging points; the result is conditional, charging-only, source-grain descriptive evidence and not a production BBSR mapping.
- Batch 12 Path B finding: KBA `07211` remains the mixed Trier/Trier-Saarburg registration region with 503 charging points and 7,869 July BEVs counted once; no stock allocation was made.
- Batch 12 official-resource review: Destatis, BBSR, Federal Employment Agency, KBA, Hessen, and Trier documentation was reviewed; no universal dated KBA-to-AGS/ARS/KRS/BBSR bridge was verified.
- Batch 12 reproducibility: read-only DuckDB inspection, source fingerprints, syntax checks, deterministic repeat, denominator reconciliation, and documentation-link checks passed.
- Batch 13 deployment: the separate source-grain bridge, charging district view, and five-row category summary were deployed after a verified ignored backup; a second execution was repeat-safe; national charging totals and all category denominators reconcile.
- Batch 13 safeguards: Main-Kinzig settlement type remains NULL, Hanau remains unresolved/NULL, Trier city and county remain separate, no KBA vehicle-stock join was created, and all four existing KBA/state objects match the pre-deployment backup.
- Batch 13.1 deployment: the two-row owner-override reference, 401-row scenario district view, and four-row category view were deployed after a verified ignored backup; a second execution was idempotent; scenario totals reconcile and no scenario district is unclassified.
- Batch 13.1 safeguards: Hanau category 1 is explicitly an owner-approved analytical assumption, not an official BBSR 2025/2026 classification; Main-Kinzig category 2 is a historical BBSR 2025 carry-forward with a 2026 Hanau-separation caveat; both overrides remain `official_bbsr_verification = false`.
- Batch 13.2 audit and deployment: strict and semantic bidirectional anti-joins identified the Kassel alias/join error and Hanau's true vintage difference; official Hessian boundary evidence supported the historical Hanau-plus-remaining-Main-Kinzig union; the new versioned reference and views passed national reconciliation and repeat-safe deployment.
- Batch 13.2 safeguards: the new layer uses raw BBSR `SLK2025` city/county form, corrects Kassel only in the new layer, keeps BNetzA `2026-09-30` and BBSR `2025-12-31` visible, does not manufacture an official 2026 Hanau type, and does not reference KBA vehicle stock.
- Batch 13.2 artifacts: `reference.bnetza_bbsr_historical_harmonization_2025`, `analytics.charging_by_bbsr_district_2025_harmonized`, `analytics.charging_by_bbsr_type_2025_harmonized`, the deterministic 401-row reference CSV/manifest, and the full deployment report.
- Persistent AGENTS.md, changelog, and local Git configuration.
- Batch 14 read-only analyzer `scripts/14_analyze_bbsr_charging_patterns.py` with deterministic type/district CSVs and analytical report.
- Batch 14 statistical findings: type 2 has the largest absolute point and fast-point totals; type 4 has the highest within-category fast share; all-unit weighted fast share is 26.08% versus a 31.25% unweighted unit mean.
- Batch 14 KPI controls: descriptive shares, distributions, and concentration screens are not accessibility, demand, utilization, quality, or causal measures; BBSR-based BEV-to-charger ratios remain unsupported.
- Batch 15 read-only analyzer: `scripts/15_analyze_kba_ev_stock.py` with worksheet, national, state, district, and ownership diagnostics plus report `reports/batch15_kba_ev_stock_analysis.md`.
- Batch 15 safeguards: DuckDB opened read-only; all three KBA workbook fingerprints matched; no BBSR join, charging join, Crosswalk update, Trier allocation, database write, raw workbook write, or new KPI object was performed.
- Batch 15 finding: national BEV stock grew faster than PHEV stock in January–April, April–July, and January–July; all growth and penetration measures remain explicitly descriptive.
- Batch 16 read-only analyzer: `scripts/16_analyze_state_ev_charging_alignment.py` with complete state, national-reconciliation and association diagnostics plus report `reports/batch16_state_ev_charging_alignment.md`.
- Batch 16 safeguards: one charging row and one KBA vehicle row per state before joining; `Deutschland`, `Sonstige` and 400-region scopes kept separate; PHEV not double-counted inside `Hybrid insgesamt`; equipment statuses retained; maximum-per-point power definitions preserved; both snapshot dates visible.
- Batch 16 validation: exact 16-state coverage, 117,662 equipment, 211,253 points, all power bands, 0 invalid-power points, 0 duplicate/orphan/mismatched point checks, 6 source fingerprints matched, unchanged DuckDB hash, and byte-identical second execution.
- Batch 16 interpretation: cross-source ratios and correlations are exploratory/descriptive only; no infrastructure adequacy, shortage, surplus, accessibility, utilization, demand or causal claim is made.
- Batch 17 read-only analyzer: `scripts/17_analyze_temporal_kpi_validity.py` with commissioning-date audit, published/survivor cohort metrics, 16-state temporal sensitivity, KPI publication matrix and fixed-denominator vehicle-stock diagnostics.
- Batch 17 safeguards: commissioning date remains equipment-level with raw value preserved; no point activation field exists; all September statuses remain in scope; point rows use source-aware keys and maximum-per-point power classification; published and survivor perspectives remain separate.
- Batch 17 validation: 0 commissioning parsing failures, 0 future dates, 0 duplicate/orphan/mismatched points, exact KBA January/April/July and July national/16-state/`Sonstige`/400-region reconciliation, 6 source fingerprints matched, unchanged DuckDB hash, and deterministic outputs.
- Batch 17 interpretation: the full September comparison is cross-snapshot descriptive; the survivor cohort is not actual July infrastructure. BEVs per point is secondary context only, not a headline adequacy metric.
- Batch 18 readiness review: canonical statuses are `HEADLINE_READY`, `HEADLINE_READY_WITH_DATES`, `CONTEXT_ONLY`, `EXPLORATORY` and `NOT_SUPPORTED`; historical infrastructure-panel development is blocked; BBSR vehicle-stock integration remains blocked; the historical Tableau implementation remains archived and approval-gated rather than a current delivery path.
- Batch 18 artifacts: `reports/batch18_analytics_readiness_review.md`, `reports/batch18_kpi_readiness_register.csv`, `reports/batch18_historical_data_feasibility.md`, `reports/batch18_tableau_analysis_candidates.md` and `reports/batch18_readiness_decisions.md`.

## Open issues

- All 24 provisional mappings have completed the Batch 08 evidence review; 22 aliases have direct row-level key evidence and two Trier rows remain entity-level combined-region evidence because KBA combines them. Operational status promotion still requires owner approval, and no universal KBA-code-to-AGS/ARS mapping was found.
- Historical boundary compatibility remains unknown outside the three 2026 FZ 27.15 snapshots. A boundary-vintage note and additional historical evidence are required before older or cross-product regional trends are published.
- The deployed official BBSR layer is intentionally source-grain and charging-only. Its five-row baseline covers 399 verified typed districts plus two `UNCLASSIFIED` rows (Main-Kinzig conditional-vintage and Hanau unresolved). Batch 13.1 adds a separate owner scenario with 401 classified source districts, and Batch 13.2 adds a separate historical BBSR 2025 target reconstruction with 400 target units; neither is an official BBSR 2026 classification and Path B still has no authoritative dated KBA-to-BBSR bridge. Trier code `07211` remains mixed, and no stock is allocated.
- Batch 13.2 resolves the current analytical discrepancy without revising prior layers: Kassel city is `06611000` type 1 only in the new harmonized view, while Hanau and remaining Main-Kinzig are combined to historical BBSR `06435000` type 2. Population figures are contextual evidence, not a replacement for the BBSR type rule.
- The current helper `connector_power_kw_single` does not parse multi-value power strings; the complete bands use the deployed maximum-per-point expression over `connector_power_raw`.
- The 400-district KBA total differs from the state-level Deutschland total because of the current Sonstige/reporting-structure reconciliation.
- One BNetzA coordinate falls outside a broad Germany bounding check and remains uncorrected.
- BNetzA and KBA snapshot dates are not contemporaneous, and the BNetzA register is not exhaustive.
- Batch 16 cross-source measures use KBA `2026-07-01` and BNetzA `2026-09-30`; the 16-state benchmark excludes KBA `Sonstige`, while the separate published-national benchmark includes 2,829 `Sonstige` BEVs. Neither benchmark is an adequacy measure.
- Batch 17 found no point-level activation date or historical availability field. The commissioning-date cohort is reproducible at equipment grain only; the September survivor result is not a true July snapshot, an upper/lower bound, or observed infrastructure growth.
- Batch 17 recommends BEVs per registered point only as `CONTEXT_ONLY` secondary context. Its published 16-state ratio is 11.181938 and the survivor sensitivity is 11.446796 (+2.37%); ranking stability does not establish temporal validity or adequacy.
- Batch 18 confirms that genuine historical infrastructure analysis is `BLOCKED` until multiple independently dated infrastructure snapshots, stable identity/change evidence and completeness metadata are available. The canonical register is the current publication control.
- Batch 15 validates PHEV change/growth and PHEV passenger-car penetration as descriptive source-grain measures; they remain unsuitable for sales, utilization, demand, or causal interpretation.
- Operator, city/county, payment/opening/connector, and KBA ownership/postcode/municipality analyses remain proposed pending denominator, grain, and normalization decisions.
- Historical Tableau reporting, production BBSR/KBA compatibility, final license review, and GitHub publication remain incomplete or gated. Tableau is not an active delivery path. The Batch 11 and Batch 12 audit CSVs remain non-operational; Batch 13 official category KPIs and Batch 13.1 scenario KPIs are limited to separate BNetzA source-grain charging paths.
- Historical Tableau Desktop native-authoring experiments remain `CONDITIONAL_GO` only and are closed as a release path: Node.js/npm >=22.7.5, an isolated official source build, a local `tableau-desktop` stdio entry, a running Tableau Desktop External Client API session and a live capability/readback smoke test would still be required for any separately approved archival investigation. The official Desktop MCP does not need Accessibility or Screen Recording permissions, but its exact Tableau Desktop 2026.3 compatibility was never proven.
- Batch 22.2 completed the isolated official build and Codex registration, but the live handshake stopped at `list-instances`: Tableau Desktop 2026.3.0 was running with `Settings.ExternalApiEnabled=0`, so no External Client API discovery file or session was available. Enabling that existing preference requires explicit owner approval; no authoring call is authorized until the read-only handshake passes.
- Batch 22.3 used the verified user domain `com.tableau.Tableau-2026.3` and key `Settings.ExternalApiEnabled`; the exact plist backup passed byte/hash validation, the integer write `0 → 1` initially passed, and Tableau reverted it to `0` during startup. Batch 22.4 confirmed that the same startup records `FreeEditionActive` and that the installed External Client API libraries are present. The report treats the startup edition/licensing gate as the confirmed immediate reset mechanism while leaving the undocumented internal product rule explicitly qualified. Both discovery locations remained absent, `list-instances` still failed, and no live fields/workbook metadata were read.
- Batch 22.4 found no matching system, ByHost, managed-preference or MDM setting, no MCP configuration cause, and no official Tableau documentation promising External Client API availability for the current Free Edition state. The supported next step is an owner decision about a paid supported Desktop configuration/support inquiry or an isolated GUI fallback; no further preference retry is authorized.
- Batch 22.5 verified the VS Code OpenAI Codex extension's local automation host. Effective System Events/Accessibility and Screen Recording tests passed, but the blank Tableau `Book1` start pane exposed no worksheet tabs or field pane; the result is `LOCAL_AUTOMATION_PARTIAL`, not an authoring pass. The TCC database itself remained unreadable, no permission was changed, and no tab selection, field interaction, workbook save or dashboard edit was attempted.
- Batch 22.6 established that the current local screen capture route cannot see the Tableau window body: `/usr/sbin/screencapture` captured a valid display PNG, while `screencapture -l` failed for the on-screen window with CoreGraphics sharing state `0`; the exact-bounds control capture showed only wallpaper. Menu metadata indicates `Sheet 1` and a listed charging data source, but the worksheet canvas, Rows/Columns shelves, Marks card, Data pane, fields and tabs remain unavailable. The visual route is `NO-GO` under the current host; no permission change, workbook edit or API retry was made.
- CSV attachment, official 16-state map recognition, exact dashboard styling and native save/readback remain verification gates. `apply-datasource` does not import new datasource files; the approved path must validate `open-file` attachment and the resulting workbook state before real dashboard authoring.
- The preserved ignored `.venv` has historical absolute paths in its activation scripts and `pip` entry-point shebangs; `.venv/bin/python` and `.venv/bin/python -m pip` work, but the environment requires explicit repair or recreation in a future approved task.

## Pending decisions

- Decide whether and how to promote the 22 row/entity-supported aliases while retaining explicit KBA-versus-AGS/ARS terminology.
- Decide the final display treatment of shared Trier code 07211; preserve the combined KBA registration-region interpretation unless direct allocation evidence is approved.
- Decide whether to require a dated historical-boundary compatibility note and additional pre-2026 KBA snapshots before publishing historical or cross-product regional trends.
- Decide whether point-power parsing becomes a reusable core field rather than remaining in the deployed geographic view.
- Approve or defer the candidate KPI domains recorded in the Batch 06.1 audit, including PHEV change/growth, city/county, operator, descriptive source fields, and KBA ownership/postcode/municipality analyses.
- Approve a dated BBSR/KBA compatibility bridge, the `mixed_or_unresolved` and `vintage_mismatch` statuses, Hanau treatment, and any future KBA-level BBSR or historical-presentation reuse before integration.
- Approve whether new authoritative evidence can promote any Batch 11 audit rows to `EXACT` or `HOMOGENEOUS_COMPOSITE`; preserve the no-allocation rule for Trier and the vintage-conflict rule for Hanau/Main-Kinzig.
- Preserve the deployed labelled source-grain charging-only view and review whether a later BBSR vintage is needed for Main-Kinzig/Hanau category comparisons.
- Decide whether a post-2026 BBSR reference is required for an official current-boundary classification or public Hanau/Main-Kinzig comparison; the deployed Batch 13.2 historical comparison remains explicitly vintage-labelled. Separately decide whether to commission a product-specific dated KBA-to-AGS/ARS/KRS bridge; do not approve a universal prefix rule.
- Reaffirm that KBA `07211` remains the combined Trier/Trier-Saarburg display region and that its 7,869 July BEVs are not allocated between BBSR rows.
- Decide whether historical KBA snapshots are required before publishing pre-2026 or cross-vintage regional trends.
- Approve any new source download, future DuckDB object, new presentation technology or BBSR KPI separately; none is authorized by Batch 12.
- Complete source-derived extract and publication licensing review.
- Keep the owner-approved scenario visibly separate from the official BBSR 2025 baseline in every downstream report; do not relabel Hanau as an official BBSR 2026 type.

## Next planned work

The supported current product is web-only. Do not retry the historical Tableau
preference/MCP/GUI route or treat it as a release dependency. Remaining work is
owner-controlled publication review: resolve the five historical personal-path
commits, complete source/GeoJSON/brand redistribution review, triage the npm
audit findings, confirm Pages settings, reproduce the clean-checkout checks and
approve a manual workflow dispatch. Keep historical infrastructure-panel
development and KBA-to-BBSR vehicle integration deferred until their evidence
prerequisites exist.
Keep the official Batch 13 baseline, Batch 13.1 scenario and Batch 13.2
historical layer separate from any future KBA vehicle-stock integration.

## Last local Git commit reference

Local handoff commits are kept on `main`; an existing `origin` remote is
configured, but no remote action was taken in Batch 25.

## Batch 19 completed outputs

The exporter `scripts/19_prepare_dashboard_data.py` opens DuckDB with
`read_only=True`, validates the source object contract and prior fingerprints,
aggregates equipment and point grains separately, and writes nine CSVs under
`data/exports/dashboard/`. The extracts contain 1, 16, 400, 4, 48, 1,200, 16,
16 and 33 rows respectively. The national BNetzA totals are 117,662 equipment,
211,253 point slots, 156,155 normal points, 55,098 fast points, 40,950 points
>=150 kW, 6,950 points >=350 kW and 9,215.4173 MW declared equipment nominal
power.

The BBSR exports preserve 400 historical target units from 401 source
components, consolidate Hanau with remaining Main-Kinzig-Kreis to `06435000`
type 2, retain corrected Kassel city `06611000` type 1, and keep Trier city and
Trier-Saarburg separate. The KBA exports preserve `07211` as one
`TRIER-SAARBURG` registration region without allocation. Batch 16/17 source
outputs are reused with their existing publication statuses; no KPI status was
promoted or downgraded.

Measured validation is recorded in
[`reports/batch19_dashboard_data_validation.md`](reports/batch19_dashboard_data_validation.md)
and file provenance/checksums in
[`data/exports/dashboard/export_manifest.json`](data/exports/dashboard/export_manifest.json).

## Batch 20 completed outputs

Batch 20 produced a design-only Tableau semantic specification:

- [`docs/tableau-semantic-model.md`](docs/tableau-semantic-model.md)
- [`docs/tableau-fact-dimension-catalog.md`](docs/tableau-fact-dimension-catalog.md)
- [`docs/tableau-relationship-design.md`](docs/tableau-relationship-design.md)
- [`reports/batch20_semantic_model_validation.md`](reports/batch20_semantic_model_validation.md)
- [`reports/batch20_architecture_decision.md`](reports/batch20_architecture_decision.md)
- [`reports/batch20_kpi_model_mapping.csv`](reports/batch20_kpi_model_mapping.csv)

The recommended architecture is separate Tableau data sources backed by the
existing nine Batch 19 exports. The mapping contains exactly 59 unique KPI IDs.
Read-only validation passed for actual schemas/types, export row counts and
checksums, natural keys, state/date matches, 401-to-400 BBSR harmonization,
required baselines, source fingerprints, and unchanged DuckDB bytes. No
physical Fact/Dimension table, Tableau asset, schema change, source change,
new dataset, remote, upload or publication was created.

## Batch 21 completed outputs

Batch 21 prepared the two approved dashboard contracts from the validated
Batch 19 files. The new power-band file uses normal, fast-but-below-150,
high-power-below-350 and ultra-fast bands, which reconcile to 211,253 points.
The new equipment-status file keeps the 20 `In Wartung` records visible.

The preparation script checks all nine Batch 19 export hashes, all 12
manifest-listed source/reference/report fingerprints, the required national
figures, all 33 national history rows, exactly 16 geographic states, the
sixteen-state BEV/PHEV scope and the validated state rankings. It opens DuckDB
read-only and confirmed the unchanged hash
`5d2dc0b3c5800499bf3d2e41fd82a899315bcb713c267572ade7dc1b4c6a66d3`.

The specification is
[`docs/tableau-executive-overview.md`](docs/tableau-executive-overview.md),
and the validation report is
[`reports/batch21_tableau_overview_validation.md`](reports/batch21_tableau_overview_validation.md).
The workbook, screenshots, map recognition result and any `.twb`/`.twbx` path
remain pending manual Tableau Desktop authoring; no public publication was
attempted.

## Batch 22.1 completed outputs

Batch 22.1 investigated the official Tableau Desktop Authoring MCP in
read-only mode and recorded a `CONDITIONAL GO` in
[`reports/batch22_1_tableau_desktop_mcp_feasibility.md`](reports/batch22_1_tableau_desktop_mcp_feasibility.md).
The report confirms that the official Desktop build exposes native worksheet,
dashboard, calculated-field, template, formatting, screenshot and workbook
save/readback tools through Tableau's local External Client API. The current
macOS project environment has Tableau Desktop 2026.3.0 installed, but no
Node.js/npm runtime, Tableau MCP configuration, running Desktop discovery
file or callable MCP tool. The report provides the minimum approval-gated
build, configuration, live smoke-test and dashboard-authoring sequence.

No package, Codex setting, macOS permission, source/reference file, DuckDB
object, export, workbook, screenshot, remote, upload or publication changed.

## Batch 22.2 setup outputs

Batch 22.2 installed the official Tableau MCP source in an isolated local
checkout at tag `v5.3.0`, revision
`8c0ac37a336cd6c3dcf57f9a3dfc86b6541281f0`, using local Node.js `v22.23.4`.
`npm ci` and `npm run build:desktop` passed and produced
`build/index.desktop.js` plus `build/desktop/data/`. Codex CLI `0.163.0`
registered `tableau-desktop` with the absolute Node entrypoint and
`PRODUCT_TELEMETRY_ENABLED=false`; existing MCP entries were preserved.

The actual MCP initialized and exposed 85 tools, and headless
`list-templates` returned `trend-line-chart`. The required live
`list-instances` call failed because Tableau Desktop 2026.3.0 published no
External Client API discovery file; the read-only preference probe found
`Settings.ExternalApiEnabled=0`. The setup therefore remains
`MCP_SETUP_PARTIAL`. No authoring call, workbook, database, export, source
crosswalk, screenshot, remote, upload or publication was created or modified.
Full evidence is in
[`reports/batch22_2_tableau_mcp_setup.md`](reports/batch22_2_tableau_mcp_setup.md).

## Batch 22.3 External Client API validation outputs

Batch 22.3 performed the owner-approved, read-only/controlled validation in
[`reports/batch22_3_tableau_external_api_validation.md`](reports/batch22_3_tableau_external_api_validation.md).
The exact preference domain was `com.tableau.Tableau-2026.3`, the physical
plist was the user preference file for Tableau Desktop 2026.3,
and the key was `Settings.ExternalApiEnabled`. A timestamped backup outside
Git passed byte comparison, plist parsing and SHA-256 validation.

The integer value changed from `0` to `1` and passed immediate readback, but
Tableau Desktop 2026.3.0 reset it to `0` on launch. The observed launch PID was
`66196`; it exited gracefully. Both documented discovery directories remained
absent. Official MCP `list-instances` failed, while headless `list-templates`
returned the existing 137-template catalog. No live workbook inspection or
authoring was attempted, and the project remains
`TABLEAU_WORKBOOK_NOT_YET_CREATED`.

## Batch 22.4 External Client API diagnosis outputs

Batch 22.4 completed the required read-only diagnosis in
[`reports/batch22_4_tableau_external_api_diagnosis.md`](reports/batch22_4_tableau_external_api_diagnosis.md).
The local evidence confirms the startup reset sequence and rules out the
readable system/managed-preference and MCP-configuration alternatives. The
official Tableau source and licensing documentation review found no supported
Free Edition method for keeping `Settings.ExternalApiEnabled=1`. The official
MCP build remains unchanged and paused; the GUI fallback is feasible but
approval-gated because computer-use entries and relevant macOS permissions are
disabled. No project data, schema, export, workbook or publication changed.

## Batch 22.5 local GUI automation outputs

Batch 22.5 completed the required local permission and capability check in
[`reports/batch22_5_local_automation_capability_check.md`](reports/batch22_5_local_automation_capability_check.md).
The exact shell host was the VS Code OpenAI Codex extension's native `codex`
app-server (PID `63398` during the probe), with
`codex-code-mode-host` as its child. Read-only System Events and native
Accessibility operations succeeded against Tableau Desktop 2026.3.0, and
`/usr/sbin/screencapture` produced a valid 2560 × 1600 PNG. A TCC database
query was denied by macOS; no bypass or permission change was attempted.

Tableau was launched normally and exposed process PID `69292` and window title
`Tableau - Book1`. The AX tree visited 339 nodes and exposed menus, start-pane
controls, `New Worksheet`, `Clear Sheet` and a `Tables` outline, but no
worksheet-tab or field-pane controls. The screenshot did not show a rendered
worksheet canvas. No tab selection, worksheet creation, field drag, dashboard
edit, workbook save/reopen or data-source change was performed. Tableau was
closed normally, `Settings.ExternalApiEnabled` remained `0`, and the project
remains `TABLEAU_WORKBOOK_NOT_YET_CREATED` with result
`LOCAL_AUTOMATION_PARTIAL`.

## Batch 22.6 Tableau worksheet visual capture outputs

Batch 22.6 completed the read-only visual capture in
[`reports/batch22_6_tableau_worksheet_visual_capture.md`](reports/batch22_6_tableau_worksheet_visual_capture.md).
The existing Tableau Desktop 2026.3 process was activated without opening,
creating or editing a workbook. The current window was `Tableau - Book10`,
CoreGraphics window ID `8660`, with bounds `188,76,960,628` and on-screen
sharing state `0` (`kCGWindowSharingNone`).

The native full-display command produced a valid 2560 × 1600 PNG, but the
image showed only the Tableau menu bar over desktop wallpaper. The
window-targeted `screencapture -l 8660` call returned
`could not create image from window`, and a capture of the exact window
rectangle also contained only wallpaper. Menu metadata provided limited
worksheet-context evidence (`Window → Sheet 1` and listed
`national_charging_2026_09_30` data source), but the actual canvas, Rows and
Columns shelves, Marks card, Data pane, fields and worksheet tabs were neither
visually visible nor exposed by Accessibility. The validated result is
`CANVAS_VISIBLE: NO` and `NO-GO` for screenshot-based local GUI interaction.

No ScreenCaptureKit permission was added, no MCP retry or preference write was
performed, and no workbook, data, source, export, database object, remote,
upload or publication changed.
