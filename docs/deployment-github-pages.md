# GitHub Desktop and GitHub Pages deployment guide

This guide describes the owner-controlled publication path. Batch 25 created
the local workflow and validates the artifact, but it did not push, dispatch,
deploy or claim a live URL.

## Before Push

1. Review `reports/batch25_web_only_migration_validation.md` and resolve every
   `PUBLICATION_NOT_READY` blocker.
2. Review the five historical commits containing personal absolute paths and
   decide whether an owner-approved history cleanup is required. Do not rewrite
   history from GitHub Desktop alone and do not force-push without an approved
   backup and coordinated plan.
3. Confirm redistribution terms for BNetzA, KBA, BBSR, the local GeoJSON and
   the supplied hero/icon assets. MIT applies to project code, not automatically
   to source-derived data or third-party geometry.
4. Confirm the dependency-audit decision, GitHub Pages settings and the manual
   `workflow_dispatch` approval.

## GitHub Desktop

1. Open GitHub Desktop and add the local repository clone if it is not already
   listed.
2. Check `Repository → Repository settings → Remote` and verify the existing
   `origin` URL. Do not add a new remote.
3. Review the local Batch 25 commit and staged paths. Confirm that no raw XLSX,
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
   generated-file guard all pass before accepting the deployment.
4. Test `#national`, `#geographic` and `#urban-rural` at the resulting project
   URL. Check the JSON, GeoJSON, hero, exact recolored icon and favicon requests
   in the browser network panel; no request should use a root-absolute path or
   mixed-content HTTP URL.
5. Add a live URL to `README.md` only after the deployed pages and owner/legal
   review are confirmed.

The workflow is intentionally manual-only. A local build, a GitHub Desktop push,
or the existence of `.github/workflows/deploy-pages.yml` is not proof that a
site has been deployed.
