# Module Manifest Schema

**Date:** 2025-08-08
**Author:** Roo
**Status:** In Progress

## Purpose

Defines the JSON schema for a module’s `module.json` and the central registry entry.

## Fields

- `name` (string, kebab-case): module identifier, e.g., `sentiment-analyzer`
- `version` (string, semver): `1.0.0`
- `category` (string): `simulation` | `chart` | `ml-model` | `other`
- `visibility` (string): `public` | `private`
- `description` (string): short summary
- `tags` (array<string>): e.g., `["nlp", "demo"]`
- `entry` (string): `component` | `route` | `api`
- `apiBaseUrl` (string, optional): base URL if `entry` involves backend APIs
- `route` (string, optional): route path if `entry=route`
- `componentBundleUrl` (string, optional): URL to load component bundle if `entry=component`
- `s3Prefix` (string, optional): default prefix in the lake, e.g., `modules/sentiment-analyzer/`
- `owner` (string, optional): who maintains it
- `capabilities` (array<string>, optional): e.g., `["monitoring","controls","scheduler"]`

## Example `module.json`

```json
{
  "name": "sentiment-analyzer",
  "version": "1.0.0",
  "category": "ml-model",
  "visibility": "private",
  "description": "Simple sentiment analysis demo",
  "tags": ["nlp", "demo"],
  "entry": "api",
  "apiBaseUrl": "https://abc123.execute-api.us-east-1.amazonaws.com/Prod/modules/sentiment-analyzer/",
  "s3Prefix": "modules/sentiment-analyzer/",
  "owner": "drbretto",
  "capabilities": ["monitoring", "controls"]
}
```

## Central Registry (`registry/modules.json`)

- Array of module entries (same fields as above).
- The frontend reads this file, filters by `visibility`, and renders modules accordingly.

## Notes

- Keep `visibility` accurate; the frontend uses it to show/hide modules.
- Backends should include a `GET /health` and `GET /status` where applicable.
