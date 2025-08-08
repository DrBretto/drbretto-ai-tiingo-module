# SSM Config Conventions

**Date:** 2025-08-08
**Author:** Roo
**Status:** In Progress

## Purpose

Standardize where modules store and read configuration (non-secret) and where secrets live.

## Paths

- Non-secret config (SSM Parameter Store):
  - `/drbretto-ai/${ENVIRONMENT}/${MODULE_NAME}/config/<key>`
- Secrets (AWS Secrets Manager):
  - `/drbretto-ai/${ENVIRONMENT}/${MODULE_NAME}/secrets/<key>`

## Types

- Prefer `String` for small values.
- Use `StringList` for comma-separated lists.
- For JSON blobs, use `String` with JSON content; document the structure.

## Access

- Read-only for functions unless an admin tool needs write.
- Scope IAM policies to the module path.

## Example

```
/ drbretto-ai
  / dev
    / sentiment-analyzer
      / config
        api_timeout_seconds = 30
        input_prefix = raw/twitter/
      / secrets
        openai_api_key = ****
```

## Retrieval

- Resolve region and profile via CLI/SDK config.
- Cache values in memory for the function runtime; avoid frequent API calls.

## Notes

- Do not put secrets in env variables; fetch at startup if needed.
