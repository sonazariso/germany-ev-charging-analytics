# License and reuse decision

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
