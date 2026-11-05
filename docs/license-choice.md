# License and reuse decision

## Batch 38 sanitized-release boundary — 2026-11-05

The [Batch 38 report](../reports/batch38_sanitized_public_release.md) confirms
that MIT remains the code/documentation license only. The independent
history-free candidate contains 42 minimal dashboard files and no screenshots
or branding images. All 34 screenshots and all seven branding files are
excluded; the four direct branding files remain blocked pending exact AI
generation-tool/account/terms evidence and explicit owner permission, while
the three unused sizes are excluded after runtime/workflow review.

The owner’s AI-generation declaration is recorded as provenance context, not
as legal clearance. BNetzA, KBA/DL-DE, BBSR, GeoJSON, coordinates, and derived
CSV/JSON outputs retain their own source terms and final release approval is
still open. The result remains `RELEASE_NO_GO`; no new data license or blanket
permission is inferred.

## Batch 37 owner decision boundary — 2026-11-05

The [Batch 37 owner decision package](../reports/batch37_publication_asset_decisions.md)
does not select a new license or extend MIT. It separates the 34 screenshots,
seven branding files, derived data/map material, and reachable historical
binaries from the MIT-licensed code/documentation.

The recommended default is to exclude all screenshots and the three
unreferenced icon sizes, and to keep the four directly used branding files
only after exact owner permission/attribution is recorded; otherwise use
cleared replacements. The current 19 outgoing commits also contain a deleted
hero and source-icon blob, so a sanitized snapshot/new repository or separately
approved backup-first history cleanup is required before public Git history is
accepted. No legal permission is inferred and the status remains
`RELEASE_NO_GO`.

## Batch 36 audit boundary — 2026-11-05

Batch 36 completed the exact-file inventory required by the publication gate:
34 retained visual-QA screenshots and seven active branding files. All 41 are
`UNVERIFIED` for redistribution because the repository contains no complete
capture release record, original-source clearance, branding creator record, or
account-specific license for those exact files. The seven branding files are
byte-matched to the owner-supplied publish-kit archive, but byte provenance is
not permission. The screenshots are not in the Pages artifact; the branding
files are.

The MIT code license remains distinct from official data, derived extracts,
map geometry, screenshots, and branding. The current release remains
`RELEASE_NO_GO`; do not push or deploy until the owner-approved release
inventory and required source notices are complete. No asset was deleted or
replaced in this audit. See the [Batch 36 audit report](../reports/batch36_asset_rights_publication_audit.md).

## Batch 33 owner decision and current boundary — 2026-11-04

The owner accepted the documented historical local-path exposure without a
Git-history rewrite and accepted the direct `echarts@5.6.0` moderate advisory
only through `2026-12-04`, with no vulnerable Lines-series use identified.
Neither decision extends MIT to data or visual assets. Publication is limited
to files with verified redistribution rights and required attribution.

For this preflight, BNetzA, KBA, BBSR, and GeoJSON source-term evidence is
recorded, while the exact redistribution rights for 34 retained screenshots
and seven active branding files remain unverified. The release decision is
therefore `RELEASE_NO_GO`; do not push or deploy until those assets are
approved or removed and real-device mobile QA is complete. See the [Batch 33
preflight report](../reports/batch33_final_publication_preflight.md).

## Current state

The tracked root [`LICENSE`](../LICENSE) is an MIT license for project code
and documentation. It was established in Batch 04 and expressly says that
official datasets retain their own attribution and reuse licenses.

This document does not select a new license and does not extend MIT to the
official data, source-derived extracts, map geometry, screenshots, or
historical workbook artifacts.

## Before public publication

The owner must confirm, in the release review, that:

1. MIT remains the intended code license and the copyright notice is correct;
2. BNetzA, KBA, BBSR, and map-geometry attribution/reuse terms are satisfied;
3. the tracked derived CSV/JSON extracts and any screenshots may be
   redistributed under the applicable source terms;
4. source identifiers, coordinates, and presentation artifacts are in scope;
5. any future non-web reporting artifact has its own license and account
   approval; the current product is the static React/ECharts dashboard.

Until those decisions are recorded, the repository is not publication-ready.
Do not replace `LICENSE` or add a data license by assumption.

## Batch 28 evidence review

The official BNetzA notice supports CC BY 4.0 use of the published register
with `bundesnetzagentur.de` attribution. The official GovData FZ 27 record
identifies Datenlizenz Deutschland – Namensnennung 2.0, whose terms require a
provider, license/link, dataset URI and a change notice where applicable. The
local BBSR manifest records the official workbook's DL-DE/by-2.0 attribution
and the local map notice records the Unlicense/GIS-DATA provenance.

These findings distinguish:

- source-data use in local analysis;
- redistribution of original workbooks or source-level fields;
- publication of aggregated or transformed analytical results;
- attribution and change notices; and
- the separate MIT license for project code and documentation.

Batch 28 did not declare any of the derived extract, coordinate, screenshot,
historical-workbook or owner-supplied icon redistribution cases approved. The
owner/legal review and exact release asset decision remain open.

## Batch 31 sign-off status — 2026-11-04

Batch 31 rechecked the current BNetzA and KBA notices and the preserved BBSR
and map records. The evidence supports the documented source terms, but does
not approve the exact release package. The tracked dashboard JSON/CSV outputs
are changed or aggregated presentation artifacts; map geometry, screenshots,
and the owner-supplied/recolored icon set are separate decisions. The BBSR
official page returned HTTP 503 during the current check, so its local
manifest record remains evidence pending external re-verification.

Status: `NEEDS_EXTERNAL_VERIFICATION` / `OWNER_APPROVAL_REQUIRED`. Keep the
MIT code license distinct from all data and asset terms, and do not mark the
publication gate complete until the owner/legal reviewer signs the exact
release inventory and required source notices.

## Batch 32 final gate status — 2026-11-04

`BATCH32_READY_FOR_OWNER_SIGNOFF` does not change the license decision. The
active release candidate consists of MIT code/documentation, transformed or
aggregated BNetzA/KBA/BBSR CSV/JSON outputs, copied GeoJSON with coordinates,
and owner-supplied/recolored branding. The former hero is absent; screenshots
are historical evidence unless separately retained. BNetzA/KBA/GeoJSON source
terms are documented, but BBSR availability was inconsistent in this batch
(web source check HTTP 503; direct Node link probe HTTP 200). Exact
redistribution of derived outputs, geometry, coordinates, screenshots, and
branding remains `OWNER-APPROVAL-REQUIRED`. No approval is inferred from the
local build or source-license text.
