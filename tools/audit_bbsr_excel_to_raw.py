"""Stage 07: independent BBSR Excel-to-RAW lossless integrity audit.

This script is deliberately separate from the import runner.  It performs a
read-only OOXML examination, streams the existing reader's normalized rows for
comparison, and reads existing SQL Server RAW/control rows through an
ApplicationIntent=ReadOnly connection.  It writes only standalone evidence
reports.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
import unicodedata
import zipfile
from collections import Counter, deque
from dataclasses import dataclass, field
from datetime import date, datetime, timedelta, timezone
from decimal import Decimal, InvalidOperation, ROUND_FLOOR, ROUND_HALF_EVEN
from pathlib import Path
from typing import Any, Deque, Dict, Iterable, Iterator, List, Mapping, Optional, Sequence, Tuple
from xml.etree import ElementTree as ET


PROJECT_ROOT = Path(__file__).resolve().parents[1]
if str(PROJECT_ROOT) not in sys.path:
    sys.path.insert(0, str(PROJECT_ROOT))

from raw_loader.loader import (  # noqa: E402
    BBSR_RAW_COLUMNS,
    LoaderTarget,
    SqlCommand,
    connect_sql_server_for_production_readonly,
    iter_normalized_rows,
    scan_workbook,
)
from raw_reader.core import (  # noqa: E402
    BBSR_APPROVED_MANIFEST,
    BBSR_WORKSHEET_POPULATED_CELLS,
    BBSR_WORKSHEET_ROW_COUNTS,
    BBSR_WORKSHEET_WIDTHS,
    Cell,
    ManifestEntry,
    source_identifier,
)


EXPECTED_SOURCE_PATH = Path(
    r"C:\PowerBI\EVChargingRaw\bbsr\raumgliederungen-referenzen-2025.xlsx"
)
EXPECTED_SOURCE_FILE_ID = 5
EXPECTED_SOURCE_SIZE = 8_768_335
EXPECTED_SOURCE_SHA256 = (
    "083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525"
)
DEFAULT_REPORT = PROJECT_ROOT / "reports" / "bbsr-stage07-excel-to-raw-integrity-audit-20261127-hardened.json"
DEFAULT_SUMMARY = PROJECT_ROOT / "reports" / "bbsr-stage07-excel-to-raw-integrity-audit-20261127-hardened.md"
DEFAULT_VALIDATION_REPORT = PROJECT_ROOT / "reports" / "bbsr-stage09-validation-20261127.json"
DEFAULT_SERVER = r"localhost\SQLEXPRESS"
DEFAULT_DATABASE = "GermanyEVCharging"
DEFAULT_BATCH_SIZE = 250

STAGE07_AUDIT_VERSION = "1.1.0-stage09-hardened"
EXPECTED_WORKSHEET_COUNT = 6
EXPECTED_RETAINED_ROWS = 23_178
EXPECTED_DATA_ROWS = 23_154
EXPECTED_POPULATED_CELLS = 1_830_006
EXPECTED_TABULAR_FIELD_POSITIONS = 250
EXPECTED_RAW_PHYSICAL_POSITIONS = 3_476_700
EXPECTED_WORKSHEET_LOCAL_POSITIONS = 1_851_872
EXPECTED_OOXML_CELL_ELEMENTS = 1_830_010
EXPECTED_ROW_KIND_COUNTS = {
    "Nutzungshinweise": {"Blank": 4, "Metadata": 10},
    "Administrativ": {"Header": 1, "Metadata": 1, "Data": 10_949},
    "Gemeindereferenz (inkl. Kreise)": {"Header": 1, "Metadata": 1, "Data": 10_949},
    "Kreisreferenz": {"Header": 1, "Metadata": 1, "Data": 400},
    "Metropolregionen": {"Header": 1, "Metadata": 1, "Data": 448},
    "Grenzregionen": {"Header": 1, "Metadata": 1, "Data": 408},
}

XML_NS = "http://schemas.openxmlformats.org/officeDocument/2006/relationships"
XML_SPACE = "{http://www.w3.org/XML/1998/namespace}space"


class AuditError(RuntimeError):
    """Expected fail-closed audit error."""


def _local_name(tag: str) -> str:
    return tag.rsplit("}", 1)[-1]


def _sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for block in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()


def _file_identity(path: Path) -> Dict[str, Any]:
    path = Path(path)
    expected = EXPECTED_SOURCE_PATH.resolve()
    actual = path.resolve()
    if str(actual).casefold() != str(expected).casefold():
        raise AuditError(
            f"wrong physical source path: expected {expected}, got {actual}"
        )
    if path.name != BBSR_APPROVED_MANIFEST[0].filename:
        raise AuditError(f"wrong source filename: {path.name!r}")
    if not path.is_file():
        raise AuditError(f"source workbook is missing: {path}")
    stat = path.stat()
    observed_hash = _sha256_file(path).lower()
    result = {
        "path": str(actual),
        "filename": path.name,
        "size_bytes": int(stat.st_size),
        "mtime_ns": int(stat.st_mtime_ns),
        "sha256": observed_hash,
        "expected_size_bytes": EXPECTED_SOURCE_SIZE,
        "expected_sha256": EXPECTED_SOURCE_SHA256,
        "path_status": "PASS",
        "size_status": "PASS" if stat.st_size == EXPECTED_SOURCE_SIZE else "FAIL",
        "manifest_hash_status": "PASS" if observed_hash == EXPECTED_SOURCE_SHA256 else "FAIL",
    }
    if stat.st_size != EXPECTED_SOURCE_SIZE or observed_hash != EXPECTED_SOURCE_SHA256:
        raise AuditError(f"approved workbook identity mismatch: {result}")
    return result


def _utf16(value: Optional[str]) -> Optional[bytes]:
    if value is None:
        return None
    return value.encode("utf-16-le", errors="surrogatepass")


def _decode_utf16(value: Optional[bytes]) -> Optional[str]:
    if value is None:
        return None
    return value.decode("utf-16-le", errors="surrogatepass")


def _safe(value: Any) -> Any:
    if isinstance(value, bytes):
        return value.hex()
    if isinstance(value, (date, datetime)):
        return value.isoformat()
    if isinstance(value, Counter):
        return dict(value)
    if isinstance(value, Mapping):
        return {str(k): _safe(v) for k, v in value.items()}
    if isinstance(value, (tuple, list)):
        return [_safe(v) for v in value]
    return value


def _write_json(path: Path, value: Mapping[str, Any]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(
        json.dumps(_safe(value), ensure_ascii=False, indent=2, sort_keys=True, default=str)
        + "\n",
        encoding="utf-8",
        newline="\n",
    )


def _write_summary(path: Path, report: Mapping[str, Any]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    status = report.get("overall_status", "NOT_EXECUTED")
    counts = report.get("comparison_counts", {})
    inventory = report.get("source_inventory_totals", {})
    identity_container = report.get("source_identity", {})
    identity = (
        identity_container.get("final")
        or identity_container.get("initial")
        or identity_container
        if isinstance(identity_container, Mapping)
        else {}
    )
    db = report.get("database_identity", {})
    lines = [
        "# BBSR Stage 07 — Excel-to-RAW Lossless Integrity Audit",
        "",
        f"Overall status: **{status}**",
        "",
        "This is a read-only forensic audit. It does not prove historical database immutability; it proves only the values observed in this execution.",
        "",
        "## Identity",
        "",
        f"- Workbook: `{identity.get('path', EXPECTED_SOURCE_PATH)}`",
        f"- Size: `{identity.get('size_bytes')}` bytes (expected `{EXPECTED_SOURCE_SIZE}`)",
        f"- SHA-256: `{identity.get('sha256')}`",
        f"- `ctl.SourceFiles` identity: `{db.get('status', 'NOT_EXECUTED')}`",
        "",
        "## Exact comparison totals",
        "",
        f"- Retained rows compared: `{counts.get('rows_compared', 0)}`",
        f"- Data rows: `{inventory.get('observed_data_rows', 0)}`",
        f"- Distinct tabular field positions: `{inventory.get('observed_tabular_field_positions', 0)}`",
        f"- Source worksheet positions compared: `{counts.get('cell_positions_compared', 0)}`",
        f"- RAW storage positions compared (including outside-width NULL checks): `{counts.get('raw_storage_cell_positions_compared', 0)}`",
        f"- Reader-to-RAW exact cell mismatches: `{counts.get('reader_to_raw_mismatch_count', 0)}`",
        f"- OOXML-to-reader logical mismatches: `{counts.get('ooxml_reader_logical_mismatch_count', 0)}`",
        f"- OOXML lexical differences: `{counts.get('ooxml_lexical_difference_count', 0)}`",
        f"- Unexplained/lossy conversions: `{counts.get('unexplained_lossy_conversion_count', 0)}`",
        "",
        "## Verification statuses",
        "",
    ]
    for name, value in report.get("statuses", {}).items():
        lines.append(f"- {name}: `{value}`")
    lines += [
        "",
        "## Representation review",
        "",
        "The JSON report contains the complete original cell-type breakdown, numeric lexemes, date/format details, Unicode code points for discrepancies, row-hash proof, presence-mask proof, and every recorded mismatch coordinate.",
        "",
        "## Safety",
        "",
        "No workbook or database write/import operation was executed. Only the two standalone report files were written.",
        "",
    ]
    if report.get("error") or report.get("failure"):
        failure = report.get("failure", {})
        lines.extend(
            [
                "## Execution failure",
                "",
                f"- Type: `{report.get('error_type') or failure.get('type', 'UNKNOWN')}`",
                f"- Reason: `{report.get('error') or failure.get('message', 'unknown')}`",
                "",
            ]
        )
    validation = report.get("validation_evidence", {})
    lines.extend(
        [
            "## Stage 09 test evidence",
            "",
            f"- Validation report: `{validation.get('path', 'NOT_AVAILABLE')}`",
            f"- Negative tests: `{validation.get('negative_tests', {}).get('test_count', 'NOT_AVAILABLE')}`",
            f"- Regression tests: `{validation.get('regression_tests', {}).get('test_count', 'NOT_AVAILABLE')}`",
            f"- Test status: `{validation.get('status', 'NOT_AVAILABLE')}`",
            "",
        ]
    )
    path.write_text("\n".join(lines), encoding="utf-8", newline="\n")


def _load_validation_evidence(path: Path) -> Dict[str, Any]:
    if not path.is_file():
        return {"path": str(path), "status": "NOT_AVAILABLE"}
    try:
        evidence = json.loads(path.read_text(encoding="utf-8"))
    except Exception as exc:
        return {"path": str(path), "status": "UNVERIFIED", "error": str(exc)}
    if not isinstance(evidence, dict):
        return {"path": str(path), "status": "UNVERIFIED", "error": "validation evidence is not an object"}
    return {"path": str(path), **evidence}


@dataclass(frozen=True)
class _Sheet:
    name: str
    ordinal: int
    path: str
    state: str


@dataclass(frozen=True)
class _IndependentCell:
    row_number: int
    column_number: int
    coordinate: str
    raw_type: str
    raw_type_attribute: Optional[str]
    raw_value_lexeme: Optional[str]
    decoded_text: Optional[str]
    logical_value: Optional[str]
    kind: str
    formula: Optional[str]
    formula_present: bool
    cached_value_present: bool
    style_id: Optional[int]
    number_format_id: Optional[int]
    number_format_code: Optional[str]
    date_like: bool
    has_time: bool
    present: bool


@dataclass(frozen=True)
class _IndependentRow:
    row_number: int
    cells: Tuple[_IndependentCell, ...]
    physical: bool


class _IndependentStyles:
    _BUILTIN_DATE_IDS = set(range(14, 23)) | set(range(27, 37))

    def __init__(self, archive: zipfile.ZipFile) -> None:
        self._styles: Dict[int, Tuple[Optional[int], Optional[str], bool, bool]] = {}
        if "xl/styles.xml" not in archive.namelist():
            return
        with archive.open("xl/styles.xml", "r") as stream:
            root = ET.parse(stream).getroot()
        custom_formats: Dict[int, str] = {}
        for node in root.iter():
            if _local_name(node.tag) == "numFmt":
                try:
                    custom_formats[int(node.attrib["numFmtId"])] = node.attrib["formatCode"]
                except (KeyError, ValueError):
                    continue
        cell_xfs = next(
            (node for node in root if _local_name(node.tag) == "cellXfs"), None
        )
        if cell_xfs is None:
            return
        for style_id, xf in enumerate(list(cell_xfs)):
            if _local_name(xf.tag) != "xf":
                continue
            try:
                number_format_id = int(xf.attrib.get("numFmtId", "0"))
            except ValueError:
                number_format_id = 0
            format_code = custom_formats.get(number_format_id)
            if format_code is None and number_format_id in self._BUILTIN_DATE_IDS:
                format_code = f"builtin:{number_format_id}"
            is_date = number_format_id in self._BUILTIN_DATE_IDS or self._looks_like_date(
                format_code or ""
            )
            stripped = self._strip_format_literals(format_code or "")
            has_time = number_format_id in {18, 19, 20, 21, 22} or bool(
                re.search(r"[hHsS]", stripped)
            )
            self._styles[style_id] = (number_format_id, format_code, is_date, has_time)

    @staticmethod
    def _strip_format_literals(format_code: str) -> str:
        value = re.sub(r'"[^"]*"', "", format_code)
        return re.sub(r"\[[^\]]*\]", "", value)

    @classmethod
    def _looks_like_date(cls, format_code: str) -> bool:
        stripped = cls._strip_format_literals(format_code)
        return bool(re.search(r"[dDyY]", stripped)) or bool(
            re.search(r"[hHsS]", stripped) and re.search(r"[mM]", stripped)
        )

    def properties(self, style_text: Optional[str]) -> Tuple[Optional[int], Optional[str], bool, bool]:
        if style_text is None:
            return None, None, False, False
        try:
            style_id = int(style_text)
        except ValueError:
            return None, None, False, False
        number_format_id, code, is_date, has_time = self._styles.get(
            style_id, (0, None, False, False)
        )
        return number_format_id, code, is_date, has_time


def _column_number(coordinate: str) -> Tuple[int, int]:
    match = re.fullmatch(r"([A-Za-z]+)([1-9][0-9]*)", coordinate)
    if not match:
        raise AuditError(f"invalid OOXML coordinate: {coordinate!r}")
    letters, row_text = match.groups()
    column = 0
    for letter in letters.upper():
        column = column * 26 + ord(letter) - ord("A") + 1
    return int(row_text), column


def _decode_text(element: Optional[ET.Element]) -> str:
    if element is None:
        return ""
    return "".join(child.text or "" for child in element.iter() if _local_name(child.tag) == "t")


def _load_shared_strings(archive: zipfile.ZipFile) -> List[str]:
    if "xl/sharedStrings.xml" not in archive.namelist():
        return []
    values: List[str] = []
    with archive.open("xl/sharedStrings.xml", "r") as stream:
        for event, element in ET.iterparse(stream, events=("end",)):
            if event == "end" and _local_name(element.tag) == "si":
                values.append(_decode_text(element))
                element.clear()
    return values


def _normalize_iso_date(text: str) -> Tuple[str, str]:
    if "T" in text or "t" in text:
        if re.search(r"(?:Z|[+-][0-9]{2}:[0-9]{2})$", text):
            raise AuditError(f"timezone-bearing OOXML date is unsupported: {text!r}")
        parsed = datetime.fromisoformat(text)
        return "datetime", parsed.isoformat(timespec="microseconds").rstrip("0").rstrip(".")
    parsed = date.fromisoformat(text)
    return "date", parsed.isoformat()


def _normalize_excel_serial(text: str, *, date_1904: bool, has_time: bool) -> Tuple[str, str, bool]:
    try:
        serial = Decimal(text)
    except InvalidOperation as exc:
        raise AuditError(f"invalid OOXML date serial: {text!r}") from exc
    if not serial.is_finite() or serial < 0:
        raise AuditError(f"invalid OOXML date serial: {text!r}")
    whole = int(serial.to_integral_value(rounding=ROUND_FLOOR))
    fraction = serial - Decimal(whole)
    if not date_1904 and whole == 60:
        raise AuditError("Excel 1900 serial 60 is the invalid leap-day value")
    base = date(1904, 1, 1) if date_1904 else date(1899, 12, 31)
    adjustment = 0 if date_1904 or whole < 60 else -1
    calendar_date = base + timedelta(days=whole + adjustment)
    if not has_time and fraction == 0:
        return "date", calendar_date.isoformat(), True
    microseconds_decimal = fraction * Decimal(86_400_000_000)
    microseconds = int(microseconds_decimal.to_integral_value(rounding=ROUND_HALF_EVEN))
    exact_microseconds = microseconds_decimal == Decimal(microseconds)
    if microseconds >= 86_400_000_000:
        calendar_date += timedelta(days=1)
        microseconds -= 86_400_000_000
    parsed = datetime.combine(calendar_date, datetime.min.time()) + timedelta(
        microseconds=microseconds
    )
    value = parsed.isoformat(timespec="microseconds").rstrip("0").rstrip(".")
    return "datetime", value, exact_microseconds


def _parse_cell(
    element: ET.Element,
    *,
    shared_strings: Sequence[str],
    styles: _IndependentStyles,
    date_1904: bool,
) -> _IndependentCell:
    coordinate = element.attrib.get("r")
    if coordinate is None:
        raise AuditError("OOXML cell is missing its coordinate")
    row_number, column_number = _column_number(coordinate)
    raw_type_attribute = element.attrib.get("t")
    raw_type = raw_type_attribute or "n"
    raw_value_element = next(
        (child for child in element if _local_name(child.tag) == "v"), None
    )
    inline_element = next(
        (child for child in element if _local_name(child.tag) == "is"), None
    )
    formula_element = next(
        (child for child in element if _local_name(child.tag) == "f"), None
    )
    formula_present = formula_element is not None
    formula = formula_element.text if formula_element is not None else None
    raw_value = raw_value_element.text if raw_value_element is not None else None
    cached_value_present = raw_value_element is not None or inline_element is not None
    style_id: Optional[int]
    try:
        style_id = int(element.attrib["s"]) if "s" in element.attrib else None
    except ValueError:
        style_id = None
    number_format_id, number_format_code, date_like, has_time = styles.properties(
        element.attrib.get("s")
    )
    decoded_text: Optional[str] = None
    logical_value: Optional[str] = None
    kind = "missing"
    if raw_type == "inlineStr":
        decoded_text = _decode_text(inline_element)
        logical_value = decoded_text
        kind = "blank" if logical_value == "" else "text"
    elif raw_type == "s":
        if raw_value is None:
            raise AuditError(f"shared-string cell {coordinate} has no index")
        try:
            shared_index = int(raw_value)
            decoded_text = shared_strings[shared_index]
        except (ValueError, IndexError) as exc:
            raise AuditError(f"invalid shared-string index at {coordinate}: {raw_value!r}") from exc
        logical_value = decoded_text
        kind = "blank" if logical_value == "" else "text"
    elif raw_type == "str":
        decoded_text = raw_value if raw_value is not None else _decode_text(inline_element)
        logical_value = decoded_text if decoded_text is not None else ""
        kind = "blank" if logical_value == "" else "text"
    elif raw_type == "b":
        if raw_value not in {"0", "1"}:
            raise AuditError(f"invalid boolean cell {coordinate}: {raw_value!r}")
        logical_value = "TRUE" if raw_value == "1" else "FALSE"
        kind = "boolean"
    elif raw_type == "e":
        if raw_value is None:
            raise AuditError(f"error cell {coordinate} has no marker")
        logical_value = raw_value
        kind = "error"
    elif raw_type == "d":
        if raw_value is None:
            raise AuditError(f"date cell {coordinate} has no value")
        kind, logical_value = _normalize_iso_date(raw_value)
    elif raw_value is not None:
        if date_like:
            kind, logical_value, _ = _normalize_excel_serial(
                raw_value, date_1904=date_1904, has_time=has_time
            )
        else:
            logical_value = raw_value
            kind = "number"
    elif formula_present:
        raise AuditError(f"formula at {coordinate} has no cached value")
    else:
        logical_value = None
        kind = "missing"
    if formula_present:
        if not formula:
            raise AuditError(f"formula at {coordinate} has no XML expression")
        kind = "formula"
    return _IndependentCell(
        row_number=row_number,
        column_number=column_number,
        coordinate=coordinate,
        raw_type=raw_type,
        raw_type_attribute=raw_type_attribute,
        raw_value_lexeme=raw_value,
        decoded_text=decoded_text,
        logical_value=logical_value,
        kind=kind,
        formula=formula,
        formula_present=formula_present,
        cached_value_present=cached_value_present,
        style_id=style_id,
        number_format_id=number_format_id,
        number_format_code=number_format_code,
        date_like=date_like,
        has_time=has_time,
        present=kind != "missing",
    )


class _IndependentWorkbook:
    def __init__(self, path: Path) -> None:
        self.path = path
        self.archive: Optional[zipfile.ZipFile] = None
        self.sheets: Tuple[_Sheet, ...] = ()
        self.shared_strings: List[str] = []
        self.styles: Optional[_IndependentStyles] = None
        self.date_1904 = False

    def __enter__(self) -> "_IndependentWorkbook":
        self.archive = zipfile.ZipFile(self.path, "r")
        try:
            self._read_metadata()
            self.styles = _IndependentStyles(self.archive)
            self.shared_strings = _load_shared_strings(self.archive)
            return self
        except Exception:
            self.__exit__(None, None, None)
            raise

    def __exit__(self, exc_type: Any, exc_value: Any, traceback: Any) -> None:
        if self.archive is not None:
            self.archive.close()
            self.archive = None

    def _read_metadata(self) -> None:
        assert self.archive is not None
        relationships: Dict[str, str] = {}
        with self.archive.open("xl/_rels/workbook.xml.rels", "r") as stream:
            rel_root = ET.parse(stream).getroot()
        for relation in rel_root:
            if _local_name(relation.tag) != "Relationship":
                continue
            relation_id = relation.attrib.get("Id")
            target = relation.attrib.get("Target")
            if relation_id is None or target is None:
                continue
            if target.startswith("/"):
                path = target.lstrip("/")
            else:
                path = str(Path("xl") / target).replace("\\", "/")
            relationships[relation_id] = path
        with self.archive.open("xl/workbook.xml", "r") as stream:
            root = ET.parse(stream).getroot()
        workbook_properties = next(
            (node for node in root.iter() if _local_name(node.tag) == "workbookPr"), None
        )
        if workbook_properties is not None:
            self.date_1904 = workbook_properties.attrib.get("date1904", "0").lower() in {
                "1",
                "true",
                "yes",
            }
        sheets: List[_Sheet] = []
        for ordinal, sheet in enumerate(
            (node for node in root.iter() if _local_name(node.tag) == "sheet"), start=1
        ):
            relation_id = next(
                (value for key, value in sheet.attrib.items() if _local_name(key) == "id"), None
            )
            name = sheet.attrib.get("name")
            if name is None or relation_id not in relationships:
                raise AuditError("workbook sheet lacks a name or relationship")
            sheets.append(
                _Sheet(
                    name=name,
                    ordinal=ordinal,
                    path=relationships[relation_id],
                    state=sheet.attrib.get("state", "visible"),
                )
            )
        self.sheets = tuple(sheets)

    def iter_rows(self, sheet: _Sheet) -> Iterator[_IndependentRow]:
        assert self.archive is not None and self.styles is not None
        previous_row: Optional[int] = None
        current_row_number: Optional[int] = None
        current_cells: List[_IndependentCell] = []
        with self.archive.open(sheet.path, "r") as stream:
            for event, element in ET.iterparse(stream, events=("start", "end")):
                name = _local_name(element.tag)
                if event == "start" and name == "row":
                    row_text = element.attrib.get("r")
                    if row_text is None:
                        current_row_number = (previous_row or 0) + 1
                    else:
                        try:
                            current_row_number = int(row_text)
                        except ValueError as exc:
                            raise AuditError(f"invalid worksheet row number: {row_text!r}") from exc
                    current_cells = []
                elif event == "end" and name == "c":
                    if current_row_number is None:
                        raise AuditError("cell appeared outside worksheet row")
                    cell = _parse_cell(
                        element,
                        shared_strings=self.shared_strings,
                        styles=self.styles,
                        date_1904=self.date_1904,
                    )
                    if cell.row_number != current_row_number:
                        raise AuditError(
                            f"cell {cell.coordinate} row disagrees with row {current_row_number}"
                        )
                    if any(existing.column_number == cell.column_number for existing in current_cells):
                        raise AuditError(f"duplicate source coordinate: {sheet.name}!{cell.coordinate}")
                    current_cells.append(cell)
                    element.clear()
                elif event == "end" and name == "row":
                    if current_row_number is None:
                        raise AuditError("worksheet row closed without a row number")
                    if previous_row is not None and current_row_number <= previous_row:
                        raise AuditError(f"worksheet rows are not strictly increasing: {current_row_number}")
                    for gap in range((previous_row or current_row_number) + 1, current_row_number):
                        yield _IndependentRow(gap, (), False)
                    yield _IndependentRow(
                        current_row_number,
                        tuple(sorted(current_cells, key=lambda item: item.column_number)),
                        True,
                    )
                    previous_row = current_row_number
                    current_row_number = None
                    current_cells = []
                    element.clear()


def _classify_bbsr_row(sheet_name: str, row_number: int, cells: Sequence[Cell]) -> str:
    nonblank = [cell.value for cell in cells if cell.present and cell.value not in (None, "")]
    if not nonblank:
        return "Blank"
    if sheet_name == "Nutzungshinweise":
        return "Metadata"
    if row_number == 1:
        return "Header"
    if row_number == 2:
        return "Metadata"
    return "Data"


def _independent_cells(row: _IndependentRow, width: int) -> Tuple[Cell, ...]:
    by_column = {
        cell.column_number: Cell(
            cell.row_number,
            cell.column_number,
            cell.kind,
            cell.logical_value,
            cell.formula,
            cell.present,
        )
        for cell in row.cells
        if cell.column_number <= width
    }
    return tuple(
        by_column.get(
            column,
            Cell(row.row_number, column, "missing", None, None, present=False),
        )
        for column in range(1, width + 1)
    )


def _presence_mask(cells: Sequence[Cell], width: int) -> bytes:
    mask = bytearray((width + 7) // 8)
    for cell in cells:
        if cell.present:
            index = cell.column_number - 1
            mask[index // 8] |= 1 << (index % 8)
    return bytes(mask)


def _independent_row_hash(
    *,
    source_system: str,
    worksheet_name: str,
    worksheet_ordinal: int,
    source_row_number: int,
    row_kind: str,
    width: int,
    cells: Sequence[Cell],
) -> bytes:
    payload = {
        "cells": [
            {"formula": cell.formula, "kind": cell.kind, "value": cell.value}
            for cell in cells
        ],
        "row_kind": row_kind,
        "source_system": source_system,
        "width": width,
        "worksheet_name": worksheet_name,
        "worksheet_ordinal": worksheet_ordinal,
        "source_row_number": source_row_number,
    }
    encoded = json.dumps(
        payload, ensure_ascii=False, sort_keys=True, separators=(",", ":")
    ).encode("utf-8")
    return hashlib.sha256(encoded).digest()


class _RawPayloadIterator:
    def __init__(self, adapter: Any, source_file_id: int, worksheet_id: int, batch_size: int) -> None:
        self.adapter = adapter
        self.source_file_id = source_file_id
        self.worksheet_id = worksheet_id
        self.batch_size = batch_size
        self.last_row = 0
        self.buffer: Deque[Mapping[str, Any]] = deque()
        self.finished = False

    def _fetch(self) -> None:
        if self.finished:
            return
        binary_columns = []
        for column in BBSR_RAW_COLUMNS:
            binary_columns.append(
                f"CONVERT(varbinary(max), r.{column}) AS __bin_{column}"
            )
            binary_columns.append(f"DATALENGTH(r.{column}) AS __len_{column}")
        sql = f"""
SELECT TOP {self.batch_size}
       r.SourceFileId, r.SourceWorksheetId, r.SourceIdentifier,
       CONVERT(varbinary(max), r.SourceIdentifier) AS __identifier_bin,
       r.ReferenceDate, r.WorksheetName,
       CONVERT(varbinary(max), r.WorksheetName) AS __worksheet_bin,
       r.SourceColumnCount, r.SourceRowNumber, r.SourceRowKind,
       r.SourceColumnPresenceMask, r.SourceRowSha256,
       {', '.join(binary_columns)}
FROM raw.BbsrRows AS r
WHERE r.SourceFileId = ?
  AND r.SourceWorksheetId = ?
  AND r.SourceRowNumber > ?
ORDER BY r.SourceRowNumber;
"""
        rows = self.adapter.execute(
            SqlCommand(
                "stage07_raw_payload_chunk",
                sql,
                (self.source_file_id, self.worksheet_id, self.last_row),
            )
        )
        if not rows:
            self.finished = True
            return
        observed_numbers = [int(row["SourceRowNumber"]) for row in rows]
        if observed_numbers != sorted(observed_numbers) or any(
            number <= self.last_row for number in observed_numbers
        ):
            raise AuditError(
                f"RAW payload chunk is not strictly increasing for worksheet {self.worksheet_id}"
            )
        self.last_row = observed_numbers[-1]
        self.buffer.extend(rows)

    def pop(self) -> Optional[Mapping[str, Any]]:
        if not self.buffer:
            self._fetch()
        if not self.buffer:
            return None
        return self.buffer.popleft()


def _query(adapter: Any, name: str, sql: str, parameters: Sequence[Any] = ()) -> Tuple[Mapping[str, Any], ...]:
    return tuple(adapter.execute(SqlCommand(name, sql, tuple(parameters))))


def _database_identity(adapter: Any) -> Dict[str, Any]:
    source_rows = _query(
        adapter,
        "stage07_source_file_identity",
        """
SELECT SourceFileId, SourceSystemCode, SourceFileName, SourceFileSizeBytes,
       SourceFileSha256, SourceFileLastWriteUtc, SourceVersionNote,
       CONVERT(varbinary(max), SourceFileSha256) AS __sha_bin
FROM ctl.SourceFiles
WHERE SourceFileId = ?;
""",
        (EXPECTED_SOURCE_FILE_ID,),
    )
    if len(source_rows) != 1:
        raise AuditError(
            f"expected exactly one ctl.SourceFiles row for SourceFileId={EXPECTED_SOURCE_FILE_ID}, got {len(source_rows)}"
        )
    row = source_rows[0]
    registered_hash = bytes(row.get("__sha_bin") or b"").hex().lower()
    checks = {
        "source_file_id": int(row.get("SourceFileId") or 0),
        "source_system_code": row.get("SourceSystemCode"),
        "source_file_name": row.get("SourceFileName"),
        "source_file_size_bytes": row.get("SourceFileSizeBytes"),
        "source_file_sha256": registered_hash,
        "source_file_last_write_utc": row.get("SourceFileLastWriteUtc"),
        "source_version_note": row.get("SourceVersionNote"),
    }
    source_file_hash_rows = _query(
        adapter,
        "stage07_source_file_hash_ledger",
        """
SELECT SourceFileHashId, HashAlgorithm, HashValue, IsVerified,
       HashCapturedUtc, HashSource, VerificationNote,
       CONVERT(varbinary(max), HashValue) AS __hash_bin
FROM ctl.SourceFileHashes
WHERE SourceFileId = ?
ORDER BY SourceFileHashId;
""",
        (EXPECTED_SOURCE_FILE_ID,),
    )
    ledger = []
    for item in source_file_hash_rows:
        ledger.append(
            {
                "SourceFileHashId": item.get("SourceFileHashId"),
                "HashAlgorithm": item.get("HashAlgorithm"),
                "HashValue": bytes(item.get("__hash_bin") or b"").hex().lower(),
                "IsVerified": item.get("IsVerified"),
                "HashCapturedUtc": item.get("HashCapturedUtc"),
                "HashSource": item.get("HashSource"),
                "VerificationNote": item.get("VerificationNote"),
            }
        )
    checks["hash_ledger"] = ledger
    checks["status"] = (
        "PASS"
        if checks["source_file_id"] == EXPECTED_SOURCE_FILE_ID
        and checks["source_system_code"] == "BBSR"
        and checks["source_file_name"] == BBSR_APPROVED_MANIFEST[0].filename
        and int(checks["source_file_size_bytes"] or -1) == EXPECTED_SOURCE_SIZE
        and registered_hash == EXPECTED_SOURCE_SHA256
        else "FAIL"
    )
    if checks["status"] != "PASS":
        raise AuditError(f"ctl.SourceFiles identity mismatch: {checks}")
    if any(
        item["HashAlgorithm"] != "SHA-256" or item["HashValue"] != EXPECTED_SOURCE_SHA256
        for item in ledger
    ):
        raise AuditError("ctl.SourceFileHashes contains a non-matching BBSR hash observation")
    return checks


def _worksheet_catalog(adapter: Any) -> Tuple[Dict[int, Mapping[str, Any]], Dict[str, Any]]:
    rows = _query(
        adapter,
        "stage07_source_worksheet_catalog",
        """
SELECT SourceWorksheetId, SourceFileId, WorksheetName, WorksheetOrdinal,
       WorksheetKind, ReferenceDate, HeaderRowNumber, FirstUsedRowNumber,
       LastUsedRowNumber, ReportedRowCount, HasFormulaCells, MetadataNotes
FROM ctl.SourceWorksheets
WHERE SourceFileId = ?
ORDER BY WorksheetOrdinal, SourceWorksheetId;
""",
        (EXPECTED_SOURCE_FILE_ID,),
    )
    expected_names = tuple(BBSR_APPROVED_MANIFEST[0].worksheets)
    by_id = {int(row["SourceWorksheetId"]): row for row in rows}
    checks: Dict[str, Any] = {
        "row_count": len(rows),
        "expected_row_count": len(expected_names),
        "worksheet_rows": [],
        "status": "PASS",
    }
    if len(rows) != len(expected_names):
        checks["status"] = "FAIL"
    for ordinal, expected_name in enumerate(expected_names, start=1):
        matches = [row for row in rows if int(row["WorksheetOrdinal"]) == ordinal]
        if len(matches) != 1:
            checks["status"] = "FAIL"
            checks["worksheet_rows"].append(
                {"ordinal": ordinal, "expected_name": expected_name, "matches": len(matches)}
            )
            continue
        row = matches[0]
        actual_name = row["WorksheetName"]
        expected_kind = "Metadata" if expected_name == "Nutzungshinweise" else "Data"
        expected_reference = date(2025, 12, 31) if expected_name == "Nutzungshinweise" else None
        expected_rows = BBSR_WORKSHEET_ROW_COUNTS[expected_name]
        expected_header = None if expected_name == "Nutzungshinweise" else 1
        expected_first = 1
        expected_last = expected_rows
        row_checks = {
            "source_worksheet_id": int(row["SourceWorksheetId"]),
            "expected_ordinal": ordinal,
            "actual_ordinal": int(row["WorksheetOrdinal"]),
            "expected_name": expected_name,
            "actual_name": actual_name,
            "expected_kind": expected_kind,
            "actual_kind": row["WorksheetKind"],
            "expected_reference_date": expected_reference,
            "actual_reference_date": row["ReferenceDate"],
            "expected_header_row": expected_header,
            "actual_header_row": row["HeaderRowNumber"],
            "expected_first_row": expected_first,
            "actual_first_row": row["FirstUsedRowNumber"],
            "expected_last_row": expected_last,
            "actual_last_row": row["LastUsedRowNumber"],
            "expected_reported_rows": expected_rows,
            "actual_reported_rows": row["ReportedRowCount"],
        }
        row_checks["status"] = (
            "PASS"
            if row_checks["actual_ordinal"] == ordinal
            and actual_name == expected_name
            and row_checks["actual_kind"] == expected_kind
            and row_checks["actual_reference_date"] == expected_reference
            and row_checks["actual_header_row"] == expected_header
            and row_checks["actual_first_row"] == expected_first
            and row_checks["actual_last_row"] == expected_last
            and int(row_checks["actual_reported_rows"] or -1) == expected_rows
            else "FAIL"
        )
        if row_checks["status"] != "PASS":
            checks["status"] = "FAIL"
        checks["worksheet_rows"].append(row_checks)
    if checks["status"] != "PASS":
        raise AuditError(f"ctl.SourceWorksheets catalog mismatch: {checks}")
    return by_id, checks


def _raw_coordinate_inventory(adapter: Any) -> Dict[str, Any]:
    rows = _query(
        adapter,
        "stage07_raw_coordinate_inventory",
        """
SELECT SourceWorksheetId, SourceRowNumber, WorksheetName, SourceIdentifier,
       SourceColumnCount, SourceRowKind, ReferenceDate
FROM raw.BbsrRows
WHERE SourceFileId = ?
ORDER BY SourceWorksheetId, SourceRowNumber, BbsrRowId;
""",
        (EXPECTED_SOURCE_FILE_ID,),
    )
    counts: Counter[Tuple[int, int]] = Counter(
        (int(row["SourceWorksheetId"]), int(row["SourceRowNumber"])) for row in rows
    )
    return {
        "rows": rows,
        "count": len(rows),
        "duplicate_coordinates": [
            {"source_worksheet_id": key[0], "source_row_number": key[1], "occurrences": count}
            for key, count in sorted(counts.items())
            if count > 1
        ],
    }


def _coordinate_text(worksheet: str, row_number: int, column_number: Optional[int] = None) -> str:
    if column_number is None:
        return f"{worksheet}!row={row_number}"
    number = column_number
    letters = ""
    while number:
        number, remainder = divmod(number - 1, 26)
        letters = chr(ord("A") + remainder) + letters
    return f"{worksheet}!{letters}{row_number}"


def _append_mismatch(
    mismatches: List[Dict[str, Any]],
    *,
    category: str,
    worksheet: str,
    row_number: Optional[int] = None,
    column_number: Optional[int] = None,
    expected: Any = None,
    actual: Any = None,
    detail: Optional[Mapping[str, Any]] = None,
) -> None:
    entry: Dict[str, Any] = {
        "category": category,
        "worksheet": worksheet,
        "coordinate": (
            _coordinate_text(worksheet, row_number, column_number)
            if row_number is not None
            else worksheet
        ),
        "expected": expected,
        "actual": actual,
    }
    if detail:
        entry["detail"] = dict(detail)
    mismatches.append(entry)


def _codepoints(value: Optional[str]) -> Optional[List[int]]:
    if value is None:
        return None
    return [ord(char) for char in value]


def _compare_cell_representation(
    *,
    independent: _IndependentCell,
    reader_cell: Cell,
    worksheet: str,
    row_number: int,
    column_number: int,
    counts: Dict[str, int],
    mismatches: List[Dict[str, Any]],
    representation: Dict[str, Any],
) -> None:
    if independent.present != reader_cell.present:
        counts["ooxml_reader_logical_mismatch_count"] += 1
        counts["missing_blank_discrepancy_count"] += 1
        _append_mismatch(
            mismatches,
            category="OOXML_READER_PRESENCE",
            worksheet=worksheet,
            row_number=row_number,
            column_number=column_number,
            expected={"present": independent.present, "kind": independent.kind},
            actual={"present": reader_cell.present, "kind": reader_cell.kind},
        )
    if (
        independent.logical_value != reader_cell.value
        or independent.kind != reader_cell.kind
        or independent.formula != reader_cell.formula
    ):
        counts["ooxml_reader_logical_mismatch_count"] += 1
        if isinstance(independent.logical_value, str) and isinstance(reader_cell.value, str):
            counts["unicode_difference_count"] += 1
            if independent.logical_value.strip() == reader_cell.value.strip():
                counts["whitespace_difference_count"] += 1
        _append_mismatch(
            mismatches,
            category="OOXML_READER_LOGICAL_VALUE",
            worksheet=worksheet,
            row_number=row_number,
            column_number=column_number,
            expected={
                "value": independent.logical_value,
                "kind": independent.kind,
                "formula": independent.formula,
                "codepoints": _codepoints(independent.logical_value),
            },
            actual={
                "value": reader_cell.value,
                "kind": reader_cell.kind,
                "formula": reader_cell.formula,
                "codepoints": _codepoints(reader_cell.value),
            },
        )
        counts["unexplained_lossy_conversion_count"] += 1
    else:
        representation["ooxml_logical_exact_count"] += 1
        counts["ooxml_reader_logical_exact_count"] += 1

    if independent.raw_type in {"n"} and independent.raw_value_lexeme is not None:
        if independent.raw_value_lexeme != reader_cell.value:
            counts["ooxml_lexical_difference_count"] += 1
            representation["numeric_representation_difference_count"] += 1
            numeric_detail = {
                "original_cell_type": independent.raw_type,
                "stored_numeric_lexeme": independent.raw_value_lexeme,
                "reader_text": reader_cell.value,
                "number_format_id": independent.number_format_id,
                "number_format_code": independent.number_format_code,
                "date_like": independent.date_like,
            }
            if independent.date_like and independent.logical_value == reader_cell.value:
                representation["formatting_only_difference_count"] += 1
                numeric_detail["classification"] = "EXPECTED_DATE_SERIAL_NORMALIZATION"
                representation["numeric_differences"].append(
                    {"coordinate": _coordinate_text(worksheet, row_number, column_number), **numeric_detail}
                )
            else:
                counts["unexplained_lossy_conversion_count"] += 1
                numeric_detail["classification"] = "UNEXPLAINED_NUMERIC_LEXICAL_DIFFERENCE"
                representation["numeric_differences"].append(
                    {"coordinate": _coordinate_text(worksheet, row_number, column_number), **numeric_detail}
                )
                _append_mismatch(
                    mismatches,
                    category="OOXML_NUMERIC_LEXEME",
                    worksheet=worksheet,
                    row_number=row_number,
                    column_number=column_number,
                    expected=independent.raw_value_lexeme,
                    actual=reader_cell.value,
                    detail=numeric_detail,
                )
        else:
            representation["numeric_precision_survived_count"] += 1
    elif independent.raw_type == "b" and independent.raw_value_lexeme != reader_cell.value:
        counts["ooxml_lexical_difference_count"] += 1
        representation["formatting_only_difference_count"] += 1
        representation["boolean_representation_difference_count"] += 1
    elif independent.raw_type in {"s", "inlineStr", "str"}:
        if independent.decoded_text == reader_cell.value:
            representation["exact_stored_text_match_count"] += 1
        else:
            counts["ooxml_lexical_difference_count"] += 1
            counts["unexplained_lossy_conversion_count"] += 1
            if isinstance(independent.decoded_text, str) and isinstance(reader_cell.value, str):
                counts["unicode_difference_count"] += 1
                if independent.decoded_text.strip() == reader_cell.value.strip():
                    counts["whitespace_difference_count"] += 1
            _append_mismatch(
                mismatches,
                category="OOXML_STORED_TEXT",
                worksheet=worksheet,
                row_number=row_number,
                column_number=column_number,
                expected=independent.decoded_text,
                actual=reader_cell.value,
                detail={
                    "original_cell_type": independent.raw_type,
                    "expected_codepoints": _codepoints(independent.decoded_text),
                    "actual_codepoints": _codepoints(reader_cell.value),
                    "leading_trailing_whitespace_expected": (
                        independent.decoded_text != independent.decoded_text.strip()
                        if independent.decoded_text is not None
                        else False
                    ),
                },
            )
    elif independent.raw_type == "d" and independent.raw_value_lexeme != reader_cell.value:
        counts["ooxml_lexical_difference_count"] += 1
        if independent.logical_value == reader_cell.value:
            representation["formatting_only_difference_count"] += 1


def _expected_cell_for_column(independent_row: _IndependentRow, width: int, column: int) -> _IndependentCell:
    for cell in independent_row.cells:
        if cell.column_number == column:
            return cell
    return _IndependentCell(
        row_number=independent_row.row_number,
        column_number=column,
        coordinate=_coordinate_text("", independent_row.row_number, column).split("!", 1)[-1],
        raw_type="missing",
        raw_type_attribute=None,
        raw_value_lexeme=None,
        decoded_text=None,
        logical_value=None,
        kind="missing",
        formula=None,
        formula_present=False,
        cached_value_present=False,
        style_id=None,
        number_format_id=None,
        number_format_code=None,
        date_like=False,
        has_time=False,
        present=False,
    )


def _compare_sql_cell(
    *,
    raw_row: Mapping[str, Any],
    expected: Optional[str],
    worksheet: str,
    row_number: int,
    column_number: int,
    column_name: str,
    counts: Dict[str, int],
    mismatches: List[Dict[str, Any]],
) -> None:
    expected_bytes = _utf16(expected)
    actual_bytes_value = raw_row.get(f"__bin_{column_name}")
    actual_bytes = bytes(actual_bytes_value) if actual_bytes_value is not None else None
    actual_value = _decode_utf16(actual_bytes)
    counts["sql_binary_cell_comparisons"] += 1
    counts["sql_utf16_length_comparisons"] += 1
    expected_length = len(expected_bytes) if expected_bytes is not None else None
    observed_length = len(actual_bytes) if actual_bytes is not None else None
    sql_datalength = raw_row.get(f"__len_{column_name}")
    try:
        sql_datalength_value = int(sql_datalength) if sql_datalength is not None else None
    except (TypeError, ValueError):
        sql_datalength_value = -1
    if sql_datalength_value != observed_length or observed_length != expected_length:
        counts["sql_datalength_mismatch_count"] += 1
        _append_mismatch(
            mismatches,
            category="SQL_DATALENGTH_METADATA",
            worksheet=worksheet,
            row_number=row_number,
            column_number=column_number,
            expected={
                "expected_utf16_byte_length": expected_length,
                "observed_utf16_byte_length": observed_length,
            },
            actual={"sql_datalength": sql_datalength_value},
            detail={"column": column_name},
        )
    if expected_bytes == actual_bytes:
        counts["reader_to_raw_exact_cell_count"] += 1
        if expected is None:
            counts["reader_to_raw_exact_null_count"] += 1
        elif expected == "":
            counts["reader_to_raw_exact_empty_count"] += 1
        return
    counts["reader_to_raw_mismatch_count"] += 1
    if (expected is None and actual_bytes == b"") or (expected == "" and actual_bytes is None):
        counts["missing_blank_discrepancy_count"] += 1
    if expected is not None and actual_value is not None and expected != actual_value:
        counts["unicode_difference_count"] += 1
    _append_mismatch(
        mismatches,
        category="READER_TO_RAW_CELL",
        worksheet=worksheet,
        row_number=row_number,
        column_number=column_number,
        expected=expected,
        actual=actual_value,
        detail={
            "column": column_name,
            "expected_utf16le_hex": expected_bytes.hex() if expected_bytes is not None else None,
            "actual_utf16le_hex": actual_bytes.hex() if actual_bytes is not None else None,
            "expected_utf16_byte_length": len(expected_bytes) if expected_bytes is not None else None,
            "actual_utf16_byte_length": len(actual_bytes) if actual_bytes is not None else None,
            "sql_datalength": raw_row.get(f"__len_{column_name}"),
        },
    )


def _compare_row(
    *,
    independent_row: _IndependentRow,
    record: Any,
    raw_row: Optional[Mapping[str, Any]],
    sheet: _Sheet,
    worksheet_record: Mapping[str, Any],
    width: int,
    counts: Dict[str, int],
    representation: Dict[str, Any],
    mismatches: List[Dict[str, Any]],
) -> None:
    worksheet = sheet.name
    independent_cells = _independent_cells(independent_row, width)
    independent_kind = _classify_bbsr_row(worksheet, independent_row.row_number, independent_cells)
    independent_mask = _presence_mask(independent_cells, width)
    independent_hash = _independent_row_hash(
        source_system="BBSR",
        worksheet_name=worksheet,
        worksheet_ordinal=sheet.ordinal,
        source_row_number=independent_row.row_number,
        row_kind=independent_kind,
        width=width,
        cells=independent_cells,
    )
    counts["row_hash_comparisons"] += 1
    counts["presence_mask_comparisons"] += 1
    for unexpected in unexpected_source_cells_outside_width(
        independent_row,
        worksheet=worksheet,
        width=width,
    ):
        counts["outside_width_non_null_count"] += 1
        _append_mismatch(
            mismatches,
            category="SOURCE_CELL_OUTSIDE_WORKSHEET_WIDTH",
            worksheet=worksheet,
            row_number=independent_row.row_number,
            expected={"worksheet_width": width},
            actual=unexpected,
        )
    if independent_kind != record.reader_row_kind:
        counts["ooxml_reader_logical_mismatch_count"] += 1
        _append_mismatch(
            mismatches,
            category="OOXML_READER_ROW_KIND",
            worksheet=worksheet,
            row_number=independent_row.row_number,
            expected=independent_kind,
            actual=record.reader_row_kind,
        )
    if independent_mask != record.source_column_presence_mask:
        counts["presence_mask_mismatch_count"] += 1
        _append_mismatch(
            mismatches,
            category="INDEPENDENT_READER_PRESENCE_MASK",
            worksheet=worksheet,
            row_number=independent_row.row_number,
            expected=independent_mask.hex(),
            actual=record.source_column_presence_mask.hex(),
        )
    if independent_hash != record.source_row_sha256:
        counts["independent_reader_hash_mismatch_count"] += 1
        _append_mismatch(
            mismatches,
            category="INDEPENDENT_READER_ROW_HASH",
            worksheet=worksheet,
            row_number=independent_row.row_number,
            expected=independent_hash.hex(),
            actual=record.source_row_sha256.hex(),
        )
    if raw_row is None:
        counts["missing_raw_row_count"] += 1
        _append_mismatch(
            mismatches,
            category="MISSING_RAW_ROW",
            worksheet=worksheet,
            row_number=independent_row.row_number,
            expected=source_identifier("BBSR", sheet.ordinal, independent_row.row_number),
            actual=None,
        )
        return

    expected_identifier = source_identifier("BBSR", sheet.ordinal, independent_row.row_number)
    actual_identifier = _decode_utf16(bytes(raw_row.get("__identifier_bin") or b""))
    expected_worksheet_bytes = _utf16(worksheet)
    actual_worksheet_bytes = bytes(raw_row.get("__worksheet_bin") or b"")
    actual_worksheet = _decode_utf16(actual_worksheet_bytes)
    metadata_checks = {
        "SourceFileId": (EXPECTED_SOURCE_FILE_ID, int(raw_row.get("SourceFileId") or -1)),
        "SourceWorksheetId": (int(worksheet_record["SourceWorksheetId"]), int(raw_row.get("SourceWorksheetId") or -1)),
        "SourceIdentifier": (expected_identifier, actual_identifier),
        "SourceRowNumber": (independent_row.row_number, int(raw_row.get("SourceRowNumber") or -1)),
        "SourceRowKind": (record.source_row_kind, raw_row.get("SourceRowKind")),
        "SourceColumnCount": (width, int(raw_row.get("SourceColumnCount") or -1)),
        "WorksheetName": (worksheet, actual_worksheet),
        "ReferenceDate": (
            record.reference_date,
            raw_row.get("ReferenceDate"),
        ),
    }
    for field_name, (expected, actual) in metadata_checks.items():
        expected_value = expected.isoformat() if isinstance(expected, date) else expected
        actual_value = actual.isoformat() if isinstance(actual, date) else actual
        if expected_value != actual_value:
            counts["row_metadata_mismatch_count"] += 1
            _append_mismatch(
                mismatches,
                category="RAW_ROW_METADATA",
                worksheet=worksheet,
                row_number=independent_row.row_number,
                expected={field_name: expected_value},
                actual={field_name: actual_value},
            )
    actual_mask = bytes(raw_row.get("SourceColumnPresenceMask") or b"")
    actual_hash = bytes(raw_row.get("SourceRowSha256") or b"")
    if actual_mask != independent_mask:
        counts["presence_mask_mismatch_count"] += 1
        _append_mismatch(
            mismatches,
            category="RAW_PRESENCE_MASK",
            worksheet=worksheet,
            row_number=independent_row.row_number,
            expected=independent_mask.hex(),
            actual=actual_mask.hex(),
        )
    if actual_hash != independent_hash:
        counts["row_hash_mismatch_count"] += 1
        _append_mismatch(
            mismatches,
            category="RAW_ROW_HASH",
            worksheet=worksheet,
            row_number=independent_row.row_number,
            expected=independent_hash.hex(),
            actual=actual_hash.hex(),
        )
    for index, column_name in enumerate(BBSR_RAW_COLUMNS, start=1):
        expected_value = record.values[index - 1] if index <= width else None
        _compare_sql_cell(
            raw_row=raw_row,
            expected=expected_value,
            worksheet=worksheet,
            row_number=independent_row.row_number,
            column_number=index,
            column_name=column_name,
            counts=counts,
            mismatches=mismatches,
        )
        independent_cell = _expected_cell_for_column(independent_row, width, index)
        reader_cell = (
            record.cells[index - 1]
            if index <= width
            else Cell(independent_row.row_number, index, "missing", None, None, present=False)
        )
        if index <= width:
            _compare_cell_representation(
                independent=independent_cell,
                reader_cell=reader_cell,
                worksheet=worksheet,
                row_number=independent_row.row_number,
                column_number=index,
                counts=counts,
                mismatches=mismatches,
                representation=representation,
            )


def _new_counts() -> Dict[str, int]:
    return {
        "rows_compared": 0,
        "cell_positions_compared": 0,
        "raw_storage_cell_positions_compared": 0,
        "source_present_cell_count": 0,
        "source_missing_position_count": 0,
        "reader_to_raw_exact_cell_count": 0,
        "reader_to_raw_exact_null_count": 0,
        "reader_to_raw_exact_empty_count": 0,
        "reader_to_raw_mismatch_count": 0,
        "ooxml_reader_logical_exact_count": 0,
        "ooxml_reader_logical_mismatch_count": 0,
        "ooxml_lexical_difference_count": 0,
        "formatting_only_difference_count": 0,
        "numeric_representation_difference_count": 0,
        "unicode_difference_count": 0,
        "whitespace_difference_count": 0,
        "missing_blank_discrepancy_count": 0,
        "unexplained_lossy_conversion_count": 0,
        "row_hash_comparisons": 0,
        "row_hash_mismatch_count": 0,
        "independent_reader_hash_mismatch_count": 0,
        "presence_mask_comparisons": 0,
        "presence_mask_mismatch_count": 0,
        "row_metadata_mismatch_count": 0,
        "missing_raw_row_count": 0,
        "extra_raw_row_count": 0,
        "duplicate_raw_coordinate_count": 0,
        "outside_width_non_null_count": 0,
        "sql_binary_cell_comparisons": 0,
        "sql_utf16_length_comparisons": 0,
        "sql_datalength_mismatch_count": 0,
    }


def _new_representation() -> Dict[str, Any]:
    return {
        "exact_stored_text_match_count": 0,
        "ooxml_logical_exact_count": 0,
        "numeric_representation_difference_count": 0,
        "numeric_precision_survived_count": 0,
        "numeric_precision_lost_count": 0,
        "formatting_only_difference_count": 0,
        "boolean_representation_difference_count": 0,
        "numeric_differences": [],
    }


def _count_value(values: Mapping[str, Any], key: str) -> int:
    try:
        return int(values.get(key, 0) or 0)
    except (TypeError, ValueError):
        return -1


def evaluate_stage07_acceptance(
    counts: Mapping[str, Any],
    inventory: Mapping[str, Any],
    *,
    base_statuses: Optional[Mapping[str, str]] = None,
) -> Dict[str, Any]:
    """Evaluate Stage 07 gates from observed evidence, fail-closed.

    This is intentionally independent of the database adapter and workbook
    runner so the same acceptance logic can be exercised by isolated negative
    tests without changing production data or the approved workbook.
    """

    statuses: Dict[str, str] = dict(base_statuses or {})
    count_checks = {
        "retained_rows": (inventory.get("observed_retained_rows"), EXPECTED_RETAINED_ROWS),
        "data_rows": (inventory.get("observed_data_rows"), EXPECTED_DATA_ROWS),
        "populated_cells": (inventory.get("observed_populated_cells"), EXPECTED_POPULATED_CELLS),
        "worksheet_count": (inventory.get("observed_worksheet_count"), EXPECTED_WORKSHEET_COUNT),
        "tabular_field_positions": (
            inventory.get("observed_tabular_field_positions"),
            EXPECTED_TABULAR_FIELD_POSITIONS,
        ),
        "raw_physical_positions": (
            inventory.get("observed_raw_physical_positions"),
            EXPECTED_RAW_PHYSICAL_POSITIONS,
        ),
        "worksheet_local_positions": (
            inventory.get("observed_worksheet_local_positions"),
            EXPECTED_WORKSHEET_LOCAL_POSITIONS,
        ),
        "ooxml_cell_elements": (
            inventory.get("observed_ooxml_cell_elements"),
            EXPECTED_OOXML_CELL_ELEMENTS,
        ),
    }
    inventory_checks: Dict[str, Any] = {}
    for name, (actual, expected) in count_checks.items():
        status = "PASS" if actual == expected else "FAIL"
        inventory_checks[name] = {"expected": expected, "actual": actual, "status": status}

    expected_sheet_inventory = inventory.get("worksheet_inventory", {})
    inventory_checks["worksheet_specific_inventory"] = {
        "expected": expected_sheet_inventory.get("expected", {}),
        "actual": expected_sheet_inventory.get("actual", {}),
        "status": "PASS" if not expected_sheet_inventory.get("discrepancies") else "FAIL",
        "discrepancies": expected_sheet_inventory.get("discrepancies", []),
    }
    expected_row_kinds = inventory.get("row_kind_distribution", {})
    inventory_checks["row_kind_distribution"] = {
        "expected": expected_row_kinds.get("expected", {}),
        "actual": expected_row_kinds.get("actual", {}),
        "status": "PASS" if not expected_row_kinds.get("discrepancies") else "FAIL",
        "discrepancies": expected_row_kinds.get("discrepancies", []),
    }
    inventory_checks["source_inventory_discrepancies"] = {
        "expected": 0,
        "actual": len(inventory.get("discrepancies", [])),
        "status": "PASS" if not inventory.get("discrepancies") else "FAIL",
        "details": inventory.get("discrepancies", []),
    }
    statuses["source_inventory_counts"] = (
        "PASS"
        if all(item["status"] == "PASS" for item in inventory_checks.values())
        else "FAIL"
    )
    statuses["source_row_kind_distribution"] = inventory_checks["row_kind_distribution"]["status"]
    statuses["source_physical_inventory"] = (
        "PASS"
        if all(
            inventory_checks[name]["status"] == "PASS"
            for name in (
                "raw_physical_positions",
                "worksheet_local_positions",
                "ooxml_cell_elements",
            )
        )
        else "FAIL"
    )

    zero_count_gates = {
        "row_metadata_exactness": "row_metadata_mismatch_count",
        "outside_width_source_cells": "outside_width_non_null_count",
        "reader_to_raw_exact_cell_comparison": "reader_to_raw_mismatch_count",
        "sql_datalength_metadata": "sql_datalength_mismatch_count",
        "ooxml_to_reader_independent_cross_check": "ooxml_reader_logical_mismatch_count",
        "source_row_hash_verification": "row_hash_mismatch_count",
        "independent_reader_hash_verification": "independent_reader_hash_mismatch_count",
        "source_presence_mask_verification": "presence_mask_mismatch_count",
        "source_coordinate_verification": "missing_raw_row_count",
        "unexpected_source_representation_loss": "unexplained_lossy_conversion_count",
    }
    for status_name, count_name in zero_count_gates.items():
        statuses[status_name] = "PASS" if _count_value(counts, count_name) == 0 else "FAIL"
    statuses["source_coordinate_verification"] = (
        "PASS"
        if all(
            _count_value(counts, name) == 0
            for name in (
                "missing_raw_row_count",
                "extra_raw_row_count",
                "duplicate_raw_coordinate_count",
            )
        )
        else "FAIL"
    )
    # Representation differences caused only by formatting/lexical storage
    # remain visible for review, but do not become data-loss failures.
    statuses["representation_review"] = (
        "REVIEW_REQUIRED"
        if _count_value(counts, "formatting_only_difference_count") > 0
        or _count_value(counts, "ooxml_lexical_difference_count") > 0
        else "PASS"
    )

    mandatory_names = (
        "physical_workbook_identity_before_read",
        "physical_workbook_identity_after_read",
        "ctl.SourceFiles_identity",
        "ctl.SourceWorksheets_catalog",
        "worksheet_order_and_inventory",
        "source_inventory_counts",
        "source_row_kind_distribution",
        "source_physical_inventory",
        "row_metadata_exactness",
        "outside_width_source_cells",
        "reader_to_raw_exact_cell_comparison",
        "sql_datalength_metadata",
        "ooxml_to_reader_independent_cross_check",
        "source_row_hash_verification",
        "independent_reader_hash_verification",
        "source_presence_mask_verification",
        "source_coordinate_verification",
        "source_date_metadata_checks",
        "unexpected_source_representation_loss",
        "final_workbook_identity",
    )
    # Missing mandatory statuses are failures, never implicit passes.
    for name in mandatory_names:
        if statuses.get(name) != "PASS":
            statuses[name] = "FAIL" if name not in statuses else statuses[name]
    mandatory_failures = [name for name in mandatory_names if statuses.get(name) != "PASS"]
    return {
        "statuses": statuses,
        "inventory_checks": inventory_checks,
        "mandatory_statuses": list(mandatory_names),
        "mandatory_failures": mandatory_failures,
        "overall_status": "PASS" if not mandatory_failures else "FAIL",
    }


def unexpected_source_cells_outside_width(
    row: _IndependentRow,
    *,
    worksheet: str,
    width: int,
) -> List[Dict[str, Any]]:
    """Return populated OOXML cells outside the approved worksheet width."""

    result: List[Dict[str, Any]] = []
    for cell in row.cells:
        if cell.column_number <= width or not cell.present:
            continue
        result.append(
            {
                "worksheet": worksheet,
                "excel_coordinate": cell.coordinate,
                "original_ooxml_cell_type": cell.raw_type_attribute or cell.raw_type,
                "original_value": cell.logical_value,
                "raw_value_lexeme": cell.raw_value_lexeme,
                "expected_worksheet_width": width,
            }
        )
    return result


def _source_metadata_evidence(
    independent_rows: Mapping[str, List[Mapping[str, Any]]]
) -> List[Mapping[str, Any]]:
    evidence: List[Mapping[str, Any]] = []
    for worksheet, rows in independent_rows.items():
        for row in rows:
            text_values = [str(item.get("value")) for item in row.get("cells", []) if item.get("value") not in (None, "")]
            joined = " | ".join(text_values)
            if re.search(r"Gebietsstand|Stand\s+\d{2}\.\d{2}\.\d{4}", joined, flags=re.IGNORECASE):
                evidence.append({"worksheet": worksheet, "row": row["row"], "text": joined})
    return evidence


def _audit(
    *,
    source_path: Path,
    adapter: Any,
    batch_size: int,
    source_identity: Mapping[str, Any],
    database_identity: Mapping[str, Any],
    worksheet_catalog: Mapping[int, Mapping[str, Any]],
    worksheet_catalog_report: Mapping[str, Any],
) -> Dict[str, Any]:
    entry: ManifestEntry = BBSR_APPROVED_MANIFEST[0]
    scan = scan_workbook(source_path, entry)
    expected_sheet_names = tuple(entry.worksheets)
    if tuple(item.worksheet_name for item in scan.worksheets) != expected_sheet_names:
        raise AuditError("existing reader worksheet inventory differs from approved manifest")
    raw_inventory = _raw_coordinate_inventory(adapter)
    raw_rows_by_coord: Dict[Tuple[int, int], List[Mapping[str, Any]]] = {}
    for row in raw_inventory["rows"]:
        key = (int(row["SourceWorksheetId"]), int(row["SourceRowNumber"]))
        raw_rows_by_coord.setdefault(key, []).append(row)

    counts = _new_counts()
    representation = _new_representation()
    type_breakdown: Counter[str] = Counter()
    logical_kind_breakdown: Counter[str] = Counter()
    formula_status: Counter[str] = Counter()
    number_format_breakdown: Counter[str] = Counter()
    sheet_reports: List[Dict[str, Any]] = []
    mismatches: List[Dict[str, Any]] = []
    independent_metadata_rows: Dict[str, List[Mapping[str, Any]]] = {}
    reader_iterator = iter_normalized_rows(scan)

    with _IndependentWorkbook(source_path) as workbook:
        if tuple(sheet.name for sheet in workbook.sheets) != expected_sheet_names:
            raise AuditError("independent OOXML worksheet inventory differs from approved manifest")
        for sheet, expected_scan in zip(workbook.sheets, scan.worksheets):
            width = BBSR_WORKSHEET_WIDTHS[sheet.name]
            catalog_matches = [
                row
                for row in worksheet_catalog.values()
                if int(row["WorksheetOrdinal"]) == sheet.ordinal
            ]
            if len(catalog_matches) != 1:
                raise AuditError(f"worksheet catalog does not identify ordinal {sheet.ordinal}")
            catalog_row = catalog_matches[0]
            worksheet_id = int(catalog_row["SourceWorksheetId"])
            payload_iterator = _RawPayloadIterator(
                adapter, EXPECTED_SOURCE_FILE_ID, worksheet_id, batch_size
            )
            db_candidate = payload_iterator.pop()
            sheet_count = _new_counts()
            sheet_representation = _new_representation()
            reader_row_count = 0
            independent_row_count = 0
            independent_present = 0
            independent_physical_cells = 0
            independent_row_kinds: Counter[str] = Counter()
            metadata_evidence: List[Mapping[str, Any]] = []
            independent_metadata_rows[sheet.name] = []
            for independent_row in workbook.iter_rows(sheet):
                independent_row_count += 1
                independent_cells = _independent_cells(independent_row, width)
                independent_present += sum(1 for cell in independent_row.cells if cell.present)
                independent_physical_cells += len(independent_row.cells)
                independent_row_kinds[
                    _classify_bbsr_row(sheet.name, independent_row.row_number, independent_cells)
                ] += 1
                for source_cell in independent_row.cells:
                    type_breakdown[source_cell.raw_type] += 1
                    logical_kind_breakdown[source_cell.kind] += 1
                    formula_status[
                        "formula_cached_value_present"
                        if source_cell.formula_present and source_cell.cached_value_present
                        else "formula_cached_value_missing"
                        if source_cell.formula_present
                        else "non_formula"
                    ] += 1
                    number_format_breakdown[source_cell.number_format_code or "(none)"] += 1
                text_values = [
                    {
                        "column": source_cell.column_number,
                        "value": source_cell.logical_value,
                        "codepoints": _codepoints(source_cell.logical_value),
                        "kind": source_cell.kind,
                    }
                    for source_cell in independent_row.cells
                    if source_cell.present and source_cell.logical_value not in (None, "")
                ]
                if sheet.name == "Nutzungshinweise":
                    independent_metadata_rows[sheet.name].append(
                        {"row": independent_row.row_number, "cells": text_values}
                    )
                if any(re.search(r"Gebietsstand|Stand\s+\d{2}\.\d{2}\.\d{4}", str(item["value"]), re.I) for item in text_values):
                    metadata_evidence.append(
                        {"row": independent_row.row_number, "cells": text_values}
                    )
                try:
                    record = next(reader_iterator)
                except StopIteration as exc:
                    raise AuditError(
                        f"existing reader ended before {sheet.name} row {independent_row.row_number}"
                    ) from exc
                reader_row_count += 1
                if record.worksheet_ordinal != sheet.ordinal or record.source_row_number != independent_row.row_number:
                    _append_mismatch(
                        mismatches,
                        category="READER_ROW_COORDINATE",
                        worksheet=sheet.name,
                        row_number=independent_row.row_number,
                        expected={"worksheet_ordinal": sheet.ordinal, "row": independent_row.row_number},
                        actual={"worksheet_ordinal": record.worksheet_ordinal, "row": record.source_row_number},
                    )
                    raise AuditError("reader and independent row streams cannot be safely aligned")
                actual_db_row = None
                while db_candidate is not None and int(db_candidate["SourceRowNumber"]) < independent_row.row_number:
                    counts["extra_raw_row_count"] += 1
                    _append_mismatch(
                        mismatches,
                        category="EXTRA_RAW_ROW",
                        worksheet=sheet.name,
                        row_number=int(db_candidate["SourceRowNumber"]),
                        expected=None,
                        actual={"SourceWorksheetId": worksheet_id, "SourceRowNumber": int(db_candidate["SourceRowNumber"])},
                    )
                    db_candidate = payload_iterator.pop()
                if db_candidate is not None and int(db_candidate["SourceRowNumber"]) == independent_row.row_number:
                    actual_db_row = db_candidate
                    db_candidate = payload_iterator.pop()
                _compare_row(
                    independent_row=independent_row,
                    record=record,
                    raw_row=actual_db_row,
                    sheet=sheet,
                    worksheet_record=catalog_row,
                    width=width,
                    counts=sheet_count,
                    representation=sheet_representation,
                    mismatches=mismatches,
                )
                counts["rows_compared"] += 1
                counts["cell_positions_compared"] += width
                counts["raw_storage_cell_positions_compared"] += len(BBSR_RAW_COLUMNS)
                counts["source_present_cell_count"] += sum(1 for cell in independent_cells if cell.present)
                counts["source_missing_position_count"] += width - sum(1 for cell in independent_cells if cell.present)
                for key in counts:
                    if key not in {"rows_compared", "cell_positions_compared", "source_present_cell_count", "source_missing_position_count"} and key in sheet_count:
                        counts[key] += sheet_count[key]
                # Per-sheet counters are reset after every row by taking a snapshot.
                sheet_count = _new_counts()
                for key in representation:
                    if key == "numeric_differences":
                        representation[key].extend(sheet_representation[key])
                    elif key.endswith("_count") and key in sheet_representation:
                        representation[key] += sheet_representation[key]
                sheet_representation = _new_representation()
            while db_candidate is not None:
                counts["extra_raw_row_count"] += 1
                _append_mismatch(
                    mismatches,
                    category="EXTRA_RAW_ROW",
                    worksheet=sheet.name,
                    row_number=int(db_candidate["SourceRowNumber"]),
                    expected=None,
                    actual={"SourceWorksheetId": worksheet_id, "SourceRowNumber": int(db_candidate["SourceRowNumber"])},
                )
                db_candidate = payload_iterator.pop()
            if independent_row_count != expected_scan.reported_row_count or reader_row_count != expected_scan.reported_row_count:
                raise AuditError(
                    f"row count alignment failed for {sheet.name}: independent={independent_row_count}, reader={reader_row_count}, expected={expected_scan.reported_row_count}"
                )
            expected_populated = BBSR_WORKSHEET_POPULATED_CELLS[sheet.name]
            if independent_present != expected_populated:
                _append_mismatch(
                    mismatches,
                    category="SOURCE_POPULATED_CELL_COUNT",
                    worksheet=sheet.name,
                    expected=expected_populated,
                    actual=independent_present,
                )
            expected_row_kinds = EXPECTED_ROW_KIND_COUNTS[sheet.name]
            if dict(independent_row_kinds) != dict(expected_row_kinds):
                _append_mismatch(
                    mismatches,
                    category="SOURCE_ROW_KIND_DISTRIBUTION",
                    worksheet=sheet.name,
                    expected=dict(expected_row_kinds),
                    actual=dict(independent_row_kinds),
                )
            sheet_reports.append(
                {
                    "worksheet_ordinal": sheet.ordinal,
                    "worksheet": sheet.name,
                    "source_worksheet_id": worksheet_id,
                    "width": width,
                    "retained_rows": independent_row_count,
                    "data_rows": int(independent_row_kinds.get("Data", 0)),
                    "populated_cells": independent_present,
                    "expected_populated_cells": expected_populated,
                    "ooxml_cell_elements": independent_physical_cells,
                    "row_kind_counts": dict(sorted(independent_row_kinds.items())),
                    "expected_row_kind_counts": dict(sorted(expected_row_kinds.items())),
                    "metadata_evidence": metadata_evidence,
                    "reader_scan": _safe(expected_scan.__dict__),
                }
            )

    try:
        next(reader_iterator)
        raise AuditError("existing reader emitted rows after the six independent worksheets")
    except StopIteration:
        pass
    expected_raw_coordinates = set()
    for worksheet_row in worksheet_catalog.values():
        worksheet_id = int(worksheet_row["SourceWorksheetId"])
        worksheet_name = str(worksheet_row["WorksheetName"])
        for row_number in range(1, BBSR_WORKSHEET_ROW_COUNTS[worksheet_name] + 1):
            expected_raw_coordinates.add((worksheet_id, row_number))
    actual_raw_coordinates = set(raw_rows_by_coord)
    missing_coordinates = sorted(expected_raw_coordinates - actual_raw_coordinates)
    extra_coordinates = sorted(actual_raw_coordinates - expected_raw_coordinates)
    for worksheet_id, row_number in missing_coordinates:
        worksheet_name = next(
            (str(row["WorksheetName"]) for row in worksheet_catalog.values() if int(row["SourceWorksheetId"]) == worksheet_id),
            f"SourceWorksheetId={worksheet_id}",
        )
        _append_mismatch(
            mismatches,
            category="MISSING_RAW_COORDINATE",
            worksheet=worksheet_name,
            row_number=row_number,
            expected={"SourceWorksheetId": worksheet_id, "SourceRowNumber": row_number},
            actual=None,
        )
    for worksheet_id, row_number in extra_coordinates:
        if worksheet_id not in {
            int(row["SourceWorksheetId"]) for row in worksheet_catalog.values()
        }:
            counts["extra_raw_row_count"] += len(raw_rows_by_coord[(worksheet_id, row_number)])
        _append_mismatch(
            mismatches,
            category="EXTRA_RAW_COORDINATE",
            worksheet=f"SourceWorksheetId={worksheet_id}",
            row_number=row_number,
            expected=None,
            actual={"occurrences": len(raw_rows_by_coord[(worksheet_id, row_number)])},
        )
    counts["duplicate_raw_coordinate_count"] = len(raw_inventory["duplicate_coordinates"])
    for duplicate in raw_inventory["duplicate_coordinates"]:
        _append_mismatch(
            mismatches,
            category="DUPLICATE_RAW_COORDINATE",
            worksheet=f"SourceWorksheetId={duplicate['source_worksheet_id']}",
            row_number=int(duplicate["source_row_number"]),
            expected=1,
            actual=duplicate["occurrences"],
        )

    source_metadata_evidence = _source_metadata_evidence(independent_metadata_rows)
    final_identity = _file_identity(source_path)
    actual_sheet_inventory = {
        item["worksheet"]: {
            "width": item["width"],
            "retained_rows": item["retained_rows"],
            "data_rows": item["data_rows"],
            "populated_cells": item["populated_cells"],
            "ooxml_cell_elements": item["ooxml_cell_elements"],
            "row_kind_counts": item["row_kind_counts"],
        }
        for item in sheet_reports
    }
    expected_sheet_inventory = {
        name: {
            "width": BBSR_WORKSHEET_WIDTHS[name],
            "retained_rows": BBSR_WORKSHEET_ROW_COUNTS[name],
            "data_rows": EXPECTED_ROW_KIND_COUNTS[name].get("Data", 0),
            "populated_cells": BBSR_WORKSHEET_POPULATED_CELLS[name],
            "row_kind_counts": dict(sorted(EXPECTED_ROW_KIND_COUNTS[name].items())),
        }
        for name in expected_sheet_names
    }
    inventory_discrepancies: List[Mapping[str, Any]] = []
    if set(actual_sheet_inventory) != set(expected_sheet_inventory):
        inventory_discrepancies.append(
            {
                "category": "WORKSHEET_SET",
                "expected": sorted(expected_sheet_inventory),
                "actual": sorted(actual_sheet_inventory),
            }
        )
    for worksheet_name, expected_values in expected_sheet_inventory.items():
        actual_values = actual_sheet_inventory.get(worksheet_name)
        if actual_values is None:
            continue
        for field_name, expected_value in expected_values.items():
            if actual_values.get(field_name) != expected_value:
                inventory_discrepancies.append(
                    {
                        "category": "WORKSHEET_INVENTORY",
                        "worksheet": worksheet_name,
                        "field": field_name,
                        "expected": expected_value,
                        "actual": actual_values.get(field_name),
                    }
                )
    actual_row_kinds = {
        name: values.get("row_kind_counts", {}) for name, values in actual_sheet_inventory.items()
    }
    expected_row_kinds = {
        name: dict(sorted(values.items())) for name, values in EXPECTED_ROW_KIND_COUNTS.items()
    }
    row_kind_discrepancies = []
    if actual_row_kinds != expected_row_kinds:
        row_kind_discrepancies.append(
            {"expected": expected_row_kinds, "actual": actual_row_kinds}
        )
    inventory = {
        "expected_retained_rows": EXPECTED_RETAINED_ROWS,
        "observed_retained_rows": sum(int(item["retained_rows"]) for item in sheet_reports),
        "expected_data_rows": EXPECTED_DATA_ROWS,
        "observed_data_rows": sum(int(item["data_rows"]) for item in sheet_reports),
        "expected_tabular_field_positions": EXPECTED_TABULAR_FIELD_POSITIONS,
        "observed_tabular_field_positions": sum(
            int(item["width"]) for item in sheet_reports if item["worksheet"] != "Nutzungshinweise"
        ),
        "expected_populated_cells": EXPECTED_POPULATED_CELLS,
        "observed_populated_cells": sum(int(item["populated_cells"]) for item in sheet_reports),
        "expected_worksheet_count": EXPECTED_WORKSHEET_COUNT,
        "observed_worksheet_count": len(workbook.sheets),
        "expected_raw_physical_positions": EXPECTED_RAW_PHYSICAL_POSITIONS,
        "observed_raw_physical_positions": raw_inventory["count"] * len(BBSR_RAW_COLUMNS),
        "expected_worksheet_local_positions": EXPECTED_WORKSHEET_LOCAL_POSITIONS,
        "observed_worksheet_local_positions": sum(
            int(item["retained_rows"]) * int(item["width"]) for item in sheet_reports
        ),
        "expected_ooxml_cell_elements": EXPECTED_OOXML_CELL_ELEMENTS,
        "observed_ooxml_cell_elements": sum(
            int(item["ooxml_cell_elements"]) for item in sheet_reports
        ),
        "worksheet_inventory": {
            "expected": expected_sheet_inventory,
            "actual": actual_sheet_inventory,
            "discrepancies": inventory_discrepancies,
        },
        "row_kind_distribution": {
            "expected": expected_row_kinds,
            "actual": actual_row_kinds,
            "discrepancies": row_kind_discrepancies,
        },
        "discrepancies": inventory_discrepancies + row_kind_discrepancies,
    }
    base_statuses = {
        "physical_workbook_identity_before_read": "PASS",
        "physical_workbook_identity_after_read": "PASS",
        "ctl.SourceFiles_identity": database_identity.get("status", "FAIL"),
        "ctl.SourceWorksheets_catalog": worksheet_catalog_report.get("status", "FAIL"),
        "worksheet_order_and_inventory": (
            "PASS"
            if tuple(item["worksheet"] for item in sheet_reports) == expected_sheet_names
            and not any(m["category"] == "READER_ROW_COORDINATE" for m in mismatches)
            else "FAIL"
        ),
        "source_date_metadata_checks": (
            "PASS"
            if any("Gebietsstand 31.12.2025" in str(item.get("text", "")) for item in source_metadata_evidence)
            and any("Stand 11.09.2026" in str(item.get("text", "")) for item in source_metadata_evidence)
            else "FAIL"
        ),
        "final_workbook_identity": (
            "PASS"
            if final_identity["sha256"] == EXPECTED_SOURCE_SHA256
            and final_identity["size_bytes"] == EXPECTED_SOURCE_SIZE
            else "FAIL"
        ),
    }
    acceptance = evaluate_stage07_acceptance(counts, inventory, base_statuses=base_statuses)
    statuses = acceptance["statuses"]
    overall_status = acceptance["overall_status"]
    return {
        "audit_name": "Stage 07 — Independent BBSR Excel-to-RAW Lossless Integrity Audit",
        "audit_version": STAGE07_AUDIT_VERSION,
        "execution_utc": datetime.now(timezone.utc).isoformat(timespec="seconds").replace("+00:00", "Z"),
        "read_only_safety": {
            "database_operations": "SELECT and metadata reads only",
            "workbook_operations": "ZIP/XML reads only",
            "writes_performed": False,
            "persistent_database_writes_performed": False,
            "source_workbook_modified": False,
        },
        "source_identity": {"initial": dict(source_identity), "final": final_identity},
        "database_identity": dict(database_identity),
        "approved_manifest": {
            "source_system": entry.source_system,
            "filename": entry.filename,
            "snapshot": entry.snapshot,
            "sha256": entry.sha256,
            "widths": dict(BBSR_WORKSHEET_WIDTHS),
            "retained_rows": dict(BBSR_WORKSHEET_ROW_COUNTS),
            "populated_cells": dict(BBSR_WORKSHEET_POPULATED_CELLS),
            "tabular_field_positions": sum(
                width for name, width in BBSR_WORKSHEET_WIDTHS.items() if name != "Nutzungshinweise"
            ),
        },
        "import_contract": {
            "original_ooxml_stored_cell_value": "The raw OOXML cell type, <v>/<is> content, formula expression, style and number-format metadata.",
            "reader_extracted_value": "Existing raw_reader/raw_loader normalized text: shared/inline text is decoded, booleans become TRUE/FALSE, errors retain markers, numeric non-date lexemes remain text, and date serials become ISO date/datetime text.",
            "sql_raw_stored_value": "Existing raw.BbsrRows nvarchar(max) positional values, compared as SQL Server UTF-16 varbinary bytes and DATALENGTH, with NULL and empty string distinct.",
            "row_kind": "BBSR: blank rows are Blank; Nutzungshinweise nonblank rows are Metadata; other worksheets row 1 is Header, row 2 Metadata, and later nonblank rows Data.",
            "presence_mask": "One bit per worksheet-local position, little-endian within each byte, set for present OOXML cells including explicit blanks.",
            "row_hash": "GermanyEVCharging.raw-row.v1 JSON envelope with formula/kind/value cells, source identity, width, worksheet ordinal/name and source row number, SHA-256 over UTF-8 canonical JSON.",
        },
        "worksheet_catalog": worksheet_catalog_report,
        "worksheet_results": sheet_reports,
        "source_inventory_totals": inventory,
        "comparison_counts": counts,
        "representation_audit": representation,
        "original_cell_type_breakdown": {
            "ooxml_raw_type": dict(sorted(type_breakdown.items())),
            "normalized_kind": dict(sorted(logical_kind_breakdown.items())),
            "formula_and_cache_status": dict(sorted(formula_status.items())),
            "number_format_code": dict(sorted(number_format_breakdown.items())),
        },
        "source_date_metadata_evidence": source_metadata_evidence,
        "raw_coordinate_inventory": {
            "actual_rows": raw_inventory["count"],
            "expected_rows": sum(BBSR_WORKSHEET_ROW_COUNTS.values()),
            "duplicate_coordinates": raw_inventory["duplicate_coordinates"],
            "missing_coordinates": missing_coordinates,
            "extra_coordinates": extra_coordinates,
        },
        "statuses": statuses,
        "acceptance_gate": acceptance,
        "mismatches": mismatches,
        "overall_status": overall_status,
        "known_unresolved_limitations": [
            "A present-day read-only comparison does not prove historical RAW/ctl immutability.",
            "The three typed BBSR tables retain the three previously reported missing canonical RAW-coordinate foreign keys; that separate limitation is not changed by this audit.",
        ],
    }


def _failure_report(
    *,
    error: BaseException,
    source_identity: Optional[Mapping[str, Any]],
    report_path: Path,
    summary_path: Path,
) -> Dict[str, Any]:
    report = {
        "audit_name": "Stage 07 — Independent BBSR Excel-to-RAW Lossless Integrity Audit",
        "audit_version": STAGE07_AUDIT_VERSION,
        "execution_utc": datetime.now(timezone.utc).isoformat(timespec="seconds").replace("+00:00", "Z"),
        "status": "NOT_EXECUTED",
        "overall_status": "NOT_EXECUTED",
        "error_type": type(error).__name__,
        "error": str(error),
        "failure": {"type": type(error).__name__, "message": str(error), "repr": repr(error)},
        "source_identity": dict(source_identity or {}),
        "statuses": {
            "audit_execution": "NOT_EXECUTED",
            "mandatory_exactness_checks": "NOT_EXECUTED",
        },
        "comparison_counts": {},
        "read_only_safety": {
            "database_operations": "No successful comparison execution established",
            "writes_performed": False,
            "persistent_database_writes_performed": False,
            "source_workbook_modified": False,
        },
        "evidence_paths": {"json": str(report_path), "summary": str(summary_path)},
    }
    return report


def main(argv: Optional[Sequence[str]] = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, default=EXPECTED_SOURCE_PATH)
    parser.add_argument("--report", type=Path, default=DEFAULT_REPORT)
    parser.add_argument("--summary", type=Path, default=DEFAULT_SUMMARY)
    parser.add_argument("--validation-report", type=Path, default=DEFAULT_VALIDATION_REPORT)
    parser.add_argument("--server", default=DEFAULT_SERVER)
    parser.add_argument("--database", default=DEFAULT_DATABASE)
    parser.add_argument("--batch-size", type=int, default=DEFAULT_BATCH_SIZE)
    parser.add_argument(
        "--trust-local-server-certificate",
        action="store_true",
        help="Use the already documented local SQL Server certificate exception.",
    )
    args = parser.parse_args(argv)
    if args.batch_size < 1:
        parser.error("--batch-size must be positive")
    source_identity: Optional[Mapping[str, Any]] = None
    adapter = None
    try:
        source_identity = _file_identity(args.source)
        target = LoaderTarget(
            "PRODUCTION",
            "bbsr-stage07-read-only-audit",
            server=args.server,
            database=args.database,
            authentication="windows integrated",
        )
        adapter = connect_sql_server_for_production_readonly(
            target,
            explicit_confirmation=True,
            trust_local_server_certificate=args.trust_local_server_certificate,
        )
        database_identity = _database_identity(adapter)
        worksheet_catalog, worksheet_catalog_report = _worksheet_catalog(adapter)
        report = _audit(
            source_path=args.source,
            adapter=adapter,
            batch_size=args.batch_size,
            source_identity=source_identity,
            database_identity=database_identity,
            worksheet_catalog=worksheet_catalog,
            worksheet_catalog_report=worksheet_catalog_report,
        )
    except Exception as exc:
        report = _failure_report(
            error=exc,
            source_identity=source_identity,
            report_path=args.report,
            summary_path=args.summary,
        )
        report["validation_evidence"] = _load_validation_evidence(args.validation_report)
        report["process_exit_code"] = 2
        _write_json(args.report, report)
        _write_summary(args.summary, report)
        print(json.dumps({"status": report["overall_status"], "error": str(exc)}, ensure_ascii=False))
        return 2
    finally:
        if adapter is not None:
            adapter.close()
    report["evidence_paths"] = {"json": str(args.report), "summary": str(args.summary)}
    report["validation_evidence"] = _load_validation_evidence(args.validation_report)
    report["process_exit_code"] = 0 if report["overall_status"] == "PASS" else 1
    _write_json(args.report, report)
    _write_summary(args.summary, report)
    print(
        json.dumps(
            {
                "status": report["overall_status"],
                "rows_compared": report["comparison_counts"].get("rows_compared", 0),
                "cells_compared": report["comparison_counts"].get("cell_positions_compared", 0),
                "reader_to_raw_mismatches": report["comparison_counts"].get("reader_to_raw_mismatch_count", 0),
                "report": str(args.report),
            },
            ensure_ascii=False,
        )
    )
    return 0 if report["overall_status"] == "PASS" else 1


if __name__ == "__main__":
    raise SystemExit(main())
