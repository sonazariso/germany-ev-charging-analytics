# Batch 31 — Publication Sign-off, Mobile QA & ECharts Decision

Date: 2026-11-04
Result: `BATCH31_PARTIAL`

## Executive result

Batch 31 established the current local release state and produced an
owner-reviewable assessment. The current local `HEAD` is
`f06c6f8c33586ed70e51cc7d70c90b3c0985316f` on `main`; the worktree was clean
before this documentation-only batch, and the local branch is 13 commits ahead
of `origin/main`. Commit `f06c6f8` exists and is the local Batch 30 ECharts
trial documentation commit.

The local application and build contract are verified, but publication is
**NO-GO pending owner and external gates**. The repository still has reachable
personal/private machine paths in five historical commits, the exact release
asset redistribution decision is not approved, the main dependency remains at
`echarts@5.6.0` with one moderate audit finding, true mobile and independent
desktop hover evidence is not available in this batch, Pages settings are not
verified, and no workflow was pushed or dispatched.

This batch did not publish, push, dispatch Actions, upload, upgrade ECharts,
change application code, change dependencies, change datasets/assets, or
rewrite Git history. No local commit was created because the relevant owner
approval gates are not all complete.

## Exact active reports and routes

These names and routes were read from the current application and user guide;
no report name or URL is inferred:

| Report | Route | Current contract |
|---|---|---|
| Report 01 — National Summary | `/#national` | National BNetzA charging snapshot, power/status views, and 33-observation KBA stock history. |
| Report 02 — Geographic View | `/#geographic` | 16-state charging/vehicle comparison with local state GeoJSON and linked selection. |
| Report 03 — Urban vs. Rural Charging Infrastructure | `/#urban-rural` | Four historical BBSR settlement-structural types paired with BNetzA charging-only metrics. |
| Report 04 — EV Fleet & Charging Regional Distribution | `/#fleet-charging` | 16-state BEV/charging shares, descriptive percentage-point difference, and `CONTEXT_ONLY` BEVs-per-point toggle. |

The current implementation does not contain the superseded Report 04 simulator,
target inputs, adequacy threshold, BBSR vehicle join, registration-region
selector, or infrastructure recommendation.

## Licensing and attribution recheck

The following table separates raw source workbooks, tracked derived
CSV/JSON, aggregated presentation data, geometry, screenshots, branding, and
the MIT code license. A source license is evidence of permitted terms; it is
not owner/legal approval of this exact release package.

| Material | Authoritative/local evidence checked 2026-11-04 | License and required credit | Scope, uncertainty, and release status |
|---|---|---|---|
| BNetzA Ladesäulenregister raw source and derived charging outputs | [BNetzA Ladesäulenkarte usage notice](https://www.bundesnetzagentur.de/DE/Fachthemen/ElektrizitaetundGas/E-Mobilitaet/Ladesaeulenkarte/start.html); local source identity in `config/sources.json`; current snapshot `2026-09-30` | CC BY 4.0; credit exactly `bundesnetzagentur.de` | The notice supports free download, sharing, reproduction, and editing with attribution. The raw workbook is ignored and not in Git; tracked CSV/JSON and chart values are transformed/aggregated. Exact fields, identifiers, coordinates, screenshots, and final release packaging still need owner/legal confirmation. **NEEDS_EXTERNAL_VERIFICATION** |
| KBA FZ 27 raw source and derived stock outputs | [GovData FZ 27 record](https://www.govdata.de/suche/daten/fz-27-2026-bestand-an-kraftfahrzeugen-und-kraftfahrzeuganhangern-nach-ausgewahlten-merkmalen-bu) and [DL-DE/by-2.0 text](https://www.govdata.de/dl-de/by-2-0); local snapshots `2026-01-01`, `2026-04-01`, `2026-07-01` | Datenlizenz Deutschland – Namensnennung 2.0; provider `Kraftfahrt-Bundesamt`; include the license/link and dataset URI; identify changes where applicable | The license allows copying, processing, combining, and transmission, subject to the source note. The tracked exports and dashboard JSON are changed/aggregated; exact source-note placement and final release asset set remain for owner/legal confirmation. **NEEDS_EXTERNAL_VERIFICATION** |
| BBSR reference, harmonized CSV, and Urban/Rural presentation data | Local preserved `data/reference/bbsr_source_manifest.json` and ignored workbook usage record; official [BBSR reference page](https://www.bbsr.bund.de/BBSR/DE/forschung/raumbeobachtung/Raumabgrenzungen/downloads/download-referenzen.html) was unavailable with HTTP 503 during this check; local source page/license record was previously checked 2026-11-02 | Datenlizenz Deutschland – Namensnennung – Version 2.0; credit `Bundesinstitut für Bau-, Stadt- und Raumforschung: Laufende Raumbeobachtung des BBSR`; use [DL-DE/by-2.0](https://www.govdata.de/dl-de/by-2-0) source-note rules | The tracked BBSR CSV and harmonized/presentation outputs are changed/derived references, not the raw workbook. Preserve provider, license/link, dataset URI, and changed-data notice where supplied. Recheck the official page and obtain exact redistribution approval. **NEEDS_EXTERNAL_VERIFICATION** |
| Germany state-map GeoJSON | Local [`web/public/data/geo-attribution.md`](../web/public/data/geo-attribution.md), local SHA-256, [source README](https://github.com/isellsoap/deutschlandGeoJSON/blob/main/README.md), and [source license](https://github.com/isellsoap/deutschlandGeoJSON/blob/main/LICENSE.md), checked 2026-11-04 | Unlicense/public-domain dedication in the source repository; retain GIS-DATA / DIVA-GIS credit and source URLs | The copied low-resolution geometry is tracked and served locally; dashboard measures are not derived from it. Approval is still required for the exact copied geometry and any map screenshots retained for publication. **OWNER_APPROVAL_REQUIRED** |
| Screenshots and visual QA captures | Tracked Batch 24/25 evidence folders and current local QA records | No blanket MIT or data-license extension assumed | Screenshots can reproduce source-derived values, geometry, and brand assets. They are not part of the Pages artifact by default, but any public retention or reuse needs owner approval and an asset/source review. **OWNER_APPROVAL_REQUIRED** |
| Branding/icon assets | Tracked `web/public/branding/` icon set; photographic hero was removed in Batch 25.1 | Root code/docs are MIT; the exact recolored owner-supplied icon set has no independently verified Adobe/account redistribution terms | Owner must approve redistribution or replace/relicense the assets. **OWNER_APPROVAL_REQUIRED** |
| Project code and documentation | Root [`LICENSE`](../LICENSE) | MIT for project code/documentation only | MIT does not extend automatically to official data, derived CSV/JSON, geometry, screenshots, or branding. **VERIFIED AS DISTINCT; RELEASE APPROVAL OPEN** |

The current `dashboard.json` records source dates and map provenance, and the
repository contains the fuller attribution notice, but the runtime does not
visibly expose the complete BNetzA/KBA/BBSR source-license notices. Whether the
repository documentation is sufficient for the intended publication surface,
or whether a separately authorized attribution change is needed, is an owner /
legal decision. No dashboard design change was made in Batch 31.

## Historical Git privacy decision

The five previously flagged commits remain reachable. A targeted scan of the
five commits and all 40 reachable revisions printed no matching secret
contents. It found zero credential-pattern files and zero sensitive source-file
names (`.xlsx`, DuckDB/WAL, private-key, environment-file, and related
patterns) in the audited inventory. This is a bounded static scan, not a legal
guarantee or a substitute for owner review.

| Commit | Exact risk classification | Evidence and implication |
|---|---|---|
| `37176d4` | `PERSONAL/MACHINE-LOCAL_PATH_EXPOSURE` | presentation/MCP operational documentation contains local user-library, tool, and configuration locations; no credential-pattern hit. |
| `70f071f` | `PERSONAL/MACHINE-LOCAL_PATH_EXPOSURE` | GUI capability documentation contains local process, extension, and tool locations; no credential-pattern hit. |
| `6a66c10` | `PERSONAL/MACHINE-LOCAL_PATH_EXPOSURE` | Batch 24 visual-refinement documentation contains local project/capture locations; no credential-pattern hit. |
| `d2f0371` | `SANITIZATION_HISTORY_POINT` | The current publication documentation records sanitization, while its parent remains reachable with earlier path strings. It is not itself evidence of a credential. |
| `121554c` | `PERSONAL/PRIVATE_REFERENCE_PATH_EXPOSURE` | The historical Batch 24.1 report recorded a private-reference location; the current copy is redacted, but the old commit remains unchanged. |

The current tracked tree contains no raw XLSX, DuckDB/WAL, environment file,
private key, or other identified sensitive file. `.gitignore` does not remove
strings from reachable history.

Three options were reviewed:

1. **Documented acceptance of harmless historical paths:** least work, but not
   suitable as the default because the set includes personal and private-
   reference paths, not only harmless system paths. Requires explicit owner
   acceptance of the public exposure.
2. **Backup-first isolated rewrite:** recommended if the owner wants to retain
   this repository identity. Freeze publication changes; create and hash a
   mirror backup plus `git bundle --all`; review exact replacements; rewrite
   only in an isolated clone; verify every reachable ref, source/data boundary,
   links, and builds; then coordinate any force-push. **Not executed.**
3. **Sanitized new repository:** appropriate if material exposure is confirmed
   or a rewrite is unacceptable, but it changes repository identity, history,
   remotes, and Pages expectations. **Not executed.**

## ECharts decision and residual risk

- Main remains pinned to `echarts@5.6.0`; the lockfile and source were not
  changed.
- Fresh `npm audit --json` returned exit `1` with exactly one moderate finding,
  zero low/high/critical findings. The finding is
  [GHSA-fgmj-fm8m-jvvx / CVE-2026-45249](https://github.com/advisories/GHSA-fgmj-fm8m-jvvx),
  whose patched release is `6.1.0`.
- Batch 30’s isolated `6.1.0` trial remains useful evidence: clean audits,
  checks, root/Pages-base builds, four-route rendering, representative
  interactions, and visual comparison passed there. It did not authorize an
  upgrade of main.
- Current source inspection found no `type: 'lines'` series. The only
  `type: 'line'` series are the two numeric National-history series, both with
  an explicit custom formatter; `type: 'line'` on the axis pointer is not a
  Lines series. Every chart tooltip is explicitly formatted, and no
  `innerHTML` or `dangerouslySetInnerHTML` sink was found. Static inspection
  cannot prove all runtime/browser behavior or eliminate the package-level
  audit finding.
- Decision A remains proposed: after true mobile-width QA and explicit owner
  approval, make a separate dependency-only `6.1.0` change and repeat the
  compatibility/visual QA. Decision B remains a proposed, time-limited risk
  acceptance through **2026-12-04**. The owner must expressly approve either
  path; the date must not be silently extended. The isolated trial does not
  authorize upgrading main.

Status: `OWNER_APPROVAL_REQUIRED`.

## Mobile and desktop interaction QA

Batch 31 does not claim manual QA `PASS`. No real iPhone/Android browser
screenshots or independent desktop pointer-hover screenshots were supplied or
captured in this batch. Prior desktop and narrow-layout evidence remains
historical evidence, not a fresh Batch 31 sign-off.

### Owner mobile checklist

Use a real iPhone Safari and Android Chrome (or another owner-designated real
mobile browser). Record device, OS, browser/version, viewport/orientation,
date, and screenshot filenames.

- [ ] `/#national` in portrait and landscape: navigation, vertical scrolling,
  donut/legend touch selection, chart readability, tooltip placement, and KPI
  values.
- [ ] `/#geographic` in portrait and landscape: map touch selection, ranking /
  penetration selection, clear state, table scrolling/sorting, menus, tooltip
  placement, and no horizontal page overflow.
- [ ] `/#urban-rural` in portrait and landscape: category selection across both
  charts/table, details disclosure, scrolling, tooltips, and readable labels.
- [ ] `/#fleet-charging` in portrait and landscape: metric toggle, chart state
  selection, 16-state table scrolling/sorting, Enter/Space alternatives where
  available, details disclosure, and source-date/readability checks.
- [ ] Across all four routes: nav buttons/menu behavior, back/forward hash
  navigation, loading/error state, no clipped content, and data-integrity
  spot-checks against the validated totals.
- [ ] Attach screenshots for every route/orientation and record any defect;
  do not mark PASS without this evidence.

### Owner desktop hover/click checklist

Use a real desktop browser at 100% zoom and capture an independent screenshot
for each chart interaction group. For every tooltip, verify label, date,
units, value, confining/no-clipping behavior, and that no raw HTML is shown.

| Route | Interactive visualizations to inspect | Required checks |
|---|---|---|
| `/#national` | Charging Point Mix; National EV Stock History; Power Band Distribution; Equipment Status | Hover each segment/series/bar; click each mix/power-band selection and legend item; verify linked highlighting, clear behavior, dates, and exact totals. |
| `/#geographic` | State map; top-ten charging ranking; BEV-penetration comparison | Hover and click representative/all state marks; verify map/ranking/table/penetration linkage, clear selection, tooltip values, and no clipped map/legend. |
| `/#urban-rural` | Absolute type comparison; 100% stacked power-band mix | Hover each category/band; click each category; verify linked highlighting, table values, percentages, and details disclosure. |
| `/#fleet-charging` | Share-difference / BEVs-per-point chart | Hover state bars in both metrics; click representative/all state bars; toggle metrics; verify signed values, dates, table linkage, and `CONTEXT_ONLY` wording. |

Status: `NEEDS_EXTERNAL_VERIFICATION`.

## Fresh local validation

Commands were explained before execution and interpreted after completion.
The current local validation was run with Node 22/npm 10 and the locked
dependencies; no package mutation or audit auto-fix was run.

| Command/check | Result | Interpretation |
|---|---|---|
| `node --version` | `PASS` — `v22.23.4` | Required Node runtime is available. |
| `npm --version` | `PASS` — `10.9.9` | Required npm runtime is available. |
| `npm ci` | `PASS` — 73 packages installed | Lockfile installation reproduced. |
| `npm audit --json` | `PARTIAL` — exit `1`; 1 moderate, 0 low/high/critical | Main ECharts advisory remains; no forced remediation. |
| `npm audit --omit=dev --json` | `PARTIAL` — exit `1`; 1 moderate, 0 low/high/critical | The same direct production ECharts finding remains; no development advisory is present. |
| `npm run check` | `PASS` | Data preparation, 16 states, 33 KBA observations, four bands, Report 04 assertions, and TypeScript passed. |
| `npm run build` | `PASS` | Root production artifact built; existing non-blocking >500 kB chunk warning remains. |
| `VITE_BASE_PATH=/germany-ev-charging-analytics/ npm run build` | `PASS` | Pages-base artifact built with the expected repository base path. |
| Clean checkout: tracked export/public-asset availability | `PASS` | 12 tracked dashboard export files and required JSON/GeoJSON/favicon/icons/workflow were present; ignored raw workbooks were absent by design. |
| Clean checkout: `npm ci`, check, root build, Pages-base build | `PASS` | A fresh checkout reproduced the local web build contract; the web layer consumes tracked exports, not ignored raw workbooks. |
| Root and Pages-base preview smoke | `PASS` | All four hash shells and JSON, GeoJSON, attribution, favicon, and icon assets returned successfully. This is not browser interaction QA. |
| Workflow YAML and policy inspection | `PASS` | `workflow_dispatch` is the only trigger; permissions and `/germany-ev-charging-analytics/` base path are correct; no push/pull request trigger was found. |
| Source static ECharts inspection | `PASS WITH LIMITATION` | No Lines-series precondition or unsafe HTML sink was found; static inspection cannot replace browser testing. |

The temporary clean checkout used for validation was outside the repository;
no repository file was added from it. Its local path is intentionally omitted
from this public report.

## GitHub Pages and publication boundary

The local workflow is present and manually triggered only. The repository
remote is `https://github.com/sonazariso/germany-ev-charging-analytics.git`.
The candidate Pages URL
`https://sonazariso.github.io/germany-ev-charging-analytics/` returned HTTP 404
in the prior owner-visible check on 2026-11-04. Pages settings, environment,
the pushed workflow correction, and a successful deployment are not verified.

Pushing source code and making Pages live are separate events:

1. A GitHub Desktop **Push origin** would publish local commits and historical
   paths to the repository; it would not by itself deploy Pages.
2. Pages settings/environment must point to the intended project configuration.
3. The owner must manually dispatch the `workflow_dispatch` workflow.
4. The resulting artifact must be inspected in a real browser at all four
   routes, and exact live URLs may then be recorded.

Status: `BLOCKED` for live publication; local source/build readiness is
`VERIFIED`.

## Decision matrix

| Decision | Evidence | Remaining blocker | Proposed action | Owner approval required |
|---|---|---|---|---|
| `VERIFIED` — four-report local implementation | Current `App.tsx`, page components, user guide, and local route/asset smoke checks identify exactly four routes. | No owner browser evidence for this batch. | Keep the four-route contract; use the mobile/desktop checklists before release. | Yes, for release sign-off. |
| `NEEDS_EXTERNAL_VERIFICATION` — source/data/map/brand redistribution | Current BNetzA, KBA, BBSR local-record, map, and MIT evidence is documented above. | Exact derived fields, coordinates, screenshots, icon terms, and BBSR page recheck are unresolved. | Owner/legal reviewer signs the exact release asset list and source notices. | Yes. |
| `OWNER_APPROVAL_REQUIRED` — historical privacy | Five reachable path-exposure commits remain; no credential-pattern hit was found. | Acceptance versus rewrite versus new repository is undecided. | Prefer backup-first isolated rewrite if clean public history is required; do not execute without approval. | Yes, explicitly. |
| `OWNER_APPROVAL_REQUIRED` — ECharts | Main `5.6.0` audit is one moderate finding; isolated `6.1.0` trial passed but is not main. | Choose v6 follow-up or expressly accept risk through 2026-12-04. | Approve one path; repeat QA for v6; do not silently extend the deadline. | Yes, explicitly. |
| `NEEDS_EXTERNAL_VERIFICATION` — mobile/desktop interaction evidence | Local builds and static source checks pass; no fresh real-device or independent hover screenshots. | Owner evidence is missing. | Execute the supplied protocol and attach screenshots/defects. | Yes. |
| `VERIFIED` — local build/workflow contract | Fresh Node/npm validation, clean checkout, preview smoke, and workflow inspection passed. | GitHub CI has not run the unpushed workflow correction. | Review, approve, push, then inspect CI. | Yes. |
| `BLOCKED` — GitHub Pages live release | Workflow is manual-only; candidate URL was 404; no dispatch/deployment occurred. | Pages settings, approvals, push, dispatch, and live four-route browser checks. | Keep the release NO-GO until all gates clear. | Yes, explicitly. |

## Owner approvals required

- [ ] Choose history treatment and, if rewriting, approve the backup-first
  isolated procedure.
- [ ] Approve the exact raw/derived/aggregated/map/screenshot/brand release
  asset list and required source notices; obtain legal/source-owner review
  where required.
- [ ] Choose ECharts 6.1.0 follow-up or approve the proposed risk acceptance
  through 2026-12-04; record the decision without extending the date silently.
- [ ] Complete real mobile and independent desktop hover/click QA with
  screenshots.
- [ ] Approve the local workflow correction, repository/Pages settings, the
  push, manual dispatch, and live route verification.

## Recommendation

`BATCH31_PARTIAL` and **NO-GO for publication at this time**. GitHub Desktop →
**Push origin is not yet safe** because it would expose the current local
history before the owner resolves privacy, licensing/branding, dependency,
workflow, and QA gates. Source-code publication, if later approved, must still
be treated separately from making GitHub Pages publicly live.
