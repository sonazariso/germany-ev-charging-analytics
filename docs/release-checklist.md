# Release checklist

## Batch 46 updated sanitized candidate — 2026-11-09

Result: `LOCAL_RELEASE_CANDIDATE_READY; PUBLIC_BASELINE_UNCHANGED`.

- [x] Independent candidate contains 55 tracked files and local commit
  `9981819f07771440f51c67d3ab5d6b1c9423c03f`.
- [x] Six approved report routes plus unnumbered `#quality` are included;
  Reports 06 and 08 are absent.
- [x] Existing design, navigation, four direct branding files, map, Pages base
  path, dependency versions, and ECharts `5.6.0` are preserved.
- [x] Sanitized public extracts and manifest exclude raw workbooks, DuckDB/WAL,
  private paths, internal reports, source-preparation modules, secrets,
  screenshots, and unused icon sizes.
- [x] Data/KPI/privacy checks, deterministic check, production build,
  Pages-base artifact/HTTP smoke, and static privacy scans passed.
- [ ] Interactive desktop/mobile browser and Console QA remains open because
  the computer-use browser host was unavailable in this session.
- [ ] Owner-approved push, workflow dispatch, deployment, and live public-route
  verification remain intentionally unperformed.

The original private project remains separate from the sanitized candidate. Do
not add its remote, rewrite its history, or publish from the original project.

## Batch 42 documentation-only follow-up — 2026-11-05

Result remains `RELEASE_PUBLIC_VERIFIED`.

- [x] Public README documents the objective, analytical questions, official
  sources, preparation/validation approach, four views, technologies, live
  link, limitations, setup, and license/attribution references.
- [x] Public snapshot status records the verified release rather than
  `RELEASE_NO_GO`.
- [x] Public attribution separates ChatGPT generation declaration, Adobe
  publish-kit/export evidence, exact hashes, and contractual terms without
  inventing missing generation history.
- [x] Four approved branding files and all exclusions remain unchanged; no
  screenshots or new assets were added.
- [x] No application, KPI, dataset, dependency, redesign, automatic push,
  automatic deployment, or history rewrite occurred.

The local public documentation commit requires an explicit push before these
docs are visible on the remote. The existing Pages workflow remains manual;
re-run it after a future approved push and recheck all four public routes.

Use this checklist for a future public GitHub/Pages release. A checked item
must be supported by current evidence; do not mark a gate complete because a
file merely exists.

## Batch 41 verified public release — 2026-11-05

Result: `RELEASE_PUBLIC_VERIFIED`. The complete handoff is in the
[Batch 41 release verification report](../reports/batch41_release_verification.md).

- [x] Public repository verified:
  <https://github.com/sonazariso/germany-ev-charging-dashboard>.
- [x] Release commit verified as the 46-file, zero-parent initial commit:
  `a04ce063b305e60d4b304efb02dc7fdaa7c84eb9`.
- [x] GitHub Actions run `42016860923` verified with `SUCCESS` and a Pages
  deployment URL.
- [x] Canonical dashboard and all four report URLs recorded.
- [x] Owner confirmed all four routes opened successfully on Mac and iPhone;
  this is not an independent device/functional test.
- [x] The 34 screenshots and unnecessary `icon-192.png`, `icon-512.png`, and
  `icon-1024.png` files are absent from the public release.
- [x] No source, design, KPI, data, dependency, or history change was made in
  this documentation batch.

Maintenance remains: revisit the accepted `echarts@5.6.0` risk before
2026-12-04, review the Actions Node.js/runner warnings, and repeat the public
route/asset checks after material changes.

## Batch 40 independent repository gate — 2026-11-05

Result: `RELEASE_NO_GO` for publication; the local candidate repository is
complete for owner review. See the [Batch 40 final preparation report](../reports/batch40_final_publication_preparation.md).

- [x] Candidate contains exactly 46 approved files and one new root commit on
  `main`: `a04ce063b305e60d4b304efb02dc7fdaa7c84eb9`.
- [x] Original history and remotes are absent from the candidate; the source
  repository remains unchanged and unconnected.
- [x] All 34 screenshots and three unused branding sizes are excluded; the
  four direct branding hashes are preserved.
- [x] Candidate workflow uses `/germany-ev-charging-dashboard/` and verifies
  only the intended production artifact files.
- [x] `npm ci`, `npm run check`, fresh production build, HTTP smoke, four
  routes, charts, map, source notices, Console, and 390px responsive checks
  passed. Only the known ECharts `5.6.0` listener advisories remain.
- [ ] Owner approves the exact candidate/source inventory and creates the
  proposed GitHub repository.
- [ ] Owner adds the future remote, pushes once, configures Pages, dispatches
  the manual workflow, and verifies the live desktop/mobile release.

Do not call the release public or `RELEASE_GO` until the unchecked owner and
live-public gates are complete. Revisit ECharts `5.6.0` before 2026-12-04.

## Batch 39 release-candidate gate — 2026-11-05

Result: `RELEASE_NO_GO` for publication; candidate preparation gates are
complete. See the [Batch 39 report](../reports/batch39_public_release_blockers.md).

- [x] Owner decisions recorded: preserve the design/routes, keep ECharts
  `5.6.0` through `2026-12-04`, exclude all 34 screenshots and three unused
  icon sizes, and do not publish the original Git history.
- [x] Four direct branding files restored to the candidate with exact hashes
  and the owner’s AI-generation declaration recorded.
- [x] Exact candidate data/GeoJSON inventory, source roles, attribution text,
  and KBA/BBSR changed-data notices documented.
- [x] Source and isolated-candidate `npm run check` and Pages-base builds pass;
  the four-file candidate branding guard passes.
- [x] Candidate inventory scan passes: 46 files, no screenshots, unused icon
  sizes, raw workbooks, private reference, local paths, `.git`, `node_modules`,
  or generated `dist`.
- [x] Existing desktop/mobile responsive and four-route evidence is preserved;
  no application, data, KPI, design, or dependency change was made.
- [ ] Select/create the future public repository and authorize publication;
  do not use the original local history.
- [ ] Verify Pages settings, public CI/workflow dispatch, deployment, live
  HTTP assets, and all four public routes.

No remote, push, upload, dispatch, deployment, or history rewrite was
performed.

## Batch 38 sanitized candidate gate — 2026-11-05

Result: `RELEASE_NO_GO`. The [Batch 38 report](../reports/batch38_sanitized_public_release.md)
is the current gate record.

- [x] Separate Batch 35 application commit: `405fccae07e7be77aae9b799dc20d83c84ee58a0`.
- [x] Independent 42-file sanitized candidate prepared outside the worktree;
  no screenshots, image assets, branding paths, raw workbooks, private docs,
  secrets, history, `node_modules`, or `dist` are included.
- [x] Minimal source notices and source-derived dashboard inputs are present;
  exact final redistribution approval remains open.
- [ ] Record exact AI branding tool/account/terms and owner permission for the
  four direct hashes, or provide cleared replacements.
- [ ] Add the four cleared files and pass the four-file candidate artifact
  guard; retain the approved visual appearance.
- [ ] Clear the exact BNetzA/KBA/BBSR/GeoJSON/derived-data/coordinate
  inventory and required notices.
- [ ] Choose the sanitized public repository or separately authorize a
  backup-first history-cleanup project.
- [ ] Reconfirm ECharts `5.6.0` before 2026-12-04, then approve Pages settings,
  push, dispatch, deployment, and live four-route verification.

No push, dispatch, upload, deployment, asset deletion/replacement, dependency
upgrade, or history rewrite was performed.

## Batch 37 owner decision package — 2026-11-05

Result: `RELEASE_NO_GO`. Use the [Batch 37 decision package](../reports/batch37_publication_asset_decisions.md)
as the actionable owner gate for the 41 visual assets and outgoing history.

- [x] Complete owner decision table for all 34 screenshots and seven branding files.
- [ ] Choose a sanitized snapshot/new public repository, or separately approve a backup-first isolated history cleanup; do not accept the existing 19-commit history by default.
- [ ] Exclude all 34 screenshots, or provide exact capture/source/brand rights for every retained file.
- [ ] Clear the four directly used branding files with exact permission/attribution, or authorize cleared replacements.
- [ ] Exclude the three unreferenced icon sizes after workflow/asset-guard review, or clear and retain them.
- [ ] Resolve the deleted hero/source-icon blobs in the public-history strategy; a normal deletion commit is insufficient.
- [ ] Approve the exact BNetzA/KBA/BBSR/GeoJSON/derived-data/coordinate inventory and required notices.
- [ ] Validate and commit the two Batch 35 application paths separately.
- [ ] Resolve the ECharts decision before `2026-12-04`, then complete Pages settings, approved push, manual dispatch, deployment, and four-route verification.

No asset deletion/replacement, application change, dependency change, push,
dispatch, upload, deployment, or history rewrite was performed.

## Batch 36 audit status — 2026-11-05

Result: `RELEASE_NO_GO`. Batch 35’s owner-confirmed iPhone QA is now complete
and the mobile gate is `MOBILE_QA_VERIFIED`. Batch 36 completed the exact
inventory of 34 retained screenshots and seven active branding files, but all
41 remain `UNVERIFIED` for redistribution. The screenshots are not in the
Pages artifact; the branding files are. The full evidence is in the
[Batch 36 audit report](../reports/batch36_asset_rights_publication_audit.md).

- [x] Four local hash routes and the Pages-subpath artifact load from the local production preview.
- [x] `npm ci`, deterministic check, root build, and Pages-base build passed in the existing Batch 33–35 evidence.
- [x] Desktop hover/tooltips were verified independently on all four routes.
- [x] Real-device mobile QA was owner-confirmed on an iPhone for all four routes in Batch 35.
- [ ] Exact screenshot and branding rights/attribution verified or the files excluded.
- [ ] Exact source-derived data/map/coordinate release inventory and required notices approved.
- [ ] Remaining Batch 35 application paths reviewed and committed separately.
- [ ] Pages settings, push, manual dispatch, and live four-route verification completed.

No asset deletion/replacement, dependency change, push, dispatch, upload,
deployment, or history rewrite was performed.

## Batch 33 final publication preflight — 2026-11-04

Result: `RELEASE_NO_GO`. The local production artifact, source-term evidence,
current-tree privacy scan, and desktop hover pass are complete. The owner
accepted the historical-path exposure and the direct ECharts moderate advisory
through `2026-12-04`, but publication remains conditional on real-device
mobile QA and verified rights/attribution for 34 retained screenshots and
seven active branding files.

- [x] Four local hash routes and the Pages-subpath artifact load from the LAN production preview.
- [x] `npm ci`, deterministic check, root build, and Pages-base build passed; audit boundary is recorded.
- [x] Desktop hover/tooltips were verified independently on all four routes.
- [x] Current tracked files, reachable history classification, and generated artifact were reviewed; no history rewrite was performed.
- [ ] Real-device mobile portrait/landscape QA completed for all four routes.
- [ ] Exact screenshot and branding rights/attribution verified or the files excluded.
- [ ] Pages settings, push, manual dispatch, and live four-route verification completed.

The LAN preview is `http://192.168.178.67:4178/germany-ev-charging-analytics/`.
The full matrix and conditional one-time publication procedure are in the
[Batch 33 final publication preflight](../reports/batch33_final_publication_preflight.md).
No push, dispatch, upload, or deployment was performed.

## Batch 32 final gate — 2026-11-04

Result: `BATCH32_READY_FOR_OWNER_SIGNOFF`; publication status: **NO-GO** until
the owner resolves every pending decision. The detailed matrix, exact four
routes, rights inventory, path classification, ECharts boundary, and one-time
publication procedure are in
[`reports/batch32_final_release_gate.md`](../reports/batch32_final_release_gate.md).

- [ ] Choose historical-path acceptance or authorize a separate backup-first history-cleanup project.
- [ ] Approve the exact BNetzA/KBA/BBSR/GeoJSON/derived-data/coordinate/screenshot/branding release inventory and required notices.
- [ ] Choose ECharts risk acceptance through `2026-12-04` or authorize a separate `6.1.0` upgrade and fresh QA.
- [ ] Supply or independently confirm real-mobile portrait/landscape and desktop hover/click QA for all four reports, or explicitly accept the limited initial-release risk.
- [ ] Approve the exact local Pages workflow correction, public push, Pages source `GitHub Actions`, manual dispatch, and live-route verification.

Do not check any of these on the owner’s behalf. The local production artifact
and route/asset smoke checks pass, but they are not evidence of owner approval,
GitHub CI, Pages settings, deployment, real-device QA, or a live sharing URL.

## Exact one-time publication sequence (conditional; not performed)

Only after every Batch 32 decision is explicitly recorded:

1. In GitHub Desktop, open the correct local repository and `main` branch;
   recheck outgoing commits against `origin/main`, the exact file list, staged
   paths, and absence of rejected/raw/private assets; choose **Push origin**.
2. In GitHub **Settings → Pages → Build and deployment**, set **Source:
   GitHub Actions** and verify the intended repository/Pages environment.
3. In **Actions → Publish EV dashboard to GitHub Pages → Run workflow**, select
   the reviewed `main` branch and dispatch once. The trigger is manual-only.
4. Require a green conclusion and verify the workflow artifact, official
   deployment URL, project subpath, all JSON/GeoJSON/attribution/brand assets,
   and all four routes in desktop and real mobile browsers.
5. Share the official URL and its four verified hash deep links only after the
   HTTP checks pass. The current candidate URL is HTTP 404 and is not live.

If unapproved data or assets appear, stop sharing the URL, disable the named
workflow and Pages source in the GitHub UI, remove/replace the item in an
owner-reviewed commit, and do not re-dispatch until the release inventory is
approved. Do not perform an emergency history rewrite or force-push without a
verified backup and separate owner authorization.

## Documentation and analytical integrity

- [ ] Root README, architecture, setup, user guide, KPI summary, limitations,
  methodology, and source links reviewed together.
- [ ] All 59 KPI IDs and readiness statuses reconcile to the canonical register.
- [ ] The 24 provisional geographic qualifications, BBSR 2025 vintage,
  Trier `07211` treatment, and Hanau/Main-Kinzig decision are visible.
- [ ] Baseline totals reconcile: 117,662 equipment, 211,253 points,
  9,215.4173 MW, 156,155 / 14,148 / 34,000 / 6,950 power bands, and the
  national versus 16-state KBA distinction.

## Web verification

- [ ] `npm ci`, `npm run check`, and `npm run build` pass in a clean checkout.
- [ ] All four local hash pages load from the production preview.
- [ ] National, geographic, urban/rural and fleet/charging regional-distribution
  pages are inspected
  at 1440×900, 1920×1080, and 2560×1600 at 100% zoom where the host supports
  those viewports.
- [ ] No horizontal overflow, unintended nested scroll, clipped header,
  overlapping legend, or unreadable chart label is present.
- [ ] Donut selection, map hover/selection, 16-state fleet share-difference
  chart and metric toggle, keyboard sorting, focus-visible outlines, tooltips,
  and hash navigation are verified.
- [ ] The Pages-subpath build is rehearsed with the real repository slug;
  favicon, header icon and JSON requests load below that path, with no
  unexpected image hero/banner request.
- [ ] The owner-approved Pages workflow commit is tested in CI; its generated-
  file guard matches the current artifact and does not require the hero asset
  removed in Batch 25.1. Batch 28 verified this condition statically in the
  local workflow file but did not push or dispatch it.
- [ ] Actual screenshots, if retained, have informative filenames, alt text,
  source dates, and owner approval. No mock/AI image is used as evidence.

## Privacy and repository hygiene

- [ ] Tracked files and all Git history were audited for secrets, credentials,
  personal paths, private notes, raw XLSX, DuckDB/WAL/backups, logs, binaries,
  and uncontrolled exports.
- [ ] `git check-ignore` behavior and the staged file list were reviewed.
- [ ] `web/public/` and `web/dist/` contain no raw source records, credentials,
  or private paths.
- [ ] Source/reference/DuckDB checksums are unchanged by documentation and web
  work.

## Licensing and approval

- [ ] MIT code-license intent is confirmed.
- [ ] BNetzA, KBA, BBSR, and map-geometry attribution/reuse review is approved.
- [ ] Redistribution of tracked derived extracts, identifiers, coordinates,
  screenshots, and any historical workbook artifacts is approved.
- [ ] Owner approval covers the Adobe-supplied decorative icon assets and their
  redistribution terms.
- [ ] `npm audit --json` and `npm audit --omit=dev` have no unresolved
  dependency advisory, or the owner has recorded an explicit risk decision and
  upgrade plan. Batch 29 resolved the Vite 7.1.7 advisories with Vite 7.3.7;
  the full and production-only audits still report the moderate ECharts
  advisory, whose 6.1.0 fix is a major upgrade requiring owner approval.
- [ ] GitHub Pages repository/environment configuration is approved.
- [ ] Owner explicitly approves the manual workflow dispatch.

## Handoff

- [ ] Record the local commit SHA, build/check results, checksums, screenshots
  (if any), final status codes, and the live URL only after deployment.
- [ ] Record exact verified URLs for `/#national`, `/#geographic`,
  `/#urban-rural`, and `/#fleet-charging`; an expected project URL or HTTP 404
  is not deployment evidence.
- [ ] Confirm that no remote, push, upload, or deployment occurred before that
  approval.
