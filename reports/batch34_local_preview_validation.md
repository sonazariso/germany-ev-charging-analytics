# Batch 34 — Local preview repair and four-route QA

**Date:** 2026-11-04
**Result:** `LOCAL_PREVIEW_PATH_PASS`

## Objective and scope

Repair the local Pages-base preview path for the existing static React/Vite
dashboard, diagnose the listeners on ports 4178 and 4180, start a clean
preview on port 4181, and verify the generated artifact and all four hash
routes. No application source, data, KPI calculation, design, dependency,
remote, upload, deployment, or public URL was changed.

## Exact root cause

The existing `web/dist/` artifact had correctly been built with
`VITE_BASE_PATH=/germany-ev-charging-analytics/`. Its `dist/index.html`
therefore referenced the JavaScript, CSS, branding, JSON, and GeoJSON below
that repository path.

Port 4180 was a plain `vite preview` serving `web/dist` at the server root.
Opening `http://localhost:4180/` returned the Pages-base HTML, but the browser
then requested `/germany-ev-charging-analytics/assets/...` from a server that
was not mounted at that prefix. The project-prefixed asset requests were
returned as fallback HTML (and the browser Console recorded a 404 for the
JavaScript request during reproduction), so the module did not load and React
never mounted. This caused the white page. Port 4178 was already occupied by a
separate path-aware static server; restarting another server there correctly
produced the “already in use” error.

No source-code defect or data defect was found.

## Process diagnosis

| Port | Process and scope | Result before repair |
|---|---|---|
| 4178 | PID 856, `node --input-type=module`, cwd `web`, listener `*:4178` | Existing path-aware server. Base HTML and base-prefixed assets returned 200; root `/` returned 404. Preserved and not terminated. |
| 4180 | PID 3083, `vite preview --host 0.0.0.0 --port 4180 --strictPort`, cwd `web`, listener `*:4180` | Root HTML returned 200, but it referenced the Pages prefix while the preview was mounted at `/`; project-prefixed JS/CSS/data requests were not served as their correct asset types. Preserved and not terminated. |
| 4181 | New ephemeral path-aware static preview, listener `*:4181` | Serves the generated `dist/` artifact below `/germany-ev-charging-analytics/`. |

## Commands and results

- `npm run check` — passed: data preparation, Report 04 assertions, and
  TypeScript validation.
- `VITE_BASE_PATH=/germany-ev-charging-analytics/ npm run build` — passed;
  Vite generated the 13-file Pages-base artifact. The only message was the
  existing large-JavaScript-chunk warning.
- The clean 4181 preview was started from `web/` on `0.0.0.0` with a
  temporary Node static server that maps the configured repository base path
  to `dist/`; no server file was added to the repository.
- `lsof -nP -iTCP:4181 -sTCP:LISTEN` — confirmed PID 3812 listening on
  `*:4181`.
- `http://localhost:4181/germany-ev-charging-analytics/` — HTTP 200.
- Mac loopback asset smoke — HTTP 200 for HTML, JavaScript, CSS, dashboard
  JSON, GeoJSON, attribution, favicon, and all six PNG branding sizes.
- `dashboard.json` parsed successfully with the expected top-level sections;
  GeoJSON parsed as a `FeatureCollection` with 16 features.

## Browser Console and render QA

Chrome reproduction on port 4180 showed:

```text
Failed to load resource: the server responded with a status of 404 (Not Found)
index-DRbqPVhl.js:1 Failed to load resource: the server responded with a status of 404 (Not Found)
http://localhost:4180/germany-ev-charging-analytics/assets/index-DRbqPVhl.js
```

After the rebuild and 4181 launch, Chrome visibly rendered the dashboard and
DevTools reported `0 messages in console`. The rendered page text confirmed
the following route content:

| Route | Render verification |
|---|---|
| `#national` | “Germany EV Charging Analytics” / “National Summary”, KPI cards, charging mix, stock history, power-band and equipment-status charts. |
| `#geographic` | “Geographic View”, Germany state map, 16-state table, ranking and BEV penetration chart. |
| `#urban-rural` | “Urban vs. Rural Charging Infrastructure”, four BBSR categories, charts, 400 historical units and comparison table. |
| `#fleet-charging` | “EV Fleet & Charging Regional Distribution”, 16-state status-only comparison, share-difference chart, table and methodology disclosure. |

## Verified URLs

All four route URLs below use the same verified base and differ only by hash:

- Mac loopback: `http://localhost:4181/germany-ev-charging-analytics/#national`
- Mac loopback: `http://localhost:4181/germany-ev-charging-analytics/#geographic`
- Mac loopback: `http://localhost:4181/germany-ev-charging-analytics/#urban-rural`
- Mac loopback: `http://localhost:4181/germany-ev-charging-analytics/#fleet-charging`
- LAN/mobile: `http://192.168.178.67:4181/germany-ev-charging-analytics/#national`
- LAN/mobile: `http://192.168.178.67:4181/germany-ev-charging-analytics/#geographic`
- LAN/mobile: `http://192.168.178.67:4181/germany-ev-charging-analytics/#urban-rural`
- LAN/mobile: `http://192.168.178.67:4181/germany-ev-charging-analytics/#fleet-charging`

The listener is bound to `0.0.0.0`, so the LAN URLs are the correct addresses
for a phone on the same Wi-Fi while the 4181 terminal remains running. A
Mac-originated request to its own LAN IP returned an empty reply (the same
hairpin limitation documented in the previous QA), so real-device mobile
access still requires owner-operated phone verification.

## Scope confirmation

The final tracked diff contains documentation only. Hashes for the application
source, Vite configuration, package manifests/lockfile, dashboard JSON, and
GeoJSON remained unchanged across the build. No process on 4178 or 4180 was
terminated. No remote was added, and nothing was pushed, uploaded, dispatched,
or deployed.
