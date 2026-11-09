#!/usr/bin/env python3
"""Prepare the privacy-safe Batch 45 operator dashboard export.

The script reads the existing DuckDB model in read-only mode. Raw operator
labels are used only inside the process. Public output keeps labels that carry
an explicit organization/legal-form signal and groups all other labels under a
fixed privacy bucket. Equipment and point measures are aggregated separately;
the source-aware relationship is ``source_id + equipment_excel_row``.
"""

from __future__ import annotations

import csv
import datetime as dt
import hashlib
import json
import math
import re
import sys
from collections import defaultdict
from pathlib import Path
from typing import Any, Dict, Iterable, List, Mapping, Sequence, Tuple

import duckdb


ROOT = Path(__file__).resolve().parents[1]
DATABASE = ROOT / "data/analytics/ev_charging.duckdb"
EXPORT_DIR = ROOT / "data/exports/dashboard"
EXPORT_PATH = EXPORT_DIR / "operator_charging_2026_09_30.csv"
MANIFEST_PATH = EXPORT_DIR / "export_manifest.json"
SOURCE_ID = "bnetza_charging_2026_09_30"
REFERENCE_DATE = "2026-09-30"
WITHHELD_LABEL = "Withheld individual operators"
WITHHELD_STATUS = "WITHHELD_INDIVIDUAL_LABELS"
PUBLISHED_STATUS = "PUBLISHED_LABEL"
EXPECTED_EQUIPMENT = 117_662
EXPECTED_POINTS = 211_253
EXPECTED_NORMAL_POINTS = 156_155
EXPECTED_FAST_POINTS = 55_098

FEDERAL_STATES = (
    "Baden-Württemberg",
    "Bayern",
    "Berlin",
    "Brandenburg",
    "Bremen",
    "Hamburg",
    "Hessen",
    "Mecklenburg-Vorpommern",
    "Niedersachsen",
    "Nordrhein-Westfalen",
    "Rheinland-Pfalz",
    "Saarland",
    "Sachsen",
    "Sachsen-Anhalt",
    "Schleswig-Holstein",
    "Thüringen",
)
STATE_ORDER = {state: index for index, state in enumerate(FEDERAL_STATES)}
FIELDNAMES = (
    "operator_label",
    "operator_privacy_status",
    "bnetza_reference_date",
    "state_name",
    "equipment_count",
    "charging_point_count",
    "normal_charging_point_count",
    "fast_charging_point_count",
)

# Only an explicit legal-form or institutional marker permits a label to be
# published. This is intentionally conservative: a small business without a
# clear organization marker is safer in the withheld bucket than in a public
# label list. Civil-law partnerships and explicit household/person cues remain
# withheld because a legal-form marker alone does not establish a privacy-safe
# organization identity. Compound labels with commas, c/o, titles, sole-trader
# wording, or family/person cues remain withheld. The rule is not a
# legal-entity resolver.
PUBLIC_ORGANIZATION_MARKER = re.compile(
    r"(?:"
    r"\b(?:gmbh|ag|kg|ug|e\.?\s*v\.?|se|ohg|e\.?\s*g\.?|"
    r"aktiengesellschaft|gesellschaft\s+mit\s+beschränkter\s+haftung|"
    r"gmbh\s*&\s*co\.?\s*(?:kg|ohg))\b"
    r"|\b(?:stadtwerke?|gemeindewerke?|gemeinde(?:verwaltung)?|"
    r"stadtverwaltung|landratsamt|landkreis|kreisfreie\s+stadt|"
    r"zweckverband|verbandsgemeinde|samtgemeinde|kirchengemeinde|"
    r"universitätsstadt|universitaet|sparkasse|volksbank|amt|markt)\b"
    r")",
    re.IGNORECASE,
)
PRIVATE_OR_UNCERTAIN_MARKER = re.compile(
    r"(?:,|\bc\s*/\s*o\b|\binh(?:aber(?:in)?)?\b|"
    r"\beinzel(?:unternehmen|unternehmer(?:in)?|firma|person)\b|"
    r"\bfreiberuf(?:ler|lich)\b|\bpersonenges(?:ellschaft)?\b|"
    r"\be\.?\s*k(?:fr)?\.?|\b(?:herr|frau|prof|dr)\.?(?=\s|$)|"
    r"\bgeschw\.?\b|&\s*(?:sohn|söhne)\b|"
    r"\b(?:gbr|famil(?:ie|ien)\w*|eheleute|erben|"
    r"personen(?:gemeinschaft)?|privat\w*)\b)",
    re.IGNORECASE,
)


class ExportError(RuntimeError):
    """Raised when the privacy or aggregation contract fails."""


def require(condition: bool, message: str) -> None:
    if not condition:
        raise ExportError(message)


def is_public_operator_label(label: str) -> bool:
    return bool(PUBLIC_ORGANIZATION_MARKER.search(label)) and not PRIVATE_OR_UNCERTAIN_MARKER.search(label)


def query_dicts(conn: duckdb.DuckDBPyConnection, sql: str, params: Sequence[Any] = ()) -> List[Dict[str, Any]]:
    result = conn.execute(sql, params)
    fields = [description[0] for description in result.description]
    return [dict(zip(fields, row)) for row in result.fetchall()]


def csv_value(value: Any) -> str:
    if value is None:
        return ""
    if isinstance(value, (dt.date, dt.datetime)):
        return value.isoformat()[:10]
    if isinstance(value, bool):
        return "true" if value else "false"
    if isinstance(value, int):
        return str(value)
    if isinstance(value, float):
        require(math.isfinite(value), "Non-finite numeric export value")
        return f"{value:.10f}".rstrip("0").rstrip(".") or "0"
    return str(value)


def write_csv(path: Path, rows: Sequence[Mapping[str, Any]]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", encoding="utf-8", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=FIELDNAMES, lineterminator="\n")
        writer.writeheader()
        for row in rows:
            writer.writerow({field: csv_value(row.get(field)) for field in FIELDNAMES})


def read_csv_rows(path: Path) -> List[Dict[str, str]]:
    with path.open("r", encoding="utf-8", newline="") as handle:
        reader = csv.DictReader(handle)
        require(reader.fieldnames == list(FIELDNAMES), f"Unexpected operator export columns: {reader.fieldnames}")
        return list(reader)


def assert_unique(rows: Iterable[Mapping[str, Any]], key_fields: Sequence[str]) -> None:
    keys = set()
    for row in rows:
        key = tuple(row[field] for field in key_fields)
        require(key not in keys, f"Duplicate operator export key: {key}")
        keys.add(key)


def load_raw_operator_metrics(conn: duckdb.DuckDBPyConnection) -> Tuple[List[Dict[str, Any]], Dict[str, int]]:
    equipment_rows = query_dicts(
        conn,
        """
        SELECT source_id,
               excel_row,
               TRIM(operator_name) AS raw_operator_label,
               state_name,
               declared_point_count
        FROM core.charging_equipment
        WHERE source_id = ?
        ORDER BY excel_row
        """,
        [SOURCE_ID],
    )
    require(len(equipment_rows) == EXPECTED_EQUIPMENT, f"Expected {EXPECTED_EQUIPMENT} equipment rows, found {len(equipment_rows)}")
    require(all(row["raw_operator_label"] for row in equipment_rows), "Blank operator label found in source equipment rows")
    require({row["state_name"] for row in equipment_rows} == set(FEDERAL_STATES), "Unexpected federal-state coverage")
    require(sum(int(row["declared_point_count"]) for row in equipment_rows) == EXPECTED_POINTS, "Declared point total changed")

    point_integrity = query_dicts(
        conn,
        """
        WITH point_counts AS (
            SELECT source_id, equipment_excel_row, COUNT(*) AS point_count
            FROM core.charging_point
            WHERE source_id = ?
            GROUP BY source_id, equipment_excel_row
        )
        SELECT
            (SELECT COUNT(*) FROM core.charging_point WHERE source_id = ?) AS point_rows,
            (SELECT COUNT(*) FROM (
                SELECT source_id, equipment_excel_row, point_number
                FROM core.charging_point
                WHERE source_id = ?
                GROUP BY source_id, equipment_excel_row, point_number
                HAVING COUNT(*) > 1
            ) AS duplicate_points) AS duplicate_point_keys,
            (SELECT COUNT(*) FROM point_counts p
             LEFT JOIN core.charging_equipment e
               ON e.source_id = p.source_id AND e.excel_row = p.equipment_excel_row
             WHERE e.excel_row IS NULL) AS orphan_equipment_keys,
            (SELECT COUNT(*) FROM (
                SELECT e.source_id, e.excel_row
                FROM core.charging_equipment e
                LEFT JOIN point_counts p
                  ON p.source_id = e.source_id AND p.equipment_excel_row = e.excel_row
                WHERE e.source_id = ? AND COALESCE(p.point_count, 0) <> e.declared_point_count
            ) AS mismatches) AS mismatches
        """,
        [SOURCE_ID, SOURCE_ID, SOURCE_ID, SOURCE_ID],
    )[0]
    integrity = {key: int(value) for key, value in point_integrity.items()}
    require(integrity["point_rows"] == EXPECTED_POINTS, "Populated point total changed")
    require(integrity["duplicate_point_keys"] == 0, "Duplicate point keys found")
    require(integrity["orphan_equipment_keys"] == 0, "Orphan point equipment keys found")
    require(integrity["mismatches"] == 0, "Declared/populated equipment point mismatch found")

    equipment_metrics: Dict[Tuple[str, str], Dict[str, int]] = defaultdict(lambda: {"equipment_count": 0, "declared_points": 0})
    for row in equipment_rows:
        key = (row["raw_operator_label"], row["state_name"])
        equipment_metrics[key]["equipment_count"] += 1
        equipment_metrics[key]["declared_points"] += int(row["declared_point_count"])

    point_metrics = query_dicts(
        conn,
        """
        WITH source_points AS (
            SELECT p.source_id,
                   p.equipment_excel_row,
                   p.point_number,
                   p.connector_power_raw,
                   e.operator_name,
                   e.state_name
            FROM core.charging_point p
            INNER JOIN core.charging_equipment e
              ON e.source_id = p.source_id
             AND e.excel_row = p.equipment_excel_row
            WHERE p.source_id = ?
        ),
        point_power_tokens AS (
            SELECT p.source_id,
                   p.equipment_excel_row,
                   p.point_number,
                   TRY_CAST(REPLACE(TRIM(token), ',', '.') AS DOUBLE) AS power_kw
            FROM source_points p,
                 UNNEST(STRING_SPLIT(COALESCE(p.connector_power_raw, ''), ';')) AS tokens(token)
        ),
        point_power AS (
            SELECT source_id,
                   equipment_excel_row,
                   point_number,
                   MAX(power_kw) AS max_declared_point_power_kw
            FROM point_power_tokens
            GROUP BY source_id, equipment_excel_row, point_number
        )
        SELECT TRIM(p.operator_name) AS raw_operator_label,
               p.state_name,
               COUNT(*) AS charging_point_count,
               COUNT(*) FILTER (WHERE pp.max_declared_point_power_kw <= 22) AS normal_charging_point_count,
               COUNT(*) FILTER (WHERE pp.max_declared_point_power_kw > 22) AS fast_charging_point_count,
               COUNT(*) FILTER (WHERE pp.max_declared_point_power_kw IS NULL) AS unclassifiable_power_point_count
        FROM source_points p
        LEFT JOIN point_power pp
          ON pp.source_id = p.source_id
         AND pp.equipment_excel_row = p.equipment_excel_row
         AND pp.point_number = p.point_number
        GROUP BY TRIM(p.operator_name), p.state_name
        ORDER BY p.state_name, raw_operator_label
        """,
        [SOURCE_ID],
    )
    require(sum(int(row["charging_point_count"]) for row in point_metrics) == EXPECTED_POINTS, "Point aggregation total changed")
    require(sum(int(row["unclassifiable_power_point_count"]) for row in point_metrics) == 0, "Unclassifiable point power found")

    raw_rows: List[Dict[str, Any]] = []
    for row in point_metrics:
        key = (row["raw_operator_label"], row["state_name"])
        equipment = equipment_metrics.get(key)
        require(equipment is not None, f"Point aggregate has no equipment aggregate for state {row['state_name']}")
        point_count = int(row["charging_point_count"])
        require(equipment["declared_points"] == point_count, f"Operator/state declared-point mismatch for state {row['state_name']}")
        raw_rows.append(
            {
                "raw_operator_label": row["raw_operator_label"],
                "state_name": row["state_name"],
                "equipment_count": equipment["equipment_count"],
                "charging_point_count": point_count,
                "normal_charging_point_count": int(row["normal_charging_point_count"]),
                "fast_charging_point_count": int(row["fast_charging_point_count"]),
            }
        )

    totals = {
        "equipment_count": sum(row["equipment_count"] for row in raw_rows),
        "charging_point_count": sum(row["charging_point_count"] for row in raw_rows),
        "normal_charging_point_count": sum(row["normal_charging_point_count"] for row in raw_rows),
        "fast_charging_point_count": sum(row["fast_charging_point_count"] for row in raw_rows),
    }
    require(totals["equipment_count"] == EXPECTED_EQUIPMENT, "Raw operator equipment total changed")
    require(totals["charging_point_count"] == EXPECTED_POINTS, "Raw operator point total changed")
    require(totals["normal_charging_point_count"] == EXPECTED_NORMAL_POINTS, "Raw operator normal-point total changed")
    require(totals["fast_charging_point_count"] == EXPECTED_FAST_POINTS, "Raw operator fast-point total changed")
    return raw_rows, integrity


def build_public_rows(raw_rows: Sequence[Mapping[str, Any]]) -> Tuple[List[Dict[str, Any]], Dict[str, int]]:
    grouped: Dict[Tuple[str, str, str, str], Dict[str, Any]] = {}
    withheld_raw_labels = set()
    for row in raw_rows:
        raw_label = str(row["raw_operator_label"])
        if is_public_operator_label(raw_label):
            public_label = raw_label
            privacy_status = PUBLISHED_STATUS
        else:
            public_label = WITHHELD_LABEL
            privacy_status = WITHHELD_STATUS
            withheld_raw_labels.add(raw_label)
        key = (public_label, privacy_status, REFERENCE_DATE, str(row["state_name"]))
        current = grouped.setdefault(
            key,
            {
                "operator_label": public_label,
                "operator_privacy_status": privacy_status,
                "bnetza_reference_date": REFERENCE_DATE,
                "state_name": row["state_name"],
                "equipment_count": 0,
                "charging_point_count": 0,
                "normal_charging_point_count": 0,
                "fast_charging_point_count": 0,
            },
        )
        for field in ("equipment_count", "charging_point_count", "normal_charging_point_count", "fast_charging_point_count"):
            current[field] += int(row[field])

    rows = sorted(
        grouped.values(),
        key=lambda row: (STATE_ORDER[str(row["state_name"])], str(row["operator_label"]).casefold()),
    )
    assert_unique(rows, ("operator_label", "operator_privacy_status", "bnetza_reference_date", "state_name"))
    require(all(row["operator_label"] != "" for row in rows), "Blank public operator label")
    require(all(row["operator_privacy_status"] in {PUBLISHED_STATUS, WITHHELD_STATUS} for row in rows), "Unknown operator privacy status")
    require(all(row["operator_label"] == WITHHELD_LABEL for row in rows if row["operator_privacy_status"] == WITHHELD_STATUS), "Withheld rows expose a raw label")
    require(all(is_public_operator_label(str(row["operator_label"])) for row in rows if row["operator_privacy_status"] == PUBLISHED_STATUS), "Unverified label entered public export")

    totals = {
        "equipment_count": sum(row["equipment_count"] for row in rows),
        "charging_point_count": sum(row["charging_point_count"] for row in rows),
        "normal_charging_point_count": sum(row["normal_charging_point_count"] for row in rows),
        "fast_charging_point_count": sum(row["fast_charging_point_count"] for row in rows),
        "withheld_raw_label_count": len(withheld_raw_labels),
        "published_label_count": len({row["operator_label"] for row in rows if row["operator_privacy_status"] == PUBLISHED_STATUS}),
    }
    require(totals["equipment_count"] == EXPECTED_EQUIPMENT, "Public equipment total changed")
    require(totals["charging_point_count"] == EXPECTED_POINTS, "Public point total changed")
    require(totals["normal_charging_point_count"] == EXPECTED_NORMAL_POINTS, "Public normal-point total changed")
    require(totals["fast_charging_point_count"] == EXPECTED_FAST_POINTS, "Public fast-point total changed")
    return rows, totals


def update_manifest(rows: Sequence[Mapping[str, Any]]) -> None:
    require(MANIFEST_PATH.is_file(), f"Missing export manifest: {MANIFEST_PATH}")
    manifest = json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    exports = [item for item in manifest.get("exports", []) if item.get("filename") != EXPORT_PATH.name]
    exports.append(
        {
            "column_count": len(FIELDNAMES),
            "filename": EXPORT_PATH.name,
            "row_count": len(rows),
            "sha256": hashlib.sha256(EXPORT_PATH.read_bytes()).hexdigest(),
            "validation_status": "PASS",
        }
    )
    manifest["exports"] = exports
    source_objects = manifest.setdefault("source_objects", {})
    source_objects["operator_charging"] = ["core.charging_equipment", "core.charging_point"]
    MANIFEST_PATH.write_text(json.dumps(manifest, ensure_ascii=False, indent=2, sort_keys=True) + "\n", encoding="utf-8")


def validate_serialized_export(rows: Sequence[Mapping[str, Any]]) -> None:
    data = EXPORT_PATH.read_bytes()
    require(not data.startswith(b"\xef\xbb\xbf"), "Operator export contains a UTF-8 BOM")
    require(b"\r\n" not in data, "Operator export contains CRLF line endings")
    parsed = read_csv_rows(EXPORT_PATH)
    require(len(parsed) == len(rows), "Operator export row count changed during serialization")
    assert_unique(parsed, ("operator_label", "operator_privacy_status", "bnetza_reference_date", "state_name"))
    require(all(row["operator_label"] != WITHHELD_LABEL or row["operator_privacy_status"] == WITHHELD_STATUS for row in parsed), "Withheld label has wrong privacy status")
    forbidden_fields = {"equipment_id", "excel_row", "equipment_excel_row", "evse_id", "public_key", "street", "house_number", "postal_code", "city_name", "latitude", "longitude", "display_name", "raw_operator_name"}
    require(not forbidden_fields.intersection(parsed[0].keys()), "Identifying field entered operator export")


def main() -> int:
    require(DATABASE.is_file(), f"Missing DuckDB database: {DATABASE}")
    require(MANIFEST_PATH.is_file(), f"Missing dashboard export manifest: {MANIFEST_PATH}")
    conn = duckdb.connect(str(DATABASE), read_only=True)
    try:
        raw_rows, integrity = load_raw_operator_metrics(conn)
    finally:
        conn.close()
    public_rows, privacy_totals = build_public_rows(raw_rows)
    write_csv(EXPORT_PATH, public_rows)
    validate_serialized_export(public_rows)
    update_manifest(public_rows)
    print(json.dumps({
        "status": "PASS",
        "export": str(EXPORT_PATH.relative_to(ROOT)),
        "rows": len(public_rows),
        "published_operator_labels": privacy_totals["published_label_count"],
        "withheld_raw_operator_labels": privacy_totals["withheld_raw_label_count"],
        "equipment_count": privacy_totals["equipment_count"],
        "charging_point_count": privacy_totals["charging_point_count"],
        "normal_charging_point_count": privacy_totals["normal_charging_point_count"],
        "fast_charging_point_count": privacy_totals["fast_charging_point_count"],
        "duplicate_point_keys": integrity["duplicate_point_keys"],
        "orphan_equipment_keys": integrity["orphan_equipment_keys"],
        "equipment_point_mismatches": integrity["mismatches"],
        "privacy_rule": "organization/legal-form or institutional marker required; compound labels, GbR and explicit person/household cues remain withheld",
    }, ensure_ascii=False, indent=2, sort_keys=True))
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except ExportError as exc:
        print(f"[FAIL] {exc}", file=sys.stderr)
        raise SystemExit(1)
