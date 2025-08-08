import React, { useEffect, useState } from "react";

export const DetailView = () => {
  const [tickers, setTickers] = useState<Record<string, any>>({});

  useEffect(() => {
    let cancelled = false;
    async function load() {
      try {
        const url = (process as any).env.REACT_APP_TICKERS_STATUS_URL || "";
        if (!url) return;
        const resp = await fetch(url, { cache: "no-store" });
        if (!resp.ok) throw new Error("tickers status fetch failed");
        const data = await resp.json();
        if (!cancelled) setTickers(data || {});
      } catch {
        if (!cancelled) setTickers({});
      }
    }
    load();
    return () => {
      cancelled = true;
    };
  }, []);

  const badgeColor: Record<string, string> = {
    green: "#16a34a",
    yellow: "#f59e0b",
    red: "#dc2626",
    unknown: "#6b7280",
  };

  const entries = Object.entries(tickers) as [string, any][];

  return (
    <div style={{ padding: 16 }}>
      <h2 style={{ marginBottom: 12 }}>Tiingo Pipeline — Tickers</h2>
      <div
        style={{
          display: "grid",
          gridTemplateColumns: "repeat(auto-fill, minmax(220px, 1fr))",
          gap: 12,
        }}
      >
        {entries.map(([symbol, info]) => {
          const status = (info?.status as string) || "unknown";
          const earliest = info?.earliest_date || "--";
          return (
            <div
              key={symbol}
              style={{
                border: "1px solid #e5e7eb",
                borderRadius: 8,
                padding: 10,
              }}
            >
              <div
                style={{
                  display: "flex",
                  alignItems: "center",
                  justifyContent: "space-between",
                }}
              >
                <strong>{symbol}</strong>
                <span
                  style={{
                    display: "inline-block",
                    width: 10,
                    height: 10,
                    borderRadius: 5,
                    background: badgeColor[status],
                  }}
                />
              </div>
              <div style={{ fontSize: 12, color: "#6b7280", marginTop: 6 }}>
                Earliest data: {earliest}
              </div>
              {info?.error ? (
                <div style={{ fontSize: 12, color: "#dc2626", marginTop: 6 }}>
                  Error: {info.error}
                </div>
              ) : null}
            </div>
          );
        })}
      </div>
    </div>
  );
};
