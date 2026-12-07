"""Bounded, idempotent SQL RAW loader foundation.

This module is intentionally separate from :mod:`raw_reader`.  The reader
continues to own XLSX XML parsing, cell normalization, presence masks, and
the canonical row hash.  This module adapts those verified records to the
existing nine-table SQL contract and owns registration, transactions,
checkpoints, retry decisions, and target safety.

No SQL driver is imported at module import time.  ``run_loader`` in DRY-RUN
mode does not construct an adapter or open a SQL connection.
"""

from __future__ import annotations

import hashlib
import json
import logging
import ntpath
import platform
import sys
import threading
from contextlib import contextmanager
from dataclasses import dataclass, field, replace
from datetime import date, datetime, timezone
from pathlib import Path
from typing import (
    Any,
    Dict,
    Iterable,
    Iterator,
    List,
    Mapping,
    MutableMapping,
    Optional,
    Protocol,
    Sequence,
    Tuple,
    runtime_checkable,
)

from raw_reader import (
    APPROVED_MANIFEST,
    BBSR_APPROVED_MANIFEST,
    Cell,
    ManifestEntry,
    TargetConfig,
    WorkbookReader,
    path_identity_hash,
    run_dry_run,
    source_identifier,
    source_subdirectory,
    verify_manifest_file,
)
from raw_reader import core as reader_core

process_workbook = reader_core.process_workbook


LOGGER = logging.getLogger(__name__)

ALLOWED_SCHEMA_TEST_SERVER = r"localhost\SQLEXPRESS"
ALLOWED_SCHEMA_TEST_SERVER_ALIASES = frozenset(
    {
        r"localhost\SQLEXPRESS".casefold(),
        r"ws2025\SQLEXPRESS".casefold(),
    }
)
ALLOWED_SCHEMA_TEST_MACHINE = "ws2025"
ALLOWED_SCHEMA_TEST_INSTANCE = "SQLEXPRESS"
ALLOWED_SCHEMA_TEST_DATABASE = "GermanyEVCharging_SchemaTest"
ALLOWED_SCHEMA_TEST_LOGIN = r"ws2025\saeed"
ALLOWED_TRANSACTION_TEST_SERVER = r"localhost\SQLEXPRESS"
ALLOWED_TRANSACTION_TEST_SERVER_ALIASES = frozenset(
    {
        r"localhost\SQLEXPRESS".casefold(),
        r"ws2025\SQLEXPRESS".casefold(),
    }
)
ALLOWED_TRANSACTION_TEST_DATABASE = "GermanyEVCharging_TransactionTest"
PRODUCTION_DATABASE = "GermanyEVCharging"
ALLOWED_PRODUCTION_DATABASE = PRODUCTION_DATABASE
ALLOWED_PRODUCTION_SERVER = r"localhost\SQLEXPRESS"
ALLOWED_PRODUCTION_SERVER_ALIASES = ALLOWED_SCHEMA_TEST_SERVER_ALIASES
ALLOWED_PRODUCTION_MACHINE = "ws2025"
ALLOWED_PRODUCTION_INSTANCE = "SQLEXPRESS"
ALLOWED_PRODUCTION_LOGIN = r"ws2025\saeed"
ALLOWED_AUTHENTICATION = "windows_integrated"
LOADER_NAME = "GermanyEVCharging SQL RAW Loader"
LOADER_VERSION = "1.0.0-phase1c-b2"

BNETZA_RAW_COLUMNS: Tuple[str, ...] = (
    "col_a",
    "col_b",
    "col_c",
    "col_d",
    "col_e",
    "col_f",
    "col_g",
    "col_h",
    "col_i",
    "col_j",
    "col_k",
    "col_l",
    "col_m",
    "col_n",
    "col_o",
    "col_p",
    "col_q",
    "col_r",
    "col_s",
    "col_t",
    "col_u",
    "col_v",
    "col_w",
    "col_x",
    "col_y",
    "col_z",
    "col_aa",
    "col_ab",
    "col_ac",
    "col_ad",
    "col_ae",
    "col_af",
    "col_ag",
    "col_ah",
    "col_ai",
    "col_aj",
    "col_ak",
    "col_al",
    "col_am",
    "col_an",
    "col_ao",
    "col_ap",
    "col_aq",
    "col_ar",
    "col_as",
    "col_at",
    "col_au",
)
KBA_RAW_COLUMNS: Tuple[str, ...] = BNETZA_RAW_COLUMNS[:15]


def _excel_column_name(number: int) -> str:
    letters = ""
    while number:
        number, remainder = divmod(number - 1, 26)
        letters = chr(ord("a") + remainder) + letters
    return letters


BBSR_RAW_COLUMNS: Tuple[str, ...] = tuple(
    f"col_{_excel_column_name(number)}" for number in range(1, 151)
)
RAW_COLUMNS_BY_SOURCE_SYSTEM: Mapping[str, Tuple[str, ...]] = {
    "BNETZA": BNETZA_RAW_COLUMNS,
    "KBA": KBA_RAW_COLUMNS,
    "BBSR": BBSR_RAW_COLUMNS,
}
RAW_TABLE_BY_SOURCE_SYSTEM: Mapping[str, str] = {
    "BNETZA": "raw.BnetzaRows",
    "KBA": "raw.KbaRows",
    "BBSR": "raw.BbsrRows",
}
ALLOWED_SQL_ROW_KINDS = {
    "Data",
    "Header",
    "Metadata",
    "Footnote",
    "Subtotal",
    "Blank",
    "Unknown",
}


class LoaderError(RuntimeError):
    """Base class for loader and contract failures."""


class TargetValidationError(LoaderError):
    """Raised when a target is absent, unexpected, or not allowed."""


class MetadataConflictError(LoaderError):
    """Raised when immutable source metadata disagrees with the database."""


class HashObservationConflictError(MetadataConflictError):
    """Raised when an existing hash observation is not the required verified one."""


class RawRowConflictError(LoaderError):
    """Raised when an immutable source coordinate has different content."""


class ConcurrentIngestionError(LoaderError):
    """Raised when another loader owns the source/target lock."""


class TransactionError(LoaderError):
    """Raised for adapter protocol or transaction-state violations."""


class CommitOutcomeUnknownError(TransactionError):
    """Raised when a database commit failed without proving its final state."""


class TransactionResolutionRequiredError(TransactionError):
    """Raised when a prior connection outcome requires independent review."""


@dataclass(frozen=True)
class LoaderTarget:
    """Explicit loader target.

    ``DRY-RUN`` may omit server/database because it never connects.  A
    Production is only accepted by the dedicated production runner after its
    explicit confirmation and read-only preflight gates have passed.
    """

    mode: str
    target_label: str
    server: str = ""
    database: str = ""
    authentication: str = "none"


def _normalized_authentication(value: str) -> str:
    normalized = "_".join(value.strip().casefold().replace("-", " ").split())
    if normalized in {"windows", "windows_integrated", "windows_authentication", "trusted_connection"}:
        return ALLOWED_AUTHENTICATION
    return normalized


def validate_target(target: LoaderTarget) -> None:
    """Validate the exact allow-list without opening a connection."""

    mode = target.mode.strip().upper()
    if mode not in {"DRY-RUN", "SCHEMA-TEST", "PRODUCTION"}:
        raise TargetValidationError(f"unsupported loader mode: {target.mode!r}")
    if not target.target_label.strip():
        raise TargetValidationError("an explicit non-empty target label is required")

    supplied_server = target.server.strip()
    supplied_database = target.database.strip()
    if supplied_database == PRODUCTION_DATABASE:
        raise TargetValidationError(
            "GermanyEVCharging is production and requires the dedicated production authorization gate"
        )

    if mode == "DRY-RUN":
        if supplied_server and supplied_server.casefold() not in ALLOWED_SCHEMA_TEST_SERVER_ALIASES:
            raise TargetValidationError(
                f"unexpected server for loader target: {target.server!r}"
            )
        if supplied_database and supplied_database != ALLOWED_SCHEMA_TEST_DATABASE:
            raise TargetValidationError(
                f"unexpected database for loader target: {target.database!r}"
            )
        if supplied_server or supplied_database:
            if _normalized_authentication(target.authentication) != ALLOWED_AUTHENTICATION:
                raise TargetValidationError(
                    "a supplied SQL target must use Windows integrated authentication"
                )
        return

    if mode == "PRODUCTION":
        raise TargetValidationError(
            "PRODUCTION mode requires validate_production_target and the dedicated production authorization gate"
        )

    if supplied_server.casefold() not in ALLOWED_SCHEMA_TEST_SERVER_ALIASES:
        raise TargetValidationError(
            f"SCHEMA-TEST requires server {ALLOWED_SCHEMA_TEST_SERVER!r}"
        )
    if supplied_database != ALLOWED_SCHEMA_TEST_DATABASE:
        raise TargetValidationError(
            f"SCHEMA-TEST requires database {ALLOWED_SCHEMA_TEST_DATABASE!r}"
        )
    if _normalized_authentication(target.authentication) != ALLOWED_AUTHENTICATION:
        raise TargetValidationError(
            "SCHEMA-TEST requires Windows integrated authentication"
        )


def validate_production_target(
    target: LoaderTarget,
    *,
    explicit_confirmation: bool = False,
) -> None:
    """Validate the exact production target and its explicit write gate."""

    if target.mode.strip().upper() != "PRODUCTION":
        raise TargetValidationError("the production loader requires mode PRODUCTION")
    if not target.target_label.strip():
        raise TargetValidationError("an explicit non-empty target label is required")
    if target.server != ALLOWED_PRODUCTION_SERVER:
        raise TargetValidationError(
            f"PRODUCTION requires exact server {ALLOWED_PRODUCTION_SERVER!r}"
        )
    if target.database != PRODUCTION_DATABASE:
        raise TargetValidationError(
            f"PRODUCTION requires database {PRODUCTION_DATABASE!r}"
        )
    if _normalized_authentication(target.authentication) != ALLOWED_AUTHENTICATION:
        raise TargetValidationError(
            "PRODUCTION requires Windows integrated authentication"
        )
    if not explicit_confirmation:
        raise TargetValidationError(
            "--confirm-production-write is required before opening a production connection"
        )


def _validate_local_certificate_exception(target: LoaderTarget) -> None:
    """Allow the temporary certificate bypass only on the approved host/target."""

    validate_production_target(target, explicit_confirmation=True)
    actual_machine = platform.node().strip().rstrip(".")
    if actual_machine.casefold() != ALLOWED_PRODUCTION_MACHINE.casefold():
        raise TargetValidationError(
            "--trust-local-server-certificate is restricted to the approved local machine "
            f"{ALLOWED_PRODUCTION_MACHINE!r}; current machine is {actual_machine!r}"
        )


def validate_transaction_test_target(
    target: LoaderTarget,
    *,
    explicit_confirmation: bool = False,
) -> None:
    """Validate the isolated transaction-test target and its write gate.

    This validator is deliberately separate from :func:`validate_target`.
    Normal loader entry points continue to reject ``TRANSACTION-TEST`` so the
    dedicated confirmation cannot authorize SchemaTest or production
    ingestion by accident.
    """

    if target.mode.strip().upper() != "TRANSACTION-TEST":
        raise TargetValidationError(
            "the transaction-test loader requires mode TRANSACTION-TEST"
        )
    if not target.target_label.strip():
        raise TargetValidationError("an explicit non-empty target label is required")
    if target.server != ALLOWED_TRANSACTION_TEST_SERVER:
        raise TargetValidationError(
            f"TRANSACTION-TEST requires server {ALLOWED_TRANSACTION_TEST_SERVER!r}"
        )
    if target.database == PRODUCTION_DATABASE:
        raise TargetValidationError(
            "GermanyEVCharging is the production database and is never an allowed transaction-test target"
        )
    if target.database != ALLOWED_TRANSACTION_TEST_DATABASE:
        raise TargetValidationError(
            f"TRANSACTION-TEST requires database {ALLOWED_TRANSACTION_TEST_DATABASE!r}"
        )
    if _normalized_authentication(target.authentication) != ALLOWED_AUTHENTICATION:
        raise TargetValidationError(
            "TRANSACTION-TEST requires Windows integrated authentication"
        )
    if not explicit_confirmation:
        raise TargetValidationError(
            "explicit transaction-test write confirmation is required before opening a write connection"
        )


@dataclass(frozen=True)
class SqlCommand:
    """A fixed SQL statement plus positional parameters.

    The SQL text contains only reviewed schema identifiers.  Source values,
    workbook names, worksheet names, and cell values are always parameters.
    """

    name: str
    sql: str
    parameters: Tuple[Any, ...] = ()


@dataclass(frozen=True)
class SourceFileRecord:
    source_system_code: str
    source_file_name: str
    source_file_sha256: bytes
    source_file_size_bytes: int
    source_file_last_write_utc: Optional[datetime]
    source_version_note: str
    original_path: str
    location_path_sha256: bytes


@dataclass(frozen=True)
class WorksheetScan:
    source_system_code: str
    worksheet_name: str
    worksheet_ordinal: int
    worksheet_kind: str
    reference_date: Optional[date]
    header_row_number: Optional[int]
    first_used_row_number: Optional[int]
    last_used_row_number: Optional[int]
    reported_row_count: int
    has_formula_cells: bool
    metadata_notes: str
    row_hash_chain_sha256: str
    presence_mask_chain_sha256: str
    row_kind_counts: Mapping[str, int]
    source_column_count: int = 0


@dataclass(frozen=True)
class WorkbookScan:
    path: Path
    entry: ManifestEntry
    source_file: SourceFileRecord
    date_system: str
    worksheets: Tuple[WorksheetScan, ...]
    summary: Mapping[str, Any]


@dataclass(frozen=True)
class RawRowRecord:
    source_system_code: str
    worksheet_name: str
    worksheet_ordinal: int
    source_row_number: int
    source_identifier: str
    source_row_kind: str
    reader_row_kind: str
    source_column_presence_mask: bytes
    source_row_sha256: bytes
    values: Tuple[Optional[str], ...]
    cells: Tuple[Cell, ...]
    reference_date: Optional[date] = None

    @property
    def width(self) -> int:
        return len(self.values)


@dataclass
class _WorkItemState:
    work_item_id: int
    batch_id: int
    source_file_id: int
    source_worksheet_id: int
    status: str
    last_committed_row_number: int
    rows_read: int
    rows_written: int
    checkpoint_sequence: int
    last_checkpoint_id: Optional[int] = None


@dataclass
class _BatchState:
    batch_id: int
    source_file_id: int
    status: str
    work_items: Dict[int, _WorkItemState]


@runtime_checkable
class DatabaseAdapter(Protocol):
    """Minimal adapter used by the loader and the fake transactional tests."""

    def begin(self) -> None: ...

    def commit(self) -> None: ...

    def rollback(self) -> None: ...

    def execute(self, command: SqlCommand) -> Sequence[Mapping[str, Any]]: ...

    def executemany(self, command: SqlCommand, parameter_rows: Sequence[Sequence[Any]]) -> None: ...

    def close(self) -> None: ...


def _build_sql_server_connection_string(target: LoaderTarget, *, application_intent: str) -> str:
    validate_target(target)
    if target.mode.strip().upper() != "SCHEMA-TEST":
        raise TargetValidationError("only SCHEMA-TEST can open a SQL connection")
    if application_intent not in {"ReadOnly", "ReadWrite"}:
        raise TargetValidationError("unsupported SQL Server application intent")
    return (
        "DRIVER={ODBC Driver 18 for SQL Server};"
        f"SERVER={target.server};DATABASE={target.database};"
        "Trusted_Connection=yes;"
        "Encrypt=yes;"
        "TrustServerCertificate=yes;"
        f"ApplicationIntent={application_intent};"
        "Connection Timeout=5;"
    )


def _build_sql_server_production_connection_string(
    target: LoaderTarget,
    *,
    application_intent: str,
    explicit_confirmation: bool,
    trust_local_server_certificate: bool = False,
) -> str:
    validate_production_target(target, explicit_confirmation=explicit_confirmation)
    if application_intent not in {"ReadOnly", "ReadWrite"}:
        raise TargetValidationError("unsupported SQL Server application intent")
    if trust_local_server_certificate:
        _validate_local_certificate_exception(target)
    certificate_policy = (
        "TrustServerCertificate=yes;" if trust_local_server_certificate else ""
    )
    return (
        "DRIVER={ODBC Driver 18 for SQL Server};"
        f"SERVER={target.server};DATABASE={target.database};"
        "Trusted_Connection=yes;"
        "Encrypt=yes;"
        f"{certificate_policy}"
        f"ApplicationIntent={application_intent};"
        "Connection Timeout=5;"
    )


def build_sql_server_connection_string(target: LoaderTarget) -> str:
    """Build the fixed, read-only ODBC connection string for B1 SchemaTest validation."""

    return _build_sql_server_connection_string(target, application_intent="ReadOnly")


def build_sql_server_write_connection_string(
    target: LoaderTarget,
    *,
    explicit_confirmation: bool = False,
) -> str:
    """Build the SchemaTest write string only after explicit confirmation."""

    if not explicit_confirmation:
        raise TargetValidationError(
            "explicit SchemaTest write confirmation is required before opening a write connection"
        )
    return _build_sql_server_connection_string(target, application_intent="ReadWrite")


def build_sql_server_production_readonly_connection_string(
    target: LoaderTarget,
    *,
    explicit_confirmation: bool = False,
    trust_local_server_certificate: bool = False,
) -> str:
    """Build the production preflight/reconciliation connection string."""

    return _build_sql_server_production_connection_string(
        target,
        application_intent="ReadOnly",
        explicit_confirmation=explicit_confirmation,
        trust_local_server_certificate=trust_local_server_certificate,
    )


def build_sql_server_production_write_connection_string(
    target: LoaderTarget,
    *,
    explicit_confirmation: bool = False,
    trust_local_server_certificate: bool = False,
) -> str:
    """Build the production write string only after explicit confirmation."""

    return _build_sql_server_production_connection_string(
        target,
        application_intent="ReadWrite",
        explicit_confirmation=explicit_confirmation,
        trust_local_server_certificate=trust_local_server_certificate,
    )


def build_sql_server_transaction_test_write_connection_string(
    target: LoaderTarget,
    *,
    explicit_confirmation: bool = False,
) -> str:
    """Build the write string for the isolated transaction-test database."""

    validate_transaction_test_target(
        target,
        explicit_confirmation=explicit_confirmation,
    )
    return (
        "DRIVER={ODBC Driver 18 for SQL Server};"
        f"SERVER={target.server};DATABASE={target.database};"
        "Trusted_Connection=yes;"
        "Encrypt=yes;"
        "TrustServerCertificate=yes;"
        "ApplicationIntent=ReadWrite;"
        "Connection Timeout=5;"
    )


def build_sql_server_transaction_test_readonly_connection_string(
    target: LoaderTarget,
    *,
    explicit_confirmation: bool = False,
) -> str:
    """Build the read-only connection string used for clone preflight/reconciliation."""

    validate_transaction_test_target(
        target,
        explicit_confirmation=explicit_confirmation,
    )
    return (
        "DRIVER={ODBC Driver 18 for SQL Server};"
        f"SERVER={target.server};DATABASE={target.database};"
        "Trusted_Connection=yes;"
        "Encrypt=yes;"
        "TrustServerCertificate=yes;"
        "ApplicationIntent=ReadOnly;"
        "Connection Timeout=5;"
    )


def _row_value(row: Mapping[str, Any], key: str, default: Any = None) -> Any:
    if key in row:
        return row[key]
    wanted = key.casefold()
    for existing, value in row.items():
        if str(existing).casefold() == wanted:
            return value
    return default


def _one(rows: Sequence[Mapping[str, Any]], operation: str) -> Mapping[str, Any]:
    if len(rows) != 1:
        raise TransactionError(f"{operation} expected one database row, got {len(rows)}")
    return rows[0]


_MISSING = object()


def _required_evidence_value(row: Mapping[str, Any], key: str, operation: str) -> Any:
    value = _row_value(row, key, _MISSING)
    if value is _MISSING or value is None:
        raise TransactionError(f"{operation} returned missing evidence field {key}")
    return value


def _validate_lock_evidence(
    row: Mapping[str, Any],
    *,
    resource: str,
    operation: str,
    expected_mode: str,
) -> Dict[str, Any]:
    """Validate the lock result returned by APPLOCK_MODE on this session.

    ``sys.dm_tran_locks.resource_description`` is intentionally not used:
    SQL Server may expose a hashed application-lock resource description.
    """

    evidence = {
        field: _required_evidence_value(row, field, operation)
        for field in (
            "ReturnCode",
            "Resource",
            "SessionId",
            "TransactionCount",
            "TransactionState",
            "ActualLockMode",
        )
    }
    try:
        return_code = int(evidence["ReturnCode"])
        session_id = int(evidence["SessionId"])
        transaction_count = int(evidence["TransactionCount"])
        transaction_state = int(evidence["TransactionState"])
    except (TypeError, ValueError) as exc:
        raise TransactionError(f"{operation} returned non-numeric session evidence") from exc
    if evidence["Resource"] != resource:
        raise TransactionError(f"{operation} returned an unexpected application-lock resource")
    if session_id <= 0 or transaction_count < 0 or transaction_state not in {-1, 0, 1}:
        raise TransactionError(f"{operation} returned invalid session/transaction evidence")
    if return_code < 0:
        raise ConcurrentIngestionError(
            f"SQL application lock {operation} returned failure code {return_code}"
        )
    actual_mode = str(evidence["ActualLockMode"])
    if actual_mode.casefold() != expected_mode.casefold():
        raise TransactionError(
            f"{operation} expected APPLOCK_MODE {expected_mode!r}, got {actual_mode!r}"
        )
    evidence["ReturnCode"] = return_code
    evidence["SessionId"] = session_id
    evidence["TransactionCount"] = transaction_count
    evidence["TransactionState"] = transaction_state
    return evidence


def _utc_datetime_from_stat(path: Path) -> Optional[datetime]:
    try:
        return datetime.fromtimestamp(path.stat().st_mtime, tz=timezone.utc).replace(tzinfo=None)
    except OSError:
        return None


def _worksheet_kind(source_system: str, name: str) -> str:
    if source_system == "KBA" and name in {"Deckblatt", "Impressum", "Inhaltsverzeichnis"}:
        return "Metadata"
    if source_system == "KBA" and name.startswith("FZ "):
        return "Data"
    if source_system == "BNETZA":
        return "Data"
    if source_system == "BBSR":
        return "Metadata" if name == "Nutzungshinweise" else "Data"
    return "Unknown"


def _map_sql_row_kind(reader_row_kind: str) -> str:
    # The reader intentionally distinguishes the BNetzA grouped header.  The
    # existing SQL CHECK constraint has no GroupedHeader value, so it is
    # retained as Header at the storage boundary.  The original classification
    # remains available in RawRowRecord.reader_row_kind and in the row hash.
    if reader_row_kind == "GroupedHeader":
        return "Header"
    if reader_row_kind not in ALLOWED_SQL_ROW_KINDS:
        raise LoaderError(f"reader emitted unsupported SQL row kind: {reader_row_kind!r}")
    return reader_row_kind


def _validate_mask(mask: bytes, width: int) -> None:
    expected_length = (width + 7) // 8
    if len(mask) != expected_length:
        raise LoaderError(
            f"presence mask length {len(mask)} does not match width {width}"
        )
    if width % 8 and mask[-1] & (0xFF << (width % 8)):
        raise LoaderError("presence mask has non-zero unused high bits")


def _validate_raw_row(record: RawRowRecord, expected_worksheet: WorksheetScan) -> None:
    expected_width = expected_worksheet.source_column_count or len(
        RAW_COLUMNS_BY_SOURCE_SYSTEM[record.source_system_code]
    )
    if record.width != expected_width:
        raise LoaderError(
            f"{record.source_system_code} row has width {record.width}, expected {expected_width}"
        )
    if record.worksheet_name != expected_worksheet.worksheet_name:
        raise LoaderError("row worksheet name does not match registered worksheet")
    if record.worksheet_ordinal != expected_worksheet.worksheet_ordinal:
        raise LoaderError("row worksheet ordinal does not match registered worksheet")
    if record.source_row_number < 1:
        raise LoaderError("source row number must be positive")
    expected_identifier = source_identifier(
        record.source_system_code,
        record.worksheet_ordinal,
        record.source_row_number,
    )
    if record.source_identifier != expected_identifier:
        raise LoaderError("source identifier is not the locked coordinate token")
    if record.source_row_kind not in ALLOWED_SQL_ROW_KINDS:
        raise LoaderError(f"unsupported SQL row kind: {record.source_row_kind!r}")
    _validate_mask(record.source_column_presence_mask, expected_width)
    if len(record.source_row_sha256) != 32:
        raise LoaderError("source row hash must be exactly 32 bytes")
    for cell, value in zip(record.cells, record.values):
        if cell.present and value is None:
            raise LoaderError("present source cell cannot map to SQL NULL")
        if not cell.present and value is not None:
            raise LoaderError("missing source cell cannot map to a text value")
        if value is not None and not isinstance(value, str):
            raise LoaderError("raw positional values must be Unicode text or None")


def scan_workbook(
    path: Path,
    entry: ManifestEntry,
    *,
    worksheet_ordinals: Optional[Sequence[int]] = None,
) -> WorkbookScan:
    """Run a full reader pass and optionally select registered worksheets.

    The reader always scans the complete workbook first.  A bounded load may
    register only the selected worksheet while retaining its full worksheet
    metadata (including the full reported row count) from this scan.
    """

    path = Path(path)
    summary = process_workbook(path, entry)
    source_file = SourceFileRecord(
        source_system_code=entry.source_system,
        source_file_name=entry.filename,
        source_file_sha256=bytes.fromhex(str(summary["sha256"])),
        source_file_size_bytes=int(summary["size"]),
        source_file_last_write_utc=_utc_datetime_from_stat(path),
        source_version_note=f"Approved snapshot {entry.snapshot}; reader manifest verified",
        original_path=str(path.resolve()),
        location_path_sha256=bytes.fromhex(path_identity_hash(str(path.resolve()))),
    )
    worksheet_records: List[WorksheetScan] = []
    for sheet in summary["worksheets"]:
        assert isinstance(sheet, Mapping)
        worksheet_records.append(
            WorksheetScan(
                source_system_code=entry.source_system,
                worksheet_name=str(sheet["worksheet"]),
                worksheet_ordinal=int(sheet["worksheet_ordinal"]),
                worksheet_kind=_worksheet_kind(entry.source_system, str(sheet["worksheet"])),
                reference_date=(
                    date.fromisoformat(str(sheet["reference_date"]))
                    if sheet.get("reference_date") is not None
                    else None
                ),
                header_row_number=(
                    int(sheet["header_row"])
                    if sheet.get("header_row") is not None
                    else None
                ),
                first_used_row_number=(
                    int(sheet["first_source_row"])
                    if sheet.get("first_source_row") is not None
                    else None
                ),
                last_used_row_number=(
                    int(sheet["last_source_row"])
                    if sheet.get("last_source_row") is not None
                    else None
                ),
                reported_row_count=int(sheet["retained_row_count"]),
                has_formula_cells=bool(int(sheet["formula_cells"])),
                metadata_notes=(
                    "Full worksheet metadata retained from the verified source; "
                    "bounded raw selection, when used, is not worksheet completion. "
                    "row_kind GroupedHeader is stored as Header because the existing SQL CHECK excludes GroupedHeader"
                ),
                row_hash_chain_sha256=str(sheet["row_hash_chain_sha256"]),
                presence_mask_chain_sha256=str(sheet["presence_mask_chain_sha256"]),
                row_kind_counts={
                    str(key): int(value)
                    for key, value in dict(sheet["row_kind_counts"]).items()
                },
                source_column_count=int(sheet["expected_width"]),
            )
        )
    if worksheet_ordinals is not None:
        requested = tuple(int(ordinal) for ordinal in worksheet_ordinals)
        if len(set(requested)) != len(requested) or not requested:
            raise LoaderError("worksheet selection must contain unique positive ordinals")
        by_ordinal = {worksheet.worksheet_ordinal: worksheet for worksheet in worksheet_records}
        missing = [ordinal for ordinal in requested if ordinal not in by_ordinal]
        if missing:
            raise LoaderError(f"selected worksheet ordinal is not present: {missing!r}")
        worksheet_records = [by_ordinal[ordinal] for ordinal in requested]
    return WorkbookScan(
        path=path,
        entry=entry,
        source_file=source_file,
        date_system=str(summary["date_system"]),
        worksheets=tuple(worksheet_records),
        summary=summary,
    )


def _scan_row_kind_counts(rows: Sequence[RawRowRecord]) -> Dict[str, int]:
    counts: Dict[str, int] = {}
    for row in rows:
        counts[row.reader_row_kind] = counts.get(row.reader_row_kind, 0) + 1
    return counts


def iter_normalized_rows(
    scan: WorkbookScan,
    *,
    worksheet_ordinals: Optional[Sequence[int]] = None,
    max_source_row_by_ordinal: Optional[Mapping[int, int]] = None,
) -> Iterator[RawRowRecord]:
    """Stream verified rows, optionally bounded to contiguous source prefixes.

    A bounded prefix still verifies the complete workbook hash before and
    after parsing.  It validates source coordinates from row 1 through the
    selected boundary and deliberately skips full-chain comparison because
    the unselected suffix is not part of the emitted row set.
    """

    path = scan.path
    entry = scan.entry
    verify_manifest_file(path, entry)
    before_identity = reader_core._stat_identity(path)
    selected_ordinals = (
        tuple(int(ordinal) for ordinal in worksheet_ordinals)
        if worksheet_ordinals is not None
        else tuple(worksheet.worksheet_ordinal for worksheet in scan.worksheets)
    )
    expected_by_ordinal = {
        worksheet.worksheet_ordinal: worksheet for worksheet in scan.worksheets
    }
    if len(set(selected_ordinals)) != len(selected_ordinals):
        raise LoaderError("worksheet selection contains duplicate ordinals")
    if any(ordinal not in expected_by_ordinal for ordinal in selected_ordinals):
        raise LoaderError("normalized-row selection is not present in the workbook scan")
    limits = {
        int(ordinal): int(limit)
        for ordinal, limit in (max_source_row_by_ordinal or {}).items()
    }
    for ordinal, limit in limits.items():
        if ordinal not in selected_ordinals or limit < 1:
            raise LoaderError("bounded source-row limits must target selected positive ordinals")

    with WorkbookReader(path, entry) as workbook:
        for sheet in workbook.sheets:
            if sheet.ordinal not in selected_ordinals:
                continue
            expected_sheet = expected_by_ordinal[sheet.ordinal]
            if expected_sheet.worksheet_name != sheet.name or expected_sheet.worksheet_ordinal != sheet.ordinal:
                raise LoaderError("worksheet identity changed between scan and load")
            structural_bnetza = entry.source_system == "BNETZA" and entry.width == len(reader_core.BNETZA_HEADER_LABELS)
            structural_kba = (
                entry.source_system == "KBA"
                and sheet.name == "FZ 27.1"
                and entry.worksheets == reader_core.EXPECTED_KBA_WORKSHEETS
            )
            structural_bbsr = entry.source_system == "BBSR"
            bnetza_header_row_number: Optional[int] = None
            kba_header_row_number: Optional[int] = None
            first_row = True
            row_hash_chain = hashlib.sha256()
            presence_mask_chain = hashlib.sha256()
            row_count = 0
            row_kind_counts: Dict[str, int] = {}
            previous_row: Optional[int] = None
            row_limit = limits.get(sheet.ordinal)
            for raw_row in workbook.iter_rows(sheet):
                if row_limit is not None and raw_row.row_number > row_limit:
                    break
                if row_limit is not None:
                    expected_row_number = row_count + 1
                    if raw_row.row_number != expected_row_number:
                        raise LoaderError(
                            f"bounded worksheet {sheet.name!r} skipped source row "
                            f"{expected_row_number}; got {raw_row.row_number}"
                        )
                cells, reader_row_kind, mask, row_hash, _ = reader_core._normalize_row(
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
                if structural_bnetza and reader_core._bnetza_matches_header(cells):
                    if bnetza_header_row_number is not None:
                        raise LoaderError("BNetzA worksheet contains more than one verified header")
                    bnetza_header_row_number = raw_row.row_number
                if structural_kba and reader_core._kba_fz271_matches_header(cells):
                    if kba_header_row_number is not None:
                        raise LoaderError("KBA worksheet contains more than one verified header")
                    kba_header_row_number = raw_row.row_number
                if previous_row is not None and raw_row.row_number <= previous_row:
                    raise LoaderError("source row coordinates are not unique and monotonic")
                previous_row = raw_row.row_number
                first_row = False
                values = tuple(cell.value if cell.present else None for cell in cells)
                record = RawRowRecord(
                    source_system_code=entry.source_system,
                    worksheet_name=sheet.name,
                    worksheet_ordinal=sheet.ordinal,
                    source_row_number=raw_row.row_number,
                    source_identifier=source_identifier(
                        entry.source_system, sheet.ordinal, raw_row.row_number
                    ),
                    source_row_kind=_map_sql_row_kind(reader_row_kind),
                    reader_row_kind=reader_row_kind,
                    source_column_presence_mask=mask,
                    source_row_sha256=row_hash,
                    values=values,
                    cells=cells,
                    reference_date=expected_sheet.reference_date,
                )
                _validate_raw_row(record, expected_sheet)
                row_hash_chain.update(row_hash)
                presence_mask_chain.update(mask)
                row_count += 1
                row_kind_counts[reader_row_kind] = row_kind_counts.get(reader_row_kind, 0) + 1
                yield record
            if row_limit is None:
                if row_count != expected_sheet.reported_row_count:
                    raise LoaderError(
                        f"worksheet {sheet.name!r} row count changed between scan and load"
                    )
                if row_hash_chain.hexdigest() != expected_sheet.row_hash_chain_sha256:
                    raise LoaderError(f"worksheet {sheet.name!r} row hash chain changed during load")
                if presence_mask_chain.hexdigest() != expected_sheet.presence_mask_chain_sha256:
                    raise LoaderError(f"worksheet {sheet.name!r} presence-mask chain changed during load")
                if row_kind_counts != dict(expected_sheet.row_kind_counts):
                    raise LoaderError(f"worksheet {sheet.name!r} row-kind counts changed during load")
            elif row_count != row_limit:
                raise LoaderError(
                    f"bounded worksheet {sheet.name!r} ended at row {row_count}, "
                    f"before requested boundary {row_limit}"
                )
    after_identity = reader_core._stat_identity(path)
    after_hash = reader_core._sha256_file(path).lower()
    if before_identity != after_identity or after_hash != entry.sha256.lower():
        raise LoaderError(f"source workbook changed during normalized load: {path.name}")


def _source_file_registration_command(record: SourceFileRecord) -> SqlCommand:
    return SqlCommand(
        "register_source_file",
        """
SET NOCOUNT ON;
DECLARE @SourceFileId bigint;
SELECT @SourceFileId = SourceFileId
FROM ctl.SourceFiles WITH (UPDLOCK, HOLDLOCK)
WHERE SourceSystemCode = ? AND SourceFileSha256 = ?;
IF @SourceFileId IS NULL
BEGIN
    INSERT ctl.SourceFiles
        (SourceSystemCode, SourceFileName, SourceFileSha256,
         SourceFileSizeBytes, SourceFileLastWriteUtc, SourceVersionNote)
    VALUES (?, ?, ?, ?, ?, ?);
    SET @SourceFileId = CONVERT(bigint, SCOPE_IDENTITY());
END;
SELECT SourceFileId, SourceSystemCode, SourceFileName, SourceFileSha256,
       SourceFileSizeBytes, SourceFileLastWriteUtc, SourceVersionNote
FROM ctl.SourceFiles
WHERE SourceFileId = @SourceFileId;
""",
        (
            record.source_system_code,
            record.source_file_sha256,
            record.source_system_code,
            record.source_file_name,
            record.source_file_sha256,
            record.source_file_size_bytes,
            record.source_file_last_write_utc,
            record.source_version_note,
        ),
    )


def _source_hash_command(source_file_id: int, record: SourceFileRecord) -> SqlCommand:
    return SqlCommand(
        "register_source_hash_observation",
        """
SET NOCOUNT ON;
DECLARE @HashId bigint;
SELECT @HashId = SourceFileHashId
FROM ctl.SourceFileHashes WITH (UPDLOCK, HOLDLOCK)
WHERE SourceFileId = ? AND HashAlgorithm = 'SHA-256' AND HashValue = ?;
IF @HashId IS NULL
BEGIN
    INSERT ctl.SourceFileHashes
        (SourceFileId, HashAlgorithm, HashValue, IsVerified, HashSource, VerificationNote)
    VALUES (?, 'SHA-256', ?, 1, ?, ?);
    SET @HashId = CONVERT(bigint, SCOPE_IDENTITY());
END;
SELECT SourceFileHashId, SourceFileId, HashAlgorithm, HashValue,
       IsVerified, HashSource, VerificationNote
FROM ctl.SourceFileHashes
WHERE SourceFileHashId = @HashId;
""",
        (
            source_file_id,
            record.source_file_sha256,
            source_file_id,
            record.source_file_sha256,
            "raw_loader.manifest",
            "SHA-256 matched the approved manifest before and after reader processing",
        ),
    )


def _source_location_command(source_file_id: int, record: SourceFileRecord) -> SqlCommand:
    return SqlCommand(
        "register_source_location",
        """
SET NOCOUNT ON;
DECLARE @LocationId bigint;
SELECT @LocationId = SourceFileLocationId
FROM ctl.SourceFileLocations WITH (UPDLOCK, HOLDLOCK)
WHERE SourceFileId = ? AND LocationPathSha256 = ?;
IF @LocationId IS NULL
BEGIN
    INSERT ctl.SourceFileLocations
        (SourceFileId, OriginalPath, LocationPathSha256, LocationType, IsCurrent)
    VALUES (?, ?, ?, 'Original', 1);
    SET @LocationId = CONVERT(bigint, SCOPE_IDENTITY());
END;
SELECT SourceFileLocationId, SourceFileId, OriginalPath,
       LocationPathSha256, LocationType, IsCurrent
FROM ctl.SourceFileLocations
WHERE SourceFileLocationId = @LocationId;
""",
        (
            source_file_id,
            record.location_path_sha256,
            source_file_id,
            record.original_path,
            record.location_path_sha256,
        ),
    )


def _worksheet_command(source_file_id: int, worksheet: WorksheetScan) -> SqlCommand:
    return SqlCommand(
        "register_source_worksheet",
        """
SET NOCOUNT ON;
DECLARE @WorksheetId bigint;
SELECT @WorksheetId = SourceWorksheetId
FROM ctl.SourceWorksheets WITH (UPDLOCK, HOLDLOCK)
WHERE SourceFileId = ? AND (WorksheetName = ? OR WorksheetOrdinal = ?);
IF @WorksheetId IS NULL
BEGIN
    INSERT ctl.SourceWorksheets
        (SourceFileId, WorksheetName, WorksheetOrdinal, WorksheetKind,
         ReferenceDate, HeaderRowNumber, FirstUsedRowNumber, LastUsedRowNumber,
         ReportedRowCount, HasFormulaCells, MetadataNotes)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?);
    SET @WorksheetId = CONVERT(bigint, SCOPE_IDENTITY());
END;
SELECT SourceWorksheetId, SourceFileId, WorksheetName, WorksheetOrdinal,
       WorksheetKind, ReferenceDate, HeaderRowNumber, FirstUsedRowNumber,
       LastUsedRowNumber, ReportedRowCount, HasFormulaCells, MetadataNotes
FROM ctl.SourceWorksheets
WHERE SourceWorksheetId = @WorksheetId;
""",
        (
            source_file_id,
            worksheet.worksheet_name,
            worksheet.worksheet_ordinal,
            source_file_id,
            worksheet.worksheet_name,
            worksheet.worksheet_ordinal,
            worksheet.worksheet_kind,
            worksheet.reference_date,
            worksheet.header_row_number,
            worksheet.first_used_row_number,
            worksheet.last_used_row_number,
            worksheet.reported_row_count,
            worksheet.has_formula_cells,
            worksheet.metadata_notes,
        ),
    )


def _source_lock_command(
    source_file_id: int,
    target: LoaderTarget,
    *,
    resource_key: Optional[str] = None,
) -> SqlCommand:
    # sp_getapplock is a session-level lock, so it protects concurrent loader
    # processes sharing the same target instance as well as the in-process lock.
    resource = f"GermanyEVCharging.raw-loader.v1|{target.database}|{resource_key or source_file_id}"
    return SqlCommand(
        "acquire_source_lock",
        """
SET NOCOUNT ON;
DECLARE @Resource nvarchar(255) = ?;
DECLARE @ReturnCode int;
EXEC @ReturnCode = sys.sp_getapplock
    @Resource = @Resource,
    @LockMode = 'Exclusive',
    @LockOwner = 'Session',
    @LockTimeout = 0,
    @DbPrincipal = 'public';
SELECT
    @ReturnCode AS ReturnCode,
    @Resource AS Resource,
    CONVERT(bigint, @@SPID) AS SessionId,
    CONVERT(int, @@TRANCOUNT) AS TransactionCount,
    CONVERT(int, XACT_STATE()) AS TransactionState,
    APPLOCK_MODE(N'public', @Resource, N'Session') AS ActualLockMode;
""",
        (resource,),
    )


def _release_source_lock_command(
    source_file_id: int,
    target: LoaderTarget,
    *,
    resource_key: Optional[str] = None,
) -> SqlCommand:
    resource = f"GermanyEVCharging.raw-loader.v1|{target.database}|{resource_key or source_file_id}"
    return SqlCommand(
        "release_source_lock",
        """
SET NOCOUNT ON;
DECLARE @Resource nvarchar(255) = ?;
DECLARE @ReturnCode int;
EXEC @ReturnCode = sys.sp_releaseapplock
    @Resource = @Resource,
    @LockOwner = 'Session',
    @DbPrincipal = 'public';
SELECT
    @ReturnCode AS ReturnCode,
    @Resource AS Resource,
    CONVERT(bigint, @@SPID) AS SessionId,
    CONVERT(int, @@TRANCOUNT) AS TransactionCount,
    CONVERT(int, XACT_STATE()) AS TransactionState,
    APPLOCK_MODE(N'public', @Resource, N'Session') AS ActualLockMode;
""",
        (resource,),
    )


def _batch_command(source_file_id: int) -> SqlCommand:
    return SqlCommand(
        "prepare_ingestion_batch",
        """
SET NOCOUNT ON;
DECLARE @BatchId bigint;
SELECT TOP (1) @BatchId = IngestionBatchId
FROM ctl.IngestionBatches WITH (UPDLOCK, HOLDLOCK)
WHERE SourceFileId = ? AND BatchStatus IN ('Pending', 'Running', 'Failed')
ORDER BY IngestionBatchId DESC;
IF @BatchId IS NULL
BEGIN
    INSERT ctl.IngestionBatches
        (SourceFileId, BatchStatus, LoaderName, LoaderVersion, StartedUtc)
    VALUES (?, 'Pending', ?, ?, SYSUTCDATETIME());
    SET @BatchId = CONVERT(bigint, SCOPE_IDENTITY());
END;
SELECT IngestionBatchId, SourceFileId, BatchStatus, RowsRead, RowsWritten
FROM ctl.IngestionBatches
WHERE IngestionBatchId = @BatchId;
""",
        (source_file_id, source_file_id, LOADER_NAME, LOADER_VERSION),
    )


def _work_item_command(batch_id: int, source_file_id: int, worksheet_id: int, ordinal: int) -> SqlCommand:
    return SqlCommand(
        "prepare_ingestion_work_item",
        """
SET NOCOUNT ON;
DECLARE @WorkItemId bigint;
SELECT @WorkItemId = IngestionWorkItemId
FROM ctl.IngestionWorkItems WITH (UPDLOCK, HOLDLOCK)
WHERE IngestionBatchId = ? AND SourceFileId = ? AND SourceWorksheetId = ?;
IF @WorkItemId IS NULL
BEGIN
    INSERT ctl.IngestionWorkItems
        (IngestionBatchId, SourceFileId, SourceWorksheetId, WorkItemOrdinal)
    VALUES (?, ?, ?, ?);
    SET @WorkItemId = CONVERT(bigint, SCOPE_IDENTITY());
END;
SELECT wi.IngestionWorkItemId, wi.IngestionBatchId, wi.SourceFileId,
       wi.SourceWorksheetId, wi.WorkItemStatus, wi.LastCommittedRowNumber,
       wi.RowsRead, wi.RowsWritten,
       COALESCE((SELECT MAX(CheckpointSequence)
                 FROM ctl.IngestionCheckpoints AS cp
                 WHERE cp.IngestionWorkItemId = wi.IngestionWorkItemId), 0)
           AS CheckpointSequence
FROM ctl.IngestionWorkItems AS wi
WHERE wi.IngestionWorkItemId = @WorkItemId;
""",
        (
            batch_id,
            source_file_id,
            worksheet_id,
            batch_id,
            source_file_id,
            worksheet_id,
            ordinal,
        ),
    )


def _mark_batch_running_command(batch_id: int) -> SqlCommand:
    return SqlCommand(
        "mark_batch_running",
        """
UPDATE ctl.IngestionBatches
SET BatchStatus = 'Running', StartedUtc = COALESCE(StartedUtc, SYSUTCDATETIME()),
    ErrorMessage = NULL
WHERE IngestionBatchId = ?;
""",
        (batch_id,),
    )


def _mark_work_item_running_command(work_item_id: int) -> SqlCommand:
    return SqlCommand(
        "mark_work_item_running",
        """
UPDATE ctl.IngestionWorkItems
SET WorkItemStatus = CASE WHEN WorkItemStatus = 'Completed' THEN WorkItemStatus ELSE 'Running' END,
    ErrorMessage = NULL
WHERE IngestionWorkItemId = ?;
""",
        (work_item_id,),
    )


def _existing_row_command(record: RawRowRecord, source_file_id: int, worksheet_id: int) -> SqlCommand:
    table = RAW_TABLE_BY_SOURCE_SYSTEM[record.source_system_code]
    extra = (
        ", ReferenceDate, WorksheetName, SourceColumnCount"
        if record.source_system_code == "BBSR"
        else ", ReferenceDate, WorksheetName"
        if record.source_system_code == "KBA"
        else ""
    )
    return SqlCommand(
        "find_existing_raw_row",
        f"""
SELECT SourceFileId, SourceWorksheetId, IngestionBatchId,
       IngestionWorkItemId, IngestionCheckpointId, SourceIdentifier,
       SourceRowNumber, SourceRowKind, SourceColumnPresenceMask,
       SourceRowSha256{extra}, {', '.join(RAW_COLUMNS_BY_SOURCE_SYSTEM[record.source_system_code])}
FROM {table}
WHERE SourceFileId = ? AND SourceWorksheetId = ? AND SourceRowNumber = ?;
""",
        (source_file_id, worksheet_id, record.source_row_number),
    )


def _checkpoint_command(state: _WorkItemState, row: RawRowRecord, rows_read: int, rows_written: int) -> SqlCommand:
    return SqlCommand(
        "insert_checkpoint",
        """
INSERT ctl.IngestionCheckpoints
    (IngestionWorkItemId, CheckpointSequence, CheckpointRowNumber,
     RowsRead, RowsWritten)
OUTPUT INSERTED.IngestionCheckpointId
VALUES (?, ?, ?, ?, ?);
""",
        (
            state.work_item_id,
            state.checkpoint_sequence + 1,
            row.source_row_number,
            rows_read,
            rows_written,
        ),
    )


def build_raw_insert_command(record: RawRowRecord, *, source_file_id: int, worksheet_id: int, batch_id: int, work_item_id: int, checkpoint_id: int) -> SqlCommand:
    """Build a fixed-column, fully parameterized raw insert command."""

    columns = [
        "SourceFileId",
        "SourceWorksheetId",
        "IngestionBatchId",
        "IngestionWorkItemId",
        "IngestionCheckpointId",
        "SourceIdentifier",
    ]
    parameters: List[Any] = [
        source_file_id,
        worksheet_id,
        batch_id,
        work_item_id,
        checkpoint_id,
        record.source_identifier,
    ]
    if record.source_system_code in {"KBA", "BBSR"}:
        columns.append("ReferenceDate")
        parameters.append(record.reference_date)
        columns.append("WorksheetName")
        parameters.append(record.worksheet_name)
    if record.source_system_code == "BBSR":
        columns.append("SourceColumnCount")
        parameters.append(record.width)
    columns.extend(
        [
            "SourceRowNumber",
            "SourceRowKind",
            "SourceColumnPresenceMask",
            "SourceRowSha256",
        ]
    )
    parameters.extend(
        [
            record.source_row_number,
            record.source_row_kind,
            record.source_column_presence_mask,
            record.source_row_sha256,
        ]
    )
    storage_columns = RAW_COLUMNS_BY_SOURCE_SYSTEM[record.source_system_code]
    storage_values = record.values + (None,) * (len(storage_columns) - record.width)
    if len(storage_values) != len(storage_columns):
        raise LoaderError(
            f"{record.source_system_code} row width {record.width} exceeds storage width {len(storage_columns)}"
        )
    parameters.extend(storage_values)
    columns.extend(storage_columns)
    table = RAW_TABLE_BY_SOURCE_SYSTEM[record.source_system_code]
    command_name = f"insert_raw_{record.source_system_code.casefold()}_row"
    return SqlCommand(
        command_name,
        f"INSERT INTO {table} ({', '.join(columns)}) VALUES ({', '.join('?' for _ in columns)});",
        tuple(parameters),
    )


def _update_work_item_checkpoint_command(state: _WorkItemState, row_number: int, rows_read: int, rows_written: int) -> SqlCommand:
    return SqlCommand(
        "update_work_item_after_checkpoint",
        """
UPDATE ctl.IngestionWorkItems
SET LastCommittedRowNumber = ?, RowsRead = ?, RowsWritten = ?,
    LastCheckpointUtc = SYSUTCDATETIME(), WorkItemStatus = 'Running', ErrorMessage = NULL
WHERE IngestionWorkItemId = ?;
""",
        (row_number, rows_read, rows_written, state.work_item_id),
    )


def _complete_work_item_command(state: _WorkItemState, rows_read: int, rows_written: int) -> SqlCommand:
    return SqlCommand(
        "complete_work_item",
        """
UPDATE ctl.IngestionWorkItems
SET WorkItemStatus = 'Completed', RowsRead = ?, RowsWritten = ?, ErrorMessage = NULL
WHERE IngestionWorkItemId = ?;
""",
        (rows_read, rows_written, state.work_item_id),
    )


def _fail_work_item_command(work_item_id: int, message: str) -> SqlCommand:
    return SqlCommand(
        "fail_work_item",
        "UPDATE ctl.IngestionWorkItems SET WorkItemStatus = 'Failed', ErrorMessage = ? WHERE IngestionWorkItemId = ?;",
        (message[:4000], work_item_id),
    )


def _update_batch_counters_command(batch_id: int, rows_read_delta: int, rows_written_delta: int) -> SqlCommand:
    return SqlCommand(
        "update_batch_counters",
        """
UPDATE ctl.IngestionBatches
SET RowsRead = RowsRead + ?, RowsWritten = RowsWritten + ?,
    LastCheckpointUtc = SYSUTCDATETIME()
WHERE IngestionBatchId = ?;
""",
        (rows_read_delta, rows_written_delta, batch_id),
    )


def _complete_batch_command(batch_id: int) -> SqlCommand:
    return SqlCommand(
        "complete_batch",
        """
UPDATE b
SET BatchStatus = 'Completed', CompletedUtc = SYSUTCDATETIME(),
    RowsRead = COALESCE((SELECT SUM(RowsRead) FROM ctl.IngestionWorkItems WHERE IngestionBatchId = b.IngestionBatchId), 0),
    RowsWritten = COALESCE((SELECT SUM(RowsWritten) FROM ctl.IngestionWorkItems WHERE IngestionBatchId = b.IngestionBatchId), 0),
    ErrorMessage = NULL
FROM ctl.IngestionBatches AS b
WHERE b.IngestionBatchId = ?;
""",
        (batch_id,),
    )


def _fail_batch_command(batch_id: int, message: str) -> SqlCommand:
    return SqlCommand(
        "fail_batch",
        "UPDATE ctl.IngestionBatches SET BatchStatus = 'Failed', ErrorMessage = ? WHERE IngestionBatchId = ?;",
        (message[:4000], batch_id),
    )


def _same_existing_row(existing: Mapping[str, Any], record: RawRowRecord) -> bool:
    stored_hash = _row_value(existing, "SourceRowSha256")
    if stored_hash is not None and bytes(stored_hash) != record.source_row_sha256:
        return False
    if stored_hash is None and any(cell.formula is not None for cell in record.cells):
        # The current schema does not store formula expressions.  A null stored
        # hash cannot prove formula identity, so fail closed for that case.
        return False
    if _row_value(existing, "SourceIdentifier") != record.source_identifier:
        return False
    if int(_row_value(existing, "SourceRowNumber", -1)) != record.source_row_number:
        return False
    if _row_value(existing, "SourceRowKind") != record.source_row_kind:
        return False
    stored_mask = _row_value(existing, "SourceColumnPresenceMask")
    if stored_mask is None or bytes(stored_mask) != record.source_column_presence_mask:
        return False
    if record.source_system_code in {"KBA", "BBSR"}:
        if _row_value(existing, "WorksheetName") != record.worksheet_name:
            return False
        if _row_value(existing, "ReferenceDate") != record.reference_date:
            return False
    if record.source_system_code == "BBSR":
        if int(_row_value(existing, "SourceColumnCount", -1)) != record.width:
            return False
    columns = RAW_COLUMNS_BY_SOURCE_SYSTEM[record.source_system_code]
    expected_values = record.values + (None,) * (len(columns) - record.width)
    return tuple(_row_value(existing, column) for column in columns) == expected_values


def _existing_row_conflict_message(record: RawRowRecord) -> str:
    return (
        "immutable raw-row conflict at "
        f"{record.source_system_code}|file-coordinate=({record.source_row_number}, "
        f"{record.worksheet_ordinal})|{record.source_identifier}"
    )


class _PyodbcAdapter:
    """Small DB-API adapter; imported and constructed only on explicit SchemaTest use."""

    def __init__(self, connection: Any) -> None:
        self.connection = connection
        self.transaction_count = 0
        self.commit_count = 0
        self.rollback_count = 0
        self.write_attempted = False
        self.unknown_commit_outcome = False
        self.connected_identity: Dict[str, Any] = {}

    def begin(self) -> None:
        # pyodbc starts a transaction on the first statement when autocommit is
        # false.  The explicit method keeps the protocol and fake deterministic.
        self.transaction_count += 1
        return None

    def commit(self) -> None:
        try:
            self.connection.commit()
        except Exception as exc:
            # A driver can raise after SQL Server has accepted the commit.  Do
            # not let callers turn that ambiguous state into a claim of zero
            # writes; the orchestration layer will reconcile the database
            # before permitting a retry.
            self.unknown_commit_outcome = True
            raise CommitOutcomeUnknownError(
                "database commit outcome is unknown; reconcile committed state before retry"
            ) from exc
        self.commit_count += 1

    def rollback(self) -> None:
        self.connection.rollback()
        self.rollback_count += 1

    def close(self) -> None:
        self.connection.close()

    def execute(self, command: SqlCommand) -> Sequence[Mapping[str, Any]]:
        if not command.sql.lstrip().casefold().startswith("select"):
            self.write_attempted = True
        cursor = self.connection.cursor()
        cursor.execute(command.sql, command.parameters)
        try:
            rows = cursor.fetchall()
        except Exception:
            return ()
        columns = [str(column[0]) for column in cursor.description or ()]
        return tuple(dict(zip(columns, row)) for row in rows)

    def executemany(self, command: SqlCommand, parameter_rows: Sequence[Sequence[Any]]) -> None:
        cursor = self.connection.cursor()
        self.write_attempted = True
        cursor.executemany(command.sql, parameter_rows)


def _connect_sql_server_with_identity(
    target: LoaderTarget,
    connection_string: str,
    *,
    autocommit: bool = False,
    expected_database: str,
    allowed_server_aliases: frozenset[str],
    expected_machine: str,
    expected_instance: str,
    expected_login: str,
    target_kind: str,
) -> DatabaseAdapter:
    """Open a connection and apply an explicit identity gate."""

    try:
        import pyodbc  # type: ignore
    except ImportError as exc:
        raise LoaderError(
            "pyodbc is optional and is not installed; no SQL connection was opened"
        ) from exc
    connection = pyodbc.connect(connection_string, autocommit=autocommit)
    adapter = _PyodbcAdapter(connection)
    try:
        identity_rows = adapter.execute(
            SqlCommand(
                "validate_connected_target",
                """
                SELECT
                    @@SERVERNAME AS ServerName,
                    CONVERT(nvarchar(128), SERVERPROPERTY('MachineName')) AS MachineName,
                    CONVERT(nvarchar(128), SERVERPROPERTY('InstanceName')) AS InstanceName,
                    DB_NAME() AS DatabaseName,
                    SUSER_SNAME() AS LoginName;
                """,
                (),
            )
        )
        identity = _one(identity_rows, "validate_connected_target")
        if str(_row_value(identity, "DatabaseName")) != expected_database:
            raise TargetValidationError(
                f"connected database does not match requested {target_kind} database"
            )
        connected_server = str(_row_value(identity, "ServerName")).casefold()
        canonical_server = f"{expected_machine}\\{expected_instance}".casefold()
        if connected_server not in {
            target.server.casefold(),
            canonical_server,
            *allowed_server_aliases,
        }:
            raise TargetValidationError(
                f"connected server does not match requested {target_kind} server"
            )
        if str(_row_value(identity, "MachineName")).casefold() != expected_machine.casefold():
            raise TargetValidationError(
                f"connected machine does not match requested {target_kind} machine"
            )
        if str(_row_value(identity, "InstanceName")).casefold() != expected_instance.casefold():
            raise TargetValidationError(
                f"connected instance does not match requested {target_kind} instance"
            )
        if str(_row_value(identity, "LoginName")).casefold() != expected_login.casefold():
            raise TargetValidationError(
                f"connected Windows login does not match the approved {target_kind} login"
            )
        adapter.connected_identity = dict(identity)
    except Exception:
        try:
            connection.close()
        finally:
            raise
    return adapter


def _connect_sql_server_with_string(target: LoaderTarget, connection_string: str) -> DatabaseAdapter:
    """Open a SchemaTest connection and apply its existing identity gate."""

    return _connect_sql_server_with_identity(
        target,
        connection_string,
        autocommit=False,
        expected_database=ALLOWED_SCHEMA_TEST_DATABASE,
        allowed_server_aliases=ALLOWED_SCHEMA_TEST_SERVER_ALIASES,
        expected_machine=ALLOWED_SCHEMA_TEST_MACHINE,
        expected_instance=ALLOWED_SCHEMA_TEST_INSTANCE,
        expected_login=ALLOWED_SCHEMA_TEST_LOGIN,
        target_kind="SchemaTest",
    )


def _connect_production_sql_server_with_string(
    target: LoaderTarget,
    connection_string: str,
    *,
    explicit_confirmation: bool,
    application_intent: str,
    trust_local_server_certificate: bool = False,
) -> DatabaseAdapter:
    validate_production_target(target, explicit_confirmation=explicit_confirmation)
    if trust_local_server_certificate:
        _validate_local_certificate_exception(target)
    return _connect_sql_server_with_identity(
        target,
        connection_string,
        autocommit=False,
        expected_database=PRODUCTION_DATABASE,
        allowed_server_aliases=ALLOWED_PRODUCTION_SERVER_ALIASES,
        expected_machine=ALLOWED_PRODUCTION_MACHINE,
        expected_instance=ALLOWED_PRODUCTION_INSTANCE,
        expected_login=ALLOWED_PRODUCTION_LOGIN,
        target_kind=f"Production {application_intent}",
    )


def connect_sql_server(target: LoaderTarget) -> DatabaseAdapter:
    """Create a read-only SchemaTest connection with lazy ``pyodbc`` loading."""

    return _connect_sql_server_with_string(
        target,
        build_sql_server_connection_string(target),
    )


def connect_sql_server_for_write(
    target: LoaderTarget,
    *,
    explicit_confirmation: bool = False,
) -> DatabaseAdapter:
    """Create the explicitly confirmed, write-capable local SchemaTest connection."""

    return _connect_sql_server_with_string(
        target,
        build_sql_server_write_connection_string(
            target,
            explicit_confirmation=explicit_confirmation,
        ),
    )


def connect_sql_server_for_production_readonly(
    target: LoaderTarget,
    *,
    explicit_confirmation: bool = False,
    trust_local_server_certificate: bool = False,
) -> DatabaseAdapter:
    """Open the independently gated production read-only connection."""

    return _connect_production_sql_server_with_string(
        target,
        build_sql_server_production_readonly_connection_string(
            target,
            explicit_confirmation=explicit_confirmation,
            trust_local_server_certificate=trust_local_server_certificate,
        ),
        explicit_confirmation=explicit_confirmation,
        application_intent="ReadOnly",
        trust_local_server_certificate=trust_local_server_certificate,
    )


def connect_sql_server_for_production_write(
    target: LoaderTarget,
    *,
    explicit_confirmation: bool = False,
    trust_local_server_certificate: bool = False,
) -> DatabaseAdapter:
    """Open the production write connection only after explicit confirmation."""

    return _connect_production_sql_server_with_string(
        target,
        build_sql_server_production_write_connection_string(
            target,
            explicit_confirmation=explicit_confirmation,
            trust_local_server_certificate=trust_local_server_certificate,
        ),
        explicit_confirmation=explicit_confirmation,
        application_intent="ReadWrite",
        trust_local_server_certificate=trust_local_server_certificate,
    )


def connect_sql_server_for_transaction_test(
    target: LoaderTarget,
    *,
    explicit_confirmation: bool = False,
) -> DatabaseAdapter:
    """Open the separately authorized TransactionTest write connection."""

    validate_transaction_test_target(
        target,
        explicit_confirmation=explicit_confirmation,
    )
    return _connect_sql_server_with_identity(
        target,
        build_sql_server_transaction_test_write_connection_string(
            target,
            explicit_confirmation=explicit_confirmation,
        ),
        autocommit=False,
        expected_database=ALLOWED_TRANSACTION_TEST_DATABASE,
        allowed_server_aliases=ALLOWED_TRANSACTION_TEST_SERVER_ALIASES,
        expected_machine=ALLOWED_SCHEMA_TEST_MACHINE,
        expected_instance=ALLOWED_SCHEMA_TEST_INSTANCE,
        expected_login=ALLOWED_SCHEMA_TEST_LOGIN,
        target_kind="TransactionTest",
    )


def connect_sql_server_for_transaction_test_readonly(
    target: LoaderTarget,
    *,
    explicit_confirmation: bool = False,
) -> DatabaseAdapter:
    """Open the independent read-only TransactionTest validation connection."""

    validate_transaction_test_target(
        target,
        explicit_confirmation=explicit_confirmation,
    )
    return _connect_sql_server_with_identity(
        target,
        build_sql_server_transaction_test_readonly_connection_string(
            target,
            explicit_confirmation=explicit_confirmation,
        ),
        autocommit=False,
        expected_database=ALLOWED_TRANSACTION_TEST_DATABASE,
        allowed_server_aliases=ALLOWED_TRANSACTION_TEST_SERVER_ALIASES,
        expected_machine=ALLOWED_SCHEMA_TEST_MACHINE,
        expected_instance=ALLOWED_SCHEMA_TEST_INSTANCE,
        expected_login=ALLOWED_SCHEMA_TEST_LOGIN,
        target_kind="TransactionTest",
    )


def connect_sql_server_for_transaction_test_observer(
    target: LoaderTarget,
    *,
    explicit_confirmation: bool = False,
) -> DatabaseAdapter:
    """Open a fresh SELECT-only observer connection in autocommit mode.

    This connection is intentionally separate from state readers and loader
    connections.  SQL Server/ODBC must not be switched to autocommit after a
    SELECT has already opened a transaction on the connection.
    """

    validate_transaction_test_target(
        target,
        explicit_confirmation=explicit_confirmation,
    )
    return _connect_sql_server_with_identity(
        target,
        build_sql_server_transaction_test_readonly_connection_string(
            target,
            explicit_confirmation=explicit_confirmation,
        ),
        autocommit=True,
        expected_database=ALLOWED_TRANSACTION_TEST_DATABASE,
        allowed_server_aliases=ALLOWED_TRANSACTION_TEST_SERVER_ALIASES,
        expected_machine=ALLOWED_SCHEMA_TEST_MACHINE,
        expected_instance=ALLOWED_SCHEMA_TEST_INSTANCE,
        expected_login=ALLOWED_SCHEMA_TEST_LOGIN,
        target_kind="TransactionTest observer",
    )


_PROCESS_LOCKS: MutableMapping[str, threading.Lock] = {}
_PROCESS_LOCKS_GUARD = threading.Lock()


@contextmanager
def _source_process_lock(key: str) -> Iterator[None]:
    with _PROCESS_LOCKS_GUARD:
        lock = _PROCESS_LOCKS.setdefault(key, threading.Lock())
    if not lock.acquire(blocking=False):
        raise ConcurrentIngestionError(f"source is already being ingested: {key}")
    try:
        yield
    finally:
        lock.release()


class SqlRawLoader:
    """Register and ingest one verified workbook with bounded transactions."""

    def __init__(
        self,
        adapter: DatabaseAdapter,
        target: LoaderTarget,
        *,
        batch_size: int = 1000,
        logger: Optional[logging.Logger] = None,
        _transaction_test_authorized: bool = False,
        _production_write_authorized: bool = False,
    ) -> None:
        if _transaction_test_authorized:
            validate_transaction_test_target(target, explicit_confirmation=True)
        elif _production_write_authorized:
            validate_production_target(target, explicit_confirmation=True)
        else:
            validate_target(target)
        if target.mode.strip().upper() not in {"SCHEMA-TEST", "TRANSACTION-TEST", "PRODUCTION"}:
            raise TargetValidationError(
                "SqlRawLoader requires an explicit SchemaTest, Production, or dedicated TransactionTest target"
            )
        if target.mode.strip().upper() == "PRODUCTION" and not _production_write_authorized:
            raise TargetValidationError(
                "production writes require the dedicated production authorization gate"
            )
        if batch_size <= 0:
            raise ValueError("batch_size must be positive")
        self.adapter = adapter
        self.target = target
        self.batch_size = batch_size
        self.logger = logger or LOGGER
        self._transaction_test_authorized = _transaction_test_authorized
        self._production_write_authorized = _production_write_authorized
        self.last_lock_evidence: Dict[str, Any] = {}
        self.last_acquire_lock_evidence: Dict[str, Any] = {}
        self.last_cleanup_error: Optional[str] = None
        self.last_transaction_evidence: Dict[str, Any] = {}
        self.transaction_evidence_history: List[Dict[str, Any]] = []
        self.transaction_outcome_uncertain = False
        self.manual_resolution_required = False
        self._active_transaction = False
        self._adapter_closed_after_uncertainty = False

    def _log_event(self, level: str, event: str, **fields: Any) -> None:
        payload = {
            "event": event,
            "loader": LOADER_NAME,
            "loader_version": LOADER_VERSION,
            **fields,
        }
        getattr(self.logger, level)(json.dumps(payload, ensure_ascii=False, sort_keys=True, default=str))

    def _execute(self, command: SqlCommand) -> Sequence[Mapping[str, Any]]:
        self._log_event(
            "debug",
            "sql_command",
            command=command.name,
            parameter_count=len(command.parameters),
        )
        return self.adapter.execute(command)

    def _begin_transaction(self, operation: str) -> None:
        if self.transaction_outcome_uncertain or self.manual_resolution_required:
            raise TransactionResolutionRequiredError(
                f"manual resolution is required before starting {operation}"
            )
        if self._active_transaction:
            raise TransactionError(f"cannot start nested transaction for {operation}")
        self.adapter.begin()
        self._active_transaction = True

    def _record_transaction_evidence(self, evidence: Dict[str, Any]) -> None:
        self.last_transaction_evidence = dict(evidence)
        self.transaction_evidence_history.append(dict(evidence))

    def _close_uncertain_adapter(self, operation: str, original: BaseException) -> None:
        """Close an affected connection without replacing the original error."""

        self.transaction_outcome_uncertain = True
        self.manual_resolution_required = True
        self._active_transaction = False
        evidence = {
            "operation": operation,
            "status": "UNKNOWN",
            "commit_outcome": "UNKNOWN" if operation.endswith("commit") else "NOT_ATTEMPTED",
            "rollback_attempted": False,
            "rollback_completed": False,
            "original_error_type": type(original).__name__,
            "original_error": str(original),
        }
        try:
            self.adapter.close()
        except Exception as close_error:
            evidence["connection_closed"] = False
            evidence["connection_close_error_type"] = type(close_error).__name__
            evidence["connection_close_error"] = str(close_error)
            self.last_cleanup_error = f"{type(close_error).__name__}: {close_error}"
            self._log_event(
                "error",
                "uncertain_connection_close_failed",
                error_type=type(close_error).__name__,
                message=str(close_error),
            )
        else:
            evidence["connection_closed"] = True
        self._adapter_closed_after_uncertainty = bool(evidence.get("connection_closed"))
        self._record_transaction_evidence(evidence)

    def _rollback_after_failure(self, operation: str, original: BaseException) -> bool:
        """Rollback a known pre-commit failure, preserving ``original``."""

        if not self._active_transaction:
            self._record_transaction_evidence({
                "operation": operation,
                "status": "NO_ACTIVE_TRANSACTION",
                "rollback_attempted": False,
                "rollback_completed": False,
            })
            return True
        try:
            self.adapter.rollback()
        except Exception as rollback_error:
            self._active_transaction = False
            self.transaction_outcome_uncertain = True
            self.manual_resolution_required = True
            evidence = {
                "operation": operation,
                "status": "ROLLBACK_UNKNOWN",
                "commit_outcome": "NOT_ATTEMPTED",
                "rollback_attempted": True,
                "rollback_completed": False,
                "original_error_type": type(original).__name__,
                "original_error": str(original),
                "rollback_error_type": type(rollback_error).__name__,
                "rollback_error": str(rollback_error),
            }
            try:
                self.adapter.close()
            except Exception as close_error:
                evidence["connection_closed"] = False
                evidence["connection_close_error_type"] = type(close_error).__name__
                evidence["connection_close_error"] = str(close_error)
                self.last_cleanup_error = f"{type(close_error).__name__}: {close_error}"
                self._log_event(
                    "error",
                    "rollback_failure_connection_close_failed",
                    error_type=type(close_error).__name__,
                    message=str(close_error),
                )
            else:
                evidence["connection_closed"] = True
            self._adapter_closed_after_uncertainty = bool(evidence.get("connection_closed"))
            self._record_transaction_evidence(evidence)
            self._log_event(
                "error",
                "rollback_outcome_unknown",
                original_error_type=type(original).__name__,
                rollback_error_type=type(rollback_error).__name__,
            )
            return False
        else:
            self._active_transaction = False
            self._record_transaction_evidence({
                "operation": operation,
                "status": "ROLLED_BACK",
                "commit_outcome": "NOT_ATTEMPTED",
                "rollback_attempted": True,
                "rollback_completed": True,
                "connection_closed": False,
            })
            return True

    def _commit_transaction(self, operation: str) -> None:
        if not self._active_transaction:
            raise TransactionError(f"cannot commit inactive transaction for {operation}")
        try:
            self.adapter.commit()
        except Exception as commit_error:
            # A driver can report an error after SQL Server accepted COMMIT.
            # Never rollback or issue status DML on this connection.
            self._close_uncertain_adapter(f"{operation}_commit", commit_error)
            raise
        else:
            self._active_transaction = False
            self._record_transaction_evidence({
                "operation": operation,
                "status": "COMMITTED",
                "commit_outcome": "CONFIRMED",
                "rollback_attempted": False,
                "rollback_completed": False,
                "connection_closed": False,
            })

    def _mark_failure_safe(
        self,
        batch: _BatchState,
        state: Optional[_WorkItemState],
        exc: Exception,
    ) -> None:
        """Record failure only after the failed transaction is known closed."""

        if self.transaction_outcome_uncertain or self.manual_resolution_required:
            self._log_event(
                "error",
                "failure_status_skipped_manual_resolution_required",
                error_type=type(exc).__name__,
                message=str(exc),
            )
            return
        if self._active_transaction:
            self._log_event(
                "error",
                "failure_status_skipped_active_transaction",
                error_type=type(exc).__name__,
                message=str(exc),
            )
            return
        self._mark_failure(batch, state, exc)

    def _register_source(self, scan: WorkbookScan) -> _BatchState:
        self._begin_transaction("register_source")
        try:
            source_row = _one(
                self._execute(_source_file_registration_command(scan.source_file)),
                "register_source_file",
            )
            source_file_id = int(_row_value(source_row, "SourceFileId"))
            if _row_value(source_row, "SourceSystemCode") != scan.entry.source_system:
                raise MetadataConflictError("registered source system does not match manifest")
            if bytes(_row_value(source_row, "SourceFileSha256")) != scan.source_file.source_file_sha256:
                raise MetadataConflictError("registered source hash does not match manifest")
            if _row_value(source_row, "SourceFileName") != scan.source_file.source_file_name:
                raise MetadataConflictError("registered source filename does not match manifest")
            registered_size = _row_value(source_row, "SourceFileSizeBytes")
            if registered_size is not None and int(registered_size) != scan.source_file.source_file_size_bytes:
                raise MetadataConflictError("registered source size does not match observed workbook")

            hash_row = _one(
                self._execute(_source_hash_command(source_file_id, scan.source_file)),
                "register_source_hash_observation",
            )
            if not bool(_row_value(hash_row, "IsVerified")):
                raise HashObservationConflictError(
                    "an existing identical source-hash observation is not verified; immutable evidence was not updated"
                )
            if bytes(_row_value(hash_row, "HashValue")) != scan.source_file.source_file_sha256:
                raise HashObservationConflictError("source hash observation differs from canonical source identity")

            location_row = _one(
                self._execute(_source_location_command(source_file_id, scan.source_file)),
                "register_source_location",
            )
            if bytes(_row_value(location_row, "LocationPathSha256")) != scan.source_file.location_path_sha256:
                raise MetadataConflictError("registered location hash does not match observed path")

            worksheet_ids: Dict[int, int] = {}
            for worksheet in scan.worksheets:
                worksheet_row = _one(
                    self._execute(_worksheet_command(source_file_id, worksheet)),
                    "register_source_worksheet",
                )
                if _row_value(worksheet_row, "WorksheetName") != worksheet.worksheet_name or int(
                    _row_value(worksheet_row, "WorksheetOrdinal", -1)
                ) != worksheet.worksheet_ordinal:
                    raise MetadataConflictError(
                        f"worksheet identity conflict for {worksheet.worksheet_name!r}"
                    )
                worksheet_checks = (
                    ("WorksheetKind", worksheet.worksheet_kind),
                    ("ReferenceDate", worksheet.reference_date),
                    ("HeaderRowNumber", worksheet.header_row_number),
                    ("FirstUsedRowNumber", worksheet.first_used_row_number),
                    ("LastUsedRowNumber", worksheet.last_used_row_number),
                    ("ReportedRowCount", worksheet.reported_row_count),
                    ("HasFormulaCells", worksheet.has_formula_cells),
                )
                for field_name, expected_value in worksheet_checks:
                    observed_value = _row_value(worksheet_row, field_name)
                    if field_name == "HasFormulaCells" and observed_value is not None:
                        observed_value = bool(observed_value)
                    if observed_value != expected_value:
                        raise MetadataConflictError(
                            f"worksheet metadata conflict for {worksheet.worksheet_name!r}: {field_name}"
                        )
                worksheet_ids[worksheet.worksheet_ordinal] = int(
                    _row_value(worksheet_row, "SourceWorksheetId")
                )

            batch_row = _one(
                self._execute(_batch_command(source_file_id)),
                "prepare_ingestion_batch",
            )
            batch_id = int(_row_value(batch_row, "IngestionBatchId"))
            batch = _BatchState(
                batch_id=batch_id,
                source_file_id=source_file_id,
                status=str(_row_value(batch_row, "BatchStatus")),
                work_items={},
            )
            self._execute(_mark_batch_running_command(batch_id))
            for worksheet in scan.worksheets:
                work_item_row = _one(
                    self._execute(
                        _work_item_command(
                            batch_id,
                            source_file_id,
                            worksheet_ids[worksheet.worksheet_ordinal],
                            worksheet.worksheet_ordinal,
                        )
                    ),
                    "prepare_ingestion_work_item",
                )
                state = _WorkItemState(
                    work_item_id=int(_row_value(work_item_row, "IngestionWorkItemId")),
                    batch_id=batch_id,
                    source_file_id=source_file_id,
                    source_worksheet_id=worksheet_ids[worksheet.worksheet_ordinal],
                    status=str(_row_value(work_item_row, "WorkItemStatus")),
                    last_committed_row_number=int(
                        _row_value(work_item_row, "LastCommittedRowNumber", 0)
                    ),
                    rows_read=int(_row_value(work_item_row, "RowsRead", 0)),
                    rows_written=int(_row_value(work_item_row, "RowsWritten", 0)),
                    checkpoint_sequence=int(_row_value(work_item_row, "CheckpointSequence", 0)),
                )
                batch.work_items[worksheet.worksheet_ordinal] = state
                self._execute(_mark_work_item_running_command(state.work_item_id))
            self._commit_transaction("register_source")
            self._log_event(
                "info",
                "source_registered",
                source_system=scan.entry.source_system,
                filename=scan.entry.filename,
                source_file_id=source_file_id,
                batch_id=batch_id,
            )
            return batch
        except Exception as exc:
            self._rollback_after_failure("register_source", exc) if self._active_transaction else None
            raise

    def _find_existing(self, record: RawRowRecord, source_file_id: int, worksheet_id: int) -> Optional[Mapping[str, Any]]:
        rows = self._execute(_existing_row_command(record, source_file_id, worksheet_id))
        if len(rows) > 1:
            raise LoaderError("source coordinate returned more than one raw row")
        return rows[0] if rows else None

    def _commit_chunk(
        self,
        state: _WorkItemState,
        rows: Sequence[RawRowRecord],
        new_rows: Sequence[RawRowRecord],
        *,
        source_file_id: int,
        worksheet_id: int,
    ) -> None:
        if not new_rows:
            # No new raw row means there is no new checkpoint.  Persisting a
            # boundary here would make the new work item claim rows committed
            # by an older batch/work item.  Completion records the final read
            # count without inventing lineage.
            return
        rows_read = state.rows_read + len(rows)
        rows_written = state.rows_written + len(new_rows)
        boundary = max(row.source_row_number for row in rows)
        self._begin_transaction("commit_chunk")
        try:
            checkpoint_row = _one(
                self._execute(
                    _checkpoint_command(
                        state,
                        rows[-1],
                        rows_read,
                        rows_written,
                    )
                ),
                "insert_checkpoint",
            )
            checkpoint_id = int(
                _row_value(checkpoint_row, "IngestionCheckpointId", _row_value(checkpoint_row, "id"))
            )
            insert_commands = [
                build_raw_insert_command(
                    row,
                    source_file_id=source_file_id,
                    worksheet_id=worksheet_id,
                    batch_id=state.batch_id,
                    work_item_id=state.work_item_id,
                    checkpoint_id=checkpoint_id,
                )
                for row in new_rows
            ]
            # All records in one bounded chunk target the same table and have
            # the same SQL shape.  Use one executemany call for that table.
            first = insert_commands[0]
            if any(command.name != first.name or command.sql != first.sql for command in insert_commands):
                raise TransactionError("a bounded chunk mixed incompatible raw insert statements")
            self.adapter.executemany(first, [command.parameters for command in insert_commands])
            self._execute(
                _update_work_item_checkpoint_command(
                    state,
                    boundary,
                    rows_read,
                    rows_written,
                )
            )
            self._execute(
                _update_batch_counters_command(
                    state.batch_id,
                    len(rows),
                    len(new_rows),
                )
            )
            self._commit_transaction("commit_chunk")
            state.last_committed_row_number = boundary
            state.rows_read = rows_read
            state.rows_written = rows_written
            state.checkpoint_sequence += 1
            state.last_checkpoint_id = checkpoint_id
            self._log_event(
                "info",
                "chunk_committed",
                work_item_id=state.work_item_id,
                checkpoint_id=checkpoint_id,
                source_rows=len(rows),
                raw_rows=len(new_rows),
                boundary=boundary,
            )
        except Exception as exc:
            self._rollback_after_failure("commit_chunk", exc) if self._active_transaction else None
            raise

    def _ingest_worksheet(
        self,
        scan: WorkbookScan,
        worksheet: WorksheetScan,
        state: _WorkItemState,
        *,
        max_source_row_number: Optional[int] = None,
        bounded_prefix: bool = False,
    ) -> None:
        buffer: List[RawRowRecord] = []
        for row in iter_normalized_rows(
            scan,
            worksheet_ordinals=(worksheet.worksheet_ordinal,),
            max_source_row_by_ordinal=(
                {worksheet.worksheet_ordinal: max_source_row_number}
                if max_source_row_number is not None
                else None
            ),
        ):
            # A verified source-file hash means rows before a committed
            # checkpoint are unchanged.  They are safe to skip on resume.
            if row.source_row_number <= state.last_committed_row_number:
                continue
            buffer.append(row)
            if len(buffer) >= self.batch_size:
                self._ingest_chunk(scan, worksheet, state, buffer)
                buffer = []
        if buffer:
            self._ingest_chunk(scan, worksheet, state, buffer)

        if bounded_prefix:
            # A sample boundary is never EOF, even when the selected prefix
            # happens to reach the current end of a worksheet.  Leaving the
            # work item and batch in Running is an existing SQL status and
            # makes the checkpoint boundary explicit for future resumption.
            return

        self._begin_transaction("complete_work_item")
        try:
            self._execute(
                _complete_work_item_command(
                    state,
                    worksheet.reported_row_count,
                    state.rows_written,
                )
            )
            self._commit_transaction("complete_work_item")
            state.status = "Completed"
            self._log_event(
                "info",
                "work_item_completed",
                work_item_id=state.work_item_id,
                worksheet=worksheet.worksheet_name,
                rows_read=worksheet.reported_row_count,
                rows_written=state.rows_written,
            )
        except Exception as exc:
            self._rollback_after_failure("complete_work_item", exc) if self._active_transaction else None
            raise

    def _ingest_chunk(
        self,
        scan: WorkbookScan,
        worksheet: WorksheetScan,
        state: _WorkItemState,
        rows: Sequence[RawRowRecord],
    ) -> None:
        new_rows: List[RawRowRecord] = []
        for row in rows:
            existing = self._find_existing(row, state.source_file_id, state.source_worksheet_id)
            if existing is not None:
                if not _same_existing_row(existing, row):
                    raise RawRowConflictError(_existing_row_conflict_message(row))
                self._log_event(
                    "debug",
                    "idempotent_row_retry",
                    source_identifier=row.source_identifier,
                    row_hash=row.source_row_sha256.hex(),
                )
            else:
                new_rows.append(row)
        self._commit_chunk(
            state,
            rows,
            new_rows,
            source_file_id=state.source_file_id,
            worksheet_id=state.source_worksheet_id,
        )

    def _mark_failure(self, batch: _BatchState, state: Optional[_WorkItemState], exc: Exception) -> None:
        if self.transaction_outcome_uncertain or self.manual_resolution_required or self._active_transaction:
            self._log_event(
                "error",
                "failure_status_not_written",
                error_type=type(exc).__name__,
                message=str(exc),
                transaction_outcome_uncertain=self.transaction_outcome_uncertain,
                active_transaction=self._active_transaction,
            )
            return
        message = f"{type(exc).__name__}: {exc}"
        try:
            self._begin_transaction("mark_failure")
        except Exception:
            self.logger.exception("failed to begin loader failure-status transaction")
            return
        try:
            if state is not None:
                self._execute(_fail_work_item_command(state.work_item_id, message))
            self._execute(_fail_batch_command(batch.batch_id, message))
            self._commit_transaction("mark_failure")
        except Exception as status_error:
            if self._active_transaction:
                self._rollback_after_failure("mark_failure", status_error)
            self.logger.exception("failed to record loader failure")

    def load_workbook(
        self,
        path: Path,
        entry: ManifestEntry,
        *,
        worksheet_ordinals: Optional[Sequence[int]] = None,
        max_source_row_by_ordinal: Optional[Mapping[int, int]] = None,
        bounded_prefix: bool = False,
    ) -> Dict[str, Any]:
        """Preflight, register, and load one approved workbook.

        ``bounded_prefix`` is the only mode that may register a worksheet
        subset and stop before the full source boundary.  It commits the
        checkpoint and raw rows but intentionally leaves existing status
        values at ``Running`` until a later full pass reaches EOF.
        """

        if self.manual_resolution_required or self.transaction_outcome_uncertain:
            raise TransactionResolutionRequiredError(
                "manual independent reconciliation is required before retrying this loader"
            )

        if self._transaction_test_authorized:
            validate_transaction_test_target(self.target, explicit_confirmation=True)
        elif self._production_write_authorized:
            validate_production_target(self.target, explicit_confirmation=True)
        else:
            validate_target(self.target)
        full_scan = scan_workbook(path, entry)
        selected_ordinals = (
            tuple(int(ordinal) for ordinal in worksheet_ordinals)
            if worksheet_ordinals is not None
            else tuple(worksheet.worksheet_ordinal for worksheet in full_scan.worksheets)
        )
        if not selected_ordinals:
            raise LoaderError("at least one worksheet must be selected")
        if len(set(selected_ordinals)) != len(selected_ordinals):
            raise LoaderError("worksheet selection contains duplicate ordinals")
        full_by_ordinal = {
            worksheet.worksheet_ordinal: worksheet for worksheet in full_scan.worksheets
        }
        if any(ordinal not in full_by_ordinal for ordinal in selected_ordinals):
            raise LoaderError("selected worksheet ordinal is not present in the verified workbook")
        if not bounded_prefix and len(selected_ordinals) != len(full_scan.worksheets):
            raise LoaderError(
                "a partial worksheet selection must use bounded_prefix=True"
            )
        limits = {
            int(ordinal): int(limit)
            for ordinal, limit in (max_source_row_by_ordinal or {}).items()
        }
        if limits and not bounded_prefix:
            raise LoaderError("source-row limits require bounded_prefix=True")
        if any(ordinal not in selected_ordinals or limit < 1 for ordinal, limit in limits.items()):
            raise LoaderError("bounded source-row limits must target selected positive ordinals")
        if bounded_prefix and any(ordinal not in limits for ordinal in selected_ordinals):
            raise LoaderError(
                "bounded_prefix requires a source-row boundary for every selected worksheet"
            )
        scan = replace(
            full_scan,
            worksheets=tuple(full_by_ordinal[ordinal] for ordinal in selected_ordinals),
        )
        source_key = f"{self.target.database}|{entry.source_system}|{entry.sha256.lower()}"
        with _source_process_lock(source_key):
            source_file_id: Optional[int] = None
            batch: Optional[_BatchState] = None
            lock_acquired = False
            lock_cleanup_required = False
            lock_resource = (
                f"GermanyEVCharging.raw-loader.v1|{self.target.database}|"
                f"{entry.source_system}|{entry.sha256.lower()}"
            )
            try:
                # Acquire a deterministic source-identity lock before any
                # registration DML. This closes the cross-process race in
                # which two writers could both mark one batch Running before
                # one of them lost the application lock.
                lock_cleanup_required = True
                lock_rows = self._execute(
                    _source_lock_command(
                        0,
                        self.target,
                        resource_key=f"{entry.source_system}|{entry.sha256.lower()}",
                    )
                )
                lock_row = _one(lock_rows, "acquire_source_lock")
                acquire_evidence = _validate_lock_evidence(
                    lock_row,
                    resource=lock_resource,
                    operation="acquire_source_lock",
                    expected_mode="Exclusive",
                )
                self.last_acquire_lock_evidence = dict(acquire_evidence)
                lock_acquired = True
                batch = self._register_source(scan)
                source_file_id = batch.source_file_id
                for worksheet in scan.worksheets:
                    state = batch.work_items[worksheet.worksheet_ordinal]
                    if state.status == "Completed":
                        continue
                    try:
                        self._ingest_worksheet(
                            scan,
                            worksheet,
                            state,
                            max_source_row_number=limits.get(worksheet.worksheet_ordinal),
                            bounded_prefix=bounded_prefix,
                        )
                    except Exception as exc:
                        self._mark_failure_safe(batch, state, exc)
                        raise
                if not bounded_prefix:
                    self._begin_transaction("complete_batch")
                    try:
                        self._execute(_complete_batch_command(batch.batch_id))
                        self._commit_transaction("complete_batch")
                    except Exception as exc:
                        if self._active_transaction:
                            self._rollback_after_failure("complete_batch", exc)
                        raise
                    batch.status = "Completed"
                return {
                    "status": "PASS",
                    "source_system": entry.source_system,
                    "filename": entry.filename,
                    "source_file_id": source_file_id,
                    "ingestion_batch_id": batch.batch_id,
                    "worksheet_count": len(scan.worksheets),
                    "rows_read": sum(
                        batch.work_items[item.worksheet_ordinal].rows_read
                        for item in scan.worksheets
                    ),
                    "rows_written": sum(
                        batch.work_items[item.worksheet_ordinal].rows_written
                        for item in scan.worksheets
                    ),
                    "full_source_rows": sum(
                        item.reported_row_count for item in scan.worksheets
                    ),
                    "bounded_prefix": bounded_prefix,
                    "completion_status": (
                        "PARTIAL_BOUNDARY_COMMITTED"
                        if bounded_prefix
                        else "COMPLETED_AT_SOURCE_EOF"
                    ),
                    "last_committed_source_rows": {
                        str(item.worksheet_ordinal): batch.work_items[
                            item.worksheet_ordinal
                        ].last_committed_row_number
                        for item in scan.worksheets
                    },
                    "writes_performed": True,
                    "date_system": scan.date_system,
                }
            except Exception as exc:
                if batch is not None and not isinstance(exc, ConcurrentIngestionError):
                    self._log_event(
                        "error",
                        "workbook_load_failed",
                        filename=entry.filename,
                        error_type=type(exc).__name__,
                        message=str(exc),
                    )
                raise
            finally:
                if (lock_acquired or lock_cleanup_required) and lock_resource:
                    original_exception_active = sys.exc_info()[0] is not None
                    try:
                        release_rows = self._execute(
                            _release_source_lock_command(
                                source_file_id or 0,
                                self.target,
                                resource_key=(
                                    f"{entry.source_system}|{entry.sha256.lower()}"
                                ),
                            )
                        )
                        release_row = _one(release_rows, "release_source_lock")
                        self.last_lock_evidence = _validate_lock_evidence(
                            release_row,
                            resource=lock_resource,
                            operation="release_source_lock",
                            expected_mode="NoLock",
                        )
                    except Exception as cleanup_error:
                        self.last_cleanup_error = f"{type(cleanup_error).__name__}: {cleanup_error}"
                        self._log_event(
                            "error",
                            "source_lock_release_failed",
                            error_type=type(cleanup_error).__name__,
                            message=str(cleanup_error),
                        )
                        if not original_exception_active:
                            raise


class TransactionTestSqlRawLoader(SqlRawLoader):
    """Loader entry point reserved for the isolated rollback harness."""

    def __init__(
        self,
        adapter: DatabaseAdapter,
        target: LoaderTarget,
        *,
        batch_size: int = 1000,
        logger: Optional[logging.Logger] = None,
        explicit_confirmation: bool = False,
    ) -> None:
        validate_transaction_test_target(
            target,
            explicit_confirmation=explicit_confirmation,
        )
        super().__init__(
            adapter,
            target,
            batch_size=batch_size,
            logger=logger,
            _transaction_test_authorized=True,
        )


def run_loader(
    *,
    source_dir: Path,
    target: LoaderTarget,
    entries: Sequence[ManifestEntry] = APPROVED_MANIFEST,
    sample_rows: Optional[int] = None,
    report_path: Optional[Path] = None,
    adapter: Optional[DatabaseAdapter] = None,
    connection_factory: Any = None,
    batch_size: int = 1000,
) -> Dict[str, Any]:
    """Run DRY-RUN locally or run the explicit SchemaTest foundation.

    In DRY-RUN, this function delegates to the verified reader and returns
    before inspecting ``adapter`` or importing a database driver.
    """

    validate_target(target)
    if batch_size <= 0:
        raise ValueError("batch_size must be positive")
    if target.mode.strip().upper() == "DRY-RUN":
        reader_target = TargetConfig(
            mode="DRY-RUN",
            target_label=target.target_label,
            server=target.server,
            database=target.database,
            authentication=target.authentication,
        )
        report = run_dry_run(
            source_dir=Path(source_dir),
            entries=entries,
            sample_rows=sample_rows,
            target=reader_target,
            report_path=None,
        )
        report["loader"] = LOADER_NAME
        report["loader_version"] = LOADER_VERSION
        report["loader_mode"] = "DRY-RUN"
        report["batch_size"] = batch_size
        report["writes_performed"] = False
        report["database_connection_attempted"] = False
        if report_path is not None:
            report_path = Path(report_path)
            report_path.parent.mkdir(parents=True, exist_ok=True)
            report_path.write_text(
                json.dumps(report, ensure_ascii=False, indent=2, sort_keys=True) + "\n",
                encoding="utf-8",
                newline="\n",
            )
            report["report_path"] = str(report_path)
        return report

    if adapter is None:
        adapter = connection_factory(target) if connection_factory is not None else connect_sql_server(target)
    loader = SqlRawLoader(adapter, target, batch_size=batch_size)
    results = []
    try:
        for entry in entries:
            path = Path(source_dir) / source_subdirectory(entry.source_system) / entry.filename
            results.append(loader.load_workbook(path, entry))
    finally:
        close = getattr(adapter, "close", None)
        if callable(close):
            close()
    report = {
        "status": "PASS",
        "loader": LOADER_NAME,
        "loader_version": LOADER_VERSION,
        "mode": target.mode,
        "target_label": target.target_label,
        "target_server": target.server,
        "target_database": target.database,
        "batch_size": batch_size,
        "writes_performed": bool(results),
        "files": results,
    }
    if report_path is not None:
        report_path = Path(report_path)
        report_path.parent.mkdir(parents=True, exist_ok=True)
        report_path.write_text(
            json.dumps(report, ensure_ascii=False, indent=2, sort_keys=True) + "\n",
            encoding="utf-8",
        )
        report["report_path"] = str(report_path)
    return report


class InMemoryTransactionalDatabase:
    """Fake transactional adapter for loader tests.

    It models the nine table relationships relevant to this foundation and
    applies a command only at commit.  It is not a SQL Server emulator and is
    never used by production code.
    """

    def __init__(
        self,
        *,
        fail_on_raw_insert_call: Optional[int] = None,
        fail_on_commit_call: Optional[int] = None,
        commit_applies_before_failure: bool = False,
        fail_on_rollback_call: Optional[int] = None,
    ) -> None:
        self.committed: Dict[str, List[Dict[str, Any]]] = {
            "source_files": [],
            "source_hashes": [],
            "locations": [],
            "worksheets": [],
            "batches": [],
            "work_items": [],
            "checkpoints": [],
            "bnetza": [],
            "kba": [],
            "bbsr": [],
        }
        self._pending: Optional[Dict[str, List[Dict[str, Any]]]] = None
        self._next_ids: Dict[str, int] = {
            "source_files": 1,
            "source_hashes": 1,
            "locations": 1,
            "worksheets": 1,
            "batches": 1,
            "work_items": 1,
            "checkpoints": 1,
            "bnetza": 1,
            "kba": 1,
            "bbsr": 1,
        }
        self.transaction_count = 0
        self.commit_count = 0
        self.rollback_count = 0
        self.commands: List[str] = []
        self.fail_on_raw_insert_call = fail_on_raw_insert_call
        self.raw_insert_calls = 0
        self.fail_on_commit_call = fail_on_commit_call
        self.commit_applies_before_failure = commit_applies_before_failure
        self.fail_on_rollback_call = fail_on_rollback_call
        self.rollback_attempts = 0
        self.unknown_commit_outcome = False
        self.write_attempted = False
        self._locks: set[str] = set()
        self.closed = False

    def _state(self) -> Dict[str, List[Dict[str, Any]]]:
        if self._pending is None:
            raise TransactionError("fake database command executed outside a transaction")
        return self._pending

    def begin(self) -> None:
        if self.closed:
            raise TransactionError("fake database is closed")
        if self._pending is not None:
            raise TransactionError("nested fake transaction")
        self._pending = json.loads(json.dumps(self.committed, default=str))
        # Restore bytes/dates from the committed deep copy for comparisons by
        # using a small recursive clone instead of JSON in later calls.
        self._pending = {
            table: [dict(row) for row in rows]
            for table, rows in self.committed.items()
        }
        self.transaction_count += 1

    def commit(self) -> None:
        if self.closed:
            raise TransactionError("fake database is closed")
        if self._pending is None:
            raise TransactionError("fake commit without transaction")
        self.commit_count += 1
        if self.fail_on_commit_call is not None and self.commit_count == self.fail_on_commit_call:
            if self.commit_applies_before_failure:
                self.committed = self._pending
                self._pending = None
            self.unknown_commit_outcome = self.commit_applies_before_failure
            raise CommitOutcomeUnknownError(
                "injected commit failure with unknown outcome"
            )
        self.committed = self._pending
        self._pending = None

    def rollback(self) -> None:
        if self.closed:
            raise TransactionError("fake database is closed")
        if self._pending is None:
            raise TransactionError("fake rollback without transaction")
        self.rollback_attempts += 1
        if self.fail_on_rollback_call is not None and self.rollback_attempts == self.fail_on_rollback_call:
            raise RuntimeError("injected rollback failure")
        self._pending = None
        self.rollback_count += 1

    def close(self) -> None:
        # Closing an uncertain adapter is the only safe local cleanup.  It
        # discards any in-memory pending state and cannot commit RAW rows.
        self._pending = None
        self.closed = True

    def _id(self, table: str) -> int:
        value = self._next_ids[table]
        self._next_ids[table] += 1
        return value

    def _rows(self, table: str) -> List[Dict[str, Any]]:
        return self._state()[table]

    def execute(self, command: SqlCommand) -> Sequence[Mapping[str, Any]]:
        if self.closed:
            raise TransactionError("fake database is closed")
        self.commands.append(command.name)
        if command.name == "acquire_source_lock":
            key = str(command.parameters[0])
            if key in self._locks:
                return ({"ReturnCode": -1, "Resource": key, "SessionId": 1, "TransactionCount": 0, "TransactionState": 0, "ActualLockMode": "NoLock"},)
            self._locks.add(key)
            return ({"ReturnCode": 0, "Resource": key, "SessionId": 1, "TransactionCount": 0, "TransactionState": 0, "ActualLockMode": "Exclusive"},)
        if command.name == "release_source_lock":
            key = str(command.parameters[0])
            self._locks.discard(key)
            return ({"ReturnCode": 0, "Resource": key, "SessionId": 1, "TransactionCount": 0, "TransactionState": 0, "ActualLockMode": "NoLock"},)
        if command.name == "register_source_file":
            source_system, source_hash = command.parameters[0], bytes(command.parameters[1])
            rows = [row for row in self._rows("source_files") if row["SourceSystemCode"] == source_system and row["SourceFileSha256"] == source_hash]
            if not rows:
                _, _, _, filename, _, size, last_write, note = command.parameters
                rows = [{
                    "SourceFileId": self._id("source_files"),
                    "SourceSystemCode": source_system,
                    "SourceFileName": filename,
                    "SourceFileSha256": source_hash,
                    "SourceFileSizeBytes": size,
                    "SourceFileLastWriteUtc": last_write,
                    "SourceVersionNote": note,
                }]
                self._rows("source_files").append(rows[0])
            return (rows[0],)
        if command.name == "register_source_hash_observation":
            source_file_id, source_hash = int(command.parameters[0]), bytes(command.parameters[1])
            rows = [row for row in self._rows("source_hashes") if row["SourceFileId"] == source_file_id and row["HashValue"] == source_hash]
            if not rows:
                rows = [{
                    "SourceFileHashId": self._id("source_hashes"),
                    "SourceFileId": source_file_id,
                    "HashAlgorithm": "SHA-256",
                    "HashValue": source_hash,
                    "IsVerified": True,
                    "HashSource": command.parameters[4],
                    "VerificationNote": command.parameters[5],
                }]
                self._rows("source_hashes").append(rows[0])
            return (rows[0],)
        if command.name == "register_source_location":
            source_file_id, path_hash = int(command.parameters[0]), bytes(command.parameters[1])
            rows = [row for row in self._rows("locations") if row["SourceFileId"] == source_file_id and row["LocationPathSha256"] == path_hash]
            if not rows:
                rows = [{
                    "SourceFileLocationId": self._id("locations"),
                    "SourceFileId": source_file_id,
                    "OriginalPath": command.parameters[3],
                    "LocationPathSha256": path_hash,
                    "LocationType": "Original",
                    "IsCurrent": True,
                }]
                self._rows("locations").append(rows[0])
            return (rows[0],)
        if command.name == "register_source_worksheet":
            source_file_id, name, ordinal = int(command.parameters[0]), command.parameters[1], int(command.parameters[2])
            rows = [row for row in self._rows("worksheets") if row["SourceFileId"] == source_file_id and (row["WorksheetName"] == name or row["WorksheetOrdinal"] == ordinal)]
            if not rows:
                p = command.parameters
                rows = [{
                    "SourceWorksheetId": self._id("worksheets"),
                    "SourceFileId": source_file_id,
                    "WorksheetName": name,
                    "WorksheetOrdinal": ordinal,
                    "WorksheetKind": p[6],
                    "ReferenceDate": p[7],
                    "HeaderRowNumber": p[8],
                    "FirstUsedRowNumber": p[9],
                    "LastUsedRowNumber": p[10],
                    "ReportedRowCount": p[11],
                    "HasFormulaCells": p[12],
                    "MetadataNotes": p[13],
                }]
                self._rows("worksheets").append(rows[0])
            return (rows[0],)
        if command.name == "prepare_ingestion_batch":
            source_file_id = int(command.parameters[0])
            rows = [row for row in self._rows("batches") if row["SourceFileId"] == source_file_id and row["BatchStatus"] in {"Pending", "Running", "Failed"}]
            if rows:
                row = sorted(rows, key=lambda item: item["IngestionBatchId"])[-1]
            else:
                row = {
                    "IngestionBatchId": self._id("batches"),
                    "SourceFileId": source_file_id,
                    "BatchStatus": "Pending",
                    "RowsRead": 0,
                    "RowsWritten": 0,
                    "ErrorMessage": None,
                }
                self._rows("batches").append(row)
            return (row,)
        if command.name == "prepare_ingestion_work_item":
            batch_id, source_file_id, worksheet_id = map(int, command.parameters[:3])
            rows = [row for row in self._rows("work_items") if row["IngestionBatchId"] == batch_id and row["SourceFileId"] == source_file_id and row["SourceWorksheetId"] == worksheet_id]
            if not rows:
                row = {
                    "IngestionWorkItemId": self._id("work_items"),
                    "IngestionBatchId": batch_id,
                    "SourceFileId": source_file_id,
                    "SourceWorksheetId": worksheet_id,
                    "WorkItemOrdinal": int(command.parameters[6]),
                    "WorkItemStatus": "Pending",
                    "LastCommittedRowNumber": 0,
                    "RowsRead": 0,
                    "RowsWritten": 0,
                    "ErrorMessage": None,
                }
                self._rows("work_items").append(row)
            else:
                row = rows[0]
            checkpoints = [item for item in self._rows("checkpoints") if item["IngestionWorkItemId"] == row["IngestionWorkItemId"]]
            return ({**row, "CheckpointSequence": max((item["CheckpointSequence"] for item in checkpoints), default=0)},)
        if command.name == "mark_batch_running":
            row = next(row for row in self._rows("batches") if row["IngestionBatchId"] == int(command.parameters[0]))
            row["BatchStatus"] = "Running"
            row["ErrorMessage"] = None
            return ()
        if command.name == "mark_work_item_running":
            row = next(row for row in self._rows("work_items") if row["IngestionWorkItemId"] == int(command.parameters[0]))
            if row["WorkItemStatus"] != "Completed":
                row["WorkItemStatus"] = "Running"
            row["ErrorMessage"] = None
            return ()
        if command.name == "find_existing_raw_row":
            file_id, worksheet_id, row_number = map(int, command.parameters)
            table = (
                "bnetza"
                if command.sql.find("raw.BnetzaRows") >= 0
                else "kba"
                if command.sql.find("raw.KbaRows") >= 0
                else "bbsr"
            )
            # The loader performs this conflict/idempotency lookup outside the
            # short write transaction.  Read committed state in that case;
            # while a transaction is active, read its pending snapshot.
            rows = self._pending[table] if self._pending is not None else self.committed[table]
            return tuple(row for row in rows if row["SourceFileId"] == file_id and row["SourceWorksheetId"] == worksheet_id and row["SourceRowNumber"] == row_number)
        if command.name == "insert_checkpoint":
            work_item_id, sequence, row_number, rows_read, rows_written = command.parameters
            row = {
                "IngestionCheckpointId": self._id("checkpoints"),
                "IngestionWorkItemId": int(work_item_id),
                "CheckpointSequence": int(sequence),
                "CheckpointRowNumber": int(row_number),
                "RowsRead": int(rows_read),
                "RowsWritten": int(rows_written),
            }
            self._rows("checkpoints").append(row)
            return ({"IngestionCheckpointId": row["IngestionCheckpointId"]},)
        if command.name == "update_work_item_after_checkpoint":
            row = next(row for row in self._rows("work_items") if row["IngestionWorkItemId"] == int(command.parameters[3]))
            row["LastCommittedRowNumber"] = int(command.parameters[0])
            row["RowsRead"] = int(command.parameters[1])
            row["RowsWritten"] = int(command.parameters[2])
            row["WorkItemStatus"] = "Running"
            return ()
        if command.name == "update_batch_counters":
            row = next(row for row in self._rows("batches") if row["IngestionBatchId"] == int(command.parameters[2]))
            row["RowsRead"] += int(command.parameters[0])
            row["RowsWritten"] += int(command.parameters[1])
            return ()
        if command.name == "complete_work_item":
            row = next(row for row in self._rows("work_items") if row["IngestionWorkItemId"] == int(command.parameters[2]))
            row["WorkItemStatus"] = "Completed"
            row["RowsRead"] = int(command.parameters[0])
            row["RowsWritten"] = int(command.parameters[1])
            row["ErrorMessage"] = None
            return ()
        if command.name == "fail_work_item":
            row = next(row for row in self._rows("work_items") if row["IngestionWorkItemId"] == int(command.parameters[1]))
            row["WorkItemStatus"] = "Failed"
            row["ErrorMessage"] = command.parameters[0]
            return ()
        if command.name == "complete_batch":
            row = next(row for row in self._rows("batches") if row["IngestionBatchId"] == int(command.parameters[0]))
            row["BatchStatus"] = "Completed"
            work_items = [item for item in self._rows("work_items") if item["IngestionBatchId"] == row["IngestionBatchId"]]
            row["RowsRead"] = sum(item["RowsRead"] for item in work_items)
            row["RowsWritten"] = sum(item["RowsWritten"] for item in work_items)
            row["ErrorMessage"] = None
            return ()
        if command.name == "fail_batch":
            row = next(row for row in self._rows("batches") if row["IngestionBatchId"] == int(command.parameters[1]))
            row["BatchStatus"] = "Failed"
            row["ErrorMessage"] = command.parameters[0]
            return ()
        raise TransactionError(f"fake database does not implement command {command.name}")

    def executemany(self, command: SqlCommand, parameter_rows: Sequence[Sequence[Any]]) -> None:
        if self.closed:
            raise TransactionError("fake database is closed")
        self.commands.append(command.name)
        if command.name not in {
            "insert_raw_bnetza_row",
            "insert_raw_kba_row",
            "insert_raw_bbsr_row",
        }:
            raise TransactionError(f"fake executemany does not implement command {command.name}")
        self.raw_insert_calls += 1
        self.write_attempted = True
        if self.fail_on_raw_insert_call is not None and self.raw_insert_calls == self.fail_on_raw_insert_call:
            raise RuntimeError("injected raw insert failure")
        table = (
            "bnetza"
            if command.name == "insert_raw_bnetza_row"
            else "kba"
            if command.name == "insert_raw_kba_row"
            else "bbsr"
        )
        columns = [part.strip() for part in command.sql.split("(", 1)[1].split(")", 1)[0].split(",")]
        for parameters in parameter_rows:
            row = dict(zip(columns, parameters))
            row[
                f"{'Bnetza' if table == 'bnetza' else 'Kba' if table == 'kba' else 'Bbsr'}RowId"
            ] = self._id(table)
            self._rows(table).append(row)

