# Web dependency inventory

## Current manifest — Batch 29 (2026-11-04)

The active product is the static React/TypeScript/Vite/Apache ECharts dashboard.
Versions below are exact direct manifest versions from `web/package.json`; the
lockfile is `lockfileVersion: 3`.

| Package | Scope | Locked version | Role |
|---|---|---:|---|
| `react` | production | `19.1.1` | Browser UI runtime |
| `react-dom` | production | `19.1.1` | Browser DOM renderer |
| `echarts` | production | `5.6.0` | Interactive charts and map |
| `lucide-react` | production | `0.468.0` | UI icons |
| `@types/react` | development | `19.1.8` | React TypeScript types |
| `@types/react-dom` | development | `19.1.6` | DOM renderer TypeScript types |
| `@vitejs/plugin-react` | development | `5.0.4` | Vite React transform |
| `typescript` | development | `5.9.3` | Type checking |
| `vite` | development | `7.3.7` | Development server and production build |

The Vite update from `7.1.7` to `7.3.7` also locks its required `esbuild`
transitive dependency at `0.28.2` (previously `0.25.12`). Node.js `22.23.4`
and npm `10.9.9` are the verified local and Pages-workflow runtime versions.

## Batch 29 security disposition

- Vite’s direct development dependency was updated from `7.1.7` to `7.3.7`,
  the non-major patched 7.x release. The `@vitejs/plugin-react@5.0.4` peer
  range includes Vite 7, and `npm audit` no longer reports any Vite advisory.
- Apache ECharts remains at `5.6.0`. The direct production advisory
  [GHSA-fgmj-fm8m-jvvx / CVE-2026-45249](https://github.com/advisories/GHSA-fgmj-fm8m-jvvx)
  affects versions below `6.1.0`; the patched version is `6.1.0`. ECharts 6 is
  a major release with documented visual and option behavior changes in the
  [official ECharts releases](https://github.com/apache/echarts/releases), so
  this remediation requires owner approval and a separate compatibility/visual-QA
  pass. It was not applied in Batch 29.
- `npm audit --json` and `npm audit --omit=dev --json` each report one
  unresolved moderate ECharts advisory and exit with status 1. No
  `npm audit fix --force` command was run.

The complete advisory IDs, command results, fingerprints, HTTP probes and
browser evidence are in
[`reports/batch29_dependency_security_validation.md`](../reports/batch29_dependency_security_validation.md).

## Reproduction

From `web/`, run:

```bash
npm ci
npm audit --json
npm audit --omit=dev --json
npm run check
npm run build
VITE_BASE_PATH=/germany-ev-charging-analytics/ npm run build
```

The production build is static. Dependency changes must preserve the four
hash-routed reports, deterministic `web/public/data/dashboard.json`, local
GeoJSON and branding assets, and the documented root/Pages base paths.
