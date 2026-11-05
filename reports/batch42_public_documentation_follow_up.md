# Batch 42 — public portfolio README and release-status follow-up

Date: 2026-11-05

Result: `DOCUMENTATION_ONLY_PUBLIC_FOLLOW_UP` after the verified
`RELEASE_PUBLIC_VERIFIED` release in Batch 41.

## Objective and scope

This batch reconciles the release-facing documentation with the verified public
repository and live dashboard. It does not change application source, data or
KPI values, map geometry, branding bytes, dependency versions, screenshots,
workflow logic, Git history, remotes, or deployment state.

The public repository inspected for this work is:

- Local directory: `/Users/admin/dev/germany-ev-charging-analytics-release-candidate-20261105`
- Repository: <https://github.com/sonazariso/germany-ev-charging-dashboard>
- Dashboard: <https://sonazariso.github.io/germany-ev-charging-dashboard/>
- Verified release commit: `a04ce063b305e60d4b304efb02dc7fdaa7c84eb9`
- Verified deployment: <https://github.com/sonazariso/germany-ev-charging-dashboard/actions/runs/42016860923>

The public repository was clean at the start of the documentation pass, with
`origin` pointing to the expected repository and `origin/main` at the verified
release commit. The follow-up documentation commit is local until explicitly
pushed.

## Public documentation changes

- `README.md` is now a portfolio README describing the objective, analytical
  questions, official German sources, preparation and reconciliation controls,
  four interactive report views, actual package versions, live links, local
  setup, limitations, and licensing/attribution references.
- `SNAPSHOT_STATUS.md` now records `RELEASE_PUBLIC_VERIFIED`, the exact release
  commit and successful workflow, the four routes, the sanitized repository
  boundary, the owner-confirmed Mac/iPhone availability limitation, and the
  maintenance boundary.
- `ATTRIBUTION.md` now describes the public release rather than an unpublished
  candidate. It preserves all approved image hashes and exclusions, and
  distinguishes the owner’s ChatGPT generation declaration, the separate
  Adobe publish-kit/export byte-match record, exact file identity, and service
  terms without inventing missing generation history.

The release boundary remains 46 files: four approved direct runtime branding
files, no audited screenshots, no `icon-192.png`, `icon-512.png`, or
`icon-1024.png`, and no additional assets added by this batch.

## Original and private documentation changes

The original project now records the follow-up in:

- `PROJECT_STATUS.md`
- `CHANGELOG.md`
- `docs/github-pages.md`
- `docs/attribution.md`
- `docs/publication-readiness.md`
- `docs/deployment-github-pages.md`
- `docs/release-checklist.md`
- `docs/license-choice.md`
- `docs/limitations.md`
- `docs/reproducibility.md`
- `docs/roadmap.md`
- `docs/decisions.md`
- `reports/batch42_public_documentation_follow_up.md`

The private Persian project reference was updated outside Git at
`../germany-ev-charging-analytics-private/Germany_EV_Charging_KPI_Catalog_FA.md`.
It remains outside the public repository and is not staged or committed in the
original project.

## Release facts retained

- The four public routes remain `#national`, `#geographic`, `#urban-rural`,
  and `#fleet-charging`.
- The owner’s Mac/iPhone confirmation remains an availability statement, not
  an independently performed device or live-interaction test.
- `echarts@5.6.0` remains unchanged under the accepted risk boundary through
  `2026-12-04`.
- Historical Batch 40/39 `RELEASE_NO_GO` sections remain historical evidence;
  the current release state is `RELEASE_PUBLIC_VERIFIED`.

## Required validation and handoff

Run the public repository checks from `web/`:

```bash
npm ci
npm run check
VITE_BASE_PATH=/germany-ev-charging-dashboard/ npm run build
```

Review both Git diffs and staged paths, verify the approved image hashes and
excluded paths, then create separate local documentation commits in the public
and original repositories. Do not push or dispatch automatically.

To publish the local public-documentation follow-up later:

```bash
cd /Users/admin/dev/germany-ev-charging-analytics-release-candidate-20261105
git push origin main
gh workflow run deploy-pages.yml --repo sonazariso/germany-ev-charging-dashboard --ref main
gh run watch --repo sonazariso/germany-ev-charging-dashboard --exit-status
```

After the manual workflow succeeds, recheck the canonical dashboard and all
four hash routes, generated data/map/attribution files, branding files,
desktop layout, and real-device mobile behavior. The existing release commit
and workflow evidence must remain unchanged as the release baseline.
