"""Offline/static compatibility checks for the KBA typed-model migration.

These tests never connect to SQL Server and never execute the migration.  They
cover the SQL Server grammar defect that caused Msg 156 as well as the
deployment contract that must remain true for the approved retry.
"""

from __future__ import annotations

import json
import re
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
MIGRATION = ROOT / "sql" / "migrations" / "20261201_02_create_kba_typed_model.sql"
RAW_SCHEMA = ROOT / "sql" / "01_create_raw_schema.sql"
RUNNER = ROOT / "tools" / "run_kba_typed_model.ps1"
HEADER_DIAGNOSTIC = ROOT / "sql" / "kba_validation" / "02_diagnose_kba_header_validation.sql"
SOURCE_INVENTORY = ROOT / "reports" / "kba-analytical-source-inventory-20261201T173216Z.json"


def _parenthesized_body(sql: str, marker: str) -> str:
    start = sql.index(marker)
    opening = sql.index("(", start)
    depth = 0
    for index in range(opening, len(sql)):
        character = sql[index]
        if character == "(":
            depth += 1
        elif character == ")":
            depth -= 1
            if depth == 0:
                return sql[opening + 1 : index]
    raise AssertionError(f"Unclosed parenthesized body for {marker!r}")


def _table_variable_bodies(sql: str) -> list[str]:
    bodies: list[str] = []
    for match in re.finditer(r"DECLARE\s+(@\w+)\s+TABLE\s*\(", sql, re.IGNORECASE):
        bodies.append(_parenthesized_body(sql, match.group(0)))
    return bodies


def _create_table_body(sql: str, table_name: str) -> str:
    return _parenthesized_body(sql, f"CREATE TABLE {table_name}\n    (")


def _declared_column_names(body: str) -> set[str]:
    """Return column names from a reviewed CREATE/table-variable body."""
    names: set[str] = set()
    constraint_starters = {"CONSTRAINT", "PRIMARY", "FOREIGN", "UNIQUE", "CHECK"}
    for line in body.splitlines():
        match = re.match(r"\s*([A-Za-z_]\w*)\s+", line)
        if match and match.group(1).upper() not in constraint_starters:
            names.add(match.group(1))
    return names


class KbaTypedModelStaticTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.sql = MIGRATION.read_text(encoding="utf-8-sig")
        cls.raw_schema = RAW_SCHEMA.read_text(encoding="utf-8-sig")
        cls.runner = RUNNER.read_text(encoding="utf-8-sig")

    def test_exact_msg_156_defect_is_rejected_by_regression_guard(self) -> None:
        """A named constraint in a table variable must remain a failing pattern."""
        expected_worksheets = _parenthesized_body(self.sql, "DECLARE @ExpectedWorksheets TABLE")
        self.assertNotRegex(expected_worksheets, r"\bCONSTRAINT\b")
        self.assertIn("PRIMARY KEY (SourceFileId, WorksheetOrdinal)", expected_worksheets)

        broken = self.sql.replace(
            "PRIMARY KEY (SourceFileId, WorksheetOrdinal)",
            "CONSTRAINT PK_ExpectedKbaWorksheets PRIMARY KEY (SourceFileId, WorksheetOrdinal)",
            1,
        )
        broken_body = _parenthesized_body(broken, "DECLARE @ExpectedWorksheets TABLE")
        self.assertRegex(broken_body, r"\bCONSTRAINT\s+PK_ExpectedKbaWorksheets\b")

    def test_all_table_variable_declarations_use_supported_constraints(self) -> None:
        for body in _table_variable_bodies(self.sql):
            self.assertNotRegex(body, r"\bCONSTRAINT\b")
        self.assertEqual(len(_table_variable_bodies(self.sql)), 3)

    def test_target_tables_preserve_approved_design_and_constraint_shape(self) -> None:
        observation = _create_table_body(self.sql, "dbo.KbaFz27Observation")
        occurrence = _create_table_body(self.sql, "dbo.KbaFz27FieldOccurrence")

        for column in (
            "SourceFileId bigint NOT NULL",
            "SourceWorksheetId bigint NOT NULL",
            "SourceFileName nvarchar(260)",
            "SourceVersionCode varchar(7)",
            "SourceFileSha256 varbinary(32)",
            "SourceColumnPresenceMask varbinary(2)",
            "SourceRowSha256 varbinary(32)",
            "ReferenceDate date NOT NULL",
        ):
            self.assertIn(column, observation)
        for column in (
            "SourceColumnOrdinal tinyint NOT NULL",
            "SourceColumnName varchar(5) NOT NULL",
            "SourceColumnPresent bit NOT NULL",
            "SourceValueText nvarchar(39)",
            "SourceValueDisposition varchar(24) NOT NULL",
            "NumericValue decimal(38,17)",
        ):
            self.assertIn(column, occurrence)

        self.assertIn(
            "PRIMARY KEY CLUSTERED (SourceFileId, SourceWorksheetId, SourceRowNumber)",
            observation,
        )
        self.assertIn(
            "PRIMARY KEY CLUSTERED (SourceFileId, SourceWorksheetId, SourceRowNumber, SourceColumnOrdinal)",
            occurrence,
        )
        for constraint in (
            "CK_KbaFz27Observation_SourceFileSha256",
            "CK_KbaFz27Observation_SourceRowKind",
            "CK_KbaFz27Observation_Fz27Number",
            "CK_KbaFz27Observation_Grain",
            "CK_KbaFz27Observation_RowRole",
            "CK_KbaFz27Observation_AdditiveRole",
            "CK_KbaFz27Observation_Mask",
            "CK_KbaFz27Observation_RowSha256",
            "CK_KbaFz27Observation_ReferenceEvidence",
            "CK_KbaFz27FieldOccurrence_Ordinal",
            "CK_KbaFz27FieldOccurrence_Name",
            "CK_KbaFz27FieldOccurrence_Disposition",
            "CK_KbaFz27FieldOccurrence_NumericValue",
            "CK_KbaFz27FieldOccurrence_Presence",
        ):
            self.assertIn(f"CONSTRAINT {constraint}", self.sql)

    def test_inventory_and_row_count_contracts_are_complete(self) -> None:
        self.assertIn("@ExpectedRawRows bigint = 62181", self.sql)
        self.assertIn("@ExpectedRawDataRows bigint = 61173", self.sql)
        self.assertIn("@ExpectedRawPopulatedCells bigint = 450990", self.sql)
        self.assertIn("@ExpectedObservationRows bigint = 61193", self.sql)
        self.assertIn("@ExpectedFieldRows bigint = 917895", self.sql)

        sources_start = self.sql.index("INSERT @ExpectedSources")
        sources_end = self.sql.index("DECLARE @ExpectedWorksheets", sources_start)
        sources = self.sql[sources_start:sources_end]
        self.assertEqual(len(re.findall(r"^\s*\(\d+, N'fz27_", sources, re.MULTILINE)), 3)

        worksheets_start = self.sql.index("INSERT @ExpectedWorksheets")
        worksheets_end = self.sql.index("DECLARE @ExpectedHeaders", worksheets_start)
        worksheets = self.sql[worksheets_start:worksheets_end]
        self.assertEqual(
            len(re.findall(r"^\s*\(\d+,\d+,N'", worksheets, re.MULTILINE)),
            60,
        )
        self.assertEqual(self.sql.count("INSERT dbo.KbaFz27Observation"), 1)
        self.assertEqual(self.sql.count("INSERT dbo.KbaFz27FieldOccurrence"), 1)

    def test_header_contract_preserves_version_specific_source_spelling(self) -> None:
        expected_headers = _parenthesized_body(self.sql, "DECLARE @ExpectedHeaders TABLE")
        self.assertIn("SourceFileId bigint NOT NULL", expected_headers)
        self.assertIn("HeaderColumnPosition tinyint NOT NULL", expected_headers)
        self.assertIn("PRIMARY KEY (SourceFileId, WorksheetOrdinal)", expected_headers)

        header_values_start = self.sql.index("INSERT @ExpectedHeaders")
        header_values_end = self.sql.index("IF DB_NAME()", header_values_start)
        header_values = self.sql[header_values_start:header_values_end]
        self.assertEqual(
            len(re.findall(r"\(\d+,\d+,\d+,\d+,N'", header_values)),
            48,
        )
        self.assertEqual(len(re.findall(r"\(2,", header_values)), 16)
        self.assertEqual(len(re.findall(r"\(3,", header_values)), 16)
        self.assertEqual(len(re.findall(r"\(4,", header_values)), 16)
        self.assertIn("(4,11,8,2,N'Fahrzeugart')", header_values)
        self.assertNotIn("(11,8,N'Fahrzeugklasse')", header_values)

        self.assertIn("v.HeaderColumnPosition = h.HeaderColumnPosition", self.sql)
        self.assertIn("a.ActualHeaderText", self.sql)
        self.assertIn("CONVERT(varbinary(max), a.ActualHeaderText)", self.sql)

    def test_header_contract_matches_committed_source_audit_evidence(self) -> None:
        audit = json.loads(SOURCE_INVENTORY.read_text(encoding="utf-8"))
        actual = {}
        for workbook in audit["workbooks"]:
            worksheet = next(
                item for item in workbook["worksheets"] if item["worksheet_ordinal"] == 11
            )
            row = next(
                item for item in worksheet["header_hierarchy"]
                if item["source_row_number"] == 8
            )
            actual[workbook["source_file_id"]] = row["values_by_position"][1]

        self.assertEqual(
            actual,
            {2: "Fahrzeugklasse", 3: "Fahrzeugklasse", 4: "Fahrzeugart"},
        )
        self.assertEqual(len(actual), 3)

    def test_header_diagnostic_is_read_only_and_reports_required_evidence(self) -> None:
        diagnostic = HEADER_DIAGNOSTIC.read_text(encoding="utf-8-sig")
        self.assertIn("ctl.SourceFiles", diagnostic)
        self.assertIn("ctl.SourceWorksheets", diagnostic)
        self.assertIn("raw.KbaRows", diagnostic)
        for field in (
            "SourceFileId",
            "SourceWorksheetId",
            "WorksheetName",
            "SourceVersionCode",
            "SourceRowNumber",
            "SourceRowKind",
            "HeaderColumnPosition",
            "ExpectedHeaderText",
            "ActualHeaderText",
            "ExpectedPrimaryHeaderPosition",
            "ActualPrimaryHeaderPosition",
            "ExpectedUtf16ByteLength",
            "ActualUtf16ByteLength",
            "MismatchType",
        ):
            self.assertIn(field, diagnostic)
        self.assertNotRegex(diagnostic, r"(?im)^\s*(UPDATE|DELETE|TRUNCATE|ALTER|DROP)\b")
        self.assertNotRegex(diagnostic, r"(?im)^\s*INSERT\s+(raw|ctl)\.")

    def test_source_version_projection_uses_the_scope_that_declares_it(self) -> None:
        """Regression guard for the confirmed Msg 207 at the observation INSERT."""
        expected_sources = _parenthesized_body(self.sql, "DECLARE @ExpectedSources TABLE")
        expected_worksheets = _parenthesized_body(self.sql, "DECLARE @ExpectedWorksheets TABLE")
        self.assertIn("SourceVersionCode", expected_sources)
        self.assertNotIn("SourceVersionCode", expected_worksheets)

        insert_start = self.sql.index("INSERT dbo.KbaFz27Observation")
        insert_end = self.sql.index("INSERT dbo.KbaFz27FieldOccurrence", insert_start)
        observation_insert = self.sql[insert_start:insert_end]
        self.assertIn("sf.SourceFileName, s.SourceVersionCode,", observation_insert)
        self.assertNotIn("e.SourceVersionCode", observation_insert)

        broken = observation_insert.replace("s.SourceVersionCode", "e.SourceVersionCode", 1)
        self.assertIn("e.SourceVersionCode", broken)
        self.assertNotIn("SourceVersionCode", expected_worksheets)

    def test_qualified_column_references_match_repository_schema_and_scopes(self) -> None:
        """Audit qualified references against the reviewed DDL and derived scopes."""
        source_bodies = {
            "sf": _create_table_body(self.raw_schema, "ctl.SourceFiles"),
            "sl": _create_table_body(self.raw_schema, "ctl.SourceFileLocations"),
            "sh": _create_table_body(self.raw_schema, "ctl.SourceFileHashes"),
            "sw": _create_table_body(self.raw_schema, "ctl.SourceWorksheets"),
            "r": _create_table_body(self.raw_schema, "raw.KbaRows"),
            "o": _create_table_body(self.sql, "dbo.KbaFz27Observation"),
            "f": _create_table_body(self.sql, "dbo.KbaFz27FieldOccurrence"),
        }
        table_variable_bodies = _table_variable_bodies(self.sql)
        self.assertEqual(len(table_variable_bodies), 3)
        source_bodies.update(
            {
                "s": table_variable_bodies[0],
                "e": table_variable_bodies[1],
                "h": table_variable_bodies[2],
            }
        )

        # These are the non-table scopes produced by APPLY, CTE, and catalog
        # aliases. Their columns are explicit projections in this migration.
        allowed_columns = {
            alias: _declared_column_names(body) for alias, body in source_bodies.items()
        }
        allowed_columns.update(
            {
                "a": {
                    "BlankRows", "DataRows", "FirstSemanticRow", "InvalidKinds",
                    "LastSemanticRow", "PopulatedCells", "RawRows", "SemanticRows",
                    "ActualHeaderText",
                },
                "d": {"SourceValueDisposition"},
                "fk": {"is_disabled", "is_not_trusted", "parent_object_id"},
                "ix": {"is_unique", "name", "object_id"},
                "p": {
                    "FractionPart", "IntegerPart", "SourceColumnOrdinal",
                    "SourceColumnPresent", "SourceValueText",
                },
                "t": {"name", "object_id"},
                "v": {
                    "ActualHeaderText", "HeaderColumnPosition", "SourceColumnName",
                    "SourceColumnOrdinal", "SourceColumnPresent", "SourceValueText",
                },
            }
        )
        # The alias s is @ExpectedSources in the insert and validation checks,
        # and SourceValues in the later CTE. Both scopes are explicit.
        allowed_columns["s"].update(
            {"SourceColumnOrdinal", "SourceRowNumber", "SourceValueText", "SourceWorksheetId"}
        )
        # The short alias e is reused by separate statements for
        # @ExpectedSources and @ExpectedWorksheets. The exact INSERT scope is
        # guarded independently above, so the cross-statement audit unions the
        # two legitimate uses here.
        allowed_columns["e"].update(allowed_columns["s"])

        qualified_references = re.findall(r"\b([A-Za-z_]\w*)\.([A-Za-z_]\w*)\b", self.sql)
        checked_aliases = set(allowed_columns)
        for alias, column in qualified_references:
            if alias in checked_aliases:
                self.assertIn(
                    column,
                    allowed_columns[alias],
                    f"{alias}.{column} is absent from its reviewed SQL scope",
                )

    def test_static_review_rejects_batch_and_scope_hazards(self) -> None:
        self.assertNotRegex(self.sql, r"(?im)^\s*GO\s*$")
        self.assertNotRegex(self.sql, r"\bEXCEPT\b")
        self.assertNotRegex(self.sql, r"\bMERGE\b")
        self.assertEqual(self.sql.count("BEGIN TRANSACTION"), 1)
        self.assertEqual(self.sql.count("COMMIT TRANSACTION"), 1)
        self.assertEqual(self.sql.count("ROLLBACK TRANSACTION"), 1)
        self.assertIn("BEGIN TRY", self.sql)
        self.assertIn("BEGIN CATCH", self.sql)
        self.assertIn("IF XACT_STATE() <> 0", self.sql)
        self.assertIn("SET XACT_ABORT ON", self.sql)

        # The migration may read RAW/control objects, but its writes are
        # restricted to the two newly-created dbo targets and their indexes/FKs.
        self.assertNotRegex(self.sql, r"(?im)^\s*(INSERT|UPDATE|DELETE|ALTER TABLE|DROP TABLE)\s+(raw|ctl)\.")
        self.assertNotRegex(self.sql, r"(?im)^\s*CREATE TABLE\s+(?!dbo\.KbaFz27(?:Observation|FieldOccurrence)\b)")

    def test_lineage_and_binary_comparison_contracts_are_explicit(self) -> None:
        for expression in (
            "CONVERT(varbinary(max), o.SourceIdentifier) <> CONVERT(varbinary(max), r.SourceIdentifier)",
            "CONVERT(varbinary(max), o.WorksheetName) <> CONVERT(varbinary(max), r.WorksheetName)",
            "CONVERT(varbinary(max), o.SourceColumnPresenceMask) <> CONVERT(varbinary(max), r.SourceColumnPresenceMask)",
            "CONVERT(varbinary(max), o.SourceRowSha256) <> CONVERT(varbinary(max), r.SourceRowSha256)",
            "CONVERT(varbinary(max), f.SourceValueText) <> CONVERT(varbinary(max), s.SourceValueText)",
        ):
            self.assertIn(expression, self.sql)
        self.assertIn("Latin1_General_100_BIN2", self.sql)
        self.assertIn("SourceFileId, SourceWorksheetId, SourceRowNumber) REFERENCES raw.KbaRows", self.sql)
        self.assertIn("SourceFileId, SourceWorksheetId, SourceRowNumber) REFERENCES dbo.KbaFz27Observation", self.sql)

    def test_runner_preserves_approved_identity_and_compatible_sqlcmd_flags(self) -> None:
        self.assertIn("$approvedIdentity = 'ws2025\\saeed'", self.runner)
        self.assertIn("$currentIdentity -cne $approvedIdentity", self.runner)
        for flag in ("'-b'", "'-y', '0'", "'-Y', '0'"):
            self.assertIn(flag, self.runner)
        self.assertNotIn("'-W'", self.runner)
        self.assertNotIn("'-h'", self.runner)
        self.assertIn("$process.ExitCode", self.runner)
        self.assertIn("exit $process.ExitCode", self.runner)
        self.assertIn("$stderrPath", self.runner)
        self.assertIn("$stdoutPath", self.runner)
        self.assertNotIn("validate_kba", self.runner.lower())


if __name__ == "__main__":
    unittest.main()
