# GitHub Pages deployment boundary

The repository contains a manual-only workflow at
`.github/workflows/deploy-pages.yml`. It is a publication mechanism, not proof
that a public site exists.

## Workflow behavior

- Trigger: `workflow_dispatch` only; there is no `push` or `pull_request`
  trigger.
- Approval gate: the dispatcher must check `confirm_publication`.
- Build: `npm ci` and the real `npm run build` under `web/` using
  `web/package-lock.json` and Node.js 22.23.4.
- Base path: `VITE_BASE_PATH=/<repository-name>/`, supplied from the GitHub
  repository name. Vite rewrites the favicon and runtime data paths for that
  project-site path.
- Navigation: the app uses `#national` and `#geographic`, so it does not need
  server-side history fallback.
- Artifact: `web/dist/` is uploaded to the Pages artifact service and deployed
  only by the explicit manual workflow.

## Owner steps before dispatch

1. Complete [`docs/release-checklist.md`](release-checklist.md), including the
   privacy/history and source-license review.
2. Confirm the repository slug and Pages source/environment configuration.
3. Confirm that the tracked derived extracts, map geometry, screenshots (if
   any), and attribution are approved for publication.
4. Dispatch manually with the approval checkbox enabled.
5. Inspect both hash pages at the resulting project URL and record the URL and
   verification evidence in the release handoff.

No deployment is run by local validation, `npm run build`, or a normal Git
push. The current repository has no live URL claimed in its documentation.
