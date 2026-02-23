#!/bin/bash
# common.sh - 共通ユーティリティ関数

# ログ関数
log_info()  { echo "=== [INFO] $* ==="; }
log_ok()    { echo "=== [OK] $* ==="; }
log_warn()  { echo "=== [WARN] $* ===" >&2; }
log_error() { echo "=== [ERROR] $* ===" >&2; }

# フレームワークルート（このファイルの2階層上）
CLAW_DEV_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CLAW_OUTPUT_DIR="$CLAW_DEV_ROOT/output"
CLAW_CONFIG="$CLAW_DEV_ROOT/config/framework.yaml"

# config.yaml から値取得（python3使用）
config_get() {
    local key="$1"
    python3 -c "
import yaml, sys
with open('$CLAW_CONFIG') as f:
    cfg = yaml.safe_load(f)
keys = '$key'.split('.')
val = cfg
for k in keys:
    val = val[k]
print(val)
" 2>/dev/null
}
