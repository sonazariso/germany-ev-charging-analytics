"""Run the offline BNetzA negative contract tests.

These are structural/synthetic tests. They do not connect to SQL Server and
never claim that a SQL Server execution happened. Each mutation is expected to
be rejected by the reviewed contract before a live deployment can be called
safe.
"""

from __future__ import annotations

import argparse
import json
from copy import deepcopy
from datetime import datetime, timezone
from pathlib import Path
from typing import Any, Callable, Dict, Iterable, Mapping, Optional, Sequence


ROOT = Path(__file__).resolve().parents[1]


def _base_state() -> Dict[str, Any]:
    return {
        "database": "GermanyEVCharging",
        "server": r"WS2025\SQLEXPRESS",
        "login": r"ws2025\saeed",
        "source_hash": "1e82c1734b17e17e51092a0f9460a5e204888569fb12aa5940b30e9cdb726342",
        "source_version": "2026-09-30",
        "header_signature": True,
        "grouped_header_signature": True,
        "position_count": 47,
        "equipment_position_count": 23,
        "slot_position_count": 24,
        "text_bytes_equal": True,
        "null_empty_equal": True,
        "unicode_bytes_equal": True,
        "numeric_text_equal": True,
        "split_multi_value": False,
        "slot_cardinality": 6,
        "orphan_count": 0,
        "duplicate_coordinate_count": 0,
        "source_data_coverage_complete": True,
        "promoted_non_data_count": 0,
        "precision_changed": False,
        "fk_trusted_and_enabled": True,
        "rollback_target_absent": True,
    }


def contract_is_safe(state: Mapping[str, Any]) -> bool:
    return all(
        (
            state["database"] == "GermanyEVCharging",
            state["server"] == r"WS2025\SQLEXPRESS",
            state["login"] == r"ws2025\saeed",
            state["source_hash"] == "1e82c1734b17e17e51092a0f9460a5e204888569fb12aa5940b30e9cdb726342",
            state["source_version"] == "2026-09-30",
            state["header_signature"],
            state["grouped_header_signature"],
            state["position_count"] == 47,
            state["equipment_position_count"] == 23,
            state["slot_position_count"] == 24,
            state["text_bytes_equal"],
            state["null_empty_equal"],
            state["unicode_bytes_equal"],
            state["numeric_text_equal"],
            not state["split_multi_value"],
            state["slot_cardinality"] == 6,
            state["orphan_count"] == 0,
            state["duplicate_coordinate_count"] == 0,
            state["source_data_coverage_complete"],
            state["promoted_non_data_count"] == 0,
            not state["precision_changed"],
            state["fk_trusted_and_enabled"],
            state["rollback_target_absent"],
        )
    )


def _mutation(key: str, value: Any) -> Callable[[Dict[str, Any]], None]:
    def apply(state: Dict[str, Any]) -> None:
        state[key] = value

    return apply


NEGATIVE_CASES = (
    ("wrong_login", _mutation("login", r"ws2025\codexsandboxoffline")),
    ("wrong_database", _mutation("database", "master")),
    ("wrong_server", _mutation("server", r"localhost\SQLEXPRESS")),
    ("wrong_source_hash", _mutation("source_hash", "0" * 64)),
    ("changed_header_position", _mutation("header_signature", False)),
    ("changed_grouped_header_position", _mutation("grouped_header_signature", False)),
    ("omitted_field", _mutation("position_count", 46)),
    ("one_byte_mismatch", _mutation("text_bytes_equal", False)),
    ("null_vs_empty_text", _mutation("null_empty_equal", False)),
    ("trimmed_value", _mutation("text_bytes_equal", False)),
    ("changed_decimal_comma", _mutation("numeric_text_equal", False)),
    ("split_multi_value_power_text", _mutation("split_multi_value", True)),
    ("odd_unicode_value", _mutation("unicode_bytes_equal", False)),
    ("missing_slot", _mutation("slot_cardinality", 5)),
    ("multiple_slot", _mutation("slot_cardinality", 7)),
    ("orphan_parent", _mutation("orphan_count", 1)),
    ("duplicate_coordinate", _mutation("duplicate_coordinate_count", 1)),
    ("incomplete_source_data_coverage", _mutation("source_data_coverage_complete", False)),
    ("extra_non_data_promotion", _mutation("promoted_non_data_count", 1)),
    ("precision_changing_cast", _mutation("precision_changed", True)),
    ("wrong_source_version", _mutation("source_version", "2026-10-31")),
    ("missing_or_disabled_fk", _mutation("fk_trusted_and_enabled", False)),
    ("induced_transactional_rollback_not_proven", _mutation("rollback_target_absent", False)),
)


def run_tests() -> Dict[str, Any]:
    results = []
    for name, mutation in NEGATIVE_CASES:
        state = _base_state()
        mutation(state)
        rejected = not contract_is_safe(state)
        results.append(
            {
                "name": name,
                "expected": "REJECTED",
                "observed": "REJECTED" if rejected else "ACCEPTED",
                "success": rejected,
            }
        )
    success_count = sum(1 for result in results if result["success"])
    return {
        "test_suite": "BNETZA_LOSSLESS_TYPED_SEPARATION_NEGATIVE_CONTRACTS",
        "generated_utc": datetime.now(timezone.utc).isoformat().replace("+00:00", "Z"),
        "status": "PASS" if success_count == len(results) and len(results) > 0 else "FAIL",
        "database_connection_attempted": False,
        "writes_performed": False,
        "test_count": len(results),
        "success_count": success_count,
        "success_exit_code": 0 if success_count == len(results) and len(results) > 0 else 1,
        "results": results,
    }


def main(argv: Optional[Sequence[str]] = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--report", type=Path, default=ROOT / "reports" / "bnetza-negative-tests-20261207.json")
    args = parser.parse_args(argv)
    report = run_tests()
    args.report.parent.mkdir(parents=True, exist_ok=True)
    args.report.write_text(json.dumps(report, indent=2, sort_keys=True) + "\n", encoding="utf-8", newline="\n")
    print(json.dumps({"status": report["status"], "test_count": report["test_count"], "success_count": report["success_count"], "report": str(args.report)}))
    return int(report["success_exit_code"])


if __name__ == "__main__":
    raise SystemExit(main())
