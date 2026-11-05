# Attribution and third-party notices

Code is covered by the tracked [MIT license](../LICENSE). Official data and
third-party geometry are separate and retain their own terms.

## Batch 38 sanitized-release boundary — 2026-11-05

The [Batch 38 report](../reports/batch38_sanitized_public_release.md) records
the source-notice review and the blocked candidate snapshot. The owner stated
that the logo/branding images were created using AI generation tools; no exact
tool, account, generation-date terms, prompt/reference record, or exact-file
permission was supplied. Visual inspection found no apparent third-party mark,
watermark, or embedded text, but the four direct branding files remain
`OWNER_REVIEW_REQUIRED`. The 34 screenshots and all seven branding files are
excluded from the candidate, so no source-data license is being used to clear
them.

The current notice boundary is:

- [BNetzA Ladesäulenkarte](https://www.bundesnetzagentur.de/DE/Fachthemen/ElektrizitaetundGas/E-Mobilitaet/Ladesaeulenkarte/start.html): CC BY 4.0 with `bundesnetzagentur.de` attribution for the register data notice.
- [KBA FZ 27 GovData record](https://www.govdata.de/suche/daten/fz-27-2026-bestand-an-kraftfahrzeugen-und-kraftfahrzeuganhangern-nach-ausgewahlten-merkmalen-bu) and [DL-DE/by-2.0](https://www.govdata.de/dl-de/by-2-0): provider, license/link, dataset URI, and changed-data source-note conditions apply.
- [BBSR reference page](https://www.bbsr.bund.de/BBSR/DE/forschung/raumbeobachtung/Raumabgrenzungen/downloads/download-referenzen.html): local usage/attribution evidence is preserved, but the Batch 38 external check returned HTTP 503; exact derived-extract approval remains open.
- [DeutschlandGeoJSON](https://github.com/isellsoap/deutschlandGeoJSON) and its [Unlicense](https://github.com/isellsoap/deutschlandGeoJSON/blob/main/LICENSE.md): local geometry attribution retains the GIS-DATA / DIVA-GIS credit, source path, coverage, and hash.

The source-derived CSV/JSON/map inventory remains subject to final owner/legal
review. The candidate’s `ATTRIBUTION.md` repeats these notices for a future
public repository.

## Batch 37 owner decision boundary — 2026-11-05

The [Batch 37 decision package](../reports/batch37_publication_asset_decisions.md)
is the current release decision layer for the 34 screenshots and seven
branding files. The default is to exclude all screenshots and the three
unreferenced icon sizes; the four directly used branding files require exact
owner permission/attribution or cleared replacements. No permission is
inferred from MIT, a QA capture report, the owner-supplied byte match, or a
source-data license.

The public `origin/main` currently contains only the older
`web/public/favicon.svg` in its image-like tree. The 19 outgoing commits also
contain the current 41 unverified files and deleted history-only hero/source
icon blobs. A sanitized publication history is therefore required unless the
owner explicitly accepts those exact exposures. BNetzA, KBA, BBSR, and
GeoJSON terms remain source notices for their respective data/geometry; they
do not clear screenshots or branding.

## Batch 36 exact visual-asset audit — 2026-11-05

The [Batch 36 asset-rights audit](../reports/batch36_asset_rights_publication_audit.md)
inventories every retained visual asset. It reconciles 34 tracked historical
visual-QA screenshots and seven active branding files. The screenshots are
local dashboard captures documented by the Batch 24/24.1/25/25.1 QA reports;
they are not referenced by the runtime or copied into the Pages artifact. The
branding files are the owner-supplied exact-recolor set byte-matched to the
publish-kit archive and are copied into the active artifact.

No file-specific redistribution permission, creator record, account/source
license, or complete underlying source/brand clearance was found for either
class. The exact screenshot and branding classifications are therefore
`UNVERIFIED`; no permission is inferred from the project MIT license, a local
QA report, a byte match, or a prompt-level owner instruction. No image was
deleted or replaced. The former photographic hero remains absent from the
active runtime.

## Batch 33 final asset-rights preflight — 2026-11-04

The source-term evidence was rechecked for the exact local candidate. BNetzA
remains CC BY 4.0 with `bundesnetzagentur.de` attribution; KBA FZ 27 remains
under Datenlizenz Deutschland – Namensnennung 2.0; the BBSR workbook usage
sheet records Datenlizenz Deutschland – Namensnennung – Version 2.0 and the
recommended BBSR attribution; and the copied state GeoJSON remains attributed
to GIS-DATA / DIVA-GIS under its Unlicense source notice. The BBSR web check
was transiently inconsistent, so the direct page response and preserved
workbook usage record are documented together rather than treated as a blanket
approval.

The active candidate contains transformed/aggregated JSON, copied state
geometry with coordinates, seven branding files (favicon plus six PNGs), and
no hero/banner. The repository retains 34 historical visual-QA screenshots.
Source terms support the named data use, but no third-party redistribution
right was inferred for the exact screenshot or owner-supplied branding files.
Those 41 visual assets remain `RIGHTS-NOT-VERIFIED` and are blockers unless
documented rights/attribution are added or the files are excluded from the
publication inventory.

The complete file inventory, checksums, source URLs, and release decision are
in the [Batch 33 final publication preflight](../reports/batch33_final_publication_preflight.md).

## Batch 32 source-rights gate — 2026-11-04

The final gate rechecked the cited source pages and the active artifact
boundary. The BNetzA notice continues to link the public register to CC BY 4.0;
the KBA GovData record identifies the Kraftfahrt-Bundesamt dataset and the
DL-DE/by-2.0 text permits copying, processing, combining, and transmission
with the provider, license/link, dataset URI, and changed-data notice where
supplied. BBSR availability was inconsistent in this batch: the web source
check returned HTTP 503 while the direct Node Markdown-link probe returned
HTTP 200, so its local manifest/workbook record remains pending external
re-verification. The copied GeoJSON source remains attributed to
GIS-DATA/DIVA-GIS and the Unlicense source repository.

The active web artifact contains transformed/aggregated CSV/JSON outputs, the
copied state geometry (and its coordinates), six recolored icon PNGs plus a
favicon, and no photographic/generated hero. The active CSV/JSON outputs do
not contain point-location coordinate fields. Historical screenshots and any
retained hero are outside the active Pages artifact. These facts document
modifications and scope; they do not approve redistribution. Owner/legal
review must approve or reject each exact release asset and the runtime/source
notice placement before publication.

## Batch 31 source-term recheck — 2026-11-04

The current release review rechecked the source notices and separated the
release materials by scope:

| Material | Current evidence and access date | Term / required credit | Batch 31 status |
|---|---|---|---|
| BNetzA Ladesäulenregister | [Official usage notice](https://www.bundesnetzagentur.de/DE/Fachthemen/ElektrizitaetundGas/E-Mobilitaet/Ladesaeulenkarte/start.html), checked 2026-11-04; local source identity in `config/sources.json` | CC BY 4.0; `bundesnetzagentur.de` | Source use and transformation are supported with attribution. Exact fields, identifiers, coordinates, screenshots, and derived release packaging still require owner/legal confirmation. |
| KBA FZ 27 | [GovData record](https://www.govdata.de/suche/daten/fz-27-2026-bestand-an-kraftfahrzeugen-und-kraftfahrzeuganhangern-nach-ausgewahlten-merkmalen-bu) and [DL-DE/by-2.0 text](https://www.govdata.de/dl-de/by-2-0), checked 2026-11-04 | Datenlizenz Deutschland – Namensnennung 2.0; provider `Kraftfahrt-Bundesamt`; license/link, dataset URI, and change notice where applicable | Copying/processing/combining is supported by the license terms; exact changed CSV/JSON asset scope and source-note placement remain owner/legal gates. |
| BBSR reference | Local `data/reference/bbsr_source_manifest.json` and preserved workbook usage record checked 2026-11-02; web source check returned HTTP 503 while the direct Node link probe returned HTTP 200 on 2026-11-04 | Datenlizenz Deutschland – Namensnennung – Version 2.0; `Bundesinstitut für Bau-, Stadt- und Raumforschung: Laufende Raumbeobachtung des BBSR` | Availability/source-note evidence is inconsistent. The tracked CSV and dashboard outputs are changed/derived references and remain unapproved for release until externally re-verified and reviewed. |
| State-map GeoJSON | Local [`geo-attribution.md`](../web/public/data/geo-attribution.md), source [README](https://github.com/isellsoap/deutschlandGeoJSON/blob/main/README.md), and [license](https://github.com/isellsoap/deutschlandGeoJSON/blob/main/LICENSE.md), checked 2026-11-04 | Unlicense/public-domain dedication; retain GIS-DATA / DIVA-GIS credit and source URLs | Local credit and checksum are present. Owner approval is still required for redistribution of the exact copied geometry and any screenshots. |
| Brand assets and screenshots | Owner-supplied exact-recolor icon set and retained visual-QA captures | No Adobe/account redistribution term or blanket data-license extension is assumed | Owner approval is required. The photographic hero is removed from the active artifact. |

These terms do not approve a release package. Raw workbooks are ignored and
remain local; tracked derived CSV/JSON, aggregated presentation data,
coordinates, screenshots, and branding must each be included or excluded by
the owner-approved release inventory. The runtime currently carries map
provenance and source dates but does not display the complete BNetzA/KBA/BBSR
license notices; no dashboard design change was made in Batch 31.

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
