"""Reusable Zero-Token Worker job to audit and package a clean GitHub Pages Web build.

Usage with zero-token-worker:
  1. Copy this file to .ztw/jobs/web-dist-<timestamp>.py
  2. Run: python -X utf8 "<ztw-skill>/scripts/ztw.py" run .ztw/jobs/web-dist-<timestamp>.py
"""
from pathlib import Path

TASK_ID = "sekala-web-dist-audit"

REQUIRED_WEB_FILES = (
    "index.html",
    "index.js",
    "index.pck",
    "index.wasm",
    "index.audio.worklet.js",
    "index.audio.position.worklet.js",
    "index.icon.png",
    "index.png",
    "index.apple-touch-icon.png",
)

BLOCKED_SUFFIXES = (".import", ".uid", ".gd", ".tscn", ".tres", ".gdshader", ".godot", ".cfg")


def analyze(root):
    web_dir = root / "Nogle" / "Arcade-Game-Sekala-" / "build" / "web"
    if not web_dir.exists():
        return {"ok": False, "error": "build/web does not exist"}

    keep = []
    drop = []
    missing = []

    present = {p.name: p for p in web_dir.iterdir() if p.is_file()}
    for name in REQUIRED_WEB_FILES:
        if name in present:
            keep.append({"name": name, "bytes": present[name].stat().st_size})
        else:
            missing.append(name)

    for p in sorted(web_dir.rglob("*")):
        rel = str(p.relative_to(web_dir)).replace("\\", "/")
        if p.is_file() and p.name not in REQUIRED_WEB_FILES:
            drop.append(rel)
        elif p.is_file() and p.suffix.lower() in BLOCKED_SUFFIXES:
            drop.append(rel)

    total_mb = round(sum(item["bytes"] for item in keep) / (1024 * 1024), 2)
    return {
        "ok": len(missing) == 0,
        "keep_count": len(keep),
        "drop_count": len(drop),
        "missing": missing,
        "drop": drop,
        "total_mb": total_mb,
        "keep": keep,
    }
