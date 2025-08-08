# drbretto.ai Module Template

A personal template for building modular AI/ML projects with a single shared data lake and one central frontend. Each module lives in its own repository created from this template and integrates consistently with the main `drbretto.ai` frontend.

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
  ./scripts/deploy-module.sh --module-name sentiment-analyzer \
    --runtime python3.10 --source-dir ./src/sentiment \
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
- Use SSM Parameter Store/Secrets Manager for runtime secrets (not included in templates yet).

## Testing

- Node: `npm test`
- Python: `pytest`

## Docs

- `docs/2025-08-08_guide_aws-setup.md`
- `docs/2025-08-08_guide_module-integration.md`

## License

MIT
