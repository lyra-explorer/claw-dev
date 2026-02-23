#!/bin/bash
# scan.sh - リポジトリ評価スキャン（repo-scout連携）
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../../scripts/common.sh"

REPO_SCOUT_DIR="/home/claw/projects/claude/repo-scout"
SCAN_OUTPUT="$CLAW_OUTPUT_DIR/scan-$(date +%Y%m%d-%H%M%S).json"

log_info "Claude scan: repo-scout連携スキャン開始"

if [ ! -d "$REPO_SCOUT_DIR" ]; then
    log_warn "repo-scout が見つかりません: $REPO_SCOUT_DIR"
    log_info "スキップしてモックデータで続行します"
    echo '{"status": "skipped", "reason": "repo-scout not found"}' > "$SCAN_OUTPUT"
    exit 0
fi

log_info "repo-scout を実行中: $REPO_SCOUT_DIR"
cd "$REPO_SCOUT_DIR"

# repo-scout の just all を実行
if command -v just &>/dev/null; then
    just all 2>&1 | tee -a "$SCAN_OUTPUT" || {
        log_warn "repo-scout just all が失敗しました"
    }
else
    log_warn "just コマンドが見つかりません"
fi

log_ok "スキャン結果: $SCAN_OUTPUT"
