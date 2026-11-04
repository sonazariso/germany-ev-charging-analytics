# Attribution and third-party notices

Code is covered by the tracked [MIT license](../LICENSE). Official data and
third-party geometry are separate and retain their own terms.

## BNetzA

Source: [Bundesnetzagentur E-Mobilität](https://www.bundesnetzagentur.de/DE/Fachthemen/ElektrizitaetundGas/E-Mobilitaet/start.htm),
including the 2026-09-30 Ladesäulenregister snapshot recorded in
[`config/sources.json`](../config/sources.json). The manifest declares
CC BY 4.0 and requires attribution to `bundesnetzagentur.de`.

The BNetzA [Ladesäulenkarte usage notice](https://www.bundesnetzagentur.de/DE/Fachthemen/ElektrizitaetundGas/E-Mobilitaet/Ladesaeulenkarte/start.html)
states that the published register data are freely available under CC BY 4.0
and specifies `bundesnetzagentur.de` as the attribution. This supports source
use and transformation with attribution; it is not blanket approval for every
field, identifier, coordinate, screenshot or redistribution package.

## KBA

Source: [KBA FZ 27](https://www.govdata.de/suche/daten/fz-27-2026-bestand-an-kraftfahrzeugen-und-kraftfahrzeuganhangern-nach-ausgewahlten-merkmalen-bu),
using the January, April, and July 2026 snapshots recorded in the manifest.
The declared license is Datenlizenz Deutschland – Namensnennung 2.0, with
attribution to the Kraftfahrt-Bundesamt.

The [GovData FZ 27 record](https://www.govdata.de/suche/daten/fz-27-2026-bestand-an-kraftfahrzeugen-und-kraftfahrzeuganhangern-nach-ausgewahlten-merkmalen-bu)
labels the dataset as free use under Datenlizenz Deutschland Namensnennung
2.0. The [license text](https://www.govdata.de/dl-de/by-2-0) permits copying,
processing, combining and transmission subject to the provider name, license
name/link, dataset URI, and a notice when the data are changed. The dashboard
uses aggregated/derived results, so the release review must preserve that
source note and confirm the exact redistributed fields.

## BBSR

Source: [BBSR reference tables](https://www.bbsr.bund.de/BBSR/DE/forschung/raumbeobachtung/Raumabgrenzungen/downloads/download-referenzen.html),
using the `raumgliederungen-referenzen-2025.xlsx` geographic stand
2025-12-31. The declared license is Datenlizenz Deutschland – Namensnennung –
Version 2.0; recommended attribution is “Bundesinstitut für Bau-, Stadt- und
Raumforschung: Laufende Raumbeobachtung des BBSR”. The tracked BBSR CSV is a
changed/derived reference and remains separate from the KBA registration-region
model.

The dataset-specific license and attribution are recorded in the local source
manifest from the official workbook's usage notes and the [BBSR reference
download page](https://www.bbsr.bund.de/BBSR/DE/forschung/raumbeobachtung/Raumabgrenzungen/downloads/download-referenzen.html).
The applicable [DL-DE/by-2.0 license text](https://www.govdata.de/dl-de/by-2-0)
requires a provider, license/dataset URI and change notice where supplied.
Publication of the tracked derived BBSR reference and dashboard JSON still
requires owner/legal confirmation; this document does not declare that review
approved.

## State-map geometry

The local 16-state asset is credited in
[`web/public/data/geo-attribution.md`](../web/public/data/geo-attribution.md) to
[DeutschlandGeoJSON](https://github.com/isellsoap/deutschlandGeoJSON), with
GIS-DATA / DIVA-GIS upstream credit. The source repository records the
Unlicense. The local SHA-256 is recorded beside the asset. The geometry is
used only for visual recognition; dashboard metrics are not derived from it.

The source repository's [license file](https://github.com/isellsoap/deutschlandGeoJSON/blob/main/LICENSE.md)
places the source in the public domain under the Unlicense and its README
credits GIS-DATA. The local asset keeps those credits and records a checksum;
the owner should still approve redistribution of the exact copied geometry and
any retained screenshots before publication.

## Frontend dependencies

The locked direct frontend dependencies report these package licenses in their
installed `package.json` metadata: React and React DOM (MIT), Vite and
`@vitejs/plugin-react` (MIT), Apache ECharts (Apache-2.0), TypeScript
(Apache-2.0), and Lucide React (ISC). The app loads no external web font; its
CSS uses system font fallbacks. Keep the dependency notices with any future
bundle-redistribution review.

## Project brand assets

The exact color-only recoloring of the owner-supplied icon is installed as the
size set under `web/public/branding/`, with `icon-1024.png` as the canonical
file and `favicon.ico` as the browser icon. These are decorative project
identity assets, not source-data evidence or geographic content. Batch 25.1
removed the previously supplied photographic hero from the active runtime and
repository; it is not part of the current artifact. Confirm the applicable
Adobe/account terms and owner redistribution approval for the remaining icon
assets before public publication.

## Publication rule

These notices record the repository’s current provenance. They are not a
blanket legal opinion that every source-derived extract, identifier,
coordinate, screenshot, or historical workbook artifact may be redistributed.
Complete the owner/legal review before enabling the Pages workflow.

## Batch 28 evidence boundary

Source data use, redistribution of original workbooks, publication of
aggregated analytical results, source attribution, and the MIT software license
are separate decisions. Batch 28 found authoritative evidence for the stated
BNetzA, KBA, BBSR and map terms, but did not grant legal approval for the
tracked derived extracts, coordinates, screenshots, historical workbook
artifacts or the owner-supplied/recolored Adobe icon assets. Those approvals
remain publication blockers.
