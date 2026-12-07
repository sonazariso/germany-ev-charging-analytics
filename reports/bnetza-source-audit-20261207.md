# BNetzA lossless typed-separation source audit

Status: **PASS**

This is a read-only XLSX/source-reader audit. It did not connect to SQL Server and performed no database or workbook writes.

## Source identity

- Path: `C:\PowerBI\EVChargingRaw\bnetza\Ladesaeulenregister_BNetzA_2026-09-30.xlsx`
- SHA-256: `1e82c1734b17e17e51092a0f9460a5e204888569fb12aa5940b30e9cdb726342` (expected `1e82c1734b17e17e51092a0f9460a5e204888569fb12aa5940b30e9cdb726342`)
- Worksheet: `Ladesäulenregister` ordinal `1`
- Header/data boundary: Excel row `11` / `12`
- Reference date: `2026-09-30`

## Source counts

- Retained RAW-shaped rows: `117673`; Data rows: `117662`; non-Data rows: `11`
- Populated cells across the entire retained worksheet: `2797764`
- Data positions represented by the two typed tables: `5530114` (`117662 × 47`)
- Six fixed point-slot occurrences: `705972`; populated slots: `211253`
- Declared charging points: `211253`

## Hash-chain evidence

- Row-hash definition: `SHA256(initial empty state followed by each normalized source-row SHA256 digest in retained worksheet row order)`
- Row-hash chain: `655850b9f6431743a9ec5ac6b593f614e3b78ebd95143762822f58d8bcff7896`
- Presence-mask definition: `SHA256(initial empty state followed by each six-byte normalized source-column presence mask in retained worksheet row order)`
- Presence-mask chain: `bf2e9df15fd09dd22d3bb9a0bf2eadc4cd550c4cc812262e2fe723fd091b72d0`

## Exact mapping

The JSON report contains the 47-position mapping, exact UTF-8 and UTF-16LE header bytes, Unicode code points, source provenance, nullable/empty semantics, type candidates, and per-position domain/length diagnostics.

Equipment positions `col_a`–`col_w` are retained in `dbo.BnetzaEquipmentObservation`. Positions `col_x`–`col_au` are retained as six rows per equipment coordinate in `dbo.BnetzaPointSlotOccurrence`, four exact text values per slot. Semicolon-separated source text is not split into extra points.

## Gate results

- `source_hash`: `True`
- `worksheet`: `True`
- `worksheet_ordinal`: `True`
- `header_row`: `True`
- `data_start_row`: `True`
- `retained_rows`: `True`
- `data_rows`: `True`
- `populated_cells_entire_retained_worksheet`: `True`
- `row_hash_chain`: `True`
- `presence_mask_chain`: `True`
- `total_six_slot_occurrences`: `True`
- `populated_slots`: `True`
- `declared_points`: `True`
- `invalid_declared_points`: `True`
- `equipment_ids_unique_non_null`: `True`
- `coordinate_uniqueness`: `True`
- `zero_formulas`: `True`
- `zero_width_violations`: `True`

## Boundary

SQL RAW preserves logical cell text, NULL/empty semantics, row hashes, and presence masks; it does not claim XLSX binary/XML/formatting fidelity. No live SQL target state was queried under the unauthorized sandbox identity.
