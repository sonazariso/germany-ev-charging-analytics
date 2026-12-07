# Batch 41 — record verified public release

Date: 2026-11-05

Result: `RELEASE_PUBLIC_VERIFIED`

This report records the first public release of the sanitized Germany EV
charging dashboard. The public repository, release commit, successful Pages
workflow, canonical dashboard URL, and owner-confirmed route availability are
recorded below. This Batch changes documentation only: no dashboard source,
design, KPI, data, dependency, or Git history was changed.

## Canonical public links

| Item | URL |
|---|---|
| Public repository | <https://github.com/sonazariso/germany-ev-charging-dashboard> |
| Release commit | <https://github.com/sonazariso/germany-ev-charging-dashboard/commit/a04ce063b305e60d4b304efb02dc7fdaa7c84eb9> |
| GitHub Actions run | <https://github.com/sonazariso/germany-ev-charging-dashboard/actions/runs/42016860923> |
| Canonical dashboard | <https://sonazariso.github.io/germany-ev-charging-dashboard/> |

The four canonical report URLs are:

| Report | URL |
|---|---|
| National Summary | <https://sonazariso.github.io/germany-ev-charging-dashboard/#national> |
| Geographic View | <https://sonazariso.github.io/germany-ev-charging-dashboard/#geographic> |
| Urban vs. Rural Charging Infrastructure | <https://sonazariso.github.io/germany-ev-charging-dashboard/#urban-rural> |
| EV Fleet & Charging Regional Distribution | <https://sonazariso.github.io/germany-ev-charging-dashboard/#fleet-charging> |

## Public repository and workflow verification

The public GitHub repository was checked on 2026-11-05 and is shown as public
on `main`. The release commit is:

```text
a04ce063b305e60d4b304efb02dc7fdaa7c84eb9
```

The public commit page reports 46 files changed and zero parents. The local
sanitized candidate independently reports 46 tracked files, one commit, a
zero-parent initial commit, and a clean working tree. The release tree is the
independent sanitized snapshot; the original local project history is not
part of the public release.

The specified GitHub Actions run was manually triggered on 2026-11-05 and
reports `Success`:

```text
Run:       42016860923
Workflow:  Publish EV dashboard to GitHub Pages
Commit:    a04ce063b305e60d4b304efb02dc7fdaa7c84eb9
Result:    SUCCESS
```

The run page exposes the GitHub Pages deployment URL and a generated
`github-pages` artifact. The workflow remains manual-only. Its page also
shows the current GitHub Actions Node.js 20 deprecation/forced-Node-24
warning and the Ubuntu runner migration notice; these are maintenance items,
not release failures.

## Owner-confirmed live availability

The owner explicitly confirmed that all four public report routes opened
successfully on both a Mac and an iPhone:

- `#national`
- `#geographic`
- `#urban-rural`
- `#fleet-charging`

This is recorded as `OWNER_CONFIRMED_LIVE_ROUTES` and
`OWNER_CONFIRMED_LIVE_AVAILABILITY`. It is not an independently performed
device test by this documentation pass, and no new device screenshot or
independent live functional-interaction claim is made. The previous local
mobile functional QA remains documented separately in
[`reports/batch35_mobile_responsive_qa.md`](batch35_mobile_responsive_qa.md).

## Sanitized release inventory

The public release contains the approved 46-file sanitized repository with
one independent initial commit. The public tree includes only the four direct
runtime branding files:

- `favicon.ico`
- `icon-32.png`
- `icon-64.png`
- `icon-180.png`

The following were not introduced into the public release:

- all 34 audited visual-QA screenshots; and
- the three unnecessary, unreferenced icon sizes: `icon-192.png`,
  `icon-512.png`, and `icon-1024.png`.

The release also excludes raw workbooks, DuckDB/WAL files, private Persian
project material, local machine paths, secrets, `node_modules`, and generated
`dist/` output. The artifact allow-list in the public workflow continues to
reject unexpected files and the three unused icon sizes.

## Licensing and attribution boundary

The public release retains the approved notices in `ATTRIBUTION.md` and the
runtime geometry notice. MIT applies to project code and documentation only;
official BNetzA, KBA, BBSR, and GeoJSON materials retain their own source
licenses, attribution, and changed/derived-data notices. The four branding
files are included under the owner’s project-specific declaration recorded in
the Batch 39 and attribution records; they are not silently relicensed under
MIT.

## Dependency decision preserved

`echarts@5.6.0` remains unchanged. The owner-accepted moderate security risk
is preserved only through the existing review boundary of 2026-12-04. No
dependency upgrade, lockfile edit, audit remediation, or design/KPI change was
made in Batch 41.

## Known limitations

- The four-route live-availability statement is owner-confirmed, not an
  independently performed Mac/iPhone functional or device test in this Batch.
- The dashboard remains a static, manually dispatched GitHub Pages artifact;
  the workflow is not a continuous deployment trigger.
- Source dates, register coverage, BBSR vintage, cross-source timing, and the
  descriptive/non-causal KPI limitations remain unchanged from the prior
  release records.
- The Actions run surfaced Node.js 20 deprecation and Ubuntu runner migration
  notices. They require review before a future maintenance release.
- The accepted ECharts risk requires an explicit review before 2026-12-04;
  this record does not extend that boundary.

## Next maintenance actions

1. Revisit the `echarts@5.6.0` risk before 2026-12-04 and make any upgrade a
   separately authorized, compatibility-tested change.
2. Review the GitHub Actions Node.js/runtime warnings before the next
   deployment, without changing dependencies in this Batch.
3. Preserve the 46-file sanitized inventory, source notices, and exclusion
   guard; do not add screenshots or unnecessary icon sizes without a new
   release review.
4. Repeat public asset and four-route availability checks after any material
   source, workflow, dependency, or data change, keeping owner-confirmed and
   independently performed evidence clearly separated.

## Documentation handoff

Batch 41 updates the active project status, changelog, publication-readiness,
license/attribution, release-checklist, GitHub publication, Pages deployment,
README/user-guide, limitation, and private Persian reference records. The
private Persian reference remains outside Git. The local follow-up commit is
documentation-only.
