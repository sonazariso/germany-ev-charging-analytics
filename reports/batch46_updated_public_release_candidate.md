# Batch 46 updated sanitized public release candidate

Date: 2026-11-09
Result: `LOCAL_RELEASE_CANDIDATE_READY; PUBLIC_BASELINE_UNCHANGED`
Recommendation: `NO-GO FOR PUBLICATION` until owner approval and interactive
browser/live-route QA are complete; `GO FOR LOCAL OWNER REVIEW`.

## Scope and release boundary

The independent candidate is
`../germany-ev-charging-analytics-release-candidate-20261105`, with local
commit `9981819f07771440f51c67d3ab5d6b1c9423c03f`. It contains the six
approved numbered reports and the unnumbered Data Quality & Methodology
section:

`#national`, `#geographic`, `#urban-rural`, `#fleet-charging`,
`#ev-adoption`, `#operators`, and `#quality`.

Reports 06 and 08 are absent. The candidate preserves the existing design,
navigation, four approved branding files, local 16-state geometry, GitHub
Pages base path, manual-only workflow, dependency versions, and
`echarts@5.6.0`. The public repository and Pages site remain the earlier
four-route baseline at commit `a04ce063b305e60d4b304efb02dc7fdaa7c84eb9`.
No push, upload, workflow dispatch, deployment, original-remote change, or
history rewrite was performed.

## Exact candidate inventory

The candidate has exactly 55 tracked files:

```text
.github/workflows/deploy-pages.yml
ATTRIBUTION.md
CONTRIBUTING.md
LICENSE
README.md
SECURITY.md
SNAPSHOT_STATUS.md
data/exports/dashboard/bbsr_district_charging_2025_geography.csv
data/exports/dashboard/bbsr_type_charging_2025_geography.csv
data/exports/dashboard/export_manifest.json
data/exports/dashboard/kba_national_stock_history.csv
data/exports/dashboard/kba_state_ev_stock_2026.csv
data/exports/dashboard/national_charging_2026_09_30.csv
data/exports/dashboard/operator_charging_2026_09_30.csv
data/exports/dashboard/preparation/equipment_status_breakdown_2026_09_30.csv
data/exports/dashboard/preparation/power_band_distribution_2026_09_30.csv
data/exports/dashboard/state_charging_2026_09_30.csv
data/exports/dashboard/state_ev_charging_comparison_2026.csv
web/README.md
web/index.html
web/package-lock.json
web/package.json
web/public/branding/favicon.ico
web/public/branding/icon-180.png
web/public/branding/icon-32.png
web/public/branding/icon-64.png
web/public/data/dashboard.json
web/public/data/geo-attribution.md
web/public/data/germany-states.geo.json
web/scripts/prepare-data.mjs
web/scripts/test-report04.mjs
web/scripts/test-report05.mjs
web/scripts/test-report07.mjs
web/src/App.tsx
web/src/components/ChartCard.tsx
web/src/components/EChart.tsx
web/src/components/KpiCard.tsx
web/src/components/SourceDates.tsx
web/src/components/StateSelectionBanner.tsx
web/src/data/format.ts
web/src/data/loadData.ts
web/src/data/theme.ts
web/src/data/types.ts
web/src/main.tsx
web/src/pages/DataQualityView.tsx
web/src/pages/EvAdoptionView.tsx
web/src/pages/FleetChargingView.tsx
web/src/pages/GeographicView.tsx
web/src/pages/NationalSummary.tsx
web/src/pages/OperatorView.tsx
web/src/pages/UrbanRuralView.tsx
web/src/styles.css
web/src/vite-env.d.ts
web/tsconfig.json
web/vite.config.ts
```

The Batch 46 candidate commit changes or adds the following paths relative to
the prior 46-file public baseline:

```text
ATTRIBUTION.md
CONTRIBUTING.md
README.md
SNAPSHOT_STATUS.md
data/exports/dashboard/bbsr_district_charging_2025_geography.csv
data/exports/dashboard/export_manifest.json
data/exports/dashboard/kba_state_ev_stock_2026.csv
data/exports/dashboard/operator_charging_2026_09_30.csv
web/README.md
web/index.html
web/package.json
web/public/data/dashboard.json
web/public/data/geo-attribution.md
web/scripts/prepare-data.mjs
web/scripts/test-report05.mjs
web/scripts/test-report07.mjs
web/src/App.tsx
web/src/components/EChart.tsx
web/src/components/SourceDates.tsx
web/src/data/types.ts
web/src/pages/DataQualityView.tsx
web/src/pages/EvAdoptionView.tsx
web/src/pages/GeographicView.tsx
web/src/pages/OperatorView.tsx
web/src/styles.css
```

No raw workbook, DuckDB/WAL, private reference, internal report, source-only
preparation module, screenshot, unused icon, secret, or machine-local path is
tracked by the candidate.

## Privacy and inventory audit

The public inventory contains 13 public data/JSON/geometry/notice files and
the 10 approved dashboard exports listed in
`data/exports/dashboard/export_manifest.json`. The sanitized manifest contains only public filenames,
row/column counts, SHA-256 values, validation status, and a scope note; it
does not expose raw-source paths, DuckDB object names, private paths, or
source-dataset version metadata.

The privacy audit passed:

- 7,139 operator rows across 5,756 published operator buckets and 16 states;
- 16 withheld-individual bucket rows, representing 12,867 equipment records
  and 19,936 charging-point slots;
- no raw individual operator names, uncertain labels, operator IDs, addresses,
  coordinates, EVSE IDs, Public Keys, display names, or row-level identifiers;
- only the approved organization/institutional label markers remain visible;
- no `.xlsx`, `.duckdb`, WAL, private-path, secret, or unrelated source-module
  content in the public data or generated production artifact;
- no screenshots or unused `icon-192.png`, `icon-512.png`, or
  `icon-1024.png` files.

The public output retains the exact approved aggregate grain:
operator bucket × federal state × BNetzA snapshot date. Raw labels are not
treated as unique legal entities, and concentration is labelled only as a
share within the published BNetzA register.

## KPI and source reconciliation

The candidate uses the approved source dates and no new KPI/model decision:

| Contract | Validated result |
|---|---|
| BNetzA equipment | 117,662 records at `2026-09-30` |
| BNetzA charging-point slots | 211,253 |
| Normal / fast points | 156,155 / 55,098 |
| Points at least 150 kW / 350 kW | 40,950 / 6,950 |
| Declared equipment power | 9,215.4173 MW |
| KBA Report 05 regional contract | 48 rows: 16 states × `2026-01-01`, `2026-04-01`, `2026-07-01` |
| KBA national history | 33 observations |
| BBSR geography | 400 target units from 401 source components at `2025-12-31` |
| Operator contract | 7,139 privacy-safe aggregate rows |

The candidate data-build output is
`web/public/data/dashboard.json` with SHA-256
`69b7051c626052e2c446a0811d4ccd5914741b48776d7391fb38a6b2a02d8317`.
The sanitized public manifest has SHA-256
`9f2bb7541fe4a9387fb1ead25de27b7de94592accad9bcd5a5ab7fab2b1390c8`.
The 16-feature geometry remains the approved local asset with SHA-256
`9d5f5b14b48e262d2ce916cf7ab249f1342196e4dd0fde55a0af6132f995a54f`.

The ten manifest exports are validated with these SHA-256 values:

| Export | SHA-256 |
|---|---|
| `national_charging_2026_09_30.csv` | `df9cd80325ec8faa7829aeb46ad3a755ff50d60c5872d97842a517af7508bf41` |
| `state_charging_2026_09_30.csv` | `df36137c44e61b0da8fb9c20e80ff6ce59abb6d2cd0891e5da9ed6daefd202e5` |
| `bbsr_district_charging_2025_geography.csv` | `ae1f80513f071afdde2ac1fc3b885881cef296a22180769ecd09a62eb66288bc` |
| `bbsr_type_charging_2025_geography.csv` | `0f61f86cccbeb254027b8aed7ae5a29ad12a64d8cc91b6be7ee843d32d54b589` |
| `kba_state_ev_stock_2026.csv` | `d41bf606ff2aaeb82580555879a009d9aca0bab70167afe6db526e299609122b` |
| `state_ev_charging_comparison_2026.csv` | `8c2102cc3f32221f06f8f21eebe93039a4b42070cf65eda6f18e35187f9b9d62` |
| `kba_national_stock_history.csv` | `48bc403b70954366eec1977a7e3c025b54cf69b601cd0902e4630978ff0dd024` |
| `operator_charging_2026_09_30.csv` | `5d3e790445bd708d2e24f8dce2aefb0f90a72dda5a6a0c807f1f5695996ef693` |
| `preparation/power_band_distribution_2026_09_30.csv` | `95df11bca202a77ff4fc0928f6d2588c5f5bf821837ae976a7fb75d9a437016` |
| `preparation/equipment_status_breakdown_2026_09_30.csv` | `35c58ab18e1c7e1e04c3893bf22f75633f26a6b186f48c9deb589f29eae1a0ff` |

## Validation and QA

Passed in the candidate:

- `npm ci` with dependencies unchanged; the existing moderate ECharts 5.6.0
  advisory remains an explicit maintenance boundary, not a new upgrade;
- `npm run check`, including data preparation, TypeScript validation,
  Report 04, Report 05, and Report 07 contract checks;
- production build with
  `VITE_BASE_PATH=/germany-ev-charging-dashboard/ npm run build`;
- production artifact allow-list: exactly one HTML, one JavaScript, one CSS,
  `dashboard.json`, local map, attribution notice, and four branding files;
- Pages-base HTTP smoke for the site root, generated data, map, notice, and
  four branding assets, all returning HTTP 200;
- root-relative asset guard, unused-icon guard, JavaScript/CSS count guard,
  and static privacy scans.

Interactive browser QA is not claimed. The computer-use browser host was
unavailable in this session, so desktop layout, mobile layout, pointer/keyboard
interactions, route-by-route Console review, and a live GitHub Pages check were
not independently completed. The local HTTP smoke is not a substitute for
that QA. The existing ECharts 5.6.0 review boundary remains 2026-12-04.

## Documentation and private-reference changes

The candidate documentation now includes the sanitized README, public
attribution and snapshot status, web-specific README, setup/check guidance,
source/date/methodology/limitations language, privacy boundary, user guide,
and release-facing license/deployment notes.

The original private repository records the candidate boundary in:

- `PROJECT_STATUS.md`, `CHANGELOG.md`, and `README.md`;
- `docs/attribution.md`, `docs/license-choice.md`, `docs/limitations.md`;
- `docs/github-pages.md`, `docs/deployment-github-pages.md`,
  `docs/publication-readiness.md`, and `docs/release-checklist.md`;
- `docs/web-user-guide.md` and `docs/web-dashboard-architecture.md`;
- this report.

The private Persian reference outside Git was updated at
`/Users/admin/dev/germany-ev-charging-analytics-private/
Germany_EV_Charging_KPI_Catalog_FA.md`. It remains untracked and unpublished.

## Commit and working-tree record

- Candidate: clean working tree, `main` ahead of its public-candidate remote
  by two local commits; Batch 46 commit is
  `9981819f07771440f51c67d3ab5d6b1c9423c03f`.
- Original repository: documentation/report changes are committed locally in
  the handoff commit created after this report; the exact commit is included
  in the final task handoff. Its original remote and history were not changed.
- Private Persian reference: intentionally outside Git and not staged.

## Decision

`NO-GO FOR PUBLICATION` at this point. The sanitized candidate is complete
for local owner review and the deterministic/static gates pass, but publication
still requires explicit owner approval, browser/Console QA in an available
browser environment, and the owner-controlled push, workflow dispatch,
deployment, and live-route verification. The earlier public four-route
baseline remains the only public release.
