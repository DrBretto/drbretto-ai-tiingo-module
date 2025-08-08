# Module Standards for drbretto.ai

**Date:** 2025-08-08
**Author:** Roo
**Status:** In Progress

## Purpose

Baseline standards for modules so they integrate cleanly, stay frugal, and remain secure by default.

## Required Environment Variables

- `ENVIRONMENT`: `dev`|`prod`
- `MODULE_NAME`: kebab-case (e.g., `sentiment-analyzer`)
- `SHARED_DATA_BUCKET`: `drbretto-ai-[env]-datalake`

## S3 Path Conventions

- Lake layout (per bucket):
  - `raw/` — append-only source drops
  - `staging/` — cleaned and validated intermediates
  - `curated/` — trusted, query-ready outputs
  - `modules/[module-name]/` — module-specific artifacts/outputs
  - `registry/` — central module registry files (e.g., `modules.json`)
  - `tmp/` — short-lived intermediates (apply short TTL)
- Time partitioning:
  - Use hive-style folders: `.../year=YYYY/month=MM/day=DD/`
- Formats:
  - Prefer Parquet + compression for analytics outputs.
  - Avoid tiny files; batch outputs where possible.

## IAM & Security

- Start: bucket-level access to `SHARED_DATA_BUCKET` for simplicity.
- Evolve: restrict to prefixes (List with prefix conditions; Get/Put on `arn:...:bucket/prefix/*`).
- No secrets in env; store secrets in AWS Secrets Manager, config in SSM.

## Logging & Metrics

- Log group: `/aws/lambda/drbretto-ai-${MODULE_NAME}` (default from template).
- Metric namespace: `drbretto-ai/${ENVIRONMENT}/${MODULE_NAME}`.
- Common dimensions: `module`, `environment`.
- Emit at minimum:
  - `invocations_total`
  - `success_total`, `failure_total`
  - `duration_ms`
  - Optional for data jobs: `records_in`, `records_out`, `bytes_in`, `bytes_out`
- For API modules add:
  - `requests_total`, `errors_4xx_total`, `errors_5xx_total`, `p95_latency_ms`

## API Expectations (if exposing backend)

- Base path: `/modules/${MODULE_NAME}/...` via API Gateway.
- Basic endpoints recommended:
  - `GET /health` → 200 OK with module metadata
  - `GET /status` → current status/metrics snapshot
  - Optional control: `POST /run`, `POST /stop` for orchestrated jobs

## Frontend Integration

- Each module should publish a manifest (see schema doc) declaring:
  - `visibility` (public|private)
  - How the frontend should render: `entry` (component|route|api)
  - Any dashboard/monitor card info

## Repository & Code Layout (defaults)

- Handler entry: `index.handler` (Node/Python supported via template)
- Source passed via `--source-dir` and SAM `ModuleCodeUri`.
- Tests under `tests/` with Jest (JS) and/or pytest (Python).
- Follow `rules/std-lang-*` naming and style.

## Orchestration (pipelines)

- Prefer EventBridge schedules + Lambda for simple jobs.
- Use Step Functions for multi-step flows; name state machines with `drbretto-ai-${ENVIRONMENT}-${MODULE_NAME}`.
- Write status JSON to `modules/${MODULE_NAME}/status/` for the frontend (optional, see monitoring standard).

## Module Registry

- Central file at `s3://drbretto-ai-[env]-datalake/registry/modules.json` listing modules and visibility.
- See the manifest schema doc for fields.
