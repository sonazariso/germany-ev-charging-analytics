# Batch 25.1 visual and interaction QA

**Status:** `BATCH_25_1_PASS`

**Scope:** remove the shared photographic hero/banner, tighten the shared
desktop layout, preserve the three existing routes and add the Report 04
design proposal without implementing Report 04.

## Method

Before/after captures used the local Vite app in an isolated headless Chrome
session at device scale factor 1, which corresponds to 100% CSS zoom. The
viewport sizes were exactly 1440×900, 1920×1080 and 2560×1600. Measurements
were taken from the rendered DOM after the validated JSON loaded. `document
height` is the browser document height; because the browser reports at least
the viewport height, the 1920 px and 2560 px captures can be viewport-limited.
The `content footprint` below is the footer bottom and is the meaningful
before/after comparison.

## Layout measurements

| Route | First KPI/highlight row before → after | First chart before → after | Content footprint before → after |
|---|---:|---:|---:|
| `#national` | 306 → 150 px (**−156 px**) | 436 → 278 px (**−158 px**) | 1,198 → 1,012 px (**−186 px**) |
| `#geographic` | 306 → 150 px (**−156 px**) | 420 → 262 px (**−158 px**) | 1,450 → 1,266 px at 1440 px; 1,441 → 1,257 px at 1920/2560 px (**−184 px**) |
| `#urban-rural` | 361 → 202 px (**−159 px**) | 491 → 330 px (**−161 px**) | 1,557 → 1,366 px (**−191 px**) |

The removed hero occupied `y=72–206` (134 px) on all before captures. The
after captures have no `.hero-banner`; the report header, source-date pills and
the urban/rural category selector remain visible. At 2560×1600, the browser
document height remains 1600 px where the viewport is taller than the content;
the content footprints still reduce as shown above. No fixed-height container
was added to hide content.

All three after captures measured `document.documentElement.scrollWidth` equal
to the viewport width. The bounded state table and keyboard-focusable rows
remain in the natural document flow.

## Interaction and data-boundary checks

- `#national` loaded with two source-date pills, no hero element and three
  navigation buttons. A power-band legend selection added one selected band;
  `Clear band` restored zero selected bands.
- `#geographic` loaded all 16 comparison-table rows with no horizontal
  overflow. Clicking a row selected one row and showed the selection banner;
  clearing restored zero selected rows and removed the banner.
- `#urban-rural` loaded four category buttons. Selecting a category set one
  `aria-pressed="true"` state; clearing restored zero selected categories.
- Header navigation moved `urban-rural → national → urban-rural`, and the
  final route had no stale category selection.
- Existing data checks still reconcile the 16-state scope, 33 KBA history
  observations, national/state totals and the four mutually exclusive power
  bands. The BBSR view remains 400 historical units, 401 source components and
  211,253 charging points.

## Before captures

- [National 1440×900](batch25_1_visual_qa/before/national_1440x900.png) ·
  [1920×1080](batch25_1_visual_qa/before/national_1920x1080.png) ·
  [2560×1600](batch25_1_visual_qa/before/national_2560x1600.png)
- [Geographic 1440×900](batch25_1_visual_qa/before/geographic_1440x900.png) ·
  [1920×1080](batch25_1_visual_qa/before/geographic_1920x1080.png) ·
  [2560×1600](batch25_1_visual_qa/before/geographic_2560x1600.png)
- [Urban/rural 1440×900](batch25_1_visual_qa/before/urban-rural_1440x900.png) ·
  [1920×1080](batch25_1_visual_qa/before/urban-rural_1920x1080.png) ·
  [2560×1600](batch25_1_visual_qa/before/urban-rural_2560x1600.png)

## After captures

- [National 1440×900](batch25_1_visual_qa/after/national_1440x900.png) ·
  [1920×1080](batch25_1_visual_qa/after/national_1920x1080.png) ·
  [2560×1600](batch25_1_visual_qa/after/national_2560x1600.png)
- [Geographic 1440×900](batch25_1_visual_qa/after/geographic_1440x900.png) ·
  [1920×1080](batch25_1_visual_qa/after/geographic_1920x1080.png) ·
  [2560×1600](batch25_1_visual_qa/after/geographic_2560x1600.png)
- [Urban/rural 1440×900](batch25_1_visual_qa/after/urban-rural_1440x900.png) ·
  [1920×1080](batch25_1_visual_qa/after/urban-rural_1920x1080.png) ·
  [2560×1600](batch25_1_visual_qa/after/urban-rural_2560x1600.png)

## Validation commands

The final validation sequence is:

```text
npm run check
npm run build
git diff --check
```

`npm run check`, `npm run build` and `git diff --check` passed after the
documentation and runtime changes were applied. The production build emitted
only the existing non-blocking ECharts chunk-size advisory.
