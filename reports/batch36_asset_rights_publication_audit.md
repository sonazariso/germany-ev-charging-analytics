# Batch 36 — Final Asset Rights and Publication Readiness Audit

Date: 2026-11-05
Result: `RELEASE_NO_GO`

## Scope and executive result

This batch performed a read-only release audit of the Git working tree,
outgoing local commits, the 34 retained visual-QA screenshots, the seven
active branding files, the existing dependency decision, source notices, and
the local GitHub Pages workflow. It did not change application source, data,
KPIs, dependencies, images, the approved dashboard design, Git history,
remote state, or deployment state.

The exact result is:

- The owner-confirmed Batch 35 commit
  `f925a892ed4e78859eeede727769240490aced70` was the pre-audit `HEAD` and
  remains an ancestor of the documentation commit.
- The worktree still contains exactly two unstaged Batch 35 application
  changes: `web/src/pages/UrbanRuralView.tsx` and `web/src/styles.css`.
  They remain deliberately uncommitted and are outside this audit commit.
- Before the Batch 36 documentation commits, local `main` was 16 commits ahead
  of the remote `origin/main`; the audit documentation commits are additional
  outgoing commits. A read-only `git ls-remote` check confirmed the remote at
  `1d63919bcf0abba381449a126d7c7974d4e9c8c1`; no fetch, push, or other remote
  mutation was performed.
- All 34 screenshots are tracked and already present in outgoing local
  commits, but no file-level redistribution permission or complete capture
  provenance record was found. They are not referenced by the runtime and are
  not in the Pages artifact. Their rights classification is `UNVERIFIED`.
- All seven branding files are tracked and already present in outgoing local
  commits. They are copied into the Pages artifact; four are directly used by
  the runtime and the remaining three are retained in the public asset set and
  guarded by the workflow. The supplied archive proves byte provenance, not
  redistribution rights. Their rights classification is `UNVERIFIED`.
- The existing dependency decision remains unchanged: Vite’s previous
  findings are remediated; the direct `echarts@5.6.0` moderate advisory
  remains accepted only through `2026-12-04` under the documented owner
  boundary. No dependency issue was changed or silently waived here.
- The local source notices and Pages workflow are documented and locally
  reviewable, but Pages settings, CI, push, dispatch, deployment, and a live
  four-route URL remain unverified.

The owner must resolve the exact screenshot and branding inventory, the
remaining source-derived release notices/approvals, the separate uncommitted
application change, and the Pages publication gates before a public release
can be called safe. No asset was deleted or replaced in Batch 36.

## Evidence basis and classification rule

The inventory below uses repository evidence from the Batch 24, 24.1, 25,
25.1, 28, 31, 32, 33, 34, and 35 reports; Git object history; runtime and
workflow references; SHA-256 checksums; and the current local files. The
external source-term review also checked the following current pages on
2026-11-05:

- [BNetzA Ladesäulenkarte usage notice](https://www.bundesnetzagentur.de/DE/Fachthemen/ElektrizitaetundGas/E-Mobilitaet/Ladesaeulenkarte/start.html), which states that the register data may be shared, reproduced, and edited under CC BY 4.0 with `bundesnetzagentur.de` attribution.
- [KBA FZ 27 GovData record](https://www.govdata.de/suche/daten/fz-27-2026-bestand-an-kraftfahrzeugen-und-kraftfahrzeuganhangern-nach-ausgewahlten-merkmalen-bu), which identifies the KBA dataset and Datenlizenz Deutschland – Namensnennung 2.0.
- [Datenlizenz Deutschland – Namensnennung – Version 2.0](https://www.govdata.de/dl-de/by-2-0), which permits copying, processing, combining, and transmission subject to the provider, license/link, dataset URI, and changed-data notice requirements where supplied.
- [BBSR reference-download page](https://www.bbsr.bund.de/BBSR/DE/forschung/raumbeobachtung/Raumabgrenzungen/downloads/download-referenzen.html), which returned HTTP 503 during this current external check. The local source manifest and preserved workbook usage sheet remain evidence, but this audit does not turn them into blanket publication approval.
- [deutschlandGeoJSON source README](https://github.com/isellsoap/deutschlandGeoJSON/blob/main/README.md) and [source license](https://github.com/isellsoap/deutschlandGeoJSON/blob/main/LICENSE.md), which record GIS-DATA credit and a public-domain/Unlicense dedication for that source repository.
- [Adobe General Terms](https://www.adobe.com/legal/terms.html), which distinguish user-owned content from Adobe-owned services and sample files. The repository contains no account record, source project, asset-specific license, or terms proving that the exact supplied icon files may be redistributed.

`VERIFIED` means that the cited evidence establishes the relevant permission or
fact for the exact item. `UNVERIFIED` means that no sufficiently specific
permission record was found; it is not a permission. `RESTRICTED` is reserved
for an explicit restriction found in the evidence. `NOT APPLICABLE` is used
only where a rights classification truly does not apply. No asset is
classified `RESTRICTED` in this audit because no explicit file-level
restriction was found; the absence of permission is recorded conservatively
as `UNVERIFIED`.

## 1. Git working-tree and outgoing-commit audit

### Current state

| Check | Result | Evidence |
|---|---|---|
| Current branch | `main` | `git status --porcelain=v2 --branch` |
| Local `HEAD` | `f925a892ed4e78859eeede727769240490aced70` | Exact object exists and is the owner-confirmed Batch 35 iPhone-QA documentation commit. |
| Remote `origin/main` | `1d63919bcf0abba381449a126d7c7974d4e9c8c1` | Read-only `git ls-remote origin refs/heads/main`. |
| Outgoing commit count | 16 before Batch 36; the audit documentation commits are additional outgoing commits | `git log --oneline origin/main..HEAD`. |
| Staged paths before Batch 36 documentation | None | `git diff --cached --name-status` was empty. |
| Unstaged paths before Batch 36 documentation | 2 | `web/src/pages/UrbanRuralView.tsx`, `web/src/styles.css`. |
| Untracked release-audit path | Created by this batch | `reports/batch36_asset_rights_publication_audit.md`; it is documentation only. |

### Remaining uncommitted Batch 35 application source changes

| Path | Diff size before this batch | Scope | Handling |
|---|---:|---|---|
| `web/src/pages/UrbanRuralView.tsx` | 76 changed lines (63 insertions, 13 deletions) | Report 03 mobile ECharts labels, margins, legend handling, and table cue | Preserved unstaged; not staged or committed by Batch 36. |
| `web/src/styles.css` | 4 changed lines | Report 03 mobile table-scroll affordance and touch/overscroll rules | Preserved unstaged; not staged or committed by Batch 36. |

These are the only remaining uncommitted Batch 35 application paths. They need
a separate owner-reviewed application commit before the release inventory can
be treated as a single reproducible candidate. Batch 36 does not decide or
commit them.

### Outgoing commits

Before the Batch 36 documentation commits, the local branch contained the
following 16 commits that were not in the remote branch. The screenshot and
branding files identified below were already inside that outgoing history; they
were not pending untracked files. The final outgoing set also contains the
Batch 36 documentation commits recorded by the handoff.

```text
f925a89 docs: record Batch 35 owner iPhone QA sign-off
49d866d docs: record Batch 33 publication preflight
deaf7c6 docs: finalize Batch 32 release gate
f06c6f8 docs: record Batch 30 ECharts trial
5e02f53 fix: remediate Vite dependency advisory (Batch 29)
0273d6e feat: make fleet charging report status only (Batch 27.1)
141845b docs: complete batch 28 publication audit
b2eed1d feat: add fleet charging alignment dashboard
9d86cea docs: audit active dashboard publication docs
9ac5eb3 fix: remove dashboard hero banners and optimize layout (Batch 25.1)
4d2b2f5 refactor: finalize web-only dashboard and branding
cb7831a feat: add urban rural charging analysis dashboard (Batch 25)
bfd6983 feat: prepare GitHub Pages publication assets (Batch 24)
121554c fix: polish executive dashboard interactions (Batch 24.1)
d2f0371 docs: prepare safe GitHub and Pages publication
6a66c10 refine web dashboard layout and green palette
```

No remote was added, no remote-tracking ref was changed by a fetch, no commit
was pushed, and no Git history was rewritten.

## 2. Asset inventory and rights audit

### Inventory summary

| Asset group | Count | Git status | Production dashboard use | Pages artifact | Rights result |
|---|---:|---|---|---|---|
| Batch 24.1 visual-QA captures | 4 | Tracked; outgoing in `121554c` | No | No | `UNVERIFIED` |
| Batch 24 visual-QA captures | 10 | Tracked; outgoing in `6a66c10` | No | No | `UNVERIFIED` |
| Batch 25 Urban/Rural captures | 2 | Tracked; outgoing in `cb7831a` | No | No | `UNVERIFIED` |
| Batch 25.1 before captures | 9 | Tracked; outgoing in `9ac5eb3` | No | No | `UNVERIFIED` |
| Batch 25.1 after captures | 9 | Tracked; outgoing in `9ac5eb3` | No | No | `UNVERIFIED` |
| Active branding files | 7 | Tracked; outgoing in `4d2b2f5` | Four directly referenced; three retained/guarded | Yes, if the local workflow is deployed | `UNVERIFIED` |
| **Total** | **41** |  |  |  | **No exact-file rights approval established** |

The screenshot files would become browsable in the public GitHub repository if
the outgoing history is pushed, even though they are not uploaded by the Pages
workflow. The branding files would be browsable in GitHub and copied into the
13-file Pages artifact if the workflow is later run. There is no current public
Pages deployment.

### Provenance evidence keys

- **S24.1** — [Batch 24.1 final UI polish report](../reports/batch24_1_final_ui_polish.md): exact-size local Chrome captures at device scale factor 1 / 100% CSS zoom for the National and Geographic routes.
- **S24** — [Batch 24 visual refinement report](../reports/batch24_web_visual_refinement.md): exact-size headless Chrome captures and native 100%-zoom live-window scroll captures for the National and Geographic routes.
- **S25** — [Batch 25 Urban/Rural validation report](../reports/batch25_urban_rural_dashboard_validation.md): local Chrome captures at device scale factor 1 for the Urban/Rural route.
- **S25.1** — [Batch 25.1 visual-QA report](../reports/batch25_1_visual_qa.md): isolated headless Chrome before/after captures at 1440×900, 1920×1080, and 2560×1600.
- **B** — [Batch 25 web-only migration report](../reports/batch25_web_only_migration_validation.md): the seven icon files were byte-matched to the owner-supplied `germany-ev-dashboard-publish-kit.zip`; the archive itself and any account/source license record are not in this repository.
- **R** — [Batch 33 final publication preflight](../reports/batch33_final_publication_preflight.md) and [current attribution](../docs/attribution.md): prior rights gate and source-term evidence. These documents explicitly did not grant exact-file permission.

The local QA reports establish how the screenshots were produced and what they
were used to verify. They do not establish a third-party release license for
the captured data, geometry, branding, or final visual composition. The
branding hash match establishes source-package identity, not the package
creator or redistribution terms.

### 34 retained screenshots

All rows below are tracked. “Outgoing / Pages” means whether the file is in the
local commits ahead of `origin/main` and whether it is in the generated Pages
artifact, respectively. `Pages: no` is a statement about the current workflow
artifact, not permission to publish the file elsewhere.

| Exact repository path | File type and purpose | Actual source / creator where verifiable | Production use | Git / outgoing / Pages | Rights evidence and permission | Classification | Recommended next action |
|---|---|---|---|---|---|---|---|
| `reports/batch24_1_visual_qa/geographic_1440x900.png` | PNG; Batch 24.1 Geographic View exact-size QA capture | Local dashboard render captured by the Batch 24.1 Chrome QA process; individual operator not recorded | No | Tracked / yes in `121554c` / no | [S24.1](../reports/batch24_1_final_ui_polish.md); no file-level release record or underlying-data/brand clearance | `UNVERIFIED` | Exclude from the public inventory, or add capture provenance plus underlying source/brand permissions and owner approval |
| `reports/batch24_1_visual_qa/geographic_1920x1080.png` | PNG; Batch 24.1 Geographic View exact-size QA capture | Local dashboard render captured by the Batch 24.1 Chrome QA process; individual operator not recorded | No | Tracked / yes in `121554c` / no | [S24.1](../reports/batch24_1_final_ui_polish.md); no file-level release record or underlying-data/brand clearance | `UNVERIFIED` | Exclude from the public inventory, or add capture provenance plus underlying source/brand permissions and owner approval |
| `reports/batch24_1_visual_qa/national_1440x900.png` | PNG; Batch 24.1 National Summary exact-size QA capture | Local dashboard render captured by the Batch 24.1 Chrome QA process; individual operator not recorded | No | Tracked / yes in `121554c` / no | [S24.1](../reports/batch24_1_final_ui_polish.md); no file-level release record or underlying-data/brand clearance | `UNVERIFIED` | Exclude from the public inventory, or add capture provenance plus underlying source/brand permissions and owner approval |
| `reports/batch24_1_visual_qa/national_1920x1080.png` | PNG; Batch 24.1 National Summary exact-size QA capture | Local dashboard render captured by the Batch 24.1 Chrome QA process; individual operator not recorded | No | Tracked / yes in `121554c` / no | [S24.1](../reports/batch24_1_final_ui_polish.md); no file-level release record or underlying-data/brand clearance | `UNVERIFIED` | Exclude from the public inventory, or add capture provenance plus underlying source/brand permissions and owner approval |
| `reports/batch24_visual_qa/geographic_1440x900.png` | PNG; Batch 24 Geographic View exact-size QA capture | Local dashboard render captured by the Batch 24 headless Chrome QA process; individual operator not recorded | No | Tracked / yes in `6a66c10` / no | [S24](../reports/batch24_web_visual_refinement.md); no file-level release record or underlying-data/brand clearance | `UNVERIFIED` | Exclude from the public inventory, or add capture provenance plus underlying source/brand permissions and owner approval |
| `reports/batch24_visual_qa/geographic_1920x1080.png` | PNG; Batch 24 Geographic View exact-size QA capture | Local dashboard render captured by the Batch 24 headless Chrome QA process; individual operator not recorded | No | Tracked / yes in `6a66c10` / no | [S24](../reports/batch24_web_visual_refinement.md); no file-level release record or underlying-data/brand clearance | `UNVERIFIED` | Exclude from the public inventory, or add capture provenance plus underlying source/brand permissions and owner approval |
| `reports/batch24_visual_qa/geographic_2560x1600.png` | PNG; Batch 24 Geographic View exact-size QA capture | Local dashboard render captured by the Batch 24 headless Chrome QA process; individual operator not recorded | No | Tracked / yes in `6a66c10` / no | [S24](../reports/batch24_web_visual_refinement.md); no file-level release record or underlying-data/brand clearance | `UNVERIFIED` | Exclude from the public inventory, or add capture provenance plus underlying source/brand permissions and owner approval |
| `reports/batch24_visual_qa/geographic_lower_sticky_100pct.jpg` | JPEG; Batch 24 Geographic View native 100%-zoom lower-scroll QA capture | Local live Chrome-window render captured by the Batch 24 QA process; individual operator not recorded | No | Tracked / yes in `6a66c10` / no | [S24](../reports/batch24_web_visual_refinement.md); no file-level release record or underlying-data/brand clearance | `UNVERIFIED` | Exclude from the public inventory, or add capture provenance plus underlying source/brand permissions and owner approval |
| `reports/batch24_visual_qa/geographic_top_100pct.jpg` | JPEG; Batch 24 Geographic View native 100%-zoom top-scroll QA capture | Local live Chrome-window render captured by the Batch 24 QA process; individual operator not recorded | No | Tracked / yes in `6a66c10` / no | [S24](../reports/batch24_web_visual_refinement.md); no file-level release record or underlying-data/brand clearance | `UNVERIFIED` | Exclude from the public inventory, or add capture provenance plus underlying source/brand permissions and owner approval |
| `reports/batch24_visual_qa/national_1440x900.png` | PNG; Batch 24 National Summary exact-size QA capture | Local dashboard render captured by the Batch 24 headless Chrome QA process; individual operator not recorded | No | Tracked / yes in `6a66c10` / no | [S24](../reports/batch24_web_visual_refinement.md); no file-level release record or underlying-data/brand clearance | `UNVERIFIED` | Exclude from the public inventory, or add capture provenance plus underlying source/brand permissions and owner approval |
| `reports/batch24_visual_qa/national_1920x1080.png` | PNG; Batch 24 National Summary exact-size QA capture | Local dashboard render captured by the Batch 24 headless Chrome QA process; individual operator not recorded | No | Tracked / yes in `6a66c10` / no | [S24](../reports/batch24_web_visual_refinement.md); no file-level release record or underlying-data/brand clearance | `UNVERIFIED` | Exclude from the public inventory, or add capture provenance plus underlying source/brand permissions and owner approval |
| `reports/batch24_visual_qa/national_2560x1600.png` | PNG; Batch 24 National Summary exact-size QA capture | Local dashboard render captured by the Batch 24 headless Chrome QA process; individual operator not recorded | No | Tracked / yes in `6a66c10` / no | [S24](../reports/batch24_web_visual_refinement.md); no file-level release record or underlying-data/brand clearance | `UNVERIFIED` | Exclude from the public inventory, or add capture provenance plus underlying source/brand permissions and owner approval |
| `reports/batch24_visual_qa/national_lower_sticky_100pct.jpg` | JPEG; Batch 24 National Summary native 100%-zoom lower-scroll QA capture | Local live Chrome-window render captured by the Batch 24 QA process; individual operator not recorded | No | Tracked / yes in `6a66c10` / no | [S24](../reports/batch24_web_visual_refinement.md); no file-level release record or underlying-data/brand clearance | `UNVERIFIED` | Exclude from the public inventory, or add capture provenance plus underlying source/brand permissions and owner approval |
| `reports/batch24_visual_qa/national_top_100pct.jpg` | JPEG; Batch 24 National Summary native 100%-zoom top-scroll QA capture | Local live Chrome-window render captured by the Batch 24 QA process; individual operator not recorded | No | Tracked / yes in `6a66c10` / no | [S24](../reports/batch24_web_visual_refinement.md); no file-level release record or underlying-data/brand clearance | `UNVERIFIED` | Exclude from the public inventory, or add capture provenance plus underlying source/brand permissions and owner approval |
| `reports/batch25_visual_qa/urban_rural_1440x900.png` | PNG; Batch 25 Urban/Rural exact-size QA capture | Local dashboard render captured by the Batch 25 local Chrome QA process; individual operator not recorded | No | Tracked / yes in `cb7831a` / no | [S25](../reports/batch25_urban_rural_dashboard_validation.md); no file-level release record or underlying-data/brand clearance | `UNVERIFIED` | Exclude from the public inventory, or add capture provenance plus underlying source/brand permissions and owner approval |
| `reports/batch25_visual_qa/urban_rural_1920x1080.png` | PNG; Batch 25 Urban/Rural exact-size QA capture | Local dashboard render captured by the Batch 25 local Chrome QA process; individual operator not recorded | No | Tracked / yes in `cb7831a` / no | [S25](../reports/batch25_urban_rural_dashboard_validation.md); no file-level release record or underlying-data/brand clearance | `UNVERIFIED` | Exclude from the public inventory, or add capture provenance plus underlying source/brand permissions and owner approval |
| `reports/batch25_1_visual_qa/after/geographic_1440x900.png` | PNG; Batch 25.1 after-layout Geographic View capture | Local dashboard render captured by isolated headless Chrome at 100% CSS zoom; individual operator not recorded | No | Tracked / yes in `9ac5eb3` / no | [S25.1](../reports/batch25_1_visual_qa.md); no file-level release record or underlying-data/brand clearance | `UNVERIFIED` | Exclude from the public inventory, or add capture provenance plus underlying source/brand permissions and owner approval |
| `reports/batch25_1_visual_qa/after/geographic_1920x1080.png` | PNG; Batch 25.1 after-layout Geographic View capture | Local dashboard render captured by isolated headless Chrome at 100% CSS zoom; individual operator not recorded | No | Tracked / yes in `9ac5eb3` / no | [S25.1](../reports/batch25_1_visual_qa.md); no file-level release record or underlying-data/brand clearance | `UNVERIFIED` | Exclude from the public inventory, or add capture provenance plus underlying source/brand permissions and owner approval |
| `reports/batch25_1_visual_qa/after/geographic_2560x1600.png` | PNG; Batch 25.1 after-layout Geographic View capture | Local dashboard render captured by isolated headless Chrome at 100% CSS zoom; individual operator not recorded | No | Tracked / yes in `9ac5eb3` / no | [S25.1](../reports/batch25_1_visual_qa.md); no file-level release record or underlying-data/brand clearance | `UNVERIFIED` | Exclude from the public inventory, or add capture provenance plus underlying source/brand permissions and owner approval |
| `reports/batch25_1_visual_qa/after/national_1440x900.png` | PNG; Batch 25.1 after-layout National Summary capture | Local dashboard render captured by isolated headless Chrome at 100% CSS zoom; individual operator not recorded | No | Tracked / yes in `9ac5eb3` / no | [S25.1](../reports/batch25_1_visual_qa.md); no file-level release record or underlying-data/brand clearance | `UNVERIFIED` | Exclude from the public inventory, or add capture provenance plus underlying source/brand permissions and owner approval |
| `reports/batch25_1_visual_qa/after/national_1920x1080.png` | PNG; Batch 25.1 after-layout National Summary capture | Local dashboard render captured by isolated headless Chrome at 100% CSS zoom; individual operator not recorded | No | Tracked / yes in `9ac5eb3` / no | [S25.1](../reports/batch25_1_visual_qa.md); no file-level release record or underlying-data/brand clearance | `UNVERIFIED` | Exclude from the public inventory, or add capture provenance plus underlying source/brand permissions and owner approval |
| `reports/batch25_1_visual_qa/after/national_2560x1600.png` | PNG; Batch 25.1 after-layout National Summary capture | Local dashboard render captured by isolated headless Chrome at 100% CSS zoom; individual operator not recorded | No | Tracked / yes in `9ac5eb3` / no | [S25.1](../reports/batch25_1_visual_qa.md); no file-level release record or underlying-data/brand clearance | `UNVERIFIED` | Exclude from the public inventory, or add capture provenance plus underlying source/brand permissions and owner approval |
| `reports/batch25_1_visual_qa/after/urban-rural_1440x900.png` | PNG; Batch 25.1 after-layout Urban/Rural capture | Local dashboard render captured by isolated headless Chrome at 100% CSS zoom; individual operator not recorded | No | Tracked / yes in `9ac5eb3` / no | [S25.1](../reports/batch25_1_visual_qa.md); no file-level release record or underlying-data/brand clearance | `UNVERIFIED` | Exclude from the public inventory, or add capture provenance plus underlying source/brand permissions and owner approval |
| `reports/batch25_1_visual_qa/after/urban-rural_1920x1080.png` | PNG; Batch 25.1 after-layout Urban/Rural capture | Local dashboard render captured by isolated headless Chrome at 100% CSS zoom; individual operator not recorded | No | Tracked / yes in `9ac5eb3` / no | [S25.1](../reports/batch25_1_visual_qa.md); no file-level release record or underlying-data/brand clearance | `UNVERIFIED` | Exclude from the public inventory, or add capture provenance plus underlying source/brand permissions and owner approval |
| `reports/batch25_1_visual_qa/after/urban-rural_2560x1600.png` | PNG; Batch 25.1 after-layout Urban/Rural capture | Local dashboard render captured by isolated headless Chrome at 100% CSS zoom; individual operator not recorded | No | Tracked / yes in `9ac5eb3` / no | [S25.1](../reports/batch25_1_visual_qa.md); no file-level release record or underlying-data/brand clearance | `UNVERIFIED` | Exclude from the public inventory, or add capture provenance plus underlying source/brand permissions and owner approval |
| `reports/batch25_1_visual_qa/before/geographic_1440x900.png` | PNG; Batch 25.1 before-layout Geographic View comparison capture | Local dashboard render captured by isolated headless Chrome at 100% CSS zoom; individual operator not recorded | No | Tracked / yes in `9ac5eb3` / no | [S25.1](../reports/batch25_1_visual_qa.md); no file-level release record or underlying-data/brand clearance | `UNVERIFIED` | Exclude from the public inventory, or add capture provenance plus underlying source/brand permissions and owner approval |
| `reports/batch25_1_visual_qa/before/geographic_1920x1080.png` | PNG; Batch 25.1 before-layout Geographic View comparison capture | Local dashboard render captured by isolated headless Chrome at 100% CSS zoom; individual operator not recorded | No | Tracked / yes in `9ac5eb3` / no | [S25.1](../reports/batch25_1_visual_qa.md); no file-level release record or underlying-data/brand clearance | `UNVERIFIED` | Exclude from the public inventory, or add capture provenance plus underlying source/brand permissions and owner approval |
| `reports/batch25_1_visual_qa/before/geographic_2560x1600.png` | PNG; Batch 25.1 before-layout Geographic View comparison capture | Local dashboard render captured by isolated headless Chrome at 100% CSS zoom; individual operator not recorded | No | Tracked / yes in `9ac5eb3` / no | [S25.1](../reports/batch25_1_visual_qa.md); no file-level release record or underlying-data/brand clearance | `UNVERIFIED` | Exclude from the public inventory, or add capture provenance plus underlying source/brand permissions and owner approval |
| `reports/batch25_1_visual_qa/before/national_1440x900.png` | PNG; Batch 25.1 before-layout National Summary comparison capture | Local dashboard render captured by isolated headless Chrome at 100% CSS zoom; individual operator not recorded | No | Tracked / yes in `9ac5eb3` / no | [S25.1](../reports/batch25_1_visual_qa.md); no file-level release record or underlying-data/brand clearance | `UNVERIFIED` | Exclude from the public inventory, or add capture provenance plus underlying source/brand permissions and owner approval |
| `reports/batch25_1_visual_qa/before/national_1920x1080.png` | PNG; Batch 25.1 before-layout National Summary comparison capture | Local dashboard render captured by isolated headless Chrome at 100% CSS zoom; individual operator not recorded | No | Tracked / yes in `9ac5eb3` / no | [S25.1](../reports/batch25_1_visual_qa.md); no file-level release record or underlying-data/brand clearance | `UNVERIFIED` | Exclude from the public inventory, or add capture provenance plus underlying source/brand permissions and owner approval |
| `reports/batch25_1_visual_qa/before/national_2560x1600.png` | PNG; Batch 25.1 before-layout National Summary comparison capture | Local dashboard render captured by isolated headless Chrome at 100% CSS zoom; individual operator not recorded | No | Tracked / yes in `9ac5eb3` / no | [S25.1](../reports/batch25_1_visual_qa.md); no file-level release record or underlying-data/brand clearance | `UNVERIFIED` | Exclude from the public inventory, or add capture provenance plus underlying source/brand permissions and owner approval |
| `reports/batch25_1_visual_qa/before/urban-rural_1440x900.png` | PNG; Batch 25.1 before-layout Urban/Rural comparison capture | Local dashboard render captured by isolated headless Chrome at 100% CSS zoom; individual operator not recorded | No | Tracked / yes in `9ac5eb3` / no | [S25.1](../reports/batch25_1_visual_qa.md); no file-level release record or underlying-data/brand clearance | `UNVERIFIED` | Exclude from the public inventory, or add capture provenance plus underlying source/brand permissions and owner approval |
| `reports/batch25_1_visual_qa/before/urban-rural_1920x1080.png` | PNG; Batch 25.1 before-layout Urban/Rural comparison capture | Local dashboard render captured by isolated headless Chrome at 100% CSS zoom; individual operator not recorded | No | Tracked / yes in `9ac5eb3` / no | [S25.1](../reports/batch25_1_visual_qa.md); no file-level release record or underlying-data/brand clearance | `UNVERIFIED` | Exclude from the public inventory, or add capture provenance plus underlying source/brand permissions and owner approval |
| `reports/batch25_1_visual_qa/before/urban-rural_2560x1600.png` | PNG; Batch 25.1 before-layout Urban/Rural comparison capture | Local dashboard render captured by isolated headless Chrome at 100% CSS zoom; individual operator not recorded | No | Tracked / yes in `9ac5eb3` / no | [S25.1](../reports/batch25_1_visual_qa.md); no file-level release record or underlying-data/brand clearance | `UNVERIFIED` | Exclude from the public inventory, or add capture provenance plus underlying source/brand permissions and owner approval |

No screenshot row has a verified public redistribution permission. The smallest
safe release option is to leave all 34 files out of the publication inventory;
this batch does not implement that option because the instruction prohibits
asset deletion and replacement without owner approval. If they are retained,
the owner must approve the exact list and document the rights for the captured
source-derived values, map geometry, brand mark, and any other visible content.

### Seven active branding files

The asset package evidence is the exact SHA-256 match to the owner-supplied
`germany-ev-dashboard-publish-kit.zip` recorded in [Batch 25’s migration
report](../reports/batch25_web_only_migration_validation.md). The repository
does not contain the archive, its creator metadata, the source icon, an Adobe
project/account record, or a file-specific redistribution grant.

| Exact repository path | File type and purpose | Actual source / creator where verifiable | Production dashboard use | Git / outgoing / Pages | Rights evidence and permission | Classification | Recommended next action |
|---|---|---|---|---|---|---|---|
| `web/public/branding/favicon.ico` | ICO; browser favicon containing 16px/32px PNG representations | Owner-supplied exact recoloring from the named publish-kit archive; original creator and source mark not independently verifiable | Yes; linked by `web/index.html` | Tracked / yes in `4d2b2f5` / yes if workflow deploys | [B](../reports/batch25_web_only_migration_validation.md) proves byte match only; no file-specific license or account permission found | `UNVERIFIED` | Confirm the owner/account terms for this exact file and record attribution/permission, or replace it with a cleared asset |
| `web/public/branding/icon-32.png` | PNG 32×32; small browser icon | Owner-supplied exact recoloring from the named publish-kit archive; original creator and source mark not independently verifiable | Yes; linked by `web/index.html` | Tracked / yes in `4d2b2f5` / yes if workflow deploys | [B](../reports/batch25_web_only_migration_validation.md) proves byte match only; no file-specific license or account permission found | `UNVERIFIED` | Confirm the owner/account terms for this exact file and record attribution/permission, or replace it with a cleared asset |
| `web/public/branding/icon-64.png` | PNG 64×64; header brand mark | Owner-supplied exact recoloring from the named publish-kit archive; original creator and source mark not independently verifiable | Yes; used by `web/src/App.tsx` | Tracked / yes in `4d2b2f5` / yes if workflow deploys | [B](../reports/batch25_web_only_migration_validation.md) proves byte match only; no file-specific license or account permission found | `UNVERIFIED` | Confirm the owner/account terms for this exact file and record attribution/permission, or replace it with a cleared asset |
| `web/public/branding/icon-180.png` | PNG 180×180; Apple touch icon | Owner-supplied exact recoloring from the named publish-kit archive; original creator and source mark not independently verifiable | Yes; linked by `web/index.html` | Tracked / yes in `4d2b2f5` / yes if workflow deploys | [B](../reports/batch25_web_only_migration_validation.md) proves byte match only; no file-specific license or account permission found | `UNVERIFIED` | Confirm the owner/account terms for this exact file and record attribution/permission, or replace it with a cleared asset |
| `web/public/branding/icon-192.png` | PNG 192×192; retained web/PWA icon size | Owner-supplied exact recoloring from the named publish-kit archive; original creator and source mark not independently verifiable | Retained in `web/public/` and Pages artifact; no direct runtime reference found | Tracked / yes in `4d2b2f5` / yes if workflow deploys | [B](../reports/batch25_web_only_migration_validation.md) proves byte match only; no file-specific license or account permission found | `UNVERIFIED` | Confirm the owner/account terms for this exact file and record attribution/permission, or replace it with a cleared asset |
| `web/public/branding/icon-512.png` | PNG 512×512; retained web/PWA icon size | Owner-supplied exact recoloring from the named publish-kit archive; original creator and source mark not independently verifiable | Retained in `web/public/` and Pages artifact; no direct runtime reference found | Tracked / yes in `4d2b2f5` / yes if workflow deploys | [B](../reports/batch25_web_only_migration_validation.md) proves byte match only; no file-specific license or account permission found | `UNVERIFIED` | Confirm the owner/account terms for this exact file and record attribution/permission, or replace it with a cleared asset |
| `web/public/branding/icon-1024.png` | PNG 1024×1024; canonical high-resolution brand file | Owner-supplied exact recoloring from the named publish-kit archive; original creator and source mark not independently verifiable | Retained in `web/public/` and Pages artifact; no direct runtime reference found | Tracked / yes in `4d2b2f5` / yes if workflow deploys | [B](../reports/batch25_web_only_migration_validation.md) proves byte match only; no file-specific license or account permission found | `UNVERIFIED` | Confirm the owner/account terms for this exact file and record attribution/permission, or replace it with a cleared asset |

The active branding set is therefore a publication blocker under the project’s
verified-rights-only rule. The existing root MIT license covers project code and
documentation; it does not automatically cover this owner-supplied visual set.

### SHA-256 identity record

These hashes identify the exact files audited. They are integrity identifiers,
not license evidence.

| Exact repository path | SHA-256 |
|---|---|
| `reports/batch24_1_visual_qa/geographic_1440x900.png` | `674884ef9b8a19594ea1e92897ad5614d0105086800e10e7639f4a0523681763` |
| `reports/batch24_1_visual_qa/geographic_1920x1080.png` | `9cebd0d735d36b017794f2af843cfc2b7aa26296ee3eeef3f91599738f3c28c1` |
| `reports/batch24_1_visual_qa/national_1440x900.png` | `f9275e8c70c0ac3b38868a7137289a7c8c73ac853662fb622661ef4510bdff91` |
| `reports/batch24_1_visual_qa/national_1920x1080.png` | `dd97b71f213a70e04dc7ca898d1608a036bd5354c28fc8568a42926fad130650` |
| `reports/batch24_visual_qa/geographic_1440x900.png` | `7b6ff95d49415d4f1f816de37da8a5f775d045bd4e260a930efa9118b8fba0d2` |
| `reports/batch24_visual_qa/geographic_1920x1080.png` | `38c6bf6e8c0811b4b15a198a5c99ab5a1914192a478f6a26c532cea0894fe180` |
| `reports/batch24_visual_qa/geographic_2560x1600.png` | `91119c42d290cc49845cd5f098e60bdc07fab89d6873501057669cfd68e47046` |
| `reports/batch24_visual_qa/geographic_lower_sticky_100pct.jpg` | `72de259c1c991136df55681364b7b3b3b3e78655b64da5f9f5f2ee89822a553e` |
| `reports/batch24_visual_qa/geographic_top_100pct.jpg` | `80c90c2c57fce35dafd5d5a983f1a969d0f05f55c88c40a8e53e138603bd47ee` |
| `reports/batch24_visual_qa/national_1440x900.png` | `f9275e8c70c0ac3b38868a7137289a7c8c73ac853662fb622661ef4510bdff91` |
| `reports/batch24_visual_qa/national_1920x1080.png` | `dd97b71f213a70e04dc7ca898d1608a036bd5354c28fc8568a42926fad130650` |
| `reports/batch24_visual_qa/national_2560x1600.png` | `cfe7ac1ba88abfcf58d097ac59254b5423efc74f706b9b5f0d59373c95a3c3b9` |
| `reports/batch24_visual_qa/national_lower_sticky_100pct.jpg` | `80c90c2c57fce35dafd5d5a983f1a969d0f05f55c88c40a8e53e138603bd47ee` |
| `reports/batch24_visual_qa/national_top_100pct.jpg` | `80c90c2c57fce35dafd5d5a983f1a969d0f05f55c88c40a8e53e138603bd47ee` |
| `reports/batch25_visual_qa/urban_rural_1440x900.png` | `d28ada13bfe1b11bc0c4f05cbac73f86e6c75d8fa08e424f9beb836bd3b49a4e` |
| `reports/batch25_visual_qa/urban_rural_1920x1080.png` | `bf6239d9bd1a633f556e072fd5d67c69c20f650e3eecdd5acf33f3607c254344` |
| `reports/batch25_1_visual_qa/after/geographic_1440x900.png` | `0a205c3430d1cacb2e9e8800f35a076d7162974d6a2bf3725586cb4bf9be07ef` |
| `reports/batch25_1_visual_qa/after/geographic_1920x1080.png` | `53d49b9b7bc9956139526e67c4f03f831164b7f9145173d3811e20b5f63296b6` |
| `reports/batch25_1_visual_qa/after/geographic_2560x1600.png` | `845bd244ee6b17890871fe5e6fc1ec2727c764b80feed4e8e74fdf6d31adaa75` |
| `reports/batch25_1_visual_qa/after/national_1440x900.png` | `4c42c72c47daab658ce2998984ed46930f5a7cfd76b4c0a0ed76f4f53df339a6` |
| `reports/batch25_1_visual_qa/after/national_1920x1080.png` | `eb06d0e4cb77af4c430d1bb5aa9e3208cca45b26fa179ed4a24ef7ceb9fb1bd0` |
| `reports/batch25_1_visual_qa/after/national_2560x1600.png` | `d250e5a572fcc2645a017aae20972ff2098e0b4a7c9d2131cebcf7960dd309d0` |
| `reports/batch25_1_visual_qa/after/urban-rural_1440x900.png` | `56f2a6745e190b0c5ee54edfe58e5c629390dc85ff4d0305ab0617272ad19b09` |
| `reports/batch25_1_visual_qa/after/urban-rural_1920x1080.png` | `7153ac8d47d73670cafadbe7026391a9de5a1f812a7a920db7783ec216a64152` |
| `reports/batch25_1_visual_qa/after/urban-rural_2560x1600.png` | `28280e585f89b907c6290e0c309c79f8a7dac90009a39f597096929a41262bf8` |
| `reports/batch25_1_visual_qa/before/geographic_1440x900.png` | `dcac4fa152a8293ce5aaac762a0db3838c80e4ab2fe56a9a7ca845d0f16d7ab5` |
| `reports/batch25_1_visual_qa/before/geographic_1920x1080.png` | `df1774a729979b00068c12417c6e8dc377987e86491945064e0759bf58fe22d8` |
| `reports/batch25_1_visual_qa/before/geographic_2560x1600.png` | `a1dc30402d1101b09cd37abe509565012100ca2e740eea4b2bbfd93f12e5df06` |
| `reports/batch25_1_visual_qa/before/national_1440x900.png` | `52b9ad4208cf04b2db2792415abce8ba7851dfb4c90cc57b894270c8dea17bcc` |
| `reports/batch25_1_visual_qa/before/national_1920x1080.png` | `2bf1df7312e524c36ae81bdf0ffc38e23172cfc0c774b8910d39e250d456bfad` |
| `reports/batch25_1_visual_qa/before/national_2560x1600.png` | `bfa6c2250088a5e6f6d1bfd18c3c6dcfd4f5a34104482161f7ff52bfffe238f3` |
| `reports/batch25_1_visual_qa/before/urban-rural_1440x900.png` | `6550c26b684b6bb54bef112044c5cb85c0c789fbfe1101908aae7a66e4f1c4a3` |
| `reports/batch25_1_visual_qa/before/urban-rural_1920x1080.png` | `ce330cea9db93db9b8fc4eaf94b66a36cca2947a006ddce06149d71ed85bba26` |
| `reports/batch25_1_visual_qa/before/urban-rural_2560x1600.png` | `e7f33b7820810da98a7f8da021aad5b0b140d5f5905ca17cb9c39196e1ffa72f` |
| `web/public/branding/favicon.ico` | `1a84102c8e2676a6919f2551df8c1393fc715aa57f17d0ffe8698c32614784eb` |
| `web/public/branding/icon-1024.png` | `fdb3b3328d37148598ae2f344633b666a5d757f9bf798d2a534e21d79f70f528` |
| `web/public/branding/icon-180.png` | `63a0dd3e2d104a9762acb9b285eddf2ab3d443db44732f329d695b77315008eb` |
| `web/public/branding/icon-192.png` | `c34d0df3079d0e71692a0db184a92a3e7d44136bb16b5a477a78f087d3bfd977` |
| `web/public/branding/icon-32.png` | `80a64e63fbf5122f1ce426f0a14de818f5e6ee61f024abf9292e316c50389735` |
| `web/public/branding/icon-512.png` | `9038e6d7c040708bde55b2f86fd412b423bfa4784844b9c3662c0d2471202ecf` |
| `web/public/branding/icon-64.png` | `7a180ffeb04cbab9212a20d8fec6061fde66f26f1dce5e270f636246561a17bf` |

## 3. Dependency and release review

### Dependency security

The current installed graph was checked without changing manifests or the
lockfile:

| Check | Result | Release interpretation |
|---|---|---|
| Node / npm | `v22.23.4` / `10.9.9` | Matches the documented environment. |
| `vite` | `7.3.7` | Prior Vite advisories are remediated. |
| `esbuild` | `0.28.2` | Locked transitive version from the current Vite line. |
| `echarts` | `5.6.0` | Direct production dependency with one remaining moderate advisory. |
| `npm audit --json` | Exit 1; 1 moderate, 0 low/high/critical | Same single direct ECharts finding documented in Batch 29/30/33. |
| `npm audit --omit=dev --json` | Exit 1; 1 moderate, 0 low/high/critical | The finding remains in the production dependency graph. |

The existing owner decision accepts this ECharts finding only through
`2026-12-04`, under the documented source-path mitigation and absent vulnerable
Lines-series preconditions. That is a bounded risk acceptance, not a green
audit and not permission to silently extend the date. Under the existing
decision, it is not a new blocker before that date, but it remains a release
condition and must be reassessed no later than the deadline. Batch 36 did not
upgrade or modify dependencies.

### Release documentation, source notices, and Pages configuration

- `LICENSE` clearly separates the MIT code/documentation license from official
  data, derived extracts, geometry, screenshots, and branding.
- `docs/attribution.md`, `docs/license-choice.md`, `web/public/data/geo-attribution.md`,
  and `config/sources.json` preserve the BNetzA, KBA, BBSR, and GeoJSON source
  identities and required/recommended notices. These notices document source
  terms; they do not approve the exact derived release package or the 41
  visual assets.
- The BNetzA and KBA source-term evidence remains directly supported by the
  cited official pages. The BBSR page was unavailable in the current check
  (HTTP 503), so the local manifest/workbook usage evidence remains a caveat
  requiring owner/legal review before treating the BBSR-derived release as
  fully cleared.
- `.github/workflows/deploy-pages.yml` is manual-only (`workflow_dispatch`),
  installs from the lockfile, runs the check, builds the repository subpath,
  checks the current data/map/branding artifact, and uploads/deploys `web/dist`.
  It is local-only; `origin/main` does not contain the workflow.
- Existing Batch 35 evidence closes the real-device mobile QA gate based on
  owner-confirmed iPhone testing. The current report is
  [`reports/batch35_mobile_responsive_qa.md`](batch35_mobile_responsive_qa.md);
  this audit does not claim additional device screenshots.
- GitHub Pages settings, CI execution, push, manual dispatch, deployment, and
  live four-route verification were not performed. The expected Pages URL is
  not a verified sharing URL.

## 4. Publication decision

### Items verified safe or sufficiently evidenced

- The local code/documentation license boundary is verified: MIT applies to
  project code and documentation only.
- The local Git audit is complete, the owner-confirmed Batch 35 commit exists,
  and the two dirty application paths are explicitly identified and preserved.
- The Pages workflow’s manual-only policy and current artifact guard are
  locally inspectable; this is not evidence of CI or deployment.
- BNetzA, KBA, and GeoJSON source-term evidence is documented with direct
  source links. BBSR local usage-note evidence is retained with its current
  external availability caveat.
- The active Pages artifact contains no retained screenshots, hero/banner,
  raw workbook, DuckDB file, private Persian reference, or uncontrolled local
  path according to the existing Batch 33–35 validation evidence.

### Items requiring owner confirmation or separate action

| Item | Current classification | Specific evidence | Smallest viable resolution |
|---|---|---|---|
| 34 retained screenshots | `UNVERIFIED` / release blocker | Full file-by-file inventory above; no exact capture release record or underlying source/brand clearance | Exclude all 34 from the public release inventory in an owner-reviewed change, or document permissions/provenance and approve the exact list. Do not delete them in this batch. |
| 7 branding files | `UNVERIFIED` / active artifact blocker | Exact match to owner-supplied publish-kit archive; no creator/account/license evidence | Obtain owner/account permission and record applicable terms/attribution, or replace with a clearly cleared project-owned/open asset in a separately approved change. Do not replace them in this batch. |
| Source-derived release inventory | `OWNER CONFIRMATION REQUIRED` | BNetzA/KBA terms support source use; BBSR page is currently HTTP 503; exact derived CSV/JSON/coordinate scope and notices remain a separate decision | Owner/legal reviewer approves the exact data, map, coordinate, and source-notice inventory. |
| Uncommitted Batch 35 application source | `RELEASE HYGIENE BLOCKER` | Two unstaged paths remain; no application commit was made in Batch 36 | Review and commit the two application paths separately, or explicitly exclude them from the intended release candidate. |
| ECharts advisory | `BOUNDED OWNER-ACCEPTED RISK` | One moderate direct finding through `2026-12-04`; no high/critical findings | Before the deadline, approve a separate ECharts 6.1.0 upgrade plus QA, or make a new explicit risk decision. Do not silently extend the current boundary. |
| Historical local-path exposure | `OWNER-ACCEPTED RESIDUAL RISK` | Five reachable historical commits remain; no rewrite was performed | Keep the documented acceptance, or authorize a separate backup-first history-cleanup project. No rewrite is part of Batch 36. |
| Pages settings / CI / deployment | `NOT PERFORMED` / release blocker | Local manual workflow only; no push, dispatch, or live URL | After all inventory and owner gates pass, configure Pages, push the reviewed commits, dispatch once, and verify the artifact and all four routes. |

### Final status

`NO-GO` for public GitHub/Pages publication.

The NO-GO is not based on the local dashboard design, KPI values, data
integrity, or Batch 35 mobile result. It is based on the unresolved exact-file
rights for all seven active branding assets and 34 retained screenshots, the
remaining source-derived release approvals, the dirty application source, and
the unperformed Pages publication sequence. No automatic publication approval
is granted.

## 5. Documentation and change boundary

Batch 36 updates only release/audit documentation and the private Persian
project reference outside this repository. It does not stage or commit:

- `web/src/pages/UrbanRuralView.tsx`;
- `web/src/styles.css`;
- any data, KPI, dependency, image, map, workflow, or build artifact; or
- any private Persian file into Git.

The exact documentation-only commit hash is returned in the batch handoff.
No GitHub push, Pages deployment, workflow dispatch, upload, history rewrite,
image deletion, or replacement was performed.
