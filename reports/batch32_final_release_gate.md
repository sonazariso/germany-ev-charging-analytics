# Batch 32 — Final Public-Release Gate

Date: 2026-11-04
Result: `BATCH32_READY_FOR_OWNER_SIGNOFF`
Publication decision: **NO-GO until the explicit owner/external gates below are resolved**

## Executive result

Batch 32 prepared a definitive local release candidate for the four existing
web reports. The current code, default production build, GitHub Pages
project-subpath build, generated artifact, route shells, required data/map/
branding assets, workflow policy, source-term evidence, dependency exposure,
and historical-path classification were rechecked. The local candidate is
ready for the owner decision form in this report; it is not approved for a
shared public link.

No application source, React/TypeScript/JavaScript, CSS, chart, KPI, raw
dataset, derived data, image, dependency, or site-design file was changed in
Batch 32. The only current-report privacy correction removed a disposable
machine-local path from the Batch 30 report. No remote was added or changed;
no push, workflow dispatch, upload, deployment, history rewrite, force-push,
or owner signoff was performed.

The public repository remains at remote `main` commit
`1d63919bcf0abba381449a126d7c7974d4e9c8c1`. The validation baseline was local
`f06c6f8c33586ed70e51cc7d70c90b3c0985316f`, 13 commits ahead; this report and
the related local documentation were then committed locally, leaving local
`main` 14 commits ahead with no remote change. The candidate Pages URL returned
HTTP 404 during this check, so no official live URL is claimed.

## Actual four reports and local route links

These route names and hash fragments are read from `web/src/App.tsx`, not
inferred from historical presentation material. A hash fragment is not evidence
that a public site is deployed.

| Report | Local route fragment | Local Pages-base smoke URL | Current contract |
|---|---|---|---|
| Report 01 — National Summary | `/#national` | `http://127.0.0.1:4174/germany-ev-charging-analytics/#national` | National BNetzA charging snapshot, power/status views, and 33-observation KBA stock history. |
| Report 02 — Geographic View | `/#geographic` | `http://127.0.0.1:4174/germany-ev-charging-analytics/#geographic` | Sixteen-state charging/vehicle comparison with local state GeoJSON and linked selection. |
| Report 03 — Urban vs. Rural Charging Infrastructure | `/#urban-rural` | `http://127.0.0.1:4174/germany-ev-charging-analytics/#urban-rural` | Four historical BBSR settlement-structural types paired with BNetzA charging-only metrics. |
| Report 04 — EV Fleet & Charging Regional Distribution | `/#fleet-charging` | `http://127.0.0.1:4174/germany-ev-charging-analytics/#fleet-charging` | Sixteen-state BEV/charging shares, descriptive percentage-point difference, and `CONTEXT_ONLY` BEVs-per-point toggle. |

Evidence: `web/src/App.tsx:10-18,61-87`,
[`docs/web-user-guide.md`](../docs/web-user-guide.md), and the local HTTP
smoke results recorded below. The local URLs above are no longer expected to
remain available after the temporary preview server was stopped.

## Final gate matrix

Every status below is one of the required gate classifications. `PASS` means
the scoped local check passed; it does not silently convert an owner or
external gate into approval.

| Gate | Status | Evidence path / result | Exact next action |
|---|---|---|---|
| Four route declarations, names, hash navigation, and local route shells | `PASS` | `web/src/App.tsx`; four project-subpath shell requests returned HTTP 200; `docs/web-user-guide.md` matches the code. | Owner reviews the four-report contract before any release approval. |
| Production data and map assets | `PASS` | `web/public/data/dashboard.json`, `web/public/data/germany-states.geo.json`, `web/public/data/geo-attribution.md`, `web/public/branding/`; all required artifact requests returned HTTP 200; dashboard SHA-256 is `b89c39c1653ea3dbd942bb5ce2e2a88a4071756b2a1fd004d2a48ba78124496e`. | Include only the owner-approved asset inventory in any public release. |
| Real mobile responsive QA | `NOT-VERIFIED` | No real iPhone/Android screenshots or owner device record. The historical 150% browser-zoom responsive proxy is explicitly not a real device viewport; see `reports/batch30_echarts_compatibility.md` and `reports/batch31_publication_signoff.md`. | Owner supplies portrait/landscape evidence for all four routes, or explicitly accepts the limited initial-release risk. |
| Independent desktop hover/click QA | `NOT-VERIFIED` | No independent pointer-hover screenshots were available; source formatters and local chart rendering are not equivalent to pointer evidence. | Owner supplies 100% desktop hover/click evidence for each chart group, or explicitly accepts the missing check. |
| Node/npm, lockfile install, deterministic check, default production build, and Pages-base build | `PASS` | Node `v22.23.4`; npm `10.9.9`; `npm ci`; `npm run check`; `npm run build`; `VITE_BASE_PATH=/germany-ev-charging-analytics/ npm run build` all completed successfully from `web/`. | Re-run the same commands in the approved CI workflow after push. |
| Production dependency audit | `OWNER-APPROVAL-REQUIRED` | `npm audit --json` exited 1 with exactly one moderate direct `echarts@5.6.0` finding, GHSA-fgmj-fm8m-jvvx / CVE-2026-45249; zero low/high/critical findings. | Owner chooses the time-limited risk decision or separately authorizes ECharts 6.1.0 work. |
| ECharts advisory exposure and mitigation | `OWNER-APPROVAL-REQUIRED` | `reports/batch30_echarts_compatibility.md`; current scan found no `LinesChart`, no `type: 'lines'`, no `innerHTML`/`dangerouslySetInnerHTML`, and only two numeric `type: 'line'` series with explicit formatters. | Keep `5.6.0` unchanged until an owner decision. If accepting risk, record acceptance only through `2026-12-04`; otherwise authorize a separate v6.1.0 dependency-only change plus fresh QA. |
| Source, derived-data, coordinate, map, screenshot, hero, and brand rights | `OWNER-APPROVAL-REQUIRED` | `docs/attribution.md`, `docs/license-choice.md`, `config/sources.json`, `web/public/data/geo-attribution.md`; BNetzA/KBA/GeoJSON source terms are documented. BBSR availability was inconsistent (web source check HTTP 503; direct Node link probe HTTP 200), so its exact source note and release packaging remain pending. Active CSV/JSON has no coordinate fields; coordinates exist in the copied GeoJSON. The former hero is absent from the active artifact; recolored icons remain owner-supplied assets. | Owner/legal reviewer approves or rejects each release asset and required notice; remove/replace any rejected asset before deployment. |
| Historical machine-local path treatment | `OWNER-APPROVAL-REQUIRED` | Five reachable commits are classified in `docs/publication-readiness.md`: `37176d4`, `70f071f`, `6a66c10`, `d2f0371`, `121554c`. The bounded scan covered 40 revisions, found zero high-confidence secret-format matches and zero sensitive filenames; current Batch 30 path was redacted. | Owner chooses acceptance with persistence in clones, or a separate backup-first history-cleanup project. No rewrite was run. |
| Public repository versus local commits | `PASS` | Read-only `git ls-remote origin refs/heads/main` returned `1d63919bcf0…`; the validation baseline was `f06c6f8c33…` at 13 commits ahead, then the local Batch 32 documentation commit made the current branch 14 commits ahead. Public `main` has the older two-route App and no `deploy-pages.yml`; the four-route app/workflow are local only. | Recheck the current outgoing commits and exact file list in GitHub Desktop immediately before any approved push. |
| Workflow name, trigger, permissions, base path, and artifact guard | `PASS` locally / `BLOCKED` for public CI | `.github/workflows/deploy-pages.yml` is named `Publish EV dashboard to GitHub Pages`, has only `workflow_dispatch`, grants `contents: read`, `pages: write`, `id-token: write`, builds `/germany-ev-charging-analytics/`, checks `web/dist`, and uploads it. The workflow correction is not on public `main`. | Owner approves the exact local workflow correction, pushes the reviewed commits, then inspects CI. |
| GitHub Pages settings and deployed four-route site | `BLOCKED` | Public repository HTTP 200; candidate `https://sonazariso.github.io/germany-ev-charging-analytics/` HTTP 404; Pages settings, environment, CI conclusion, artifact deployment, and live route checks are unverified. | Owner configures Pages source as GitHub Actions, pushes, manually dispatches the named workflow, and verifies the resulting official URL and all four routes. |

## Build, audit, and asset evidence

The current web project has no root `package.json`; the documented “root
build” is the default `npm run build` from `web/`. The Pages-base build produced
`web/dist/index.html`, hashed JS/CSS, `data/dashboard.json`,
`data/germany-states.geo.json`, `data/geo-attribution.md`, the favicon, and
icons `32/64/180/192/512/1024`. Both builds emitted only the existing
non-blocking large-JavaScript-chunk warning.

The local Pages-base preview smoke requested these paths and received HTTP 200:

- `index.html#national`
- `index.html#geographic`
- `index.html#urban-rural`
- `index.html#fleet-charging`
- `data/dashboard.json`
- `data/germany-states.geo.json`
- `data/geo-attribution.md`
- `branding/favicon.ico`
- `branding/icon-32.png`, `icon-64.png`, `icon-180.png`, `icon-192.png`,
  `icon-512.png`, `icon-1024.png`

The generated HTML contained no root-relative `/assets/` or `/favicon` URLs.
This is a local production-artifact check, not mobile browser QA, desktop
hover QA, GitHub CI evidence, or deployment evidence.

Markdown validation over the changed/release documents found zero relative-link
failures and zero unexpected external-link failures. The BBSR link was
reachable by the direct Node probe but returned HTTP 503 through the web source
check; that inconsistent external evidence is intentionally recorded as
pending rather than treated as approval.

## ECharts exposure and temporary-risk boundary

The advisory is a moderate XSS finding in the pre-6.1.0 Lines-series tooltip
path when a Lines series, a point `name`, and no user formatter are combined.
The current main tree is `echarts@5.6.0`. The current source registers no
LinesChart and contains no `type: 'lines'`; the two `type: 'line'` occurrences
are numeric National-history series, and the `axisPointer` line type is not a
series. Tooltips are explicitly formatted and confined; chart labels/data are
local validated values; no unsafe HTML sink was found.

These are mitigations and an exposure assessment, not a green audit. The
isolated Batch 30 `echarts@6.1.0` worktree passed clean audits, checks, builds,
four-route rendering, representative interactions, and visual comparison, but
it did not authorize changing main. Do not upgrade main without the owner’s
separate decision. Do not describe the proposed risk acceptance through
`2026-12-04` as approved, and do not extend that date silently.

## Source-rights and active-asset inventory

| Material | Current evidence | Modification / active-publication boundary | Status |
|---|---|---|---|
| BNetzA register and charging outputs | Official Ladesäulenkarte notice; `config/sources.json`; `docs/attribution.md` | Raw workbook is ignored. Tracked CSV/JSON and chart values are transformed/aggregated and need the owner-approved release inventory and source note. | `OWNER-APPROVAL-REQUIRED` |
| KBA FZ 27 and vehicle outputs | GovData FZ 27 record and DL-DE/by-2.0 text; three dated snapshots in `config/sources.json` | Tracked exports/dashboard JSON are changed or aggregated; preserve provider, license/link, dataset URI, and change notice where supplied. | `OWNER-APPROVAL-REQUIRED` |
| BBSR reference and Urban/Rural outputs | Local manifest and preserved workbook usage record; web source check returned HTTP 503 while the direct Node link probe returned HTTP 200 | Tracked BBSR CSV and presentation data are changed/derived; availability/source-note evidence is inconsistent, so no final approval is asserted. | `NOT-VERIFIED` |
| State-map GeoJSON and coordinates | `web/public/data/geo-attribution.md`; copied low-resolution WGS84 geometry; source README/license | Geometry is visual-only and carries coordinates. Retain GIS-DATA/DIVA-GIS credits and source URLs; owner must approve redistribution of this exact copy and any map screenshots. | `OWNER-APPROVAL-REQUIRED` |
| Location coordinates in dashboard data | Focused scan of active CSV/JSON/TS found no coordinate fields; only GeoJSON contains coordinates | No point-location CSV/JSON is in the active web artifact. This does not approve raw source-coordinate redistribution outside the artifact. | `PASS` for absence / owner review for any future inclusion |
| Screenshots and visual-QA captures | Historical Batch 24/25 evidence folders and local records | They can reproduce source-derived values, geometry, and branding; they are not needed by the Pages artifact and must not be shared without separate approval. | `OWNER-APPROVAL-REQUIRED` |
| Former hero/banner | Git history shows the hero was removed in Batch 25.1; no active hero file/request exists | No hero asset is in the current Pages artifact. Any retained historical/generated/photographic hero is outside the active release and requires its own review. | `PASS` for active absence |
| Recolored branding icons | `web/public/branding/` six PNG sizes plus favicon | Owner-supplied exact recolor; no independent Adobe/account redistribution terms were verified. | `OWNER-APPROVAL-REQUIRED` |
| Project code/docs | Root `LICENSE` | MIT applies to project code/documentation only, not automatically to data, geometry, screenshots, or branding. | `PASS` as a distinct license boundary |

## Historical path decision record

The five reachable exposure classes are:

| Commit | Classification | Consequence |
|---|---|---|
| `37176d4` | Personal/machine-local presentation/MCP paths | The strings remain in reachable public history and in any clone containing that history. |
| `70f071f` | Personal/machine-local GUI capability paths | Same persistence; no credential-format hit was found. |
| `6a66c10` | Personal/machine-local visual-QA paths | Same persistence; current working-tree redaction cannot change old blobs. |
| `d2f0371` | Sanitization history point | The parent remains reachable with earlier path strings. |
| `121554c` | Personal/private-reference path | The current copy is redacted, but the old commit remains unchanged. |

The recommended clean-history option is a separate, backup-first project: make
and hash a mirror backup plus `git bundle --all`, review replacements, rewrite
only in an isolated clone, verify every reachable ref/source boundary/link/
build, and coordinate any force-push. Never perform that rewrite as part of
this release gate. If the owner accepts the exposure instead, the paths remain
discoverable in existing clones, forks, caches, and any future clone of the
public history.

## Exact owner decision form — no decisions filled in

The owner must explicitly answer every item. Blank boxes are intentional.

1. **Historical paths:**
   - [ ] Accept the benign/non-secret historical personal-directory exposure,
     understanding that reachable commits persist in clones/forks and that
     acceptance does not remove the private-reference path.
   - [ ] Request a separate backup-first history cleanup project, with no
     rewrite or force-push until the backup, replacement map, all-ref review,
     and build/link checks are approved.

2. **Release assets and source notices:** approve or reject each item after
   verifying rights. Any rejected item must be removed or replaced before
   deployment.
   - [ ] BNetzA-derived CSV/JSON, chart values, and required CC BY 4.0 notice.
   - [ ] KBA-derived CSV/JSON, chart values, and DL-DE/by-2.0 source note.
   - [ ] BBSR-derived CSV/JSON and Urban/Rural presentation output after the
     official-page/license recheck.
   - [ ] Copied state-map GeoJSON, its coordinates, credits, and any map
     screenshot.
   - [ ] Recolored branding icons and favicon under the owner/account terms.
   - [ ] Any retained screenshot or historical/generated/photographic hero
     asset; the hero is absent from the active Pages artifact.

3. **ECharts:** choose one, without silently extending the date:
   - [ ] Temporarily accept the single moderate `echarts@5.6.0` finding through
     `2026-12-04` under the documented mitigations and no user-authored chart
     names/Lines series.
   - [ ] Request a separate `echarts@6.1.0` dependency-only change followed by
     real-mobile, desktop-hover, four-route, audit, and visual validation.

4. **Workflow, push, and deployment:**
   - [ ] Approve the exact local workflow correction already present:
     remove only the stale generated-file assertion for the removed hero;
     retain the manual-only trigger, locked install, check, Pages-base build,
     current asset guard, artifact upload, and Pages deploy steps.
   - [ ] Approve pushing the reviewed local commits to `origin/main`.
   - [ ] Approve Settings → Pages source `GitHub Actions` and manual dispatch
     of `Publish EV dashboard to GitHub Pages`.

5. **QA evidence:**
   - [ ] Supply or independently confirm real-mobile portrait/landscape QA and
     independent desktop hover/click QA for all four reports, with screenshots
     and browser/device records.
   - [ ] Explicitly accept the limited initial-release risk from missing those
     checks, with the missing evidence kept prominent in the release record.

## Exact one-time publication steps — do not perform in this batch

Run these steps only after all owner decisions above are explicitly recorded
and every rejected asset has been removed or replaced.

1. **GitHub Desktop — Push origin.** Open the correct local repository in
   GitHub Desktop, select local branch `main`, review the outgoing commit list
   against `origin/main`, review the exact changed-file list and staged tree,
   confirm no raw source, private reference, secret, screenshot, or rejected
   asset is included, then choose **Push origin**. Pushing does not itself
   deploy Pages.
2. **Pages settings.** In GitHub repository **Settings → Pages → Build and
   deployment**, set **Source: GitHub Actions** and verify the intended Pages
   environment/repository slug. Do not treat the current HTTP 404 candidate
   URL as a live link.
3. **Manual workflow.** Open **Actions → Publish EV dashboard to GitHub Pages
   → Run workflow**, select the reviewed `main` branch, and dispatch only once.
   The workflow is manual-only; do not enable a push or pull-request trigger.
4. **Verify the deployment.** Require a green workflow conclusion, inspect the
   uploaded artifact, and obtain the official deployed URL from the workflow’s
   Pages deployment output. Check HTTP 200 for the project subpath,
   `dashboard.json`, GeoJSON, attribution, favicon, all six icon sizes, and
   all four hash routes in a desktop browser and a real mobile browser.
5. **Share only verified links.** Once the official base URL is verified, the
   deep links are that base URL plus `#national`, `#geographic`,
   `#urban-rural`, and `#fleet-charging`. The currently expected base
   `https://sonazariso.github.io/germany-ev-charging-analytics/` is **not** a
   live link at this time because it returned HTTP 404.

If an unapproved asset or data appears after deployment: stop sharing the
URL, stop/disable the workflow from **Actions → Workflows → Publish EV
dashboard to GitHub Pages**, change the Pages source/disable Pages in **Settings
→ Pages** according to the current GitHub UI, and remove or replace the item in
an owner-reviewed commit before any re-dispatch. Treat already-published
history separately: do not run an emergency history rewrite or force-push
without the backup-first procedure and explicit approval.

## Worktree and local handoff

Validation left application, dependency, source-data, generated dashboard,
and asset files unchanged. Batch 32 documentation changes are limited to the
final gate report, the current publication/attribution/license/limitations/
checklist/Pages/status/changelog records, and the redaction of the disposable
path in the Batch 30 report. The current four-report user guide already
matched `web/src/App.tsx` and required no edit. The private Persian KPI
reference was updated outside Git and remains outside the repository. The
final local commit hash, if created after the successful validation and exact
staged-file review, must be recorded in the handoff; no remote action is
authorized by this report.

## Final classification

`BATCH32_READY_FOR_OWNER_SIGNOFF` means the local evidence and decision form
are prepared. It does **not** mean the website is ready for a shared public
link. The public-release state remains **NO-GO** until the owner resolves
history/privacy, exact source/asset rights, ECharts, real-device/desktop QA,
workflow approval, Pages settings, CI, and live four-route verification.
