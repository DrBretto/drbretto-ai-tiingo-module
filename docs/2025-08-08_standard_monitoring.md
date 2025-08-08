# Monitoring & Metrics Standard

**Date:** 2025-08-08
**Author:** Roo
**Status:** In Progress

## Namespaces & Dimensions

- CloudWatch namespace: `drbretto-ai/${ENVIRONMENT}/${MODULE_NAME}`
- Common dimensions: `module`, `environment`

## Required Metrics

- General
  - `invocations_total`
  - `success_total`
  - `failure_total`
  - `duration_ms`
- Data Pipelines (add)
  - `records_in`
  - `records_out`
  - `bytes_in`
  - `bytes_out`
- APIs (add)
  - `requests_total`
  - `errors_4xx_total`
  - `errors_5xx_total`
  - `p95_latency_ms`

## Log Groups

- Lambda: `/aws/lambda/drbretto-ai-${MODULE_NAME}` (template default)
- Consider structured JSON logs for easier Logs Insights queries.

## Status Artifacts (optional but recommended)

- Publish a compact module status JSON for the frontend at:
  - `s3://drbretto-ai-[env]-datalake/modules/${MODULE_NAME}/status/latest.json`
- Suggested fields:
  - `updated_at`, `state`, `last_run_id`, `last_run_duration_ms`, `success_total`, `failure_total`

## Alarms (future)

- Create alarms on:
  - Consecutive failures
  - Elevated `p95_latency_ms`
  - Missing heartbeats (no `invocations_total` over window)

## Dashboards (future)

- CloudWatch Dashboard per module with key metrics and log query widgets.
