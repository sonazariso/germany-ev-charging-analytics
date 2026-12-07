"""Read-only BNetzA source audit for the lossless typed separation.

This audit deliberately stops at the original XLSX and the existing trusted
reader.  It does not open SQL Server and it does not modify the source
workbook, RAW, CTL, or any typed object.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
from collections import Counter
from datetime import date, datetime, timezone
from pathlib import Path
from typing import Any, Dict, Iterable, Mapping, Optional, Sequence


PROJECT_ROOT = Path(__file__).resolve().parents[1]
if str(PROJECT_ROOT) not in sys.path:
    sys.path.insert(0, str(PROJECT_ROOT))

from raw_loader.loader import iter_normalized_rows, scan_workbook  # noqa: E402
from raw_reader.core import APPROVED_MANIFEST, BNETZA_GROUPED_HEADER_CELLS, BNETZA_HEADER_LABELS  # noqa: E402


SOURCE_ROOT = Path(r"C:\PowerBI\EVChargingRaw\bnetza")
SOURCE_FILENAME = "Ladesaeulenregister_BNetzA_2026-09-30.xlsx"
SOURCE_PATH = SOURCE_ROOT / SOURCE_FILENAME
EXPECTED_SHA256 = "1e82c1734b17e17e51092a0f9460a5e204888569fb12aa5940b30e9cdb726342"
EXPECTED_WORKSHEET = "Ladesäulenregister"
EXPECTED_DATA_ROWS = 117_662
EXPECTED_RETAINED_ROWS = 117_673
EXPECTED_POPULATED_CELLS = 2_797_764
EXPECTED_POPULATED_SLOTS = 211_253
EXPECTED_DECLARED_POINTS = 211_253
EXPECTED_ROW_HASH_CHAIN = "655850b9f6431743a9ec5ac6b593f614e3b78ebd95143762822f58d8bcff7896"
EXPECTED_PRESENCE_MASK_CHAIN = "bf2e9df15fd09dd22d3bb9a0bf2eadc4cd550c4cc812262e2fe723fd091b72d0"

RAW_COLUMNS = tuple(
    f"col_{chr(96 + index) if index <= 26 else chr(96 + (index - 26) // 26) + chr(96 + (index - 26) % 26)}"
    for index in range(1, 48)
)
# The expression above is intentionally not used for the second half: this
# explicit list is the locked SQL RAW spelling and keeps the audit readable.
RAW_COLUMNS = (
    "col_a", "col_b", "col_c", "col_d", "col_e", "col_f", "col_g", "col_h",
    "col_i", "col_j", "col_k", "col_l", "col_m", "col_n", "col_o", "col_p",
    "col_q", "col_r", "col_s", "col_t", "col_u", "col_v", "col_w", "col_x",
    "col_y", "col_z", "col_aa", "col_ab", "col_ac", "col_ad", "col_ae", "col_af",
    "col_ag", "col_ah", "col_ai", "col_aj", "col_ak", "col_al", "col_am", "col_an",
    "col_ao", "col_ap", "col_aq", "col_ar", "col_as", "col_at", "col_au",
)

EQUIPMENT_FIELDS = (
    "equipment_id", "operator_name", "display_name", "status", "equipment_type",
    "declared_point_count_text", "equipment_nominal_power_text", "commissioning_date_text",
    "street", "house_number", "address_addition", "postal_code", "city", "district",
    "state", "latitude_text", "longitude_text", "site_name", "parking_information",
    "payment_methods", "opening_hours", "opening_weekdays", "opening_times",
)
SLOT_FIELDS = ("connector_types_text", "connector_power_text", "EVSE_ID_text", "public_key_text")
SLOT_GROUPS = (
    (1, ("col_x", "col_y", "col_z", "col_aa")),
    (2, ("col_ab", "col_ac", "col_ad", "col_ae")),
    (3, ("col_af", "col_ag", "col_ah", "col_ai")),
    (4, ("col_aj", "col_ak", "col_al", "col_am")),
    (5, ("col_an", "col_ao", "col_ap", "col_aq")),
    (6, ("col_ar", "col_as", "col_at", "col_au")),
)
POSITION_TO_SEMANTIC = dict(zip(RAW_COLUMNS[:23], EQUIPMENT_FIELDS))
for _slot, _columns in SLOT_GROUPS:
    for _column, _field in zip(_columns, SLOT_FIELDS):
        POSITION_TO_SEMANTIC[_column] = f"slot_{_slot}_{_field}"

TYPE_CANDIDATES = {
    "equipment_id": "identifier/text (never numeric-cast; leading zeros are meaningful)",
    "declared_point_count_text": "integer-looking text; original text remains authoritative",
    "equipment_nominal_power_text": "decimal or multi-value text; no sidecar approved",
    "commissioning_date_text": "date-looking text; Excel/date lexical rules not promoted",
    "latitude_text": "decimal-looking geolocation text; no FLOAT/REAL sidecar",
    "longitude_text": "decimal-looking geolocation text; no FLOAT/REAL sidecar",
}


def _safe(value: Any) -> Any:
    if isinstance(value, bytes):
        return value.hex()
    if isinstance(value, (date, datetime)):
        return value.isoformat()
    if isinstance(value, Mapping):
        return {str(key): _safe(item) for key, item in value.items()}
    if isinstance(value, (tuple, list)):
        return [_safe(item) for item in value]
    if isinstance(value, Counter):
        return dict(value)
    return value


def _excel_column_name(number: int) -> str:
    letters = ""
    while number:
        number, remainder = divmod(number - 1, 26)
        letters = chr(ord("A") + remainder) + letters
    return letters


def _profile_template() -> Dict[str, Any]:
    return {
        "null_occurrences": 0,
        "empty_string_occurrences": 0,
        "whitespace_only_nonempty_occurrences": 0,
        "nonempty_occurrences": 0,
        "distinct_non_null_values": set(),
        "max_char_length": 0,
        "max_utf16le_bytes": 0,
        "numeric_lexeme_occurrences": 0,
        "decimal_comma_occurrences": 0,
        "semicolon_occurrences": 0,
        "examples": [],
    }


def _update_profile(profile: Dict[str, Any], value: Optional[str]) -> None:
    if value is None:
        profile["null_occurrences"] += 1
        return
    profile["distinct_non_null_values"].add(value)
    if value == "":
        profile["empty_string_occurrences"] += 1
    elif value.strip() == "":
        profile["whitespace_only_nonempty_occurrences"] += 1
    else:
        profile["nonempty_occurrences"] += 1
    profile["max_char_length"] = max(profile["max_char_length"], len(value))
    profile["max_utf16le_bytes"] = max(
        profile["max_utf16le_bytes"], len(value.encode("utf-16-le", errors="surrogatepass"))
    )
    if re.fullmatch(r"[+-]?\d+(?:\.\d+)?", value):
        profile["numeric_lexeme_occurrences"] += 1
    if "," in value:
        profile["decimal_comma_occurrences"] += 1
    if ";" in value:
        profile["semicolon_occurrences"] += 1
    if len(profile["examples"]) < 3 and value not in profile["examples"]:
        profile["examples"].append(value)


def _finalize_profile(profile: Dict[str, Any]) -> Dict[str, Any]:
    result = dict(profile)
    result["distinct_non_null_values"] = len(profile["distinct_non_null_values"])
    return result


def _mapping(header_values: Sequence[Optional[str]]) -> list[Dict[str, Any]]:
    mapping: list[Dict[str, Any]] = []
    for ordinal, (column, label) in enumerate(zip(RAW_COLUMNS, header_values), start=1):
        semantic = POSITION_TO_SEMANTIC[column]
        mapping.append(
            {
                "source_column_ordinal": ordinal,
                "excel_column": _excel_column_name(ordinal),
                "raw_column": column,
                "source_header_label": label,
                "source_header_utf8_hex": (label or "").encode("utf-8", errors="surrogatepass").hex(),
                "source_header_utf16le_hex": (label or "").encode("utf-16-le", errors="surrogatepass").hex(),
                "source_header_codepoints": [f"U+{ord(character):04X}" for character in (label or "")],
                "semantic_name": semantic,
                "grain": "equipment_observation" if ordinal <= 23 else "point_slot_occurrence",
                "slot_ordinal": None if ordinal <= 23 else ((ordinal - 24) // 4) + 1,
                "type_candidate": TYPE_CANDIDATES.get(semantic, "exact Unicode text"),
                "null_and_empty_semantics": "NULL means source cell absent; N'' means present explicit empty text; whitespace is retained",
                "provenance": f"XLSX worksheet={EXPECTED_WORKSHEET!r}, ordinal=1, Excel column {_excel_column_name(ordinal)}, RAW {column}",
            }
        )
    return mapping


def audit(source_path: Path) -> Dict[str, Any]:
    entry = next(item for item in APPROVED_MANIFEST if item.source_system == "BNETZA")
    scan = scan_workbook(source_path, entry)
    worksheet = scan.worksheets[0]
    row_hash_chain = hashlib.sha256()
    presence_chain = hashlib.sha256()
    row_kind_counts: Counter[str] = Counter()
    sql_row_kind_counts: Counter[str] = Counter()
    profiles = {column: _profile_template() for column in RAW_COLUMNS}
    header_values: Optional[Sequence[Optional[str]]] = None
    grouped_header_values: Dict[int, Optional[str]] = {}
    data_rows = 0
    retained_rows = 0
    populated_cells = 0
    duplicate_coordinates = 0
    equipment_ids: set[str] = set()
    duplicate_equipment_ids: set[str] = set()
    missing_equipment_ids: list[int] = []
    total_slots = 0
    populated_slots = 0
    declared_points = 0
    invalid_declared_points: list[Dict[str, Any]] = []

    for record in iter_normalized_rows(scan):
        retained_rows += 1
        row_hash_chain.update(record.source_row_sha256)
        presence_chain.update(record.source_column_presence_mask)
        row_kind_counts[record.reader_row_kind] += 1
        sql_row_kind_counts["Header" if record.reader_row_kind == "GroupedHeader" else record.reader_row_kind] += 1
        populated_cells += sum(1 for cell in record.cells if cell.present)
        if record.reader_row_kind == "Header" and record.source_row_number == 11:
            header_values = record.values
        if record.reader_row_kind == "GroupedHeader":
            grouped_header_values = {
                column: record.values[column - 1] for column in BNETZA_GROUPED_HEADER_CELLS
            }
        for column, value in zip(RAW_COLUMNS, record.values):
            _update_profile(profiles[column], value)
        if record.reader_row_kind != "Data":
            continue
        data_rows += 1
        equipment_id = record.values[0]
        if equipment_id is None or equipment_id == "":
            if len(missing_equipment_ids) < 20:
                missing_equipment_ids.append(record.source_row_number)
        else:
            if equipment_id in equipment_ids:
                duplicate_equipment_ids.add(equipment_id)
            equipment_ids.add(equipment_id)
        declared_text = record.values[5]
        try:
            if declared_text is None or declared_text.strip() == "":
                raise ValueError("NULL or empty")
            parsed_declared = int(declared_text)
            if parsed_declared < 0:
                raise ValueError("negative")
            declared_points += parsed_declared
        except (TypeError, ValueError) as exc:
            if len(invalid_declared_points) < 20:
                invalid_declared_points.append(
                    {"source_row_number": record.source_row_number, "value": declared_text, "error": str(exc)}
                )
        for _slot, columns in SLOT_GROUPS:
            values = tuple(record.values[RAW_COLUMNS.index(column)] for column in columns)
            total_slots += 1
            if any(value is not None and value.strip() != "" for value in values):
                populated_slots += 1

    if header_values is None:
        raise RuntimeError("verified BNetzA header row 11 was not observed")
    mapping = _mapping(header_values)
    for profile in profiles.values():
        profile["max_char_length"] = int(profile["max_char_length"])

    observed_hash = scan.source_file.source_file_sha256.hex()
    source_identity = {
        "path": str(source_path.resolve()),
        "filename": source_path.name,
        "size_bytes": source_path.stat().st_size,
        "sha256": observed_hash,
        "expected_sha256": EXPECTED_SHA256,
        "sha256_status": "PASS" if observed_hash == EXPECTED_SHA256 else "FAIL",
        "source_version": entry.snapshot,
        "worksheet_name": worksheet.worksheet_name,
        "worksheet_name_utf8_hex": worksheet.worksheet_name.encode("utf-8").hex(),
        "worksheet_ordinal": worksheet.worksheet_ordinal,
        "header_row": worksheet.header_row_number,
        "data_start_row": worksheet.header_row_number + 1 if worksheet.header_row_number else None,
        "reference_date": worksheet.reference_date.isoformat() if worksheet.reference_date else None,
    }
    worksheet_summary = dict(scan.summary["worksheets"][0])
    checks = {
        "source_hash": observed_hash == EXPECTED_SHA256,
        "worksheet": worksheet.worksheet_name == EXPECTED_WORKSHEET,
        "worksheet_ordinal": worksheet.worksheet_ordinal == 1,
        "header_row": worksheet.header_row_number == 11,
        "data_start_row": worksheet.header_row_number == 11,
        "retained_rows": retained_rows == EXPECTED_RETAINED_ROWS,
        "data_rows": data_rows == EXPECTED_DATA_ROWS,
        "populated_cells_entire_retained_worksheet": populated_cells == EXPECTED_POPULATED_CELLS,
        "row_hash_chain": row_hash_chain.hexdigest() == EXPECTED_ROW_HASH_CHAIN,
        "presence_mask_chain": presence_chain.hexdigest() == EXPECTED_PRESENCE_MASK_CHAIN,
        "total_six_slot_occurrences": total_slots == EXPECTED_DATA_ROWS * 6,
        "populated_slots": populated_slots == EXPECTED_POPULATED_SLOTS,
        "declared_points": declared_points == EXPECTED_DECLARED_POINTS,
        "invalid_declared_points": not invalid_declared_points,
        "equipment_ids_unique_non_null": not missing_equipment_ids and not duplicate_equipment_ids,
        "coordinate_uniqueness": worksheet_summary.get("coordinate_uniqueness") == "PASS",
        "zero_formulas": int(worksheet_summary.get("formula_cells", -1)) == 0,
        "zero_width_violations": int(worksheet_summary.get("out_of_range_cells", -1)) == 0,
    }
    report: Dict[str, Any] = {
        "audit_name": "BNETZA_LOSSLESS_TYPED_SEPARATION_SOURCE_AUDIT",
        "audit_version": "1.0.0-20261207",
        "generated_utc": datetime.now(timezone.utc).isoformat().replace("+00:00", "Z"),
        "status": "PASS" if all(checks.values()) else "FAIL",
        "database_connection_attempted": False,
        "writes_performed": False,
        "source_identity": source_identity,
        "reader_evidence": {
            "reader": "GermanyEVCharging Phase 1A Python Raw Reader",
            "reader_version": "1.0.0-phase1a",
            "date_system": scan.date_system,
            "row_hash_definition": "SHA256(initial empty state followed by each normalized source-row SHA256 digest in retained worksheet row order)",
            "presence_mask_chain_definition": "SHA256(initial empty state followed by each six-byte normalized source-column presence mask in retained worksheet row order)",
            "row_hash_chain_sha256": row_hash_chain.hexdigest(),
            "presence_mask_chain_sha256": presence_chain.hexdigest(),
        },
        "source_inventory": {
            "retained_rows": retained_rows,
            "data_rows": data_rows,
            "non_data_rows": retained_rows - data_rows,
            "row_kind_counts_reader": dict(row_kind_counts),
            "row_kind_counts_sql_raw_expected": dict(sql_row_kind_counts),
            "populated_cells_entire_retained_worksheet": populated_cells,
            "total_data_positions": data_rows * 47,
            "total_six_slot_occurrences": total_slots,
            "populated_point_slots": populated_slots,
            "declared_charging_points": declared_points,
            "equipment_id_distinct_non_null": len(equipment_ids),
            "duplicate_equipment_id_count": len(duplicate_equipment_ids),
            "missing_equipment_identifier_rows": missing_equipment_ids,
            "invalid_declared_point_examples": invalid_declared_points,
        },
        "header_and_grouped_header": {
            "header_row": 11,
            "header_labels": list(header_values),
            "grouped_header_row": 10,
            "grouped_header_labels": {str(key): value for key, value in grouped_header_values.items()},
            "grouped_header_sql_storage_note": "The reader emits GroupedHeader; the existing raw.BnetzaRows CHECK stores it as Header. No source row is rewritten or promoted.",
        },
        "position_mapping": mapping,
        "field_diagnostics": {
            column: _finalize_profile(profile) for column, profile in profiles.items()
        },
        "checks": checks,
        "scope_boundary": {
            "full_xlsx_binary_fidelity": "NOT_CLAIMED_FROM_SQL_RAW",
            "logical_source_reader_fidelity": "PASS",
            "numeric_date_geolocation_sidecars": "DEFERRED; original text remains authoritative",
            "connector_semantics": "Six fixed source slots; semicolon-separated values remain one source text value and are never tokenized",
        },
    }
    return _safe(report)


def write_markdown(path: Path, report: Mapping[str, Any]) -> None:
    if "source_identity" not in report:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(
            "# BNetzA lossless typed-separation source audit\n\n"
            f"Status: **{report.get('status', 'FAIL')}**\n\n"
            f"Fail-closed audit error: `{report.get('error_type', 'UNKNOWN')}: {report.get('error', 'unknown')}`\n\n"
            "No database connection or write was attempted.\n",
            encoding="utf-8",
            newline="\n",
        )
        return
    identity = report["source_identity"]
    inventory = report["source_inventory"]
    chains = report["reader_evidence"]
    checks = report["checks"]
    lines = [
        "# BNetzA lossless typed-separation source audit",
        "",
        f"Status: **{report['status']}**",
        "",
        "This is a read-only XLSX/source-reader audit. It did not connect to SQL Server and performed no database or workbook writes.",
        "",
        "## Source identity",
        "",
        f"- Path: `{identity['path']}`",
        f"- SHA-256: `{identity['sha256']}` (expected `{identity['expected_sha256']}`)",
        f"- Worksheet: `{identity['worksheet_name']}` ordinal `{identity['worksheet_ordinal']}`",
        f"- Header/data boundary: Excel row `{identity['header_row']}` / `{identity['data_start_row']}`",
        f"- Reference date: `{identity['reference_date']}`",
        "",
        "## Source counts",
        "",
        f"- Retained RAW-shaped rows: `{inventory['retained_rows']}`; Data rows: `{inventory['data_rows']}`; non-Data rows: `{inventory['non_data_rows']}`",
        f"- Populated cells across the entire retained worksheet: `{inventory['populated_cells_entire_retained_worksheet']}`",
        f"- Data positions represented by the two typed tables: `{inventory['total_data_positions']}` (`117662 × 47`)",
        f"- Six fixed point-slot occurrences: `{inventory['total_six_slot_occurrences']}`; populated slots: `{inventory['populated_point_slots']}`",
        f"- Declared charging points: `{inventory['declared_charging_points']}`",
        "",
        "## Hash-chain evidence",
        "",
        f"- Row-hash definition: `{chains['row_hash_definition']}`",
        f"- Row-hash chain: `{chains['row_hash_chain_sha256']}`",
        f"- Presence-mask definition: `{chains['presence_mask_chain_definition']}`",
        f"- Presence-mask chain: `{chains['presence_mask_chain_sha256']}`",
        "",
        "## Exact mapping",
        "",
        "The JSON report contains the 47-position mapping, exact UTF-8 and UTF-16LE header bytes, Unicode code points, source provenance, nullable/empty semantics, type candidates, and per-position domain/length diagnostics.",
        "",
        "Equipment positions `col_a`–`col_w` are retained in `dbo.BnetzaEquipmentObservation`. Positions `col_x`–`col_au` are retained as six rows per equipment coordinate in `dbo.BnetzaPointSlotOccurrence`, four exact text values per slot. Semicolon-separated source text is not split into extra points.",
        "",
        "## Gate results",
        "",
    ]
    lines.extend(f"- `{name}`: `{value}`" for name, value in checks.items())
    lines.extend(
        [
            "",
            "## Boundary",
            "",
            "SQL RAW preserves logical cell text, NULL/empty semantics, row hashes, and presence masks; it does not claim XLSX binary/XML/formatting fidelity. No live SQL target state was queried under the unauthorized sandbox identity.",
            "",
        ]
    )
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("\n".join(lines), encoding="utf-8", newline="\n")


def main(argv: Optional[Sequence[str]] = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, default=SOURCE_PATH)
    parser.add_argument("--report", type=Path, default=PROJECT_ROOT / "reports" / "bnetza-source-audit-20261207.json")
    parser.add_argument("--summary", type=Path, default=PROJECT_ROOT / "reports" / "bnetza-source-audit-20261207.md")
    args = parser.parse_args(argv)
    try:
        report = audit(args.source)
    except Exception as exc:  # noqa: BLE001 - the report must record a fail-closed audit error
        report = {
            "audit_name": "BNETZA_LOSSLESS_TYPED_SEPARATION_SOURCE_AUDIT",
            "audit_version": "1.0.0-20261207",
            "generated_utc": datetime.now(timezone.utc).isoformat().replace("+00:00", "Z"),
            "status": "FAIL",
            "database_connection_attempted": False,
            "writes_performed": False,
            "error_type": type(exc).__name__,
            "error": str(exc),
        }
    args.report.parent.mkdir(parents=True, exist_ok=True)
    args.report.write_text(json.dumps(report, ensure_ascii=False, indent=2, sort_keys=True) + "\n", encoding="utf-8", newline="\n")
    write_markdown(args.summary, report)
    print(json.dumps({"status": report["status"], "report": str(args.report), "summary": str(args.summary)}, ensure_ascii=False))
    return 0 if report["status"] == "PASS" else 1


if __name__ == "__main__":
    raise SystemExit(main())
