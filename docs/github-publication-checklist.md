# GitHub publication checklist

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
