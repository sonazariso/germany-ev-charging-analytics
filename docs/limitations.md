# Limitations and interpretation rules

## Batch 46 candidate interpretation boundary — 2026-11-09

The local candidate adds `#ev-adoption` and `#operators` to the existing
presentation layer and retains the unnumbered `#quality` evidence section.
The public baseline remains the earlier four-route release; no live claim is
made for the additional candidate routes until an owner-approved publication
and independent route check occur.

- The operator view publishes aggregate bucket × state × date values only.
  Individual and uncertain labels are grouped as `Withheld individual
  operators`; no operator IDs, addresses, coordinates, EVSE IDs, Public Keys,
  or row-level identifiers are public.
- Report 05 uses registered KBA stock at `2026-01-01`, `2026-04-01`, and
  `2026-07-01`; Report 07 and the charging baseline use the BNetzA register at
  `2026-09-30`; the BBSR reference stand is `2025-12-31`. These dates are not
  interchangeable or contemporaneous.
- The candidate's deterministic checks, build, artifact/HTTP smoke, and
  static privacy scans passed. Interactive desktop/mobile/Console QA was not
  completed because the computer-use browser host was unavailable in the
  validation session.

## Batch 42 documentation-only follow-up — 2026-11-05

The public portfolio README now repeats the key source, date, grain, and
interpretation limitations below. The follow-up changed documentation only;
it did not broaden any KPI, dataset, source license, or analytical claim.

- The BNetzA register is a published notification register, not an exhaustive
  census of every publicly accessible charger in Germany.
- An equipment row may represent several charging-point slots. A point slot is
  not a connector count, and the dashboard does not infer utilization or
  availability.
- BNetzA infrastructure is dated 2026-09-30; the latest KBA stock comparison
  is dated 2026-07-01. Cross-source ratios are not contemporaneous.
- The 16-state KBA scope is distinct from the published national total because
  the latter includes 2,829 `Sonstige` BEVs. Do not combine the denominators.
- Report 04’s BEV-share minus charging-point-share difference is a descriptive
  composition measure across the two dated 16-state distributions. Positive
  and negative values do not establish shortage, surplus, adequacy, demand, or
  investment need; the alternative BEVs-per-point ratio remains
  `CONTEXT_ONLY`.
- The crosswalk has 401 BNetzA source combinations and 400 distinct KBA codes.
  Trier city and Trier-Saarburg share KBA code `07211`; its 7,869 July BEVs
  are joined once and are never allocated between the two source rows.
- All 24 operational geographic qualifications remain provisional: 22 aliases
  and two shared Trier mappings. The crosswalk is not an official boundary
  gazetteer.
- BBSR uses a 2025-12-31 geographic stand and is a separate charging-only
  reference. It is not a KBA registration-region classification. The
  historical 400-target reconstruction combines Hanau with remaining
  Main-Kinzig for BBSR 2025 type 2 and does not claim an official 2026 Hanau
  classification.
- Current data do not support historical infrastructure stock, utilization,
  energy delivered, sessions, queue times, reliability, adequacy, shortage,
  surplus, causality, or a KBA-to-BBSR vehicle-stock join.
- The Urban vs. Rural report is a historical BBSR 2025 target-unit comparison
  applied to the BNetzA 2026-09-30 register. It is not a current administrative
  classification, a KBA geography, or a vehicle-stock comparison.
- The local map geometry is used for visual recognition only; metrics come from
  validated exports and are not inferred from geometry.
- The first public release is recorded at
  `https://sonazariso.github.io/germany-ev-charging-dashboard/` and the public
  repository is `https://github.com/sonazariso/germany-ev-charging-dashboard`.
  The owner confirmed that all four routes opened on Mac and iPhone; this is
  owner-confirmed availability, not an independent device or live
  functional-interaction test. The manual workflow remains a controlled
  deployment path, and its Node.js/runner warnings require future review.

## Batch 41 publication verification boundary

The first public release is `RELEASE_PUBLIC_VERIFIED`. The four route links,
release commit, successful workflow, sanitized 46-file inventory, excluded
screenshots/icon sizes, and owner-confirmation limitation are recorded in the
[Batch 41 release verification report](../reports/batch41_release_verification.md).
The prior local mobile QA remains separate; no new independent device test is
claimed here.

## Batch 32 publication boundary

The local Pages-base artifact and all four hash-route shells/assets return
successfully from a temporary local preview. This does not verify a GitHub
Pages deployment, real-device mobile layout, or independent desktop pointer
hover behavior. Historical 150% browser-zoom evidence is a responsive proxy,
not a real mobile device test. The current release remains `NO-GO` until the
owner resolves source/asset rights, historical paths, ECharts, device/browser
QA, workflow/Pages settings, CI, and live-route checks. The former hero/banner
is absent from the active artifact; the remaining icon set and any retained
screenshots have separate redistribution decisions.
