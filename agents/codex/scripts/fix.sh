#!/bin/bash
# fix.sh - Codexテスト失敗時の自動修正スクリプト
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../../scripts/common.sh"

log_info "Codex fix: 自動修正を開始"

# テスト失敗ログを output/ に保存
FAIL_LOG="$CLAW_OUTPUT_DIR/codex-fix-$(date +%Y%m%d-%H%M%S).log"

# pytestを詳細モードで再実行してログ収集
log_info "テスト失敗詳細を収集中..."
pytest "$CLAW_DEV_ROOT/agents/codex/tests/" -v 2>&1 | tee "$FAIL_LOG" || true

log_warn "修正ログ: $FAIL_LOG"
log_info "Codex fix: 完了（手動確認が必要な場合はログを参照）"
