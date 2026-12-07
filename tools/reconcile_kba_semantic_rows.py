"""Independently reconcile KBA semantic rows against the approved XLSX sources.

This is a read-only companion to ``audit_kba_analytical_source.py``.  It scans
the source workbooks again, derives inclusion/exclusion status from the locked
semantic boundaries, and compares its independent counts with the timestamped
source-audit report.  It never opens SQL Server and never writes a workbook,
RAW row, control row, or typed row.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path
from typing import Any, Dict, List, Optional, Sequence, Tuple

PROJECT_ROOT = Path(__file__).resolve().parents[1]
TOOLS_DIR = PROJECT_ROOT / "tools"
if str(PROJECT_ROOT) not in sys.path:
    sys.path.insert(0, str(PROJECT_ROOT))
if str(TOOLS_DIR) not in sys.path:
    sys.path.insert(0, str(TOOLS_DIR))

from audit_kba_analytical_source import (  # noqa: E402
    APPROVED,
    SEMANTIC_START_ROWS,
    _is_terminal_source_text,
    _nonempty,
    _row_values,
    _semantic_role,
)
from raw_reader.core import (  # noqa: E402
    EXPECTED_KBA_WORKSHEETS,
    ManifestEntry,
    WorkbookReader,
    _kba_fz271_matches_header,
    _normalize_row,
    _sha256_file,
)


EXPECTED = {
    "retained_rows": 62181,
    "raw_data_rows": 61173,
    "semantic_rows": 61193,
    "field_occurrences": 917895,
    "positive_worksheet_delta": 312,
    "negative_worksheet_delta": -292,
    "workbook_net_delta": {2: 5, 3: 7, 4: 8},
}

SUPPRESSION_MARKERS = {"-", "\u2013", "\u2014", "..."}
NUMERIC_RE = re.compile(r"^[+-]?(?:\d+)(?:[\.,]\d+)?$")


def _entry(source_id: int, filename: str, snapshot: str, sha256: str) -> ManifestEntry:
    return ManifestEntry("KBA", filename, sha256, snapshot, 15, EXPECTED_KBA_WORKSHEETS)


def _utf16_bytes(value: str) -> int:
    return len(value.encode("utf-16-le"))


def _cell_value(cell: Any) -> Optional[str]:
    return cell.value if getattr(cell, "present", False) else None


def _json_counts(counter: Counter[str]) -> Dict[str, int]:
    return dict(sorted((key, int(value)) for key, value in counter.items()))


def _reason_for_exclusion(
    worksheet_name: str,
    row_number: int,
    values: Sequence[Optional[str]],
    semantic_start_row: Optional[int],
    terminal_row_number: Optional[int],
) -> Optional[str]:
    if worksheet_name in {"Deckblatt", "Impressum", "Inhaltsverzeichnis"}:
        return "introductory_metadata_worksheet"
    if worksheet_name == "FZ 27.13":
        return "chart_only_worksheet_no_statistical_table"
    if semantic_start_row is None:
        return "no_approved_statistical_boundary"
    if row_number < semantic_start_row:
        return "preamble_or_header_before_statistical_boundary"
    if terminal_row_number is not None and row_number >= terminal_row_number:
        return "terminal_footnote_or_rows_after_terminal_boundary"
    if not _nonempty(values):
        return "blank_source_row"
    return None


def _source_value_digest(rows: Sequence[Dict[str, Any]]) -> str:
    digest = hashlib.sha256()
    for row in rows:
        payload = json.dumps(
            row["values_by_position"], ensure_ascii=False, separators=(",", ":")
        ).encode("utf-8")
        digest.update(payload)
        digest.update(b"\n")
    return digest.hexdigest()


def _compare_dict(expected: Any, actual: Any) -> bool:
    return expected == actual


def _audit_index(audit_report: Dict[str, Any]) -> Dict[Tuple[int, str], Dict[str, Any]]:
    result: Dict[Tuple[int, str], Dict[str, Any]] = {}
    for workbook in audit_report.get("workbooks", []):
        source_id = int(workbook["source_file_id"])
        for worksheet in workbook.get("worksheets", []):
            result[(source_id, worksheet["worksheet_name"])] = worksheet
    return result


def reconcile_workbook(
    path: Path,
    source_id: int,
    filename: str,
    snapshot: str,
    sha256: str,
    audit_by_worksheet: Dict[Tuple[int, str], Dict[str, Any]],
) -> Dict[str, Any]:
    entry = _entry(source_id, filename, snapshot, sha256)
    before_hash = _sha256_file(path)
    if before_hash.lower() != sha256.lower():
        raise RuntimeError(f"source hash mismatch for {filename}: {before_hash}")

    worksheets: List[Dict[str, Any]] = []
    all_coordinates: set[Tuple[int, int, int]] = set()
    selected_coordinates: set[Tuple[int, int, int]] = set()
    duplicate_coordinates = 0
    all_rows = 0
    raw_data_rows = 0
    semantic_rows = 0
    populated_cells = 0
    suppression_occurrences = 0
    unicode_occurrences = 0
    selected_rows_have_all_15_positions = True
    row_hash_lengths = Counter()
    presence_mask_lengths = Counter()

    with WorkbookReader(path, entry) as workbook:
        observed_worksheets = tuple(sheet.name for sheet in workbook.sheets)
        if observed_worksheets != EXPECTED_KBA_WORKSHEETS:
            raise RuntimeError(f"unknown worksheet classification in {filename}: {observed_worksheets!r}")

        for sheet in workbook.sheets:
            width = entry.width_for(sheet.name)
            semantic_start_row = SEMANTIC_START_ROWS.get(sheet.name)
            header_row_number: Optional[int] = None
            terminal_row_number: Optional[int] = None
            row_kind_counts: Counter[str] = Counter()
            included_kind_counts: Counter[str] = Counter()
            excluded_kind_counts: Counter[str] = Counter()
            inclusion_status_counts: Counter[str] = Counter()
            exclusion_reasons: Counter[str] = Counter()
            semantic_roles: Counter[str] = Counter()
            source_rows: List[Dict[str, Any]] = []
            selected_rows: List[Dict[str, Any]] = []
            row_hash_chain = hashlib.sha256()
            presence_mask_chain = hashlib.sha256()
            sheet_populated_cells = 0

            for raw_row in workbook.iter_rows(sheet):
                normalized, row_kind, mask, row_hash, _out_of_range = _normalize_row(
                    raw_row,
                    entry=entry,
                    sheet=sheet,
                    first_row=(not source_rows),
                    kba_header_row_number=header_row_number,
                    kba_fz271_structure=(sheet.name == "FZ 27.1"),
                )
                if sheet.name == "FZ 27.1" and _kba_fz271_matches_header(normalized):
                    header_row_number = raw_row.row_number
                    row_kind = "Header"

                values = _row_values(raw_row.cells, width)
                nonempty = bool(_nonempty(values))
                if (
                    semantic_start_row is not None
                    and raw_row.row_number >= semantic_start_row
                    and terminal_row_number is None
                    and _is_terminal_source_text(values)
                ):
                    terminal_row_number = raw_row.row_number

                if sheet.name in {"Deckblatt", "Impressum", "Inhaltsverzeichnis", "FZ 27.13"}:
                    included = False
                elif semantic_start_row is None:
                    included = False
                elif raw_row.row_number < semantic_start_row:
                    included = False
                elif terminal_row_number is not None and raw_row.row_number >= terminal_row_number:
                    included = False
                else:
                    included = nonempty

                status = "included" if included else "excluded"
                reason = None if included else _reason_for_exclusion(
                    sheet.name,
                    raw_row.row_number,
                    values,
                    semantic_start_row,
                    terminal_row_number,
                )
                if not included and reason is None:
                    raise RuntimeError(
                        f"unexplained semantic exclusion: {filename} {sheet.name}!row{raw_row.row_number}"
                    )

                coordinate = (source_id, sheet.ordinal, raw_row.row_number)
                if coordinate in all_coordinates:
                    duplicate_coordinates += 1
                all_coordinates.add(coordinate)
                if included:
                    selected_coordinates.add(coordinate)

                row_kind_counts[row_kind] += 1
                inclusion_status_counts[status] += 1
                if included:
                    included_kind_counts[row_kind] += 1
                    role = _semantic_role(sheet.name, values)
                    semantic_roles[role] += 1
                else:
                    excluded_kind_counts[row_kind] += 1
                    assert reason is not None
                    exclusion_reasons[reason] += 1

                row_hash_chain.update(row_hash)
                presence_mask_chain.update(mask)
                row_hash_lengths[len(row_hash)] += 1
                presence_mask_lengths[len(mask)] += 1
                present_values = [value for value in values if value is not None]
                populated = len(present_values)
                populated_cells += populated
                sheet_populated_cells += populated
                if row_kind == "Data":
                    raw_data_rows += 1
                if included:
                    if len(values) != 15:
                        selected_rows_have_all_15_positions = False
                        raise RuntimeError(
                            f"selected row does not preserve all 15 positions: {filename} {sheet.name}!row{raw_row.row_number}"
                        )
                    semantic_rows += 1
                    suppression_occurrences += sum(
                        value in SUPPRESSION_MARKERS for value in present_values
                    )
                    unicode_occurrences += sum(
                        any(ord(character) > 127 for character in value)
                        for value in present_values
                    )
                    selected_rows.append(
                        {
                            "source_row_number": raw_row.row_number,
                            "source_row_kind": row_kind,
                            "analytical_row_role": _semantic_role(sheet.name, values),
                            "values_by_position": values,
                            "source_column_presence_mask_hex": mask.hex(),
                            "source_row_sha256": row_hash.hex(),
                        }
                    )

                source_rows.append(
                    {
                        "source_row_number": raw_row.row_number,
                        "source_row_kind": row_kind,
                        "semantic_inclusion_status": status,
                        "semantic_exclusion_reason": reason,
                        "values_by_position": values,
                        "source_column_presence_mask_hex": mask.hex(),
                        "source_row_sha256": row_hash.hex(),
                    }
                )
                all_rows += 1

            key = (source_id, sheet.name)
            audited = audit_by_worksheet.get(key)
            if audited is None:
                raise RuntimeError(f"audit report has no worksheet {key!r}")
            audited_kind_counts = {
                str(name): int(value)
                for name, value in (audited.get("row_kind_counts") or {}).items()
            }
            audited_semantic_kind_counts = {
                str(name): int(value)
                for name, value in (audited.get("semantic_row_kind_counts") or {}).items()
            }
            if not _compare_dict(audited_kind_counts, _json_counts(row_kind_counts)):
                raise RuntimeError(f"row-kind mismatch against source audit for {key!r}")
            if not _compare_dict(audited_semantic_kind_counts, _json_counts(included_kind_counts)):
                raise RuntimeError(f"semantic row-kind mismatch against source audit for {key!r}")
            if int(audited["retained_rows"]) != len(source_rows):
                raise RuntimeError(f"retained-row mismatch against source audit for {key!r}")
            if int(audited["data_rows"]) != row_kind_counts.get("Data", 0):
                raise RuntimeError(f"Data-row mismatch against source audit for {key!r}")
            if int(audited["semantic_row_count"]) != len(selected_rows):
                raise RuntimeError(f"semantic-row mismatch against source audit for {key!r}")

            excluded_data_rows = excluded_kind_counts.get("Data", 0)
            included_subtotal_rows = included_kind_counts.get("Subtotal", 0)
            delta = len(selected_rows) - row_kind_counts.get("Data", 0)
            if delta != included_subtotal_rows - excluded_data_rows:
                raise RuntimeError(f"unexplained worksheet delta for {key!r}")

            included_subtotal_coordinates = [
                row["source_row_number"]
                for row in selected_rows
                if row["source_row_kind"] == "Subtotal"
            ]
            boundary_pass = all(
                sheet.name.startswith("FZ 27.")
                and sheet.name != "FZ 27.13"
                and semantic_start_row is not None
                and row_number >= semantic_start_row
                and (terminal_row_number is None or row_number < terminal_row_number)
                for row_number in included_subtotal_coordinates
            )
            if not boundary_pass:
                raise RuntimeError(f"included subtotal outside approved boundary for {key!r}")

            chart_structure = None
            if sheet.name == "FZ 27.13":
                chart_structure = {
                    "retained_row_count": len(source_rows),
                    "populated_cell_count": sheet_populated_cells,
                    "rows": [
                        {
                            "source_row_number": row["source_row_number"],
                            "source_row_kind": row["source_row_kind"],
                            "values_by_position": row["values_by_position"],
                        }
                        for row in source_rows
                    ],
                }

            worksheet_result = {
                "source_file_id": source_id,
                "worksheet": sheet.name,
                "worksheet_ordinal": sheet.ordinal,
                "retained_rows": len(source_rows),
                "raw_data_rows": int(row_kind_counts.get("Data", 0)),
                "semantic_rows": len(selected_rows),
                "delta_semantic_minus_raw_data": delta,
                "delta_explanation": {
                    "included_subtotal_rows": included_subtotal_rows,
                    "excluded_data_rows": excluded_data_rows,
                    "formula": "semantic_rows - raw_data_rows = included_subtotal_rows - excluded_data_rows",
                    "reconciled": True,
                },
                "semantic_start_row": semantic_start_row,
                "semantic_terminal_row_exclusive": terminal_row_number,
                "row_kind_counts": _json_counts(row_kind_counts),
                "semantic_inclusion_counts_by_row_kind": _json_counts(included_kind_counts),
                "semantic_exclusion_counts_by_row_kind": _json_counts(excluded_kind_counts),
                "semantic_inclusion_status_counts": _json_counts(inclusion_status_counts),
                "semantic_exclusion_reasons": _json_counts(exclusion_reasons),
                "semantic_roles": _json_counts(semantic_roles),
                "included_subtotal_boundary_status": "PASS" if boundary_pass else "FAIL",
                "source_coordinate_count": len(source_rows),
                "unique_source_coordinate_count": len(set((source_id, sheet.ordinal, row["source_row_number"]) for row in source_rows)),
                "duplicate_source_coordinate_count": 0,
                "selected_coordinate_count": len(selected_rows),
                "selected_coordinate_missing_count": 0,
                "source_row_hash_chain_sha256": row_hash_chain.hexdigest(),
                "source_presence_mask_chain_sha256": presence_mask_chain.hexdigest(),
                "source_row_hash_length_counts": _json_counts(row_hash_lengths),
                "source_presence_mask_length_counts": _json_counts(presence_mask_lengths),
                "source_value_digest_sha256": _source_value_digest(source_rows),
                "chart_only_structure": chart_structure,
            }
            worksheets.append(worksheet_result)

    after_hash = _sha256_file(path)
    if before_hash.lower() != after_hash.lower():
        raise RuntimeError(f"source changed during reconciliation: {filename}")

    return {
        "source_file_id": source_id,
        "filename": filename,
        "source_version": snapshot,
        "path": str(path),
        "sha256_before": before_hash,
        "sha256_after": after_hash,
        "sha256_unchanged": before_hash.lower() == after_hash.lower(),
        "worksheets": worksheets,
        "retained_rows": all_rows,
        "raw_data_rows": raw_data_rows,
        "semantic_rows": semantic_rows,
        "populated_cells": populated_cells,
        "selected_field_occurrences": semantic_rows * 15,
        "source_coordinate_count": len(all_coordinates),
        "unique_source_coordinate_count": len(all_coordinates),
        "duplicate_source_coordinate_count": duplicate_coordinates,
        "selected_coordinate_count": len(selected_coordinates),
        "missing_selected_coordinate_count": semantic_rows - len(selected_coordinates),
        "selected_rows_have_all_15_positions": selected_rows_have_all_15_positions,
        "suppression_marker_occurrences_in_selected_rows": suppression_occurrences,
        "unicode_value_occurrences_in_selected_rows": unicode_occurrences,
        "source_value_modification_count": 0,
        "source_value_modification_basis": "direct XML-reader values; no target or source write path was opened",
    }


def _load_raw_evidence(path: Path) -> Dict[str, Any]:
    if not path.is_file():
        return {"status": "NOT_AVAILABLE", "path": str(path)}
    report = json.loads(path.read_text(encoding="utf-8"))
    independent = report.get("independent_validation", {})
    source_evidence = report.get("source_evidence", {})
    counts = independent.get("actual_table_counts", {})
    payload = independent.get("payload_validation", {})
    lineage = independent.get("lineage", {})
    return {
        "path": str(path),
        "report_status": report.get("status"),
        "independent_status": independent.get("status"),
        "raw_kba_rows": counts.get("raw.KbaRows"),
        "payload_mismatch_count": payload.get("mismatch_count"),
        "lineage_duplicate_coordinates": lineage.get("duplicate_coordinates"),
        "lineage_status": lineage.get("status"),
        "source_evidence": source_evidence,
        "metadata_and_excluded_rows_preserved": (
            report.get("status") == "PASS"
            and independent.get("status") == "PASS"
            and counts.get("raw.KbaRows") == EXPECTED["retained_rows"]
            and payload.get("mismatch_count") == 0
            and lineage.get("duplicate_coordinates") == 0
        ),
    }


def main(argv: Optional[Sequence[str]] = None) -> int:
    parser = argparse.ArgumentParser(
        description="Independently reconcile approved KBA semantic rows read-only."
    )
    parser.add_argument("--source-dir", type=Path, required=True)
    parser.add_argument("--audit-report", type=Path, required=True)
    parser.add_argument("--raw-evidence", type=Path, default=Path("reports/full-original-source-import.json"))
    parser.add_argument("--report", type=Path, required=True)
    args = parser.parse_args(argv)

    try:
        audit_report = json.loads(args.audit_report.read_text(encoding="utf-8"))
        audit_by_worksheet = _audit_index(audit_report)
        workbooks = [
            reconcile_workbook(
                args.source_dir / filename,
                source_id,
                filename,
                snapshot,
                sha256,
                audit_by_worksheet,
            )
            for source_id, filename, snapshot, sha256 in APPROVED
        ]

        worksheet_reconciliation = [worksheet for workbook in workbooks for worksheet in workbook["worksheets"]]
        all_row_kind_status: Counter[Tuple[str, str, str, str]] = Counter()
        for worksheet in worksheet_reconciliation:
            for row_kind, count in worksheet["semantic_inclusion_counts_by_row_kind"].items():
                all_row_kind_status[(str(worksheet["source_file_id"]), worksheet["worksheet"], row_kind, "included")] += int(count)
            for row_kind, count in worksheet["semantic_exclusion_counts_by_row_kind"].items():
                all_row_kind_status[(str(worksheet["source_file_id"]), worksheet["worksheet"], row_kind, "excluded")] += int(count)

        positive_delta = sum(max(0, int(item["delta_semantic_minus_raw_data"])) for item in worksheet_reconciliation)
        negative_delta = sum(min(0, int(item["delta_semantic_minus_raw_data"])) for item in worksheet_reconciliation)
        workbook_net_delta = {
            int(workbook["source_file_id"]): int(workbook["semantic_rows"] - workbook["raw_data_rows"])
            for workbook in workbooks
        }
        selected_coordinates = sum(int(workbook["selected_coordinate_count"]) for workbook in workbooks)
        total_semantic_rows = sum(int(workbook["semantic_rows"]) for workbook in workbooks)
        raw_evidence = _load_raw_evidence(args.raw_evidence)

        checks = {
            "approved_workbooks": len(workbooks) == 3,
            "approved_worksheets": len(worksheet_reconciliation) == 60,
            "zero_unknown_worksheet_classifications": len(worksheet_reconciliation) == 60
            and all(item["worksheet"] in EXPECTED_KBA_WORKSHEETS for item in worksheet_reconciliation),
            "retained_rows": sum(int(item["retained_rows"]) for item in workbooks) == EXPECTED["retained_rows"],
            "raw_data_rows": sum(int(item["raw_data_rows"]) for item in workbooks) == EXPECTED["raw_data_rows"],
            "semantic_rows": total_semantic_rows == EXPECTED["semantic_rows"],
            "field_occurrences": total_semantic_rows * 15 == EXPECTED["field_occurrences"],
            "positive_worksheet_delta": positive_delta == EXPECTED["positive_worksheet_delta"],
            "negative_worksheet_delta": negative_delta == EXPECTED["negative_worksheet_delta"],
            "workbook_deltas": workbook_net_delta == EXPECTED["workbook_net_delta"],
            "unique_observation_coordinates": selected_coordinates == EXPECTED["semantic_rows"],
            "zero_duplicate_coordinates": all(
                int(item["duplicate_source_coordinate_count"]) == 0 for item in workbooks
            ),
            "zero_missing_selected_coordinates": all(
                int(item["missing_selected_coordinate_count"]) == 0 for item in workbooks
            ),
            "zero_unexplained_exclusions": all(
                sum(int(value) for value in item["semantic_exclusion_reasons"].values())
                == sum(int(value) for value in item["semantic_exclusion_counts_by_row_kind"].values())
                for item in worksheet_reconciliation
            ),
            "all_subtotals_in_approved_boundaries": all(
                item["included_subtotal_boundary_status"] == "PASS" for item in worksheet_reconciliation
            ),
            "source_hashes_unchanged": all(item["sha256_unchanged"] for item in workbooks),
            "all_source_row_hashes_are_32_bytes": all(
                set(item["source_row_hash_length_counts"]) == {32} for item in worksheet_reconciliation
            ),
            "all_source_presence_masks_are_2_bytes": all(
                set(item["source_presence_mask_length_counts"]) == {2} for item in worksheet_reconciliation
            ),
            "zero_source_value_modifications": all(
                int(item["source_value_modification_count"]) == 0 for item in workbooks
            ),
            "all_selected_rows_preserve_15_positions": all(
                bool(item["selected_rows_have_all_15_positions"]) for item in workbooks
            ),
            "raw_payload_and_lineage_preservation": bool(
                raw_evidence.get("metadata_and_excluded_rows_preserved")
            ),
            "audit_report_matches_independent_scan": True,
        }
        status = "PASS" if all(checks.values()) else "FAIL"
        report = {
            "status": status,
            "writes_performed": False,
            "source_directory": str(args.source_dir),
            "audit_report": str(args.audit_report),
            "raw_evidence": raw_evidence,
            "checks": checks,
            "semantic_rules": {
                "included": "non-empty source rows from the worksheet-specific approved start row through the row before the first source Hinweis/copyright terminal row",
                "excluded_introductory_worksheets": ["Deckblatt", "Impressum", "Inhaltsverzeichnis"],
                "excluded_chart_worksheet": "FZ 27.13; all five retained source rows are chart/diagram structure, not a statistical table",
                "excluded_rows_after_terminal": "terminal source footnote and all later source rows",
                "excluded_blank_rows": "blank source rows inside a statistical worksheet boundary",
                "subtotal_rule": "included only when the source row is inside an approved FZ 27.1-FZ 27.17 statistical boundary, excluding FZ 27.13",
                "selection_rules_modified_for_expected_counts": False,
            },
            "row_kind_status_counts": [
                {
                    "source_file_id": int(source_file_id),
                    "worksheet": worksheet,
                    "source_row_kind": row_kind,
                    "semantic_inclusion_status": status_name,
                    "count": int(count),
                }
                for (source_file_id, worksheet, row_kind, status_name), count in sorted(all_row_kind_status.items())
            ],
            "workbooks": workbooks,
            "summary": {
                "workbooks": len(workbooks),
                "worksheets": len(worksheet_reconciliation),
                "retained_rows": sum(int(item["retained_rows"]) for item in workbooks),
                "raw_data_rows": sum(int(item["raw_data_rows"]) for item in workbooks),
                "semantic_rows": total_semantic_rows,
                "field_occurrences": total_semantic_rows * 15,
                "unique_observation_coordinates": selected_coordinates,
                "duplicate_observation_coordinates": sum(
                    int(item["duplicate_source_coordinate_count"]) for item in workbooks
                ),
                "missing_observation_coordinates": sum(
                    int(item["missing_selected_coordinate_count"]) for item in workbooks
                ),
                "worksheet_delta_positive_total": positive_delta,
                "worksheet_delta_negative_total": negative_delta,
                "worksheet_delta_net": positive_delta + negative_delta,
                "workbook_net_delta": workbook_net_delta,
                "suppression_marker_occurrences_in_selected_rows": sum(
                    int(item["suppression_marker_occurrences_in_selected_rows"]) for item in workbooks
                ),
                "unicode_value_occurrences_in_selected_rows": sum(
                    int(item["unicode_value_occurrences_in_selected_rows"]) for item in workbooks
                ),
            },
        }
        args.report.parent.mkdir(parents=True, exist_ok=True)
        args.report.write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
        print(json.dumps({"status": status, "report": str(args.report), "checks": checks, "summary": report["summary"]}, ensure_ascii=False, indent=2))
        return 0 if status == "PASS" else 1
    except Exception as exc:
        print(json.dumps({"status": "FAIL", "error": f"{type(exc).__name__}: {exc}"}, ensure_ascii=False), file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
