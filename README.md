# drbretto.ai Module: tiingo-pipeline

A data pipeline module that ingests 15-minute bars (with volume) from Tiingo into the shared S3 data lake, with daily updates and scheduled historical backfill. Integrates with the main `drbretto.ai` frontend via a small card and a detailed tickers view.

## Goals

- Single shared S3 data lake across all modules
- One main frontend (separate repo) that discovers modules dynamically
- Modules are independently deployable with consistent naming and IAM
- Centralized configuration and credentials

## Naming Conventions

- Repositories: `drbretto-ai-[project-name]` (kebab-case)
- Template repo: `drbretto-ai-module-template`
- Main frontend repo: `drbretto-ai-frontend`
- AWS resources: `drbretto-ai-[component]-[resource-type]` (kebab-case)
- See `rules/std-naming-conventions.md` for details

## Shared Data Lake (S3)

- Bucket name pattern: `drbretto-ai-[env]-datalake` (env: `dev`|`prod`)
- Modules must NOT create their own data buckets
- Access is granted to the shared bucket (prefix scoping can be added later)

## Structure

- `sam/templates/` — SAM templates for storage (data lake), IAM, module, and frontend
- `scripts/` — Orchestrated scripts for infra, modules, and frontend
- `docs/` — Guides and standards (see dates in filenames)
- `tests/` — Jest (JS) and pytest (Python) examples

## Scripts

- Infrastructure (storage + IAM):
  ```bash
  ./scripts/setup-infrastructure.sh --env dev --all --profile personal
  ```
- Deploy module:
  ```bash
  ./scripts/deploy-module.sh --module-name tiingo-pipeline \
    --runtime python3.10 --source-dir ./src \
    --env dev --profile personal
  ```
- Deploy frontend (static hosting + CloudFront):
  ```bash
  ./scripts/deploy-frontend.sh --project-name main-frontend \
    --build-dir ./frontend/dist --profile personal
  ```

## Module Template (SAM)

`sam/templates/module.yaml` expects:

- `ModuleName` — module identifier (kebab-case)
- `Environment` — `dev`|`prod`
- `SharedDataBucketName` — e.g., `drbretto-ai-dev-datalake`
- `ModuleCodeUri` — path to your source directory
- `ModuleHandler` — Lambda handler (default `index.handler`)

The deploy script derives `SharedDataBucketName` from `--env` by default.

## CI

A minimal GitHub Actions workflow runs lint and tests for Node and Python. Customize as needed.

## Security Notes

- Frontend template uses a public S3 policy with CloudFront for simplicity; consider OAC/OAI and private S3 for production.
- Use SSM Parameter Store/Secrets Manager for runtime secrets.

## Testing

- Node: `npm test`
- Python: `pytest`

## Local UI validation

For quick local validation of module cards in the new UI:

1. Add your module entry to `src/frontend/modules.json` (array of manifests). An example file is already present.
2. Build any static frontend assets if applicable:
   ```bash
   npm run build-static
   ```
3. Sync the built assets to S3 (optional shortcut for hosted preview):
   ```bash
   npm run deploy-s3-static
   ```

In production, the frontend will read from `s3://drbretto-ai-[env]-datalake/registry/modules.json`. Each module repo can update that file on deploy (append or merge its entry).

## Tiingo Data Pipeline Module

- Source: `src/index.py` (handler `index.handler`)
- Modes:
  - Daily update: event `{ "mode": "daily", "max_tickers": 10 }` (optional cap)
  - Historical backfill: event `{ "mode": "backfill", "params": { "start_date": "YYYY-MM-DD", "end_date": "YYYY-MM-DD", "max_tickers_per_hour": 50, "months_per_batch": 6 } }`
  - Warmup metadata: event `{ "mode": "warmup" }`
- Output (S3): `raw/tiingo/prices/<TICKER>/year=YYYY/month=MM/day=DD/<TICKER>_15min_YYYYMMDD.csv`
- Status (S3): `modules/tiingo-pipeline/status/latest.json`, `modules/tiingo-pipeline/status/tickers.json`
- API (for frontend):
  - `GET /status`, `GET /status/tickers`, `GET /health`
- Requires env vars: `ENVIRONMENT`, `MODULE_NAME`, `SHARED_DATA_BUCKET`
- Secrets: `/drbretto-ai/${ENVIRONMENT}/${MODULE_NAME}/secrets/tiingo_api_key`
- Ticker master list: `docs/2025-08-08_tiingo_tickers_master.csv` and `src/tickers_master.py`

## License

MIT
