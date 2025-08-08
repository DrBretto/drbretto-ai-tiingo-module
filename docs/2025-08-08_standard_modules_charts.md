# Chart Modules Standard

**Date:** 2025-08-08
**Author:** Roo
**Status:** In Progress

## Purpose

Consistent, low-friction chart modules for the main frontend.

## Library Pick

- Default: `Recharts` (React-friendly, solid defaults)
- Alternative for advanced viz: `Apache ECharts` (opt-in per module)

## Component Contract

- Wrap every chart in a `ChartCard` component exposing:
  - `title` (string)
  - `description` (string)
  - `data` (array<object>) or `dataUrl` (S3/Athena API)
  - `series` (array<{ key: string; label: string; type?: 'line'|'bar'|'area' }>)
  - `xKey` (string)
  - `yAxis` (optional config)
  - `refreshMs` (optional number)

## Data Contracts

- For lake-backed charts, use curated partitioned data:
  - `curated/[domain]/year=YYYY/month=MM/day=DD/*.parquet`
- If serving via API, paginate and return aggregated JSON; avoid mega payloads.

## Performance

- Downsample on the server for dense time series.
- Pre-aggregate to hourly/daily buckets in curated layer when possible.

## S3 Layout (module-owned)

- `modules/[module]/charts/` for saved views, presets, and small cached datasets.

## Access & Visibility

- Respect module `visibility` in registry; ChartCard should degrade gracefully if data is private.
