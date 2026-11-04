# GitHub Pages deployment boundary

The public repository is
`https://github.com/sonazariso/germany-ev-charging-analytics`. It contains a
manual-only workflow at `.github/workflows/deploy-pages.yml`, but that workflow
is a publication mechanism, not proof that a public site exists. On
2026-11-04 the candidate project URL
`https://sonazariso.github.io/germany-ev-charging-analytics/` returned HTTP 404.
No deployed dashboard or sharing URL is verified.

## Workflow behavior

- Trigger: `workflow_dispatch` only; there is no `push` or `pull_request`
  trigger.
- Build: `npm ci`, `npm run check`, and the real `npm run build` under `web/`
  using `web/package-lock.json` and Node.js 22.
- Base path: `VITE_BASE_PATH=/germany-ev-charging-analytics/` is supplied for
  this repository. Vite rewrites the favicon, bundled assets and runtime data
  paths for that project-site path.
- Artifact verification: the workflow checks that the HTML and both data files
  exist and rejects incompatible root-relative asset references. Its current
  local copy also checks for `dist/assets/ev-charging-hero.png`, which Batch
  25.1 removed from the active artifact; the guard is therefore stale and the
  workflow is not release-clean until an owner-approved workflow update is
  made. Batch 26 does not modify GitHub Actions.
- Navigation: the app uses `#national`, `#geographic` and `#urban-rural`, so it
  does not need server-side history fallback.
- Artifact: `web/dist/` is uploaded to the Pages artifact service and deployed
  only by the explicit manual workflow.

The exact recolored icon sizes and favicon are served from
`web/public/branding/`. Batch 25.1 removed the photographic hero/banner from
the active artifact, so only the header mark and favicon are loaded as brand
assets. Their URLs are derived from Vite's base URL; the analytical pages do
not depend on decorative imagery.

## Owner steps before dispatch

1. Resolve the stale hero-file guard in an owner-approved workflow change;
   do not treat a local build as a Pages deployment.
2. Complete [`docs/release-checklist.md`](release-checklist.md), including the
   privacy/history and source-license review.
3. Confirm the repository slug and Pages source/environment configuration.
4. Confirm that the tracked derived extracts, map geometry, screenshots (if
   any), and attribution are approved for publication.
5. Dispatch the workflow manually only after the owner has approved the
   checklist, history remediation and attribution/licensing decisions.
6. Inspect `/#national`, `/#geographic`, and `/#urban-rural` at the resulting
   project URL and record the exact verified URLs in the release handoff.

No deployment is run by local validation, `npm run build`, or a normal Git
push. Until the workflow succeeds and all three routes are checked, the
candidate URLs are not sharing URLs and must not be presented as live.
