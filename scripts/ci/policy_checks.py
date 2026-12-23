"""Shared helpers for the check-*.py policy checks."""

from __future__ import annotations

import json
from pathlib import Path


ROOT = Path(__file__).resolve().parents[2]


def read(path: str) -> str:
    return (ROOT / path).read_text(encoding="utf-8")


def flatten(text: str) -> str:
    """Collapse whitespace so a marker survives Markdown reflow.

    The checks describe sentences, not line layout. Matching raw text made them
    fail when an unrelated edit rewrapped a paragraph.
    """
    return " ".join(text.split())


def require(path: str, *markers: str) -> None:
    text = flatten(read(path))
    missing = [marker for marker in markers if flatten(marker) not in text]
    if missing:
        raise AssertionError(f"{path} missing: {', '.join(missing)}")


def forbid(path: str, *markers: str) -> None:
    text = flatten(read(path))
    present = [marker for marker in markers if flatten(marker) in text]
    if present:
        raise AssertionError(f"{path} must not claim: {', '.join(present)}")


def require_implemented(*policies: str) -> None:
    """Each policy says it is experimental and is registered as implemented.

    check-harness-packaging.py compares the whole registry with the files.
    """
    registry = json.loads(read("skills/stability.json"))
    for policy in policies:
        require(f"skills/{policy}", "Experimental")
        if policy not in registry["implemented"]:
            raise AssertionError(f"{policy} must be registered as implemented")


def require_load_order(command: str) -> None:
    """The skill-directory path comes first; the plugin root can need approval."""
    path = f"commands/{command}.md"
    text = read(path)
    first = text.find(f"~/.claude/skills/fuseforge/workflow/{command}.md")
    second = text.find("${CLAUDE_PLUGIN_ROOT}" + f"/skills/workflow/{command}.md")
    if first < 0 or second < 0 or first > second:
        raise AssertionError(f"{path} must prefer the skill-directory path")
