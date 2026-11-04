# Release checklist

Use this checklist for a future public GitHub/Pages release. A checked item
must be supported by current evidence; do not mark a gate complete because a
file merely exists.

## Documentation and analytical integrity

- [ ] Root README, architecture, setup, user guide, KPI summary, limitations,
  methodology, and source links reviewed together.
- [ ] All 59 KPI IDs and readiness statuses reconcile to the canonical register.
- [ ] The 24 provisional geographic qualifications, BBSR 2025 vintage,
  Trier `07211` treatment, and Hanau/Main-Kinzig decision are visible.
- [ ] Baseline totals reconcile: 117,662 equipment, 211,253 points,
  9,215.4173 MW, 156,155 / 14,148 / 34,000 / 6,950 power bands, and the
  national versus 16-state KBA distinction.

## Web verification

- [ ] `npm ci`, `npm run check`, and `npm run build` pass in a clean checkout.
- [ ] All four local hash pages load from the production preview.
- [ ] National, geographic, urban/rural and fleet/charging regional-distribution
  pages are inspected
  at 1440×900, 1920×1080, and 2560×1600 at 100% zoom where the host supports
  those viewports.
- [ ] No horizontal overflow, unintended nested scroll, clipped header,
  overlapping legend, or unreadable chart label is present.
- [ ] Donut selection, map hover/selection, 16-state fleet share-difference
  chart and metric toggle, keyboard sorting, focus-visible outlines, tooltips,
  and hash navigation are verified.
- [ ] The Pages-subpath build is rehearsed with the real repository slug;
  favicon, header icon and JSON requests load below that path, with no
  unexpected image hero/banner request.
- [ ] The owner-approved Pages workflow commit is tested in CI; its generated-
  file guard matches the current artifact and does not require the hero asset
  removed in Batch 25.1. Batch 28 verified this condition statically in the
  local workflow file but did not push or dispatch it.
- [ ] Actual screenshots, if retained, have informative filenames, alt text,
  source dates, and owner approval. No mock/AI image is used as evidence.

## Privacy and repository hygiene

- [ ] Tracked files and all Git history were audited for secrets, credentials,
  personal paths, private notes, raw XLSX, DuckDB/WAL/backups, logs, binaries,
  and uncontrolled exports.
- [ ] `git check-ignore` behavior and the staged file list were reviewed.
- [ ] `web/public/` and `web/dist/` contain no raw source records, credentials,
  or private paths.
- [ ] Source/reference/DuckDB checksums are unchanged by documentation and web
  work.

## Licensing and approval

- [ ] MIT code-license intent is confirmed.
- [ ] BNetzA, KBA, BBSR, and map-geometry attribution/reuse review is approved.
- [ ] Redistribution of tracked derived extracts, identifiers, coordinates,
  screenshots, and any historical workbook artifacts is approved.
- [ ] Owner approval covers the Adobe-supplied decorative icon assets and their
  redistribution terms.
- [ ] `npm audit --json` and `npm audit --omit=dev` have no unresolved
  dependency advisory, or the owner has recorded an explicit risk decision and
  upgrade plan. Batch 29 resolved the Vite 7.1.7 advisories with Vite 7.3.7;
  the full and production-only audits still report the moderate ECharts
  advisory, whose 6.1.0 fix is a major upgrade requiring owner approval.
- [ ] GitHub Pages repository/environment configuration is approved.
- [ ] Owner explicitly approves the manual workflow dispatch.

## Handoff

- [ ] Record the local commit SHA, build/check results, checksums, screenshots
  (if any), final status codes, and the live URL only after deployment.
- [ ] Record exact verified URLs for `/#national`, `/#geographic`,
  `/#urban-rural`, and `/#fleet-charging`; an expected project URL or HTTP 404
  is not deployment evidence.
- [ ] Confirm that no remote, push, upload, or deployment occurred before that
  approval.
