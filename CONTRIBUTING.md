# Contributing

This repository contains a reproducible analytics workflow and a static React
dashboard. Contributions should preserve source lineage, dates, grains, and
the publication boundaries documented in [the README](README.md) and
[the release checklist](docs/release-checklist.md).

## Before opening a change

- Read `AGENTS.md`, `PROJECT_STATUS.md`, and the relevant methodology/KPI
  documents.
- Do not add raw XLSX workbooks, DuckDB files, WAL/backups, private notes,
  uncontrolled exports, credentials, or machine-specific paths.
- Keep BNetzA equipment rows separate from charging-point slots, and keep KBA
  registration stock separate from the BBSR charging-only reference.
- Do not promote a KPI or geographic mapping without updating its evidence and
  readiness status.

## Web changes

From `web/`, use the pinned Node/npm environment described in
[`docs/setup.md`](docs/setup.md):

```bash
npm ci
npm run check
npm run build
```

The web preparation script reads only the six approved CSV inputs and the
local 16-state GeoJSON. It must not write to DuckDB or source workbooks.

## Review expectations

Document the reason for the change, affected source dates/grains, validation
commands and any remaining limitation. For visual changes, inspect the actual
running dashboard and record the viewport, interaction and overflow results;
do not add AI-generated or mock screenshots as product evidence.

Keep commits local unless the owner separately approves a remote, push, upload,
or publication. An `origin` remote is configured, but no remote action was
taken in this Batch.
