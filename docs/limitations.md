# Limitations and interpretation rules

- The BNetzA register is a published notification register, not an exhaustive
  census of every publicly accessible charger in Germany.
- An equipment row may represent several charging-point slots. A point slot is
  not a connector count, and the dashboard does not infer utilization or
  availability.
- BNetzA infrastructure is dated 2026-09-30; the latest KBA stock comparison
  is dated 2026-07-01. Cross-source ratios are not contemporaneous.
- The 16-state KBA scope is distinct from the published national total because
  the latter includes 2,829 `Sonstige` BEVs. Do not combine the denominators.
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
- The local map geometry is used for visual recognition only; metrics come from
  validated exports and are not inferred from geometry.
- The dashboard is currently a local verified build. No live URL, remote
  deployment, or public screenshot is claimed until the release gates pass.
