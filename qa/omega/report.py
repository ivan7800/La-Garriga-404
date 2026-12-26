"""Summarize measured warm runs only. Never infer physical GPU performance."""
from pathlib import Path
import json
from statistics import median

base = Path(__file__).parent
groups = {}
for name in ("before", "after"):
    runs = [json.loads((base / "bench" / f"{name}{i}.json").read_text()) for i in [1, 2, 3]]
    for r in runs:
        assert r["gpu"] == runs[0]["gpu"] and r["quality"] == 0 and r["short"]
        assert len(r["stages"]) == 5 and all(s["frames"] and s["seconds"] >= 6 for s in r["stages"])
    groups[name] = list(zip(*(r["stages"] for r in runs)))
print("| Tramo | FPS antes (rango) | FPS después (rango) | 1% low después | p95 ms después | p99 ms antes → después |")
print("|---|---|---|---|---|---|")
for a, b in zip(groups["before"], groups["after"]):
    def fps(rows):
        v = [s["avg_fps"] for s in rows]
        return f"{median(v):.2f} ({min(v):.2f}–{max(v):.2f})"
    def m(rows, k):
        return f"{median(s[k] for s in rows):.2f}"
    print(f"| {a[0]['stage']} | {fps(a)} | {fps(b)} | {m(b,'low_1')} | {m(b,'p95_ms')} | {m(a,'p99_ms')} → {m(b,'p99_ms')} |")
