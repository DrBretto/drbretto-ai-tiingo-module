# Simulation Modules Standard

**Date:** 2025-08-08
**Author:** Roo
**Status:** In Progress

## Purpose

Guidelines for building simulation modules that are interactive, frugal, and consistent with the data lake.

## Recommended Libraries

- 2D (browser): `matter-js` (simple, stable, free)
- 2D alternative: `planck.js` (Box2D port; more physics fidelity)
- 3D (browser): `three.js` + `cannon-es` (good balance of ease and realism)
- Heavy/offline sims: run compute in Lambda (Python) and stream results to S3; render in frontend

Maxwell’s Demon example: 2D gas particles with elastic collisions → `matter-js` is sufficient.

## Architecture

- Frontend-only for lightweight demos; backend-only or hybrid for heavy compute.
- For reproducibility:
  - Store input parameters as JSON under `modules/[module]/simulations/run_id/params.json`
  - Store outputs (downsampled trajectories, aggregated metrics) under `.../results/`
  - Optional: binary snapshots (e.g., JSONL frames) under `.../frames/` with TTL

## S3 Layout (within datalake)

- `modules/[module-name]/simulations/`
  - `run_id=` UUID or timestamped folder
  - `params.json` (input)
  - `results/` (aggregates, e.g., Parquet/CSV/JSON)
  - `frames/` (optional animation frames)

## Metrics

- Core: `invocations_total`, `success_total`, `failure_total`, `duration_ms`
- Simulation-specific: `steps_total`, `entities_count`, `avg_energy`, `collisions_total`

## API Endpoints (optional)

- `POST /run` → start a sim with params (returns `run_id`)
- `GET /status?run_id=` → status and progress
- `GET /results?run_id=` → signed URLs or aggregated metrics

## Performance & Cost

- Prefer client-side rendering with downsampled data
- For heavy sims: chunk into steps; persist checkpoints to S3; use Step Functions for multi-step runs
