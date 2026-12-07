"""Offline/static gates for the BNetzA RAW-to-typed separation package."""

from __future__ import annotations

import json
import re
import subprocess
import sys
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
MIGRATION = ROOT / "sql" / "migrations" / "20261207_01_create_bnetza_typed_model.sql"
READINESS = ROOT / "sql" / "bnetza_validation" / "00_bnetza_source_readiness.sql"
VALIDATOR = ROOT / "sql" / "bnetza_validation" / "01_validate_bnetza_typed_model.sql"
DIAGNOSTIC = ROOT / "sql" / "bnetza_validation" / "02_diagnose_bnetza_position_slot.sql"
BASELINE = ROOT / "sql" / "bnetza_validation" / "03_bnetza_raw_baseline.sql"
ROLLBACK = ROOT / "sql" / "bnetza_validation" / "04_verify_bnetza_rollback_state.sql"
RUNNER = ROOT / "tools" / "deploy_bnetza_typed_model.ps1"
RUNNER_CONTRACT = ROOT / "tools" / "bnetza_runner_contract.ps1"
NEGATIVE_RUNNER = ROOT / "tools" / "run_bnetza_negative_tests.py"
RUNNER_CONTRACT_TEST = ROOT / "tools" / "test_bnetza_runner_contracts.ps1"
SOURCE_AUDIT = ROOT / "tools" / "audit_bnetza_source_separation.py"
SOURCE_REPORT = ROOT / "reports" / "bnetza-source-audit-20261207.json"
NEGATIVE_REPORT = ROOT / "reports" / "bnetza-negative-tests-20261207.json"


def _read(path: Path) -> str:
    return path.read_text(encoding="utf-8-sig")


def _equipment_lineage_mismatch_count(raw_rows: list[dict], typed_rows: list[dict]) -> int:
    """Model the validator's equipment-coordinate contract without SQL Server."""

    raw_data = {
        (row["file_id"], row["sheet_id"], row["row_number"]): row
        for row in raw_rows
        if row["row_kind"] == "Data"
    }
    typed = {
        (row["file_id"], row["sheet_id"], row["row_number"]): row
        for row in typed_rows
    }
    mismatch_count = 0
    for coordinate in raw_data.keys() | typed.keys():
        source = raw_data.get(coordinate)
        target = typed.get(coordinate)
        if source is None or target is None:
            mismatch_count += 1
            continue
        if target["row_kind"] != "Data":
            mismatch_count += 1
            continue
        if any(target[field] != source[field] for field in ("identifier", "presence", "row_hash")):
            mismatch_count += 1
    return mismatch_count


class BnetzaTypedSeparationStaticTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.migration = _read(MIGRATION)
        cls.readiness = _read(READINESS)
        cls.validator = _read(VALIDATOR)
        cls.diagnostic = _read(DIAGNOSTIC)
        cls.baseline = _read(BASELINE)
        cls.rollback = _read(ROLLBACK)
        cls.runner = _read(RUNNER)
        cls.runner_contract = _read(RUNNER_CONTRACT)
        cls.source_audit = _read(SOURCE_AUDIT)
        cls.source_report = json.loads(SOURCE_REPORT.read_text(encoding="utf-8"))
        cls.negative_report = json.loads(NEGATIVE_REPORT.read_text(encoding="utf-8"))

    def test_source_audit_passes_without_database_or_workbook_write(self) -> None:
        self.assertEqual(self.source_report["status"], "PASS")
        self.assertFalse(self.source_report["database_connection_attempted"])
        self.assertFalse(self.source_report["writes_performed"])
        inventory = self.source_report["source_inventory"]
        self.assertEqual(inventory["retained_rows"], 117673)
        self.assertEqual(inventory["data_rows"], 117662)
        self.assertEqual(inventory["populated_cells_entire_retained_worksheet"], 2797764)
        self.assertEqual(inventory["total_six_slot_occurrences"], 705972)
        self.assertEqual(inventory["populated_point_slots"], 211253)
        self.assertEqual(inventory["declared_charging_points"], 211253)
        self.assertEqual(len(self.source_report["position_mapping"]), 47)
        self.assertEqual(self.source_report["reader_evidence"]["row_hash_chain_sha256"], "655850b9f6431743a9ec5ac6b593f614e3b78ebd95143762822f58d8bcff7896")
        self.assertEqual(self.source_report["reader_evidence"]["presence_mask_chain_sha256"], "bf2e9df15fd09dd22d3bb9a0bf2eadc4cd550c4cc812262e2fe723fd091b72d0")

    def test_mapping_is_exactly_23_equipment_and_24_slot_positions(self) -> None:
        mapping = self.source_report["position_mapping"]
        self.assertEqual([item["raw_column"] for item in mapping[:23]], [f"col_{chr(96 + i)}" for i in range(1, 24)])
        self.assertEqual(mapping[23]["raw_column"], "col_x")
        self.assertEqual(mapping[-1]["raw_column"], "col_au")
        self.assertTrue(all(item["grain"] == "equipment_observation" for item in mapping[:23]))
        self.assertTrue(all(item["grain"] == "point_slot_occurrence" for item in mapping[23:]))
        self.assertEqual(mapping[23]["slot_ordinal"], 1)
        self.assertEqual(mapping[47 - 1]["slot_ordinal"], 6)
        self.assertIn("source_header_utf8_hex", mapping[0])
        self.assertIn("source_header_utf16le_hex", mapping[0])
        self.assertIn("source_header_codepoints", mapping[0])

    def test_migration_is_atomic_dynamic_and_lossless(self) -> None:
        sql = self.migration.upper()
        for expected in (
            "SET XACT_ABORT ON",
            "BEGIN TRY",
            "BEGIN TRANSACTION",
            "COMMIT TRANSACTION",
            "ROLLBACK TRANSACTION",
            "DATALENGTH",
            "CONVERT(VARBINARY(MAX)",
            "FULL OUTER JOIN",
            "DBO.BNETZAEQUIPMENTOBSERVATION",
            "DBO.BNETZAPOINTSLOTOCCURRENCE",
            "DBO.VBNETZAPOPULATEDPOINTSLOT",
            "DM_DB_LOG_SPACE_USAGE",
            "DM_OS_VOLUME_STATS",
            "SOURCEFILEID = @SOURCEFILEID",
            "SOURCEWORKSHEETID = @SOURCEWORKSHEETID",
            "117662",
            "705972",
            "5530114",
            "211253",
        ):
            self.assertIn(expected, sql)
        self.assertNotIn("FLOAT", sql)
        self.assertNotIn("REAL", sql)
        self.assertNotIn("DECIMAL(", sql)
        self.assertNotRegex(sql, r"SOURCEFILEID\s*=\s*[1234]\b")
        self.assertNotRegex(sql, r"SOURCEWORKSHEETID\s*=\s*[1234]\b")
        for forbidden in (
            r"UPDATE\s+RAW\.", r"DELETE\s+FROM\s+RAW\.", r"TRUNCATE\s+TABLE\s+RAW",
            r"DROP\s+TABLE\s+RAW", r"UPDATE\s+CTL\.", r"DELETE\s+FROM\s+CTL\.",
            r"TRUNCATE\s+TABLE\s+CTL", r"DROP\s+TABLE\s+CTL", r"CREATE\s+TABLE\s+DBO\.BBSR",
            r"CREATE\s+TABLE\s+DBO\.KBA",
        ):
            self.assertNotRegex(sql, forbidden)

    def test_typed_schema_retains_text_and_lineage_contract(self) -> None:
        sql = self.migration.upper()
        self.assertEqual(len(re.findall(r"CREATE\s+TABLE\s+DBO\.BNETZA", sql)), 2)
        for column_pattern in (
            r"SOURCEFILEID\s+BIGINT\s+NOT NULL",
            r"SOURCEWORKSHEETID\s+BIGINT\s+NOT NULL",
            r"SOURCEROWNUMBER\s+INT\s+NOT NULL",
            r"SOURCEFILENAME\s+NVARCHAR\(260\)",
            r"SOURCEVERSIONCODE",
            r"SOURCEFILESHA256\s+VARBINARY\(32\)",
            r"WORKSHEETNAME",
            r"REFERENCEDATE\s+DATE\s+NOT NULL",
            r"SOURCEIDENTIFIER",
            r"SOURCECOLUMNPRESENCEMASK\s+VARBINARY\(6\)",
            r"SOURCEROWSHA256\s+VARBINARY\(32\)",
            r"NVARCHAR\(MAX\)",
            r"PK_BNETZAEQUIPMENTOBSERVATION_SOURCECOORDINATE",
            r"PK_BNETZAPOINTSLOTOCCURRENCE_SOURCECOORDINATESLOT",
            r"FK_BNETZAEQUIPMENTOBSERVATION_RAWCOORDINATE",
            r"FK_BNETZAPOINTSLOTOCCURRENCE_EQUIPMENTOBSERVATION",
        ):
            self.assertRegex(sql, column_pattern)
        for source_column in (
            "R.COL_A", "R.COL_B", "R.COL_C", "R.COL_D", "R.COL_E", "R.COL_F", "R.COL_G", "R.COL_H",
            "R.COL_I", "R.COL_J", "R.COL_K", "R.COL_L", "R.COL_M", "R.COL_N", "R.COL_O", "R.COL_P",
            "R.COL_Q", "R.COL_R", "R.COL_S", "R.COL_T", "R.COL_U", "R.COL_V", "R.COL_W",
            "R.COL_X", "R.COL_Y", "R.COL_Z", "R.COL_AA", "R.COL_AB", "R.COL_AC", "R.COL_AD",
            "R.COL_AE", "R.COL_AF", "R.COL_AG", "R.COL_AH", "R.COL_AI", "R.COL_AJ", "R.COL_AK",
            "R.COL_AL", "R.COL_AM", "R.COL_AN", "R.COL_AO", "R.COL_AP", "R.COL_AQ", "R.COL_AR",
            "R.COL_AS", "R.COL_AT", "R.COL_AU",
        ):
            self.assertIn(source_column, sql)

    def test_cross_table_row_kind_comparisons_use_explicit_target_collation(self) -> None:
        """Regression coverage for SQL Server Msg 468 in both lineage guards."""
        sql = self.migration
        expected_collation = "COLLATE Latin1_General_100_BIN2"
        self.assertEqual(
            sql.count(f"e.SourceRowKind <> r.SourceRowKind {expected_collation}"),
            1,
        )
        self.assertEqual(
            sql.count(f"p.SourceRowKind <> r.SourceRowKind {expected_collation}"),
            1,
        )
        self.assertNotIn("e.SourceRowKind <> r.SourceRowKind\n", sql)
        self.assertNotIn("p.SourceRowKind <> r.SourceRowKind\n", sql)
        self.assertNotIn("DATABASE_DEFAULT", sql.upper())

    def test_cross_table_text_validation_remains_byte_exact(self) -> None:
        sql = self.migration.upper()
        for expression in (
            "CONVERT(VARBINARY(MAX), E.SOURCEIDENTIFIER) <> CONVERT(VARBINARY(MAX), R.SOURCEIDENTIFIER)",
            "CONVERT(VARBINARY(MAX), P.SOURCEIDENTIFIER) <> CONVERT(VARBINARY(MAX), R.SOURCEIDENTIFIER)",
            "CONVERT(VARBINARY(MAX), S.SOURCEVALUETEXT) <> CONVERT(VARBINARY(MAX), T.SOURCEVALUETEXT)",
        ):
            self.assertIn(expression, sql)
        self.assertNotIn("S.SOURCEVALUETEXT <> T.SOURCEVALUETEXT", sql)
        self.assertNotIn("E.SOURCEIDENTIFIER <> R.SOURCEIDENTIFIER", sql)
        self.assertNotIn("P.SOURCEIDENTIFIER <> R.SOURCEIDENTIFIER", sql)

    def test_readiness_and_baseline_are_read_only_and_gate_counts(self) -> None:
        for content in (self.readiness, self.baseline, self.rollback):
            upper = content.upper()
            self.assertNotRegex(upper, r"^\s*(CREATE|ALTER|INSERT|UPDATE|DELETE|TRUNCATE|DROP)\b", re.MULTILINE)
            self.assertIn("WS2025", upper)
            self.assertIn("SQLEXPRESS", upper)
        for expected in ("2797764", "117673", "117662", "705972", "211253", "SOURCEFILEHASHES"):
            self.assertIn(expected, self.readiness.upper())
        self.assertIn("RAW_BASELINE_PAYLOAD_SHA256", self.baseline)
        self.assertIn("FOR JSON PATH, INCLUDE_NULL_VALUES", self.baseline)

    def test_validator_is_independent_read_only_and_exact(self) -> None:
        upper = self.validator.upper()
        self.assertNotRegex(upper, r"^\s*(CREATE|ALTER|INSERT|UPDATE|DELETE|TRUNCATE|DROP)\b", re.MULTILINE)
        for expected in (
            "FULL OUTER JOIN",
            "DATALENGTH",
            "CONVERT(VARBINARY(MAX)",
            "SOURCECOLUMNPRESENCEMASK",
            "RAW_BASELINE_PAYLOAD_SHA256",
            "RAW_BASELINE_CONTROL_SHA256",
            "PRESENCEMASKMISMATCHCOUNT",
            "VIEWCLASSIFICATIONMISMATCHCOUNT",
            "N'PASS' AS FINALSTATUS",
        ):
            self.assertIn(expected, upper)

    def test_equipment_lineage_uses_data_only_raw_cte_and_keeps_bidirectional_contract(self) -> None:
        upper = self.validator.upper()
        lineage_start = upper.index(";WITH RAWDATAROWS AS")
        lineage_end = upper.index("@POINTLINEAGEMISMATCHCOUNT = COUNT_BIG(*)")
        lineage = upper[lineage_start:lineage_end]

        self.assertIn(";WITH RAWDATAROWS AS", lineage)
        self.assertRegex(lineage, r"WITH RAWDATAROWS AS\s*\(\s*SELECT R\.\*\s*FROM RAW\.BNETZAROWS AS R\s*WHERE R\.SOURCEROWKIND = 'DATA'")
        self.assertIn("FULL OUTER JOIN RAWDATAROWS AS R", lineage)
        self.assertNotIn("FULL OUTER JOIN RAW.BNETZAROWS AS R", lineage)
        self.assertNotIn("E.SOURCEFILEID IS NULL AND R.SOURCEROWKIND = 'DATA'", lineage)
        self.assertIn("E.SOURCEFILEID IS NULL", lineage)
        self.assertIn("R.SOURCEFILEID IS NULL", lineage)
        self.assertIn("E.SOURCEROWKIND <> 'DATA'", lineage)
        for expression in (
            "CONVERT(VARBINARY(MAX), E.SOURCEIDENTIFIER) <> CONVERT(VARBINARY(MAX), R.SOURCEIDENTIFIER)",
            "DATALENGTH(E.SOURCECOLUMNPRESENCEMASK) <> DATALENGTH(R.SOURCECOLUMNPRESENCEMASK)",
            "CONVERT(VARBINARY(MAX), E.SOURCEROWSHA256) <> CONVERT(VARBINARY(MAX), R.SOURCEROWSHA256)",
        ):
            self.assertIn(expression, lineage)

        raw_data = {
            "file_id": 1,
            "sheet_id": 1,
            "row_number": 12,
            "row_kind": "Data",
            "identifier": "row-12",
            "presence": b"\x01",
            "row_hash": b"\x02",
        }
        typed_data = dict(raw_data)
        self.assertEqual(_equipment_lineage_mismatch_count([raw_data], [typed_data]), 0)
        self.assertGreater(_equipment_lineage_mismatch_count([raw_data], []), 0)
        self.assertGreater(_equipment_lineage_mismatch_count([raw_data], [typed_data, {**typed_data, "row_number": 13}]), 0)
        self.assertGreater(_equipment_lineage_mismatch_count([raw_data], [{**typed_data, "row_number": 13}]), 0)
        self.assertGreater(_equipment_lineage_mismatch_count([raw_data], [{**typed_data, "row_kind": "Header"}]), 0)
        self.assertEqual(
            _equipment_lineage_mismatch_count(
                [raw_data, {**raw_data, "row_number": 1, "row_kind": "Header"}],
                [typed_data],
            ),
            0,
        )

    def test_position_diagnostic_covers_all_positions_and_slots(self) -> None:
        upper = self.diagnostic.upper()
        self.assertIn("DECLARE @POSITIONSUMMARY TABLE", upper)
        self.assertIn("EXACTMISMATCHOCCURRENCES", upper)
        for number in (1,):
            self.assertIn(f"CONVERT(TINYINT,{number})", upper.replace(" ", ""))
        compact = upper.replace(" ", "")
        self.assertIn("(24,N'COL_X'", compact)
        self.assertIn("(47,N'COL_AU'", compact)
        for column in ("R.COL_X", "R.COL_Y", "R.COL_Z", "R.COL_AA", "R.COL_AB", "R.COL_AU"):
            self.assertIn(column, upper)
        self.assertIn("SLOTCLASSIFICATIONMISMATCHCOUNT", upper)

    def test_runner_refuses_sandbox_and_uses_version_safe_sqlcmd(self) -> None:
        runner_text = self.runner + self.runner_contract
        self.assertIn("ws2025\\saeed", self.runner)
        self.assertIn("currentIdentity", self.runner)
        self.assertIn("-cne $approvedIdentity", self.runner)
        for flag in ("'-S'", "'-E'", "'-C'", "'-d'", "'-b'", "'-y'", "'-Y'", "'-i'"):
            self.assertIn(flag, self.runner)
        self.assertNotIn("'-W'", self.runner)
        self.assertNotIn("'-h'", self.runner)
        self.assertIn("COMMITTED_PENDING_INDEPENDENT_VALIDATION", runner_text)
        self.assertIn("baselineUnchanged", self.runner)
        self.assertIn("PASS_TARGETS_ABSENT", runner_text)

    def test_runner_uses_exact_readiness_contract_and_safe_reporting(self) -> None:
        runner_text = self.runner + self.runner_contract
        self.assertIn("bnetza_runner_contract.ps1", self.runner)
        self.assertIn("Test-BnetzaReadinessOutput", runner_text)
        self.assertIn("BNETZA_READONLY_SOURCE_READINESS", runner_text)
        self.assertNotIn("FinalStatus\\s+PASS", runner_text)
        self.assertIn("Test-BnetzaFinalNumericPassOutput", runner_text)
        self.assertIn("Write-BnetzaEvidence", runner_text)
        self.assertIn("Read-BnetzaCapturedText", runner_text)

    def test_runner_contract_powerShell_fixture_suite_passes_without_database(self) -> None:
        completed = subprocess.run(
            [
                "powershell.exe",
                "-NoProfile",
                "-NonInteractive",
                "-ExecutionPolicy",
                "Bypass",
                "-File",
                str(RUNNER_CONTRACT_TEST),
            ],
            cwd=ROOT,
            capture_output=True,
            text=True,
            check=False,
        )
        self.assertEqual(completed.returncode, 0, completed.stderr)
        result = json.loads(completed.stdout)
        self.assertEqual(result["status"], "PASS")
        self.assertEqual(result["test_count"], 12)
        self.assertEqual(result["passed"], result["test_count"])
        self.assertEqual(result["failed"], 0)
        self.assertFalse(result["database_connection_attempted"])
        self.assertFalse(result["writes_performed"])
        self.assertFalse(result["migration_invoked"])

    def test_negative_suite_has_positive_count_and_success_exit_code(self) -> None:
        self.assertGreater(self.negative_report["test_count"], 0)
        self.assertEqual(self.negative_report["success_exit_code"], 0)
        self.assertEqual(self.negative_report["success_count"], self.negative_report["test_count"])
        self.assertFalse(self.negative_report["database_connection_attempted"])
        self.assertFalse(self.negative_report["writes_performed"])
        self.assertTrue(all(item["observed"] == "REJECTED" and item["success"] for item in self.negative_report["results"]))

    def test_negative_runner_reexecutes_with_zero_exit(self) -> None:
        completed = subprocess.run(
            [sys.executable, str(NEGATIVE_RUNNER), "--report", str(ROOT / "reports" / "bnetza-negative-tests-static-recheck.json")],
            cwd=ROOT,
            capture_output=True,
            text=True,
            check=False,
        )
        self.assertEqual(completed.returncode, 0, completed.stderr)
        result = json.loads(completed.stdout)
        self.assertGreater(result["test_count"], 0)
        self.assertEqual(result["success_count"], result["test_count"])


if __name__ == "__main__":
    unittest.main()
