# Publication readiness

## Batch 46 updated sanitized candidate — 2026-11-09

Result: `LOCAL_RELEASE_CANDIDATE_READY; PUBLIC_BASELINE_UNCHANGED`.

The independent candidate commit is
`9981819f07771440f51c67d3ab5d6b1c9423c03f` and contains 55 tracked files:
validated sanitized extracts, all six approved report routes, the unnumbered
quality section, the existing four branding files, local map, notices, and the
manual Pages workflow. It excludes Reports 06/08, raw workbooks, DuckDB/WAL,
private reference material, internal reports, source-preparation modules,
screenshots, unused icons, secrets and machine-local paths.

Deterministic checks, build, Pages-base artifact/HTTP smoke, KPI reconciliation
and static privacy scans passed. Interactive desktop/mobile/Console QA remains
open because the computer-use browser host was unavailable. Publication is not
claimed: the existing public baseline remains at `a04ce063b305e60d4b304efb02dc7fdaa7c84eb9`
until a future owner-approved push and deployment.

## Batch 42 documentation-only follow-up — 2026-11-05

Result remains `RELEASE_PUBLIC_VERIFIED`. This follow-up updates the public
portfolio README, public snapshot status, and attribution wording after the
verified release. It adds no publication gate and changes no application,
dataset, KPI, asset, dependency, workflow, or deployment state. Historical
Batch 40/39 `RELEASE_NO_GO` entries below remain historical evidence.

The local public documentation commit must be explicitly pushed before the
README/attribution wording is visible on the remote. If pushed, rerun the
manual `Publish EV dashboard to GitHub Pages` workflow and verify all four hash
routes and the allow-listed artifact.

## Batch 41 verified public release — 2026-11-05

Result: `RELEASE_PUBLIC_VERIFIED`.

The first public release is available at the canonical dashboard URL:
<https://sonazariso.github.io/germany-ev-charging-dashboard/>. The public
repository is
<https://github.com/sonazariso/germany-ev-charging-dashboard>, the release
commit is
<https://github.com/sonazariso/germany-ev-charging-dashboard/commit/a04ce063b305e60d4b304efb02dc7fdaa7c84eb9>,
and the successful deployment run is
<https://github.com/sonazariso/germany-ev-charging-dashboard/actions/runs/42016860923>.

Canonical report URLs:

- [National Summary](https://sonazariso.github.io/germany-ev-charging-dashboard/#national)
- [Geographic View](https://sonazariso.github.io/germany-ev-charging-dashboard/#geographic)
- [Urban vs. Rural Charging Infrastructure](https://sonazariso.github.io/germany-ev-charging-dashboard/#urban-rural)
- [EV Fleet & Charging Regional Distribution](https://sonazariso.github.io/germany-ev-charging-dashboard/#fleet-charging)

- [x] Public repository and successful GitHub Actions deployment verified.
- [x] Sanitized release contains 46 files in one independent zero-parent
  initial commit.
- [x] All 34 audited screenshots and the three unnecessary icon sizes
  (`icon-192.png`, `icon-512.png`, `icon-1024.png`) are absent.
- [x] Owner confirmed all four routes opened successfully on Mac and iPhone.
  This is owner-confirmed live availability, not independent device testing.
- [x] Previous local mobile functional QA remains documented separately in
  [Batch 35](../reports/batch35_mobile_responsive_qa.md).

The accepted `echarts@5.6.0` security risk remains unchanged through
2026-12-04. The public workflow’s Node.js/runner warnings and the ECharts
review are maintenance follow-ups; they do not alter the verified release
status. The detailed evidence and known limitations are in the
[Batch 41 release verification report](../reports/batch41_release_verification.md).

## Batch 40 independent repository preparation — 2026-11-05

Result: `RELEASE_NO_GO` for public publication; the sanitized candidate is
ready for owner review as an independent repository. The full evidence is in
the [Batch 40 final preparation report](../reports/batch40_final_publication_preparation.md).

- The candidate at `../germany-ev-charging-analytics-release-candidate-20261105`
  contains exactly 46 approved tracked files and has one new root commit on
  `main`: `a04ce063b305e60d4b304efb02dc7fdaa7c84eb9`. It has no parent commits,
  no remote, and no original project history.
- The candidate workflow uses
  `VITE_BASE_PATH=/germany-ev-charging-dashboard/` for the proposed
  `sonazariso/germany-ev-charging-dashboard` repository and allow-lists only
  the intended production HTML, bundles, data/notice files, and four direct
  branding assets.
- The four branding hashes, all source notices, the 34 screenshot exclusion,
  the three unused icon exclusions, and the sanitized inventory remain as
  recorded in Batch 39. No application, data/KPI, design, branding-byte, or
  dependency change was made.
- Candidate `npm ci`, `npm run check`, fresh Pages-base build, HTTP asset
  smoke, four-route browser rendering, 390px responsive validation, and
  Console review passed; only the known ECharts `5.6.0` listener advisories
  appeared.

Remaining gates are owner approval, creation/configuration of the new GitHub
repository and Pages settings, one approved push, manual Actions dispatch,
deployment, and live four-route verification. Revisit the accepted ECharts
`5.6.0` risk before 2026-12-04. No publication action has occurred.

## Batch 39 release-candidate review — 2026-11-05

Result: `RELEASE_NO_GO` for public publication. The complete evidence is in
the [Batch 39 report](../reports/batch39_public_release_blockers.md).

- The independent candidate now contains 46 files: the 42 history-free
  dashboard files plus the four directly used branding files restored at their
  required runtime paths. All 34 screenshots and the three unused icon sizes
  are excluded. No original Git history is included.
- The owner declared that all branding images were AI-generated by the owner
  for this project. The exact four hashes, prior Adobe publish-kit byte-match
  evidence, current Adobe-term check, third-party restriction check, and the
  limits of the missing product/account/session metadata are recorded. The
  declaration clears the exact four files for this project candidate; it does
  not relicense them under MIT or claim exclusive copyright in every
  jurisdiction.
- The exact production CSV/JSON/GeoJSON inventory is documented with hashes,
  source roles, required BNetzA/KBA/BBSR/GeoJSON attribution, and changed-data
  notices. Official/source terms support the included transformed and
  combined files when these notices remain attached. The BBSR page returned
  HTTP 503 during the current recheck, but its official workbook usage record
  supplies the dataset-specific license and recommended source text.
- Source and isolated-candidate check/build validation passed, the four-file
  branding guard passed, and the 46-file inventory scan found no screenshots,
  unused icons, raw workbooks, private reference, local paths, `.git`,
  `node_modules`, or `dist`. The existing Batch 35–38 browser and owner-mobile
  evidence remains valid for the unchanged four routes and responsive fixes.

Remaining publication gates are explicit owner authorization to select/create
the future public repository, Pages settings and CI, push/dispatch/deployment,
and live four-route verification. The local repository history must not be
pushed. The accepted ECharts `5.6.0` boundary remains unchanged through
2026-12-04.

## Batch 38 sanitized public release — 2026-11-05

Result: `RELEASE_NO_GO`. The [Batch 38 report](../reports/batch38_sanitized_public_release.md)
records the separate responsive application commit, source/build/browser
validation, source-term review, and the blocked candidate at
`../germany-ev-charging-analytics-release-candidate-20261105`.

- The candidate has 42 files, no Git history, no screenshots, no image or
  branding paths, no raw workbooks/private docs, and no generated `dist`.
- All 34 audited screenshots are excluded. The three unreferenced branding
  sizes are excluded after runtime/workflow review. The four directly used
  branding files are withheld because the owner’s AI-generation declaration
  does not by itself provide exact tool/account/terms/permission evidence.
- BNetzA, KBA/DL-DE, BBSR, and GeoJSON notices are preserved. Exact
  source-derived CSV/JSON/map approval remains open, and the current BBSR
  official page recheck returned HTTP 503.
- Source check/build, Pages-base build, HTTP/data smoke, four-route browser
  rendering, 390px overflow/table-scroll checks, navigation, attribution, and
  interaction checks passed. Chrome showed only the known ECharts 5.6.0
  non-passive listener advisories under the owner’s accepted boundary through
  2026-12-04.

No push, Pages dispatch, deployment, replacement asset, dependency upgrade,
KPI/data change, or history rewrite was performed. Do not publish until the
four direct branding files and source-derived release inventory are cleared.

## Batch 37 owner decision package — 2026-11-05

Result: `RELEASE_NO_GO`. The [Batch 37 owner decision package](../reports/batch37_publication_asset_decisions.md)
turns the Batch 36 inventory into release choices without changing the
application or assets.

- All 34 screenshots are safe to exclude without changing the approved
  dashboard. The three unreferenced icon sizes are exclusion candidates after
  a separate workflow/asset-guard review.
- `favicon.ico`, `icon-32.png`, `icon-64.png`, and `icon-180.png` are directly
  used or linked by the application and require exact permission/attribution
  or cleared replacements. The owner-supplied byte match is provenance, not
  redistribution permission.
- The current public `origin/main` image-like tree contains only the older
  `web/public/favicon.svg`, but the 19 outgoing commits contain the 41 current
  assets and deleted history-only hero/source-icon blobs. A deletion commit
  alone would not clear those reachable blobs.
- The recommended publication path is a sanitized snapshot/new repository or
  a separately approved backup-first isolated history cleanup. No history
  rewrite, deletion, replacement, push, dispatch, deployment, or application
  change was performed.
- The two unstaged Batch 35 source paths require separate validation and a
  separate application commit before release review.

## Batch 36 final asset-rights and publication-readiness audit — 2026-11-05

Result: `RELEASE_NO_GO`. The complete file-by-file audit is in the
[Batch 36 report](../reports/batch36_asset_rights_publication_audit.md).

- The inventory reconciles to 34 tracked visual-QA screenshots and seven
  active branding files. All 41 are currently `UNVERIFIED` for exact-file
  redistribution. The screenshots are absent from `web/dist` but present in
  outgoing local Git history; the branding set is copied into the local Pages
  artifact and guarded by the workflow.
- The owner-supplied branding archive proves byte identity only. No creator,
  source-project, account, or file-specific redistribution record was found.
  No image was deleted or replaced in this batch.
- Batch 35 owner-confirmed iPhone testing closes the real-device mobile QA
  gate as `MOBILE_QA_VERIFIED`; no additional device screenshots are claimed.
- `f925a892ed4e78859eeede727769240490aced70` was the pre-audit `HEAD` and
  remains an ancestor of the documentation commit. The only remaining
  uncommitted application paths are
  `web/src/pages/UrbanRuralView.tsx` and `web/src/styles.css`; they were not
  staged or committed by this audit.
- Vite `7.3.7` is clear in the current audit. Direct `echarts@5.6.0` retains
  one moderate finding under the owner-accepted boundary through `2026-12-04`;
  no dependency change was made.
- BNetzA, KBA, GeoJSON, and local BBSR source-term evidence remains documented,
  but exact derived-release scope and current BBSR page availability still
  require owner/legal review. Pages settings, CI, push, dispatch, deployment,
  and a live URL remain unverified.

## Current classification (Batch 33 final publication preflight — 2026-11-04)

`RELEASE_NO_GO`: the local candidate is technically reproducible, but it is
not authorized for public publication or a shared live URL. The four routes,
Pages-base artifact, source-term evidence, current-tree privacy scan, and
desktop hover pass are recorded in the [Batch 33 preflight report](../reports/batch33_final_publication_preflight.md).

The owner decisions recorded for this batch are: accept the documented five
historical local-path exposures without rewriting history; accept the direct
`echarts@5.6.0` moderate advisory only through `2026-12-04` because no
vulnerable Lines-series use is present; publish only assets with verified
redistribution rights and attribution; require real-device mobile QA and
desktop-hover QA; and authorize push/Pages publication only after every gate
passes. These decisions do not themselves approve any exact screenshot,
branding, coordinate, or derived-data file.

The remaining blockers are real-device mobile verification, rights evidence
for 34 retained screenshots, and rights evidence for the seven active brand
files. Pages settings, CI, push, workflow dispatch, and live-route checks were
not performed. The LAN production preview for owner mobile QA is
`http://192.168.178.67:4178/germany-ev-charging-analytics/`; the four routes
are `#national`, `#geographic`, `#urban-rural`, and `#fleet-charging`.

Fresh Node/npm installation, deterministic check, root and Pages-base builds,
artifact/route smoke, and the high-confidence current-tree/artifact privacy
scan passed. BNetzA, KBA, BBSR, and GeoJSON source-term evidence is recorded;
the BBSR web check was transiently inconsistent, but the direct page and
preserved workbook usage terms were re-verified. No app, data, dependency,
history, remote, or deployment change was made for this preflight.

## Batch 32 baseline evidence

Batch 32 established the prior owner-reviewable sign-off and its full evidence
remains in the [Batch 32 final gate report](../reports/batch32_final_release_gate.md).
Batch 33 supersedes its pending-decision classification with the owner
decisions above, while preserving the historical-path, licensing, QA, and
deployment boundaries.

## Batch 31 baseline evidence

Batch 31 established the prior owner-reviewable sign-off and its full evidence
remains in the [Batch 31 report](../reports/batch31_publication_signoff.md).
Batch 32 re-ran the scoped local checks and carries forward its explicit
distinction between historical Chrome/narrow-layout evidence and unavailable
real-device/independent hover evidence.

## Batch 30 baseline evidence

- `LOCAL_SUBPATH_BUILD_VERIFIED`: Batch 28 reproduced the root and
  `/germany-ev-charging-analytics/` builds in a disposable clean clone and
  returned HTTP 200 for all four hash URLs plus the local data, map, favicon and
  icon assets. This is local evidence, not a deployment claim.
- `PUBLIC_REPOSITORY_VERIFIED`: the public repository URL is
  `https://github.com/sonazariso/germany-ev-charging-analytics`; the accessible
  remote `main` was `1d63919` when checked. The local documentation audit was
  not pushed.
- `PAGES_NOT_DEPLOYED`: the candidate URL
  `https://sonazariso.github.io/germany-ev-charging-analytics/` returned HTTP
  404 on 2026-11-04. No exact sharing URL is verified.
- `GITHUB_DOCS_PARTIAL`: the local documentation kit and manual-only Pages
  workflow are present. The public `origin/main` at `1d63919` has not received
  the local Batch 28 guard correction or the later four-report documentation;
  owner/legal approvals, the remaining ECharts advisory decision, CI execution
  and deployment evidence remain open.
- `NPM_VALIDATION_PARTIAL`: Node.js `22.23.4` and npm `10.9.9` are available.
  Batch 29 updated Vite `7.1.7` to `7.3.7` and the required locked `esbuild`
  `0.25.12` to `0.28.2`. `npm ci`, `npm run check`, the root build and the
  Pages-base build passed. Full and production-only audits report only one
  moderate direct production `echarts@5.6.0` advisory; the patched `6.1.0`
  release is a major upgrade and remains an owner-approval decision. No
  forced remediation was used.
- `WEB_DASHBOARD_VERIFIED`: the exact 1440×900, 1920×1080, and 2560×1600
  captures, native 100% scroll captures, live Chrome routes, hash navigation,
  donut selection, geographic sorting, and state highlighting were verified
  locally on 2026-11-04. Batch 28 additionally smoke-tested all four hash
  routes and required assets from both local base paths. The Batch 25.1 visual
  report records the compact layout measurements, interaction checks and
  before/after screenshot links.
- `PUBLICATION_NOT_READY`: no deployed dashboard, live URL, or public release
  of the current local state is claimed.

Batch 27 is already committed locally as `b2eed1d`. Batch 27.1 is the current
local Report 04 status-only redesign: it supersedes the simulator and has its
own passing local check/build, data reconciliation and browser evidence. This
does not constitute a deployment or release claim. The Batch 28 clean-clone
validation below remains evidence for the committed Batch 27 baseline and
publication tooling; it is not evidence for the Batch 27.1 redesign.

Batch 25.1 finalized the active stack as Python/DuckDB → validated dashboard CSV
exports → deterministic JSON → React/TypeScript/Vite/ECharts → manual GitHub
Pages. The neutral export directory is `data/exports/dashboard/`; historical
Historical presentation design and diagnostic records remain archived evidence only. Batch 27.1
keeps the four local routes, including the status-only `#fleet-charging` view;
this is still local evidence and is not a deployment claim.

## Validated boundary

The current web layer is a static React/TypeScript/Vite/ECharts presentation
over the validated Batch 19/21 dashboard exports, the historical BBSR type
export and a local 16-state GeoJSON. It
does not connect to DuckDB or raw workbooks. The canonical 59-row KPI register
remains the source of readiness statuses; the web surface does not promote
unsupported measures.

The analytical facts retain these dates and scopes:

- BNetzA charging register: 2026-09-30;
- KBA snapshots: 2026-01-01, 2026-04-01, 2026-07-01;
- BBSR reference geographic stand: 2025-12-31;
- 33 national KBA history observations: 2018-07-01 through 2026-07-01;
- 401 BNetzA source components mapped to 400 KBA codes, with 24 provisional
  qualifications and no Trier allocation.

## Open gates after Batch 36

1. The real-device mobile gate is complete as `MOBILE_QA_VERIFIED` based on
   the owner-confirmed Batch 35 iPhone test. No additional device screenshots
   are claimed.
2. Produce rights/attribution evidence or remove from the release inventory all
   34 retained screenshots and seven active branding files. A prompt-level
   owner decision, byte match, or source-term notice is not evidence of
   permission for these exact visual files.
3. Approve the exact source-derived data/map/coordinate release inventory and
   required source notices, including the BBSR caveat recorded in Batch 36.
4. Review and commit the two remaining Batch 35 application paths separately;
   they were intentionally excluded from the Batch 36 documentation commit.
5. After gates 2–4, recheck the exact staged inventory, configure Pages, push
   the approved local commits, dispatch the manual workflow, and verify the
   live four-route URL. None of these publication actions was performed.
6. Keep the owner-approved ECharts `5.6.0` risk boundary unchanged through
   `2026-12-04`; do not upgrade or silently extend it in this preflight.

The tracked/staged-tree and generated-artifact scans found no credentials, raw
workbooks, DuckDB/WAL files, unapproved source binaries or real personal paths.
Expected ignored source workbooks and analysis databases remain local and
outside the publication artifact. The current brand binary is the supplied
exact-recolor icon size set documented in the attribution notice; the
photographic hero was removed in Batch 25.1. The reachable Git history still
contains personal absolute paths in five commits from earlier operational
reports. Per the Batch 33 owner decision, that documented exposure is accepted
for this publication review; no history rewrite was performed or authorized.

An existing `origin` remote is configured. Batch 26 performed read-only remote
and HTTP checks but did not add, change, fetch, push, upload, or publish through
it.

## Batch 25.1 publication-prep evidence

- The exact recolored icon size set and favicon are tracked under
  `web/public/branding/` and are used only by the header mark and browser
  identity. No hero/banner asset is in the active artifact.
- `web/vite.config.ts`, `web/src/data/loadData.ts` and `web/index.html` use the
  Vite base URL for project-site assets and JSON requests.
- The installed workflow is manual-only (`workflow_dispatch`); it is intended
  to run the lockfile install, data/type check, Pages-base-path build and
  generated-file guard before uploading the artifact. Batch 28 removed the
  obsolete hero assertion locally. It was not dispatched or pushed.
- The real local test URL was
  `http://127.0.0.1:4174/germany-ev-charging-analytics/`. National and
  geographic and urban/rural hash routes loaded in the historical Batch 25.1
  rehearsal; Batch 27 added the fleet route, and Batch 28 smoke-tested all four
  routes and required assets from both local base paths. Map/state selection,
  table sorting, and urban/rural category selection/clear were exercised in the
  historical browser evidence.

## Historical path exposure

The current working tree scan is clean after replacing the one current report
reference with a repository-neutral description. The five historical
path-change commits identified by the Batch 24 audit remain reachable:

| Commit | Exposure class | Assessment |
|---|---|---|
| `37176d4` | Historical diagnostics | Local user-library, tool and configuration locations in operational documentation. |
| `70f071f` | GUI capability check | Local process, extension and tool locations in the capability report and status notes. |
| `6a66c10` | Web visual refinement | Local project/capture locations in Batch 24 visual-refinement documentation. |
| `d2f0371` | Publication documentation | Sanitization changes are visible in history; parent blobs retain the earlier path strings. |
| `121554c` | Batch 24.1 report | A private-reference location was recorded in the report; the current worktree copy is now redacted, but the old commit remains unchanged. |

The scan found no credentials, tokens, raw workbooks, DuckDB/WAL files or
private directories in the audited material. Because the repository is public,
`.gitignore` cannot remove the historical strings. The owner accepted the
exposure for this release review without a history rewrite; any future cleanup
remains a separate backup-first project and must not be inferred from this
documentation commit.

## Batch 30 ECharts exposure and compatibility evidence

Batch 30 isolated ECharts 6.1.0 without changing main. The trial passed both
audits, check, root and Pages-base builds, four-route browser QA, representative
interactions and visual comparison. The current source has no Lines-series
preconditions for GHSA-fgmj-fm8m-jvvx / CVE-2026-45249, but the main
echarts@5.6.0 audit finding remains until an owner-approved dependency decision
is applied. The browser environment provided a 150% zoom responsive-layout
proxy, not a true mobile device viewport, so the result is BATCH30_PARTIAL.

The exact exposure analysis, source-file line evidence, clean trial results,
visual comparison, and proposed A/B decision are in
[reports/batch30_echarts_compatibility.md](../reports/batch30_echarts_compatibility.md).
The current main tree remains on ECharts 5.6.0; no publication readiness is
claimed. Remaining gates include owner approval, true mobile-width QA,
licensing, history/privacy review, Pages settings, CI and deployment evidence.

## Dependency audit status (Batch 29)

The lockfile pins `echarts@5.6.0` and `vite@7.3.7`. Batch 29 ran a clean
`npm ci`, full audit, production-only audit, check, root build and Pages-base
build. The Vite development advisories affecting 7.1.7 are resolved by the
non-major `7.3.7` update. The remaining direct production advisory is
[GHSA-fgmj-fm8m-jvvx / CVE-2026-45249](https://github.com/advisories/GHSA-fgmj-fm8m-jvvx)
for ECharts `<6.1.0`; its fix is `6.1.0`, a major release with compatibility
and visual-QA implications. The owner must approve that reviewed upgrade or an
explicit risk decision before calling the release public-ready.

The complete Batch 28 history, license, workflow and environment evidence is
in [`reports/batch28_publication_readiness.md`](../reports/batch28_publication_readiness.md).

See the [release checklist](release-checklist.md), [attribution notice](attribution.md),
[license decision](license-choice.md), and [GitHub Pages boundary](github-pages.md).
The exact dependency inventory is in [docs/dependency-inventory.md](dependency-inventory.md),
and the Batch 29 evidence is in
[`reports/batch29_dependency_security_validation.md`](../reports/batch29_dependency_security_validation.md).
