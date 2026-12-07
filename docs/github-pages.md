# GitHub Pages deployment boundary

## Batch 46 updated sanitized candidate — 2026-11-09

The independent candidate at
`../germany-ev-charging-analytics-release-candidate-20261105` is locally ready
at commit `9981819f07771440f51c67d3ab5d6b1c9423c03f`. It contains the six
approved reports and unnumbered `#quality`, uses
`VITE_BASE_PATH=/germany-ev-charging-dashboard/`, and keeps the manual-only
workflow and allow-listed artifact boundary.

The public repository and Pages site remain the earlier verified four-route
baseline at commit `a04ce063b305e60d4b304efb02dc7fdaa7c84eb9`. Batch 46 did not
push, upload, dispatch, deploy, modify the original remote, or rewrite history.
After a separate owner-approved push, rerun `npm ci`, `npm run check`, the
Pages-base build, artifact guard, all seven hash routes, responsive/browser
QA, and Console review. Reports 06 and 08 must remain absent.

## Batch 42 documentation-only follow-up — 2026-11-05

The current release remains `RELEASE_PUBLIC_VERIFIED`. Batch 42 reconciled the
public README, attribution, and snapshot-status language with the verified
sanitized release; it did not change the dashboard, data, dependencies,
workflow logic, or deployment artifact.

- Repository: <https://github.com/sonazariso/germany-ev-charging-dashboard>
- Verified release commit: `a04ce063b305e60d4b304efb02dc7fdaa7c84eb9`
- Canonical dashboard: <https://sonazariso.github.io/germany-ev-charging-dashboard/>
- Successful workflow: <https://github.com/sonazariso/germany-ev-charging-dashboard/actions/runs/42016860923>

The public repository contains sanitized React/TypeScript source and derived
dashboard extracts, not the complete private upstream analytics pipeline. The
four branding hashes, 34 screenshot exclusion, and three unused icon
exclusions remain unchanged. The local documentation follow-up requires an
explicit push before these wording changes appear on the public remote.

After an explicit push, rerun the manual Pages workflow and verify the
canonical URL plus `#national`, `#geographic`, `#urban-rural`, and
`#fleet-charging`, then recheck the generated data/map/attribution files and
the four approved branding files.

## Batch 41 verified public release — 2026-11-05

The first public release is verified as `RELEASE_PUBLIC_VERIFIED`.

- Repository: <https://github.com/sonazariso/germany-ev-charging-dashboard>
- Release commit: `a04ce063b305e60d4b304efb02dc7fdaa7c84eb9`
- Successful workflow:
  <https://github.com/sonazariso/germany-ev-charging-dashboard/actions/runs/42016860923>
- Canonical dashboard: <https://sonazariso.github.io/germany-ev-charging-dashboard/>
- Routes: `#national`, `#geographic`, `#urban-rural`, and `#fleet-charging`

The release repository is the sanitized 46-file, zero-parent initial commit.
All 34 screenshots and the three unnecessary icon sizes are excluded. The
owner confirmed that all four public routes opened on Mac and iPhone. That is
owner-confirmed live availability, not an independently performed device or
live functional-interaction test; previous local mobile QA remains separate.

The specified Actions run completed successfully and deployed the Pages
artifact. The workflow remains manual-only. Its Node.js 20 deprecation/forced
Node.js 24 warning and Ubuntu runner migration notice are maintenance items
for the next workflow review. No dependency or application change was made
to record this release.

## Batch 40 proposed clean repository boundary — 2026-11-05

The proposed future public repository is
`https://github.com/sonazariso/germany-ev-charging-dashboard`, with the
expected Pages URL
`https://sonazariso.github.io/germany-ev-charging-dashboard/`. Neither URL is
claimed as active: the repository has not been created and no Pages workflow
has been dispatched.

The independent candidate at
`../germany-ev-charging-analytics-release-candidate-20261105` is on a new
`main` root commit (`a04ce063b305e60d4b304efb02dc7fdaa7c84eb9`) with no remote
and no original history. Its workflow builds with
`VITE_BASE_PATH=/germany-ev-charging-dashboard/`, validates the exact four
runtime branding files, and rejects any artifact outside the intended static
site allow-list before `web/dist` is uploaded.

The owner-controlled publication sequence is: create the empty repository,
add its remote to the candidate only after approval, push `main` once, set
Pages source to GitHub Actions, dispatch the manual workflow, and verify the
live four hash routes and assets. No push, upload, dispatch, deployment, or
live URL verification occurred in Batch 40. The original repository’s
existing Pages boundary below remains historical and must not be used as the
candidate’s publication history.

The public repository is
`https://github.com/sonazariso/germany-ev-charging-analytics`. It contains a
manual-only workflow at `.github/workflows/deploy-pages.yml`, but that workflow
is a publication mechanism, not proof that a public site exists. On
2026-11-04 the candidate project URL
`https://sonazariso.github.io/germany-ev-charging-analytics/` returned HTTP 404.
No deployed dashboard or sharing URL is verified.

## Batch 39 candidate boundary — 2026-11-05

The history-free candidate at
`../germany-ev-charging-analytics-release-candidate-20261105` contains 46
files. It includes only the four direct branding files required by the current
runtime; all screenshots and the three unreferenced icon sizes are excluded.
The candidate workflow guards exactly those four files, and the guard passes
after restoration. The candidate has no `.git` history, and the original local
history is not an approved publication baseline.

The source/data build, exact inventory, attribution/change notices, and
responsive four-route evidence are complete for owner review. Public release
remains `RELEASE_NO_GO` until a separate sanitized public repository is
selected/created with authorization, Pages settings are verified, the manual
workflow is dispatched, and all four live routes and assets are checked. No
remote, push, upload, dispatch, deployment, or history rewrite occurred.

## Batch 38 sanitized candidate boundary — 2026-11-05

The [Batch 38 report](../reports/batch38_sanitized_public_release.md) records
the blocked candidate at
`../germany-ev-charging-analytics-release-candidate-20261105`. It is
history-free, contains no screenshots or branding assets, and has a candidate
workflow that guards only the four directly used branding files. The source
and data build passes, but the artifact guard is expected to fail until those
four files are rights-cleared and added. The original repository workflow
still guards all seven current branding files and was not changed in the
application commit.

No push, Pages setting, workflow dispatch, upload, deployment, or live URL
verification was performed. The current recommendation is to publish only a
cleared sanitized snapshot/new repository, not the existing outgoing history.

## Batch 37 publication boundary — 2026-11-05

Public publication remains `RELEASE_NO_GO`. The [Batch 37 decision package](../reports/batch37_publication_asset_decisions.md)
shows that the current public `origin/main` tree contains only the older
`web/public/favicon.svg`, while the existing 19 outgoing commits would expose
34 screenshots, seven current branding files, and the deleted history-only
hero/source-icon blobs. Pages cannot make that history safe; a sanitized
snapshot/new repository or a separately approved backup-first isolated history
cleanup is required before any push or dispatch.

For the approved dashboard presentation, exclude all screenshots and the three
unreferenced icon sizes by default. The four directly used branding files must
have exact permission/attribution or cleared replacements before the Pages
artifact is approved. The two Batch 35 source files must be validated and
committed separately. No workflow, Pages setting, push, dispatch, upload, or
deployment was performed.

## Batch 36 publication boundary — 2026-11-05

The local workflow and artifact contract were rechecked without changing the
workflow. The seven files under `web/public/branding/` are copied into the
13-file Pages artifact and remain rights-unverified; the 34 historical
screenshots are tracked repository evidence but are not in `web/dist`. The
owner-confirmed Batch 35 iPhone QA gate is complete, but exact asset/source
approvals, the two uncommitted Batch 35 application paths, Pages settings, CI,
push, dispatch, deployment, and live-route verification remain open. The
[Batch 36 audit](../reports/batch36_asset_rights_publication_audit.md) is the
current file-level inventory. No publication action was performed.

## Batch 32 public/local boundary — 2026-11-04

The public `origin/main` is still `1d63919bcf0abba381449a126d7c7974d4e9c8c1`;
its tracked tree has no `.github/workflows/deploy-pages.yml` and contains the
older two-route application. The manual-only workflow, four-report application,
and publication documentation described below exist on local `main`, which is
14 commits ahead after the local Batch 32 documentation commit. The workflow
is therefore a local publication candidate, not a public CI contract.
No push, dispatch, upload, deployment, or Pages settings change has occurred.

## Workflow behavior

- Local-candidate trigger: `workflow_dispatch` only; there is no `push` or
  `pull_request` trigger. The public remote does not contain this workflow yet.
- Build: `npm ci`, `npm run check`, and the real `npm run build` under `web/`
  using `web/package-lock.json` and Node.js 22.
- Base path: `VITE_BASE_PATH=/germany-ev-charging-analytics/` is supplied for
  this repository. Vite rewrites the favicon, bundled assets and runtime data
  paths for that project-site path.
- Artifact verification: the workflow checks that the HTML and both data files
  exist, checks the current favicon/icon set, and rejects incompatible
  root-relative asset references. Batch 28 removed the obsolete
  `dist/assets/ev-charging-hero.png` assertion locally because Batch 25.1
  removed that asset. The workflow has not been pushed or dispatched.
- Navigation: the app uses `#national`, `#geographic`, `#urban-rural` and
  `#fleet-charging`, so it does not need server-side history fallback.
- Artifact: `web/dist/` is uploaded to the Pages artifact service and deployed
  only by the explicit manual workflow.

The exact recolored icon sizes and favicon are served from
`web/public/branding/`. Batch 25.1 removed the photographic hero/banner from
the active artifact, so only the header mark and favicon are loaded as brand
assets. Their URLs are derived from Vite's base URL; the analytical pages do
not depend on decorative imagery.

Batch 28 reproduced both the root and project-subpath builds in a clean clone.
Local preview smoke checks returned HTTP 200 for the four hash routes,
`dashboard.json`, the 16-state GeoJSON, favicon, and icon assets. This confirms
the local artifact contract only; the workflow has not been pushed or
dispatched and GitHub Pages remains unverified.

## Owner steps before dispatch

1. Review and approve the local workflow-only guard correction; do not treat a
   local build as a Pages deployment.
2. Complete [`docs/release-checklist.md`](release-checklist.md), including the
   privacy/history and source-license review.
3. Confirm the repository slug and Pages source/environment configuration.
4. Confirm that the tracked derived extracts, map geometry, screenshots (if
   any), and attribution are approved for publication.
5. Dispatch the workflow manually only after the owner has approved the
   checklist, history remediation and attribution/licensing decisions.
6. Inspect `/#national`, `/#geographic`, `/#urban-rural`, and
   `/#fleet-charging` at the resulting project URL and record the exact
   verified URLs in the release handoff.

No deployment is run by local validation, `npm run build`, or a normal Git
push. Until the workflow succeeds and all four routes are checked, the
candidate URLs are not sharing URLs and must not be presented as live.
