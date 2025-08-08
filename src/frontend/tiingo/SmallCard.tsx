import React, { useEffect, useState } from "react";

export const SmallCard = () => {
  const [status, setStatus] = useState<any>(null);
  const [color, setColor] = useState<"green" | "yellow" | "red" | "unknown">(
    "unknown",
  );

  const badgeColor: Record<string, string> = {
    green: "#16a34a",
    yellow: "#f59e0b",
    red: "#dc2626",
    unknown: "#6b7280",
  };

  useEffect(() => {
    let cancelled = false;
    async function load() {
      try {
        const url = (process as any).env.REACT_APP_STATUS_URL || "";
        if (!url) return;
        const resp = await fetch(url, { cache: "no-store" });
        if (!resp.ok) throw new Error("status fetch failed");
        const data = await resp.json();
        if (!cancelled) {
          setStatus(data);
          const hasErrors =
            data?.errors && Object.keys(data.errors || {}).length > 0;
          setColor(hasErrors ? "yellow" : "green");
        }
      } catch {
        if (!cancelled) {
          setColor("red");
        }
      }
    }
    load();
    return () => {
      cancelled = true;
    };
  }, []);

  const ts = status?.updated_at
    ? new Date(status.updated_at).toLocaleString()
    : "--";

  return (
    <div style={{ border: "1px solid #e5e7eb", padding: 12, borderRadius: 8 }}>
      <div
        style={{
          display: "flex",
          alignItems: "center",
          justifyContent: "space-between",
        }}
      >
        <strong>Tiingo Pipeline</strong>
        <span
          style={{
            display: "inline-block",
            width: 12,
            height: 12,
            borderRadius: 6,
            background: badgeColor[color],
          }}
        />
      </div>
      <div style={{ fontSize: 12, color: "#6b7280", marginTop: 6 }}>
        Last update: {ts}
      </div>
    </div>
  );
};
