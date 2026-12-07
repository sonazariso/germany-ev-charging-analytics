# Germany EV Charging Analytics — GitHub and architecture reconciliation audit

Audit date: **2026-12-07**. Evidence: connected GitHub read access for `sonazariso/germany-ev-charging-analytics`, including repository metadata, full recursive Git trees, compare-commit metadata, targeted complete files and reports. This audit **did not change GitHub, macOS, Windows, or SQL Server**. Findings are scoped to tracked Git objects and the evidence already supplied in conversation; untracked Mac/Windows sources and live SQL objects were not newly inspected.

## Executive finding

**REPOSITORY_ARCHITECTURE_RECONCILIATION_REQUIRED.** BBSR and KBA SQL Server typed-data separation has executed and passed its recorded live checks, but the currently active static dashboard's export code remains DuckDB-based, Power BI is an empty project skeleton, and the default GitHub branch has not received the SQL typed-separation work. The repository must represent these as separate, dated facts. It must not advertise an end-to-end migration until independently verified.

## Current remediation annotation — 2026-12-07

This supplied audit was reviewed against a fresh fetch and an isolated
integration worktree based on `origin/batch52-powerbi-repository-update`.
`origin/main` remains at `96b6322fb99b798ecbaf5f0e213aa80f13d4ce5f`; the
development base is `d96c23af504ab766083f79680e105d7c8420eaa7`; their merge
base is `1d63919bcf0abba381449a126d7c7974d4e9c8c1` with main 14 commits ahead
and development 42 commits ahead of the common ancestor. A non-committing
merge was performed only in the isolated worktree; the original checkout and
its 194 unrelated untracked entries were not changed.

The previously absent reproducibility code was recovered from the untracked
Mac copy whose bytes match the full Windows project workspace snapshot. The
two RAW baseline SQL files were retained from `main`; the ten additional
SQL/tool files were copied and hash-checked before tracking:

| Recovered path | SHA-256 |
|---|---|
| `sql/migrations/20261127_01_create_bbsr_typed_model.sql` | `7329ec407f4093e20937a940d7aa48e377655bdeb04f02fad12cb2bdf41a71ad` |
| `sql/migrations/20261120_01_add_bbsr_raw.sql` | `6b8a660e16114ef5045f8d379560b7fc293484fcdcabf0aa9cb45738bfc1de24` |
| `tools/run_bbsr_import.py` | `4005f663bf07efa56697cb77fb4ac82ff6685d421e3b914db92657a3831e3989` |
| `tools/audit_bbsr_excel_to_raw.py` | `a5edf94d08e2563177eeaf11a97b5f277489c8e0d7e58d4017e077deb38fdb2c` |
| `sql/bbsr_validation/01_fl25_precision_lossless.sql` | `790a24bbb625a866f5bc086633d20cc2b59938b0b277dff06a6d676c6ac39fc7` |
| `sql/bbsr_validation/02_all_field_type_domain_length.sql` | `f1b71b6788a4861ed4482c67ce2f7756569edd53c80816dc267749df972d28ea` |
| `sql/bbsr_validation/03_kgn2024_special_codes.sql` | `fb6dfffd13ff694816da382c1985a2fc79344b96ca3978c49d3ba102b585f251` |
| `sql/bbsr_validation/04_source_lineage_reference_dates.sql` | `72e54189c1b1f5da476055544b521066cd2b7bd8083a27a1b72f1e42e4e3b674` |
| `sql/bbsr_validation/05_keys_cardinality.sql` | `57b0ab93f86a350fcc2ee1ff7f69df5f72813e65c07d3fe48807769a72276c2f` |
| `sql/bbsr_validation/06_no_data_loss_double_counting.sql` | `92e1be9131e15821e2deb41cc93b2417914a9cf0b797979c7346f195c743225a` |

The five-file `raw_reader`/`raw_loader` runtime package was also recovered
because the tracked BBSR/KBA audit tools import it. Each file matches the
full Windows workspace snapshot:

| Runtime source | SHA-256 |
|---|---|
| `raw_reader/__init__.py` | `960516c3720a1c54df8c1319df198398bb4f1f5fd1662cf15cd9dede0a945dab` |
| `raw_reader/__main__.py` | `f5c1901d0993da8c08473b1b3736a61a3efa1946ebea2120e27f4a0221922b55` |
| `raw_reader/core.py` | `6b629488155a9d1da59a307989d31f2e340ff2687192f71729b3df6418e2fd87` |
| `raw_loader/__init__.py` | `1c02428e4082febf3c751556d324161a6780b24dfb45c60a9da6114115c34498` |
| `raw_loader/loader.py` | `2c4cf15e229f7050f25905939aa6e08008920be455f9bab1907d05e3ef7d7171` |

The KBA static test now reads the authoritative timestamped inventory rather
than an untracked compatibility alias. Its expected suppression-marker fields
match that report (`11,155` promoted-row occurrences and `10,860` RAW-data
occurrences); no evidence file or validated source value was changed.

The authoritative link audit was rerun after these files were staged and after
the relative-link correction in `sql/bbsr_validation/README.md`: zero broken
link occurrences and zero mandatory reproducibility gaps remain. Historical
reports available only in the local workspace are explicitly marked local-only;
two earlier Stage 10 files and the full-import report are marked unavailable
where no authentic tracked copy was found. No report, SQL logic, source data,
Power BI definition, or Tableau artifact was fabricated.

The resulting architecture is intentionally parallel: recorded SQL Server
RAW/BBSR/KBA typed evidence, the active DuckDB-to-static-web export path, and
an unimplemented Power BI skeleton. This reconciliation does not claim full
SQL reporting parity, Power BI completion, or main-branch acceptance.

## Immutable Git evidence

| Ref | SHA | Tracked files | Finding |
|---|---|---:|---|
| `main` (default) | `96b6322fb99b798ecbaf5f0e213aa80f13d4ce5f` | 164 | Earlier public baseline and SQL RAW draft/validator, not KBA typed migration |
| `batch52-powerbi-repository-update` | `d96c23af504ab766083f79680e105d7c8420eaa7` | 336 | Verified KBA typed migration/reports, BBSR Stage 10 FK migration, modern web source |
| `batch52-powerbi-publish` | `3921a348019e46e8770d6a9e07ee2c348fc4aaba` | Not enumerated | Historical commit shown in user's screenshot; does not display later KBA commit |

`main` and the typed-development branch **diverge** at merge-base `1d63919bcf0abba381449a126d7c7974d4e9c8c1`: development is 42 commits ahead of common ancestor and 14 commits behind the current `main`. Neither a force reset nor a blind overwrite/merge is justified. The remote currently lists four branches, including `batch53-project-status-publish`. The repository reports visibility **public**, and this assistant's GitHub connection reports **pull: true / push: false**, so it cannot make remote changes directly.

## Verified SQL scope — do not conflate distinct pipelines

- **RAW SQL Server:** Production import and reconciliation are previously evidenced, including BNetzA and KBA source snapshots. `main` contains `sql/01_create_raw_schema.sql` and `sql/02_validate_raw_ingestion.sql`, which are **absent from the newer typed-development branch**. The RAW schema file calls itself a review-only DDL draft; do not rerun it on a populated database.
- **BBSR SQL Server:** The three typed tables are committed (`10,949` municipalities, `400` districts, `856` regional memberships) and Stage 10 canonical-coordinate FKs passed their recorded verification. The branch tracks `sql/migrations/20261201_01_add_bbsr_canonical_raw_fks.sql` and `sql/bbsr_validation/07_verify_bbsr_canonical_raw_fks.sql`, **but not** `sql/migrations/20261127_01_create_bbsr_typed_model.sql` or the referenced BBSR Stage 01–06 scripts. This is a material reproducibility gap; do not invent their contents or re-execute any committed DDL.
- **KBA SQL Server:** `sql/migrations/20261201_02_create_kba_typed_model.sql`, both typed tables and the six diagnostic/validation SQL files are tracked on development. The approved-identity commit and final live independent validator show `61,193` observations, `917,895` field occurrences, zero genuine mismatches, and the distinct `356,745` historical false positives. `KBA_TECHNICAL_SEPARATION_COMPLETE` is justified for this **bounded** scope.
- **BNetzA SQL analytical core:** Existence of RAW rows does not establish a completed SQL Server replacement for DuckDB charging-equipment/point models, crosswalks, exports, or dashboard KPIs. No such end-to-end parity is demonstrated by the tracked artifacts inspected.
- **Current web dashboard:** `scripts/03_build_duckdb.py`, `scripts/19_prepare_dashboard_data.py` and other read-only DuckDB-to-CSV scripts remain tracked. The React/Vite/ECharts static dashboard consumes validated CSV/JSON; its current export path has not been shown to read SQL Server.
- **Power BI:** `GermanyEVCharging.pbip` exists, but `GermanyEVCharging.SemanticModel/definition/model.tmdl` has no tables, measures, partitions, relationships or data-source expressions. The only report page is a blank `Page 1`. No SQL connector, refresh, rendering or semantic/report parity has been verified.
- **Tableau:** There are **zero tracked Tableau current artifacts** on either `main` or the typed-development tree; the four historical `docs/tableau-*.md` documents were deleted by a prior cleanup. Their presence on a *historical commit diff page* is expected Git history, not evidence that they remain active. Do not rewrite Git history merely to hide old diffs.

## Broken documentation links and missing source

A read-only check of the principal tracked Markdown documents found **at least 117 broken relative-link occurrences**; **116 occurrences across eight critical documents correspond to 30 unique normalized missing targets** (some are miswritten relative paths, others point to untracked historical artifacts). The additional missing target is `reports/full-original-source-import.json` from `docs/kba-semantic-row-audit-20261201.md`. Counts are based on simple Markdown inline-link parsing and may not cover unlinked paths or every Markdown reference form.

| Document | Broken-link occurrences |
|---|---:|
| `docs/bbsr-source-review.md` | 26 |
| `docs/bbsr-field-mapping.md` | 19 |
| `docs/bbsr-target-model-design.md` | 18 |
| `docs/project-roadmap.md` | 18 |
| `sql/bbsr_validation/README.md` | 17 |
| `docs/bbsr-model-final-audit.md` | 16 |
| `docs/kba-typed-model-separation.md` | 1 |
| `PROJECT_STATUS.md` | 1 |
| `docs/kba-semantic-row-audit-20261201.md` | 1 |

Important absent tracked *code*: `sql/migrations/20261127_01_create_bbsr_typed_model.sql`, `sql/migrations/20261120_01_add_bbsr_raw.sql`, `tools/run_bbsr_import.py`, `tools/audit_bbsr_excel_to_raw.py`, the BBSR Stage 01–06 SQL pack, and the two RAW baseline SQL files missing from the development branch. Distinguish files present only on Windows, files intentionally retained outside Git, and files genuinely lost before choosing any remedy.

Important absent tracked *evidence* linked by historical BBSR documents: hardened Stage 05/06 reports; Stage 07 Excel-to-RAW audit; Stage 08 FK-readiness reports; Stage 09 closeout; and an earlier Stage 10 report. The later final `reports/bbsr-stage10-verification-20261201T132442Z.json/.txt` **is tracked**; do not replace exact dated evidence with a different run. Preserve historical status, but convert links to unavailable, intentionally local-only evidence to **clearly marked non-clickable inventory entries** when original files cannot be legitimately recovered. Do not fabricate substitutes.

At least two links in `sql/bbsr_validation/README.md` incorrectly resolve relative to `sql/` rather than the repository root (`../reports/...`, `../sql/migrations/...` from within `sql/bbsr_validation`). Fix the relative paths independently of missing-file recovery. `PROJECT_STATUS.md` also links to ignored `prompts/39.md`; mark this as a local-only, non-published prompt instead of a broken public link. The KBA document's link to `sql/01_create_raw_schema.sql` should resolve by preserving/reconciling the tracked `main` file.

## Documentation drift

- `README.md` and `docs/architecture.md` state DuckDB as the analytical core without acknowledging the completed **parallel** SQL Server RAW/BBSR/KBA typed stages.
- `docs/powerbi-pbip-status.md` and `PROJECT_STATUS.md` contain dated `SQL_SERVER_NOT_VERIFIED`/no-connection statements from the 2026-12-01 repository inventory. That was a legitimate historical snapshot but does not describe the subsequent 2026-12-06 database validation evidence. Add a **new dated superseding status section**; do not silently rewrite history.
- `CHANGELOG.md` and the top-level narrative need a December 2026 SQL typed-separation entry and scope boundary; `docs/data-dictionary.md` / `docs/reproducibility.md` should describe both the retained DuckDB dashboard path and the SQL Server typed source-of-truth path accurately.
- `docs/kpi-catalog.md`, geography and source-vintage qualifications must **not** be silently revised: no invented BBSR→KBA bridge, no double-counted Trier registrations, no approximation of numeric sidecars, and no claim that a typed observation is already a reporting fact.

## Safe remediation order

1. Work in a **new isolated Git worktree** based on `origin/batch52-powerbi-repository-update`, preserving the 194 unrelated untracked entries in the existing local checkout.
2. Fetch and merge `origin/main` into that worktree with a reversible, no-commit merge attempt; resolve the 14 commits' unique RAW SQL/docs and the development branch's later BBSR/KBA/UI work without overwriting either side. Keep a detailed conflict resolution inventory. Do **not** force-push, reset, clean or drop evidence.
3. Recover approved, exact BBSR SQL create/validation and RAW loader scripts from the Windows source workspace or their verified backups. Audit full content, data-source identity, completeness and embedded secrets **before** tracking them. If recovery fails, report a reproducibility blocker; do not invent a migration or mark it complete.
4. Repair/annotate broken links based on whether targets are tracked, verified-local-only or genuinely unavailable. Add a read-only Markdown link-validation gate to CI/QA; do not add generic exception rules for known failures.
5. Update current architecture docs with a **three-lane matrix**: (a) verified SQL Server source/typed, (b) existing DuckDB→CSV→web pipeline, (c) Power BI PBIP skeleton/pending full model. Keep dates and status evidence explicit.
6. Run SQL code **static** checks without deployment, KBA/BBSR focused tests, source hash/evidence consistency checks, full available suite (record environment failures), `npm ci`, `npm run check`, `npm run build`, dataset and privacy/license gates, link audit, `git diff --check`, and independent staged-diff review. `deploy-pages.yml` is `workflow_dispatch` only; no automatic web deployment should be inferred.
7. On a dedicated integration branch, create a reviewed Pull Request into `main` and verify branch/ref SHAs. Mainline syncing and release publishing are distinct: a pushed development branch is **not** an updated default branch. Avoid silently deploying any expanded public artifact.
8. Treat full DuckDB→SQL Server reporting migration and Power BI design, load and Desktop runtime validation as **future implementation gates**, not an already completed outcome. Require exact KPI/parity proof before retiring the legacy pipeline.

## Source links

- [Default branch](https://github.com/sonazariso/germany-ev-charging-analytics/tree/main)
- [KBA/BBSR development branch](https://github.com/sonazariso/germany-ev-charging-analytics/tree/batch52-powerbi-repository-update)
- [Successful KBA commit](https://github.com/sonazariso/germany-ev-charging-analytics/commit/d96c23af504ab766083f79680e105d7c8420eaa7)
- [SQL migrations](https://github.com/sonazariso/germany-ev-charging-analytics/tree/batch52-powerbi-repository-update/sql/migrations)
- [Main RAW DDL](https://github.com/sonazariso/germany-ev-charging-analytics/blob/main/sql/01_create_raw_schema.sql)
- [Current project roadmap](https://github.com/sonazariso/germany-ev-charging-analytics/blob/batch52-powerbi-repository-update/docs/project-roadmap.md)
- [Power BI inventory](https://github.com/sonazariso/germany-ev-charging-analytics/blob/batch52-powerbi-repository-update/docs/powerbi-pbip-status.md)

**Audit disposition:** `RECONCILIATION_PLAN_PREPARED; REMOTE_NOT_MODIFIED; DATABASE_NOT_MODIFIED`. Technical KBA and BBSR stage evidence remains intact; repo-level reproducibility, default-branch integration and end-to-end SQL/Power BI replacement remain open until independently verified.
