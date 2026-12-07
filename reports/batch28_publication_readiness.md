# Batch 28 — GitHub Publication Readiness and Blocker Resolution

Date: 2026-11-04

## Result

`BATCH28_PARTIAL`

The read-only baseline, reachable-history audit, source/license evidence review,
workflow audit, stale-guard correction, clean-checkout validation and
documentation updates are complete. Node.js `22.23.4` and npm `10.9.9` were
available at `/usr/local/bin`. A disposable clean clone passed `npm ci`,
`npm run check`, the root production build, and the GitHub Pages project-base
build. `npm audit --json` completed with two unresolved direct advisories, so
the result remains partial. No software was installed, dependency was changed,
or system configuration was modified.

Batch 27 is already recorded in local commit `b2eed1d`. At the start of this
audit there were no uncommitted Batch 27 application or documentation files.
During the handoff, separate concurrent Report 04 implementation, design and
handoff changes appeared in the shared worktree; they are preserved and
excluded from the Batch 28 change set. The committed local implementation
contains four routes:

- `#national` — National Summary;
- `#geographic` — Geographic View;
- `#urban-rural` — Urban vs. Rural Charging Infrastructure; and
- `#fleet-charging` — EV Fleet & Charging Infrastructure Alignment.

All four routes are the Batch 28 local publication baseline. Batch 28
reproduced the build and HTTP preview contract for the root and project-base
paths, including all four hash URLs and the dashboard JSON, GeoJSON, favicon and
branding assets. Batch 27's native Chrome interaction evidence remains the
historical browser handoff; no GitHub CI run, deployment or safe GitHub push is
claimed. Batch 28 did not modify React, TypeScript, CSS, assets, source data,
DuckDB, KPI values or dependencies.

## Baseline and repository state

- Reported local commit `9d86cea4f5638cf7cce885fed674778a7549555f` is present as
  the parent of the current Batch 27 commit `b2eed1d978dd3a265740471110b3595e1caf5a8b`.
- Local `main` is at `b2eed1d`; public
  `origin/main` was `1d63919bcf0abba381449a126d7c7974d4e9c8c1`.
- The Batch 28-selected uncommitted paths are the local workflow correction
  and documentation/report updates. Separate concurrent Report 04 paths are
  also present in `docs/architecture.md` and the other Report 04 docs/reports,
  and in
  `web/package.json`, `web/scripts/prepare-data.mjs`,
  `web/scripts/test-report04.mjs`, `web/src/data/format.ts`,
  `web/src/pages/FleetChargingView.tsx` and `web/src/styles.css`; they remain
  unstaged and are not Batch 28 changes. The clean-clone validation was run
  from the committed Batch 27 application state and does not validate those
  concurrent changes.
- The public repository and existing `origin` remote were inspected read-only.
- The candidate Pages URL returned HTTP 404 on 2026-11-04. No live dashboard or
  sharing URL is claimed.
- No remote action, staging, push, upload, workflow dispatch or deployment was
  performed.

## Historical Git security audit

The complete reachable local history and refs were inspected. At audit start,
`git rev-list --all` reported 36 reachable commits. The five previously
identified path-exposure points remain reachable:

| Commit | Classification | Finding |
|---|---|---|
| `37176d4` | Personal/machine-local path | presentation/MCP operational documentation contains local user-library, tool and configuration locations. |
| `70f071f` | Personal/machine-local path | GUI capability documentation contains local process/extension locations. |
| `6a66c10` | Personal/machine-local path | Web visual-refinement documentation contains local project/capture command paths. |
| `d2f0371` | Sanitization history point | The current commit records sanitization; its parent retains earlier path strings in publication documentation. |
| `121554c` | Personal/private-reference path | The historical Batch 24.1 report recorded a private-reference location; the current copy is redacted. |

Classification summary:

- Harmless machine-local paths: standard system/tool locations that do not
  identify a user or contain credentials.
- Personal identifying information: home-directory/user-name/project and
  private-reference paths in the five audited historical areas. These are
  publication-sensitive even though they are not secrets.
- Credentials/API tokens: no credential, API-token, password, cookie, private
  key or secret-pattern match was found in reachable history. Secret contents
  were not printed into the terminal or this report.
- Sensitive source data: no raw XLSX, DuckDB/WAL, private-project file or
  source-level secret-bearing artifact was found in reachable object filenames
  or the audited history inventory. Tracked derived extracts and screenshots
  still require a publication review under their source terms.
- Files requiring removal before publication: no current working-tree file was
  removed in Batch 28. The historical path-bearing blobs require owner review
  and, if approved, coordinated history rewriting before publication.

### Safe remediation plan — not executed

1. Obtain explicit owner approval and freeze publication-related changes.
2. Create a fresh mirror backup and a full `git bundle --all`; record SHA-256
   hashes, refs and the backup location outside the repository.
3. Inventory every reachable ref and exact path pattern to redact. Do not
   delete complete reports when replacing a local path is sufficient.
4. Perform the approved rewrite in an isolated clone with a path-replacement
   file, using a reviewed history-rewrite tool. Do not rewrite the working
   checkout in place.
5. Verify every reachable ref for personal paths, credentials, raw source
   files, databases and private files; rerun the documentation/build checks and
   compare approved current-tree artifacts.
6. Obtain a second owner review, update branch-protection/Pages expectations,
   and coordinate any required force-push with all collaborators.

Risks include changed commit IDs, broken links and pull requests, stale local
clones, branch-protection conflicts, and the need to reassess any Pages or
release artifact derived from the old history. No reset, destructive cleanup,
history rewrite or force-push was performed.

## Data licensing and attribution

| Material | Evidence and permitted scope | Publication status |
|---|---|---|
| BNetzA Ladesäulenregister | The [official BNetzA usage notice](https://www.bundesnetzagentur.de/DE/Fachthemen/ElektrizitaetundGas/E-Mobilitaet/Ladesaeulenkarte/start.html) states free public use under CC BY 4.0 and names `bundesnetzagentur.de` for attribution. | Source use and transformation are supported with attribution; exact redistributed fields and derived artifacts still need owner/legal review. |
| KBA FZ 27 | The [official GovData record](https://www.govdata.de/suche/daten/fz-27-2026-bestand-an-kraftfahrzeugen-und-kraftfahrzeuganhangern-nach-ausgewahlten-merkmalen-bu) identifies Datenlizenz Deutschland – Namensnennung 2.0. The [license text](https://www.govdata.de/dl-de/by-2-0) requires provider, license/link, dataset URI and a change notice where applicable. | Attribution is documented; release approval for the exact derived CSV/JSON fields remains open. |
| BBSR reference | `config/sources.json` and the local BBSR source manifest record the official `Raumgliederungen-Referenzen` workbook, BBSR attribution and DL-DE/by-2.0. The [official BBSR reference page](https://www.bbsr.bund.de/BBSR/DE/forschung/raumbeobachtung/Raumabgrenzungen/downloads/download-referenzen.html) is retained as the source URI. | The tracked CSV is a changed/derived reference; owner/legal confirmation of redistribution and change notice remains open. |
| State-map GeoJSON | The local notice credits [DeutschlandGeoJSON](https://github.com/isellsoap/deutschlandGeoJSON), GIS-DATA/DIVA-GIS, and the [Unlicense](https://github.com/isellsoap/deutschlandGeoJSON/blob/main/LICENSE.md). | Credit and checksum are present; owner approval of the copied geometry and any screenshots remains open. |
| Branding assets | The icon set is an owner-supplied exact recoloring; the photographic hero is removed. Adobe/account redistribution terms were not independently established. | Owner approval remains required. |
| Project code/docs | Root [`LICENSE`](../LICENSE) is MIT. | MIT does not extend automatically to official data, derived extracts, geometry, screenshots or brand assets. |

Source-data usage, redistribution of original data, publication of aggregated
analytical results, attribution, and the software MIT license are separate
decisions. Batch 28 records evidence and open questions; it does not declare a
blanket license approval.

## Dependency security

The lockfile is present with `lockfileVersion: 3`; it pins `echarts@5.6.0` and
`vite@7.1.7`. Node.js `22.23.4` and npm `10.9.9` were available at
`/usr/local/bin`. In a disposable clean clone of local `b2eed1d`, the following
commands were run from `web/`:

```bash
npm ci
npm audit --json
npm run check
npm run build
```

The audit result is:

| Package | Scope | Severity | Finding | Safe remediation offered |
|---|---|---|---|---|
| `echarts@5.6.0` | Direct production dependency | Moderate | Cross-site scripting advisory, range `<6.1.0` | `6.1.0`, a major-version update |
| `vite@7.1.7` | Direct development dependency | High | Multiple Vite/launch-editor path, file-read and command-handling advisories | `7.3.7`, a non-major update |

`npm audit --json` reported `1 moderate`, `1 high`, `0 critical`, and `0 low`
top-level vulnerable packages; npm exited with code 1 because advisories remain.
The production-only `npm audit --omit=dev --json` view reported only the one
moderate ECharts advisory and no high/critical production advisory; it also
exited with code 1 because that advisory remains.
No `package.json`, `package-lock.json`, application code or dependency was
modified, and `npm audit fix --force` was not run. The owner must approve a
reviewed upgrade or explicit risk decision before publication.

The current Batch 28 validation results are therefore:

| Check | Result | Reason or evidence |
|---|---|---|
| `npm ci` | PASS | Node.js 22.23.4/npm 10.9.9; 73 packages installed in the clean clone. |
| `npm audit --json` | PARTIAL / advisories | Command completed; one moderate direct ECharts and one high direct Vite advisory remain. |
| `npm run check` | PASS | Deterministic data preparation, 16 states, 33 KBA observations, four bands, and strict TypeScript validation. |
| `npm run build` | PASS | Root-base Vite production build; only the existing non-blocking chunk-size warning remains. |
| `VITE_BASE_PATH=/germany-ev-charging-analytics/ npm run build` | PASS | Pages-base Vite production build with base-prefixed script, stylesheet and icon URLs. |
| Workflow YAML parse | PASS | Ruby YAML parser accepted `.github/workflows/deploy-pages.yml`. |
| `git diff --check` | PASS | No whitespace errors in the current diff. |

## GitHub Pages workflow audit

The local `.github/workflows/deploy-pages.yml` was inspected and changed by one
line only:

- `workflow_dispatch` remains the only trigger; there is no ordinary `push` or
  `pull_request` deployment.
- `contents: read`, `pages: write` and `id-token: write` remain present.
- Node.js 22, `web/package-lock.json`, `npm ci`, `npm run check`,
  `VITE_BASE_PATH=/germany-ev-charging-analytics/`, `npm run build`,
  `web/dist` upload, and the Pages deployment action remain unchanged.
- The stale `test -s dist/assets/ev-charging-hero.png` assertion was removed;
  the hero was removed from the active artifact in Batch 25.1.
- Current tracked exports under `data/exports/dashboard/`, local GeoJSON, JSON
  artifact and seven branding files exist at the paths the workflow expects.
- Static scans of generated/public files found no credential-pattern matches or
  absolute personal paths. Local CI-equivalent commands passed; GitHub CI
  execution remains pending because the workflow has not been pushed or
  dispatched.

The clean-clone root and project-base builds contained no hero file. The
project-base `index.html` used `/germany-ev-charging-analytics/` for its script,
stylesheet, favicon and runtime asset URLs. No deployment was dispatched.

## Routes and assets

The clean-clone root preview and project-base preview both returned HTTP 200 for
`#national`, `#geographic`, `#urban-rural`, and `#fleet-charging`. They also
returned HTTP 200 for `dashboard.json`, `germany-states.geo.json`,
`favicon.ico`, and the tracked icon assets. The route checks exercise the shared
static shell and hash contract; Batch 27's native Chrome evidence remains the
detailed interaction evidence. No GitHub Pages URL was tested successfully.

The Batch 28 change set made no dashboard design, KPI transformation,
source-data, branding, dependency or history change. Source/reference dates
and validated KPI figures remain unchanged. Separate concurrent Report 04
application/test changes are present but are not part of this release audit.

Static documentation validation excluded vendored `web/node_modules/` files and
checked 89 repository Markdown files plus 468 local links: 0 broken links.
The selected Batch 28 diff also passes `git diff --check`; it contains no
application, data, dependency or generated-artifact path. The separate
concurrent Report 04 paths listed above were excluded from the scope check and
commit.

## Publication decision register

| Item | Classification | Current evidence | Required action / release effect |
|---|---|---|---|
| Five historical local-path exposures | Blocking publication | Five reachable commits contain publication-sensitive local/private paths; no credentials or tokens were found. | Owner must decide whether to accept the exposure or approve the backup-first isolated history rewrite. Do not rewrite history without approval. |
| Derived-data redistribution and attribution | External verification required | BNetzA CC BY 4.0, KBA DL-DE/by-2.0 and local BBSR/map attribution evidence are documented; exact derived extracts, identifiers, coordinates and screenshots remain unconfirmed. | Verify the exact release asset set and source notices with the owner/legal reviewer before publication. |
| Branding rights | Owner decision required | The photographic hero is removed; the exact-recolor icon set is owner-supplied, but its redistribution terms are not independently established. | Owner must approve the icon set and any retained screenshots, or remove/relicense them. |
| Dependency advisories | Blocking publication | Fresh clean-clone audit found one moderate direct ECharts advisory and one high direct Vite advisory. | Owner must approve safe upgrades or an explicit risk decision; do not run forced remediation automatically. |
| Workflow correction approval | Owner decision required | Removing the obsolete hero-file guard is a one-line, statically parsed local correction; no trigger, permission, path or source-data step changed. | Owner must approve the workflow diff before it is pushed or dispatched. |
| GitHub Pages activation | Blocking publication | The candidate Pages URL returned HTTP 404 on 2026-11-04; no workflow was dispatched. | Owner must confirm Pages/environment settings, approve the push, then manually dispatch and test all four routes. |

## Remaining blockers and owner actions

1. Review the clean-clone validation and decide how to remediate or accept the
   two direct npm advisories.
2. Review and approve the workflow-only stale-guard correction.
3. Decide whether to rewrite the five historical path exposures, following the
   backup-first plan above.
4. Approve BNetzA, KBA, BBSR, map, derived-extract, coordinate, screenshot and
   owner-supplied brand redistribution terms.
5. Confirm MIT intent, GitHub Pages settings/environment and the four-report
   local release artifact.
6. Review the final staged paths in GitHub Desktop, then push only after the
   app/documentation state is coherent. Dispatch Pages manually only after all
   approvals and CI checks pass.

`GitHub Desktop → Push origin` is not safe yet. No remote action, upload or
deployment was performed by Batch 28.

## Documentation and commit

Updated active documents include the root and web READMEs, project status,
changelog, roadmap, setup/reproducibility/user guidance, architecture/design/
methodology/data-dictionary/KPI/publication guides, attribution/license notes,
release checklists, and this report. The private Persian KPI reference was
updated outside Git and remains outside the repository. No application, design,
asset, source-data, DuckDB, dependency or lockfile path authored by Batch 28 is
part of its change set. The concurrent Report 04 paths remain outside the
Batch 28 commit. The final local documentation-plus-workflow commit is
reported in the handoff; no remote action was performed.
