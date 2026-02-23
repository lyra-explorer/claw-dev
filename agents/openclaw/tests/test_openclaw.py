"""test_openclaw.py - OpenClawエージェント担当テスト"""

from pathlib import Path

ROOT = Path(__file__).parent.parent.parent.parent
AGENT_DIR = ROOT / "agents" / "openclaw"


def test_list_skills_script_exists():
    assert (AGENT_DIR / "scripts" / "list_skills.sh").exists()


def test_check_status_script_exists():
    assert (AGENT_DIR / "scripts" / "check_status.sh").exists()


def test_list_skills_sources_common():
    content = (AGENT_DIR / "scripts" / "list_skills.sh").read_text()
    assert "common.sh" in content
