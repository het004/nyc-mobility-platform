import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

EXPECTED_DIRS = [
    "docs/adr",
    "docs/data_contracts",
    "docs/runbook",
    "infra/aws",
    "infra/databricks",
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


def test_aws_policy_templates_are_valid_json():
    for path in (ROOT / "infra/aws/policies").glob("*.json"):
        json.loads(path.read_text())
