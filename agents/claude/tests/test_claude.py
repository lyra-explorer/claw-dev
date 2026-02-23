"""test_claude.py - Claudeエージェント担当テスト"""

from pathlib import Path

ROOT = Path(__file__).parent.parent.parent.parent
AGENT_DIR = ROOT / "agents" / "claude"


def test_scan_script_exists():
    assert (AGENT_DIR / "scripts" / "scan.sh").exists()


def test_report_script_exists():
    assert (AGENT_DIR / "scripts" / "report.py").exists()


def test_report_py_has_main():
    content = (AGENT_DIR / "scripts" / "report.py").read_text()
    assert '__main__' in content
