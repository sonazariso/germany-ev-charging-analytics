# Batch 38 — sanitized public release preparation

Date: 2026-11-05
Result: `RELEASE_NO_GO`

This report records the Batch 38 release-candidate work requested in
`prompts/38.md` *(KEEP_LOCAL_AND_USE_TEXT_REFERENCE: ignored local prompt; not proposed for publication.)*. No GitHub push, Pages dispatch, upload,
deployment, new remote, force push, or history rewrite was performed.

## Decision boundary

The approved dashboard appearance and four report routes are preserved. The
34 audited screenshots are excluded. The seven active branding files remain
unchanged in the working repository, but none is copied into the independent
candidate: the four directly used files lack exact publication evidence, and
the three unused sizes are excluded after the runtime/workflow review. The
candidate is therefore a sanitized, history-free **blocked** snapshot rather
than a publishable artifact.

The owner’s Batch 38 declaration is recorded as follows: the dashboard logo
and branding images were created by the owner using AI generation tools. This
is provenance context, not legal clearance. The repository contains no exact
generating-tool/account/session record, terms snapshot for the generation
date, model/output-rights record, or explicit permission tied to the exact
file hashes. No silent replacement was made.

## Phase 1 — responsive application commit

The two unstaged paths were checked against the approved Batch 35 patch:

- `web/src/pages/UrbanRuralView.tsx`
- `web/src/styles.css`

The diff matched the approved narrow-viewport chart-label, legend, table-cue,
and horizontal-scroll changes. The following checks passed before committing:

```text
npm run check                                             PASS
VITE_BASE_PATH=/germany-ev-charging-analytics/ npm run build  PASS
```

The build transformed 2,143 modules and emitted the existing large-chunk
advisory for the approximately 903 kB JavaScript bundle. No data values,
dates, KPIs, analytic semantics, design system, dependency version, or Pages
workflow was changed in this phase. The application-only commit is:

```text
405fccae07e7be77aae9b799dc20d83c84ee58a0
fix: improve urban-rural mobile responsiveness
```

The local `main` branch was 21 commits ahead of `origin/main` before this
documentation commit; the remote remains at
`1d63919bcf0abba381449a126d7c7974d4e9c8c1`. The existing outgoing history
still contains the historical asset exposure identified in Batches 36–37, so
the current history is not a safe public push target.

## Phase 2 — visual asset and AI provenance review

The 41-file Batch 36–37 inventory reconciles as follows:

| Asset class | Inventory | Included in candidate | Batch 38 decision |
| --- | ---: | ---: | --- |
| Audited visual-QA screenshots | 34 | 0 | Exclude all |
| Direct runtime branding files: `favicon.ico`, `icon-32.png`, `icon-64.png`, `icon-180.png` | 4 | 0 | Withhold pending exact rights evidence |
| Unreferenced branding files: `icon-192.png`, `icon-512.png`, `icon-1024.png` | 3 | 0 | Exclude after dependency review |
| Total audited visual assets | 41 | 0 | No audited visual asset is in the candidate |

The four direct files are referenced by `web/index.html` and
`web/src/App.tsx`. The three excluded variants have no runtime reference and
are not checked by the candidate workflow. The original repository’s current
workflow still checks all seven; it was not changed as part of the application
commit. The candidate workflow is a separately prepared four-file guard and
will remain blocked until the direct files are cleared and added.

Visual inspection of the four direct files found no apparent third-party
logos, trademarks, watermarks, embedded text, or visible restriction notices.
That observation does not establish rights. Existing records establish only
byte identity with the owner-supplied publish-kit archive and a general Adobe
terms reference; they do not identify the exact generating tool, account,
terms, prompt/reference inputs, or third-party elements used for these files.
The missing evidence is therefore explicitly `OWNER_REVIEW_REQUIRED` rather
than cleared on the basis of AI generation.

The 34 screenshot paths and the seven exact branding hashes remain in the
full Batch 36–37 reports; none was deleted or replaced in this batch.

## Phase 3 — independent sanitized snapshot

The candidate directory is outside the Git working tree:

```text
../germany-ev-charging-analytics-release-candidate-20261105
```

It contains 42 files:

- six root license/status files (`README.md`, `ATTRIBUTION.md`,
  `SNAPSHOT_STATUS.md`, `LICENSE`, `SECURITY.md`, `CONTRIBUTING.md`);
- one manual Pages workflow with only the four direct runtime branding guards;
- eight minimal dashboard export/manifest files;
- five web package/config files;
- three public runtime data files;
- two validation/preparation scripts; and
- 17 React/TypeScript source files.

The inventory scan found zero image files, zero screenshot-named files, zero
branding paths, zero `.git` directories, zero `node_modules` directories, and
zero generated `dist` directories. No raw workbooks, private reference files,
local machine paths, secrets, or historical reports were copied. The candidate
contains only the minimal source-derived extracts needed for deterministic
dashboard preparation; the exact derived-data/map release inventory remains a
separate approval gate.

The candidate was installed and built in isolation:

```text
npm ci                                                    PASS
npm run check                                             PASS
VITE_BASE_PATH=/germany-ev-charging-analytics/ npm run build  PASS
```

The generated candidate artifact contained the HTML, JavaScript, CSS, data,
and map files, but no branding directory. The four candidate workflow asset
checks consequently report the expected missing files. The candidate must
not be published until that guard passes after rights-cleared assets are
added.

## Phase 4 — source and attribution review

The release notices are preserved in the candidate’s `ATTRIBUTION.md` and
`web/public/data/geo-attribution.md`. The outcome is:

| Source/material | Review outcome |
| --- | --- |
| BNetzA charging register | Official notice supports CC BY 4.0 reuse with `bundesnetzagentur.de` attribution. The candidate preserves the date and notice boundary. |
| KBA FZ 27 | GovData identifies the KBA vehicle-stock dataset. DL-DE/by-2.0 allows copying, processing, combining, and transmission subject to provider/license/dataset-URI/changed-data source-note requirements. Exact derived release approval remains open. |
| BBSR geography | Local manifest/workbook usage evidence and attribution are preserved. The official BBSR reference page returned HTTP 503 during the Batch 38 external recheck, so external re-verification and exact derived-extract approval remain open. |
| State GeoJSON | Local attribution records the DeutschlandGeoJSON path, GIS-DATA/DIVA-GIS credit, Unlicense, WGS84 coverage, and local SHA-256. Final approval of the exact copied geometry remains part of the owner/legal inventory review. |
| AI branding and screenshots | Not covered automatically by any source-data license; excluded from the candidate pending exact evidence. |

The dashboard JSON, source dates, state scope, KPIs, and analytical semantics
were not changed. Source licenses were not treated as blanket permission for
branding, screenshots, coordinates, or every derived presentation artifact.

## Phase 5 — validation evidence

- `npm run check`: PASS on the source repository and the isolated candidate.
- Pages-base build: PASS on the source repository and the isolated candidate.
- Current local path-aware preview on `0.0.0.0:4181`: base HTML, bundled JS/CSS,
  `dashboard.json`, 16-state GeoJSON, geo-attribution, and all seven current
  branding files returned HTTP 200. The root `/favicon.ico` returned 404 by
  design because the app uses `branding/favicon.ico`.
- JSON validation: dashboard parsed with the expected top-level sections;
  GeoJSON parsed as a `FeatureCollection` with 16 features.
- Browser routes: Chrome rendered `#national`, `#geographic`,
  `#urban-rural`, and `#fleet-charging`, including charts, map, tables,
  source dates, navigation, and attribution.
- Mobile emulation: at 390px, document, body, and viewport widths were all
  390px. The Report 03 table container was 346px wide with an 831px table;
  its maximum horizontal scroll reached 485px, making the right-hand columns
  reachable without page-level overflow. A category toggle changed the
  highlighted view and exposed the clear-selection control.
- Browser console: after clearing/reloading, no application exception or
  failed runtime request was identified. Chrome’s All levels view showed the
  four existing ECharts 5.6.0 non-passive `mousewheel`/`wheel` listener
  `[Violation]` advisories. These are non-blocking warnings under the owner’s
  decision to keep `echarts@5.6.0` until the review boundary on 2026-12-04;
  no upgrade was made. A transient syntax error from an injected manual QA
  measurement was cleared and is not an application error.
- Local network check: `127.0.0.1:4181` returned HTTP 200; the Mac’s own
  hairpin request to `192.168.178.67:4181` did not return a usable response.
  This does not invalidate the owner-confirmed Batch 35 iPhone QA, but it does
  mean no new LAN-phone session is claimed here.
- GitHub Pages/CI: no push, workflow dispatch, deployment, live URL, or public
  four-route verification was performed.

## Remaining actions before publication

1. Record the exact AI generating service/tool, owner account and applicable
   terms for the generation date, and explicit owner permission for the four
   direct file hashes; otherwise provide rights-cleared replacements while
   preserving the approved appearance.
2. Add those four cleared files to the sanitized snapshot, run the four-file
   artifact guard, rebuild, and repeat the HTTP/browser/mobile/console checks.
3. Obtain final owner/legal approval for the exact derived CSV/JSON/map and
   coordinate inventory, including the BBSR page-availability caveat and all
   required source notes.
4. Select the sanitized snapshot as the public repository (recommended), or
   authorize a separate backup-first history-cleanup project. Do not push the
   existing outgoing history by default.
5. Revisit the accepted ECharts 5.6.0 risk before 2026-12-04; do not upgrade
   before the agreed review unless separately authorized and re-QA’d.
6. After all gates clear, the owner must approve repository/Pages settings,
   push, manual dispatch, and the live four-route verification.

## Final recommendation

`RELEASE_NO_GO`. The technical source/build checks pass and the sanitized
candidate is prepared, but exact branding rights, exact source-derived release
approval, and a safe public-history/publication decision remain material
blockers.
