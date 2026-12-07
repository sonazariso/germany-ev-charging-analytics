# KBA FZ27 semantic-row audit closure

Status: `READY_FOR_APPROVED_DEPLOYMENT` for the source and semantic audit gates,
as of 2026-12-01 17:36 UTC. No KBA migration or production repair was run.

Evidence:

- [source inventory](../reports/kba-analytical-source-inventory-20261201T173216Z.json)
- [independent semantic reconciliation](../reports/kba-semantic-reconciliation-20261201T173558Z.json)
- `reports/full-original-source-import.json` (local-only evidence; retained outside public Git)

## Reconciled totals

| Measure | Result |
|---|---:|
| Approved workbooks | 3 |
| Approved worksheets | 60 |
| Retained RAW rows | 62,181 |
| RAW `Data` rows | 61,173 |
| Semantic rows | 61,193 |
| Net semantic minus RAW `Data` | +20 |
| Positional field occurrences | 917,895 (`61,193 × 15`) |
| Unique selected observation coordinates | 61,193 |
| Duplicate selected coordinates | 0 |
| Missing selected coordinates | 0 |
| Positive worksheet deltas | +312 |
| Negative worksheet deltas | -292 |
| Net worksheet delta | +20 |

The independent scan reproduced the source-audit counts and hashes. The
workbook-level net deltas are January `+5`, April `+7`, and July `+8`.

## Source-row-kind distribution

The counts below are retained-row counts, followed by semantic inclusion
counts where applicable.

| SourceFileId | Workbook | Blank | Header | Metadata | Subtotal | Footnote | Data | Included Data | Included Subtotal |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 2 | `fz27_202601.xlsx` | 127 | 2 | 5 | 181 | 21 | 20,379 | 20,241 | 143 |
| 3 | `fz27_202604.xlsx` | 128 | 1 | 5 | 182 | 19 | 20,390 | 20,253 | 144 |
| 4 | `fz27_202607.xlsx` | 129 | 1 | 5 | 183 | 19 | 20,404 | 20,267 | 145 |
| **Total** |  | **384** | **4** | **15** | **546** | **59** | **61,173** | **60,761** | **432** |

Across all sources, semantic inclusion/exclusion by `SourceRowKind` is:

| SourceRowKind | Included | Excluded | Rule |
|---|---:|---:|---|
| `Data` | 60,761 | 412 | Included only inside an approved statistical boundary; introductory/chart rows and preamble/trailing rows are excluded. |
| `Subtotal` | 432 | 114 | Included only inside an approved FZ 27.1–FZ 27.17 statistical boundary, excluding FZ 27.13. |
| `Blank` | 0 | 384 | Preserved in RAW; not an analytical observation. |
| `Header` | 0 | 4 | Preserved in RAW; structural/header content. |
| `Metadata` | 0 | 15 | Preserved in RAW; introductory or source metadata. |
| `Footnote` | 0 | 59 | Preserved in RAW; source note/copyright content. |
| **Total** | **61,193** | **988** | Every retained row has an explained status. |

For every worksheet, the delta is independently reconciled by:

```text
semantic_rows - raw_data_rows
    = included_subtotal_rows - excluded_data_rows
```

## All worksheet reconciliation counts

`Excluded other` is the sum of excluded `Blank`, `Header`, `Metadata`, and
`Footnote` rows. The complete row-kind/status breakdown is retained in the
JSON evidence report.

| SourceFileId | Worksheet | Raw Data | Included Data | Included Subtotal | Semantic Rows | Delta | Excluded Data | Excluded Subtotal | Excluded Blank | Excluded Other |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2 | Deckblatt | 6 | 0 | 0 | 0 | -6 | 6 | 0 | 10 | 0 |
| 2 | Impressum | 14 | 0 | 0 | 0 | -14 | 14 | 0 | 11 | 1 |
| 2 | Inhaltsverzeichnis | 27 | 0 | 0 | 0 | -27 | 27 | 2 | 9 | 6 |
| 2 | FZ 27.1 | 17 | 17 | 1 | 18 | +1 | 0 | 0 | 4 | 6 |
| 2 | FZ 27.2 | 112 | 107 | 37 | 144 | +32 | 5 | 1 | 4 | 0 |
| 2 | FZ 27.3 | 184 | 179 | 19 | 198 | +14 | 5 | 1 | 4 | 0 |
| 2 | FZ 27.4 | 112 | 107 | 37 | 144 | +32 | 5 | 1 | 4 | 0 |
| 2 | FZ 27.5 | 58 | 53 | 1 | 54 | -4 | 5 | 2 | 4 | 1 |
| 2 | FZ 27.6 | 93 | 89 | 1 | 90 | -3 | 4 | 3 | 4 | 1 |
| 2 | FZ 27.7 | 52 | 47 | 17 | 64 | +12 | 5 | 2 | 4 | 1 |
| 2 | FZ 27.8 | 12 | 7 | 1 | 8 | -4 | 5 | 4 | 4 | 1 |
| 2 | FZ 27.9 | 36 | 31 | 0 | 31 | -5 | 5 | 4 | 4 | 1 |
| 2 | FZ 27.10 | 35 | 30 | 0 | 30 | -5 | 5 | 4 | 4 | 1 |
| 2 | FZ 27.11 | 90 | 85 | 1 | 86 | -4 | 5 | 4 | 3 | 3 |
| 2 | FZ 27.12 | 82 | 73 | 1 | 74 | -8 | 9 | 1 | 4 | 1 |
| 2 | FZ 27.13 | 5 | 0 | 0 | 0 | -5 | 5 | 0 | 34 | 0 |
| 2 | FZ 27.14 | 81 | 75 | 8 | 83 | +2 | 6 | 0 | 4 | 1 |
| 2 | FZ 27.15 | 407 | 401 | 17 | 418 | +11 | 6 | 5 | 4 | 2 |
| 2 | FZ 27.16 | 8,204 | 8,196 | 1 | 8,197 | -7 | 8 | 2 | 4 | 1 |
| 2 | FZ 27.17 | 10,752 | 10,744 | 1 | 10,745 | -7 | 8 | 2 | 4 | 1 |
| 3 | Deckblatt | 6 | 0 | 0 | 0 | -6 | 6 | 0 | 10 | 0 |
| 3 | Impressum | 14 | 0 | 0 | 0 | -14 | 14 | 0 | 11 | 1 |
| 3 | Inhaltsverzeichnis | 27 | 0 | 0 | 0 | -27 | 27 | 2 | 9 | 6 |
| 3 | FZ 27.1 | 17 | 17 | 1 | 18 | +1 | 0 | 0 | 4 | 6 |
| 3 | FZ 27.2 | 112 | 107 | 37 | 144 | +32 | 5 | 1 | 4 | 0 |
| 3 | FZ 27.3 | 184 | 179 | 19 | 198 | +14 | 5 | 1 | 4 | 0 |
| 3 | FZ 27.4 | 112 | 107 | 37 | 144 | +32 | 5 | 1 | 4 | 0 |
| 3 | FZ 27.5 | 58 | 53 | 1 | 54 | -4 | 5 | 2 | 4 | 1 |
| 3 | FZ 27.6 | 93 | 89 | 1 | 90 | -3 | 4 | 3 | 4 | 1 |
| 3 | FZ 27.7 | 52 | 47 | 17 | 64 | +12 | 5 | 2 | 4 | 1 |
| 3 | FZ 27.8 | 19 | 14 | 2 | 16 | -3 | 5 | 4 | 4 | 1 |
| 3 | FZ 27.9 | 37 | 32 | 0 | 32 | -5 | 5 | 4 | 4 | 1 |
| 3 | FZ 27.10 | 35 | 30 | 0 | 30 | -5 | 5 | 4 | 4 | 1 |
| 3 | FZ 27.11 | 91 | 86 | 1 | 87 | -4 | 5 | 4 | 4 | 1 |
| 3 | FZ 27.12 | 83 | 75 | 1 | 76 | -7 | 8 | 1 | 4 | 0 |
| 3 | FZ 27.13 | 5 | 0 | 0 | 0 | -5 | 5 | 0 | 34 | 0 |
| 3 | FZ 27.14 | 82 | 76 | 8 | 84 | +2 | 6 | 0 | 4 | 1 |
| 3 | FZ 27.15 | 407 | 401 | 17 | 418 | +11 | 6 | 5 | 4 | 2 |
| 3 | FZ 27.16 | 8,204 | 8,196 | 1 | 8,197 | -7 | 8 | 2 | 4 | 1 |
| 3 | FZ 27.17 | 10,752 | 10,744 | 1 | 10,745 | -7 | 8 | 2 | 4 | 1 |
| 4 | Deckblatt | 6 | 0 | 0 | 0 | -6 | 6 | 0 | 10 | 0 |
| 4 | Impressum | 14 | 0 | 0 | 0 | -14 | 14 | 0 | 11 | 1 |
| 4 | Inhaltsverzeichnis | 27 | 0 | 0 | 0 | -27 | 27 | 2 | 9 | 6 |
| 4 | FZ 27.1 | 17 | 17 | 1 | 18 | +1 | 0 | 0 | 4 | 6 |
| 4 | FZ 27.2 | 112 | 107 | 37 | 144 | +32 | 5 | 1 | 4 | 0 |
| 4 | FZ 27.3 | 184 | 179 | 19 | 198 | +14 | 5 | 1 | 4 | 0 |
| 4 | FZ 27.4 | 112 | 107 | 37 | 144 | +32 | 5 | 1 | 4 | 0 |
| 4 | FZ 27.5 | 58 | 53 | 1 | 54 | -4 | 5 | 2 | 4 | 1 |
| 4 | FZ 27.6 | 93 | 89 | 1 | 90 | -3 | 4 | 3 | 4 | 1 |
| 4 | FZ 27.7 | 52 | 47 | 17 | 64 | +12 | 5 | 2 | 4 | 1 |
| 4 | FZ 27.8 | 26 | 21 | 3 | 24 | -2 | 5 | 4 | 4 | 1 |
| 4 | FZ 27.9 | 38 | 33 | 0 | 33 | -5 | 5 | 4 | 4 | 1 |
| 4 | FZ 27.10 | 35 | 30 | 0 | 30 | -5 | 5 | 4 | 4 | 1 |
| 4 | FZ 27.11 | 93 | 88 | 1 | 89 | -4 | 5 | 4 | 4 | 1 |
| 4 | FZ 27.12 | 86 | 78 | 1 | 79 | -7 | 8 | 1 | 4 | 0 |
| 4 | FZ 27.13 | 5 | 0 | 0 | 0 | -5 | 5 | 0 | 35 | 0 |
| 4 | FZ 27.14 | 82 | 76 | 8 | 84 | +2 | 6 | 0 | 4 | 1 |
| 4 | FZ 27.15 | 407 | 401 | 17 | 418 | +11 | 6 | 5 | 4 | 2 |
| 4 | FZ 27.16 | 8,205 | 8,197 | 1 | 8,198 | -7 | 8 | 2 | 4 | 1 |
| 4 | FZ 27.17 | 10,752 | 10,744 | 1 | 10,745 | -7 | 8 | 2 | 4 | 1 |

The positive rows are source `Subtotal` rows admitted by the statistical
boundary. The negative rows are reader-`Data` rows excluded because they are
introductory metadata, chart-only content, preamble/header material, blank
rows, or terminal/after-terminal source content. The evidence report records
the exact reason counts for every row, so no delta is unexplained.

## FZ 27.13 and RAW preservation

FZ 27.13 is explicitly excluded from semantic observations in all three
versions. Its actual source structure is:

| SourceFileId | Retained rows | Populated cells | Nonblank source positions |
|---:|---:|---:|---|
| 2 | 39 | 5 | `B2`, `B4`, `B5`, `B6`, `B39` |
| 3 | 39 | 5 | `B2`, `B4`, `B5`, `B6`, `B39` |
| 4 | 40 | 5 | `B2`, `B4`, `B5`, `B6`, `B40` |

Those values are the return link, report title, chart title, and copyright
line; the remaining retained rows are blank chart/diagram structure. The
worksheet is therefore RAW-only, not a missing statistical table.

The historical full-source RAW evidence independently reports `raw.KbaRows =
62,181`, payload mismatch count `0`, lineage status `PASS`, and duplicate
coordinate count `0`. Therefore the metadata, blank rows, footnotes, chart
rows, and other excluded rows remain in `raw.KbaRows`; semantic exclusion is
not RAW deletion.

## Coordinate, mask, hash, and value checks

- All 61,193 selected rows have one original `(SourceFileId,
  SourceWorksheetId, SourceRowNumber)` coordinate: 61,193 unique, zero
  duplicates, zero missing coordinates, and zero unknown worksheet names.
- Every selected row contributes all 15 positional fields, including absent
  positions as `NULL` and explicit empty cells as empty strings. The source
  audit records the presence mask and row hash for each retained row; the
  independent scan found unchanged workbook SHA-256 values before and after
  each scan.
- Selected-row suppression markers are preserved as text: `11,155` direct
  occurrences. Unicode values remain text; the independent scan observed 207
  selected Unicode-value occurrences. No source value was changed by either
  read-only scan.
- Numeric checks are lexical/exact only. No rounded numeric comparison,
  floating-point conversion, replacement of source text, or suppression-to-zero
  conversion was used. The typed-model validator is designed to compare source
  text by binary `DATALENGTH`/`varbinary` equality and exact
  `DECIMAL(38,17)` sidecars after deployment.

## Remaining deployment prerequisites

The source and semantic audit gates are closed, but deployment remains a
separate approval. The KBA migration was not executed. Before production use,
the approved operator must:

1. separately approve and run the existing transactional KBA migration as
   `ws2025\saeed`;
2. run the read-only validator after the migration and retain its PASS report;
3. confirm the validator's exact source-coordinate, binary text, presence-mask,
   numeric-sidecar, row-count, and trusted-FK checks; and
4. review the generated evidence before enabling downstream model use.

The exact read-only validator command for the approved operator, to be run
after the migration, is:

```powershell
sqlcmd.exe -S "lpc:.\SQLEXPRESS" -d GermanyEVCharging -E -C -b -y 0 -Y 0 `
  -i "C:\PowerBI\GermanyEVCharging\sql\kba_validation\01_validate_kba_typed_model.sql" `
  -o "C:\PowerBI\GermanyEVCharging\reports\kba-typed-validation-approved.txt"
```

