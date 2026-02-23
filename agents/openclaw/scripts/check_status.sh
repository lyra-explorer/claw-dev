#!/bin/bash
# check_status.sh - openclaw.service 状態確認
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../../scripts/common.sh"

SERVICE="openclaw.service"

log_info "OpenClaw サービス状態確認: $SERVICE"

if ! command -v systemctl &>/dev/null; then
    log_warn "systemctl が見つかりません（非systemd環境）"
    exit 0
fi

echo ""
systemctl --user status "$SERVICE" --no-pager 2>&1 || {
    STATUS=$?
    if [ $STATUS -eq 3 ]; then
        log_warn "$SERVICE は停止中です"
    elif [ $STATUS -eq 4 ]; then
        log_warn "$SERVICE が見つかりません（未インストール）"
    else
        log_error "$SERVICE の状態取得に失敗しました (exit=$STATUS)"
    fi
}

echo ""
log_info "関連ログ（直近10行）"
journalctl --user -u "$SERVICE" -n 10 --no-pager 2>/dev/null || \
    log_warn "ジャーナルログが取得できません"
