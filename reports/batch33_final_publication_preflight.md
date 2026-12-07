# Batch 33 — Final Publication Preflight (No New Batch)

Date: 2026-11-04
Result: `RELEASE_NO_GO`
Scope: final local publication preflight, evidence refresh, documentation, and
owner-operated QA handoff. No dashboard redesign, application/data/dependency
change, history rewrite, push, upload, workflow dispatch, or deployment was
performed.

## Executive result

The owner decisions supplied in the Batch 33 instruction are recorded locally:

- accept the documented historical personal-directory path exposure without a
  history rewrite;
- accept the single moderate `echarts@5.6.0` advisory only through
  `2026-12-04`, under the confirmed absence of vulnerable Lines-series usage;
- publish only assets whose redistribution rights and required attribution are
  verified;
- require real-device mobile and desktop-hover QA before release; and
- authorize GitHub Desktop push and manual GitHub Pages deployment only after
  every release gate passes.

The fresh local production checks pass. The exact four route contract is still
the four hash routes in `web/src/App.tsx`. A desktop Chrome session verified
fresh pointer tooltips on representative chart groups on all four routes. The
production artifact is a 13-file Pages artifact with no raw workbook, source
database, screenshot, hero, or high-confidence secret/path match.

The release remains `RELEASE_NO_GO` for two concrete unresolved publication
gates:

1. real-device portrait/landscape mobile QA has not been performed; and
2. the 34 tracked visual-QA screenshots and seven active branding files do not
   have a verified redistribution record sufficient for the owner’s
   asset-only publication rule.

The source-term evidence itself was refreshed. Direct Node fetches returned
HTTP 200 for the BNetzA usage notice, KBA GovData record, DL-DE/by-2.0 text,
BBSR reference page and BBSR workbook. The BBSR workbook’s `Nutzungshinweise`
sheet independently states the DL-DE/by-2.0 license and recommended BBSR
credit. One separate web retrieval of the BBSR page returned HTTP 503 during
the same review; that transient inconsistency is retained as a caveat rather
than hidden.

## Four verified report routes

The route names and hash handling are read from `web/src/App.tsx:10-18,48-50`
and the rendered local pages, not inferred from historical presentation material.

| Report | Code route | Local loopback URL | LAN QA URL |
|---|---|---|---|
| Report 01 — National Summary | `#national` | `http://127.0.0.1:4178/germany-ev-charging-analytics/#national` | `http://192.168.178.67:4178/germany-ev-charging-analytics/#national` |
| Report 02 — Geographic View | `#geographic` | `http://127.0.0.1:4178/germany-ev-charging-analytics/#geographic` | `http://192.168.178.67:4178/germany-ev-charging-analytics/#geographic` |
| Report 03 — Urban vs. Rural Charging Infrastructure | `#urban-rural` | `http://127.0.0.1:4178/germany-ev-charging-analytics/#urban-rural` | `http://192.168.178.67:4178/germany-ev-charging-analytics/#urban-rural` |
| Report 04 — EV Fleet & Charging Regional Distribution | `#fleet-charging` | `http://127.0.0.1:4178/germany-ev-charging-analytics/#fleet-charging` | `http://192.168.178.67:4178/germany-ev-charging-analytics/#fleet-charging` |

The LAN preview is the generated Pages-base artifact served on `0.0.0.0:4178`
from `web/dist`. It is a local-network QA URL, not a public sharing URL. The
owner should open the LAN links from a phone or tablet on the same network and
record portrait and landscape results for all four routes. The Mac hosting the
server can reach loopback; its own en0 address hairpin HTTP check reset the
connection even though the listener is bound to `0.0.0.0` and a TCP probe to
port 4178 succeeds. Mobile-device evidence therefore remains owner-operated.

## Gate matrix

| Gate | Status | Evidence and exact boundary | Required next action |
|---|---|---|---|
| Four routes and hash navigation | `PASS` | `web/src/App.tsx:10-18,61-86`; all four rendered in Chrome from the Pages-base preview. | Keep the four route contract unchanged through publication. |
| File-by-file tracked-tree inspection | `PASS` for inspection | `git ls-files` enumerated 234 tracked files: root 11, data 25, docs 31, reports 105, scripts 21, SQL 5, web 35, GitHub workflow 1. Each tracked path was checked for sensitive filename classes, current machine paths, high-confidence credential formats, binary metadata, and release classification. | Re-run the exact inventory in GitHub Desktop immediately before push. |
| Current-tree privacy scan | `PASS` | No current tracked high-confidence credential-format match, Unix user-home path, sensitive filename, raw workbook, DuckDB/WAL, or private-key marker. Ignored `data/raw/`, `data/analytics/`, `.venv/`, `web/node_modules/`, `web/dist/`, prompts, and local Persian files remain outside the tracked tree. | Do not stage ignored or private paths. |
| Reachable-history treatment | `PASS` under owner decision | 41 reachable revisions were inspected; five previously classified historical path exposures remain in `37176d4`, `70f071f`, `6a66c10`, `d2f0371`, and `121554c`. No rewrite or force-push was run. | Proceed only with the owner’s documented acceptance; do not describe the paths as removed. |
| Dataset/source terms | `PASS` for source-term evidence | BNetzA page: CC BY 4.0 and `bundesnetzagentur.de` credit. KBA GovData Turtle metadata: KBA publisher and `dl-by-de/2.0` distribution license. DL-DE text permits copying, processing, combining, and transmission with provider/license/dataset URI and changed-data notice. BBSR page/workbook: DL-DE/by-2.0 and the recommended BBSR credit. GeoJSON license: Unlicense/public-domain dedication with GIS-DATA credit. | Preserve the source notes and exact modified/derived scope in the release inventory. |
| Derived dashboard exports | `PASS` for integrity; release inventory still required | `data/exports/dashboard/export_manifest.json` marks all nine dashboard exports `PASS`; `npm run check` regenerated and validated the dashboard; tracked and generated dashboard SHA-256 is `b89c39c1653ea3dbd942bb5ce2e2a88a4071756b2a1fd004d2a48ba78124496e`. No tracked data diff resulted. | Publish only the source-derived files included in the owner-approved inventory and retain required notices. |
| Map geometry and coordinates | `PASS` for verified map scope | `web/public/data/germany-states.geo.json` has 16 features and 2,229 coordinate pairs, WGS84 bounds `[5.8716192245, 47.2699012756, 15.0381126404, 55.0565261841]`; `web/public/data/geo-attribution.md` retains source URL, GIS-DATA/DIVA-GIS credit, Unlicense, and SHA-256 `9d5f5b14b48e262d2ce916cf7ab249f1342196e4dd0fde55a0af6132f995a54f`. No active CSV/JSON/TypeScript field contains point-location coordinates. | Keep the copied geometry and its attribution together; do not add raw point coordinates. |
| Screenshot rights | `BLOCKED` | 34 tracked PNG/JPEG files under `reports/batch24*_visual_qa/` and `reports/batch25*_visual_qa/` are historical evidence and are not in `web/dist`, but no verified redistribution record for the screenshot captures was found. | Approve the exact screenshot inventory or remove it through a separately reviewed release/history plan before pushing. |
| Branding rights | `BLOCKED` | Active artifact files: `web/public/branding/favicon.ico`, `icon-32.png`, `icon-64.png`, `icon-180.png`, `icon-192.png`, `icon-512.png`, and `icon-1024.png`. They are the owner-supplied Adobe-preview exact recolor set; account/redistribution terms are not independently verified. | Verify owner/account redistribution terms or replace/relicense the files before deployment. |
| Former hero/banner | `PASS` for active absence | No tracked path or generated artifact path contains `hero` or `banner`; no hero request appears in the Pages artifact. | Keep the former hero outside the release. |
| ECharts advisory | `PASS` only within the accepted time boundary | Full and production-only `npm audit` each report exactly one moderate direct `echarts@5.6.0` finding, GHSA-fgmj-fm8m-jvvx / CVE-2026-45249, and zero low/high/critical findings. The source scan found no `LinesChart`, `type: 'lines'`, `innerHTML`, or `dangerouslySetInnerHTML`; current tooltips are explicit formatters. | Reassess no later than 2026-12-04; do not extend the acceptance or upgrade main in this batch. |
| Production install/check/build | `PASS` | Node `v22.23.4`, npm `10.9.9`; `npm ci`, `npm run check`, default `npm run build`, and `VITE_BASE_PATH=/germany-ev-charging-analytics/ npm run build` all exited 0. Only the existing large-JavaScript-chunk warning remained. | Re-run in CI after the approved push. |
| Generated Pages artifact | `PASS` locally | `web/dist` contains exactly 13 files: `index.html`, one hashed JS, one hashed CSS, `data/dashboard.json`, `data/germany-states.geo.json`, `data/geo-attribution.md`, favicon, and six PNG sizes. The generated HTML has no root-relative `/assets/` or `/favicon` URLs. High-confidence secret/path scan returned no match. | Inspect the uploaded artifact after CI; this local artifact is not a deployment. |
| Desktop hover/click QA | `PASS` for this desktop session | Native Chrome at the local production preview showed pointer tooltips on National history, Geographic ranking and map, Urban/Rural absolute bars, and Fleet/Charging share-difference bars. Fresh evidence was captured during this batch; it is not being represented as mobile evidence. | Repeat after any source/dependency change and retain owner sign-off if required. |
| Real-device mobile QA | `NOT-VERIFIED` — release blocker | No owner iPhone/Android portrait/landscape record or screenshots were available. The LAN preview is prepared above; Chrome desktop/narrow-layout evidence is not a real device. | Owner tests all four LAN routes on a real phone/tablet and records device, browser, orientation, overflow, chart/tooltips, navigation, and screenshots. |
| GitHub Pages settings, CI, live URL | `NOT-PERFORMED` — publication blocker | `.github/workflows/deploy-pages.yml:1-75` is manual-only, grants the expected Pages permissions, builds the repository base path, guards the current artifact, uploads `web/dist`, and deploys Pages. No push, dispatch, upload, or Pages setting change occurred. The expected candidate URL is not claimed as live. | After all gates pass, push via GitHub Desktop, set Pages source to GitHub Actions, dispatch once, and verify the official URL and all four routes. |

## Exact tracked release surface and artifact

### Active derived/reference data

The tracked dashboard export surface is the nine files represented by
`data/exports/dashboard/export_manifest.json`, plus the three preparation
files under `data/exports/dashboard/preparation/`. The tracked BBSR/reference
surface is:

- `data/reference/bbsr_settlement_types_2025.csv`
- `data/reference/bbsr_source_manifest.json`
- `data/reference/bnetza_bbsr_bridge_2025.csv`
- `data/reference/bnetza_bbsr_bridge_2025_manifest.json`
- `data/reference/bnetza_bbsr_historical_harmonization_2025.csv`
- `data/reference/bnetza_bbsr_historical_harmonization_2025_manifest.json`
- `data/reference/bnetza_bbsr_owner_override_2026.csv`
- `data/reference/bnetza_bbsr_owner_override_2026_manifest.json`
- `data/reference/bnetza_kba_district_crosswalk_2026.csv`

The raw BNetzA, KBA, and BBSR workbooks are ignored and are not in the Pages
artifact or tracked tree. The derived outputs contain aggregate/identified
geographic fields required by their contracts; the focused coordinate scan
found no point latitude/longitude fields outside the copied state GeoJSON.

### Generated Pages artifact

The exact generated file list is:

```text
web/dist/assets/index-DRbqPVhl.js
web/dist/assets/index-gMwETWqc.css
web/dist/branding/favicon.ico
web/dist/branding/icon-1024.png
web/dist/branding/icon-180.png
web/dist/branding/icon-192.png
web/dist/branding/icon-32.png
web/dist/branding/icon-512.png
web/dist/branding/icon-64.png
web/dist/data/dashboard.json
web/dist/data/geo-attribution.md
web/dist/data/germany-states.geo.json
web/dist/index.html
```

The generated dashboard and map hashes match the tracked inputs. The
generated artifact contains no screenshots, no hero, no raw workbook, no
DuckDB file, and no private Persian reference. The active branding files are
the only unresolved asset class inside the artifact.

## Fresh validation record

| Check | Result |
|---|---|
| `node --version` / `npm --version` | `v22.23.4` / `10.9.9` |
| `npm ci` | Exit 0; 73 packages installed/audited |
| `npm audit --json` | Exit 1 by advisory policy; one moderate direct ECharts finding, zero low/high/critical |
| `npm audit --omit=dev --json` | Exit 1 by advisory policy; same one moderate direct ECharts finding |
| `npm run check` | Exit 0; data preparation, Report 04 assertions, and TypeScript check passed |
| `npm run build` | Exit 0 |
| `VITE_BASE_PATH=/germany-ev-charging-analytics/ npm run build` | Exit 0 |
| Local Pages-base HTTP smoke | 200 for the four hash shells and all JSON/GeoJSON/attribution/favicon/icon requests |
| LAN preview listener | `0.0.0.0:4178` bound; `192.168.178.67` supplied for owner mobile QA |
| Current tracked diff before documentation | Clean; no data/design/dependency/asset change from validation |
| `git ls-remote origin refs/heads/main` | `1d63919bcf0abba381449a126d7c7974d4e9c8c1`; no remote change |

## Owner decisions recorded, without overclaiming

The Batch 33 instruction is now recorded in `docs/decisions.md` as an owner
decision. It accepts the historical path exposure and the ECharts risk window,
sets the verified-rights-only release rule, requires real-device mobile and
desktop-hover QA, and conditionally authorizes the GitHub Desktop/Pages path.
It does **not** by itself verify the Adobe/account terms for the active icons,
approve the retained screenshots, complete mobile QA, change Pages settings,
or create a live public URL.

## Conditional one-time publication steps

Do not execute these steps until the screenshot and branding blockers are
resolved and the owner has supplied real-device evidence.

1. **GitHub Desktop — Push origin.** Open the local repository checkout,
   select local `main`, review the outgoing commits against `origin/main`,
   inspect the exact staged paths, and confirm that no rejected screenshot,
   unverified branding file, raw workbook, database, private reference,
   secret, or machine-local path is included. Then choose **Push origin**.
2. **Pages settings.** In the repository, open **Settings → Pages → Build and
   deployment** and set **Source: GitHub Actions**. Verify the repository slug
   and Pages environment.
3. **Manual workflow.** Open **Actions → Publish EV dashboard to GitHub Pages
   → Run workflow**, choose the reviewed `main` branch, and dispatch once.
   The workflow must remain `workflow_dispatch`-only.
4. **Verify deployment.** Require a green workflow, inspect the uploaded
   artifact, obtain the official `page_url` from the deployment output, and
   check HTTP 200 for the base path, `dashboard.json`, GeoJSON, attribution,
   favicon, all six icons, and all four hash routes in desktop and real mobile
   browsers.
5. **Share only verified deep links.** Append `#national`, `#geographic`,
   `#urban-rural`, and `#fleet-charging` to the verified official base URL.
   Do not share the expected `sonazariso.github.io` URL before the deployment
   output and route checks verify it.

If an unapproved asset appears after deployment, stop sharing the URL, disable
the workflow or Pages source through the current GitHub UI, and create an
owner-reviewed correction. Do not perform an emergency history rewrite or
force-push without the separately approved backup-first procedure.

## Handoff

`RELEASE_NO_GO` is the correct release decision. The local documentation
updates may be committed after diff/staging review, but the repository is not
ready for a shared public link until the exact screenshot/branding decisions,
real-device mobile evidence, and subsequent GitHub Pages/CI/live-route checks
are complete. No push, workflow dispatch, upload, or deployment was performed.
