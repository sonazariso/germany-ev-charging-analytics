# Batch 40 — final clean GitHub Pages repository preparation

Date: 2026-11-05

Result: `RELEASE_NO_GO` for public publication; the independent candidate is
`CANDIDATE_REPOSITORY_READY` for explicit owner review.

No GitHub repository was created, no remote was configured, and nothing was
pushed, uploaded, dispatched, deployed, or published.

## Objective and scope

Batch 40 prepared the already validated Batch 39 candidate as an independently
versioned local Git repository for the proposed repository
`sonazariso/germany-ev-charging-dashboard`. The original repository at
the project root was not reconfigured and its history was not rewritten.

The candidate’s Pages base path is now:

```text
/germany-ev-charging-dashboard/
```

The original `web/vite.config.ts` remains environment-driven with a `/`
default. Its SHA-256 is identical in the original repository and candidate,
so the local project configuration remains preserved; only the candidate
workflow’s `VITE_BASE_PATH` value was adapted to the proposed repository slug.

## Candidate repository

Final directory:

```text
../germany-ev-charging-analytics-release-candidate-20261105
```

Repository verification:

| Check | Result |
|---|---|
| Branch | `main` |
| Initial commit | `a04ce063b305e60d4b304efb02dc7fdaa7c84eb9` |
| Commit count | `1` |
| Parent commits | None; `git rev-list --parents -n 1 HEAD` contains only the new commit |
| Remote configuration | None; `git remote -v` is empty |
| Tracked file count | `46` |
| Working tree after commit | Clean |
| Original project history | Absent; no original commit is an ancestor or parent |

The staging review used an explicit 46-path allow-list. `git diff --cached
--check` passed before the commit, and the commit contains only the approved
release files below.

## Exact Git file inventory

```text
.github/workflows/deploy-pages.yml
ATTRIBUTION.md
CONTRIBUTING.md
LICENSE
README.md
SECURITY.md
SNAPSHOT_STATUS.md
data/exports/dashboard/bbsr_type_charging_2025_geography.csv
data/exports/dashboard/export_manifest.json
data/exports/dashboard/kba_national_stock_history.csv
data/exports/dashboard/national_charging_2026_09_30.csv
data/exports/dashboard/preparation/equipment_status_breakdown_2026_09_30.csv
data/exports/dashboard/preparation/power_band_distribution_2026_09_30.csv
data/exports/dashboard/state_charging_2026_09_30.csv
data/exports/dashboard/state_ev_charging_comparison_2026.csv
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
web/src/pages/FleetChargingView.tsx
web/src/pages/GeographicView.tsx
web/src/pages/NationalSummary.tsx
web/src/pages/UrbanRuralView.tsx
web/src/styles.css
web/src/vite-env.d.ts
web/tsconfig.json
web/vite.config.ts
```

## Asset and privacy boundary

The four directly used branding files are included byte-for-byte with the
Batch 39-approved hashes:

| Candidate path | SHA-256 |
|---|---|
| `web/public/branding/favicon.ico` | `1a84102c8e2676a6919f2551df8c1393fc715aa57f17d0ffe8698c32614784eb` |
| `web/public/branding/icon-32.png` | `80a64e63fbf5122f1ce426f0a14de818f5e6ee61f024abf9292e316c50389735` |
| `web/public/branding/icon-64.png` | `7a180ffeb04cbab9212a20d8fec6061fde66f26f1dce5e270f636246561a17bf` |
| `web/public/branding/icon-180.png` | `63a0dd3e2d104a9762acb9b285eddf2ab3d443db44732f329d695b77315008eb` |

The owner’s declaration that the branding images were generated with ChatGPT
for this project, the official OpenAI EU terms, the exact hashes, the prior
byte-match record, and the limits of independently verified generation
traceability remain documented in `ATTRIBUTION.md` and the Batch 39 report.
No apparent third-party logo, trademark, watermark, or embedded text was
found in the four files.

The candidate contains:

- 4 included direct branding assets;
- 0 of the 34 audited screenshots;
- 0 of the 3 unused branding sizes (`icon-192.png`, `icon-512.png`,
  `icon-1024.png`);
- 0 raw workbooks, DuckDB/WAL files, private reference files, secrets, local
  machine paths, `node_modules`, or generated `dist/` output; and
- 0 original Git commits.

The two intentional candidate-only metadata differences from the original
repository are not analytical changes: the release `export_manifest.json`
removes private/raw-source metadata and adds a sanitized scope note, while
`web/public/data/geo-attribution.md` adds the candidate’s required geometry
notice. All application source, dashboard CSV/JSON values, map geometry,
scripts, and Report 04 contracts match the approved inputs. Dependency
versions remain unchanged, including `echarts@5.6.0` and `vite@7.3.7`.

## Deployment workflow and base path

The candidate workflow remains manual-only (`workflow_dispatch`). It now builds
with:

```text
VITE_BASE_PATH=/germany-ev-charging-dashboard/
```

The generated `web/dist/index.html` references the same repository-prefixed
path for the JavaScript bundle, CSS bundle, favicon, and Apple touch icon. The
workflow’s production-artifact guard allows only:

- `index.html`;
- one hashed JavaScript bundle and one hashed CSS bundle under `assets/`;
- `data/dashboard.json`, `data/germany-states.geo.json`, and
  `data/geo-attribution.md`; and
- the four direct branding files.

It explicitly rejects the three unused icon sizes and any unexpected file
under `web/dist` before `actions/upload-pages-artifact` uploads that directory.
The local generated artifact contained exactly 10 files and passed this same
allow-list logic.

## Validation results

### Checks and build

Executed in the candidate’s `web/` directory:

```text
npm ci                                                    PASS
npm run check                                             PASS
VITE_BASE_PATH=/germany-ev-charging-dashboard/ npm run build  PASS
```

`npm ci` reported the existing one moderate audit finding; no dependency was
changed and the owner’s ECharts risk acceptance remains bounded through
2026-12-04. The build transformed 2,143 modules and retained the known
approximately 903 kB JavaScript chunk advisory.

### Artifact and HTTP smoke

The path-aware static preview returned HTTP 200 for the Pages-base HTML, the
hashed JavaScript and CSS, `dashboard.json`, the 16-state GeoJSON,
`geo-attribution.md`, `favicon.ico`, and all three PNG branding files. The
generated index contained no incompatible root-relative `/assets/` or
`/favicon` references.

### Browser and responsive validation

Chrome rendered all four hash routes from the path-aware production artifact:

- `#national`: KPI cards, charging-point donut, national EV history, power-band
  chart, equipment-status chart, source dates, and navigation;
- `#geographic`: 16-state map, map attribution/Unlicense notice, ranking chart,
  state table, source dates, and navigation;
- `#urban-rural`: four BBSR category controls, absolute and technology-mix
  charts, comparison table, methodology/limitations, and source dates; and
- `#fleet-charging`: status-only regional chart, 16-state table, source dates,
  and the descriptive limitation text.

At 390px Chrome device emulation, Report 04 remained readable and Report 03
showed the approved compact labels, category controls, chart content, and
the horizontal-table-scroll cue. The browser Console showed no application
exception or failed runtime request. It showed only the known ECharts 5.6.0
non-passive `mousewheel`/`wheel` listener advisories. The owner-confirmed
real-iPhone Batch 35 evidence remains valid because the application source
and responsive implementation were not changed in Batch 40.

## Remaining blockers and owner publication procedure

The candidate is technically prepared but publication remains `RELEASE_NO_GO`
because this task explicitly did not authorize external publication. The
remaining actions are:

1. Owner creates the empty public repository
   `https://github.com/sonazariso/germany-ev-charging-dashboard` without
   adding a second initial README/license commit.
2. After explicit approval, configure the candidate’s future `origin` locally
   and push the existing clean `main` once:

   ```bash
   cd ../germany-ev-charging-analytics-release-candidate-20261105
   git remote add origin git@github.com:sonazariso/germany-ev-charging-dashboard.git
   git push -u origin main
   ```

3. In the new repository, set GitHub Pages **Source** to **GitHub Actions**.
4. Run `Publish EV dashboard to GitHub Pages` manually on `main` and require a
   green check for `npm ci`, `npm run check`, the proposed base-path build, and
   the artifact allow-list.
5. Verify the resulting URL and all four hash routes:

   ```text
   https://sonazariso.github.io/germany-ev-charging-dashboard/
   https://sonazariso.github.io/germany-ev-charging-dashboard/#national
   https://sonazariso.github.io/germany-ev-charging-dashboard/#geographic
   https://sonazariso.github.io/germany-ev-charging-dashboard/#urban-rural
   https://sonazariso.github.io/germany-ev-charging-dashboard/#fleet-charging
   ```

6. Recheck the live HTML, bundle, JSON, GeoJSON, source notice, four branding
   assets, Console, desktop layout, and real mobile layout before calling the
   public release complete.

The accepted ECharts `5.6.0` risk must be revisited before 2026-12-04. No new
source-data, KPI, design, branding, dependency, or repository-history blocker
was introduced by Batch 40; final owner approval of the documented candidate
inventory and source notices is still required before publication.
