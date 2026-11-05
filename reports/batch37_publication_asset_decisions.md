# Batch 37 — Publication Asset Owner Decision Package

Date: 2026-11-05
Result: `RELEASE_NO_GO`

## Executive summary

Batch 36 established the exact inventory and conservative rights status. Batch
37 converts that evidence into owner decisions without repeating the full
asset audit.

- The current inventory contains 34 dashboard screenshots and seven branding
  files. No file in that inventory has sufficient exact-file rights evidence
  for an automatic `KEEP WITH EVIDENCE` decision.
- All 34 screenshots can be excluded without changing the approved dashboard:
  they are historical QA evidence, not runtime inputs, and are not in
  `web/dist`.
- The four directly referenced branding files affect the header/browser
  identity and require owner permission or cleared replacements to preserve
  the approved public presentation. The three high-resolution variants are
  not directly referenced by the current runtime and can be excluded after a
  separate workflow/asset-guard review.
- The 19 outgoing commits contain additional history-only binaries that are
  no longer in the current tree: the former photographic hero and former
  source icon. A new deletion commit would not remove those blobs from the
  history that a push would publish.
- The two unstaged Batch 35 source files remain untouched. They need a
  separate validation and application commit; this batch does not stage or
  commit them.

The recommended safe path is a new sanitized public snapshot/repository or an
owner-approved backup-first isolated history cleanup. Pushing the existing
19-commit history is not safe while the listed current and history-only assets
remain unverified.

## Asset grouping

The groups below are intentionally conservative and disjoint by current file
path:

| Group | Files | Assessment |
|---|---:|---|
| Original assets created specifically for this project, with available evidence | 0 | No file can be placed here on current evidence. The branding package has owner-supplied byte-provenance evidence, but not creator or redistribution evidence. |
| Screenshots of the project’s own dashboards | 34 | Local QA captures of this dashboard. The capture process is documented, but embedded source-derived values, map geometry, and branding are not cleared for redistribution. |
| Third-party or source-derived assets | 0 | No current member of the 41-file inventory is a standalone data/map/source asset. Source-derived content is embedded in screenshots; branding provenance remains unresolved. |
| Assets with unknown provenance | 7 | Exact files were byte-matched to the owner-supplied publish kit, but the original creator, account terms, and redistribution permission are not established. |

The source-term records for BNetzA, KBA, BBSR, and GeoJSON remain relevant to
the visible content, but none of those records is a blanket license for a
screenshot or owner-supplied icon file.

## Complete owner decision table

`KEEP WITH EVIDENCE` means the owner has supplied exact permission and the
required attribution record. `REPLACE` means use a cleared equivalent in a
separate approved implementation change. `EXCLUDE` means the file can be left
out without changing the approved dashboard presentation. `OWNER DECISION
REQUIRED` means publication must stop until the owner chooses and documents a
permitted path.

The Batch 36 report remains the checksum and detailed rights evidence record;
this table is the decision layer.

| Group | File path | Short description | Provenance evidence | Website usage | In outgoing history | Proposed action | Exact evidence still required |
|---|---|---|---|---|---|---|---|
| Dashboard screenshot | `reports/batch24_1_visual_qa/geographic_1440x900.png` | Batch 24.1 Geographic View PNG QA capture | [Batch 24.1 report](../reports/batch24_1_final_ui_polish.md), S24.1 capture method | Not referenced; not in Pages artifact | Yes, added by `121554c`; absent from `origin/main` | `EXCLUDE` | If retained: owner approval for this exact capture, capture/source record, and clearance for visible data/map/brand content |
| Dashboard screenshot | `reports/batch24_1_visual_qa/geographic_1920x1080.png` | Batch 24.1 Geographic View PNG QA capture | [Batch 24.1 report](../reports/batch24_1_final_ui_polish.md), S24.1 capture method | Not referenced; not in Pages artifact | Yes, added by `121554c`; absent from `origin/main` | `EXCLUDE` | Same exact-capture, visible-content, and owner approval record as above |
| Dashboard screenshot | `reports/batch24_1_visual_qa/national_1440x900.png` | Batch 24.1 National Summary PNG QA capture | [Batch 24.1 report](../reports/batch24_1_final_ui_polish.md), S24.1 capture method | Not referenced; not in Pages artifact | Yes, added by `121554c`; absent from `origin/main` | `EXCLUDE` | Same exact-capture, visible-content, and owner approval record as above |
| Dashboard screenshot | `reports/batch24_1_visual_qa/national_1920x1080.png` | Batch 24.1 National Summary PNG QA capture | [Batch 24.1 report](../reports/batch24_1_final_ui_polish.md), S24.1 capture method | Not referenced; not in Pages artifact | Yes, added by `121554c`; absent from `origin/main` | `EXCLUDE` | Same exact-capture, visible-content, and owner approval record as above |
| Dashboard screenshot | `reports/batch24_visual_qa/geographic_1440x900.png` | Batch 24 Geographic View PNG QA capture | [Batch 24 report](../reports/batch24_web_visual_refinement.md), S24 capture method | Not referenced; not in Pages artifact | Yes, added by `6a66c10`; absent from `origin/main` | `EXCLUDE` | If retained: owner approval for exact capture plus visible source/data/map/brand clearance |
| Dashboard screenshot | `reports/batch24_visual_qa/geographic_1920x1080.png` | Batch 24 Geographic View PNG QA capture | [Batch 24 report](../reports/batch24_web_visual_refinement.md), S24 capture method | Not referenced; not in Pages artifact | Yes, added by `6a66c10`; absent from `origin/main` | `EXCLUDE` | Same exact-capture and visible-content clearance record |
| Dashboard screenshot | `reports/batch24_visual_qa/geographic_2560x1600.png` | Batch 24 Geographic View PNG QA capture | [Batch 24 report](../reports/batch24_web_visual_refinement.md), S24 capture method | Not referenced; not in Pages artifact | Yes, added by `6a66c10`; absent from `origin/main` | `EXCLUDE` | Same exact-capture and visible-content clearance record |
| Dashboard screenshot | `reports/batch24_visual_qa/geographic_lower_sticky_100pct.jpg` | Batch 24 Geographic lower-scroll JPEG capture | [Batch 24 report](../reports/batch24_web_visual_refinement.md), native Chrome capture | Not referenced; not in Pages artifact | Yes, added by `6a66c10`; absent from `origin/main` | `EXCLUDE` | Same exact-capture and visible-content clearance record |
| Dashboard screenshot | `reports/batch24_visual_qa/geographic_top_100pct.jpg` | Batch 24 Geographic top-scroll JPEG capture | [Batch 24 report](../reports/batch24_web_visual_refinement.md), native Chrome capture | Not referenced; not in Pages artifact | Yes, added by `6a66c10`; absent from `origin/main` | `EXCLUDE` | Same exact-capture and visible-content clearance record |
| Dashboard screenshot | `reports/batch24_visual_qa/national_1440x900.png` | Batch 24 National Summary PNG QA capture | [Batch 24 report](../reports/batch24_web_visual_refinement.md), S24 capture method | Not referenced; not in Pages artifact | Yes, added by `6a66c10`; absent from `origin/main` | `EXCLUDE` | Same exact-capture and visible-content clearance record |
| Dashboard screenshot | `reports/batch24_visual_qa/national_1920x1080.png` | Batch 24 National Summary PNG QA capture | [Batch 24 report](../reports/batch24_web_visual_refinement.md), S24 capture method | Not referenced; not in Pages artifact | Yes, added by `6a66c10`; absent from `origin/main` | `EXCLUDE` | Same exact-capture and visible-content clearance record |
| Dashboard screenshot | `reports/batch24_visual_qa/national_2560x1600.png` | Batch 24 National Summary PNG QA capture | [Batch 24 report](../reports/batch24_web_visual_refinement.md), S24 capture method | Not referenced; not in Pages artifact | Yes, added by `6a66c10`; absent from `origin/main` | `EXCLUDE` | Same exact-capture and visible-content clearance record |
| Dashboard screenshot | `reports/batch24_visual_qa/national_lower_sticky_100pct.jpg` | Batch 24 National lower-scroll JPEG capture | [Batch 24 report](../reports/batch24_web_visual_refinement.md), native Chrome capture | Not referenced; not in Pages artifact | Yes, added by `6a66c10`; absent from `origin/main` | `EXCLUDE` | Same exact-capture and visible-content clearance record |
| Dashboard screenshot | `reports/batch24_visual_qa/national_top_100pct.jpg` | Batch 24 National top-scroll JPEG capture | [Batch 24 report](../reports/batch24_web_visual_refinement.md), native Chrome capture | Not referenced; not in Pages artifact | Yes, added by `6a66c10`; absent from `origin/main` | `EXCLUDE` | Same exact-capture and visible-content clearance record |
| Dashboard screenshot | `reports/batch25_visual_qa/urban_rural_1440x900.png` | Batch 25 Urban/Rural PNG QA capture | [Batch 25 report](../reports/batch25_urban_rural_dashboard_validation.md), S25 capture method | Not referenced; not in Pages artifact | Yes, added by `cb7831a`; absent from `origin/main` | `EXCLUDE` | If retained: owner approval for exact capture plus BBSR/data/brand visible-content clearance |
| Dashboard screenshot | `reports/batch25_visual_qa/urban_rural_1920x1080.png` | Batch 25 Urban/Rural PNG QA capture | [Batch 25 report](../reports/batch25_urban_rural_dashboard_validation.md), S25 capture method | Not referenced; not in Pages artifact | Yes, added by `cb7831a`; absent from `origin/main` | `EXCLUDE` | Same exact-capture and visible-content clearance record |
| Dashboard screenshot | `reports/batch25_1_visual_qa/after/geographic_1440x900.png` | Batch 25.1 after-layout Geographic PNG | [Batch 25.1 report](../reports/batch25_1_visual_qa.md), S25.1 capture method | Not referenced; not in Pages artifact | Yes, added by `9ac5eb3`; absent from `origin/main` | `EXCLUDE` | If retained: owner approval for exact capture and visible source/data/map/brand clearance |
| Dashboard screenshot | `reports/batch25_1_visual_qa/after/geographic_1920x1080.png` | Batch 25.1 after-layout Geographic PNG | [Batch 25.1 report](../reports/batch25_1_visual_qa.md), S25.1 capture method | Not referenced; not in Pages artifact | Yes, added by `9ac5eb3`; absent from `origin/main` | `EXCLUDE` | Same exact-capture and visible-content clearance record |
| Dashboard screenshot | `reports/batch25_1_visual_qa/after/geographic_2560x1600.png` | Batch 25.1 after-layout Geographic PNG | [Batch 25.1 report](../reports/batch25_1_visual_qa.md), S25.1 capture method | Not referenced; not in Pages artifact | Yes, added by `9ac5eb3`; absent from `origin/main` | `EXCLUDE` | Same exact-capture and visible-content clearance record |
| Dashboard screenshot | `reports/batch25_1_visual_qa/after/national_1440x900.png` | Batch 25.1 after-layout National PNG | [Batch 25.1 report](../reports/batch25_1_visual_qa.md), S25.1 capture method | Not referenced; not in Pages artifact | Yes, added by `9ac5eb3`; absent from `origin/main` | `EXCLUDE` | Same exact-capture and visible-content clearance record |
| Dashboard screenshot | `reports/batch25_1_visual_qa/after/national_1920x1080.png` | Batch 25.1 after-layout National PNG | [Batch 25.1 report](../reports/batch25_1_visual_qa.md), S25.1 capture method | Not referenced; not in Pages artifact | Yes, added by `9ac5eb3`; absent from `origin/main` | `EXCLUDE` | Same exact-capture and visible-content clearance record |
| Dashboard screenshot | `reports/batch25_1_visual_qa/after/national_2560x1600.png` | Batch 25.1 after-layout National PNG | [Batch 25.1 report](../reports/batch25_1_visual_qa.md), S25.1 capture method | Not referenced; not in Pages artifact | Yes, added by `9ac5eb3`; absent from `origin/main` | `EXCLUDE` | Same exact-capture and visible-content clearance record |
| Dashboard screenshot | `reports/batch25_1_visual_qa/after/urban-rural_1440x900.png` | Batch 25.1 after-layout Urban/Rural PNG | [Batch 25.1 report](../reports/batch25_1_visual_qa.md), S25.1 capture method | Not referenced; not in Pages artifact | Yes, added by `9ac5eb3`; absent from `origin/main` | `EXCLUDE` | If retained: owner approval for exact capture plus BBSR/data/brand visible-content clearance |
| Dashboard screenshot | `reports/batch25_1_visual_qa/after/urban-rural_1920x1080.png` | Batch 25.1 after-layout Urban/Rural PNG | [Batch 25.1 report](../reports/batch25_1_visual_qa.md), S25.1 capture method | Not referenced; not in Pages artifact | Yes, added by `9ac5eb3`; absent from `origin/main` | `EXCLUDE` | Same exact-capture and visible-content clearance record |
| Dashboard screenshot | `reports/batch25_1_visual_qa/after/urban-rural_2560x1600.png` | Batch 25.1 after-layout Urban/Rural PNG | [Batch 25.1 report](../reports/batch25_1_visual_qa.md), S25.1 capture method | Not referenced; not in Pages artifact | Yes, added by `9ac5eb3`; absent from `origin/main` | `EXCLUDE` | Same exact-capture and visible-content clearance record |
| Dashboard screenshot | `reports/batch25_1_visual_qa/before/geographic_1440x900.png` | Batch 25.1 before-layout Geographic PNG | [Batch 25.1 report](../reports/batch25_1_visual_qa.md), S25.1 capture method | Not referenced; not in Pages artifact | Yes, added by `9ac5eb3`; absent from `origin/main` | `EXCLUDE` | If retained: owner approval for exact capture and visible source/data/map/brand clearance |
| Dashboard screenshot | `reports/batch25_1_visual_qa/before/geographic_1920x1080.png` | Batch 25.1 before-layout Geographic PNG | [Batch 25.1 report](../reports/batch25_1_visual_qa.md), S25.1 capture method | Not referenced; not in Pages artifact | Yes, added by `9ac5eb3`; absent from `origin/main` | `EXCLUDE` | Same exact-capture and visible-content clearance record |
| Dashboard screenshot | `reports/batch25_1_visual_qa/before/geographic_2560x1600.png` | Batch 25.1 before-layout Geographic PNG | [Batch 25.1 report](../reports/batch25_1_visual_qa.md), S25.1 capture method | Not referenced; not in Pages artifact | Yes, added by `9ac5eb3`; absent from `origin/main` | `EXCLUDE` | Same exact-capture and visible-content clearance record |
| Dashboard screenshot | `reports/batch25_1_visual_qa/before/national_1440x900.png` | Batch 25.1 before-layout National PNG | [Batch 25.1 report](../reports/batch25_1_visual_qa.md), S25.1 capture method | Not referenced; not in Pages artifact | Yes, added by `9ac5eb3`; absent from `origin/main` | `EXCLUDE` | Same exact-capture and visible-content clearance record |
| Dashboard screenshot | `reports/batch25_1_visual_qa/before/national_1920x1080.png` | Batch 25.1 before-layout National PNG | [Batch 25.1 report](../reports/batch25_1_visual_qa.md), S25.1 capture method | Not referenced; not in Pages artifact | Yes, added by `9ac5eb3`; absent from `origin/main` | `EXCLUDE` | Same exact-capture and visible-content clearance record |
| Dashboard screenshot | `reports/batch25_1_visual_qa/before/national_2560x1600.png` | Batch 25.1 before-layout National PNG | [Batch 25.1 report](../reports/batch25_1_visual_qa.md), S25.1 capture method | Not referenced; not in Pages artifact | Yes, added by `9ac5eb3`; absent from `origin/main` | `EXCLUDE` | Same exact-capture and visible-content clearance record |
| Dashboard screenshot | `reports/batch25_1_visual_qa/before/urban-rural_1440x900.png` | Batch 25.1 before-layout Urban/Rural PNG | [Batch 25.1 report](../reports/batch25_1_visual_qa.md), S25.1 capture method | Not referenced; not in Pages artifact | Yes, added by `9ac5eb3`; absent from `origin/main` | `EXCLUDE` | If retained: owner approval for exact capture plus BBSR/data/brand visible-content clearance |
| Dashboard screenshot | `reports/batch25_1_visual_qa/before/urban-rural_1920x1080.png` | Batch 25.1 before-layout Urban/Rural PNG | [Batch 25.1 report](../reports/batch25_1_visual_qa.md), S25.1 capture method | Not referenced; not in Pages artifact | Yes, added by `9ac5eb3`; absent from `origin/main` | `EXCLUDE` | Same exact-capture and visible-content clearance record |
| Dashboard screenshot | `reports/batch25_1_visual_qa/before/urban-rural_2560x1600.png` | Batch 25.1 before-layout Urban/Rural PNG | [Batch 25.1 report](../reports/batch25_1_visual_qa.md), S25.1 capture method | Not referenced; not in Pages artifact | Yes, added by `9ac5eb3`; absent from `origin/main` | `EXCLUDE` | Same exact-capture and visible-content clearance record |
| Branding candidate | `web/public/branding/favicon.ico` | Browser favicon | Owner-supplied publish-kit byte match documented in [Batch 25 migration report](../reports/batch25_web_only_migration_validation.md); creator/terms unresolved | Directly linked by `web/index.html`; in Pages artifact | Yes, added by `4d2b2f5`; absent from `origin/main` | `OWNER DECISION REQUIRED` | Owner/account/source identity, permission to redistribute this exact file, and required attribution; otherwise a cleared replacement |
| Branding candidate | `web/public/branding/icon-32.png` | Small browser icon | Owner-supplied publish-kit byte match; creator/terms unresolved | Directly linked by `web/index.html`; in Pages artifact | Yes, added by `4d2b2f5`; absent from `origin/main` | `OWNER DECISION REQUIRED` | Same exact-file permission/source record, or cleared replacement |
| Branding candidate | `web/public/branding/icon-64.png` | Header brand mark | Owner-supplied publish-kit byte match; creator/terms unresolved | Directly used by `web/src/App.tsx`; in Pages artifact | Yes, added by `4d2b2f5`; absent from `origin/main` | `OWNER DECISION REQUIRED` | Owner/account/source permission for the exact mark and attribution, or a cleared replacement preserving the approved header treatment |
| Branding candidate | `web/public/branding/icon-180.png` | Apple touch icon | Owner-supplied publish-kit byte match; creator/terms unresolved | Directly linked by `web/index.html`; in Pages artifact | Yes, added by `4d2b2f5`; absent from `origin/main` | `OWNER DECISION REQUIRED` | Same exact-file permission/source record, or cleared replacement |
| Branding candidate | `web/public/branding/icon-192.png` | Retained 192px icon | Owner-supplied publish-kit byte match; creator/terms unresolved | No direct runtime reference found; copied/guarded in Pages artifact | Yes, added by `4d2b2f5`; absent from `origin/main` | `EXCLUDE` | Confirm no approved PWA/manifest requirement; a separate workflow guard update is required if excluded |
| Branding candidate | `web/public/branding/icon-512.png` | Retained 512px icon | Owner-supplied publish-kit byte match; creator/terms unresolved | No direct runtime reference found; copied/guarded in Pages artifact | Yes, added by `4d2b2f5`; absent from `origin/main` | `EXCLUDE` | Confirm no deployment/manifest requirement; update the artifact guard separately if excluded |
| Branding candidate | `web/public/branding/icon-1024.png` | Canonical high-resolution icon | Owner-supplied publish-kit byte match; creator/terms unresolved | No direct runtime reference found; copied/guarded in Pages artifact | Yes, added by `4d2b2f5`; absent from `origin/main` | `EXCLUDE` | Confirm no approved high-resolution asset requirement; update the artifact guard separately if excluded |

### What can be excluded without changing the dashboard

- All 34 screenshots can be excluded from a release snapshot without changing
  runtime code, data, KPIs, routes, charts, or the approved dashboard design.
- The 192px, 512px, and 1024px branding variants have no direct runtime
  reference in the current source and can be excluded from a release artifact
  after a separate workflow/asset-guard review. They are not to be removed in
  this batch.
- The history-only hero and former source icon are not used by the current
  dashboard and can be omitted from a sanitized publication history, but a
  normal deletion commit cannot remove their old blobs.

### What requires permission or replacement to preserve the approved design

- `web/public/branding/icon-64.png` is the header mark. Keep it only with
  exact permission/attribution or replace it with a cleared equivalent.
- `favicon.ico`, `icon-32.png`, and `icon-180.png` are browser identity assets.
  They do not change chart semantics, but keeping the approved brand identity
  requires exact permission or cleared equivalents.
- Any screenshot retained as public evidence requires exact capture/source/
  brand clearance; exclusion is the safe default.

## 19-commit history exposure

The 19-commit count below is the pre-Batch37 documentation baseline: it is
the local asset-bearing history ahead of `origin/main` before this report and
the Batch37 documentation updates. The final Batch37 documentation commit is
documentation-only and does not add an asset or change the exposure analysis.

The current public `origin/main` tree contains one image-like path:
`web/public/favicon.svg`. It contains none of the 34 screenshots, none of the
seven current branding files, and none of the former hero/icon binaries.

| History path | Outgoing lifecycle | Current public remote? | Effect of pushing the existing history |
|---|---|---|---|
| `reports/batch24*_visual_qa/*`, `reports/batch25*_visual_qa/*` (34 files) | Added in `6a66c10`, `121554c`, `cb7831a`, and `9ac5eb3`; retained at `HEAD` | No | Newly public in GitHub history and browsable tree; not in Pages artifact |
| `web/public/branding/favicon.ico` and six PNGs | Added in `4d2b2f5`; retained at `HEAD` | No | Newly public in GitHub history, current tree, and future Pages artifact |
| `web/public/assets/ev-charging-hero.png` | Added in `bfd6983`; deleted in `9ac5eb3` | No | History-only blob would become newly public; current dashboard does not use it |
| `web/public/assets/ev-charging-icon.png` | Added in `bfd6983`; deleted in `4d2b2f5` | No | History-only blob would become newly public; current dashboard does not use it |
| `web/public/favicon.svg` | Present on remote; deleted in `4d2b2f5` | Yes | Not a newly public asset; the outgoing change removes it from the future tree |

The current tree’s deletion of the hero and former icon is not sufficient to
clear their history. The same principle applies if a future commit deletes
the 34 screenshots or replaces the seven branding files.

## Minimum decisions required for release

| Decision | Recommended default | Owner must explicitly decide |
|---|---|---|
| Public history strategy | Use a sanitized release snapshot/new public repository | Accept the existing 19-commit history, or authorize a separate backup-first isolated history cleanup/new repository |
| 34 screenshots | Exclude | Exclude all, or retain an exact approved list with capture/source/brand permissions |
| Four directly used brand files | Keep only with evidence; otherwise replace | Approve exact account/source terms and attribution, or authorize cleared replacements |
| Three unreferenced icon sizes | Exclude after guard review | Exclude them, or retain with the same rights evidence as the direct brand files |
| Two history-only binaries | Remove from sanitized public history | Accept their rights and exposure, or authorize history sanitization/new repository |
| Derived data/map/source notices | Owner/legal review | Approve exact BNetzA/KBA/BBSR/GeoJSON/coordinate/export inventory and notices; recheck the BBSR availability caveat |
| Batch 35 source commit | Separate reviewed application commit | Approve the validation results and commit the two source paths separately |
| Dependency boundary | Resolve before `2026-12-04` | Authorize ECharts 6.1.0 plus QA, or record a new explicit risk decision |
| Pages publication | Last step only | Approve Pages settings, push, manual dispatch, and live four-route verification |

## Required validation and commit sequence for the two Batch 35 source files

The current unstaged diff is exactly 76 changed lines across
`web/src/pages/UrbanRuralView.tsx` and `web/src/styles.css`. It adds a
`max-width: 520px` branch for Report 03 chart labels/margins/legend behavior
and the mobile BBSR table-scroll cue. It does not alter data, KPI formulas,
dependencies, or other routes.

Do not stage or commit these paths as part of Batch 37. The separate owner-led
application handoff should:

1. Freeze the two-file diff and confirm `git status`, `git diff`, and
   `git diff --check` show no unrelated path.
2. From `web/`, run `npm run check`, `npm run build`, and
   `VITE_BASE_PATH=/germany-ev-charging-analytics/ npm run build`.
3. Confirm the check/build did not change `web/public/data/dashboard.json`,
   source data, package manifests/lockfile, or any asset.
4. Re-run Report 03 browser checks at 390px and 400px, plus desktop: readable
   `Type 1`–`Type 4` labels, non-overlapping percentage/tick labels, full
   category names in selector/tooltips/table, horizontal table access, and no
   page-level overflow. Smoke all four routes and inspect the console.
5. Run `git diff --check` again, inspect the exact two-file diff, stage only
   those two explicit paths, review `git diff --cached`, and create a separate
   application commit. Do not include this decision package or any asset.
6. After the commit, verify the worktree, staged paths, generated-data
   fingerprint, and outgoing commit list before any release review.

Batch 35’s existing report records the prior validation and owner iPhone
confirmation, but the source files were intentionally left uncommitted; the
separate sequence above is the required release hygiene step.

## Recommended publication approach

1. Record the owner decisions above, defaulting to exclusion of all screenshots
   and the three unreferenced icon sizes.
2. Obtain exact permission for the four direct brand files or authorize
   cleared replacements. Keep the approved header treatment unchanged.
3. Complete the separate Batch 35 application validation/commit.
4. Publish from a sanitized snapshot/new repository, or execute a separately
   approved backup-first history cleanup. Do not push the existing history
   while the history-only hero/icon blobs and unverified assets remain.
5. Recheck the exact staged tree, source notices, dependency decision, Pages
   settings, CI, artifact, and four live routes before sharing a URL.

No alternative is implemented in Batch 37. No history rewrite, asset
deletion/replacement, application change, push, upload, dispatch, or
deployment was performed.

## Remaining blockers and final status

- Owner decision on the public-history strategy and the two history-only
  binaries.
- Exclusion or exact rights evidence for the 34 screenshots.
- Permission or cleared replacement for the four directly used branding files;
  decision on the three unreferenced variants.
- Exact source-derived data/map/coordinate release inventory and BBSR review.
- Separate validation and commit of the two Batch 35 application paths.
- ECharts decision before `2026-12-04`.
- Pages settings, CI, approved push, manual dispatch, deployment, and live
  route verification.

Final status: **NO-GO** for public GitHub/Pages publication.
