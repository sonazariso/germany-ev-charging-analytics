"""Bounded-memory, XML-first XLSX reader for Germany EV Charging Phase 1A.

This module intentionally has no SQL Server dependency and no database code path.
The XLSX ZIP/XML representation is authoritative for cell presence and formulas.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import ntpath
import os
import posixpath
import re
import struct
import sys
import tempfile
import zipfile
from collections import Counter
from dataclasses import dataclass, field
from datetime import date, datetime, timedelta
from decimal import Decimal, InvalidOperation, ROUND_FLOOR, ROUND_HALF_EVEN
from pathlib import Path
from typing import BinaryIO, Dict, Iterable, Iterator, List, Mapping, Optional, Sequence, Tuple
from xml.etree import ElementTree as ET


XML_NS = "http://www.w3.org/XML/1998/namespace"
REL_NS = "http://schemas.openxmlformats.org/officeDocument/2006/relationships"


class ReaderError(RuntimeError):
    """A fail-closed reader, manifest, shape, or fidelity error."""


class HashMismatchError(ReaderError):
    """The observed source bytes do not match the approved manifest."""


class FormulaCacheError(ReaderError):
    """A formula does not have a safe cached result or expression."""


class WidthError(ReaderError):
    """A populated cell falls outside the approved positional width."""


@dataclass(frozen=True)
class ManifestEntry:
    source_system: str
    filename: str
    sha256: str
    snapshot: str
    width: int
    worksheets: Tuple[str, ...]
    expected_data_rows: Optional[int] = None
    worksheet_widths: Mapping[str, int] = field(default_factory=dict)
    expected_retained_rows: Optional[int] = None
    expected_populated_cells: Optional[int] = None

    def width_for(self, worksheet_name: str) -> int:
        """Return the approved positional width for one worksheet."""

        return int(self.worksheet_widths.get(worksheet_name, self.width))


EXPECTED_KBA_WORKSHEETS: Tuple[str, ...] = (
    "Deckblatt",
    "Impressum",
    "Inhaltsverzeichnis",
    *(f"FZ 27.{number}" for number in range(1, 18)),
)

BBSR_WORKSHEETS: Tuple[str, ...] = (
    "Nutzungshinweise",
    "Administrativ",
    "Gemeindereferenz (inkl. Kreise)",
    "Kreisreferenz",
    "Metropolregionen",
    "Grenzregionen",
)

BBSR_WORKSHEET_WIDTHS: Mapping[str, int] = {
    "Nutzungshinweise": 1,
    "Administrativ": 16,
    "Gemeindereferenz (inkl. Kreise)": 150,
    "Kreisreferenz": 76,
    "Metropolregionen": 4,
    "Grenzregionen": 4,
}

BBSR_WORKSHEET_ROW_COUNTS: Mapping[str, int] = {
    "Nutzungshinweise": 14,
    "Administrativ": 10_951,
    "Gemeindereferenz (inkl. Kreise)": 10_951,
    "Kreisreferenz": 402,
    "Metropolregionen": 450,
    "Grenzregionen": 410,
}

BBSR_WORKSHEET_POPULATED_CELLS: Mapping[str, int] = {
    "Nutzungshinweise": 10,
    "Administrativ": 164_285,
    "Gemeindereferenz (inkl. Kreise)": 1_631_719,
    "Kreisreferenz": 30_552,
    "Metropolregionen": 1_800,
    "Grenzregionen": 1_640,
}


# BNetzA's worksheet has a two-level header.  These labels are a structural
# contract for the approved positional 47-column layout; they are not
# free-text row-kind markers.
BNETZA_HEADER_LABELS: Tuple[str, ...] = (
    "Ladeeinrichtungs-ID",
    "Betreiber",
    "Anzeigename (Karte)",
    "Status",
    "Art der Ladeeinrichtung",
    "Anzahl Ladepunkte",
    "Nennleistung Ladeeinrichtung [kW]",
    "Inbetriebnahmedatum",
    "Straße",
    "Hausnummer",
    "Adresszusatz",
    "Postleitzahl",
    "Ort",
    "Kreis/kreisfreie Stadt",
    "Bundesland",
    "Breitengrad",
    "Längengrad",
    "Standortbezeichnung",
    "Informationen zum Parkraum",
    "Bezahlsysteme",
    "Öffnungszeiten",
    "Öffnungszeiten: Wochentage",
    "Öffnungszeiten: Tageszeiten",
    "Steckertypen1",
    "Nennleistung Stecker1",
    "EVSE-ID1",
    "Public Key1",
    "Steckertypen2",
    "Nennleistung Stecker2",
    "EVSE-ID2",
    "Public Key2",
    "Steckertypen3",
    "Nennleistung Stecker3",
    "EVSE-ID3",
    "Public Key3",
    "Steckertypen4",
    "Nennleistung Stecker4",
    "EVSE-ID4",
    "Public Key4",
    "Steckertypen5",
    "Nennleistung Stecker5",
    "EVSE-ID5",
    "Public Key5",
    "Steckertypen6",
    "Nennleistung Stecker6",
    "EVSE-ID6",
    "Public Key6",
)

BNETZA_GROUPED_HEADER_CELLS: Mapping[int, str] = {
    1: "Allgemeine Informationen",
    24: "1. Ladepunkt",
    28: "2. Ladepunkt",
    32: "3. Ladepunkt",
    36: "4. Ladepunkt",
    40: "5. Ladepunkt",
    44: "6. Ladepunkt",
}

# The approved KBA FZ 27.1 worksheet has one structural header.  These labels
# are used only to establish the verified boundary in that worksheet; other
# KBA worksheets retain the reader's existing conservative classification.
KBA_FZ27_1_HEADER_CELLS: Mapping[int, str] = {
    2: "Land",
    3: "Krafträder",
    4: "Personenkraftwagen",
    5: "Kraftomnibusse",
    6: "Lastkraftwagen",
    7: "Zugmaschinen\ninsgesamt",
    8: "davon \nSattelzugmaschinen",
    9: "davon \nsonstige Zugmaschinen",
    10: "davon \nland-/ forstwirtschaftliche \nZugmaschinen",
    11: "Sonstige Kfz",
    12: "Kraftfahrzeug-anhänger",
    13: "Fahrzeuge \ninsgesamt",
}

_GERMAN_MONTHS: Mapping[str, int] = {
    "Januar": 1,
    "Februar": 2,
    "März": 3,
    "April": 4,
    "Mai": 5,
    "Juni": 6,
    "Juli": 7,
    "August": 8,
    "September": 9,
    "Oktober": 10,
    "November": 11,
    "Dezember": 12,
}


APPROVED_MANIFEST: Tuple[ManifestEntry, ...] = (
    ManifestEntry(
        "BNETZA",
        "Ladesaeulenregister_BNetzA_2026-09-30.xlsx",
        "1e82c1734b17e17e51092a0f9460a5e204888569fb12aa5940b30e9cdb726342",
        "2026-09-30",
        47,
        ("Ladesäulenregister",),
        expected_data_rows=117_662,
    ),
    ManifestEntry(
        "KBA",
        "fz27_202601.xlsx",
        "29ab2eaa178a1c6a3463d5cad707fee1e762241304ae6bb08c29702d6e6aea31",
        "2026-01",
        15,
        EXPECTED_KBA_WORKSHEETS,
    ),
    ManifestEntry(
        "KBA",
        "fz27_202604.xlsx",
        "28fffaa7d2f21ede6d7f6988a717b749b759a308755c472df4d391c73a0653e7",
        "2026-04",
        15,
        EXPECTED_KBA_WORKSHEETS,
    ),
    ManifestEntry(
        "KBA",
        "fz27_202607.xlsx",
        "d6a26702fa6f8358cc5f0e15e88c04ac6c36527be404058674138dd9571bc803",
        "2026-07",
        15,
        EXPECTED_KBA_WORKSHEETS,
    ),
)

BBSR_APPROVED_MANIFEST: Tuple[ManifestEntry, ...] = (
    ManifestEntry(
        "BBSR",
        "raumgliederungen-referenzen-2025.xlsx",
        "083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525",
        "2025-12-31",
        150,
        BBSR_WORKSHEETS,
        expected_data_rows=23_154,
        worksheet_widths=BBSR_WORKSHEET_WIDTHS,
        expected_retained_rows=23_178,
        expected_populated_cells=1_830_006,
    ),
)

# The historical default intentionally remains the original four-workbook
# scope.  BBSR is an explicitly selected, separate approved source scope.
ALL_APPROVED_MANIFEST: Tuple[ManifestEntry, ...] = APPROVED_MANIFEST + BBSR_APPROVED_MANIFEST


@dataclass(frozen=True)
class TargetConfig:
    mode: str
    target_label: str
    server: str = ""
    database: str = ""
    authentication: str = "none"


@dataclass(frozen=True)
class Cell:
    """One source cell after XML normalization.

    ``present`` distinguishes an absent cell from an explicit blank. A formula
    cell keeps ``kind='formula'`` while ``value`` contains its cached result.
    """

    row_number: int
    column_number: int
    kind: str
    value: Optional[str]
    formula: Optional[str] = None
    present: bool = True


@dataclass(frozen=True)
class _RawRow:
    row_number: int
    cells: Tuple[Cell, ...]
    physical: bool = True


@dataclass(frozen=True)
class _SheetInfo:
    name: str
    ordinal: int
    path: str
    state: str


def _local_name(tag: str) -> str:
    return tag.rsplit("}", 1)[-1]


def _attribute(element: ET.Element, local_name: str) -> Optional[str]:
    for key, value in element.attrib.items():
        if _local_name(key) == local_name:
            return value
    return None


def _sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as source:
        while True:
            block = source.read(1024 * 1024)
            if not block:
                break
            digest.update(block)
    return digest.hexdigest()


def _stat_identity(path: Path) -> Dict[str, int]:
    stat = path.stat()
    return {"size": stat.st_size, "mtime_ns": stat.st_mtime_ns}


def verify_manifest_file(path: Path, entry: ManifestEntry) -> Dict[str, object]:
    """Verify exact filename and content hash before an XLSX is opened."""

    path = Path(path)
    if path.name != entry.filename:
        raise ReaderError(
            f"wrong source filename: expected {entry.filename!r}, got {path.name!r}"
        )
    if not path.is_file():
        raise ReaderError(f"source workbook is missing: {path}")
    observed_identity = _stat_identity(path)
    observed_hash = _sha256_file(path).lower()
    expected_hash = entry.sha256.lower()
    if observed_hash != expected_hash:
        raise HashMismatchError(
            f"SHA-256 mismatch for {path.name}: expected {expected_hash}, got {observed_hash}"
        )
    return {
        "path": str(path),
        "filename": path.name,
        "size": observed_identity["size"],
        "mtime_ns": observed_identity["mtime_ns"],
        "sha256": observed_hash,
        "sha256_status": "MATCH",
        "manifest_match": True,
    }


def _canonical_windows_path(path: str) -> str:
    if not ntpath.isabs(path):
        raise ReaderError(f"location path must be absolute Windows path: {path!r}")
    normalized = ntpath.normpath(path.replace("/", "\\"))
    return normalized.casefold()


def path_identity_hash(path: str) -> str:
    """Return the documented domain-separated canonical Windows path hash."""

    canonical = _canonical_windows_path(path)
    payload = b"GermanyEVCharging.location.v1\0" + canonical.encode("utf-8")
    return hashlib.sha256(payload).hexdigest()


def validate_target_config(config: TargetConfig) -> None:
    """Validate the Phase 1A target contract without opening a connection."""

    if config.mode != "DRY-RUN":
        raise ReaderError(
            "Phase 1A only supports DRY-RUN; SQL Server modes are intentionally unavailable"
        )
    if not config.target_label.strip():
        raise ReaderError("DRY-RUN requires an explicit non-empty target label")


def _column_number(coordinate: str) -> Tuple[int, int]:
    match = re.fullmatch(r"([A-Za-z]+)([1-9][0-9]*)", coordinate)
    if not match:
        raise ReaderError(f"invalid Excel cell coordinate: {coordinate!r}")
    letters, row_text = match.groups()
    column = 0
    for letter in letters.upper():
        column = column * 26 + (ord(letter) - ord("A") + 1)
    return int(row_text), column


def _mask_for_cells(cells: Sequence[Cell], width: int) -> bytes:
    mask = bytearray((width + 7) // 8)
    for cell in cells:
        if cell.present:
            zero_based = cell.column_number - 1
            mask[zero_based // 8] |= 1 << (zero_based % 8)
    if width % 8:
        unused_mask = 0xFF << (width % 8)
        if mask[-1] & unused_mask:
            raise ReaderError("presence mask has non-zero unused high bits")
    return bytes(mask)


def hash_row(
    *,
    source_system: str,
    worksheet_name: str,
    worksheet_ordinal: int,
    source_row_number: int,
    row_kind: str,
    width: int,
    cells: Sequence[Cell],
) -> bytes:
    """Hash the locked, canonical GermanyEVCharging.raw-row.v1 envelope."""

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
        payload,
        ensure_ascii=False,
        sort_keys=True,
        separators=(",", ":"),
    ).encode("utf-8")
    return hashlib.sha256(encoded).digest()


class _SharedStringStore:
    """Disk-backed shared-string lookup; no workbook-wide list or database."""

    def __init__(self, zip_file: zipfile.ZipFile, entry_name: Optional[str]) -> None:
        self._value_path: Optional[str] = None
        self._index_path: Optional[str] = None
        self._values = None
        self._index = None
        if entry_name is None:
            return
        values_file = tempfile.NamedTemporaryFile(
            prefix="germany_ev_shared_strings_", suffix=".values", delete=False
        )
        index_file = tempfile.NamedTemporaryFile(
            prefix="germany_ev_shared_strings_", suffix=".index", delete=False
        )
        self._value_path = values_file.name
        self._index_path = index_file.name
        values_file.close()
        index_file.close()
        self._values = open(self._value_path, "w+b")
        self._index = open(self._index_path, "w+b")
        with zip_file.open(entry_name, "r") as stream:
            self._load(stream)

    def _load(self, stream: BinaryIO) -> None:
        assert self._values is not None and self._index is not None
        index = 0
        root_element: Optional[ET.Element] = None
        for event, element in ET.iterparse(stream, events=("start", "end")):
            if root_element is None and event == "start":
                root_element = element
            if event != "end":
                continue
            if _local_name(element.tag) != "si":
                continue
            text = "".join(
                child.text or ""
                for child in element.iter()
                if _local_name(child.tag) == "t"
            )
            encoded = text.encode("utf-8")
            offset = self._values.tell()
            self._values.write(encoded)
            self._index.write(struct.pack(">QQ", offset, len(encoded)))
            index += 1
            element.clear()
            # Clearing the parent releases all previously parsed <si> nodes;
            # the binary index/value files remain the bounded-memory lookup.
            assert root_element is not None
            root_element.clear()
        self._values.flush()
        self._index.flush()

    def get(self, index_text: str) -> str:
        if self._values is None or self._index is None:
            raise ReaderError("worksheet references shared strings but no shared string table exists")
        try:
            index = int(index_text)
        except ValueError as exc:
            raise ReaderError(f"invalid shared-string index: {index_text!r}") from exc
        if index < 0:
            raise ReaderError(f"shared-string index is out of range: {index}")
        self._index.seek(index * 16)
        record = self._index.read(16)
        if len(record) != 16:
            raise ReaderError(f"shared-string index is out of range: {index}")
        offset, length = struct.unpack(">QQ", record)
        self._values.seek(offset)
        value = self._values.read(length)
        if len(value) != length:
            raise ReaderError(f"shared-string value is truncated at index: {index}")
        return value.decode("utf-8")

    def close(self) -> None:
        if self._values is not None:
            self._values.close()
            self._values = None
        if self._index is not None:
            self._index.close()
            self._index = None
        for path_name in ("_value_path", "_index_path"):
            path = getattr(self, path_name)
            if path is not None:
                try:
                    os.unlink(path)
                except FileNotFoundError:
                    pass
                setattr(self, path_name, None)


class _Styles:
    _BUILTIN_DATE_IDS = set(range(14, 23)) | set(range(27, 37))

    def __init__(self, zip_file: zipfile.ZipFile) -> None:
        self._date_styles: Dict[int, Tuple[bool, bool]] = {}
        if "xl/styles.xml" not in zip_file.namelist():
            return
        with zip_file.open("xl/styles.xml", "r") as stream:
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
                continue
            format_code = custom_formats.get(number_format_id, "")
            is_date = number_format_id in self._BUILTIN_DATE_IDS or self._looks_like_date(
                format_code
            )
            has_time = number_format_id in {18, 19, 20, 21, 22} or bool(
                re.search(r"[hHsS]", self._strip_format_literals(format_code))
            )
            self._date_styles[style_id] = (is_date, has_time)

    @staticmethod
    def _strip_format_literals(format_code: str) -> str:
        value = re.sub(r'"[^"]*"', "", format_code)
        value = re.sub(r"\[[^\]]*\]", "", value)
        return value

    @classmethod
    def _looks_like_date(cls, format_code: str) -> bool:
        stripped = cls._strip_format_literals(format_code)
        return bool(re.search(r"[dDyY]", stripped)) or bool(
            re.search(r"[hHsS]", stripped) and re.search(r"[mM]", stripped)
        )

    def date_properties(self, style_text: Optional[str]) -> Tuple[bool, bool]:
        if style_text is None:
            return False, False
        try:
            style_id = int(style_text)
        except ValueError:
            return False, False
        return self._date_styles.get(style_id, (False, False))


class WorkbookReader:
    """Streaming reader for one verified workbook."""

    def __init__(self, path: Path, entry: ManifestEntry) -> None:
        self.path = Path(path)
        self.entry = entry
        self.zip_file: Optional[zipfile.ZipFile] = None
        self.shared_strings: Optional[_SharedStringStore] = None
        self.styles: Optional[_Styles] = None
        self.date_1904 = False
        self.sheets: Tuple[_SheetInfo, ...] = ()

    def __enter__(self) -> "WorkbookReader":
        self.zip_file = zipfile.ZipFile(self.path, "r")
        try:
            self._read_workbook_metadata()
            self.styles = _Styles(self.zip_file)
            shared_entry = "xl/sharedStrings.xml" if "xl/sharedStrings.xml" in self.zip_file.namelist() else None
            self.shared_strings = _SharedStringStore(self.zip_file, shared_entry)
            self._validate_inventory()
            return self
        except Exception:
            self.__exit__(None, None, None)
            raise

    def __exit__(self, exc_type, exc_value, traceback) -> None:
        if self.shared_strings is not None:
            self.shared_strings.close()
            self.shared_strings = None
        if self.zip_file is not None:
            self.zip_file.close()
            self.zip_file = None

    def _read_workbook_metadata(self) -> None:
        assert self.zip_file is not None
        relationships: Dict[str, str] = {}
        with self.zip_file.open("xl/_rels/workbook.xml.rels", "r") as stream:
            root = ET.parse(stream).getroot()
        for relationship in root:
            if _local_name(relationship.tag) != "Relationship":
                continue
            relation_id = relationship.attrib.get("Id")
            target = relationship.attrib.get("Target")
            if relation_id is None or target is None:
                continue
            if target.startswith("/"):
                target_path = target.lstrip("/")
            else:
                target_path = posixpath.normpath(posixpath.join("xl", target))
            relationships[relation_id] = target_path

        with self.zip_file.open("xl/workbook.xml", "r") as stream:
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
        sheet_nodes = [node for node in root.iter() if _local_name(node.tag) == "sheet"]
        sheets: List[_SheetInfo] = []
        for ordinal, sheet in enumerate(sheet_nodes, start=1):
            name = sheet.attrib.get("name")
            relation_id = _attribute(sheet, "id")
            if name is None or relation_id is None or relation_id not in relationships:
                raise ReaderError("workbook sheet is missing a name or relationship")
            sheets.append(
                _SheetInfo(
                    name=name,
                    ordinal=ordinal,
                    path=relationships[relation_id],
                    state=sheet.attrib.get("state", "visible"),
                )
            )
        self.sheets = tuple(sheets)

    def _validate_inventory(self) -> None:
        observed = tuple(sheet.name for sheet in self.sheets)
        expected = self.entry.worksheets
        if observed != expected:
            raise ReaderError(
                f"worksheet inventory mismatch for {self.entry.filename}: "
                f"expected {expected!r}, got {observed!r}"
            )
        if len(set(observed)) != len(observed):
            raise ReaderError("worksheet names are duplicated")

    def _decode_string(self, element: ET.Element) -> str:
        return "".join(
            child.text or ""
            for child in element.iter()
            if _local_name(child.tag) == "t"
        )

    def _normalize_iso_date(self, text: str) -> Tuple[str, str]:
        try:
            if "T" in text or "t" in text:
                if re.search(r"(?:Z|[+-][0-9]{2}:[0-9]{2})$", text):
                    raise ReaderError(f"timezone-bearing Excel date is unsupported: {text!r}")
                parsed = datetime.fromisoformat(text)
                value = parsed.isoformat(timespec="microseconds").rstrip("0").rstrip(".")
                return "datetime", value
            parsed_date = date.fromisoformat(text)
            return "date", parsed_date.isoformat()
        except (ValueError, ReaderError) as exc:
            if isinstance(exc, ReaderError):
                raise
            raise ReaderError(f"invalid Excel ISO date value: {text!r}") from exc

    def _normalize_excel_serial(self, text: str, has_time: bool) -> Tuple[str, str]:
        try:
            serial = Decimal(text)
        except InvalidOperation as exc:
            raise ReaderError(f"invalid Excel date serial: {text!r}") from exc
        if not serial.is_finite() or serial < 0:
            raise ReaderError(f"invalid Excel date serial: {text!r}")
        whole = int(serial.to_integral_value(rounding=ROUND_FLOOR))
        fraction = serial - Decimal(whole)
        if not self.date_1904 and whole == 60:
            raise ReaderError("Excel 1900 serial 60 is the invalid leap-day value")
        base = date(1904, 1, 1) if self.date_1904 else date(1899, 12, 31)
        adjustment = 0 if self.date_1904 or whole < 60 else -1
        calendar_date = base + timedelta(days=whole + adjustment)
        if not has_time and fraction == 0:
            return "date", calendar_date.isoformat()
        microseconds = int(
            (fraction * Decimal(86_400_000_000)).to_integral_value(
                rounding=ROUND_HALF_EVEN
            )
        )
        if microseconds >= 86_400_000_000:
            calendar_date += timedelta(days=1)
            microseconds -= 86_400_000_000
        parsed = datetime.combine(calendar_date, datetime.min.time()) + timedelta(
            microseconds=microseconds
        )
        value = parsed.isoformat(timespec="microseconds").rstrip("0").rstrip(".")
        return "datetime", value

    def _normalize_cell_value(
        self,
        cell: ET.Element,
        value_element: Optional[ET.Element],
        inline_element: Optional[ET.Element],
        formula: Optional[str],
    ) -> Cell:
        coordinate = cell.attrib.get("r")
        if coordinate is None:
            raise ReaderError("cell is missing its source coordinate")
        row_number, column_number = _column_number(coordinate)
        cell_type = cell.attrib.get("t", "")
        raw_value = value_element.text if value_element is not None else None
        if formula is not None and value_element is None and inline_element is None:
            raise FormulaCacheError(
                f"formula at {coordinate} has no cached result; refusing to write a blank"
            )

        kind = "missing"
        value: Optional[str] = None
        if cell_type == "inlineStr":
            value = self._decode_string(inline_element) if inline_element is not None else ""
            kind = "blank" if value == "" else "text"
        elif cell_type == "s":
            if raw_value is None:
                raise ReaderError(f"shared-string cell at {coordinate} has no index")
            assert self.shared_strings is not None
            value = self.shared_strings.get(raw_value)
            kind = "blank" if value == "" else "text"
        elif cell_type == "str":
            if raw_value is not None:
                value = raw_value
            elif inline_element is not None:
                value = self._decode_string(inline_element)
            else:
                value = ""
            kind = "blank" if value == "" else "text"
        elif cell_type == "b":
            if raw_value not in {"0", "1"}:
                raise ReaderError(f"invalid Excel boolean at {coordinate}: {raw_value!r}")
            value = "TRUE" if raw_value == "1" else "FALSE"
            kind = "boolean"
        elif cell_type == "e":
            if raw_value is None:
                raise ReaderError(f"Excel error cell at {coordinate} has no marker")
            value = raw_value
            kind = "error"
        elif cell_type == "d":
            if raw_value is None:
                raise ReaderError(f"Excel date cell at {coordinate} has no value")
            kind, value = self._normalize_iso_date(raw_value)
        elif raw_value is not None:
            is_date, has_time = self.styles.date_properties(cell.attrib.get("s")) if self.styles else (False, False)
            if is_date:
                kind, value = self._normalize_excel_serial(raw_value, has_time)
            else:
                value = raw_value
                kind = "number"
        elif formula is None:
            # A style-only <c> is deliberately absent, not an explicit blank.
            value = None
            kind = "missing"
        else:
            raise FormulaCacheError(
                f"formula at {coordinate} has no cached result; refusing to write a blank"
            )

        if formula is not None:
            kind = "formula"
        return Cell(row_number, column_number, kind, value, formula, present=kind != "missing")

    def _parse_cell(self, element: ET.Element) -> Cell:
        formula_element = next(
            (child for child in element if _local_name(child.tag) == "f"), None
        )
        value_element = next(
            (child for child in element if _local_name(child.tag) == "v"), None
        )
        inline_element = next(
            (child for child in element if _local_name(child.tag) == "is"), None
        )
        formula: Optional[str] = None
        if formula_element is not None:
            formula = formula_element.text
            if formula is None or formula == "":
                # Shared-formula continuations do not carry an expression in all
                # producers. Failing closed avoids hashing an invented expression.
                raise FormulaCacheError(
                    f"formula at {element.attrib.get('r', '<unknown>')} has no XML expression"
                )
        return self._normalize_cell_value(element, value_element, inline_element, formula)

    def iter_rows(self, sheet: _SheetInfo, sample_rows: Optional[int] = None) -> Iterator[_RawRow]:
        """Yield original rows and source-number gaps with bounded XML state."""

        assert self.zip_file is not None
        emitted = 0
        previous_row: Optional[int] = None
        current_row_number: Optional[int] = None
        current_cells: List[Cell] = []
        sheet_data_element: Optional[ET.Element] = None
        with self.zip_file.open(sheet.path, "r") as stream:
            iterator = ET.iterparse(stream, events=("start", "end"))
            for event, element in iterator:
                name = _local_name(element.tag)
                if event == "start" and name == "sheetData":
                    sheet_data_element = element
                if event == "start" and name == "row":
                    row_text = element.attrib.get("r")
                    if row_text is None:
                        current_row_number = (previous_row or 0) + 1
                    else:
                        try:
                            current_row_number = int(row_text)
                        except ValueError as exc:
                            raise ReaderError(f"invalid worksheet row number: {row_text!r}") from exc
                    current_cells = []
                elif event == "end" and name == "c":
                    if current_row_number is None:
                        raise ReaderError("cell appeared outside a worksheet row")
                    parsed = self._parse_cell(element)
                    if parsed.row_number != current_row_number:
                        raise ReaderError(
                            f"cell coordinate row {parsed.row_number} disagrees with row {current_row_number}"
                        )
                    if any(existing.column_number == parsed.column_number for existing in current_cells):
                        raise ReaderError(
                            f"repeated source coordinate in {sheet.name}!{element.attrib.get('r')}"
                        )
                    current_cells.append(parsed)
                    element.clear()
                elif event == "end" and name == "row":
                    if current_row_number is None:
                        raise ReaderError("worksheet row closed without a row number")
                    if previous_row is not None and current_row_number <= previous_row:
                        raise ReaderError(
                            f"worksheet rows are not strictly increasing: {current_row_number} after {previous_row}"
                        )
                    for gap in range((previous_row or current_row_number) + 1, current_row_number):
                        if sample_rows is not None and emitted >= sample_rows:
                            return
                        yield _RawRow(gap, (), physical=False)
                        emitted += 1
                    if sample_rows is not None and emitted >= sample_rows:
                        return
                    yield _RawRow(current_row_number, tuple(sorted(current_cells, key=lambda item: item.column_number)))
                    emitted += 1
                    previous_row = current_row_number
                    current_row_number = None
                    current_cells = []
                    element.clear()
                    if sheet_data_element is not None:
                        sheet_data_element.clear()


def _bnetza_matches_header(cells: Sequence[Cell]) -> bool:
    """Return whether a normalized row is the verified 47-column header."""

    by_column = {
        cell.column_number: cell.value
        for cell in cells
        if cell.present
    }
    return (
        len(by_column) == len(BNETZA_HEADER_LABELS)
        and all(by_column.get(index) == label for index, label in enumerate(BNETZA_HEADER_LABELS, start=1))
    )


def _bnetza_matches_grouped_header(cells: Sequence[Cell]) -> bool:
    """Return whether a normalized row is the grouped equipment header."""

    by_column = {
        cell.column_number: cell.value
        for cell in cells
        if cell.present
    }
    return (
        set(by_column) == set(BNETZA_GROUPED_HEADER_CELLS)
        and all(by_column.get(index) == label for index, label in BNETZA_GROUPED_HEADER_CELLS.items())
    )


def _kba_fz271_matches_header(cells: Sequence[Cell]) -> bool:
    """Return whether a row is the verified FZ 27.1 column header."""

    by_column = {
        cell.column_number: cell.value
        for cell in cells
        if cell.present
    }
    return (
        set(by_column) == set(KBA_FZ27_1_HEADER_CELLS)
        and all(
            by_column.get(index) == label
            for index, label in KBA_FZ27_1_HEADER_CELLS.items()
        )
    )


def _kba_fz271_matches_footnote(cells: Sequence[Cell]) -> bool:
    """Return whether a row is the approved KBA copyright footnote."""

    values = [
        str(cell.value)
        for cell in cells
        if cell.present and cell.value not in (None, "")
    ]
    return any(
        value.startswith("© Kraftfahrt-Bundesamt")
        for value in values
    )


def _extract_reference_date(
    source_system: str,
    cells: Sequence[Cell],
) -> Optional[str]:
    """Extract a source-stated reference date without using the filename."""

    text = " ".join(
        str(cell.value)
        for cell in cells
        if cell.present and cell.value not in (None, "")
    )
    if source_system == "KBA":
        match = re.search(
            r"\bam\s+(\d{1,2})\.\s+([A-Za-zÄÖÜäöüß]+)\s+(\d{4})\b",
            text,
        )
        if match:
            day, month_name, year = match.groups()
            month = _GERMAN_MONTHS.get(month_name)
            if month is None:
                raise ReaderError(f"unsupported German reference month: {month_name!r}")
            try:
                return date(int(year), month, int(day)).isoformat()
            except ValueError as exc:
                raise ReaderError(f"invalid KBA reference date in source text: {text!r}") from exc
    if source_system == "BNETZA":
        match = re.search(r"Letzte Aktualisierung vom:\s*(\d{2})\.(\d{2})\.(\d{4})", text)
        if match:
            day, month, year = match.groups()
            try:
                return date(int(year), int(month), int(day)).isoformat()
            except ValueError as exc:
                raise ReaderError(f"invalid BNetzA reference date in source text: {text!r}") from exc
    if source_system == "BBSR":
        match = re.search(r"Gebietsstand\s+(\d{2})\.(\d{2})\.(\d{4})", text)
        if match:
            day, month, year = match.groups()
            try:
                return date(int(year), int(month), int(day)).isoformat()
            except ValueError as exc:
                raise ReaderError(f"invalid BBSR reference date in source text: {text!r}") from exc
    return None


def _classify_bnetza_row(
    cells: Sequence[Cell],
    *,
    source_row_number: int,
    header_row_number: Optional[int],
) -> str:
    """Classify BNetzA rows from worksheet structure, never free-text markers."""

    nonblank = [cell.value for cell in cells if cell.present and cell.value not in (None, "")]
    if not nonblank:
        return "Blank"
    if _bnetza_matches_header(cells):
        return "Header"
    if _bnetza_matches_grouped_header(cells):
        return "GroupedHeader"
    if header_row_number is not None and source_row_number > header_row_number:
        # The verified header establishes the data boundary.  Every source row
        # after it is retained as an equipment row, including an empty or
        # identifier-less row that must be reported as an anomaly.
        return "Data"
    return "Metadata"


def _classify_row(
    source_system: str,
    cells: Sequence[Cell],
    first_row: bool,
    *,
    source_row_number: Optional[int] = None,
    bnetza_header_row_number: Optional[int] = None,
    bnetza_structure: bool = False,
    kba_header_row_number: Optional[int] = None,
    kba_fz271_structure: bool = False,
    bbsr_sheet_name: Optional[str] = None,
    bbsr_structure: bool = False,
) -> str:
    if (
        source_system == "BNETZA"
        and bnetza_structure
        and source_row_number is not None
    ):
        return _classify_bnetza_row(
            cells,
            source_row_number=source_row_number,
            header_row_number=bnetza_header_row_number,
        )
    if source_system == "KBA" and kba_fz271_structure and source_row_number is not None:
        nonblank = [cell.value for cell in cells if cell.present and cell.value not in (None, "")]
        if not nonblank:
            return "Blank"
        if _kba_fz271_matches_header(cells):
            return "Header"
        if _kba_fz271_matches_footnote(cells):
            return "Footnote"
        if kba_header_row_number is not None and source_row_number > kba_header_row_number:
            by_column = {
                cell.column_number: cell.value
                for cell in cells
                if cell.present
            }
            if by_column.get(2) == "Deutschland insgesamt":
                return "Subtotal"
            return "Data"
        return "Metadata"
    if source_system == "BBSR" and bbsr_structure and source_row_number is not None:
        nonblank = [cell.value for cell in cells if cell.present and cell.value not in (None, "")]
        if not nonblank:
            return "Blank"
        if bbsr_sheet_name == "Nutzungshinweise":
            return "Metadata"
        if source_row_number == 1:
            return "Header"
        if source_row_number == 2:
            return "Metadata"
        return "Data"
    nonblank = [cell.value for cell in cells if cell.present and cell.value not in (None, "")]
    if not nonblank:
        return "Blank"
    if source_system == "BNETZA":
        # Synthetic/non-production BNetzA shapes still avoid free-text
        # markers. The approved 47-column worksheet uses the structural path
        # above, which validates its header before classifying data rows.
        return "Header" if first_row else "Data"
    if first_row:
        return "Header"
    joined = " ".join(str(value).casefold() for value in nonblank)
    if any(marker in joined for marker in ("summe", "gesamt", "subtotal")):
        return "Subtotal"
    if any(marker in joined for marker in ("fußnote", "fussnote", "hinweis", "quelle", "copyright")):
        return "Footnote"
    if source_system == "KBA" and any(marker in joined for marker in ("impressum", "deckblatt")):
        return "Metadata"
    return "Data"


def source_identifier(source_system: str, worksheet_ordinal: int, source_row_number: int) -> str:
    """Return the locked coordinate-derived lineage token."""

    return f"{source_system}|worksheet={worksheet_ordinal}|row={source_row_number}"


def _normalize_row(
    raw_row: _RawRow,
    *,
    entry: ManifestEntry,
    sheet: _SheetInfo,
    first_row: bool,
    bnetza_header_row_number: Optional[int] = None,
    bnetza_structure: bool = False,
    kba_header_row_number: Optional[int] = None,
    kba_fz271_structure: bool = False,
    bbsr_sheet_name: Optional[str] = None,
    bbsr_structure: bool = False,
) -> Tuple[Tuple[Cell, ...], str, bytes, bytes, int]:
    width = entry.width_for(sheet.name)
    out_of_range = [cell for cell in raw_row.cells if cell.column_number > width and cell.present]
    if out_of_range:
        coordinates = ", ".join(
            f"{cell.column_number}:{cell.value!r}" for cell in out_of_range[:5]
        )
        raise WidthError(
            f"{entry.source_system} worksheet {sheet.name!r} has populated content beyond "
            f"column {width} at row {raw_row.row_number}: {coordinates}"
        )
    by_column = {cell.column_number: cell for cell in raw_row.cells if cell.column_number <= width}
    cells = tuple(
        by_column.get(
            column,
            Cell(raw_row.row_number, column, "missing", None, None, present=False),
        )
        for column in range(1, width + 1)
    )
    row_kind = _classify_row(
        entry.source_system,
        cells,
        first_row,
        source_row_number=raw_row.row_number,
        bnetza_header_row_number=bnetza_header_row_number,
        bnetza_structure=bnetza_structure,
        kba_header_row_number=kba_header_row_number,
        kba_fz271_structure=kba_fz271_structure,
        bbsr_sheet_name=bbsr_sheet_name,
        bbsr_structure=bbsr_structure,
    )
    mask = _mask_for_cells(cells, width)
    row_hash = hash_row(
        source_system=entry.source_system,
        worksheet_name=sheet.name,
        worksheet_ordinal=sheet.ordinal,
        source_row_number=raw_row.row_number,
        row_kind=row_kind,
        width=width,
        cells=cells,
    )
    return cells, row_kind, mask, row_hash, len(out_of_range)


def _process_sheet(
    workbook: WorkbookReader,
    sheet: _SheetInfo,
    sample_rows: Optional[int],
) -> Dict[str, object]:
    entry = workbook.entry
    structural_bnetza = entry.source_system == "BNETZA" and entry.width == len(BNETZA_HEADER_LABELS)
    structural_bbsr = entry.source_system == "BBSR"
    width = entry.width_for(sheet.name)
    row_kind_counts: Counter[str] = Counter()
    first_source_row: Optional[int] = None
    last_source_row: Optional[int] = None
    row_count = 0
    physical_row_count = 0
    populated_row_count = 0
    populated_cells = 0
    missing_cells = 0
    explicit_blank_cells = 0
    formula_cells = 0
    observed_width = 0
    out_of_range_cells = 0
    duplicate_coordinates = 0
    row_hash_errors = 0
    parsing_errors = 0
    row_hash_chain = hashlib.sha256()
    presence_mask_chain = hashlib.sha256()
    previous_row: Optional[int] = None
    first_row = True
    first_source_identifier: Optional[str] = None
    last_source_identifier: Optional[str] = None
    bnetza_header_row_number: Optional[int] = None
    kba_header_row_number: Optional[int] = None
    reference_date: Optional[str] = None
    structural_kba = (
        entry.source_system == "KBA"
        and sheet.name == "FZ 27.1"
        and entry.worksheets == EXPECTED_KBA_WORKSHEETS
    )
    equipment_identifier_anomaly_count = 0
    equipment_identifier_anomaly_rows: List[int] = []
    for raw_row in workbook.iter_rows(sheet, sample_rows=sample_rows):
        if raw_row.physical:
            physical_row_count += 1
        cells, row_kind, mask, row_hash, raw_out_of_range = _normalize_row(
            raw_row,
            entry=entry,
            sheet=sheet,
            first_row=first_row,
            bnetza_header_row_number=bnetza_header_row_number,
            bnetza_structure=structural_bnetza,
            kba_header_row_number=kba_header_row_number,
            kba_fz271_structure=structural_kba,
            bbsr_sheet_name=sheet.name,
            bbsr_structure=structural_bbsr,
        )
        if structural_bnetza and _bnetza_matches_header(cells):
            if bnetza_header_row_number is not None:
                raise ReaderError(
                    f"BNetzA worksheet {sheet.name!r} contains more than one "
                    f"verified column header: rows {bnetza_header_row_number} "
                    f"and {raw_row.row_number}"
                )
            bnetza_header_row_number = raw_row.row_number
        if structural_kba and _kba_fz271_matches_header(cells):
            if kba_header_row_number is not None:
                raise ReaderError(
                    f"KBA worksheet {sheet.name!r} contains more than one verified header"
                )
            kba_header_row_number = raw_row.row_number
        observed_reference_date = _extract_reference_date(entry.source_system, cells)
        if observed_reference_date is not None:
            if reference_date is not None and reference_date != observed_reference_date:
                raise ReaderError(
                    f"worksheet {sheet.name!r} contains conflicting reference dates"
                )
            reference_date = observed_reference_date
        if structural_bnetza and row_kind == "Data":
            identifier = cells[0]
            if not identifier.present or identifier.value in (None, ""):
                equipment_identifier_anomaly_count += 1
                if len(equipment_identifier_anomaly_rows) < 20:
                    equipment_identifier_anomaly_rows.append(raw_row.row_number)
        # The mask is calculated and validated here; SQL emission is Phase 1B.
        presence_mask_chain.update(mask)
        if previous_row is not None and raw_row.row_number <= previous_row:
            raise ReaderError("source row coordinates are not unique and monotonic")
        previous_row = raw_row.row_number
        first_row = False
        first_source_row = raw_row.row_number if first_source_row is None else first_source_row
        last_source_row = raw_row.row_number
        current_source_identifier = source_identifier(
            entry.source_system, sheet.ordinal, raw_row.row_number
        )
        first_source_identifier = (
            current_source_identifier
            if first_source_identifier is None
            else first_source_identifier
        )
        last_source_identifier = current_source_identifier
        row_count += 1
        if any(cell.present for cell in cells):
            populated_row_count += 1
        row_kind_counts[row_kind] += 1
        present = [cell for cell in cells if cell.present]
        populated_cells += len(present)
        missing_cells += len(cells) - len(present)
        explicit_blank_cells += sum(1 for cell in cells if cell.kind == "blank")
        formula_cells += sum(1 for cell in cells if cell.formula is not None)
        observed_width = max(
            observed_width,
            max((cell.column_number for cell in raw_row.cells if cell.present), default=0),
        )
        out_of_range_cells += raw_out_of_range
        row_hash_chain.update(row_hash)
    if structural_bnetza and sample_rows is None and bnetza_header_row_number is None:
        raise ReaderError(
            f"BNetzA worksheet {sheet.name!r} has no verified 47-column header"
        )
    if structural_bnetza:
        header_validation_status = (
            "PASS" if bnetza_header_row_number is not None else "NOT_ESTABLISHED"
        )
        header_row_number = bnetza_header_row_number
    elif structural_kba:
        header_validation_status = (
            "PASS" if kba_header_row_number is not None else "NOT_ESTABLISHED"
        )
        header_row_number = kba_header_row_number
    elif structural_bbsr and sheet.name != "Nutzungshinweise":
        header_validation_status = "PASS"
        header_row_number = 1
    else:
        header_validation_status = "NOT_APPLICABLE"
        header_row_number = None
    return {
        "worksheet": sheet.name,
        "worksheet_ordinal": sheet.ordinal,
        "worksheet_state": sheet.state,
        "expected_width": width,
        "header_row": header_row_number,
        "data_start_row": (
            header_row_number
            + (2 if structural_bbsr else 1)
            if header_row_number is not None
            else None
        ),
        "header_validation": header_validation_status,
        "physical_source_row_count": physical_row_count,
        "source_row_count": row_count,
        "retained_row_count": row_count,
        "populated_row_count": populated_row_count,
        "observed_width": observed_width,
        "first_source_row": first_source_row,
        "last_source_row": last_source_row,
        "first_source_identifier": first_source_identifier,
        "last_source_identifier": last_source_identifier,
        "row_kind_counts": dict(sorted(row_kind_counts.items())),
        "row_kind_anomalies": [],
        "equipment_identifier_anomaly_count": equipment_identifier_anomaly_count,
        "equipment_identifier_anomaly_rows": equipment_identifier_anomaly_rows,
        "equipment_identifier_anomaly_status": (
            "PASS" if equipment_identifier_anomaly_count == 0 else "FAIL"
        ),
        "populated_cells": populated_cells,
        "missing_cells": missing_cells,
        "explicit_blank_cells": explicit_blank_cells,
        "formula_cells": formula_cells,
        "maximum_populated_column": observed_width,
        "out_of_range_cells": out_of_range_cells,
        "duplicate_coordinates": duplicate_coordinates,
        "row_hash_errors": row_hash_errors,
        "parsing_errors": parsing_errors,
        "coordinate_uniqueness": "PASS",
        "row_hash_chain_sha256": row_hash_chain.hexdigest(),
        "presence_mask_chain_sha256": presence_mask_chain.hexdigest(),
        "sampled": sample_rows is not None,
        "reference_date": reference_date,
    }


def process_workbook(
    path: Path,
    entry: ManifestEntry,
    *,
    sample_rows: Optional[int] = None,
) -> Dict[str, object]:
    """Verify and stream one workbook into a diagnostic summary."""

    observation = verify_manifest_file(path, entry)
    before_parse_identity = _stat_identity(path)
    with WorkbookReader(path, entry) as workbook:
        sheets = [_process_sheet(workbook, sheet, sample_rows) for sheet in workbook.sheets]
        date_system = "1904" if workbook.date_1904 else "1900"
    after_parse_identity = _stat_identity(path)
    after_parse_hash = _sha256_file(path).lower()
    if before_parse_identity != after_parse_identity or after_parse_hash != entry.sha256.lower():
        raise HashMismatchError(
            f"source workbook changed during parsing: {path.name}"
        )
    observed_data_rows = sum(
        int(sheet["row_kind_counts"].get("Data", 0)) for sheet in sheets
    )
    identifier_anomaly_count = sum(
        int(sheet.get("equipment_identifier_anomaly_count", 0))
        for sheet in sheets
    )
    observed_retained_rows = sum(int(sheet["retained_row_count"]) for sheet in sheets)
    observed_populated_cells = sum(int(sheet["populated_cells"]) for sheet in sheets)
    header_validation_status = (
        "PASS"
        if all(
            sheet.get("header_validation") in {"PASS", "NOT_APPLICABLE"}
            for sheet in sheets
        )
        else "FAIL"
    )
    if sample_rows is None and entry.expected_data_rows is not None:
        data_row_reconciliation: Dict[str, object] = {
            "expected_data_rows": entry.expected_data_rows,
            "observed_data_rows": observed_data_rows,
            "difference": observed_data_rows - entry.expected_data_rows,
            "status": "PASS" if observed_data_rows == entry.expected_data_rows else "FAIL",
        }
    else:
        data_row_reconciliation = {
            "expected_data_rows": entry.expected_data_rows,
            "observed_data_rows": observed_data_rows,
            "difference": None,
            "status": "NOT_ESTABLISHED" if sample_rows is not None else "NOT_APPLICABLE",
        }
    if sample_rows is None and entry.expected_retained_rows is not None:
        retained_row_reconciliation: Dict[str, object] = {
            "expected_retained_rows": entry.expected_retained_rows,
            "observed_retained_rows": observed_retained_rows,
            "difference": observed_retained_rows - entry.expected_retained_rows,
            "status": (
                "PASS"
                if observed_retained_rows == entry.expected_retained_rows
                else "FAIL"
            ),
        }
    else:
        retained_row_reconciliation = {
            "expected_retained_rows": entry.expected_retained_rows,
            "observed_retained_rows": observed_retained_rows,
            "difference": None,
            "status": "NOT_ESTABLISHED" if sample_rows is not None else "NOT_APPLICABLE",
        }
    if sample_rows is None and entry.expected_populated_cells is not None:
        populated_cell_reconciliation: Dict[str, object] = {
            "expected_populated_cells": entry.expected_populated_cells,
            "observed_populated_cells": observed_populated_cells,
            "difference": observed_populated_cells - entry.expected_populated_cells,
            "status": (
                "PASS"
                if observed_populated_cells == entry.expected_populated_cells
                else "FAIL"
            ),
        }
    else:
        populated_cell_reconciliation = {
            "expected_populated_cells": entry.expected_populated_cells,
            "observed_populated_cells": observed_populated_cells,
            "difference": None,
            "status": "NOT_ESTABLISHED" if sample_rows is not None else "NOT_APPLICABLE",
        }
    inventory_reconciliation = {
        "retained_rows": retained_row_reconciliation,
        "populated_cells": populated_cell_reconciliation,
        "worksheet_widths": {
            str(sheet["worksheet"]): {
                "expected": entry.width_for(str(sheet["worksheet"])),
                "observed": int(sheet["observed_width"]),
                "status": (
                    "PASS"
                    if (
                        int(sheet["observed_width"]) == entry.width_for(str(sheet["worksheet"]))
                        if entry.source_system == "BBSR"
                        else int(sheet["observed_width"]) <= entry.width_for(str(sheet["worksheet"]))
                    )
                    else "FAIL"
                ),
            }
            for sheet in sheets
        },
    }
    return {
        "source_system": entry.source_system,
        "source_version": entry.snapshot,
        "filename": entry.filename,
        "path": str(path),
        "size": observation["size"],
        "mtime_ns": observation["mtime_ns"],
        "sha256": observation["sha256"],
        "sha256_status": "MATCH_AFTER_READ",
        "manifest_match": True,
        "date_system": date_system,
        "expected_width": entry.width,
        "worksheet_count": len(sheets),
        "worksheets": sheets,
        "header_validation": header_validation_status,
        "equipment_identifier_anomaly_count": identifier_anomaly_count,
        "equipment_identifier_anomaly_status": (
            "PASS" if identifier_anomaly_count == 0 else "FAIL"
        ),
        "data_row_reconciliation": data_row_reconciliation,
        "retained_row_reconciliation": retained_row_reconciliation,
        "populated_cell_reconciliation": populated_cell_reconciliation,
        "inventory_reconciliation": inventory_reconciliation,
        "sample_rows_per_worksheet": sample_rows,
        "full_reconciliation": sample_rows is None,
        "writes_performed": False,
    }


def source_subdirectory(source_system: str) -> str:
    """Return the controlled source-root subdirectory for an approved scope."""

    directories = {"BNETZA": "bnetza", "KBA": "kba", "BBSR": "bbsr"}
    try:
        return directories[source_system]
    except KeyError as exc:
        raise ReaderError(f"unsupported approved source system: {source_system!r}") from exc


def run_dry_run(
    *,
    source_dir: Path,
    entries: Sequence[ManifestEntry] = APPROVED_MANIFEST,
    sample_rows: Optional[int] = None,
    target: TargetConfig,
    report_path: Optional[Path] = None,
) -> Dict[str, object]:
    """Run pure local validation and optionally persist a JSON report."""

    validate_target_config(target)
    if sample_rows is not None and sample_rows <= 0:
        raise ReaderError("--sample-rows must be a positive integer")
    source_dir = Path(source_dir)
    report: Dict[str, object] = {
        "reader": "GermanyEVCharging Phase 1A Python Raw Reader",
        "reader_version": "1.0.0-phase1a",
        "mode": target.mode,
        "target_label": target.target_label,
        "target_server": target.server,
        "target_database": target.database,
        "authentication": target.authentication,
        "writes_performed": False,
        "database_connection_attempted": False,
        "source_directory": str(source_dir),
        "sample_rows_per_worksheet": sample_rows,
        "files": [],
        "errors": [],
    }
    successful_entries: List[ManifestEntry] = []
    reconciliation_failures: List[Dict[str, object]] = []
    identifier_anomaly_failures: List[Dict[str, object]] = []
    for entry in entries:
        path = source_dir / source_subdirectory(entry.source_system) / entry.filename
        try:
            summary = process_workbook(path, entry, sample_rows=sample_rows)
            report["files"].append(summary)
            successful_entries.append(entry)
            reconciliation = summary.get("data_row_reconciliation")
            if isinstance(reconciliation, dict) and reconciliation.get("status") == "FAIL":
                reconciliation_failures.append(
                    {
                        "source_system": entry.source_system,
                        "filename": entry.filename,
                        **reconciliation,
                    }
                )
            for reconciliation_key in (
                "retained_row_reconciliation",
                "populated_cell_reconciliation",
            ):
                inventory_result = summary.get(reconciliation_key)
                if isinstance(inventory_result, dict) and inventory_result.get("status") == "FAIL":
                    reconciliation_failures.append(
                        {
                            "source_system": entry.source_system,
                            "filename": entry.filename,
                            **inventory_result,
                        }
                    )
            width_results = summary.get("inventory_reconciliation", {}).get("worksheet_widths", {})
            if any(
                isinstance(value, dict) and value.get("status") == "FAIL"
                for value in width_results.values()
            ):
                reconciliation_failures.append(
                    {
                        "source_system": entry.source_system,
                        "filename": entry.filename,
                        "worksheet_widths": width_results,
                        "status": "FAIL",
                    }
                )
            if int(summary.get("equipment_identifier_anomaly_count", 0)) != 0:
                identifier_anomaly_failures.append(
                    {
                        "source_system": entry.source_system,
                        "filename": entry.filename,
                        "equipment_identifier_anomaly_count": summary[
                            "equipment_identifier_anomaly_count"
                        ],
                        "status": "FAIL",
                    }
                )
        except Exception as exc:
            report["errors"].append(
                {
                    "source_system": entry.source_system,
                    "filename": entry.filename,
                    "error_type": type(exc).__name__,
                    "message": str(exc),
                }
            )

    kba_files = [
        item for item in report["files"] if item.get("source_system") == "KBA"
    ]
    expected_kba_count = sum(1 for entry in entries if entry.source_system == "KBA") * len(
        EXPECTED_KBA_WORKSHEETS
    )
    observed_kba_count = sum(int(item["worksheet_count"]) for item in kba_files)
    bnetza_files = [
        item for item in report["files"] if item.get("source_system") == "BNETZA"
    ]
    expected_bnetza_data_rows = sum(
        int(entry.expected_data_rows)
        for entry in entries
        if entry.source_system == "BNETZA" and entry.expected_data_rows is not None
    )
    observed_bnetza_data_rows = sum(
        int(item["data_row_reconciliation"]["observed_data_rows"])
        for item in bnetza_files
        if isinstance(item.get("data_row_reconciliation"), dict)
    )
    bnetza_data_row_status = (
        "NOT_APPLICABLE"
        if not bnetza_files or expected_bnetza_data_rows == 0
        else "PASS"
        if observed_bnetza_data_rows == expected_bnetza_data_rows
        else "FAIL"
    )
    report["reconciliation_failures"] = reconciliation_failures
    report["equipment_identifier_anomaly_failures"] = identifier_anomaly_failures
    report["global_reconciliation"] = {
        "expected_bnetza_data_rows": expected_bnetza_data_rows,
        "observed_bnetza_data_rows": observed_bnetza_data_rows,
        "bnetza_data_row_status": bnetza_data_row_status,
        "bnetza_header_validation_status": (
            "PASS"
            if all(
                item.get("header_validation") == "PASS"
                for item in bnetza_files
            )
            else "FAIL"
            if bnetza_files
            else "NOT_ESTABLISHED"
        ),
        "equipment_identifier_anomaly_status": (
            "PASS" if not identifier_anomaly_failures else "FAIL"
        ),
        "no_silent_row_skipping": (
            "PASS"
            if all(
                all(
                    int(sheet["retained_row_count"]) == int(sheet["source_row_count"])
                    for sheet in item.get("worksheets", [])
                )
                for item in report["files"]
            )
            else "FAIL"
        ),
        "expected_kba_worksheet_count": expected_kba_count,
        "observed_kba_worksheet_count": observed_kba_count,
        "kba_worksheet_count_status": "PASS" if observed_kba_count == expected_kba_count else "FAIL",
        "approved_file_count": len(entries),
        "successful_file_count": len(successful_entries),
        "coordinate_uniqueness": "PASS" if not report["errors"] else "NOT_ESTABLISHED",
    }
    report["status"] = (
        "PASS"
        if not report["errors"]
        and not reconciliation_failures
        and not identifier_anomaly_failures
        and len(successful_entries) == len(entries)
        else "FAIL"
    )
    if report_path is not None:
        report_path = Path(report_path)
        report_path.parent.mkdir(parents=True, exist_ok=True)
        with report_path.open("w", encoding="utf-8", newline="\n") as destination:
            json.dump(report, destination, ensure_ascii=False, indent=2, sort_keys=True)
            destination.write("\n")
        report["report_path"] = str(report_path)
    return report


def _entry_for_workbook(argument: str) -> ManifestEntry:
    filename = Path(argument).name
    for entry in ALL_APPROVED_MANIFEST:
        if entry.filename == filename:
            return entry
    raise ReaderError(f"workbook is not in the approved manifest: {argument!r}")


def main(argv: Optional[Sequence[str]] = None) -> int:
    parser = argparse.ArgumentParser(description="Germany EV Charging Phase 1A read-only XLSX reader")
    parser.add_argument(
        "--source-dir",
        type=Path,
        default=Path(r"C:\PowerBI\EVChargingRaw"),
        help="root directory containing bnetza and kba source directories",
    )
    parser.add_argument(
        "--workbook",
        help="approved workbook filename or relative path; omit to process all four",
    )
    parser.add_argument("--mode", required=True, choices=("DRY-RUN",))
    parser.add_argument("--target-label", required=True)
    parser.add_argument("--target-server", default="")
    parser.add_argument("--target-database", default="")
    parser.add_argument("--authentication", default="none")
    parser.add_argument("--sample-rows", type=int)
    parser.add_argument(
        "--report",
        type=Path,
        default=Path("reports/raw-reader-dry-run.json"),
    )
    args = parser.parse_args(argv)
    target = TargetConfig(
        mode=args.mode,
        target_label=args.target_label,
        server=args.target_server,
        database=args.target_database,
        authentication=args.authentication,
    )
    try:
        entries = (_entry_for_workbook(args.workbook),) if args.workbook else APPROVED_MANIFEST
        report = run_dry_run(
            source_dir=args.source_dir,
            entries=entries,
            sample_rows=args.sample_rows,
            target=target,
            report_path=args.report,
        )
    except Exception as exc:
        print(json.dumps({"status": "FAIL", "error_type": type(exc).__name__, "message": str(exc)}, ensure_ascii=False), file=sys.stderr)
        return 2
    print(json.dumps(report, ensure_ascii=False, indent=2, sort_keys=True))
    return 0 if report["status"] == "PASS" else 1


if __name__ == "__main__":
    raise SystemExit(main())
