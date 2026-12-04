import shutil
from pathlib import Path

import pytest

REPO = Path(__file__).resolve().parents[2]
INTEGRATION = REPO / "integration_tests"


@pytest.fixture
def project(tmp_path: Path) -> Path:
    """A copy of the integration project's config and synthetic view exports."""
    shutil.copytree(INTEGRATION / "config", tmp_path / "config")
    shutil.copytree(INTEGRATION / "synthetic_views", tmp_path / "views")
    return tmp_path


def edit_csv(path: Path, old: str, new: str) -> None:
    text = path.read_text(encoding="utf-8")
    assert old in text, f"{old!r} not in {path}"
    path.write_text(text.replace(old, new), encoding="utf-8", newline="")
