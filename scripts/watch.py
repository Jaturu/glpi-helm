#!/usr/bin/env python3
"""Move the image recipe to GLPI's newest release, with fresh build pins.

Edits image/VERSION, image/glpi.yaml and compose/ in place and writes the pull
request text. Nothing changes while the newest release is the current one,
unless --pins asks for the newest build packages alone.
"""

from __future__ import annotations

import argparse
import io
import json
import re
import subprocess
import sys
import tarfile
import urllib.request
from pathlib import Path

RELEASES = "repos/glpi-project/glpi/releases?per_page=50"
WOLFI = "https://packages.wolfi.dev/os"
ARCHES = ("x86_64", "aarch64")


def numbers(version: str) -> tuple[int, ...]:
    return tuple(int(n) for n in re.findall(r"\d+", version))


def newest_release(releases: list[dict]) -> tuple[str, str, str]:
    """Version, archive SHA-256 and date of the highest final release."""
    final = [
        r for r in releases
        if not r["draft"] and not r["prerelease"] and re.fullmatch(r"\d+\.\d+\.\d+", r["tag_name"])
    ]
    release = max(final, key=lambda r: numbers(r["tag_name"]))
    version = release["tag_name"]
    for asset in release["assets"]:
        digest = re.fullmatch(r"sha256:([0-9a-f]{64})", asset.get("digest") or "")
        if asset["name"] == f"glpi-{version}.tgz" and digest:
            return version, digest.group(1), release["published_at"][:10]
    raise ValueError(f"release {version} has no glpi-{version}.tgz with a SHA-256")


def parse_index(text: str) -> dict[str, set[str]]:
    """Every version of every package in an APKINDEX."""
    versions: dict[str, set[str]] = {}
    for block in text.split("\n\n"):
        fields = dict(line.split(":", 1) for line in block.splitlines() if ":" in line)
        if "P" in fields and "V" in fields:
            versions.setdefault(fields["P"], set()).add(fields["V"])
    return versions


def newest_package(name: str, indexes: list[dict[str, set[str]]]) -> str | None:
    """The newest version that every architecture has."""
    common = set.intersection(*(index.get(name, set()) for index in indexes))
    return max(common, key=numbers, default=None)


def replace_one(pattern: str, value: str, text: str) -> str:
    new, count = re.subn(pattern, lambda m: m.group(1) + value, text, flags=re.M)
    if count != 1:
        raise ValueError(f"expected one match for {pattern!r}, found {count}")
    return new


def update_release(recipe: str, sha256: str, released: str) -> str:
    recipe = replace_one(r"^(  sha256: )[0-9a-f]{64}$", sha256, recipe)
    return replace_one(r'^(  released: )"[^"]+"$', f'"{released}"', recipe)


def update_pins(recipe: str, indexes: list[dict[str, set[str]]]) -> str:
    def bump(match: re.Match) -> str:
        return f"{match.group(1)}={newest_package(match.group(2), indexes) or match.group(3)}"

    return re.sub(r"^(      - ([a-z0-9-]+))=(\d\S*)$", bump, recipe, flags=re.M)


def fetch_releases() -> list[dict]:
    return json.loads(subprocess.run(["gh", "api", RELEASES], check=True, capture_output=True, text=True).stdout)


def fetch_index(arch: str) -> dict[str, set[str]]:
    with urllib.request.urlopen(f"{WOLFI}/{arch}/APKINDEX.tar.gz", timeout=120) as response:
        data = response.read()
    with tarfile.open(fileobj=io.BytesIO(data)) as tar:
        return parse_index(tar.extractfile("APKINDEX").read().decode())


def summary(old: str, new: str, sha256: str) -> str:
    if new == old:
        return "# Newest Wolfi build packages\n\nUpdates the packages the apk is built with.\n"
    return "\n".join([
        f"# GLPI {new}",
        "",
        f"Moves the image from {old} to {new} and updates the pinned build packages. "
        "Merging this publishes the image.",
        "",
        f"Archive SHA-256: `{sha256}`",
        "",
        f"Before merging, read the [release notes](https://github.com/glpi-project/glpi/releases/tag/{new}) "
        "for changed requirements. The PHP version and extensions in `image/glpi.yaml` are not updated here.",
        "",
        "The chart keeps deploying its own version until `appVersion` is changed.",
    ]) + "\n"


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--pins", action="store_true", help="Update the build packages without a new release.")
    parser.add_argument("--summary", type=Path, help="Write the pull request text here instead of printing it.")
    args = parser.parse_args(argv)

    version_file, recipe_file = Path("image/VERSION"), Path("image/glpi.yaml")
    old = new = version_file.read_text().strip()
    recipe = recipe_file.read_text()
    tag, sha256, released = newest_release(fetch_releases())
    if numbers(tag) > numbers(old):
        new = tag
        recipe = update_release(recipe, sha256, released)
        version_file.write_text(new + "\n")
        compose = Path("compose/docker-compose.yaml")
        compose.write_text(compose.read_text().replace(f"jaturu/glpi:{old}", f"jaturu/glpi:{new}"))
    elif not args.pins:
        print(f"{old} is the newest release")
        return 0

    recipe_file.write_text(update_pins(recipe, [fetch_index(arch) for arch in ARCHES]))
    text = summary(old, new, sha256)
    if args.summary:
        args.summary.write_text(text)
    else:
        print(text, end="")
    return 0


if __name__ == "__main__":
    sys.exit(main())
