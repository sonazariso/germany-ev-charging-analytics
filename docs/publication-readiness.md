# Publication readiness

## Current classification

- `GITHUB_DOCS_PARTIAL`: the public documentation kit and manual-only Pages
  workflow are present, but final owner/legal approvals and clean-checkout
  release evidence remain open.
- `WEB_DASHBOARD_VERIFIED`: the exact 1440×900, 1920×1080, and 2560×1600
  captures, native 100% scroll captures, live Chrome routes, hash navigation,
  donut selection, geographic sorting, and state highlighting were verified
  locally on 2026-11-04. The existing Batch 24 visual report records the
  viewport findings and screenshot links.
- `PUBLICATION_NOT_READY`: no remote, live URL, deployment, or public release
  is claimed.

## Validated boundary

The current web layer is a static React/TypeScript/Vite/ECharts presentation
over six validated Batch 19/21 CSV exports and a local 16-state GeoJSON. It
does not connect to DuckDB or raw workbooks. The canonical 59-row KPI register
remains the source of readiness statuses; the web surface does not promote
unsupported measures.

The analytical facts retain these dates and scopes:

- BNetzA charging register: 2026-09-30;
- KBA snapshots: 2026-01-01, 2026-04-01, 2026-07-01;
- BBSR reference geographic stand: 2025-12-31;
- 33 national KBA history observations: 2018-07-01 through 2026-07-01;
- 401 BNetzA source components mapped to 400 KBA codes, with 24 provisional
  qualifications and no Trier allocation.

## Open gates

1. Accept the completed Batch 24 browser/viewport/accessibility evidence and
   reproduce the release checks from a clean checkout.
2. Complete tracked/history privacy and published-asset review.
3. Confirm source-derived extract, coordinate, screenshot, and map reuse terms.
4. Confirm MIT code-license intent and repository Pages/environment settings.
5. Obtain explicit owner approval before any manual Pages dispatch.

The current-tree privacy scan found no credentials, raw workbooks, DuckDB/WAL
files, large binaries, or real personal paths. The reachable Git history still
contains personal absolute paths in five commits from earlier operational
reports. Do not publish until the owner approves a history-cleanup plan with a
separately verified backup; no history rewrite was performed in Batch 24.

An existing `origin` remote is configured, but Batch 24 did not add, change,
fetch, push, upload, or publish through it.

See the [release checklist](release-checklist.md), [attribution notice](attribution.md),
[license decision](license-choice.md), and [GitHub Pages boundary](github-pages.md).
