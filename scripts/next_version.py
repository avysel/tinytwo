#!/usr/bin/env python3
"""Compute the next TinyTwo semver from conventional commits."""

from __future__ import annotations

import argparse
import os
import re
import subprocess
import sys
from pathlib import Path

HEADER = re.compile(
    r"^(?P<type>feat|fix|docs|chore|ci|refactor|perf|test|build|style)"
    r"(?:\([^)]+\))?"
    r"(?P<breaking>!)?"
    r":\s+(?P<subject>.+)$"
)
BREAKING_FOOTER = re.compile(r"^BREAKING CHANGE:\s*(?P<text>.+)$", re.M)
INITIAL_VERSION = "1.0.0"


def git(*args: str) -> str:
    return subprocess.check_output(["git", *args], text=True).strip()


def latest_tag() -> str | None:
    tags = git("tag", "--list", "v*", "--sort=-v:refname").splitlines()
    for tag in tags:
        if re.fullmatch(r"v\d+\.\d+\.\d+", tag):
            return tag
    return None


def commits_since(tag: str | None) -> list[tuple[str, str]]:
    spec = f"{tag}..HEAD" if tag else "HEAD"
    raw = git("log", spec, "--format=%H%x1f%B%x1e")
    commits: list[tuple[str, str]] = []
    for block in raw.split("\x1e"):
        block = block.strip()
        if not block:
            continue
        sha, body = block.split("\x1f", 1)
        commits.append((sha.strip(), body.strip()))
    return commits


def bump_kind(commits: list[tuple[str, str]]) -> str | None:
    kind = None
    for _, body in commits:
        header = body.splitlines()[0] if body else ""
        match = HEADER.match(header)
        if not match:
            continue
        if match.group("breaking") or BREAKING_FOOTER.search(body):
            return "major"
        if match.group("type") == "feat":
            kind = "minor"
        elif match.group("type") == "fix" and kind is None:
            kind = "patch"
    return kind


def parse_version(tag: str) -> tuple[int, int, int]:
    major, minor, patch = tag.removeprefix("v").split(".")
    return int(major), int(minor), int(patch)


def next_version(current: str, kind: str) -> str:
    major, minor, patch = parse_version(current)
    if kind == "major":
        return f"{major + 1}.0.0"
    if kind == "minor":
        return f"{major}.{minor + 1}.0"
    return f"{major}.{minor}.{patch + 1}"


def changelog(version: str, commits: list[tuple[str, str]]) -> str:
    groups = {"Breaking": [], "Features": [], "Fixes": [], "Other": []}
    for sha, body in commits:
        header = body.splitlines()[0] if body else ""
        match = HEADER.match(header)
        short = sha[:7]
        if not match:
            groups["Other"].append(f"- {header} ({short})")
            continue
        line = f"- {match.group('subject')} ({short})"
        if match.group("breaking") or BREAKING_FOOTER.search(body):
            groups["Breaking"].append(line)
        elif match.group("type") == "feat":
            groups["Features"].append(line)
        elif match.group("type") == "fix":
            groups["Fixes"].append(line)
        else:
            groups["Other"].append(line)

    lines = [f"## {version}", ""]
    for title, items in groups.items():
        if not items:
            continue
        lines.append(f"### {title}")
        lines.extend(items)
        lines.append("")
    if len(lines) == 2:
        lines.append("No conventional commits.")
        lines.append("")
    return "\n".join(lines)


def write_output(path: Path | None, values: dict[str, str]) -> None:
    text = "".join(f"{key}={value}\n" for key, value in values.items())
    if path:
        with path.open("a", encoding="utf-8") as handle:
            handle.write(text)
    else:
        sys.stdout.write(text)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--changelog", type=Path)
    parser.add_argument("--github-output", type=Path)
    args = parser.parse_args()

    tag = latest_tag()
    commits = commits_since(tag)

    if tag is None:
        version = INITIAL_VERSION
        skip = False
        reason = "first release"
    else:
        kind = bump_kind(commits)
        if kind is None:
            version = tag.removeprefix("v")
            skip = True
            reason = "no feat, fix, or breaking commit"
        else:
            version = next_version(tag, kind)
            skip = False
            reason = kind

    notes = changelog(version, commits)
    if args.changelog:
        args.changelog.write_text(notes, encoding="utf-8")

    output = Path(args.github_output) if args.github_output else None
    if output is None and os.environ.get("GITHUB_OUTPUT"):
        output = Path(os.environ["GITHUB_OUTPUT"])

    write_output(
        output,
        {
            "skip": "true" if skip else "false",
            "version": version,
            "tag": f"v{version}",
            "reason": reason,
        },
    )
    if args.changelog is None and output is not None:
        sys.stdout.write(notes)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
