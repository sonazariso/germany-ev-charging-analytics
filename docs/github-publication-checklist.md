# GitHub publication checklist

## Batch 41 verified public release — 2026-11-05

Result: `RELEASE_PUBLIC_VERIFIED`.

- [x] Public repository:
  <https://github.com/sonazariso/germany-ev-charging-dashboard>.
- [x] Public release commit:
  `a04ce063b305e60d4b304efb02dc7fdaa7c84eb9`, one independent zero-parent
  initial commit containing 46 files.
- [x] GitHub Actions run `42016860923` completed with `SUCCESS`.
- [x] Canonical Pages URL and all four hash-route URLs are recorded in the
  [Batch 41 release verification report](../reports/batch41_release_verification.md).
- [x] Owner confirmed all four routes opened on Mac and iPhone. This is not an
  independently performed device or live functional-interaction test.
- [x] The public tree excludes all 34 audited screenshots and the three
  unnecessary icon sizes (`icon-192.png`, `icon-512.png`, `icon-1024.png`).
- [x] The accepted `echarts@5.6.0` boundary remains unchanged through
  2026-12-04; no dependency update was made.

The workflow remains manual-only. The Actions Node.js/runner warnings are
maintenance follow-ups for a future release; they do not change this verified
release record.

## Batch 40 independent repository gate — 2026-11-05

Result: `RELEASE_NO_GO` for publication. The candidate is locally versioned
and ready for explicit owner approval; it is not connected to GitHub.

- [x] Candidate contains exactly 46 approved tracked files on a new `main`
  root commit: `a04ce063b305e60d4b304efb02dc7fdaa7c84eb9`.
- [x] Original project history, remotes, 34 screenshots, three unused icon
  sizes, private files, secrets, `node_modules`, and `dist` are absent.
- [x] Candidate workflow uses `/germany-ev-charging-dashboard/` and rejects
  unexpected production artifacts before upload.
- [x] Four branding hashes and source notices are preserved from Batch 39;
  application/data/KPI/design/dependency invariants passed review.
- [x] Candidate checks, fresh build, HTTP smoke, four routes, charts, map,
  source notices, Console, and 390px responsive evidence passed.
- [ ] Owner creates `sonazariso/germany-ev-charging-dashboard` and approves
  the exact candidate inventory.
- [ ] Owner configures the future remote, pushes `main` once, sets Pages to
  GitHub Actions, dispatches the manual workflow, and verifies the live four
  routes/assets on desktop and real mobile.

Do not push the original repository history. The accepted ECharts `5.6.0`
risk must be revisited before 2026-12-04. No remote, push, dispatch, upload,
or deployment was performed in Batch 40.

## Batch 39 sanitized candidate gate — 2026-11-05

Result: `RELEASE_NO_GO` for publication. The [Batch 39 report](../reports/batch39_public_release_blockers.md)
records the 46-file history-free candidate and exact release inventory.

- [x] Owner decisions recorded: keep ECharts `5.6.0` through 2026-12-04,
  preserve the approved design and four routes, exclude 34 screenshots and
  three unused icon sizes, and do not publish the original local history.
- [x] The four direct branding files are restored with the approved hashes;
  the owner’s AI-generation declaration and available Adobe/third-party
  evidence are recorded.
- [x] Exact CSV/JSON/GeoJSON files, hashes, source roles, attribution text,
  and required changed/derived notices are recorded.
- [x] Source and isolated candidate check/build validation passes; the
  four-file artifact guard passes.
- [x] Candidate scan passes: no screenshots, unused icons, raw workbooks,
  private reference, absolute local paths, Git history, `node_modules`, or
  `dist`.
- [ ] Create/select a separate sanitized public repository and authorize
  publication; the existing local history is not approved.
- [ ] Configure Pages, dispatch the manual workflow, verify the live artifact,
  and complete public four-route desktop/mobile checks.

No push, dispatch, upload, deployment, or history rewrite was performed.

## Batch 38 sanitized candidate gate — 2026-11-05

Result: `RELEASE_NO_GO`. See the [Batch 38 report](../reports/batch38_sanitized_public_release.md).

- [x] The Batch 35 responsive paths were validated and committed separately
  as `405fccae07e7be77aae9b799dc20d83c84ee58a0`.
- [x] A 42-file history-free candidate was prepared outside the repository;
  it contains no screenshots, image files, branding paths, raw workbooks,
  private docs, local paths, `node_modules`, or `dist`.
- [x] BNetzA, KBA/DL-DE, BBSR, and GeoJSON notices were preserved and the
  BBSR HTTP 503 caveat was recorded.
- [ ] Exact AI tool/account/terms and owner permission for the four direct
  branding hashes.
- [ ] Add the four cleared branding files and pass the candidate artifact
  guard; no silent replacement is authorized.
- [ ] Final approval of the exact derived CSV/JSON/map/coordinate inventory.
- [ ] Select the sanitized snapshot/new public repository or authorize a
  separate backup-first history cleanup.
- [ ] Approve Pages settings, push, manual dispatch, live URL, and public
  four-route verification after all preceding gates pass.

No push, dispatch, upload, deployment, asset mutation, dependency upgrade, or
history rewrite was performed.

## Batch 37 owner decision package — 2026-11-05

Result: `RELEASE_NO_GO`. The [Batch 37 decision package](../reports/batch37_publication_asset_decisions.md)
is the release owner’s decision layer.

- [x] All 34 screenshots and seven branding files are listed with exact paths, evidence, use, outgoing-history status, action, and remaining evidence.
- [x] The current public remote tree was distinguished from the 19 outgoing commits: only the older `web/public/favicon.svg` is currently public, while the current assets and deleted hero/source-icon blobs would be newly exposed by pushing the existing history.
- [ ] Choose a sanitized snapshot/new repository or separately approve a backup-first isolated history cleanup.
- [ ] Exclude all screenshots, or clear each retained screenshot exactly.
- [ ] Permission/attribution or cleared replacement for the four directly used brand files; decide the three unreferenced variants after guard review.
- [ ] Approve the exact source-derived data/map/coordinate inventory and notices, including the BBSR caveat.
- [ ] Validate and commit the two Batch 35 source paths separately.
- [ ] Approve Pages settings, push, manual workflow dispatch, live URL, and four-route checks only after all gates pass.

No push, dispatch, upload, deployment, asset mutation, dependency change, or
history rewrite was performed.

## Batch 36 audit status — 2026-11-05

Result: `RELEASE_NO_GO`. The full inventory and rights classifications are in
the [Batch 36 asset-rights audit](../reports/batch36_asset_rights_publication_audit.md).
Batch 35 owner-confirmed iPhone QA closes the real-device mobile gate. The
remaining exact-file rights gate covers 34 retained screenshots and seven
active branding files; all 41 remain `UNVERIFIED`. Screenshots are not in the
Pages artifact, while branding files are copied into it.

- [x] Current tracked tree, outgoing local history, and generated artifact were reviewed for the named asset classes.
- [x] Four route shells, local data/map/attribution/branding smoke, desktop hover, and owner-confirmed mobile QA are recorded.
- [ ] Exact screenshot and branding redistribution rights/attribution verified, or those files removed from the release inventory.
- [ ] Exact source-derived data/map/coordinate inventory and notices approved.
- [ ] Remaining Batch 35 application paths committed in a separate reviewed change.
- [ ] Pages settings, approved push, manual workflow dispatch, live URL, and public four-route checks completed.

No push, dispatch, upload, deployment, asset deletion/replacement, dependency
change, or history rewrite was performed.

## Batch 33 final preflight — 2026-11-04

Result: `RELEASE_NO_GO`. The owner accepted the documented historical paths,
accepted the `echarts@5.6.0` advisory only through `2026-12-04`, and authorized
publication conditionally after all gates pass. Local check/build/artifact
validation and independent desktop hover verification passed. Real-device
mobile QA, rights evidence for 34 retained screenshots and seven active brand
files, Pages configuration, CI, push, dispatch, and live-route verification
remain incomplete.

The exact evidence and conditional publication sequence are in the [Batch 33
final publication preflight](../reports/batch33_final_publication_preflight.md).

- [x] Current tracked tree and generated Pages artifact scanned for high-confidence secrets, private paths, raw workbooks, databases, and uncontrolled outputs.
- [x] Node/npm install, deterministic check, root build, and Pages-base build passed; audit remains one owner-accepted moderate direct ECharts finding through `2026-12-04`.
- [x] Four route shells and required data/map/attribution/branding assets passed local production smoke checks.
- [x] Desktop hover evidence was independently completed for all four routes.
- [ ] Real-device mobile portrait/landscape QA completed for all four routes.
- [ ] Exact screenshot and branding redistribution rights/attribution verified, or those files removed from the release inventory.
- [ ] Pages settings, approved push, manual workflow dispatch, live URL, and public four-route checks completed.

No push, dispatch, upload, or deployment was performed in Batch 33.

## Batch 32 final gate — 2026-11-04

Result: `BATCH32_READY_FOR_OWNER_SIGNOFF`; publication recommendation: **NO-GO
until owner/external gates clear**. Local Node/npm, lockfile, check, default
and Pages-base builds, generated artifact, four route shells, required assets,
workflow policy, source evidence, and history classification were rechecked.
The candidate Pages URL remains HTTP 404; no official sharing URL is verified.

The full matrix and exact conditional Push origin → Pages settings → manual
workflow → live verification sequence are in
[`reports/batch32_final_release_gate.md`](../reports/batch32_final_release_gate.md).

- [ ] Owner explicitly decides historical-path acceptance versus a separate backup-first rewrite project.
- [ ] Owner/legal reviewer approves the exact derived-data, coordinate/map, screenshot, branding, and source-notice inventory; BBSR availability was inconsistent (web source check HTTP 503; direct Node probe HTTP 200) and remains pending.
- [ ] Owner chooses ECharts `6.1.0` follow-up or expressly accepts `5.6.0` risk through `2026-12-04`.
- [ ] Owner supplies/independently confirms real mobile and desktop hover/click evidence, or explicitly accepts the missing checks.
- [ ] Owner approves the local workflow correction, public push, Pages source, manual dispatch, and live four-route verification.

No item above is checked on the owner’s behalf. No push, dispatch, upload, or
deployment has been performed.

## Batch 31 current assessment — 2026-11-04

Result: `BATCH31_PARTIAL`; publication recommendation: **NO-GO pending owner
and external gates**. Fresh Node 22/npm 10 validation, clean-checkout builds,
root/Pages-base preview smoke, route/asset checks, and workflow inspection
passed locally. The main `echarts@5.6.0` audit still has one moderate finding;
true mobile and independent desktop hover evidence is not verified; five
historical commits retain personal/private machine paths; exact derived-data,
map, screenshot, and brand redistribution approval is open; and no push,
workflow dispatch, or deployment occurred.

The full decision matrix, licensing table, path classification, QA protocol,
and command results for the local candidate are in
[`reports/batch31_publication_signoff.md`](../reports/batch31_publication_signoff.md).

- [ ] Owner decides history acceptance, backup-first rewrite, or sanitized new repository.
- [ ] Owner/legal reviewer approves the exact raw/derived/aggregated/map/screenshot/brand release inventory and source notices.
- [ ] Owner chooses ECharts 6.1.0 follow-up or expressly accepts the existing proposed risk through `2026-12-04`.
- [ ] Owner supplies real mobile and independent desktop hover/click screenshots for all four routes.
- [ ] Owner approves workflow, Pages settings, push, manual dispatch, and live-route verification.

## Batch 28 status snapshot — 2026-11-04

- Public repository: `https://github.com/sonazariso/germany-ev-charging-analytics`.
- Candidate Pages URL: `https://sonazariso.github.io/germany-ev-charging-analytics/`
  returned HTTP 404; no dashboard sharing URL is verified.
- The workflow is manual-only (`workflow_dispatch`) and was not dispatched.
- Batch 28 removed the stale `dist/assets/ev-charging-hero.png` assertion from
  the local workflow. The correction is not pushed and the workflow was not
  dispatched. Batch 27's handoff records a local `npm run check` and `npm run
  build` pass with Node.js 22.23.4; clean-checkout and dependency-audit gates
  remain open.

This supplemental checklist preserves the earlier publication gates. The
current release handoff is [`docs/release-checklist.md`](release-checklist.md),
and the current classification is recorded in
[`docs/publication-readiness.md`](publication-readiness.md). Nothing in Batch
28 publishes or synchronizes the project.

## Batch 29 dependency status — 2026-11-04

- Vite `7.1.7` was updated to `7.3.7`; the required locked `esbuild` version is
  `0.28.2`. Full and production-only audits no longer report Vite findings.
- `echarts@5.6.0` remains the one moderate production advisory
  ([GHSA-fgmj-fm8m-jvvx](https://github.com/advisories/GHSA-fgmj-fm8m-jvvx));
  its patched `6.1.0` release is a major upgrade and needs owner approval plus
  separate visual compatibility QA.
- Root and Pages-base builds, four-route browser QA at 100% zoom, HTTP asset
  probes and deterministic data fingerprints passed. The release remains
  blocked by the ECharts decision and the independent history, licensing, Pages
  settings, workflow approval and deployment gates.

## Documentation and analytical review

- [ ] README and all English documentation reviewed for accuracy and clarity.
- [ ] Reproducibility commands run from a clean checkout.
- [ ] All headline metrics reconcile to a named report or read-only query.
- [ ] KPI denominators, grains, and source dates reviewed.
- [ ] Provisional geographic mappings clearly marked.
- [ ] BBSR is described accurately as a separate reference only; no unapproved KBA enrichment or KPI is presented as complete.
- [ ] Dashboard and screenshot review completed.
- [ ] All four real reports and their routes, inputs, KPI definitions, and
  limitations are reviewed: `/#national`, `/#geographic`, `/#urban-rural`, and
  `/#fleet-charging`.

## Security and repository hygiene

- [ ] No secrets, credentials, tokens, cookies, or private keys are present.
- [ ] No personal filesystem paths appear in tracked documentation or generated reports.
- [ ] No raw XLSX workbooks are staged.
- [ ] No DuckDB database, WAL, temporary database, virtual environment, or compiled binary is staged.
- [ ] No uncontrolled CSV exports or large query dumps are staged.
- [ ] No local machine-specific settings are staged.
- [ ] .gitignore behavior verified with git check-ignore and staged-path review.

## Source and licensing review

- [ ] BNetzA CC BY 4.0 attribution is present where required.
- [ ] KBA Datenlizenz Deutschland – Namensnennung 2.0 attribution is present where required.
- [ ] Code license and source-data licenses are kept distinct.
- [ ] Source-derived extracts, identifiers, coordinates, screenshots, and historical workbook publication rights are reviewed.
- [ ] BBSR Datenlizenz Deutschland – Namensnennung – Version 2.0 attribution and change notice are retained for the tracked derived reference.
- [ ] Any future BBSR/KBA enrichment or historical-workbook publication license is reviewed before use.

## Code and dependency review

- [ ] Python scripts run without undocumented dependencies.
- [ ] requirements-phase03.txt matches the supported DuckDB environment.
- [ ] Read-only validation and database-lock behavior are documented.
- [ ] Source-aware joins and multi-snapshot behavior are reviewed.
- [ ] No memory, thread, or disk limits were introduced without approval.
- [ ] No destructive database operation is triggered by a standard analysis command.
- [ ] The owner reviews the local workflow correction, then a clean Node.js 22
  run confirms that the Pages generated-file guard matches the current
  artifact and does not require the removed hero asset. Batch 27's local
  `npm run check` and `npm run build` evidence is recorded separately.

## History and publication approval

- [ ] Local Git history reviewed for sensitive or unexpected files.
- [ ] Git status and staged paths are clean and intentional.
- [ ] No remote was added by an automated or local workflow.
- [ ] Final user approval obtained before creating a remote, pushing, uploading, or publishing.

## Batch 24 implementation references

- [ ] Review [`docs/setup.md`](setup.md) and the actual `web/package-lock.json`.
- [ ] Review [`docs/web-user-guide.md`](web-user-guide.md) and
  [`docs/kpi-summary.md`](kpi-summary.md).
- [ ] Review [`docs/attribution.md`](attribution.md) and
  [`docs/license-choice.md`](license-choice.md).
- [ ] Review the manual-only [`docs/github-pages.md`](github-pages.md) boundary;
  do not dispatch `.github/workflows/deploy-pages.yml` without explicit owner
  approval.
- [ ] Record exact verified URLs for `/#national`, `/#geographic`,
  `/#urban-rural`, and `/#fleet-charging` only after deployment; do not record
  the unverified candidate URL as live.
