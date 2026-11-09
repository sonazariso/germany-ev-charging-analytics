# GitHub Desktop and GitHub Pages deployment guide

## Batch 46 candidate handoff — 2026-11-09

The independent candidate is locally ready at commit
`9981819f07771440f51c67d3ab5d6b1c9423c03f` with the Pages base path
`/germany-ev-charging-dashboard/` and seven hash routes, including the
unnumbered `#quality` section. The manual workflow, artifact allow-list, and
dependency versions are preserved.

The public baseline remains the earlier four-route release. Batch 46 did not
push, upload, dispatch, deploy, modify the original remote, or rewrite
history. Deterministic checks and Pages-base HTTP smoke passed, but the
computer-use browser host was unavailable, so interactive desktop/mobile and
Console verification remains open. After explicit owner approval, publish
only this candidate and repeat the full live-route and browser checks.

## Batch 42 documentation-only follow-up — 2026-11-05

The public release is already verified at
<https://sonazariso.github.io/germany-ev-charging-dashboard/>. Batch 42 only
updates release-facing documentation. To publish the local documentation
commit later, review the public diff and then push it explicitly before
manually dispatching the existing Pages workflow.

The workflow is manual-only. After it succeeds, recheck the canonical URL,
all four hash routes, data/map/attribution files, four approved branding files,
desktop rendering, and real-device mobile behavior. Do not push the original
development history or force-push.

## Batch 41 verified public release — 2026-11-05

The first public release is now recorded as `RELEASE_PUBLIC_VERIFIED`.

- Repository: <https://github.com/sonazariso/germany-ev-charging-dashboard>
- Commit: `a04ce063b305e60d4b304efb02dc7fdaa7c84eb9`
- Successful run:
  <https://github.com/sonazariso/germany-ev-charging-dashboard/actions/runs/42016860923>
- Canonical dashboard:
  <https://sonazariso.github.io/germany-ev-charging-dashboard/>
- Report routes: `#national`, `#geographic`, `#urban-rural`, and
  `#fleet-charging`

The owner confirmed successful opening of all four routes on Mac and iPhone.
This is an owner-confirmed availability record, not an independent device or
live interaction test. The previous local mobile QA remains in
[`reports/batch35_mobile_responsive_qa.md`](../reports/batch35_mobile_responsive_qa.md).

For future maintenance, the workflow remains manually dispatched. Review the
Actions Node.js/runner warnings and the accepted `echarts@5.6.0` risk before
2026-12-04; do not treat either follow-up as a reason to alter this release
record or to upgrade dependencies without a separate authorization and QA.

## Batch 40 clean-candidate handoff — 2026-11-05

The ready-for-review candidate is
`../germany-ev-charging-analytics-release-candidate-20261105`. It is an
independent `main` repository with one root commit,
`a04ce063b305e60d4b304efb02dc7fdaa7c84eb9`, no remote, and no original
project history. The proposed future repository is
`sonazariso/germany-ev-charging-dashboard`; its Pages base path is
`/germany-ev-charging-dashboard/`.

No remote, repository, push, upload, dispatch, or deployment was performed.
After explicit owner approval, use only this candidate for the public step:

```bash
cd /Users/admin/dev/germany-ev-charging-analytics-release-candidate-20261105
git remote add origin git@github.com:sonazariso/germany-ev-charging-dashboard.git
git push -u origin main
```

Then configure **Settings → Pages → GitHub Actions**, run the manual
`Publish EV dashboard to GitHub Pages` workflow on `main`, and verify the
resulting `germany-ev-charging-dashboard` URL, four hash routes, data/map/
attribution files, four branding files, Console, desktop layout, and real
mobile layout. Do not push the original repository or force-push any history.

This guide describes the owner-controlled publication path. The public
repository is `https://github.com/sonazariso/germany-ev-charging-analytics`, but
the candidate Pages URL returned HTTP 404 on 2026-11-04. No live dashboard URL
is verified. Batch 28 corrected the stale hero-file guard locally; it did not
push, dispatch, deploy, or upload.

## Batch 38 publication boundary — 2026-11-05

The [Batch 38 report](../reports/batch38_sanitized_public_release.md) records
the separate responsive application commit and the blocked history-free
candidate at `../germany-ev-charging-analytics-release-candidate-20261105`.
The candidate intentionally contains no screenshots or branding files. Its
workflow checks only the four directly used branding files and cannot pass
until exact AI-generation provenance/terms and owner permission are recorded
and those files are added. The three unused sizes are not part of the
candidate guard.

Source/build/browser validation passed locally, but the exact derived-data/map
inventory and all publication/Pages gates remain open. Do not push the current
outgoing history, dispatch Pages, or claim a live URL.

## Before Push

1. Review `reports/batch25_web_only_migration_validation.md` and resolve every
   `PUBLICATION_NOT_READY` blocker.
2. Review and approve the smallest workflow-only correction in
   `.github/workflows/deploy-pages.yml`: the removed
   `dist/assets/ev-charging-hero.png` is no longer asserted. Batch 25.1 removed
   that asset; the correction has not been pushed.
3. Review the five historical commits containing personal absolute paths and
   decide whether an owner-approved history cleanup is required. Do not rewrite
   history from GitHub Desktop alone and do not force-push without an approved
   backup and coordinated plan.
4. Confirm redistribution terms for BNetzA, KBA, BBSR, the local GeoJSON and
   the supplied icon assets. MIT applies to project code, not automatically
   to source-derived data or third-party geometry.
5. Confirm the dependency-audit decision, GitHub Pages settings and the manual
   `workflow_dispatch` approval.

## GitHub Desktop

1. Open GitHub Desktop and add the local repository clone if it is not already
   listed.
2. Check `Repository → Repository settings → Remote` and verify the existing
   `origin` URL. Do not add a new remote.
3. Review the local Batch 25/26 commits and staged paths. Confirm that no raw XLSX,
   DuckDB/WAL, `.venv`, secret, private Persian file, build output or unrelated
   user file is selected.
4. After all blockers are resolved, use `Push origin` once. Do not force-push;
   stop and request a history/remote review if GitHub Desktop reports divergence.

## GitHub Pages

1. In the GitHub repository, open `Settings → Pages` and select `GitHub
   Actions` as the build/deployment source.
2. After the workflow file is present on the default branch, open Actions and
   run `Publish EV dashboard to GitHub Pages` manually on `main`.
3. Confirm the workflow's `npm ci`, `npm run check`, project-path build and
   generated-file guard all pass before accepting the deployment. A local build
   is insufficient evidence of deployment, even after the local guard fix.
4. Test `#national`, `#geographic`, `#urban-rural` and `#fleet-charging` at
   the resulting project URL. Check the JSON, GeoJSON, exact recolored icon and
   favicon requests in the browser network panel; no request should use a
   root-absolute path or mixed-content HTTP URL.
5. Record the exact verified URLs only after deployment, for example the base
   URL plus all four hash routes. Add a live URL to `README.md` only after the
   deployed pages and owner/legal review are confirmed.

The workflow is intentionally manual-only. A local build, a GitHub Desktop push,
or the existence of `.github/workflows/deploy-pages.yml` is not proof that a
site has been deployed.
