"""Guarded BBSR RAW import preparation and direct production runner.

The default path is a complete local DRY-RUN.  The only live path is the
explicitly confirmed GermanyEVCharging production target; SchemaTest and
TransactionTest are intentionally skipped for this deployment.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import math
import sys
import time
from datetime import date
from pathlib import Path
from typing import Any, Dict, Mapping, Optional, Sequence, Tuple

PROJECT_ROOT = Path(__file__).resolve().parents[1]
if str(PROJECT_ROOT) not in sys.path:
    sys.path.insert(0, str(PROJECT_ROOT))

from raw_loader import (  # noqa: E402
    ALLOWED_PRODUCTION_DATABASE,
    ALLOWED_PRODUCTION_SERVER,
    BBSR_RAW_COLUMNS,
    LoaderTarget,
    SqlCommand,
    SqlRawLoader,
    connect_sql_server_for_production_readonly,
    connect_sql_server_for_production_write,
    iter_normalized_rows,
    scan_workbook,
)
from raw_reader import (  # noqa: E402
    BBSR_APPROVED_MANIFEST,
    BBSR_WORKSHEET_POPULATED_CELLS,
    BBSR_WORKSHEET_ROW_COUNTS,
    BBSR_WORKSHEET_WIDTHS,
    ManifestEntry,
    TargetConfig,
    run_dry_run,
    source_subdirectory,
    verify_manifest_file,
)

SOURCE_ROOT = Path(r"C:\PowerBI\EVChargingRaw")
EXPECTED_BATCH_SIZE = 200
BBSR_ENTRY = BBSR_APPROVED_MANIFEST[0]
EXPECTED_BBSR_CHECKPOINTS = sum(
    math.ceil(row_count / EXPECTED_BATCH_SIZE)
    for row_count in BBSR_WORKSHEET_ROW_COUNTS.values()
)
EXISTING_BASELINE = {
    "ctl.SourceFiles": 4,
    "ctl.SourceFileHashes": 4,
    "ctl.SourceFileLocations": 4,
    "ctl.SourceWorksheets": 61,
    "ctl.IngestionBatches": 4,
    "ctl.IngestionWorkItems": 61,
    "ctl.IngestionCheckpoints": 940,
    "raw.BnetzaRows": 117_673,
    "raw.KbaRows": 62_181,
}
PRODUCTION_TARGET = LoaderTarget(
    "PRODUCTION",
    "bbsr-import-production",
    server=ALLOWED_PRODUCTION_SERVER,
    database=ALLOWED_PRODUCTION_DATABASE,
    authentication="windows integrated",
)

EXECUTION_PROCEDURES = [
    {
        "name": "Direct production migration and BBSR import with independent reconciliation",
        "commands": [
            "sqlcmd -S localhost\\SQLEXPRESS -E -d GermanyEVCharging -b -v ExpectedTargetDatabase=GermanyEVCharging -i sql\\migrations\\20261120_01_add_bbsr_raw.sql",
            "& 'C:\\Users\\saeed\\AppData\\Local\\Python\\pythoncore-3.13-64\\python.exe' tools\\run_bbsr_import.py --source-root 'C:\\PowerBI\\EVChargingRaw' --batch-size 200 --confirm-production-write --report reports\\bbsr-import-production.json",
        ],
        "gate": "Run only after reviewing and authorizing the direct production migration and import. Add --trust-local-server-certificate only when the existing local exception is separately authorized.",
    },
]

SCHEMA_ADDITIONS = {
    "migration": "sql/migrations/20261120_01_add_bbsr_raw.sql",
    "table": "raw.BbsrRows",
    "positional_columns": list(BBSR_RAW_COLUMNS),
    "source_column_count_by_worksheet": dict(BBSR_WORKSHEET_WIDTHS),
    "presence_mask_storage_max_bytes": 19,
    "presence_mask_bytes_by_worksheet": {
        name: (width + 7) // 8 for name, width in BBSR_WORKSHEET_WIDTHS.items()
    },
    "lineage_columns": [
        "SourceFileId",
        "SourceWorksheetId",
        "IngestionBatchId",
        "IngestionWorkItemId",
        "IngestionCheckpointId",
    ],
    "identity_columns": [
        "SourceIdentifier",
        "SourceRowNumber",
        "SourceRowKind",
        "SourceRowSha256",
        "SourceColumnPresenceMask",
        "SourceColumnCount",
        "WorksheetName",
        "ReferenceDate",
    ],
}


class BbsrImportPreparationError(RuntimeError):
    """Raised when a BBSR source or target gate cannot be proven."""


def _path_for(root: Path, entry: ManifestEntry = BBSR_ENTRY) -> Path:
    return Path(root) / source_subdirectory(entry.source_system) / entry.filename


def _write_report(path: Path, report: Mapping[str, Any]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(
        json.dumps(report, ensure_ascii=False, indent=2, sort_keys=True, default=str) + "\n",
        encoding="utf-8",
        newline="\n",
    )


def _scope(root: Path) -> Tuple[Any, Dict[str, Any]]:
    path = _path_for(root)
    if not path.is_file():
        raise BbsrImportPreparationError(f"approved BBSR workbook is missing: {path}")
    before = verify_manifest_file(path, BBSR_ENTRY)
    scan = scan_workbook(path, BBSR_ENTRY)
    after = verify_manifest_file(path, BBSR_ENTRY)
    if before["sha256"] != after["sha256"] or after["sha256"] != BBSR_ENTRY.sha256:
        raise BbsrImportPreparationError("BBSR workbook identity changed during preflight")
    if tuple(item.worksheet_name for item in scan.worksheets) != BBSR_ENTRY.worksheets:
        raise BbsrImportPreparationError("BBSR worksheet inventory changed")
    summary_sheets = {
        str(item["worksheet"]): item
        for item in scan.summary.get("worksheets", ())
        if isinstance(item, Mapping)
    }
    worksheet_inventory = []
    for worksheet in scan.worksheets:
        summary = summary_sheets[worksheet.worksheet_name]
        expected_width = BBSR_WORKSHEET_WIDTHS[worksheet.worksheet_name]
        if worksheet.source_column_count != expected_width:
            raise BbsrImportPreparationError(
                f"unexpected BBSR width for {worksheet.worksheet_name!r}"
            )
        if worksheet.reported_row_count != BBSR_WORKSHEET_ROW_COUNTS[worksheet.worksheet_name]:
            raise BbsrImportPreparationError(
                f"unexpected BBSR retained row count for {worksheet.worksheet_name!r}"
            )
        if int(summary["populated_cells"]) != BBSR_WORKSHEET_POPULATED_CELLS[worksheet.worksheet_name]:
            raise BbsrImportPreparationError(
                f"unexpected BBSR populated-cell count for {worksheet.worksheet_name!r}"
            )
        worksheet_inventory.append(
            {
                "ordinal": worksheet.worksheet_ordinal,
                "name": worksheet.worksheet_name,
                "source_column_count": worksheet.source_column_count,
                "maximum_source_column": int(summary["maximum_populated_column"]),
                "retained_rows": worksheet.reported_row_count,
                "first_source_row": worksheet.first_used_row_number,
                "last_source_row": worksheet.last_used_row_number,
                "populated_cells": int(summary["populated_cells"]),
                "missing_cells": int(summary["missing_cells"]),
                "formula_cells": int(summary["formula_cells"]),
                "explicit_blank_cells": int(summary["explicit_blank_cells"]),
                "row_kind_counts": dict(worksheet.row_kind_counts),
                "reference_date": (
                    str(worksheet.reference_date)
                    if worksheet.reference_date is not None
                    else None
                ),
                "presence_mask_bytes": (worksheet.source_column_count + 7) // 8,
                "row_hash_chain_sha256": worksheet.row_hash_chain_sha256,
                "presence_mask_chain_sha256": worksheet.presence_mask_chain_sha256,
            }
        )
    return scan, {
        "source_system": BBSR_ENTRY.source_system,
        "filename": BBSR_ENTRY.filename,
        "path": str(path.resolve()),
        "size_bytes": int(after["size"]),
        "sha256": str(after["sha256"]),
        "snapshot": BBSR_ENTRY.snapshot,
        "workbook_date_system": scan.date_system,
        "worksheet_count": len(scan.worksheets),
        "retained_rows": sum(item.reported_row_count for item in scan.worksheets),
        "data_rows": sum(int(item.row_kind_counts.get("Data", 0)) for item in scan.worksheets),
        "populated_cells": sum(int(summary_sheets[item.worksheet_name]["populated_cells"]) for item in scan.worksheets),
        "worksheet_inventory": worksheet_inventory,
        "municipality_rows": 10_949,
        "district_rows": 400,
    }


def _fresh_load_plan(scope: Mapping[str, Any], batch_size: int) -> Dict[str, Any]:
    if batch_size != EXPECTED_BATCH_SIZE:
        raise BbsrImportPreparationError(
            f"BBSR batch size is fixed at {EXPECTED_BATCH_SIZE}; got {batch_size}"
        )
    worksheets = []
    for item in scope["worksheet_inventory"]:
        chunks = math.ceil(int(item["retained_rows"]) / batch_size)
        worksheets.append(
            {
                "worksheet": item["name"],
                "worksheet_ordinal": item["ordinal"],
                "retained_rows": item["retained_rows"],
                "batch_size": batch_size,
                "fresh_checkpoint_count": chunks,
                "last_checkpoint_row": item["retained_rows"],
            }
        )
    raw_rows = int(scope["retained_rows"])
    new_database_records = 1 + 1 + 1 + 6 + 1 + 6 + EXPECTED_BBSR_CHECKPOINTS + raw_rows
    return {
        "batch_size": batch_size,
        "checkpoint_count": EXPECTED_BBSR_CHECKPOINTS,
        "raw_row_count": raw_rows,
        "data_row_count": int(scope["data_rows"]),
        "control_record_counts": {
            "ctl.SourceFiles": 1,
            "ctl.SourceFileHashes": 1,
            "ctl.SourceFileLocations": 1,
            "ctl.SourceWorksheets": 6,
            "ctl.IngestionBatches": 1,
            "ctl.IngestionWorkItems": 6,
            "ctl.IngestionCheckpoints": EXPECTED_BBSR_CHECKPOINTS,
        },
        "expected_new_database_records": new_database_records,
        "expected_total_database_records": 180_932 + new_database_records,
        "worksheets": worksheets,
    }


def _normal_value(value: Any) -> Any:
    if isinstance(value, bytes):
        return value.hex()
    if isinstance(value, (date,)):
        return value.isoformat()
    return value


def _row_digest(rows: Sequence[Mapping[str, Any]]) -> str:
    payload = [
        {str(key): _normal_value(value) for key, value in row.items()}
        for row in rows
    ]
    encoded = json.dumps(payload, ensure_ascii=False, sort_keys=True, separators=(",", ":"), default=str)
    return hashlib.sha256(encoded.encode("utf-8")).hexdigest()


BASELINE_CHUNK_SIZE = 1000

# The BBSR load adds rows to every control table and to raw.BbsrRows.  These
# predicates keep the stability check on the original BNetzA/KBA graph while
# retaining exact row payloads and stable primary-key ordering.
BASELINE_TABLE_SPECS = {
    "ctl.SourceFiles": {
        "primary_key": "SourceFileId",
        "scope": "SourceSystemCode IN ('BNETZA', 'KBA')",
    },
    "ctl.SourceFileHashes": {
        "primary_key": "SourceFileHashId",
        "scope": "SourceFileId IN (SELECT SourceFileId FROM ctl.SourceFiles WHERE SourceSystemCode IN ('BNETZA', 'KBA'))",
    },
    "ctl.SourceFileLocations": {
        "primary_key": "SourceFileLocationId",
        "scope": "SourceFileId IN (SELECT SourceFileId FROM ctl.SourceFiles WHERE SourceSystemCode IN ('BNETZA', 'KBA'))",
    },
    "ctl.SourceWorksheets": {
        "primary_key": "SourceWorksheetId",
        "scope": "SourceFileId IN (SELECT SourceFileId FROM ctl.SourceFiles WHERE SourceSystemCode IN ('BNETZA', 'KBA'))",
    },
    "ctl.IngestionBatches": {
        "primary_key": "IngestionBatchId",
        "scope": "SourceFileId IN (SELECT SourceFileId FROM ctl.SourceFiles WHERE SourceSystemCode IN ('BNETZA', 'KBA'))",
    },
    "ctl.IngestionWorkItems": {
        "primary_key": "IngestionWorkItemId",
        "scope": "SourceFileId IN (SELECT SourceFileId FROM ctl.SourceFiles WHERE SourceSystemCode IN ('BNETZA', 'KBA'))",
    },
    "ctl.IngestionCheckpoints": {
        "primary_key": "IngestionCheckpointId",
        "scope": "IngestionWorkItemId IN (SELECT IngestionWorkItemId FROM ctl.IngestionWorkItems WHERE SourceFileId IN (SELECT SourceFileId FROM ctl.SourceFiles WHERE SourceSystemCode IN ('BNETZA', 'KBA')))" ,
    },
    "raw.BnetzaRows": {
        "primary_key": "BnetzaRowId",
        "scope": "SourceFileId IN (SELECT SourceFileId FROM ctl.SourceFiles WHERE SourceSystemCode = 'BNETZA')",
    },
    "raw.KbaRows": {
        "primary_key": "KbaRowId",
        "scope": "SourceFileId IN (SELECT SourceFileId FROM ctl.SourceFiles WHERE SourceSystemCode = 'KBA')",
    },
}


def _capture_table_snapshot(
    adapter: Any,
    table_name: str,
    spec: Mapping[str, str],
) -> Dict[str, Any]:
    """Capture exact scoped rows in bounded primary-key windows."""

    primary_key = spec["primary_key"]
    scope = spec["scope"]
    last_key = 0
    total_count = 0
    chunks = []
    overall_digest = hashlib.sha256()
    while True:
        rows = adapter.execute(
            SqlCommand(
                f"baseline_{table_name}",
                f"""
SELECT TOP ({BASELINE_CHUNK_SIZE}) *
FROM {table_name}
WHERE {scope}
  AND {primary_key} > ?
ORDER BY {primary_key};
""",
                (last_key,),
            )
        )
        if not rows:
            break
        keys = [int(row[primary_key]) for row in rows]
        if any(key <= last_key for key in keys) or keys != sorted(set(keys)):
            raise BbsrImportPreparationError(
                f"{table_name} returned unstable or duplicate {primary_key} values"
            )
        chunk_digest = _row_digest(rows)
        first_key = keys[0]
        last_key = keys[-1]
        chunk_count = len(rows)
        overall_digest.update(
            f"{first_key}:{last_key}:{chunk_count}:{chunk_digest}\n".encode("ascii")
        )
        chunks.append(
            {
                "first_primary_key": first_key,
                "last_primary_key": last_key,
                "count": chunk_count,
                "sha256": chunk_digest,
            }
        )
        total_count += chunk_count

    return {
        "count": total_count,
        "sha256": overall_digest.hexdigest(),
        "primary_key": primary_key,
        "chunk_size": BASELINE_CHUNK_SIZE,
        "chunks": chunks,
    }


def _capture_existing_baseline(adapter: Any) -> Dict[str, Any]:
    return {
        table_name: _capture_table_snapshot(adapter, table_name, spec)
        for table_name, spec in BASELINE_TABLE_SPECS.items()
    }


def _schema_gate(adapter: Any) -> Dict[str, Any]:
    rows = adapter.execute(
        SqlCommand(
            "validate_bbsr_schema",
            """
SELECT
    DB_NAME() AS DatabaseName,
    OBJECT_ID(N'raw.BbsrRows', N'U') AS BbsrObjectId,
    (SELECT COUNT_BIG(*) FROM sys.columns WHERE object_id = OBJECT_ID(N'raw.BbsrRows', N'U')) AS BbsrColumnCount,
    COL_LENGTH(N'raw.BbsrRows', N'SourceColumnPresenceMask') AS PresenceMaskColumnLength,
    COL_LENGTH(N'raw.BbsrRows', N'col_et') AS LastPositionalColumnLength,
    (SELECT COUNT_BIG(*) FROM sys.indexes WHERE object_id = OBJECT_ID(N'raw.BbsrRows', N'U') AND name = N'UQ_raw_BbsrRows_SourceCoordinate') AS CoordinateConstraintCount,
    (SELECT COUNT_BIG(*) FROM sys.check_constraints
       WHERE parent_object_id = OBJECT_ID(N'ctl.SourceFiles')
         AND name = N'CK_ctl_SourceFiles_SourceSystem'
         AND is_disabled = 0 AND is_not_trusted = 0
         AND definition LIKE N'%BBSR%') AS TrustedBbsrConstraintCount;
""",
        )
    )
    if len(rows) != 1:
        raise BbsrImportPreparationError("schema gate returned no unique result")
    row = rows[0]
    checks = {
        "database": row.get("DatabaseName"),
        "bbsr_object_present": int(row.get("BbsrObjectId") or 0) > 0,
        "bbsr_column_count": int(row.get("BbsrColumnCount") or 0),
        "presence_mask_column_length": int(row.get("PresenceMaskColumnLength") or 0),
        "last_positional_column_present": row.get("LastPositionalColumnLength") is not None,
        "coordinate_constraint_count": int(row.get("CoordinateConstraintCount") or 0),
        "trusted_bbsr_source_constraint_count": int(row.get("TrustedBbsrConstraintCount") or 0),
    }
    if not (
        checks["bbsr_object_present"]
        and checks["bbsr_column_count"] == len(BBSR_RAW_COLUMNS) + 15
        and checks["presence_mask_column_length"] == 19
        and checks["last_positional_column_present"]
        and checks["coordinate_constraint_count"] == 1
        and checks["trusted_bbsr_source_constraint_count"] == 1
    ):
        raise BbsrImportPreparationError(f"BBSR schema gate failed: {checks}")
    return checks


def _source_conflict_gate(adapter: Any) -> Dict[str, Any]:
    rows = adapter.execute(
        SqlCommand(
            "bbsr_source_identity_conflicts",
            """
SELECT SourceSystemCode, SourceFileName,
       CONVERT(varchar(64), SourceFileSha256, 2) AS SourceFileSha256
FROM ctl.SourceFiles
WHERE SourceSystemCode = 'BBSR';
""",
        )
    )
    conflicts = [
        dict(row)
        for row in rows
        if str(row.get("SourceFileSha256", "")).casefold() != BBSR_ENTRY.sha256.casefold()
        or row.get("SourceFileName") != BBSR_ENTRY.filename
    ]
    if conflicts:
        raise BbsrImportPreparationError(f"conflicting BBSR source identity exists: {conflicts!r}")
    return {
        "existing_bbsr_identities": len(rows),
        "conflicts": len(conflicts),
        "status": "PASS",
    }


def _resource_gate(adapter: Any) -> Dict[str, Any]:
    rows = adapter.execute(
        SqlCommand(
            "bbsr_resource_gate",
            """
SELECT
    DB_NAME() AS DatabaseName,
    CAST(SUM(size) * 8.0 / 1024 AS decimal(18,2)) AS AllocatedDatabaseMiB,
    CAST(SUM(CASE WHEN type_desc = 'ROWS' THEN FILEPROPERTY(name, 'SpaceUsed') ELSE 0 END) * 8.0 / 1024 AS decimal(18,2)) AS UsedDatabaseMiB
FROM sys.database_files;
""",
        )
    )
    return dict(rows[0]) if rows else {"status": "NOT_ESTABLISHED"}


def _existing_record_stability(before: Mapping[str, Any], after: Mapping[str, Any]) -> Dict[str, Any]:
    mismatches = []
    for table_name, expected_count in EXISTING_BASELINE.items():
        observed = before.get(table_name, {})
        if int(observed.get("count", -1)) != expected_count:
            mismatches.append({"table": table_name, "check": "preflight_count", "actual": observed})
        current = after.get(table_name)
        if current is None:
            mismatches.append({"table": table_name, "check": "missing_after_snapshot"})
            continue
        if observed.get("primary_key") != current.get("primary_key"):
            mismatches.append(
                {
                    "table": table_name,
                    "check": "primary_key_scope_changed",
                    "before": observed.get("primary_key"),
                    "after": current.get("primary_key"),
                }
            )
        if (
            observed.get("count") != current.get("count")
            or observed.get("sha256") != current.get("sha256")
            or observed.get("chunks") != current.get("chunks")
        ):
            mismatches.append(
                {
                    "table": table_name,
                    "check": "original_record_payload_changed",
                    "before": {
                        "count": observed.get("count"),
                        "sha256": observed.get("sha256"),
                        "chunks": observed.get("chunks"),
                    },
                    "after": {
                        "count": current.get("count"),
                        "sha256": current.get("sha256"),
                        "chunks": current.get("chunks"),
                    },
                }
            )
    return {
        "status": "PASS" if not mismatches else "FAIL",
        "mismatches": mismatches,
        "existing_record_modifications": sum(
            item["check"] == "original_record_payload_changed" for item in mismatches
        ),
    }


def _exception_details(exc: BaseException) -> Dict[str, Any]:
    details: Dict[str, Any] = {
        "type": type(exc).__name__,
        "message": str(exc),
        "repr": repr(exc),
    }
    if exc.__cause__ is not None:
        details["cause"] = _exception_details(exc.__cause__)
    return details


def _refresh_execution_evidence(
    report: Dict[str, Any],
    adapter: Any,
    loader: Any = None,
) -> None:
    """Merge adapter/loader evidence without guessing at unknown commits."""

    adapter_write_attempted = getattr(adapter, "write_attempted", None)
    if adapter_write_attempted is not None:
        report["write_attempted"] = bool(report.get("write_attempted")) or bool(
            adapter_write_attempted
        )
    elif report.get("write_phase_started") and report.get("status") == "FAIL":
        # The normal pyodbc adapter exposes this flag.  A custom adapter that
        # does not cannot prove that no DML occurred after a failure.
        report["write_attempted"] = None

    if loader is not None:
        history = [dict(item) for item in getattr(loader, "transaction_evidence_history", ())]
        report["transaction_evidence"] = history
        confirmed_commits = [
            item for item in history
            if item.get("commit_outcome") == "CONFIRMED" or item.get("status") == "COMMITTED"
        ]
        unknown_commit = bool(getattr(loader, "transaction_outcome_uncertain", False)) or any(
            item.get("commit_outcome") == "UNKNOWN"
            or item.get("status") in {"UNKNOWN", "ROLLBACK_UNKNOWN"}
            for item in history
        )
        report["confirmed_commit_count"] = len(confirmed_commits)
        report["unknown_commit_outcome"] = unknown_commit
        report["commit_outcome"] = (
            "UNKNOWN" if unknown_commit else "CONFIRMED" if confirmed_commits else "NOT_ATTEMPTED"
        )
        if unknown_commit:
            report["writes_performed"] = None
        elif confirmed_commits:
            report["writes_performed"] = True
        elif report.get("write_attempted") is True:
            report["writes_performed"] = False
    elif report.get("write_attempted") is True:
        # A custom loader/adapter that attempted DML without exposing commit
        # evidence cannot justify a claim that zero rows were committed.
        report["writes_performed"] = None
        report["commit_outcome"] = "UNKNOWN"
        report["unknown_commit_outcome"] = True

    report["writes_attempted"] = report.get("write_attempted")
    report["retry_allowed"] = (
        False
        if report.get("write_attempted") is not False
        else report.get("retry_allowed", True)
    )
    report["reconciliation_required"] = bool(
        report.get("write_attempted") is not False
        and report.get("write_phase_started")
        and report.get("status") == "FAIL"
    )


def _bbsr_reconciliation(adapter: Any, scan: Any, plan: Mapping[str, Any]) -> Dict[str, Any]:
    expected = {}
    for record in iter_normalized_rows(scan):
        expected[(record.worksheet_ordinal, record.source_row_number)] = record
    actual_rows = adapter.execute(
        SqlCommand(
            "reconcile_bbsr_raw_rows",
            f"""
SELECT sw.WorksheetOrdinal, r.SourceFileId, r.SourceWorksheetId,
       r.IngestionBatchId, r.IngestionWorkItemId, r.IngestionCheckpointId,
       r.SourceIdentifier, r.ReferenceDate, r.WorksheetName,
       r.SourceColumnCount, r.SourceRowNumber, r.SourceRowKind,
       r.SourceColumnPresenceMask, r.SourceRowSha256,
       {", ".join(f"r.{column}" for column in BBSR_RAW_COLUMNS)}
FROM raw.BbsrRows AS r
JOIN ctl.SourceFiles AS sf ON sf.SourceFileId = r.SourceFileId
JOIN ctl.SourceWorksheets AS sw
  ON sw.SourceFileId = r.SourceFileId
 AND sw.SourceWorksheetId = r.SourceWorksheetId
WHERE sf.SourceSystemCode = 'BBSR'
  AND sf.SourceFileSha256 = ? 
ORDER BY sw.WorksheetOrdinal, r.SourceRowNumber;
""",
            (bytes.fromhex(BBSR_ENTRY.sha256),),
        )
    )
    actual = {}
    for row in actual_rows:
        key = (int(row["WorksheetOrdinal"]), int(row["SourceRowNumber"]))
        if key in actual:
            raise BbsrImportPreparationError(f"duplicate BBSR source coordinate: {key}")
        actual[key] = row

    payload_mismatches = []
    for key, record in expected.items():
        row = actual.get(key)
        if row is None:
            payload_mismatches.append({"coordinate": key, "reason": "missing"})
            continue
        stored_values = tuple(row.get(column) for column in BBSR_RAW_COLUMNS)
        expected_values = record.values + (None,) * (len(BBSR_RAW_COLUMNS) - record.width)
        comparisons = {
            "SourceIdentifier": row.get("SourceIdentifier") == record.source_identifier,
            "SourceRowKind": row.get("SourceRowKind") == record.source_row_kind,
            "SourceColumnPresenceMask": bytes(row.get("SourceColumnPresenceMask") or b"") == record.source_column_presence_mask,
            "SourceRowSha256": bytes(row.get("SourceRowSha256") or b"") == record.source_row_sha256,
            "WorksheetName": row.get("WorksheetName") == record.worksheet_name,
            "SourceColumnCount": int(row.get("SourceColumnCount") or 0) == record.width,
            "ReferenceDate": row.get("ReferenceDate") == record.reference_date,
            "values": stored_values == expected_values,
        }
        if not all(comparisons.values()):
            payload_mismatches.append({"coordinate": key, "failed_fields": [name for name, ok in comparisons.items() if not ok]})
    extra_coordinates = sorted(set(actual) - set(expected))
    payload_mismatches.extend({"coordinate": key, "reason": "unexpected"} for key in extra_coordinates)

    duplicate_rows = adapter.execute(
        SqlCommand(
            "reconcile_bbsr_duplicate_coordinates",
            """
SELECT COUNT_BIG(*) AS DuplicateCoordinateGroups
FROM
(
    SELECT r.SourceFileId, r.SourceWorksheetId, r.SourceRowNumber
    FROM raw.BbsrRows AS r
    JOIN ctl.SourceFiles AS sf ON sf.SourceFileId = r.SourceFileId
    WHERE sf.SourceSystemCode = 'BBSR'
    GROUP BY r.SourceFileId, r.SourceWorksheetId, r.SourceRowNumber
    HAVING COUNT_BIG(*) > 1
) AS duplicate_coordinates;
""",
        )
    )
    lineage_rows = adapter.execute(
        SqlCommand(
            "reconcile_bbsr_lineage",
            """
SELECT COUNT_BIG(*) AS LineageFailures
FROM raw.BbsrRows AS r
LEFT JOIN ctl.SourceFiles AS sf ON sf.SourceFileId = r.SourceFileId
LEFT JOIN ctl.SourceWorksheets AS sw
  ON sw.SourceFileId = r.SourceFileId AND sw.SourceWorksheetId = r.SourceWorksheetId
LEFT JOIN ctl.IngestionBatches AS b
  ON b.IngestionBatchId = r.IngestionBatchId AND b.SourceFileId = r.SourceFileId
LEFT JOIN ctl.IngestionWorkItems AS wi
  ON wi.IngestionWorkItemId = r.IngestionWorkItemId
 AND wi.IngestionBatchId = r.IngestionBatchId
 AND wi.SourceFileId = r.SourceFileId
 AND wi.SourceWorksheetId = r.SourceWorksheetId
LEFT JOIN ctl.IngestionCheckpoints AS cp
  ON cp.IngestionCheckpointId = r.IngestionCheckpointId
 AND cp.IngestionWorkItemId = r.IngestionWorkItemId
WHERE sf.SourceSystemCode <> 'BBSR' OR sf.SourceFileId IS NULL
   OR sw.SourceWorksheetId IS NULL OR b.IngestionBatchId IS NULL
   OR wi.IngestionWorkItemId IS NULL OR cp.IngestionCheckpointId IS NULL;
""",
        )
    )
    checkpoint_rows = adapter.execute(
        SqlCommand(
            "reconcile_bbsr_checkpoints",
            """
SELECT COUNT_BIG(*) AS CheckpointCount
FROM ctl.IngestionCheckpoints AS cp
JOIN ctl.IngestionWorkItems AS wi ON wi.IngestionWorkItemId = cp.IngestionWorkItemId
JOIN ctl.IngestionBatches AS b ON b.IngestionBatchId = wi.IngestionBatchId
JOIN ctl.SourceFiles AS sf ON sf.SourceFileId = b.SourceFileId
WHERE sf.SourceSystemCode = 'BBSR';
""",
        )
    )
    incomplete_rows = adapter.execute(
        SqlCommand(
            "reconcile_bbsr_incomplete_worksheets",
            """
SELECT COUNT_BIG(*) AS IncompleteWorksheets
FROM ctl.IngestionWorkItems AS wi
JOIN ctl.IngestionBatches AS b ON b.IngestionBatchId = wi.IngestionBatchId
JOIN ctl.SourceFiles AS sf ON sf.SourceFileId = b.SourceFileId
JOIN ctl.SourceWorksheets AS sw
  ON sw.SourceFileId = wi.SourceFileId AND sw.SourceWorksheetId = wi.SourceWorksheetId
WHERE sf.SourceSystemCode = 'BBSR'
  AND (wi.WorkItemStatus <> 'Completed' OR wi.LastCommittedRowNumber <> sw.LastUsedRowNumber);
""",
        )
    )
    actual_counts = {
        "raw.BbsrRows": len(actual_rows),
        "ctl.IngestionCheckpoints": int(checkpoint_rows[0]["CheckpointCount"]) if checkpoint_rows else 0,
    }
    duplicate_count = int(duplicate_rows[0]["DuplicateCoordinateGroups"]) if duplicate_rows else 0
    lineage_count = int(lineage_rows[0]["LineageFailures"]) if lineage_rows else 0
    incomplete_count = int(incomplete_rows[0]["IncompleteWorksheets"]) if incomplete_rows else 0
    status = (
        "PASS"
        if not payload_mismatches
        and not extra_coordinates
        and duplicate_count == 0
        and lineage_count == 0
        and incomplete_count == 0
        and actual_counts["raw.BbsrRows"] == int(plan["raw_row_count"])
        and actual_counts["ctl.IngestionCheckpoints"] == int(plan["checkpoint_count"])
        else "FAIL"
    )
    return {
        "status": status,
        "actual_counts": actual_counts,
        "expected_counts": {
            "raw.BbsrRows": int(plan["raw_row_count"]),
            "ctl.IngestionCheckpoints": int(plan["checkpoint_count"]),
        },
        "payload_mismatches": len(payload_mismatches),
        "payload_mismatch_examples": payload_mismatches[:10],
        "duplicate_coordinates": duplicate_count,
        "lineage_failures": lineage_count,
        "incomplete_worksheets": incomplete_count,
        "all_worksheets_reached_eof": incomplete_count == 0,
    }


def _finish_report(
    report: Dict[str, Any],
    started: float,
    report_path: Optional[Path],
) -> Dict[str, Any]:
    report["duration_seconds"] = round(time.perf_counter() - started, 3)
    if report_path is not None:
        _write_report(Path(report_path), report)
    return report


def _record_failure(report: Dict[str, Any], exc: BaseException, *, phase_status: str) -> None:
    report["status"] = "FAIL"
    report["phase_status"] = phase_status
    report["error_type"] = type(exc).__name__
    report["error"] = str(exc)
    report["exception"] = _exception_details(exc)


def _close_adapter(report: Dict[str, Any], adapter: Any, label: str) -> Optional[BaseException]:
    if adapter is None:
        return None
    try:
        adapter.close()
    except Exception as exc:
        report.setdefault("cleanup_exceptions", []).append(
            {"adapter": label, **_exception_details(exc)}
        )
        return exc
    return None


def run_bbsr_import(
    *,
    source_root: Path = SOURCE_ROOT,
    batch_size: int = EXPECTED_BATCH_SIZE,
    confirm_schematest_write: bool = False,
    confirm_production_write: bool = False,
    trust_local_server_certificate: bool = False,
    report_path: Optional[Path] = None,
    connection_factory: Any = None,
    read_only_connection_factory: Any = None,
) -> Dict[str, Any]:
    started = time.perf_counter()
    if batch_size != EXPECTED_BATCH_SIZE:
        raise BbsrImportPreparationError(
            f"BBSR batch size must remain {EXPECTED_BATCH_SIZE}"
        )
    if confirm_schematest_write:
        raise BbsrImportPreparationError(
            "SchemaTest and TransactionTest are intentionally skipped; use --confirm-production-write for GermanyEVCharging"
        )
    if trust_local_server_certificate and not confirm_production_write:
        raise BbsrImportPreparationError(
            "the local certificate exception is only valid with explicit production confirmation"
        )

    write_mode = confirm_production_write
    report: Dict[str, Any] = {
        "runner": "tools/run_bbsr_import.py",
        "runner_version": "1.1.0-bbsr-direct-production",
        "status": "PREPARED_NOT_EXECUTED" if not write_mode else "PREPARING_WRITE",
        "phase_status": "BBSR_DRY_RUN",
        "mode": "DRY-RUN" if not write_mode else "WRITE",
        "target": "GermanyEVCharging" if write_mode else "none",
        "database_connection_attempted": False,
        "sql_attempted": False,
        "write_phase_started": False,
        "write_attempted": False,
        "writes_attempted": False,
        "writes_performed": False,
        "commit_outcome": "NOT_ATTEMPTED",
        "unknown_commit_outcome": False,
        "retry_allowed": True,
        "reconciliation_required": False,
        "batch_size": batch_size,
        "source": {
            "filename": BBSR_ENTRY.filename,
            "source_system": BBSR_ENTRY.source_system,
            "expected_sha256": BBSR_ENTRY.sha256,
            "source_root": str(Path(source_root).resolve()),
        },
        "execution_procedures": EXECUTION_PROCEDURES,
        "schema_additions": SCHEMA_ADDITIONS,
        "sql_validation": {
            "status": "PENDING_SSMS_PARSE",
            "reason": "sqlcmd is available as an execution client, but no offline SQL parser is installed; the migration was not executed during preparation.",
        },
    }

    if not write_mode:
        try:
            target = TargetConfig("DRY-RUN", "bbsr-dry-run")
            dry_run = run_dry_run(
                source_dir=Path(source_root),
                entries=BBSR_APPROVED_MANIFEST,
                target=target,
                report_path=None,
            )
            if dry_run.get("status") != "PASS":
                report.update(
                    {
                        "status": "FAIL",
                        "phase_status": "BBSR_DRY_RUN_FAILED",
                        "dry_run": dry_run,
                    }
                )
                return _finish_report(report, started, report_path)
            scan, scope = _scope(Path(source_root))
            report.update(
                {
                    "status": "PASS",
                    "phase_status": "BBSR_READY_FOR_LIVE_IMPORT",
                    "dry_run": dry_run,
                    "source_inventory": scope,
                    "fresh_load_plan": _fresh_load_plan(scope, batch_size),
                    "resource_usage": {
                        "measurement_status": "SOURCE_DRY_RUN_ONLY",
                        "peak_memory_bytes": None,
                        "duration_seconds": dry_run.get("duration_seconds"),
                    },
                }
            )
            report["resource_usage"]["duration_seconds"] = round(time.perf_counter() - started, 3)
            return _finish_report(report, started, report_path)
        except Exception as exc:
            _record_failure(report, exc, phase_status="BBSR_DRY_RUN_FAILED")
            return _finish_report(report, started, report_path)

    try:
        scan, scope = _scope(Path(source_root))
        plan = _fresh_load_plan(scope, batch_size)
    except Exception as exc:
        _record_failure(report, exc, phase_status="BBSR_IMPORT_PREPARATION_FAILED")
        return _finish_report(report, started, report_path)

    target = PRODUCTION_TARGET
    report.update({"source_inventory": scope, "fresh_load_plan": plan})

    preflight_adapter = None
    active_adapter = None
    independent_adapter = None
    baseline_before: Optional[Dict[str, Any]] = None
    loader = None
    write_failure: Optional[BaseException] = None

    try:
        readonly_factory = read_only_connection_factory or (
            lambda current_target: connect_sql_server_for_production_readonly(
                current_target,
                explicit_confirmation=True,
                trust_local_server_certificate=trust_local_server_certificate,
            )
        )
        write_factory = connection_factory or (
            lambda current_target: connect_sql_server_for_production_write(
                current_target,
                explicit_confirmation=True,
                trust_local_server_certificate=trust_local_server_certificate,
            )
        )

        report["database_connection_attempted"] = True
        preflight_adapter = readonly_factory(target)
        report["sql_attempted"] = True
        report["schema_gate"] = _schema_gate(preflight_adapter)
        baseline_before = _capture_existing_baseline(preflight_adapter)
        report["existing_baseline_before"] = baseline_before
        if any(
            int(baseline_before[name]["count"]) != expected
            for name, expected in EXISTING_BASELINE.items()
        ):
            raise BbsrImportPreparationError(
                "existing BNetzA/KBA baseline is not the verified four-workbook state"
            )
        report["source_conflict_gate"] = _source_conflict_gate(preflight_adapter)
        report["resource_gate"] = _resource_gate(preflight_adapter)
        preflight_adapter.close()
        preflight_adapter = None

        active_adapter = write_factory(target)
        report["write_phase_started"] = True
        report["sql_attempted"] = True
        loader = SqlRawLoader(
            active_adapter,
            target,
            batch_size=EXPECTED_BATCH_SIZE,
            _production_write_authorized=True,
        )
        outcome = loader.load_workbook(_path_for(source_root), BBSR_ENTRY)
        report["loader_outcome"] = outcome
        if outcome.get("status") != "PASS":
            raise BbsrImportPreparationError("BBSR loader did not return PASS")
        report["write_attempted"] = True
        report["writes_performed"] = True
        _refresh_execution_evidence(report, active_adapter, loader)
        if loader.transaction_outcome_uncertain:
            raise BbsrImportPreparationError(
                "BBSR loader reported an unknown commit outcome; reconciliation is required"
            )
    except Exception as exc:
        write_failure = exc
        _record_failure(
            report,
            exc,
            phase_status=(
                "BBSR_IMPORT_WRITE_FAILED_RECONCILIATION_REQUIRED"
                if report.get("write_phase_started")
                else "BBSR_IMPORT_PREPARATION_FAILED"
            ),
        )
        _refresh_execution_evidence(report, active_adapter, loader)
    finally:
        preflight_close_error = _close_adapter(report, preflight_adapter, "preflight")
        active_close_error = _close_adapter(report, active_adapter, "write")
        if write_failure is None and (preflight_close_error or active_close_error):
            write_failure = active_close_error or preflight_close_error
            _record_failure(
                report,
                write_failure,
                phase_status=(
                    "BBSR_IMPORT_WRITE_FAILED_RECONCILIATION_REQUIRED"
                    if report.get("write_phase_started")
                    else "BBSR_IMPORT_PREPARATION_FAILED"
                ),
            )
            _refresh_execution_evidence(report, active_adapter, loader)

    needs_reconciliation = write_failure is None or bool(report.get("reconciliation_required"))
    if not needs_reconciliation:
        return _finish_report(report, started, report_path)

    try:
        report["database_connection_attempted"] = True
        independent_adapter = readonly_factory(target)
        report["sql_attempted"] = True
        after_baseline = _capture_existing_baseline(independent_adapter)
        report["existing_baseline_after"] = after_baseline
        report["existing_record_stability"] = _existing_record_stability(
            baseline_before or {}, after_baseline
        )
        report["independent_reconciliation"] = _bbsr_reconciliation(
            independent_adapter, scan, plan
        )
    except Exception as exc:
        report["reconciliation_exception"] = _exception_details(exc)
        report["reconciliation_status"] = "FAIL"
        report["reconciliation_required"] = True
    finally:
        if _close_adapter(report, independent_adapter, "independent") is not None:
            report["reconciliation_status"] = "FAIL"
            report["reconciliation_required"] = True

    stability = report.get("existing_record_stability", {}).get("status")
    reconciliation = report.get("independent_reconciliation", {}).get("status")
    reconciliation_passed = stability == "PASS" and reconciliation == "PASS"
    report["reconciliation_status"] = "PASS" if reconciliation_passed else "FAIL"
    report["reconciliation_required"] = not reconciliation_passed
    report["retry_allowed"] = False
    if write_failure is None and reconciliation_passed:
        report["status"] = "PASS"
        report["phase_status"] = "BBSR_IMPORT_RECONCILED"
    elif write_failure is not None and reconciliation_passed:
        report["phase_status"] = "BBSR_IMPORT_FAILED_RECONCILIATION_PASS"
    else:
        report["status"] = "FAIL"
        report["phase_status"] = "BBSR_IMPORT_RECONCILIATION_FAILED"
    return _finish_report(report, started, report_path)


def main(argv: Optional[Sequence[str]] = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source-root", type=Path, default=SOURCE_ROOT)
    parser.add_argument("--batch-size", type=int, default=EXPECTED_BATCH_SIZE)
    parser.add_argument("--report", type=Path, default=PROJECT_ROOT / "reports" / "bbsr-import-dry-run.json")
    parser.add_argument(
        "--confirm-schematest-write",
        action="store_true",
        help="deprecated and rejected; SchemaTest is intentionally skipped",
    )
    parser.add_argument("--confirm-production-write", action="store_true")
    parser.add_argument("--trust-local-server-certificate", action="store_true")
    args = parser.parse_args(argv)
    try:
        report = run_bbsr_import(
            source_root=args.source_root,
            batch_size=args.batch_size,
            confirm_schematest_write=args.confirm_schematest_write,
            confirm_production_write=args.confirm_production_write,
            trust_local_server_certificate=args.trust_local_server_certificate,
            report_path=args.report,
        )
    except Exception as exc:
        report = {
            "status": "FAIL",
            "phase_status": "BBSR_IMPORT_PREPARATION_FAILED",
            "error_type": type(exc).__name__,
            "error": str(exc),
            "exception": _exception_details(exc),
            "database_connection_attempted": False,
            "sql_attempted": False,
            "write_attempted": False,
            "writes_attempted": False,
            "writes_performed": False,
            "commit_outcome": "NOT_ATTEMPTED",
            "unknown_commit_outcome": False,
            "retry_allowed": True,
            "reconciliation_required": False,
        }
        _write_report(args.report, report)
    print(json.dumps(report, ensure_ascii=False, indent=2, sort_keys=True, default=str))
    return 0 if report.get("status") in {"PASS", "PREPARED_NOT_EXECUTED"} else 1


if __name__ == "__main__":
    raise SystemExit(main())

