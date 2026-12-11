#!/usr/bin/env python3
"""Validate the route rule: every Claude Code command carries route.md's copy."""

from __future__ import annotations

from pathlib import Path


ROOT = Path(__file__).resolve().parents[2]
SOURCE = "skills/workflow/route.md"
RULE = "## Pick the side first"
SIDE = "## Side by side"
PLACEHOLDER = "<command>"
PROBE = "_PROBE`"
WORKFLOW_READ = "Read and execute the first path that exists:"
REQUEST = "**$ARGUMENTS**"
WORKFLOW_ONLY = ["## Both sides", WORKFLOW_READ]
AFTER_RULE = {
    "craft": [SIDE, "## New app or shared contract", WORKFLOW_READ],
    "review": [SIDE, *WORKFLOW_ONLY],
    "test": [SIDE],
}
SIDE_MARKERS = (
    "is the recommended way to work",
    "Do it without being asked.",
    "Jobs that write the same file",
    "Two or more parts that together change more than about ten files run side by side.",
    "Do smaller work in order in this session, server first",
    "When the user asks for one way or the other, do that.",
    "propose a new one, named in full (`feature/…`, `refactor/…`, or `bugfix/…`)",
    "That answer covers every part.",
    "**Start one agent per part, all in the same message**",
    "the only files it may write",
    "commits nothing",
    "Merging and pushing stay the user's decision.",
    "If this session cannot start agents, do the parts in order.",
)


def read(path: str) -> str:
    return (ROOT / path).read_text(encoding="utf-8")


def section(path: str, heading: str) -> str:
    """The text under one level-two heading, up to the next one."""
    parts = f"\n{read(path)}".split(f"\n{heading}\n")
    if len(parts) != 2:
        raise AssertionError(f"{path} must have one '{heading}' section")
    return parts[1].split("\n## ", 1)[0].strip()


def check_rule(command: str) -> None:
    """The copy is exact, apart from the command's own name."""
    path = f"commands/{command}.md"
    if section(path, RULE) != section(SOURCE, RULE).replace(PLACEHOLDER, command):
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
    markers = [PROBE, RULE, *AFTER_RULE.get(command, WORKFLOW_ONLY), REQUEST]
    positions = [text.find(marker) for marker in markers]
    if -1 in positions or positions != sorted(positions):
        raise AssertionError(f"{path} must keep this order: {', '.join(markers)}")


def check_side_by_side(command: str) -> None:
    """The copy is exact below route.md's first line, which each command words itself."""
    path = f"commands/{command}.md"
    copy = section(SOURCE, SIDE).split("\n\n", 1)[1].replace(PLACEHOLDER, command)
    if copy not in section(path, SIDE):
        raise AssertionError(
            f"{path}: '{SIDE}' differs from {SOURCE}; copy it and write "
            f"{command} for {PLACEHOLDER}"
        )


def check_side_rule() -> None:
    """Recommended, one question, one writer per file, and no merge or push."""
    text = " ".join(section(SOURCE, SIDE).split())
    missing = [marker for marker in SIDE_MARKERS if marker not in text]
    if missing:
        raise AssertionError(f"{SOURCE}: '{SIDE}' missing: {', '.join(missing)}")


def main() -> None:
    commands = sorted(path.stem for path in (ROOT / "commands").glob("*.md"))
    if "test" not in commands:
        raise AssertionError("commands/test.md is missing")
    for command in commands:
        check_rule(command)
        check_order(command)
    check_side_rule()
    for command in AFTER_RULE:
        check_side_by_side(command)
    print(f"PASS route rule in {len(commands)} commands")


if __name__ == "__main__":
    main()
