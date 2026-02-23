"""test_codex.py - Codexエージェント担当テスト"""

from pathlib import Path

ROOT = Path(__file__).parent.parent.parent.parent
AGENT_DIR = ROOT / "agents" / "codex"


def test_fix_script_exists():
    assert (AGENT_DIR / "scripts" / "fix.sh").exists()


def test_fix_script_sources_common():
    content = (AGENT_DIR / "scripts" / "fix.sh").read_text()
    assert "common.sh" in content
