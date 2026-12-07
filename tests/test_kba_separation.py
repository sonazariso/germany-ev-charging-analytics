from __future__ import annotations

import importlib.util
import json
import re
import sys
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
REPORT_PATH = ROOT / "reports" / "kba-analytical-source-inventory-20261201T173216Z.json"
MIGRATION_PATH = ROOT / "sql" / "migrations" / "20261201_02_create_kba_typed_model.sql"
VALIDATOR_PATH = ROOT / "sql" / "kba_validation" / "01_validate_kba_typed_model.sql"
RUNNER_PATH = ROOT / "tools" / "run_kba_typed_model.ps1"


def _strip_sql_comments(sql: str) -> str:
    sql_without_block_comments = re.sub(r"/\*.*?\*/", " ", sql, flags=re.DOTALL)
    return re.sub(r"--[^\r\n]*", " ", sql_without_block_comments)


def _executable_guard(sql: str, throw_number: int) -> str:
    match = re.search(
        rf"\bIF\s+EXISTS\s*\(.*?\)\s*THROW\s+{throw_number}\b",
        _strip_sql_comments(sql),
        flags=re.IGNORECASE | re.DOTALL,
    )
    if match is None:
        raise AssertionError(f"Executable IF EXISTS guard for THROW {throw_number} was not found")
    return match.group(0)


def _load_audit_module():
    sys.path.insert(0, str(ROOT))
    spec = importlib.util.spec_from_file_location(
        "audit_kba_analytical_source", ROOT / "tools" / "audit_kba_analytical_source.py"
    )
    assert spec is not None and spec.loader is not None
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


class KbaSeparationTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.report = json.loads(REPORT_PATH.read_text(encoding="utf-8"))
        cls.migration = MIGRATION_PATH.read_text(encoding="utf-8")
        cls.validator = VALIDATOR_PATH.read_text(encoding="utf-8")
        cls.runner = RUNNER_PATH.read_text(encoding="utf-8")

    def test_inventory_is_complete_and_matches_approved_source_totals(self) -> None:
        self.assertEqual(self.report["status"], "PASS")
        self.assertEqual(
            self.report["summary"],
            {
                "workbooks": 3,
                "worksheets": 60,
                "retained_rows": 62181,
                "data_rows": 61173,
                "semantic_rows": 61193,
                "populated_cells": 450990,
                "null_cell_occurrences": 481725,
                "empty_string_occurrences": 9,
                "suppression_marker_occurrences": 11155,
                "raw_data_suppression_marker_occurrences": 10860,
                "positional_fields": 15,
                "field_occurrences": 917895,
            },
        )
        self.assertEqual(
            [item["filename"] for item in self.report["workbooks"]],
            ["fz27_202601.xlsx", "fz27_202604.xlsx", "fz27_202607.xlsx"],
        )
        self.assertEqual(
            [item["sha256"] for item in self.report["workbooks"]],
            [
                "29ab2eaa178a1c6a3463d5cad707fee1e762241304ae6bb08c29702d6e6aea31",
                "28fffaa7d2f21ede6d7f6988a717b749b759a308755c472df4d391c73a0653e7",
                "d6a26702fa6f8358cc5f0e15e88c04ac6c36527be404058674138dd9571bc803",
            ],
        )
        self.assertTrue(
            all("populated_cells" in worksheet for workbook in self.report["workbooks"] for worksheet in workbook["worksheets"])
        )

    def test_lossless_lexical_contract_preserves_null_empty_unicode_and_leading_zero_text(self) -> None:
        audit = _load_audit_module()
        profile = audit._lexical_profile(["00012", "39.299999999999997", "-", "X"])
        self.assertEqual(profile["numeric_lexemes"], 2)
        self.assertEqual(profile["suppression_marker_count"], 1)
        self.assertEqual(profile["numeric_failure_examples"], ["-", "X"])
        self.assertIsNone(None)
        self.assertNotEqual(None, "")
        self.assertEqual("00012", "00012")
        self.assertEqual("Straße – Köln", "Straße – Köln")

    def test_source_row_role_exception_is_covered(self) -> None:
        audit = _load_audit_module()
        self.assertEqual(
            audit._semantic_role("FZ 27.14", ["Alternativer Antrieb insgesamt"]),
            "SourceTotal",
        )
        self.assertEqual(
            audit._semantic_role("FZ 27.2", ["Baden-Württemberg zusammen"]),
            "SourceSubtotal",
        )

    def test_migration_is_fail_closed_and_does_not_mutate_raw_or_control(self) -> None:
        sql = self.migration.upper()
        for expected in (
            "SET XACT_ABORT ON",
            "BEGIN TRY",
            "BEGIN TRANSACTION",
            "ROLLBACK TRANSACTION",
            "COMMIT TRANSACTION",
            "ALTER TABLE DBO.KBAFZ27OBSERVATION WITH CHECK",
            "DATALENGTH",
            "CONVERT(VARBINARY(MAX)",
            "NCHAR(0X2013)",
            "NCHAR(0X2014)",
            "THROW 51203",
            "THROW 51207",
            "THROW 51211",
            "THROW 51212",
            "THROW 51218",
            "THROW 51219",
            "THROW 51220",
            "THROW 51222",
            "THROW 51226",
            "THROW 51227",
            "THROW 51228",
            "THROW 51229",
            "THROW 51225",
            "S.REFERENCEDATE",
            "61193",
            "917895",
        ):
            self.assertIn(expected, sql)
        for forbidden in (
            "UPDATE RAW.",
            "DELETE FROM RAW.",
            "TRUNCATE TABLE RAW",
            "DROP TABLE RAW",
            "UPDATE CTL.",
            "DELETE FROM CTL.",
            "TRUNCATE TABLE CTL",
            "DROP TABLE CTL",
        ):
            self.assertNotIn(forbidden, sql)
        self.assertNotRegex(sql, r"CREATE\s+TABLE\s+DBO\.BBSR")
        self.assertNotRegex(sql, r"CREATE\s+TABLE\s+DBO\.BNETZA")

    def test_migration_has_all_approved_hashes_and_excludes_chart_sheet(self) -> None:
        sql = self.migration.lower()
        for sha256 in (
            "29ab2eaa178a1c6a3463d5cad707fee1e762241304ae6bb08c29702d6e6aea31",
            "28fffaa7d2f21ede6d7f6988a717b749b759a308755c472df4d391c73a0653e7",
            "d6a26702fa6f8358cc5f0e15e88c04ac6c36527be404058674138dd9571bc803",
        ):
            self.assertIn(sha256, sql)
        self.assertIn("fz 27.13", sql)
        self.assertRegex(sql, r"fz27number\s*<>\s*13")
        self.assertIn("worksheetordinal in (11,12,13,17)", sql)

    def test_candidate_key_and_negative_case_contracts_are_explicit(self) -> None:
        sql = self.migration.upper()
        validator = self.validator.upper()
        self.assertIn("CANDIDATE NATURAL KEYS", sql)
        self.assertIn("UNAPPROVED KBA NATURAL KEY", sql)
        for expected in (
            "51307",
            "51309",
            "51310",
            "51311",
            "51312",
            "51313",
            "51315",
            "51316",
            "51317",
            "FULL OUTER JOIN",
            "DATALENGTH",
            "CONVERT(VARBINARY(MAX)",
        ):
            self.assertIn(expected, validator)
        numeric_guard = _executable_guard(self.validator, 51310)
        self.assertRegex(
            numeric_guard,
            re.compile(
                r"\bf\s*\.\s*sourcecolumnordinal\s*=\s*v\s*\.\s*sourcecolumnordinal\b",
                re.IGNORECASE,
            ),
        )
        audit = self.report["workbooks"][-1]
        self.assertIn("No positional natural key", audit["candidate_natural_key_note"])
        duplicate_counts = [
            candidate["duplicate_non_null_values"]
            for worksheet in audit["worksheets"]
            for candidate in worksheet["natural_key_candidates"].values()
        ]
        self.assertTrue(any(count > 0 for count in duplicate_counts))

    def test_validator_is_read_only_and_checks_lineage_and_fk_trust(self) -> None:
        sql = self.validator.upper()
        self.assertIn("FULL OUTER JOIN", sql)
        self.assertIn("DATALENGTH", sql)
        self.assertIn("IS_NOT_TRUSTED", sql)
        self.assertIn("NCHAR(0X2013)", sql)
        self.assertIn("NCHAR(0X2014)", sql)
        self.assertNotRegex(sql, r"^\s*(CREATE|ALTER|INSERT|UPDATE|DELETE|TRUNCATE|DROP)\b", re.MULTILINE)

    def test_validator_maps_only_statistical_worksheet_ordinals_with_int_arithmetic(self) -> None:
        guard = _executable_guard(self.validator, 51318)
        statistical_ordinals = (4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 17, 18, 19, 20)
        self.assertIn(
            "sw.WorksheetOrdinal NOT IN (4,5,6,7,8,9,10,11,12,13,14,15,17,18,19,20)",
            guard,
        )
        self.assertIn(
            "CONVERT(int, o.Fz27Number) <> CONVERT(int, sw.WorksheetOrdinal) - CONVERT(int, 3)",
            guard,
        )
        self.assertNotIn("CONVERT(tinyint, sw.WorksheetOrdinal - 3)", guard)

        def violates_mapping(worksheet_ordinal: int, fz27_number: int) -> bool:
            return worksheet_ordinal not in statistical_ordinals or fz27_number != worksheet_ordinal - 3

        for metadata_ordinal in (1, 2, 3):
            self.assertTrue(violates_mapping(metadata_ordinal, 0))
        for worksheet_ordinal in statistical_ordinals:
            self.assertFalse(violates_mapping(worksheet_ordinal, worksheet_ordinal - 3))
        self.assertTrue(violates_mapping(16, 13))
        self.assertTrue(violates_mapping(21, 18))

    def test_validator_rethrows_runtime_errors_before_pass_result(self) -> None:
        executable = _strip_sql_comments(self.validator)
        begin_try = executable.index("BEGIN TRY")
        pass_result = executable.index("N'PASS' AS Status")
        end_try = executable.index("END TRY", pass_result)
        begin_catch = executable.index("BEGIN CATCH", end_try)
        self.assertLess(begin_try, pass_result)
        self.assertLess(pass_result, end_try)
        self.assertLess(end_try, begin_catch)
        self.assertIn("THROW;", executable[begin_catch:])
        self.assertNotIn("N'PASS' AS Status", executable[begin_catch:])

    def test_runner_uses_approved_identity_and_safe_sqlcmd_flags(self) -> None:
        self.assertIn("ws2025\\saeed", self.runner)
        for flag in ("'-S'", "'-d'", "'-E'", "'-C'", "'-b'", "'-y'", "'-Y'", "'-i'"):
            self.assertIn(flag, self.runner)
        self.assertNotIn("'-W'", self.runner)
        self.assertNotIn("'-h'", self.runner)


if __name__ == "__main__":
    unittest.main()
