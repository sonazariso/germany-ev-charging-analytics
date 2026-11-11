# Batch 51 — Report 05 form accessibility / Chrome Issues

Date: 2026-11-11

Project: `/Users/admin/dev/germany-ev-charging-analytics`

Sanitized release candidate: `/Users/admin/dev/germany-ev-charging-analytics-release-candidate-20261105`

## Scope and result

Batch 51 addresses the three confirmed Chrome DevTools form-field issues on
`#ev-adoption` at 320 × 844. The affected controls were the State selector,
Comparison window selector, and ranking Metric selector. The browser-level
`new-tab-page` navigation-chain warning is explicitly out of scope.

Result: `LOCAL_IMPLEMENTATION_VALIDATED; CANDIDATE_SYNC_VALIDATED; BROWSER_QA_UNVERIFIED; RELEASE_NO_GO`.

## Root cause and exact change

All three existing native `<select>` elements were already wrapped by their
visible `<label>` elements, but none had an `id` or `name`. That produced
Chrome’s `A form field element should have an id or name attribute` issues.

The existing controls now have these stable, unique attributes:

| Control | `id` | `name` | Label association |
|---|---|---|---|
| State selector | `ev-adoption-state` | `ev-adoption-state` | Existing wrapped `State selector` label |
| Comparison window | `ev-adoption-window` | `ev-adoption-window` | Existing wrapped `Comparison window` label |
| Ranking Metric | `ev-adoption-metric` | `ev-adoption-metric` | Existing wrapped `Metric` label |

The wrapped-label markup was preserved; no redundant ARIA or separate-label
markup was added. Selected values, handlers, filtering, period logic, reset,
table data, KPIs, charts, CSS/layout/breakpoints, ECharts `5.6.0`, source and
output privacy rules, and all analytical contracts are unchanged.

The current test stack has no DOM renderer or jsdom. The narrowest viable
regression check therefore extends `web/scripts/test-report05.mjs` with a
dependency-free source contract that checks each exact pair occurs once and
that the three IDs and names are mutually unique. No test dependency was
added.

## Files and documentation

Development files:

- `web/src/pages/EvAdoptionView.tsx` — the three `id`/`name` pairs;
- `web/scripts/test-report05.mjs` — uniqueness/source contract;
- `reports/batch51_report05_form_accessibility.md`;
- `PROJECT_STATUS.md` and `CHANGELOG.md`;
- `docs/web-dashboard-architecture.md`;
- `docs/web-dashboard-design.md`;
- `docs/web-user-guide.md`; and
- private Persian reference outside Git at
  `/Users/admin/dev/germany-ev-charging-analytics-private/Germany_EV_Charging_KPI_Catalog_FA.md`.

Candidate files are limited to the matching source/test pair and the
release-facing `README.md`, `SNAPSHOT_STATUS.md`, and `web/README.md`. No
internal report, private reference, raw source, screenshot, generated asset,
secret, or new dependency was copied into the candidate.

## Validation

### Development workspace

- `npm run check` — PASS: deterministic preparation, Report 04, Report 05
  including the new selector contract, Report 07, and TypeScript validation.
- `npm run build` — PASS with Vite `7.3.7`; the existing non-blocking
  large-JavaScript-chunk warning remains.
- `npm run test:report04`, `npm run test:report05`, and
  `npm run test:report07` — PASS.
- Prepared-contract reconciliation — PASS: 117,662 equipment records,
  211,253 charging-point slots, 55,098 fast points, 48 Report 05 state/date
  rows, and 7,139 privacy-safe Report 07 rows.

### Sanitized candidate

- `npm run check` — PASS.
- `npm run build` — PASS.
- `VITE_BASE_PATH=/germany-ev-charging-dashboard/ npm run build` — PASS;
  the existing large-JavaScript-chunk warning remains non-blocking.
- Production artifact allow-list and Pages-root asset guard — PASS: one JS
  bundle, one CSS bundle, approved HTML/data/map/branding files only, and no
  unused icon sizes.
- Static privacy scan — PASS: no private paths, raw workbook/database
  markers, or identifying operator fields in the generated HTML/data/notice.
- Candidate Report 04/05/07 contract tests and KPI reconciliation — PASS.
- Local HTTP smoke — PASS for root and Pages-base HTML, JavaScript, CSS,
  dashboard JSON, GeoJSON, attribution notice, and favicon; base-prefixed
  assets were present in the Pages index.

### Browser and Console QA

The CUA browser inventory returned `Browsers: Error: The browser access host
is unavailable`. Therefore the requested checks are explicitly **NOT VERIFIED**:

| Check | Result |
|---|---|
| Clean refresh at 320 × 844 | NOT VERIFIED |
| Clean refresh at 390 × 844 | NOT VERIFIED |
| State selector keyboard/mouse operation | NOT VERIFIED |
| Comparison-window keyboard/mouse operation across all three periods | NOT VERIFIED |
| Ranking Metric keyboard/mouse operation | NOT VERIFIED |
| Reset behavior | NOT VERIFIED |
| Chrome form-field issue disappearance | NOT VERIFIED |
| Console review / screenshots / real-device QA | NOT VERIFIED |

No visual PASS, Console PASS, or disappearance of the three Chrome issues is
claimed. The observed `new-tab-page` navigation-chain warning remains a
browser-level warning and was not addressed in project code.

## Commits, release, and residual risk

- Development implementation commit:
  `36e5dd7c4b88d80fbb54494df7df99a666761695`.
- Sanitized candidate implementation commit:
  `7710e203cea3cd696487020f1fde7bbe9e1de737`.

No remote was added or changed, and no push, upload, workflow dispatch,
deployment, or public-repository change was performed. The existing candidate
remote was not used. Release status is **NO-GO** until the owner completes
final browser/Console QA and gives approval. The accepted ECharts `5.6.0`
review boundary remains through 2026-12-04.
