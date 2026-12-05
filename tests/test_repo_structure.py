from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

EXPECTED_DIRS = [
    "docs/adr",
    "docs/data_contracts",
    "docs/runbook",
    "infra/terraform",
    "ingestion",
    "replay_service",
    "pipelines/bronze",
    "pipelines/silver",
    "pipelines/gold",
    "pipelines/quality",
    "ml",
    "api",
    "copilot",
    "dashboards",
    ".github/workflows",
]


def test_expected_directories_exist():
    missing = [d for d in EXPECTED_DIRS if not (ROOT / d).is_dir()]
    assert not missing, f"Missing directories: {missing}"
