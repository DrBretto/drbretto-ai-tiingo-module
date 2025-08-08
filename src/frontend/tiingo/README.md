# Tiingo Frontend Components

- Small view: `SmallCard.tsx` reads overall status JSON from `REACT_APP_STATUS_URL` (e.g., `https://s3.amazonaws.com/drbretto-ai-dev-datalake/modules/tiingo-pipeline/status/latest.json`).
- Detail view: `DetailView.tsx` reads per-ticker status JSON from `REACT_APP_TICKERS_STATUS_URL` (e.g., `https://s3.amazonaws.com/drbretto-ai-dev-datalake/modules/tiingo-pipeline/status/tickers.json`).

Notes:

- If the bucket is private, proxy these endpoints via API Gateway or signed URLs.
- The Lambda updates `latest.json` each run and merges per-ticker info into `tickers.json` during daily/backfill windows.
