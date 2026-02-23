#!/bin/bash
# list_skills.sh - OpenClawスキル一覧表示
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../../scripts/common.sh"

SKILLS_DIR="${HOME}/.openclaw/workspace/skills"

log_info "OpenClaw スキル一覧"

if [ ! -d "$SKILLS_DIR" ]; then
    log_warn "スキルディレクトリが見つかりません: $SKILLS_DIR"
    # フォールバック: codex skills も確認
    ALT_DIR="${HOME}/.codex/skills"
    if [ -d "$ALT_DIR" ]; then
        log_info "codex skills を代替表示: $ALT_DIR"
        SKILLS_DIR="$ALT_DIR"
    else
        log_error "スキルディレクトリが存在しません"
        exit 1
    fi
fi

echo ""
echo "スキルディレクトリ: $SKILLS_DIR"
echo "---"

count=0
while IFS= read -r -d '' skill_dir; do
    skill_name="$(basename "$skill_dir")"
    skill_md="$skill_dir/SKILL.md"
    if [ -f "$skill_md" ]; then
        desc=$(grep -m1 "^description:" "$skill_md" 2>/dev/null | sed 's/^description: *//' || echo "")
        printf "  %-40s %s\n" "$skill_name" "${desc:0:60}"
    else
        printf "  %-40s (SKILL.md なし)\n" "$skill_name"
    fi
    count=$((count + 1))
done < <(find "$SKILLS_DIR" -maxdepth 1 -mindepth 1 -type d -print0 | sort -z)

echo "---"
log_ok "合計 $count スキル"
