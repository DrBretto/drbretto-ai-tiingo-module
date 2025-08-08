import os
import json
import time
import logging
from datetime import datetime, timedelta, timezone
from typing import List, Optional, Dict, Any

import requests
import boto3
from botocore.exceptions import ClientError

from tickers_master import TICKERS

logger = logging.getLogger()
logger.setLevel(logging.INFO)

TIINGO_API_BASE = "https://api.tiingo.com/tiingo"
TIINGO_IEX_BASE = "https://api.tiingo.com/iex"

# Environment variables expected
ENVIRONMENT = os.environ.get("ENVIRONMENT", "dev")
MODULE_NAME = os.environ.get("MODULE_NAME", "tiingo-pipeline")
SHARED_DATA_BUCKET = os.environ.get("SHARED_DATA_BUCKET")
AWS_REGION = os.environ.get("AWS_REGION", "us-east-1")

s3_client = boto3.client("s3", region_name=AWS_REGION)
secrets_client = boto3.client("secretsmanager", region_name=AWS_REGION)

# Config
DEFAULT_INTERVAL = "15min"  # 15 minute bars
MAX_TICKERS_PER_HOUR = 50
DEFAULT_BACKFILL_START_DATE = os.environ.get(
    "BACKFILL_START_DATE", "2010-01-01"
)


def _get_secret_path() -> str:
    return f"/drbretto-ai/{ENVIRONMENT}/{MODULE_NAME}/secrets/tiingo_api_key"


def _get_tiingo_api_key() -> str:
    # Preferred: Secrets Manager; fallback: env var
    try:
        secret_id = _get_secret_path()
        resp = secrets_client.get_secret_value(SecretId=secret_id)
        secret_str = resp.get("SecretString")
        if secret_str:
            try:
                parsed = json.loads(secret_str)
                # support either raw string or JSON with key 'token'
                return (
                    parsed.get("token") or parsed.get("api_key") or secret_str
                )
            except json.JSONDecodeError:
                return secret_str
    except ClientError as e:
        logger.warning("SecretsManager get failed: %s", e)
    api_key = os.environ.get("TIINGO_API_KEY")
    if not api_key:
        raise RuntimeError(
            "Tiingo API key not found in Secrets Manager or TIINGO_API_KEY env"
        )
    return api_key


def _chunked(iterable: List[str], size: int) -> List[List[str]]:
    return [iterable[i : i + size] for i in range(0, len(iterable), size)]


def _build_s3_key_prefix(ticker: str) -> str:
    # raw tiingo minute bars
    return f"raw/tiingo/prices/{ticker.upper()}/"


def _put_json_s3(obj: Any, bucket: str, key: str) -> None:
    body = json.dumps(obj, separators=(",", ":")).encode("utf-8")
    s3_client.put_object(
        Bucket=bucket, Key=key, Body=body, ContentType="application/json"
    )


def _get_json_s3(bucket: str, key: str) -> Optional[Dict[str, Any]]:
    try:
        resp = s3_client.get_object(Bucket=bucket, Key=key)
        data = resp["Body"].read()
        return json.loads(data)
    except ClientError as e:
        if e.response["Error"].get("Code") in ("NoSuchKey", "404"):
            return None
        raise


def _put_csv_s3(csv_bytes: bytes, bucket: str, key: str) -> None:
    s3_client.put_object(
        Bucket=bucket, Key=key, Body=csv_bytes, ContentType="text/csv"
    )


def _call_tiingo_intraday(
    ticker: str, start: datetime, end: datetime, include_volume: bool = True
) -> List[Dict[str, Any]]:
    api_key = _get_tiingo_api_key()
    # Tiingo IEX intraday endpoint
    url = f"{TIINGO_IEX_BASE}/{ticker}/prices"
    params = {
        "startDate": start.strftime("%Y-%m-%d"),
        "endDate": end.strftime("%Y-%m-%d"),
        "resampleFreq": DEFAULT_INTERVAL,
        # include volume via columns
        "columns": "open,high,low,close,volume",
        "token": api_key,
    }
    resp = requests.get(url, params=params, timeout=30)
    if resp.status_code != 200:
        raise RuntimeError(f"Tiingo API error {resp.status_code}: {resp.text}")
    data = resp.json()
    if not isinstance(data, list):
        raise RuntimeError(f"Unexpected Tiingo response type: {type(data)}")
    return data


def _serialize_intraday_to_csv(rows: List[Dict[str, Any]]) -> bytes:
    headers = ["date", "open", "high", "low", "close", "volume"]
    lines = [",".join(headers)]
    for r in rows:
        date_str = r.get("date", "")
        open_v = r.get("open", "")
        high_v = r.get("high", "")
        low_v = r.get("low", "")
        close_v = r.get("close", "")
        volume_v = r.get("volume", "")
        lines.append(
            f"{date_str},{open_v},{high_v},{low_v},{close_v},{volume_v}"
        )
    return ("\n".join(lines) + "\n").encode("utf-8")


def _date_range_windows(
    start: datetime, end: datetime, months_per_window: int = 6
) -> List[Dict[str, datetime]]:
    windows: List[Dict[str, datetime]] = []
    cursor = start
    while cursor < end:
        win_end = min(end, cursor + timedelta(days=30 * months_per_window))
        windows.append({"start": cursor, "end": win_end})
        cursor = win_end
    return windows


def _s3_key_for_window(ticker: str, window_start: datetime) -> str:
    return (
        _build_s3_key_prefix(ticker)
        + f"year={window_start.year}/month={window_start.month:02d}/day={window_start.day:02d}/"
        + f"{ticker.upper()}_{DEFAULT_INTERVAL}_{window_start.strftime('%Y%m%d')}.csv"
    )


def _metadata_key() -> str:
    return f"modules/{MODULE_NAME}/metadata/tickers.json"


def _load_metadata() -> Dict[str, Any]:
    return _get_json_s3(SHARED_DATA_BUCKET, _metadata_key()) or {}


def _save_metadata(meta: Dict[str, Any]) -> None:
    _put_json_s3(meta, SHARED_DATA_BUCKET, _metadata_key())


def _get_tiingo_daily_metadata(ticker: str) -> Optional[Dict[str, Any]]:
    api_key = _get_tiingo_api_key()
    url = f"{TIINGO_API_BASE}/daily/{ticker}"
    params = {"token": api_key}
    resp = requests.get(url, params=params, timeout=15)
    if resp.status_code == 404:
        return None
    if resp.status_code != 200:
        raise RuntimeError(
            f"Tiingo meta error {resp.status_code}: {resp.text}"
        )
    return resp.json()


def _write_status(module: str, state: str, meta: Dict[str, Any]) -> None:
    status = {
        "updated_at": datetime.now(timezone.utc).isoformat(),
        "state": state,
        **meta,
    }
    key = f"modules/{module}/status/latest.json"
    _put_json_s3(status, SHARED_DATA_BUCKET, key)


def _merge_tickers_status_update(updates: Dict[str, Dict[str, Any]]) -> None:
    key = f"modules/{MODULE_NAME}/status/tickers.json"
    existing = _get_json_s3(SHARED_DATA_BUCKET, key) or {}
    for ticker, info in updates.items():
        prev = existing.get(ticker, {})
        # compute earliest_date as min of previous and current window start
        prev_earliest = prev.get("earliest_date")
        cur_earliest = info.get("earliest_date")
        if prev_earliest and cur_earliest:
            try:
                earliest = min(prev_earliest, cur_earliest)
            except Exception:
                earliest = cur_earliest
        else:
            earliest = prev_earliest or cur_earliest
        existing[ticker] = {
            **prev,
            **info,
            "earliest_date": earliest,
        }
    _put_json_s3(existing, SHARED_DATA_BUCKET, key)


def _load_backfill_state() -> Dict[str, Any]:
    key = f"modules/{MODULE_NAME}/backfill/state.json"
    state = _get_json_s3(SHARED_DATA_BUCKET, key)
    return state or {}


def _save_backfill_state(state: Dict[str, Any]) -> None:
    key = f"modules/{MODULE_NAME}/backfill/state.json"
    state = {**state, "updated_at": datetime.now(timezone.utc).isoformat()}
    _put_json_s3(state, SHARED_DATA_BUCKET, key)


def _process_tickers(
    tickers: List[str], start: datetime, end: datetime
) -> Dict[str, Any]:
    records_out = 0
    errors: Dict[str, str] = {}
    per_ticker: Dict[str, Dict[str, Any]] = {}
    api_calls = 0
    for ticker in tickers:
        try:
            rows = _call_tiingo_intraday(
                ticker, start, end, include_volume=True
            )
            api_calls += 1
            csv_bytes = _serialize_intraday_to_csv(rows)
            key = _s3_key_for_window(ticker, start)
            _put_csv_s3(csv_bytes, SHARED_DATA_BUCKET, key)
            records_out += len(rows)
            per_ticker[ticker] = {
                "status": "green" if len(rows) > 0 else "yellow",
                "last_window_start": start.date().isoformat(),
                "last_window_end": end.date().isoformat(),
                "rows": len(rows),
                "earliest_date": start.date().isoformat(),
            }
            logger.info(
                f"Wrote {len(rows)} rows for {ticker} to s3://{SHARED_DATA_BUCKET}/{key}"
            )
            time.sleep(0.2)
        except Exception as e:
            # Throttle if we hit rate limits
            msg = str(e)
            if "429" in msg or "rate" in msg.lower():
                logger.warning(
                    "Rate limit encountered; stopping early to respect hourly cap"
                )
                per_ticker[ticker] = {
                    "status": "yellow",
                    "last_window_start": start.date().isoformat(),
                    "last_window_end": end.date().isoformat(),
                    "rows": 0,
                    "error": "rate_limited",
                    "earliest_date": start.date().isoformat(),
                }
                break
            logger.exception("Error processing %s", ticker)
            errors[ticker] = msg
            per_ticker[ticker] = {
                "status": "red",
                "last_window_start": start.date().isoformat(),
                "last_window_end": end.date().isoformat(),
                "rows": 0,
                "error": msg,
                "earliest_date": start.date().isoformat(),
            }
    if per_ticker:
        _merge_tickers_status_update(per_ticker)
    return {
        "records_out": records_out,
        "errors": errors,
        "tickers": per_ticker,
    }


def run_daily_update(max_tickers: Optional[int] = None) -> Dict[str, Any]:
    end = datetime.now(timezone.utc)
    start = end - timedelta(days=1)
    tickers = TICKERS if max_tickers is None else TICKERS[:max_tickers]
    return _process_tickers(tickers, start, end)


def run_historical_backfill(
    start_date: str,
    end_date: Optional[str] = None,
    max_tickers_per_hour: int = MAX_TICKERS_PER_HOUR,
    months_per_batch: int = 6,
    batch_index: int = 0,
    process_all_batches: bool = False,
) -> Dict[str, Any]:
    start = datetime.strptime(start_date, "%Y-%m-%d").replace(
        tzinfo=timezone.utc
    )
    end = (
        datetime.strptime(end_date, "%Y-%m-%d").replace(tzinfo=timezone.utc)
        if end_date
        else datetime.now(timezone.utc)
    )

    # Load metadata to respect inception dates
    meta = _load_metadata()

    ticker_batches = _chunked(TICKERS, max_tickers_per_hour)
    summary: Dict[str, Any] = {"batches": []}

    start_batch = max(0, int(batch_index))
    for b_idx in range(start_batch, len(ticker_batches)):
        tickers = ticker_batches[b_idx]

        # Load window cursor from state; default to start
        state = _load_backfill_state()
        cursor_iso = state.get("window_start")
        window_start = (
            datetime.strptime(cursor_iso, "%Y-%m-%d").replace(
                tzinfo=timezone.utc
            )
            if cursor_iso
            else start
        )
        window_end = min(
            end, window_start + timedelta(days=30 * months_per_batch)
        )

        # Per-ticker adjust earliest window to their inception if known
        adjusted_tickers = []
        for t in tickers:
            tmeta = meta.get(t)
            adj_start = window_start
            if tmeta and tmeta.get("startDate"):
                try:
                    inception = datetime.strptime(
                        tmeta["startDate"], "%Y-%m-%d"
                    ).replace(tzinfo=timezone.utc)
                    if inception > adj_start:
                        adj_start = inception
                except Exception:
                    pass
            adjusted_tickers.append((t, adj_start))

        batch_meta = {
            "batch": b_idx + 1,
            "tickers": tickers,
            "window": {
                "start": window_start.date().isoformat(),
                "end": window_end.date().isoformat(),
            },
        }

        # Process only one 6-month window per invocation
        result = _process_tickers(
            [t for t, _ in adjusted_tickers], window_start, window_end
        )
        batch_meta.update(result)
        summary["batches"].append(batch_meta)

        # Advance and persist window cursor; stop when complete
        next_window_start = window_end
        if next_window_start >= end:
            # mark completion; do not advance further
            _save_backfill_state(
                {
                    **state,
                    "completed": True,
                    "window_start": end.date().isoformat(),
                    "batch_index": 0,
                }
            )
            break
        else:
            _save_backfill_state(
                {
                    **state,
                    "window_start": next_window_start.date().isoformat(),
                    "batch_index": (
                        b_idx + 1 if (b_idx + 1) < len(ticker_batches) else 0
                    ),
                }
            )

        if not process_all_batches:
            break
    return summary


def _latest_status_key() -> str:
    return f"modules/{MODULE_NAME}/status/latest.json"


def _get_latest_status() -> Optional[Dict[str, Any]]:
    return _get_json_s3(SHARED_DATA_BUCKET, _latest_status_key())


def _is_same_utc_hour(ts_iso: str, now: datetime) -> bool:
    try:
        dt = datetime.fromisoformat(ts_iso.replace("Z", "+00:00"))
        dt = dt.astimezone(timezone.utc)
        now = now.astimezone(timezone.utc)
        return (
            dt.year == now.year
            and dt.month == now.month
            and dt.day == now.day
            and dt.hour == now.hour
        )
    except Exception:
        return False


def handler(event: Dict[str, Any], context: Any) -> Dict[str, Any]:
    if not SHARED_DATA_BUCKET:
        raise RuntimeError("SHARED_DATA_BUCKET env var is required")

    # Lightweight HTTP passthrough for status endpoints
    if isinstance(event, dict) and (
        "httpMethod" in event
        or ("requestContext" in event and "http" in event["requestContext"])
    ):
        path = event.get("path", "/")
        try:
            if path.endswith("/status/latest") or path.endswith("/status"):
                key = f"modules/{MODULE_NAME}/status/latest.json"
                obj = _get_json_s3(SHARED_DATA_BUCKET, key) or {
                    "state": "unknown"
                }
                return {
                    "statusCode": 200,
                    "headers": {
                        "Content-Type": "application/json",
                        "Access-Control-Allow-Origin": "*",
                    },
                    "body": json.dumps(obj),
                }
            if path.endswith("/status/tickers") or path.endswith("/tickers"):
                key = f"modules/{MODULE_NAME}/status/tickers.json"
                obj = _get_json_s3(SHARED_DATA_BUCKET, key) or {}
                return {
                    "statusCode": 200,
                    "headers": {
                        "Content-Type": "application/json",
                        "Access-Control-Allow-Origin": "*",
                    },
                    "body": json.dumps(obj),
                }
            if path.endswith("/health"):
                return {
                    "statusCode": 200,
                    "headers": {
                        "Content-Type": "application/json",
                        "Access-Control-Allow-Origin": "*",
                    },
                    "body": json.dumps(
                        {
                            "name": MODULE_NAME,
                            "environment": ENVIRONMENT,
                            "status": "ok",
                        }
                    ),
                }
        except Exception as e:
            logger.exception("HTTP handler error")
            return {
                "statusCode": 500,
                "headers": {"Access-Control-Allow-Origin": "*"},
                "body": json.dumps({"error": str(e)}),
            }

    mode = (event or {}).get("mode", "daily")
    try:
        if mode == "warmup":
            # Fetch and cache metadata for all tickers (existence + inception)
            meta = _load_metadata()
            updated = 0
            for t in TICKERS:
                if t not in meta:
                    try:
                        info = _get_tiingo_daily_metadata(t)
                        if info:
                            meta[t] = {
                                "startDate": info.get("startDate"),
                                "exchange": info.get("exchangeCode"),
                            }
                        else:
                            meta[t] = {"missing": True}
                        updated += 1
                        time.sleep(0.2)
                    except Exception as e:
                        meta[t] = {"error": str(e)}
            if updated:
                _save_metadata(meta)
            return {
                "statusCode": 200,
                "body": json.dumps(
                    {"updated": updated, "meta_count": len(meta)}
                ),
            }
        if mode == "daily":
            max_tickers = (event or {}).get("max_tickers")
            result = run_daily_update(max_tickers=max_tickers)
            _write_status(MODULE_NAME, "ok", {"mode": mode, **result})
            return {
                "statusCode": 200,
                "body": json.dumps({"mode": mode, **result}),
            }
        elif mode == "backfill":
            params = (event or {}).get("params", {})
            start_date = params.get("start_date", DEFAULT_BACKFILL_START_DATE)
            end_date = params.get("end_date")
            mtph = params.get("max_tickers_per_hour", MAX_TICKERS_PER_HOUR)
            months_per_batch = params.get("months_per_batch", 6)

            # Skip this hour if a daily run already occurred this UTC hour
            latest = _get_latest_status() or {}
            if (
                latest.get("mode") == "daily"
                and latest.get("updated_at")
                and _is_same_utc_hour(
                    latest["updated_at"], datetime.now(timezone.utc)
                )
            ):
                _write_status(
                    MODULE_NAME,
                    "ok",
                    {
                        "mode": mode,
                        "skipped": True,
                        "reason": "daily_already_ran_this_hour",
                    },
                )
                return {
                    "statusCode": 200,
                    "body": json.dumps(
                        {
                            "mode": mode,
                            "skipped": True,
                            "reason": "daily_already_ran_this_hour",
                        }
                    ),
                }

            # Determine batch index using S3 state if not explicitly provided
            state = _load_backfill_state()
            if state.get("completed"):
                _write_status(
                    MODULE_NAME,
                    "ok",
                    {"mode": mode, "message": "backfill already complete"},
                )
                return {
                    "statusCode": 200,
                    "body": json.dumps(
                        {"mode": mode, "message": "backfill already complete"}
                    ),
                }
            if "batch_index" in params:
                batch_index = int(params["batch_index"])  # explicit control
            else:
                batch_index = int(state.get("batch_index", 0))

            result = run_historical_backfill(
                start_date=start_date,
                end_date=end_date,
                max_tickers_per_hour=mtph,
                months_per_batch=months_per_batch,
                batch_index=batch_index,
                process_all_batches=params.get("process_all_batches", False),
            )

            _write_status(
                MODULE_NAME,
                "ok",
                {"mode": mode, **result, "batch_index": batch_index},
            )
            return {
                "statusCode": 200,
                "body": json.dumps(
                    {"mode": mode, **result, "batch_index": batch_index}
                ),
            }
        else:
            raise ValueError(f"Unknown mode: {mode}")
    except Exception as e:
        logger.exception("Handler error")
        _write_status(MODULE_NAME, "error", {"mode": mode, "error": str(e)})
        return {"statusCode": 500, "body": json.dumps({"error": str(e)})}
