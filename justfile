# claw-dev justfile
# codex・claude・openclaw 3エージェント共通インターフェース

# デフォルト: タスク一覧
default:
    @just --list

# ============================================================
# 共通タスク
# ============================================================

# フレームワーク全テスト
test:
    @echo "=== [TEST] フレームワーク共通テスト ==="
    pytest tests/ -v

# CI: テスト + codex-test
ci: test codex-test

# output/ 以下をクリーン（.gitkeep残す）
clean:
    #!/bin/bash
    echo "=== [CLEAN] output/ をクリア ==="
    find output/ -type f ! -name '.gitkeep' -delete
    echo "=== [OK] クリーン完了 ==="

# ============================================================
# VCS (jj) 操作
# ============================================================

# jj status
status:
    jj status

# jj log
log:
    jj log

# jj diff
diff:
    jj diff

# 新Change作成
new msg="":
    jj new -m "{{msg}}"

# Change説明を更新
describe msg="":
    jj describe -m "{{msg}}"

# jj git push
push:
    jj git push

# jj git fetch
fetch:
    jj git fetch

# fetch + status
sync: fetch
    jj status

# ブックマーク作成
bookmark name="":
    jj bookmark create "{{name}}"

# ============================================================
# Codex専用
# ============================================================

# codex担当テスト
codex-test:
    @echo "=== [CODEX] テスト実行 ==="
    pytest agents/codex/tests/ -v

# 自動修正スクリプト
codex-fix:
    @echo "=== [CODEX] 自動修正 ==="
    bash agents/codex/scripts/fix.sh

# ハーネス: テスト→失敗時fix→リトライ (最大3回)
codex-harness:
    #!/bin/bash
    set -e
    MAX_RETRIES=3
    attempt=1

    while [ $attempt -le $MAX_RETRIES ]; do
        echo "=== [HARNESS] Attempt $attempt/$MAX_RETRIES ==="

        if pytest agents/codex/tests/ -v; then
            echo "=== [OK] テスト通過 ==="
            exit 0
        else
            echo "=== [FAIL] テスト失敗 (attempt $attempt/$MAX_RETRIES) ==="

            if [ $attempt -lt $MAX_RETRIES ]; then
                echo "=== [FIX] 自動修正を実行 ==="
                just codex-fix
            fi

            attempt=$((attempt + 1))
        fi
    done

    echo "=== [ERROR] $MAX_RETRIES 回試行後も失敗 ==="
    exit 1

# ============================================================
# Claude専用
# ============================================================

# リポジトリ評価スキャン
claude-scan:
    @echo "=== [CLAUDE] スキャン実行 ==="
    bash agents/claude/scripts/scan.sh

# レポート生成
claude-report:
    @echo "=== [CLAUDE] レポート生成 ==="
    python3 agents/claude/scripts/report.py

# scan + report
claude-all: claude-scan claude-report

# ============================================================
# OpenClaw専用
# ============================================================

# スキル一覧表示
openclaw-skills:
    @echo "=== [OPENCLAW] スキル一覧 ==="
    bash agents/openclaw/scripts/list_skills.sh

# openclaw.service 状態確認
openclaw-status:
    @echo "=== [OPENCLAW] サービス状態 ==="
    bash agents/openclaw/scripts/check_status.sh
