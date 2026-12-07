"""Offline regression tests for the Stage 10 PowerShell runner helpers."""

from __future__ import annotations

import json
import os
import subprocess
import unittest
from pathlib import Path
from tempfile import TemporaryDirectory


PROJECT_ROOT = Path(__file__).parents[1]
POWERSHELL = Path(os.environ.get("WINDIR", r"C:\Windows")) / "System32" / "WindowsPowerShell" / "v1.0" / "powershell.exe"
SUPPORT = PROJECT_ROOT / "tools" / "bbsr_stage10_runner_support.ps1"
VERIFICATION = PROJECT_ROOT / "sql" / "bbsr_validation" / "07_verify_bbsr_canonical_raw_fks.sql"
MIGRATION_RUNNER = PROJECT_ROOT / "tools" / "run_bbsr_stage10_migration.ps1"
VERIFICATION_RUNNER = PROJECT_ROOT / "tools" / "run_bbsr_stage10_verification.ps1"


def run_powershell(command: str) -> subprocess.CompletedProcess[str]:
    if not POWERSHELL.is_file():
        raise unittest.SkipTest(f"Windows PowerShell 5.1 is not available: {POWERSHELL}")
    return subprocess.run(
        [str(POWERSHELL), "-NoProfile", "-NonInteractive", "-ExecutionPolicy", "Bypass", "-Command", command],
        cwd=PROJECT_ROOT,
        check=False,
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
    )


class Stage10RunnerRegressionTests(unittest.TestCase):
    def test_verifier_expected_worksheet_projection_uses_expected_rows(self) -> None:
        sql = VERIFICATION.read_text(encoding="utf-8-sig")
        self.assertIn(
            "SELECT SourceWorksheetId,\n"
            "           WorksheetName COLLATE Latin1_General_100_BIN2,\n"
            "           WorksheetOrdinal,\n"
            "           WorksheetKind COLLATE Latin1_General_100_BIN2,\n"
            "           ExpectedRows\n"
            "    FROM @ExpectedWorksheets",
            sql,
        )
        self.assertNotIn(
            "SELECT SourceWorksheetId,\n"
            "           WorksheetName COLLATE Latin1_General_100_BIN2,\n"
            "           WorksheetOrdinal,\n"
            "           WorksheetKind COLLATE Latin1_General_100_BIN2,\n"
            "           ReportedRowCount\n"
            "    FROM @ExpectedWorksheets",
            sql,
        )

    def test_verifier_uses_explicit_bin2_for_textual_set_comparisons(self) -> None:
        sql = VERIFICATION.read_text(encoding="utf-8-sig")
        bin2 = "COLLATE Latin1_General_100_BIN2"

        # Every textual expression projected into the worksheet EXCEPT pair
        # must have the same explicit collation on both sides. This protects
        # the verifier from the catalog/default-collation mismatch that caused
        # SQL Server Msg 468.
        worksheet_catalog = sql[sql.index("IF EXISTS\n(\n    SELECT SourceWorksheetId") : sql.index("DECLARE @RawRows")]
        self.assertGreaterEqual(worksheet_catalog.count(f"WorksheetName {bin2}"), 4)
        self.assertGreaterEqual(worksheet_catalog.count(f"WorksheetKind {bin2}"), 4)

        # The remaining textual EXCEPT/JOIN checks use the same binary,
        # case-sensitive semantics and do not rely on implicit collation.
        for expression in ("TableName", "ConstraintName", "ParentColumnName", "ReferencedColumnName"):
            self.assertIn(f"{expression} {bin2}", sql)
        self.assertIn("@ActualSourceSha256 <> @ExpectedSha256", sql)
        self.assertNotIn("@ActualSourceSha256Hex COLLATE Latin1_General_100_BIN2", sql)
        self.assertNotIn("UPPER(", sql)
        self.assertNotIn("LOWER(", sql)
        self.assertNotIn("TRIM(", sql)

    def test_verification_sqlcmd_output_flags_are_compatible(self) -> None:
        runner = VERIFICATION_RUNNER.read_text(encoding="utf-8-sig")
        args_start = runner.index("$verificationArgs = @(")
        args_end = runner.index(")", args_start)
        args = runner[args_start:args_end]
        self.assertNotIn("'-W'", args)
        self.assertNotIn("'-h'", args)
        self.assertIn("'-y', '0'", args)
        self.assertIn("'-Y', '0'", args)
        self.assertIn("IndexOf('{')", runner)
        self.assertIn("if ($verification.exit_code -ne 0)", runner)

    def test_empty_script_root_uses_invocation_path_for_report_default(self) -> None:
        command = (
            f". '{SUPPORT}'; "
            "$actual = Resolve-BbsrStage10ScriptRoot -ScriptRoot '' "
            f"-InvocationPath '{SUPPORT}'; "
            "$report = Resolve-BbsrStage10ReportDirectory -ReportDirectory '' -ScriptRoot $actual; "
            "Write-Output $report"
        )
        result = run_powershell(command)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(Path(result.stdout.strip()).resolve(), (PROJECT_ROOT / "reports").resolve())

    def test_native_capture_separates_informational_stderr_and_preserves_exit_code(self) -> None:
        command = (
            f". '{SUPPORT}'; "
            "$ok = Invoke-NativeCapture -Name 'informational' -FilePath "
            f"'{POWERSHELL}' -Arguments @('-NoProfile','-NonInteractive','-Command',\"[Console]::WriteLine('out'); [Console]::Error.WriteLine('info'); exit 0\"); "
            "$bad = Invoke-NativeCapture -Name 'failure' -FilePath "
            f"'{POWERSHELL}' -Arguments @('-NoProfile','-NonInteractive','-Command',\"[Console]::WriteLine('bad-out'); [Console]::Error.WriteLine('real-error'); exit 7\"); "
            "[pscustomobject]@{ok_exit=$ok.exit_code; ok_stdout=$ok.stdout; ok_stderr=$ok.stderr; "
            "bad_exit=$bad.exit_code; bad_stdout=$bad.stdout; bad_stderr=$bad.stderr} | ConvertTo-Json -Compress"
        )
        result = run_powershell(command)
        self.assertEqual(result.returncode, 0, result.stderr)
        payload = json.loads(result.stdout.strip())
        self.assertEqual(payload["ok_exit"], 0)
        self.assertEqual(payload["ok_stdout"].strip(), "out")
        self.assertEqual(payload["ok_stderr"].strip(), "info")
        self.assertEqual(payload["bad_exit"], 7)
        self.assertEqual(payload["bad_stdout"].strip(), "bad-out")
        self.assertEqual(payload["bad_stderr"].strip(), "real-error")

    def test_migration_runner_identity_gate_blocks_before_any_sql_step(self) -> None:
        current_identity = subprocess.run(
            ["whoami"],
            check=False,
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
        ).stdout.strip()
        if current_identity.casefold() == "ws2025\\saeed":
            self.skipTest("Do not invoke the migration runner under its approved execution identity.")

        with TemporaryDirectory() as report_directory:
            result = subprocess.run(
                [
                    str(POWERSHELL),
                    "-NoProfile",
                    "-NonInteractive",
                    "-ExecutionPolicy",
                    "Bypass",
                    "-File",
                    str(MIGRATION_RUNNER),
                    "-ReportDirectory",
                    report_directory,
                ],
                cwd=PROJECT_ROOT,
                check=False,
                capture_output=True,
                text=True,
                encoding="utf-8",
                errors="replace",
            )
            self.assertEqual(result.returncode, 12, result.stderr)
            evidence_files = list(Path(report_directory).glob("*.json"))
            self.assertEqual(len(evidence_files), 1)
            evidence = json.loads(evidence_files[0].read_text(encoding="utf-8-sig"))
            self.assertEqual(evidence["status"], "BLOCKED")
            self.assertEqual(evidence["steps"], [])


if __name__ == "__main__":
    unittest.main()
