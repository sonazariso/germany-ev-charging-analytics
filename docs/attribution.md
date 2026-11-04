# Attribution and third-party notices

Code is covered by the tracked [MIT license](../LICENSE). Official data and
third-party geometry are separate and retain their own terms.

## BNetzA

Source: [Bundesnetzagentur E-Mobilität](https://www.bundesnetzagentur.de/DE/Fachthemen/ElektrizitaetundGas/E-Mobilitaet/start.htm),
including the 2026-09-30 Ladesäulenregister snapshot recorded in
[`config/sources.json`](../config/sources.json). The manifest declares
CC BY 4.0 and requires attribution to `bundesnetzagentur.de`.

## KBA

Source: [KBA FZ 27](https://www.govdata.de/suche/daten/fz-27-2026-bestand-an-kraftfahrzeugen-und-kraftfahrzeuganhangern-nach-ausgewahlten-merkmalen-bu),
using the January, April, and July 2026 snapshots recorded in the manifest.
The declared license is Datenlizenz Deutschland – Namensnennung 2.0, with
attribution to the Kraftfahrt-Bundesamt.

## BBSR

Source: [BBSR reference tables](https://www.bbsr.bund.de/BBSR/DE/forschung/raumbeobachtung/Raumabgrenzungen/downloads/download-referenzen.html),
using the `raumgliederungen-referenzen-2025.xlsx` geographic stand
2025-12-31. The declared license is Datenlizenz Deutschland – Namensnennung –
Version 2.0; recommended attribution is “Bundesinstitut für Bau-, Stadt- und
Raumforschung: Laufende Raumbeobachtung des BBSR”. The tracked BBSR CSV is a
changed/derived reference and remains separate from the KBA registration-region
model.

## State-map geometry

The local 16-state asset is credited in
[`web/public/data/geo-attribution.md`](../web/public/data/geo-attribution.md) to
[DeutschlandGeoJSON](https://github.com/isellsoap/deutschlandGeoJSON), with
GIS-DATA / DIVA-GIS upstream credit. The source repository records the
Unlicense. The local SHA-256 is recorded beside the asset. The geometry is
used only for visual recognition; dashboard metrics are not derived from it.

## Frontend dependencies

The locked direct frontend dependencies report these package licenses in their
installed `package.json` metadata: React and React DOM (MIT), Vite and
`@vitejs/plugin-react` (MIT), Apache ECharts (Apache-2.0), TypeScript
(Apache-2.0), and Lucide React (ISC). The app loads no external web font; its
CSS uses system font fallbacks. Keep the dependency notices with any future
bundle-redistribution review.

## Project brand assets

`web/public/assets/ev-charging-hero.png` (2688 × 1536) was supplied by the
owner from the Adobe-generated project previews on 2026-11-04. The exact
color-only recoloring of the original icon is installed as the size set under
`web/public/branding/` with `icon-1024.png` as the canonical file and
`favicon.ico` as the browser icon. They are decorative project identity assets,
not source-data evidence or geographic content. The hero is cropped to its
charging-scene portion and its generated lettering is not used as dashboard
copy. Confirm the applicable Adobe/account terms and owner redistribution
approval before public publication.

## Publication rule

These notices record the repository’s current provenance. They are not a
blanket legal opinion that every source-derived extract, identifier,
coordinate, screenshot, or historical workbook artifact may be redistributed.
Complete the owner/legal review before enabling the Pages workflow.
