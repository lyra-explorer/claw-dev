#!/usr/bin/env python3
"""report.py - claw-devフレームワーク状態レポート生成"""

import os
import sys
import json
import datetime
from pathlib import Path

try:
    import yaml
    HAS_YAML = True
except ImportError:
    HAS_YAML = False

ROOT = Path(__file__).parent.parent.parent.parent
OUTPUT_DIR = ROOT / "output"
CONFIG_FILE = ROOT / "config" / "framework.yaml"


def load_config():
    if not HAS_YAML or not CONFIG_FILE.exists():
        return {}
    with open(CONFIG_FILE) as f:
        return yaml.safe_load(f) or {}


def collect_scan_results():
    scans = sorted(OUTPUT_DIR.glob("scan-*.json"), reverse=True)
    if not scans:
        return {"status": "no_scans"}
    latest = scans[0]
    try:
        with open(latest) as f:
            return {"file": str(latest.name), "data": json.load(f)}
    except Exception:
        return {"file": str(latest.name), "data": None}


def report():
    cfg = load_config()
    scan = collect_scan_results()
    now = datetime.datetime.now().isoformat(timespec="seconds")

    report_data = {
        "generated_at": now,
        "framework": cfg.get("project", {}),
        "agents": list(cfg.get("agents", {}).keys()),
        "latest_scan": scan,
    }

    report_path = OUTPUT_DIR / f"report-{datetime.datetime.now().strftime('%Y%m%d-%H%M%S')}.json"
    OUTPUT_DIR.mkdir(exist_ok=True)
    with open(report_path, "w") as f:
        json.dump(report_data, f, indent=2, ensure_ascii=False)

    print(f"=== [OK] レポート生成完了: {report_path} ===")

    # サマリー表示
    print(f"\n--- claw-dev フレームワーク状態レポート ({now}) ---")
    print(f"プロジェクト : {cfg.get('project', {}).get('name', 'unknown')}")
    print(f"エージェント : {', '.join(report_data['agents'])}")
    print(f"最新スキャン : {scan.get('file', 'なし')}")
    print("---")

    return str(report_path)


if __name__ == "__main__":
    try:
        report()
    except Exception as e:
        print(f"=== [ERROR] レポート生成失敗: {e} ===", file=sys.stderr)
        sys.exit(1)
