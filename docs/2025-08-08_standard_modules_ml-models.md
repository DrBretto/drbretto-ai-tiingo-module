# ML Model Modules Standard

**Date:** 2025-08-08
**Author:** Roo
**Status:** In Progress

## Purpose

Ensure ML modules are modular, observable, and frugal by default.

## Packaging & Inference

- Small models: Python Lambda (e.g., scikit-learn, simple numpy logic)
- JS/browser: TF.js or ONNX Runtime Web (where feasible)
- Larger models: Lambda container image; consider CPU-only to control cost
- Artifacts path: `modules/[module]/models/version=X.Y.Z/` (store model files and a `model.json`)

## APIs

- `POST /predict` — accepts JSON schema-defined input; returns prediction + metadata
- `GET /health` — readiness check
- `GET /status` — recent metrics snapshot

## Datasets & Features

- Raw → `raw/` ; curated features → `curated/features/[feature-set]/year=...`
- Document feature schemas; version feature sets with `version=` folder or in schema file.

## Metrics (minimum)

- `requests_total`, `success_total`, `failure_total`
- `latency_ms` (p50, p95)
- `input_size_bytes`, `output_size_bytes`
- If classification: accuracy-like counters over canary set (optional, offline)

## A/B & Versioning

- `current_version` in SSM: `/drbretto-ai/${ENV}/${MODULE}/config/current_model_version`
- Keep previous N versions in `models/`; allow quick rollback by config flip

## Monitoring

- Emit metrics per the Monitoring Standard
- Write status JSON at `modules/[module]/status/latest.json`

## Cost Controls

- Batch or throttle expensive pre/post-processing
- Cache intermediate computations in `modules/[module]/cache/` with TTL

## Security

- Never log PII; redact inputs in logs
- Fetch secrets (API keys, etc.) from Secrets Manager on init
