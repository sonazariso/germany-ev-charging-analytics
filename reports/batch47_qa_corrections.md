# Batch 47 — QA corrections

Date: 2026-11-09

Project: `/Users/admin/dev/germany-ev-charging-analytics`

Sanitized release candidate: `/Users/admin/dev/germany-ev-charging-analytics-release-candidate-20261105`

## Scope and result

Batch 47 applies the owner-confirmed QA corrections to Report 05, Report 07,
and the Data Quality & Methodology section. The result is
`LOCAL_QA_CORRECTIONS_VALIDATED; CANDIDATE_SYNC_VALIDATED`.

No source workbook, DuckDB object, dependency, KPI aggregation rule, public
privacy field, remote, push, deployment, or original Git history was changed.
Reports 06 and 08 remain out of scope.

## Root causes and exact fixes

### Report 05 — Regional EV Adoption Dynamics

1. The KPI-card supplementary labels and selected-state detail used hard-coded
   January–July text even when the comparison-window selector was set to
   April–July. The selected `PeriodDefinition` is now the single presentation
   source for those labels and their corresponding values. The comparison chart
   still displays the three validated windows: January–April, April–July, and
   January–July.
2. The growth-ranking x-axis used `min = -8% of the maximum absolute value`
   for every metric. That forced a negative lower bound for positive-only
   rankings. A finite-value bounds helper now uses `min = 0` when all values are
   nonnegative. When a valid negative value exists, the lower bound is padded
   below the actual minimum so the negative bar remains visible. Empty or
   all-zero inputs retain a safe finite fallback.

The prepared Report 05 values and all denominators remain unchanged.

### Report 07 — Charging Operator Landscape

The chart was empty when the globally available operator selector was combined
with a state in which that operator had no row. This was a filter-intersection
issue, not rendering, axis scaling, or aggregation. The current validated
export contains exactly one row for `2wcom Systems GmbH`: one equipment record
and one charging point in Schleswig-Holstein. There is no Bayern row for that
operator.

The operator selector now scopes its options to the selected state. If a
currently selected operator is not present in a newly selected state, the
selection is cleared before the state chart renders. The state chart therefore
cannot appear empty solely because of an incompatible state/operator pair. The
operator values, national/state totals, top-ten ranking, denominators, and
`Withheld individual operators` privacy bucket are unchanged.

### Data Quality & Methodology

- Replaced misleading `Reports 01–07` wording with `Reports 01–05 and 07`.
- Added definitions for Report 07 equipment share, charging-point share,
  top-ten register concentration, and the privacy-suppressed operator bucket.

## Validation results

Development repository, from `web/`:

- `npm run check` — PASS.
  - Report 04 contract — PASS.
  - Report 05 contract — PASS: 16 states, three dates, 48 state/date rows,
    chronological and duplicate-key checks, formulas, contributions, and
    Germany/16-state reconciliation.
  - Report 07 contract — PASS: 7,139 rows, 5,756 buckets, 117,662 equipment
    records, 211,253 point slots, 156,155 normal points, 55,098 fast points,
    16-state reconciliation, privacy fields, and register-only concentration.
  - TypeScript validation — PASS.
- `npm run build` — PASS with Vite `7.3.7`; the existing large JavaScript
  chunk warning remains non-blocking.

Sanitized release candidate:

- `npm run check` — PASS.
- `VITE_BASE_PATH=/germany-ev-charging-dashboard/ npm run build` — PASS.
- Production artifact allow-list — PASS: one JS bundle, one CSS bundle, the
  allowed HTML/data/map/branding files, and no unused icon sizes.
- Static privacy scan — PASS: no private paths, raw DuckDB/workbook markers,
  operator identifiers, or identifying operator fields in the generated JSON
  or HTML.
- Local HTTP smoke — PASS for index, dashboard JSON, GeoJSON, and favicon;
  Pages base path was present in the built index.

Interactive visual browser QA, console review, and real-device QA were not
performed in this pass. They are not claimed here.

## Files changed in the development repository

- `web/src/pages/EvAdoptionView.tsx` — selected-period labels and safe ranking
  axis bounds.
- `web/src/pages/OperatorView.tsx` — state-scoped operator options and
  incompatible-selection clearing.
- `web/src/pages/DataQualityView.tsx` — corrected report scope and Report 07
  KPI/privacy definitions.
- `docs/regional-adoption-methodology.md` — Report 05 QA behavior and axis
  treatment.
- `docs/operator-landscape-methodology.md` — Report 07 filter QA root cause.
- `docs/data-quality.md` — Batch 47 quality evidence and boundaries.
- `docs/kpi-catalog.md` — explicit Report 07 filter contract.
- `docs/web-dashboard-architecture.md` — technical presentation contract.
- `docs/web-user-guide.md` and `web/README.md` — user-facing behavior.
- `PROJECT_STATUS.md` and `CHANGELOG.md` — Batch 47 status/history.
- `reports/batch47_qa_corrections.md` — this validation report.

The candidate sync changes only its sanitized README/status/source snapshot:
`README.md`, `SNAPSHOT_STATUS.md`, `web/README.md`, and the three affected
frontend page files. No raw or private material was copied into it.

## Documentation and privacy updates

The English methodology, architecture, KPI catalog, data-quality record,
user guide, project status and changelog were updated. The private Persian KPI
reference was updated outside Git with the same root causes, formulas,
validation result, and release boundary. It remains untracked and unpublished.

The privacy-suppression contract remains unchanged: individual and uncertain
operator labels are represented only by `Withheld individual operators`; the
public export contains aggregate bucket/state/date fields and no IDs, address,
coordinate, EVSE, Public Key, display-name, or row-level identifier fields.

## Local commits

- Development implementation/documentation commit: to be recorded in the
  final handoff after this report is committed.
- Sanitized candidate sync commit:
  `3580495a2b046c45573efea6b315f5b7719ad2bf`.

No push, workflow dispatch, upload, or deployment was performed. The public
baseline remains unchanged.

## Remaining release blockers

- Interactive desktop/mobile visual QA and console review still need to be
  completed or owner-confirmed before publication; this batch does not claim
  them.
- Publication still requires a separate explicit owner-authorized push and
  deployment decision.
- The accepted `echarts@5.6.0` maintenance review boundary remains
  2026-12-04.
