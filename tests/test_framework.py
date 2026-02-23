"""test_framework.py - フレームワーク共通テスト"""

import os
import stat
import subprocess
from pathlib import Path

import pytest

ROOT = Path(__file__).parent.parent


# ============================================================
# ディレクトリ構造
# ============================================================

class TestDirectoryStructure:
    def test_agents_dirs_exist(self):
        for agent in ["codex", "claude", "openclaw"]:
            assert (ROOT / "agents" / agent).is_dir(), f"agents/{agent} が存在しません"

    def test_scripts_dir_exists(self):
        assert (ROOT / "scripts").is_dir()

    def test_config_dir_exists(self):
        assert (ROOT / "config").is_dir()

    def test_output_dir_exists(self):
        assert (ROOT / "output").is_dir()

    def test_output_gitkeep(self):
        assert (ROOT / "output" / ".gitkeep").exists()


# ============================================================
# 設定ファイル
# ============================================================

class TestConfig:
    def test_framework_yaml_exists(self):
        assert (ROOT / "config" / "framework.yaml").exists()

    def test_framework_yaml_parseable(self):
        yaml = pytest.importorskip("yaml")
        cfg_path = ROOT / "config" / "framework.yaml"
        with open(cfg_path) as f:
            cfg = yaml.safe_load(f)
        assert "agents" in cfg
        assert "project" in cfg

    def test_agents_configured(self):
        yaml = pytest.importorskip("yaml")
        cfg_path = ROOT / "config" / "framework.yaml"
        with open(cfg_path) as f:
            cfg = yaml.safe_load(f)
        for agent in ["codex", "claude", "openclaw"]:
            assert agent in cfg["agents"], f"{agent} が framework.yaml に未定義"


# ============================================================
# スクリプト
# ============================================================

class TestScripts:
    SCRIPTS = [
        "scripts/common.sh",
        "agents/codex/scripts/fix.sh",
        "agents/claude/scripts/scan.sh",
        "agents/claude/scripts/report.py",
        "agents/openclaw/scripts/list_skills.sh",
        "agents/openclaw/scripts/check_status.sh",
    ]

    @pytest.mark.parametrize("script_path", SCRIPTS)
    def test_script_exists(self, script_path):
        assert (ROOT / script_path).exists(), f"{script_path} が存在しません"

    @pytest.mark.parametrize("script_path", SCRIPTS)
    def test_script_executable(self, script_path):
        path = ROOT / script_path
        assert path.exists()
        mode = path.stat().st_mode
        assert mode & stat.S_IXUSR, f"{script_path} に実行権限がありません"

    def test_common_sh_has_log_functions(self):
        content = (ROOT / "scripts" / "common.sh").read_text()
        for fn in ["log_info", "log_ok", "log_warn", "log_error"]:
            assert fn in content, f"common.sh に {fn} がありません"


# ============================================================
# justfile
# ============================================================

class TestJustfile:
    def test_justfile_exists(self):
        assert (ROOT / "justfile").exists()

    def test_justfile_has_required_tasks(self):
        content = (ROOT / "justfile").read_text()
        required = [
            "test:", "ci:", "clean:",
            "status:", "log:", "diff:", "push:", "fetch:", "sync:", "new ",
            "codex-test:", "codex-fix:", "codex-harness:",
            "claude-scan:", "claude-report:", "claude-all:",
            "openclaw-skills:", "openclaw-status:",
        ]
        for task in required:
            assert task in content, f"justfile に '{task}' タスクがありません"

    def test_just_list_runs(self):
        result = subprocess.run(
            ["just", "--list"],
            cwd=ROOT,
            capture_output=True, text=True
        )
        assert result.returncode == 0, f"just --list 失敗: {result.stderr}"


# ============================================================
# .gitignore
# ============================================================

class TestGitignore:
    def test_gitignore_exists(self):
        assert (ROOT / ".gitignore").exists()

    def test_gitignore_entries(self):
        content = (ROOT / ".gitignore").read_text()
        for entry in [".jj/", "output/", "__pycache__/"]:
            assert entry in content, f".gitignore に '{entry}' がありません"
