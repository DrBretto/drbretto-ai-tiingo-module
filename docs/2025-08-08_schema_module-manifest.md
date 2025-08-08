# Module Manifest Schema

**Date:** 2025-08-08
**Author:** Roo
**Status:** In Progress

## Purpose

Defines the JSON schema for a module’s `module.json` and the central registry entry.

## Fields

- `name` (string, kebab-case): module identifier, e.g., `sentiment-analyzer`
- `version` (string, semver): `1.0.0`
- `category` (string): `chart` | `simulation` | `ml-model` | `other` (more allowed; unknowns grouped under `other`)
- `visibility` (string): `public` | `private`
- `description` (string, optional): short summary
- `tags` (array<string>, recommended): e.g., `["nlp", "demo"]`
- `entry` (string): `component` | `route` | `api`
- `apiBaseUrl` (string, optional): base URL if `entry` involves backend APIs
- `route` (string, optional): route path if `entry=route`
- `componentBundleUrl` (string, optional): URL to load component bundle if `entry=component`
- `s3Prefix` (string, optional): default prefix in the lake, e.g., `modules/sentiment-analyzer/`
- `owner` (string, optional): who maintains it
- `capabilities` (array<string>, optional): e.g., `["monitoring","controls","scheduler"]`
- `status` (string, optional): `healthy` | `warning` | `error` | `unknown`
- `lastUpdated` (string, optional): human-friendly recency text (e.g., `3m ago`)
- `dataSize` (string, optional): human-friendly size text (e.g., `45.2 MB`)
- `metrics` (object, optional): free-form key/value pairs for quick stats
- `detailUrl` (string, optional): external dashboard or deep-link for details

### Minimal UI contract

Required (UI): `name`, `category`, `visibility`

Recommended: `tags`

Optional (new): `status`, `lastUpdated`, `dataSize`, `description`, `metrics`, `detailUrl`

## Example `module.json`

```json
{
  "name": "my-pipeline",
  "version": "0.1.0",
  "category": "ml-model",
  "visibility": "private",
  "tags": ["nlp", "demo"],
  "status": "healthy",
  "lastUpdated": "3m ago",
  "dataSize": "45.2 MB",
  "description": "My model or pipeline summary for the focused view.",
  "metrics": { "accuracy": "91.8%", "latency_ms": 32 },
  "detailUrl": "https://example.com/my-dashboard",
  "owner": "drbretto",
  "s3Prefix": "modules/my-pipeline/",
  "entry": "api",
  "apiBaseUrl": "https://api.example.com/Prod/modules/my-pipeline/"
}
```

## Central Registry (`registry/modules.json`)

- Array of module entries. The frontend consumes the minimal UI contract fields.
- Supported values:
  - `category`: `chart` | `simulation` | `ml-model` | `other` (more allowed; unknowns grouped under `other`)
  - `visibility`: `public` | `private`
  - `status`: `healthy` | `warning` | `error` | `unknown`
- For quick local testing, you can also place an equivalent file at `src/frontend/modules.json`.

### Example registry entry

```json
[
  {
    "name": "my-pipeline",
    "category": "ml-model",
    "visibility": "private",
    "tags": ["nlp", "demo"],
    "status": "healthy",
    "lastUpdated": "3m ago",
    "dataSize": "45.2 MB",
    "description": "My model or pipeline summary for the focused view.",
    "metrics": { "accuracy": "91.8%", "latency_ms": 32 },
    "detailUrl": "https://example.com/my-dashboard"
  }
]
```

## Notes

- Keep `visibility` accurate; the frontend uses it to show/hide modules.
- Backends should include a `GET /health` and `GET /status` where applicable.
