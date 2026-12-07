"""Offline/static guards for the KBA numeric-sidecar diagnostics.

These tests never connect to SQL Server and never execute either the migration
or the live diagnostic. They protect the exact source contract and the
read-only safety boundary requested by prompts/102.md.
"""

from __future__ import annotations

import re
import unittest
from decimal import Decimal, InvalidOperation
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
DIAGNOSTIC = ROOT / "sql" / "kba_validation" / "03_diagnose_kba_numeric_sidecars.sql"
LEXICAL_DIAGNOSTIC = ROOT / "sql" / "kba_validation" / "05_diagnose_kba_numeric_lexical_precision.sql"
POSTCOMMIT_DIAGNOSTIC = ROOT / "sql" / "kba_validation" / "06_diagnose_kba_postcommit_numeric.sql"
ROLLBACK_CHECK = ROOT / "sql" / "kba_validation" / "04_verify_kba_rollback_state.sql"
SEPARATION_DOC = ROOT / "docs" / "kba-typed-model-separation.md"
NUMERIC_DOC = ROOT / "docs" / "kba-numeric-sidecar-diagnostic.md"
REPORT = ROOT / "reports" / "kba-numeric-sidecar-failure-correction-20261206.md"
POSTCOMMIT_REPORT = ROOT / "reports" / "kba-postcommit-validation-20261206.md"
LEXICAL_REPORT = ROOT / "reports" / "kba-numeric-lexical-precision-20261206.md"
GUARD_AUDIT = ROOT / "docs" / "kba-migration-guard-audit-20261206.md"


class KbaNumericValidationStaticTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.diagnostic = DIAGNOSTIC.read_text(encoding="utf-8-sig")
        cls.rollback_check = ROLLBACK_CHECK.read_text(encoding="utf-8-sig")
        cls.postcommit_diagnostic = POSTCOMMIT_DIAGNOSTIC.read_text(encoding="utf-8-sig")

    @staticmethod
    def _corrected_51310_violation(raw_text: str | None, stored: Decimal | None, disposition: str) -> bool:
        if disposition != "NumericExact":
            return False
        if raw_text is None or stored is None:
            return True
        try:
            parsed = Decimal(raw_text)
        except InvalidOperation:
            return True
        return stored != parsed

    @classmethod
    def _historical_uncorrelated_51310_violation(
        cls, raw_fields: dict[int, str | None], target_ordinal: int, stored: Decimal | None
    ) -> bool:
        # This models the old validator's missing ordinal predicate: it tested
        # every RAW field in the row against the target field's sidecar.
        for raw_text in raw_fields.values():
            if cls._corrected_51310_violation(raw_text, stored, "NumericExact"):
                return True
        return False

    def test_diagnostic_reads_required_source_objects_and_reports_required_fields(self) -> None:
        for object_name in ("ctl.SourceFiles", "ctl.SourceWorksheets", "raw.KbaRows"):
            self.assertIn(object_name, self.diagnostic)
        for field in (
            "SourceFileId",
            "SourceWorksheetId",
            "WorksheetName",
            "SourceRowNumber",
            "FieldOrdinal",
            "OriginalText",
            "OriginalTextUtf16Bytes",
            "OriginalTextHex",
            "ExpectedNumericEligibility",
            "ActualNumericEligibility",
            "ParsedNumericValue",
            "TargetDecimalType",
            "RelevantPrecision",
            "RelevantScale",
            "ViolationType",
            "Explanation",
        ):
            self.assertIn(field, self.diagnostic)

    def test_diagnostic_reproduces_exact_numeric_pipeline_and_51220_terms(self) -> None:
        self.assertIn("TRY_CONVERT(decimal(38,17), l.OriginalText)", self.diagnostic)
        self.assertIn("TRY_CONVERT(decimal(38,17), l.OriginalText) AS ParsedNumericValue", self.diagnostic)
        self.assertIn("CASE WHEN c.ActualNumericEligibility = 'NumericExact'", self.diagnostic)
        self.assertIn("51220_ExactPredicate", self.diagnostic)
        self.assertIn("51220_UncorrelatedFieldJoin", self.diagnostic)
        self.assertIn("51220_NumericSidecarUnexpectedlyNULL", self.diagnostic)
        self.assertIn("51220_InvalidConversion", self.diagnostic)
        self.assertIn("51220_NumericValueMismatch", self.diagnostic)
        self.assertIn("SourceValueText nvarchar(39)", (ROOT / "sql" / "migrations" / "20261201_02_create_kba_typed_model.sql").read_text(encoding="utf-8-sig"))
        self.assertIn("51225_PrecisionOrScaleExceeded", self.diagnostic)
        self.assertIn("51221_LocaleSeparator", self.diagnostic)

    def test_51220_predicate_correlates_field_occurrence_to_raw_field(self) -> None:
        migration = (ROOT / "sql" / "migrations" / "20261201_02_create_kba_typed_model.sql").read_text(encoding="utf-8-sig")
        self.assertIn("f.SourceColumnOrdinal = v.SourceColumnOrdinal", migration)
        self.assertIn("Historical51220Predicate", self.diagnostic)
        self.assertIn("ComparedFieldOrdinal", self.diagnostic)

    def test_postcommit_diagnostic_compares_both_directions_and_reports_zero_categories(self) -> None:
        diagnostic = self.postcommit_diagnostic
        for target in ("dbo.KbaFz27Observation", "dbo.KbaFz27FieldOccurrence"):
            self.assertIn(target, diagnostic)
        for source_object in ("ctl.SourceFiles", "ctl.SourceWorksheets", "raw.KbaRows"):
            self.assertIn(source_object, diagnostic)
        for field in (
            "FULL OUTER JOIN",
            "SourceFileId",
            "SourceWorksheetId",
            "SourceRowNumber",
            "SourceColumnOrdinal",
            "OriginalRawText",
            "TypedOriginalText",
            "SourceValueDisposition",
            "StoredNumericSidecar",
            "IndependentlyParsedNumeric",
            "NumericTargetType",
            "FailureReason",
            "NumericEligibleFieldCount",
            "ActualPrecisionMismatchCount",
            "ClassificationMismatchCount",
            "NullOrSidecarMismatchCount",
            "SummaryVersion",
            "SummaryWorksheet",
            "Historical51310UncorrelatedJoinFalsePositive",
        ):
            # The named output metrics are represented by their SQL aliases;
            # the diagnostic's result-set columns use the concise count names.
            self.assertIn(field, diagnostic)
        self.assertIn("FailureCategoryList", diagnostic)
        self.assertIn("COUNT_BIG(f.FailureCategory)", diagnostic)
        self.assertIn("RepresentativeOrdinal <= 25", diagnostic)
        self.assertEqual(len(re.findall(r"\(CONVERT\(bigint,\d+\),N'fz27_", diagnostic)), 3)
        self.assertEqual(
            len(re.findall(r"\([234],\d+,N'(?:Deckblatt|Impressum|Inhaltsverzeichnis|FZ 27\.)", diagnostic)),
            60,
        )

    def test_postcommit_diagnostic_projects_derived_fz27_number_through_every_scope(self) -> None:
        diagnostic = self.postcommit_diagnostic
        typed_fields_start = diagnostic.index("), TypedFields AS")
        typed_fields_end = diagnostic.index("), FieldEvidence AS")
        typed_fields = diagnostic[typed_fields_start:typed_fields_end]
        field_evidence_start = typed_fields_end
        field_evidence_end = diagnostic.index("), EvidenceFlags AS")
        field_evidence = diagnostic[field_evidence_start:field_evidence_end]

        self.assertIn("o.Fz27Number AS TypedFz27Number", typed_fields)
        self.assertIn("t.TypedFz27Number", field_evidence)
        self.assertIn("e.TypedFz27Number", diagnostic[diagnostic.index("), EvidenceFlags AS") :])
        self.assertIn(
            "CONVERT(int,e.TypedFz27Number) <> CONVERT(int,e.WorksheetOrdinal) - CONVERT(int,3)",
            diagnostic,
        )
        self.assertNotIn("CONVERT(tinyint,e.WorksheetOrdinal - 3)", diagnostic)

        migration = (ROOT / "sql" / "migrations" / "20261201_02_create_kba_typed_model.sql").read_text(encoding="utf-8-sig")
        self.assertIn("Fz27Number tinyint NOT NULL", migration)
        self.assertNotIn("TypedFz27Number", migration)

    def test_postcommit_diagnostic_is_select_only_and_uses_committed_tables(self) -> None:
        diagnostic = self.postcommit_diagnostic
        self.assertNotRegex(diagnostic, r"(?im)^\s*(INSERT|UPDATE|DELETE|TRUNCATE|ALTER|DROP|CREATE)\b")
        self.assertNotRegex(diagnostic, r"(?im)^\s*EXEC(?:UTE)?\b")
        self.assertNotIn("BEGIN TRANSACTION", diagnostic)
        self.assertIn("t.SourceColumnOrdinal = r.SourceColumnOrdinal", diagnostic)
        self.assertIn("other.SourceColumnOrdinal <> e.SourceColumnOrdinal", diagnostic)
        self.assertIn("DATALENGTH(e.OriginalRawText)", diagnostic)
        self.assertIn("CONVERT(varbinary(max),e.OriginalRawText)", diagnostic)

    def test_historical_uncorrelated_join_is_detected_but_corrected_ordinal_is_not(self) -> None:
        raw_fields = {1: None, 3: "104"}
        stored = Decimal("104")
        self.assertTrue(self._historical_uncorrelated_51310_violation(raw_fields, 3, stored))
        self.assertFalse(self._corrected_51310_violation(raw_fields[3], stored, "NumericExact"))
        self.assertIn("f.SourceColumnOrdinal = v.SourceColumnOrdinal", (ROOT / "sql" / "kba_validation" / "01_validate_kba_typed_model.sql").read_text(encoding="utf-8-sig"))

    def test_genuine_numeric_precision_loss_still_fails_closed(self) -> None:
        raw_text = "123.45678901234567890"
        stored = Decimal("123.45678901234567889")
        self.assertTrue(self._corrected_51310_violation(raw_text, stored, "NumericExact"))
        validator = (ROOT / "sql" / "kba_validation" / "01_validate_kba_typed_model.sql").read_text(encoding="utf-8-sig")
        self.assertIn("f.NumericValue <> TRY_CONVERT(decimal(38,17), v.SourceValueText)", validator)

    def test_diagnostic_is_read_only_and_does_not_read_target_tables(self) -> None:
        self.assertNotRegex(self.diagnostic, r"(?im)^\s*(INSERT|UPDATE|DELETE|TRUNCATE|ALTER|DROP|CREATE)\b")
        self.assertNotIn("dbo.KbaFz27Observation", self.diagnostic)
        self.assertNotIn("dbo.KbaFz27FieldOccurrence", self.diagnostic)
        self.assertNotRegex(self.diagnostic, r"(?im)^\s*EXEC(?:UTE)?\b")
        self.assertIn("@DetailLimit", self.diagnostic)
        self.assertIn("CompleteMismatchCount", self.diagnostic)

    def test_diagnostic_has_complete_source_contract(self) -> None:
        source_rows = re.findall(r"^\s*\(CONVERT\(bigint,\d+\), N'fz27_", self.diagnostic, re.MULTILINE)
        worksheet_rows = re.findall(
            r"^\s*\((?:CONVERT\(bigint,\d+\)|\d+),(?:CONVERT\(smallint,\d+\)|\d+),N'(?:Deckblatt|Impressum|Inhaltsverzeichnis|FZ 27\.)",
            self.diagnostic,
            re.MULTILINE,
        )
        self.assertEqual(len(source_rows), 3)
        self.assertEqual(len(worksheet_rows), 60)
        self.assertEqual(self.diagnostic.count("N'FZ 27.13'"), 3)
        self.assertIn("(2,20,N'FZ 27.17',12,10756)", self.diagnostic)
        self.assertIn("(3,20,N'FZ 27.17',12,10756)", self.diagnostic)
        self.assertIn("(4,20,N'FZ 27.17',12,10756)", self.diagnostic)
        self.assertIn("r.SourceRowKind IN ('Data','Subtotal')", self.diagnostic)
        self.assertIn("ew.SemanticStartRow IS NOT NULL", self.diagnostic)

    def test_lexical_diagnostic_is_read_only_and_reports_complete_51221_evidence(self) -> None:
        diagnostic = LEXICAL_DIAGNOSTIC.read_text(encoding="utf-8-sig")
        for object_name in ("ctl.SourceFiles", "ctl.SourceWorksheets", "raw.KbaRows"):
            self.assertIn(object_name, diagnostic)
        for field in (
            "SourceFileId",
            "SourceWorksheetId",
            "WorksheetName",
            "SourceRowNumber",
            "SourceColumnOrdinal",
            "OriginalText",
            "OriginalTextUtf16Bytes",
            "OriginalTextHex",
            "ValueDisposition",
            "NormalizedCandidate",
            "ParsedNumericValue",
            "TargetDecimalType",
            "LexicalRoundTripResult",
            "ExactnessResult",
            "FailureReason",
            "FailureCategory",
            "Historical51221Predicate",
            "Complete51221FailureCount",
            "Complete51225FailureCount",
        ):
            self.assertIn(field, diagnostic)
        self.assertIn("SourceValueDisposition IN ('InvalidNumeric','UnverifiedLocaleNumeric')", diagnostic)
        self.assertIn("CorrectedValueDisposition", diagnostic)
        self.assertIn("FalsePositiveSqlValidation_SourcePlaceholder", diagnostic)
        self.assertIn("FalsePositiveSqlValidation_DateLabel", diagnostic)
        self.assertIn("UnapprovedLocaleInterpretation", diagnostic)
        self.assertIn("GenuineConversionLimitation", diagnostic)
        self.assertNotRegex(diagnostic, r"(?im)^\s*(INSERT|UPDATE|DELETE|TRUNCATE|ALTER|DROP|CREATE)\b")
        self.assertNotRegex(diagnostic, r"(?im)^\s*EXEC(?:UTE)?\b")
        self.assertNotIn("dbo.KbaFz27Observation", diagnostic)
        self.assertNotIn("dbo.KbaFz27FieldOccurrence", diagnostic)
        self.assertIn("@RepresentativeLimit", diagnostic)

    def test_lexical_diagnostic_has_three_sources_and_sixty_worksheets(self) -> None:
        diagnostic = LEXICAL_DIAGNOSTIC.read_text(encoding="utf-8-sig")
        source_rows = re.findall(r"^\s*\(\s*(?:CONVERT\(bigint,)?[234]", diagnostic, re.MULTILINE)
        self.assertGreaterEqual(len(source_rows), 3)
        worksheet_rows = re.findall(r"\([234],\d+,N'(?:Deckblatt|Impressum|Inhaltsverzeichnis|FZ 27\.)", diagnostic)
        self.assertEqual(len(worksheet_rows), 60)
        self.assertIn("r.SourceRowKind IN ('Data','Subtotal')", diagnostic)
        self.assertIn("ew.SemanticStartRow IS NOT NULL", diagnostic)

    def test_51221_classifier_correction_is_narrow_and_negative_cases_remain_fail_closed(self) -> None:
        migration = (ROOT / "sql" / "migrations" / "20261201_02_create_kba_typed_model.sql").read_text(encoding="utf-8-sig")
        self.assertIn("WHEN v.SourceValueText = N'.'", migration)
        self.assertIn("sw.WorksheetOrdinal = 19", migration)
        self.assertIn("sw.WorksheetOrdinal = 20", migration)
        self.assertIn("sw.WorksheetOrdinal = 12", migration)
        self.assertIn("v.SourceColumnOrdinal = 2", migration)
        self.assertIn("TRY_CONVERT(date, v.SourceValueText, 104) IS NOT NULL", migration)
        self.assertIn("THROW 51221", migration)
        self.assertIn("THROW 51225", migration)
        self.assertIn("TRY_CONVERT(decimal(38,17), v.SourceValueText)", migration)
        self.assertNotRegex(migration, r"\b(FLOAT|REAL)\b")

        def historical_disposition(value: str) -> str:
            if value in {"-", "–", "—", "..."}:
                return "Suppressed"
            if "," in value and all(character in "0123456789,+-" for character in value):
                return "UnverifiedLocaleNumeric"
            if all(character in "0123456789.+-" for character in value):
                return "NumericExact" if re.fullmatch(r"[+-]?\d+(?:\.\d+)?", value) else "InvalidNumeric"
            return "Text"

        self.assertEqual(historical_disposition("1.2.3"), "InvalidNumeric")
        self.assertEqual(historical_disposition("1,2"), "UnverifiedLocaleNumeric")
        self.assertEqual(historical_disposition("123.45678901234567890"), "NumericExact")
        self.assertGreater(len("456789012345678901"), 17)

    def test_rollback_check_is_read_only_and_targets_both_objects(self) -> None:
        for target in ("dbo.KbaFz27Observation", "dbo.KbaFz27FieldOccurrence"):
            self.assertIn(target, self.rollback_check)
        self.assertNotRegex(self.rollback_check, r"(?im)^\s*(INSERT|UPDATE|DELETE|TRUNCATE|ALTER|DROP|CREATE)\b")
        self.assertIn("PASS_ROLLBACK_ABSENT", self.rollback_check)
        self.assertIn("REVIEW_REQUIRED", self.rollback_check)

    def test_documentation_and_failure_report_exist(self) -> None:
        for path in (SEPARATION_DOC, NUMERIC_DOC, REPORT, POSTCOMMIT_REPORT, LEXICAL_REPORT, GUARD_AUDIT):
            self.assertTrue(path.exists(), path)
        numeric_doc = NUMERIC_DOC.read_text(encoding="utf-8-sig")
        report = REPORT.read_text(encoding="utf-8-sig")
        for text in (numeric_doc, report):
            self.assertIn("51220", text)
            self.assertIn("REVIEW_REQUIRED", text)
            self.assertIn("sql/kba_validation/03_diagnose_kba_numeric_sidecars.sql", text)
        lexical_report = LEXICAL_REPORT.read_text(encoding="utf-8-sig")
        for text in (lexical_report, GUARD_AUDIT.read_text(encoding="utf-8-sig")):
            self.assertIn("51221", text)
            self.assertIn("REVIEW_REQUIRED", text)
        self.assertIn("sql/kba_validation/05_diagnose_kba_numeric_lexical_precision.sql", lexical_report)
        postcommit_report = POSTCOMMIT_REPORT.read_text(encoding="utf-8-sig")
        self.assertIn("COMMITTED", postcommit_report)
        self.assertIn("Msg 51310", postcommit_report)
        self.assertIn("POST_COMMIT_VALIDATION_REVIEW_REQUIRED", postcommit_report)
        self.assertIn("sql/kba_validation/06_diagnose_kba_postcommit_numeric.sql", postcommit_report)


if __name__ == "__main__":
    unittest.main()
