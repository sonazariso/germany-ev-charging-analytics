"""One-pass, read-only analytical inventory for the approved KBA FZ27 workbooks.

This tool deliberately profiles the original OOXML through the existing XML-first
reader. It never writes SQL Server, changes a workbook, or normalizes a source
value. The report is evidence for the KBA typed-model migration and validation.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
from collections import Counter, defaultdict
from decimal import Decimal, InvalidOperation
from pathlib import Path
from typing import Any, Dict, List, Optional, Sequence, Tuple

# Executing ``python tools/<script>.py`` puts ``tools`` rather than the
# repository root on sys.path. Add the root explicitly so the existing reader
# is reused in both module and script execution modes.
PROJECT_ROOT = Path(__file__).resolve().parents[1]
if str(PROJECT_ROOT) not in sys.path:
    sys.path.insert(0, str(PROJECT_ROOT))

from raw_reader.core import (
    EXPECTED_KBA_WORKSHEETS,
    ManifestEntry,
    WorkbookReader,
    _kba_fz271_matches_header,
    _normalize_row,
    _sha256_file,
)


APPROVED = (
    (2, "fz27_202601.xlsx", "2026-01", "29ab2eaa178a1c6a3463d5cad707fee1e762241304ae6bb08c29702d6e6aea31"),
    (3, "fz27_202604.xlsx", "2026-04", "28fffaa7d2f21ede6d7f6988a717b749b759a308755c472df4d391c73a0653e7"),
    (4, "fz27_202607.xlsx", "2026-07", "d6a26702fa6f8358cc5f0e15e88c04ac6c36527be404058674138dd9571bc803"),
)

NUMERIC_RE = re.compile(r"^[+-]?(?:\d+)(?:[\.,]\d+)?$")
SUPPRESSION_MARKERS = {"-", "\u2013", "\u2014", "..."}

# These are structural start rows established by the source layout. The audit
# still discovers the end row from the first source footnote/copyright marker;
# this catches version-specific row-count drift without assuming fixed totals.
SEMANTIC_START_ROWS = {
    "FZ 27.1": 9,
    "FZ 27.2": 9,
    "FZ 27.3": 9,
    "FZ 27.4": 9,
    "FZ 27.5": 9,
    "FZ 27.6": 9,
    "FZ 27.7": 9,
    "FZ 27.8": 13,
    "FZ 27.9": 13,
    "FZ 27.10": 13,
    "FZ 27.11": 13,
    "FZ 27.12": 12,
    # FZ 27.13 is a chart sheet with no tabular statistical rows.
    "FZ 27.14": 10,
    "FZ 27.15": 13,
    "FZ 27.16": 12,
    "FZ 27.17": 12,
}


def _nonempty(values: Sequence[Optional[str]]) -> List[str]:
    return [value for value in values if value not in (None, "")]


def _is_terminal_source_text(values: Sequence[Optional[str]]) -> bool:
    text = " ".join(_nonempty(values)).strip()
    return text.startswith("Hinweis:") or text.startswith("\u00a9 Kraftfahrt-Bundesamt")


def _semantic_role(worksheet_name: str, values: Sequence[Optional[str]]) -> str:
    text = " ".join(_nonempty(values)).strip()
    first = next((value.strip() for value in values if value not in (None, "")), "")
    if "Deutschland insgesamt" in text:
        return "SourceTotal"
    if worksheet_name == "FZ 27.14" and first == "Alternativer Antrieb insgesamt":
        return "SourceTotal"
    if first.endswith("zusammen") or (
        first.endswith("insgesamt")
        and worksheet_name in {"FZ 27.8", "FZ 27.9", "FZ 27.10", "FZ 27.14"}
    ):
        return "SourceSubtotal"
    return "Observation"


def _entry(source_id: int, filename: str, snapshot: str, sha256: str) -> ManifestEntry:
    return ManifestEntry("KBA", filename, sha256, snapshot, 15, EXPECTED_KBA_WORKSHEETS)


def _utf16_bytes(value: str) -> int:
    return len(value.encode("utf-16-le"))


def _cell_value(cell: Any) -> Optional[str]:
    if not getattr(cell, "present", False):
        return None
    return cell.value


def _lexical_profile(values: Sequence[str]) -> Dict[str, Any]:
    nonempty = [v for v in values if v != ""]
    numeric = []
    failures = []
    decimal_places = 0
    integer_digits = 0
    for value in nonempty:
        candidate = value.replace(",", ".")
        if not NUMERIC_RE.fullmatch(value):
            failures.append(value)
            continue
        try:
            parsed = Decimal(candidate)
        except InvalidOperation:
            failures.append(value)
            continue
        numeric.append(value)
        digits = candidate.lstrip("+-").split(".", 1)
        integer_digits = max(integer_digits, len(digits[0].lstrip("0")) or 1)
        decimal_places = max(decimal_places, len(digits[1]) if len(digits) == 2 else 0)
    return {
        "nonempty_values": len(nonempty),
        "numeric_lexemes": len(numeric),
        "non_numeric_lexemes": len(failures),
        "max_integer_digits": integer_digits,
        "max_decimal_places": decimal_places,
        "numeric_conversion_failures": len(failures),
        "numeric_failure_examples": failures[:10],
        "suppression_marker_count": sum(1 for v in nonempty if v in SUPPRESSION_MARKERS),
        "suppression_marker_values": sorted({v for v in nonempty if v in SUPPRESSION_MARKERS}),
    }


def _row_values(cells: Sequence[Any], width: int) -> List[Optional[str]]:
    by_column = {cell.column_number: _cell_value(cell) for cell in cells}
    return [by_column.get(index) for index in range(1, width + 1)]


def _safe_key(values: Sequence[Optional[str]]) -> str:
    return "\x1f".join("<NULL>" if value is None else value for value in values)


def audit_workbook(path: Path, source_id: int, filename: str, snapshot: str, sha256: str) -> Dict[str, Any]:
    entry = _entry(source_id, filename, snapshot, sha256)
    observed_hash = _sha256_file(path)
    if observed_hash.lower() != sha256.lower():
        raise RuntimeError(f"source hash mismatch for {filename}: {observed_hash}")
    before_hash = observed_hash
    worksheets: List[Dict[str, Any]] = []
    total_rows = 0
    total_data_rows = 0
    total_semantic_rows = 0
    total_populated_cells = 0
    total_nulls = 0
    total_empty_strings = 0
    total_suppression_markers = 0
    total_data_suppression_markers = 0
    field_occurrences: Dict[int, List[str]] = defaultdict(list)
    field_nulls: Counter[int] = Counter()
    field_empty: Counter[int] = Counter()
    field_presence: Counter[int] = Counter()
    field_max_utf16: Counter[int] = Counter()
    field_domains: Dict[int, Counter[str]] = defaultdict(Counter)
    all_data_keys: Counter[Tuple[str, str]] = Counter()
    data_keys_by_worksheet: Dict[Tuple[str, str], Counter[str]] = defaultdict(Counter)
    source_dates: Counter[str] = Counter()

    with WorkbookReader(path, entry) as workbook:
        for sheet in workbook.sheets:
            width = entry.width_for(sheet.name)
            rows = 0
            data_rows = 0
            populated_cells = 0
            nulls = 0
            empty_strings = 0
            kind_counts: Counter[str] = Counter()
            column_names: List[Optional[str]] = [None] * width
            header_row_number: Optional[int] = None
            reference_dates: List[str] = []
            data_key_values: List[str] = []
            natural_key_candidates: Dict[str, Dict[str, Any]] = {}
            max_utf16 = [0] * width
            first_nonempty = [None] * width
            semantic_start_row = SEMANTIC_START_ROWS.get(sheet.name)
            semantic_rows = 0
            semantic_last_row: Optional[int] = None
            semantic_row_roles: Counter[str] = Counter()
            semantic_row_kind_counts: Counter[str] = Counter()
            semantic_field_values: Dict[int, List[str]] = defaultdict(list)
            semantic_field_nulls: Counter[int] = Counter()
            semantic_field_empty: Counter[int] = Counter()
            semantic_field_max_utf16: Counter[int] = Counter()
            semantic_field_domains: Dict[int, Counter[str]] = defaultdict(Counter)
            semantic_key_counts: Dict[str, Counter[str]] = {
                "col_a": Counter(),
                "col_a_col_b": Counter(),
                "col_a_to_col_c": Counter(),
            }
            header_hierarchy: List[Dict[str, Any]] = []
            terminal_row_number: Optional[int] = None
            for raw_row in workbook.iter_rows(sheet):
                # Normalize only for the reader's established row classification;
                # values below still come directly from the source cells.
                normalized, row_kind, _mask, _row_hash, _out_of_range = _normalize_row(
                    raw_row,
                    entry=entry,
                    sheet=sheet,
                    first_row=(rows == 0),
                    kba_header_row_number=header_row_number,
                    kba_fz271_structure=(sheet.name == "FZ 27.1"),
                )
                if sheet.name == "FZ 27.1" and _kba_fz271_matches_header(normalized):
                    header_row_number = raw_row.row_number
                    row_kind = "Header"
                values = _row_values(raw_row.cells, width)
                if semantic_start_row is not None and raw_row.row_number < semantic_start_row:
                    if _nonempty(values):
                        header_hierarchy.append(
                            {"source_row_number": raw_row.row_number, "values_by_position": values}
                        )
                elif semantic_start_row is not None and raw_row.row_number >= semantic_start_row:
                    if terminal_row_number is None and _is_terminal_source_text(values):
                        terminal_row_number = raw_row.row_number
                    if terminal_row_number is None and _nonempty(values):
                        semantic_rows += 1
                        total_semantic_rows += 1
                        semantic_last_row = raw_row.row_number
                        semantic_row_kind_counts[row_kind] += 1
                        role = _semantic_role(sheet.name, values)
                        semantic_row_roles[role] += 1
                        for column_index, value in enumerate(values, start=1):
                            if value is None:
                                semantic_field_nulls[column_index] += 1
                            elif value == "":
                                semantic_field_empty[column_index] += 1
                                semantic_field_values[column_index].append(value)
                                semantic_field_domains[column_index][value] += 1
                            else:
                                semantic_field_values[column_index].append(value)
                                semantic_field_domains[column_index][value] += 1
                                if value in SUPPRESSION_MARKERS:
                                    total_suppression_markers += 1
                                semantic_field_max_utf16[column_index] = max(
                                    semantic_field_max_utf16[column_index], _utf16_bytes(value)
                                )
                        for candidate_name, columns in {
                            "col_a": [1],
                            "col_a_col_b": [1, 2],
                            "col_a_to_col_c": [1, 2, 3],
                        }.items():
                            semantic_key_counts[candidate_name][
                                _safe_key([values[index - 1] for index in columns])
                            ] += 1
                rows += 1
                kind_counts[row_kind] += 1
                populated_cells += sum(value is not None for value in values)
                nulls += sum(value is None for value in values)
                empty_strings += sum(value == "" for value in values)
                total_rows += 1
                total_populated_cells += sum(value is not None for value in values)
                total_nulls += sum(value is None for value in values)
                total_empty_strings += sum(value == "" for value in values)
                if row_kind == "Data":
                    data_rows += 1
                    total_data_rows += 1
                    for column_index, value in enumerate(values, start=1):
                        if value is not None:
                            field_presence[column_index] += 1
                            field_occurrences[column_index].append(value)
                            field_domains[column_index][value] += 1
                            field_max_utf16[column_index] = max(field_max_utf16[column_index], _utf16_bytes(value))
                            if first_nonempty[column_index - 1] is None:
                                first_nonempty[column_index - 1] = value
                            if value in SUPPRESSION_MARKERS:
                                total_data_suppression_markers += 1
                        else:
                            field_nulls[column_index] += 1
                        if value == "":
                            field_empty[column_index] += 1
                    # Preserve full source-row candidate keys for duplicate review.
                    for candidate_name, columns in {
                        "col_a": [1],
                        "col_a_col_b": [1, 2],
                        "col_a_to_col_c": [1, 2, 3],
                    }.items():
                        candidate = _safe_key([values[index - 1] for index in columns])
                        data_keys_by_worksheet[(sheet.name, candidate_name)][candidate] += 1
                        all_data_keys[(sheet.name, candidate_name)] += 1
                for column_index, value in enumerate(values, start=1):
                    if value is not None and first_nonempty[column_index - 1] is None:
                        first_nonempty[column_index - 1] = value
                    if value is not None:
                        max_utf16[column_index - 1] = max(max_utf16[column_index - 1], _utf16_bytes(value))
                text = " ".join(value for value in values if value not in (None, ""))
                match = re.search(r"\bam\s+(\d{1,2})\.\s+([A-Za-zÃ„Ã–ÃœÃ¤Ã¶Ã¼ÃŸ]+)\s+(\d{4})\b", text)
                if match:
                    reference_dates.append(text)
            for index in range(1, width + 1):
                if field_occurrences[index]:
                    lexical = _lexical_profile(field_occurrences[index])
                else:
                    lexical = _lexical_profile([])
                natural_key_candidates[f"col_{chr(96 + index) if index <= 26 else index}"] = {
                    "non_null_data_rows": field_presence[index],
                    "null_data_rows": field_nulls[index],
                    "empty_string_data_rows": field_empty[index],
                    "distinct_non_null_values": len(field_domains[index]),
                    "duplicate_non_null_values": sum(count - 1 for count in field_domains[index].values() if count > 1),
                    "max_utf16_bytes_all_rows": max_utf16[index - 1],
                    "sample_values": list(field_domains[index].keys())[:10],
                    "lexical": lexical,
                }
            source_dates.update(reference_dates)
            semantic_field_inventory = []
            for index in range(1, width + 1):
                values = semantic_field_values[index]
                semantic_field_inventory.append(
                    {
                        "position": index,
                        "raw_column": f"col_{chr(96 + index) if index <= 26 else index}",
                        "non_null_occurrences": len([value for value in values if value is not None]),
                        "null_occurrences": semantic_field_nulls[index],
                        "empty_string_occurrences": semantic_field_empty[index],
                        "distinct_values": len(semantic_field_domains[index]),
                        "max_exact_utf16_bytes": semantic_field_max_utf16[index],
                        "sample_values": list(semantic_field_domains[index].keys())[:20],
                        "lexical": _lexical_profile(values),
                    }
                )
            worksheets.append(
                {
                    "source_file_id": source_id,
                    "worksheet_id_coordinate": f"{source_id}:{sheet.ordinal}",
                    "worksheet_name": sheet.name,
                    "worksheet_ordinal": sheet.ordinal,
                    "retained_rows": rows,
                    "data_rows": data_rows,
                    "populated_cells": populated_cells,
                    "non_data_rows": rows - data_rows,
                    "row_kind_counts": dict(sorted(kind_counts.items())),
                    "header_row_number": header_row_number,
                    "header_hierarchy": header_hierarchy,
                    "semantic_start_row": semantic_start_row,
                    "semantic_last_row": semantic_last_row,
                    "semantic_row_count": semantic_rows,
                    "semantic_row_kind_counts": dict(sorted(semantic_row_kind_counts.items())),
                    "semantic_row_roles": dict(sorted(semantic_row_roles.items())),
                    "terminal_row_number": terminal_row_number,
                    "semantic_field_inventory": semantic_field_inventory,
                    "reference_date_evidence_texts": reference_dates[:20],
                    "max_utf16_bytes_by_position": max_utf16,
                    "first_nonempty_by_position": first_nonempty,
                    "natural_key_candidates": natural_key_candidates,
                    "data_row_key_duplicate_counts": {
                        name: sum(count - 1 for count in counts.values() if count > 1)
                        for (worksheet_name, name), counts in data_keys_by_worksheet.items()
                        if worksheet_name == sheet.name
                    },
                    "semantic_row_key_duplicate_counts": {
                        name: sum(count - 1 for count in counts.values() if count > 1)
                        for name, counts in semantic_key_counts.items()
                    },
                    "semantic_key_candidate_distinct_counts": {
                        name: len(counts) for name, counts in semantic_key_counts.items()
                    },
                    "statistical_meaning": (
                        "introductory metadata/contents; not an analytical fact"
                        if sheet.name in {"Deckblatt", "Impressum", "Inhaltsverzeichnis"}
                        else "source statistical table; row-level grain requires worksheet-specific mapping"
                    ),
                }
            )
    after_hash = _sha256_file(path)
    if before_hash.lower() != after_hash.lower():
        raise RuntimeError(f"source changed during audit: {filename}")
    field_inventory = []
    for index in range(1, 16):
        values = field_occurrences[index]
        lexical = _lexical_profile(values)
        field_inventory.append(
            {
                "position": index,
                "raw_column": f"col_{chr(96 + index)}",
                "observed_non_null_data_occurrences": field_presence[index],
                "null_data_occurrences": field_nulls[index],
                "empty_string_data_occurrences": field_empty[index],
                "distinct_data_values": len(field_domains[index]),
                "max_exact_utf16_bytes": field_max_utf16[index],
                "sample_values": list(field_domains[index].keys())[:20],
                "lexical": lexical,
            }
        )
    return {
        "source_file_id": source_id,
        "filename": filename,
        "source_version": snapshot,
        "path": str(path),
        "sha256": after_hash,
        "worksheets": worksheets,
        "worksheet_count": len(worksheets),
        "retained_rows": total_rows,
        "data_rows": total_data_rows,
        "semantic_rows": total_semantic_rows,
        "non_data_rows": total_rows - total_data_rows,
        "populated_cells": total_populated_cells,
        "null_cell_occurrences": total_nulls,
        "empty_string_occurrences": total_empty_strings,
        "suppression_marker_occurrences": total_suppression_markers,
        "raw_data_suppression_marker_occurrences": total_data_suppression_markers,
        "field_inventory_by_position": field_inventory,
        "reference_date_evidence_text_count": sum(source_dates.values()),
        "reference_date_evidence_values": sorted(source_dates),
        "candidate_natural_key_note": "No positional natural key is promoted by this audit; candidate duplicates are evidence only.",
    }


def main(argv: Optional[Sequence[str]] = None) -> int:
    parser = argparse.ArgumentParser(description="Audit all approved KBA FZ27 source worksheets read-only.")
    parser.add_argument("--source-dir", type=Path, default=Path(r"C:\PowerBI\EVChargingRaw\kba"))
    parser.add_argument("--report", type=Path, default=Path("reports/kba-analytical-source-inventory.json"))
    args = parser.parse_args(argv)
    try:
        workbooks = [
            audit_workbook(args.source_dir / filename, source_id, filename, snapshot, sha256)
            for source_id, filename, snapshot, sha256 in APPROVED
        ]
        report = {
            "status": "PASS",
            "writes_performed": False,
            "source_directory": str(args.source_dir),
            "approved_source_ids": [source_id for source_id, *_ in APPROVED],
            "approved_worksheet_names": list(EXPECTED_KBA_WORKSHEETS),
            "workbooks": workbooks,
            "summary": {
                "workbooks": len(workbooks),
                "worksheets": sum(item["worksheet_count"] for item in workbooks),
                "retained_rows": sum(item["retained_rows"] for item in workbooks),
                "data_rows": sum(item["data_rows"] for item in workbooks),
                "semantic_rows": sum(item["semantic_rows"] for item in workbooks),
                "populated_cells": sum(item["populated_cells"] for item in workbooks),
                "null_cell_occurrences": sum(item["null_cell_occurrences"] for item in workbooks),
                "empty_string_occurrences": sum(item["empty_string_occurrences"] for item in workbooks),
                "suppression_marker_occurrences": sum(item["suppression_marker_occurrences"] for item in workbooks),
                "raw_data_suppression_marker_occurrences": sum(
                    item["raw_data_suppression_marker_occurrences"] for item in workbooks
                ),
                "positional_fields": 15,
                "field_occurrences": 15 * sum(item["semantic_rows"] for item in workbooks),
            },
        }
        args.report.parent.mkdir(parents=True, exist_ok=True)
        args.report.write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
        print(json.dumps({"status": report["status"], "report": str(args.report), "summary": report["summary"]}, ensure_ascii=False, indent=2))
        return 0
    except Exception as exc:
        print(json.dumps({"status": "FAIL", "error": f"{type(exc).__name__}: {exc}"}, ensure_ascii=False), file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
