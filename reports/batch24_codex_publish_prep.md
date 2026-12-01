# Batch 24 — Codex publication preparation and Pages subpath validation

Date: 2026-11-04

## Result

- `LOCAL_PAGES_READY`
- `GITHUB_DOCS_PARTIAL`
- `PUBLICATION_NOT_READY`

The local dashboard and manual-only workflow are prepared for owner review.
The repository must not be pushed or dispatched to GitHub Pages yet because
historical personal-path exposure, source/asset reuse approvals, dependency
audit findings and final Pages settings review remain open.

## Scope implemented

- Read the supplied `BATCH24_CODEX_PUBLISH_PREP.md` and `deploy-pages.yml`,
  followed the repository `AGENTS.md` rules, and inspected local `d2f0371`,
  local `HEAD`, and the public `origin/main` head without changing the remote.
- Copied the owner-supplied Adobe preview downloads into
  `web/public/assets/ev-charging-hero.png` and
  `web/public/assets/ev-charging-icon.png`.
- Replaced the hand-drawn header mark with the project icon, switched the
  favicon to the base-aware PNG icon, and added a restrained right-side hero
  crop with verified HTML copy. The generated lettering in the hero is not
  used as product text.
- Replaced `.github/workflows/deploy-pages.yml` with the supplied
  `workflow_dispatch`-only workflow. It runs `npm ci`, `npm run check`, a
  `/germany-ev-charging-analytics/` build, generated-file guards, artifact
  upload and Pages deployment only when manually dispatched.
- Redacted the one current Batch 24.1 report reference to the private Persian
  document without rewriting its historical commit.
- Updated the English publication, architecture, design, attribution,
  reproducibility, release, README, changelog and project-status documents,
  and updated the private Persian KPI reference outside Git.

## Local/remote state

At the start of this pass, local `HEAD` was `121554c` and `origin/main` was
`1d63919`; local `main` was three commits ahead. The existing `origin` remote
was not added, changed, fetched, pushed or used for publication. The final
local commit SHA is returned in the handoff after the report and validation
files are staged.

## Brand assets

| File | Dimensions | SHA-256 | Use |
|---|---:|---|---|
| `web/public/assets/ev-charging-hero.png` | 2688 × 1536 | `3d07a32dfdadc038ea6ec8525231aa070e14e750c7950f3287796a28e526338f` | Decorative top-page banner crop |
| `web/public/assets/ev-charging-icon.png` | 1024 × 1024 | `7e1e1f2cfb828271e938a0bb84c34cdd233139e653623d71402fc7087cf310cb` | Header mark and favicon |

The files were supplied by the owner from Adobe-generated previews. They are
not analytical evidence. Owner/account terms and redistribution approval are
still required before public publication.

## Validation evidence

### Build and data checks

- `npm ci`: passed with the repository lockfile.
- `npm run check`: passed; deterministic preparation validated 16 federal
  states, 33 KBA observations and four mutually exclusive charging bands.
- Normal `npm run build`: passed at the local `/` base.
- `VITE_BASE_PATH=/germany-ev-charging-analytics/ npm run build`: passed.
- Generated Pages HTML contained base-prefixed favicon, script and stylesheet
  URLs. The workflow guard found no `src="/assets/"`, `href="/assets/"` or
  root-relative favicon reference.
- The generated `dist/` contained the dashboard JSON, 16-state GeoJSON, hero
  PNG and icon PNG.
- `npm audit --omit=dev`: one moderate direct-production `echarts` advisory
  for the locked 5.6.0 range. Full `npm audit` also reports a high Vite
  development-server advisory for locked 7.1.7. No automated upgrade was
  applied because the ECharts fix is a major-version decision.

### HTTP and browser QA

The Pages build was staged under a matching local directory and served at
`http://127.0.0.1:4174/germany-ev-charging-analytics/`.

- HTML: HTTP 200
- `data/dashboard.json`: HTTP 200
- `data/germany-states.geo.json`: HTTP 200
- `assets/ev-charging-hero.png`: HTTP 200
- `assets/ev-charging-icon.png`: HTTP 200
- `#national`: loaded in native Chrome under the project subpath; all five KPI
  values, source dates, four-band legend, 33-period history, status count and
  methodology note were visible.
- `#geographic`: loaded in native Chrome under the project subpath; the green
  16-state map, below-map legend, ranking, 16-state table and BEV penetration
  chart were visible.
- Geographic state selection and clear were exercised; Chrome exposed the
  Hamburg selection banner and then removed it on clear.
- The sort control was changed from BEV penetration to Charging points; the
  table reordered with Nordrhein-Westfalen first and retained all 16 rows.
- The available native Chrome capture showed no page-level horizontal
  overflow or clipped hero/header. Prior exact-size 1440×900 and 1920×1080
  captures remain documented in the Batch 24.1 report; this pass additionally
  verified the real Pages subpath rather than only the root dev server.

### KPI and fingerprint boundary

No KPI, formula, denominator, grain, source date, geographic mapping, DuckDB
object, raw workbook, Batch 19 export or presentation asset was changed. The
dashboard artifact remained the deterministic Batch 24 preparation output:

- equipment `117,662`; points `211,253`;
- mutually exclusive bands `156,155 / 14,148 / 34,000 / 6,950`;
- declared nominal power `9,215.4173 MW`;
- national BEV/PHEV `2,365,047 / 1,226,863`;
- 16-state BEV `2,362,218`;
- history `33`; states `16`.

Tracked dashboard/geometry fingerprints were unchanged by the code/document
pass: `dashboard.json` `bc4e6b251f4762b9b530f76869221f2bb87945aa897643d0d06c906983b13b67`
and `germany-states.geo.json`
`9d5f5b14b48e262d2ce916cf7ab249f1342196e4dd0fde55a0af6132f995a54f`.

## Privacy and historical exposure

The tracked/staged-tree scan found no credentials, tokens, raw workbooks,
DuckDB/WAL files, private directories or absolute local paths after the report
redaction. Expected ignored source workbooks and analysis databases remain
local and outside the publication artifact. The five historical path-change
commits identified by the supplied Batch 24 audit remain reachable:

| Commit | Exposure |
|---|---|
| `37176d4` | presentation diagnostic documentation exposed local user-library, tool and configuration locations. |
| `70f071f` | GUI-capability documentation exposed local process, extension and tool locations. |
| `6a66c10` | Web visual-refinement documentation exposed local project/capture locations. |
| `d2f0371` | Publication documentation recorded sanitization changes; parent history still retains earlier path strings. |
| `121554c` | Batch 24.1 documentation exposed the private-reference location; the current worktree copy is redacted, but the commit is immutable without history rewriting. |

These are privacy/path exposures, not printed secrets. Because the repository
is already public, `.gitignore` cannot remove them. Required remedy: create and
verify a separate backup, obtain explicit owner approval, rewrite all approved
reachable refs with a path-redaction tool, verify the rewritten repository and
remote impact, then force-push only with that approval. No history rewrite or
force-push was attempted.

## Exact publication blockers

1. Owner-approved historical Git cleanup and verified backup are pending.
2. BNetzA, KBA, BBSR, map-geometry, derived-extract/coordinate and Adobe brand
   asset redistribution terms still require final approval.
3. The direct production ECharts advisory and full-audit Vite advisory require
   a dependency upgrade/test or an explicitly recorded owner risk decision.
4. GitHub Pages repository/environment settings and a clean-checkout release
   run have not been verified. No live URL is claimed.

## Steps to activate GitHub Pages after blockers are cleared

1. Approve and complete the history-remediation plan; do not use the current
   public history as the release baseline until it has been verified clean.
2. Review the staged file list, run the clean-checkout install/check/build and
   confirm the source, map, derived-extract and brand-asset approvals.
3. Push the approved local commit to the existing GitHub repository using the
   owner’s chosen Git client. No push was performed in this batch.
4. In GitHub repository **Settings → Pages**, select **GitHub Actions** as the
   build and deployment source and confirm the `github-pages` environment and
   required permissions.
5. Open **Actions → Publish EV dashboard to GitHub Pages → Run workflow** and
   dispatch it manually. A normal push cannot trigger this workflow.
6. Inspect the resulting project URL at both `#national` and `#geographic`,
   verify the asset/data requests and record the live URL only after successful
   release QA.

## Handoff boundary

No remote, push, upload, workflow dispatch, Pages deployment, history rewrite
or force-push was executed. The local commit SHA is provided in the final
handoff after successful staging and commit creation.
