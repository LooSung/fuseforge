#!/usr/bin/env python3
"""Validate the route rule: every Claude Code command carries route.md's copy."""

from __future__ import annotations

import re
from pathlib import Path


ROOT = Path(__file__).resolve().parents[2]
SOURCE = "skills/workflow/route.md"
RULE = "## Pick the side first"
BOTH = "## Both sides"
PLACEHOLDER = "<command>"
PROBE = "_PROBE`"
WORKFLOW_READ = "Read and execute the first path that exists:"
REQUEST = "**$ARGUMENTS**"
BOTH_BULLET = re.compile(r"^- \*\*both\b.*\n(?:  .*\n)*", re.MULTILINE)


def read(path: str) -> str:
    return (ROOT / path).read_text(encoding="utf-8")


def section(path: str, heading: str) -> str:
    """The text under one level-two heading, up to the next one."""
    parts = f"\n{read(path)}".split(f"\n{heading}\n")
    if len(parts) != 2:
        raise AssertionError(f"{path} must have one '{heading}' section")
    return parts[1].split("\n## ", 1)[0].strip()


def rule(path: str) -> str:
    """The rule without its `both` bullet, which each command may word itself."""
    rest, count = BOTH_BULLET.subn("", section(path, RULE) + "\n")
    if count == 0:
        raise AssertionError(f"{path}: '{RULE}' has no **both** bullet")
    return rest


def check_rule(command: str) -> None:
    """The copy is exact, apart from the command's own name."""
    path = f"commands/{command}.md"
    if rule(path) != rule(SOURCE).replace(PLACEHOLDER, command):
        raise AssertionError(
            f"{path}: '{RULE}' differs from {SOURCE}; copy it and write "
            f"{command} for {PLACEHOLDER}"
        )
    if PLACEHOLDER in read(path):
        raise AssertionError(f"{path} still has {PLACEHOLDER}")


def check_order(command: str) -> None:
    """The side is picked after the probe and before any pack file is read."""
    path = f"commands/{command}.md"
    text = read(path)
    markers = [PROBE, RULE, BOTH, REQUEST]
    if command != "test":
        markers.insert(3, WORKFLOW_READ)
    positions = [text.find(marker) for marker in markers]
    if -1 in positions or positions != sorted(positions):
        raise AssertionError(f"{path} must keep this order: {', '.join(markers)}")


def main() -> None:
    commands = sorted(path.stem for path in (ROOT / "commands").glob("*.md"))
    if "test" not in commands:
        raise AssertionError("commands/test.md is missing")
    for command in commands:
        check_rule(command)
        check_order(command)
    print(f"PASS route rule in {len(commands)} commands")


if __name__ == "__main__":
    main()
