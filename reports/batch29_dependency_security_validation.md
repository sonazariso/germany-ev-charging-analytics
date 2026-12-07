# Batch 29 — Dependency Security Remediation & Validation

Date: 2026-11-04

## Result

`BATCH29_PARTIAL`

The non-major Vite remediation is complete and validated. The remaining
moderate production ECharts advisory cannot be resolved within this batch
without taking the major ECharts 6 upgrade that the owner explicitly reserved
for approval and a separate compatibility/visual-QA pass. No application source,
CSS, visual asset, data, KPI calculation, workflow, database, remote or
deployment was changed.

## Scope and worktree ownership

The worktree was clean before Batch 29. Report 04 is already complete in local
commit `0273d6e` and remained unchanged. Batch 29 owns the dependency manifest,
lockfile and documentation changes listed in the handoff; no unrelated
uncommitted work was present or overwritten.

Node.js and npm were available as required:

```text
/usr/local/bin/node v22.23.4
/usr/local/bin/npm  10.9.9
```

## Dependency versions

| Package | Before | After | Scope | Result |
|---|---:|---:|---|---|
| `vite` | `7.1.7` | `7.3.7` | Direct development | Updated to the non-major patched 7.x release |
| `esbuild` | `0.25.12` | `0.28.2` | Required Vite transitive development dependency | Updated by Vite 7.3.7 lock requirements |
| `echarts` | `5.6.0` | `5.6.0` | Direct production | Not changed; `6.1.0` is a major upgrade requiring owner approval |

The `@vitejs/plugin-react@5.0.4` peer range includes Vite 7. The exact direct
manifest inventory is in [`docs/dependency-inventory.md`](../docs/dependency-inventory.md).
The Vite 7.3 patch line is documented in the [official Vite release
guidance](https://v7.vite.dev/releases), and the ECharts major-release behavior
changes are recorded in the [official ECharts release history](https://github.com/apache/echarts/releases).

## Fresh audit evidence

The pre-change audit reproduced two top-level vulnerable packages: one
moderate production ECharts package and one high development Vite package. The
full audit exited `1` because findings were present; `npm ci` exited `0`.

### ECharts — remaining production finding

| Package | Severity | Advisory | Affected range | Patched version | Exposure |
|---|---|---|---|---|---|
| `echarts@5.6.0` | Moderate | [GHSA-fgmj-fm8m-jvvx / CVE-2026-45249](https://github.com/advisories/GHSA-fgmj-fm8m-jvvx) | `<6.1.0` | `6.1.0` | Direct production dependency |

The advisory concerns XSS in Lines-series tooltip rendering under a specific
unescaped-name/no-custom-formatter combination. The application uses ECharts
line charts and custom tooltip formatters, but this does not replace the
package-level remediation requirement. The official ECharts 6 release also
documents breaking visual and option behavior changes, so Batch 29 did not
silently take the major update.

### Vite — resolved by 7.3.7

The pre-change `vite@7.1.7` audit entries were:

| Advisory | Severity | Affected range |
|---|---|---|
| [GHSA-93m4-6634-74q7](https://github.com/vitejs/vite/security/advisories/GHSA-93m4-6634-74q7) | Moderate | `>=7.1.0 <=7.1.10` |
| [GHSA-4w7w-66w2-5vf9](https://github.com/vitejs/vite/security/advisories/GHSA-4w7w-66w2-5vf9) | Moderate | `>=7.0.0 <=7.3.1` |
| [GHSA-v2wj-q39q-566r](https://github.com/vitejs/vite/security/advisories/GHSA-v2wj-q39q-566r) | High | `>=7.1.0 <=7.3.1` |
| [GHSA-p9ff-h696-f583](https://github.com/vitejs/vite/security/advisories/GHSA-p9ff-h696-f583) | High | `>=7.0.0 <=7.3.1` |
| [GHSA-v6wh-96g9-6wx3](https://github.com/vitejs/vite/security/advisories/GHSA-v6wh-96g9-6wx3) | Moderate | `>=7.0.0 <=7.3.4` |
| [GHSA-698v-4r3x-3vcv](https://github.com/vitejs/vite/security/advisories/GHSA-698v-4r3x-3vcv) | Moderate | `>=7.0.0 <=7.3.6` |
| [GHSA-r825-w8mm-5pxw](https://github.com/vitejs/vite/security/advisories/GHSA-r825-w8mm-5pxw) | Moderate | `>=7.0.0 <=7.3.6` |
| [GHSA-587h-7wmj-h5pm](https://github.com/vitejs/vite/security/advisories/GHSA-587h-7wmj-h5pm) | High | `>=7.0.0 <=7.3.6` |
| [GHSA-9jrq-w75r-8gcw](https://github.com/vitejs/vite/security/advisories/GHSA-9jrq-w75r-8gcw) | Low | `>=7.0.0 <=7.3.6` |
| [GHSA-rq7h-c2jc-7f22](https://github.com/vitejs/vite/security/advisories/GHSA-rq7h-c2jc-7f22) | Moderate | `>=7.0.0 <=7.3.6` |

After the update, `npm audit` and `npm audit --omit=dev` each report exactly
one moderate ECharts finding and no Vite finding. The npm audit output exposed
GHSA identifiers for the Vite entries and did not provide CVE identifiers for
them; the remaining ECharts entry includes CVE-2026-45249.

## Validation commands and results

All commands ran from `web/` unless stated otherwise.

| Command/check | Result |
|---|---|
| `npm ci` | PASS; 73 packages installed, exit `0` |
| `npm audit --json` | PARTIAL; exit `1`, exactly one moderate ECharts finding, no high/critical findings |
| `npm audit --omit=dev --json` | PARTIAL; exit `1`, exactly one moderate ECharts finding |
| `npm ls vite echarts esbuild --all` | PASS; Vite `7.3.7`, ECharts `5.6.0`, esbuild `0.28.2` |
| `npm run check` | PASS; deterministic preparation, Report 04 calculations and TypeScript |
| `npm run build` | PASS; root-base build, existing non-blocking >500 kB chunk warning |
| `VITE_BASE_PATH=/germany-ev-charging-analytics/ npm run build` | PASS; Pages-base build, same non-blocking chunk warning |
| Root HTTP preview on `127.0.0.1:4177` | PASS; HTML, four hash shells, JSON, GeoJSON, JS, CSS, ICO and PNG returned expected 200/content types |
| Pages HTTP preview on `127.0.0.1:4176/germany-ev-charging-analytics/` | PASS; same asset and four-route checks returned expected 200/content types |
| Native Chrome browser QA | PASS at 100% zoom; all four routes rendered, navigation worked, Report 03 category selection worked, Report 04 toggle/state selection/keyboard row activation/methodology disclosure worked |
| Dashboard JSON fingerprint | PASS; `b89c39c1653ea3dbd942bb5ce2e2a88a4071756b2a1fd004d2a48ba78124496e` before/after |
| Validated exports aggregate fingerprint | PASS; `d2224e2c2c3eb84f1aa9500b1395aa350a5699bca12c9c375c68862f48ddbe71` before/after |
| `git diff --check` | PASS |

The Pages preview initially appeared blank because an existing server on port
4173 was started without the Pages base environment and returned the SPA shell
for asset paths. It was left untouched; a correctly configured isolated preview
on port 4176 served all assets and passed browser/HTTP QA.

## Report 04 confirmation

The browser and deterministic checks confirmed the completed status-only Report
04 at `#fleet-charging`:

- 16 states; 2,362,218 BEVs; 211,253 charging points;
- BEV and point shares reconcile to 100%, and share differences sum to zero
  within floating-point tolerance;
- Nordrhein-Westfalen displays approximately `+2.66 pp`; Berlin approximately
  `−1.31 pp`;
- KBA `2026-07-01` and BNetzA `2026-09-30` remain visible; and
- no simulator, target inputs, proposed-addition calculations or infrastructure
  recommendations are present in the runtime.

## Files and boundaries

Tracked changes are limited to:

- `web/package.json`
- `web/package-lock.json`
- active English dependency/setup/publication/status/roadmap/changelog docs;
- `docs/dependency-inventory.md`; and
- this validation report.

The private Persian reference was updated at the established sibling path
`../germany-ev-charging-analytics-private/Germany_EV_Charging_KPI_Catalog_FA.md`;
it is outside Git and was not staged. No `web/src/**`, CSS, visual asset, data
export, generated dashboard JSON, Python script, DuckDB object, workflow,
remote, push, upload or deployment changed.

## Remaining blockers and owner decisions

1. Approve either the ECharts `6.1.0` major upgrade with a dedicated
   compatibility/visual-QA pass, or document explicit acceptance of the
   remaining ECharts production advisory.
2. Resolve the Batch 28 history/privacy decision for five historical local-path
   exposures, with a verified backup before any rewrite.
3. Obtain source/derived-data, GeoJSON and owner-supplied branding licensing
   approval.
4. Approve the local Pages workflow correction, GitHub Pages settings, push and
   manual workflow dispatch. The candidate public Pages URL remains unverified
   and previously returned HTTP 404.

No GitHub push, Pages deployment, remote configuration, history rewrite,
`npm audit fix --force`, or destructive cleanup was performed.
