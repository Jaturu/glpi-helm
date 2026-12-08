from pathlib import Path

import pytest

from scripts.watch import (
    newest_package,
    newest_release,
    parse_index,
    summary,
    update_pins,
    update_release,
)

INDEX = {"busybox": {"1.38.0-r4", "1.38.0-r10"}}


def _release(version, digest="sha256:" + "a" * 64, **changes):
    asset = {"name": f"glpi-{version}.tgz", "digest": digest}
    return {
        "tag_name": version, "draft": False, "prerelease": False,
        "published_at": "2026-12-02T10:55:34Z", "assets": [asset], **changes,
    }


def test_newest_release_is_the_highest_version_not_the_latest_date():
    releases = [
        _release("11.0.14", published_at="2027-01-05T00:00:00Z"),
        _release("12.0.10"),
        _release("12.0.9"),
        _release("13.0.0-rc1"),
        _release("13.0.0", prerelease=True),
        _release("13.0.1", draft=True),
    ]
    assert newest_release(releases) == ("12.0.10", "a" * 64, "2026-12-02")


@pytest.mark.parametrize("release", [_release("12.0.4", digest=None), _release("12.0.4", assets=[])])
def test_a_release_without_a_checksum_fails(release):
    with pytest.raises(ValueError, match=r"12\.0\.4"):
        newest_release([release])


def test_parse_index_keeps_every_version():
    text = "P:git\nV:2.56.1-r4\n\nP:git\nV:2.56.1-r10\n\nP:wget\nV:1.25.0-r21\n"
    assert parse_index(text) == {"git": {"2.56.1-r4", "2.56.1-r10"}, "wget": {"1.25.0-r21"}}


def test_newest_package_needs_every_architecture():
    assert newest_package("busybox", [INDEX, INDEX]) == "1.38.0-r10"
    assert newest_package("busybox", [INDEX, {"busybox": {"1.38.0-r4"}}]) == "1.38.0-r4"
    assert newest_package("busybox", [INDEX, {}]) is None


def test_updates_change_only_their_lines_in_the_real_recipe():
    recipe = Path("image/glpi.yaml").read_text()
    out = update_release(update_pins(recipe, [INDEX, INDEX]), "b" * 64, "2027-01-05")
    changed = [new for old, new in zip(recipe.splitlines(), out.splitlines(), strict=True) if old != new]
    assert changed == [f"  sha256: {'b' * 64}", '  released: "2027-01-05"', "      - busybox=1.38.0-r10"]


def test_summary_names_the_release_and_its_checksum():
    text = summary("12.0.3", "12.0.4", "b" * 64)
    assert text.startswith("# GLPI 12.0.4\n\n")
    assert "b" * 64 in text
    assert summary("12.0.3", "12.0.3", "b" * 64).startswith("# Newest Wolfi build packages\n")
