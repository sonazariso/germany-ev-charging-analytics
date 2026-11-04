# GitHub Pages deployment boundary

The repository contains a manual-only workflow at
`.github/workflows/deploy-pages.yml`. It is a publication mechanism, not proof
that a public site exists.

## Workflow behavior

- Trigger: `workflow_dispatch` only; there is no `push` or `pull_request`
  trigger.
- Build: `npm ci`, `npm run check`, and the real `npm run build` under `web/`
  using `web/package-lock.json` and Node.js 22.
- Base path: `VITE_BASE_PATH=/germany-ev-charging-analytics/` is supplied for
  this repository. Vite rewrites the favicon, bundled assets and runtime data
  paths for that project-site path.
- Artifact verification: the workflow checks that the HTML and both data files
  exist and rejects incompatible root-relative asset references.
- Navigation: the app uses `#national`, `#geographic` and `#urban-rural`, so it
  does not need server-side history fallback.
- Artifact: `web/dist/` is uploaded to the Pages artifact service and deployed
  only by the explicit manual workflow.

The exact recolored icon sizes and favicon are served from
`web/public/branding/`; the existing approved hero visual remains under
`web/public/assets/`. The header mark, favicon and hero URL are all derived from
Vite's base URL. The hero is used only as a cropped decorative banner; the
analytical pages do not depend on it.

## Owner steps before dispatch

1. Complete [`docs/release-checklist.md`](release-checklist.md), including the
   privacy/history and source-license review.
2. Confirm the repository slug and Pages source/environment configuration.
3. Confirm that the tracked derived extracts, map geometry, screenshots (if
   any), and attribution are approved for publication.
4. Dispatch the workflow manually only after the owner has approved the
   checklist, history remediation and attribution/licensing decisions.
5. Inspect all three hash pages at the resulting project URL and record the URL
   and verification evidence in the release handoff.

No deployment is run by local validation, `npm run build`, or a normal Git
push. The current repository has no live URL claimed in its documentation.
