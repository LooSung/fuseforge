#!/usr/bin/env python3
"""Validate the FuseForge Audit workflow: no side, no stop, instruction files only."""

from __future__ import annotations

import json
from pathlib import Path


ROOT = Path(__file__).resolve().parents[2]
POLICY = "skills/workflow/audit.md"
COMMAND = "commands/audit.md"


def read(path: str) -> str:
    return (ROOT / path).read_text(encoding="utf-8")


def flatten(text: str) -> str:
    return " ".join(text.split())


def require(path: str, *markers: str) -> None:
    text = flatten(read(path))
    missing = [marker for marker in markers if flatten(marker) not in text]
    if missing:
        raise AssertionError(f"{path} missing: {', '.join(missing)}")


def check_status() -> None:
    require(POLICY, "Status: **Experimental**.")
    registry = json.loads(read("skills/stability.json"))
    if "workflow/audit.md" not in registry["implemented"]:
        raise AssertionError("workflow/audit.md must be registered as implemented")


def check_scope() -> None:
    """Any repository, no side, and no write outside the instruction files' reach."""
    require(
        POLICY,
        "The only writes are those files, the docs or templates their text moves to, and other files the change makes wrong.",
        "Never change application source, tests, or tool settings.",
        "Use in any repository, with or without a frontend or a backend.",
        "This workflow has no side, no selection gate, and no specialist",
        "A question about the instruction files that asks for no edit stays Consult.",
        "With several repositories in one workspace, audit each on its own",
        "Never cut a rule to reach a number.",
    )


def check_no_stop() -> None:
    """Every verified change is applied; the only question is the branch."""
    require(
        POLICY,
        "Do not stop to ask which items to apply: apply every change you verified, and apply judgment calls when the rule is preserved.",
        "Report in the user's language.",
        "On `main`, `develop`, or the default branch, ask once",
        "and who creates it.",
        "Skip it without Git, when the request already named the branch, or when the repository's instructions turn the branch check off.",
    )


def check_method() -> None:
    """Map first, then the five kinds of change, then the rules for making them."""
    text = flatten(read(POLICY))
    order = [
        text.find("## Step 0: map the setup before changing anything"),
        text.find("## What to change"),
        text.find("## How to change it"),
        text.find("## Commits and delivery"),
        text.find("## Do not touch"),
        text.find("## Report"),
    ]
    if -1 in order or order != sorted(order):
        raise AssertionError(f"{POLICY} must map, then change, then commit, then report")
    require(
        POLICY,
        "Follow imports; an imported file costs the same as inline text.",
        "If you cannot tell, assume shared.",
        "What can verify a claim:",
        "Read each citation's sentence, not just the count.",
        "A section must keep the sentence it is cited for.",
        "1. Statements that disagree with the repository:",
        "Also the reverse: enforced checks the instructions list incompletely.",
        "2. History that is not a rule:",
        "Rewrite a finished plan as the rule it left behind.",
        'The "why" next to a rule stays.',
        "3. The same thing said twice. Keep the copy that carries the reason.",
        "Leave a pair alone when one side is an index other files cite.",
        "4. Detail needed only when touching one area.",
        "leave the rule plus one line saying when to read that doc.",
        "5. Example code or tables that repeat a real file:",
        "but only when the agent has to open that file anyway to do the task.",
        "Shared rules may move only to places every tool reads",
        "only if Step 0 found the rules belong to that tool alone.",
        "Never renumber or remove a section.",
        "Write the destination first, then cut the source.",
        "Move text you could not verify word for word; add nothing to it.",
        "Follow the destination's language and conventions.",
        "list every instruction in the old text first and check each one survives.",
        "Keep a rule that a test enforces if the agent must know it before writing.",
        "Verify every change with a file or a command.",
        "If you verified half a sentence, change only that half.",
        "Fix other files your change makes wrong",
    )


def check_delivery() -> None:
    require(
        POLICY,
        "Two commits: first the changes backed by evidence, then the judgment calls",
        "so the second can be reverted alone.",
        "Without Git, make no commit and keep the two groups apart in the report.",
        "Run the project's full check before pushing.",
        "Follow the repository's commit and branch rules.",
        "Push or open a pull request only if the user said to in this request; otherwise stop at local commits.",
        "re-run the existence checks on the new file: every path, test name, and cited sentence.",
        "Code problems you find along the way, tool settings such as deny rules, config outside the repository, and docs that cite sections that never existed. List them.",
        "One line first: lines and bytes before and after, measured.",
        "grouped by the five kinds above",
        "Judgment calls, named first and separately, so the user can revert them.",
        "What you left and why. What you could not verify. Whether checks passed.",
    )


def check_routing() -> None:
    require(
        "skills/SKILL.md",
        "For a FuseForge Audit request",
        "Read `workflow/audit.md`.",
        "It has no side, no selection gate, and no approval stop: apply every verified change without asking which.",
        "The read-only and workspace rules further down are Craft's and do not apply.",
        "Write only instruction files, the docs or templates their text moves to, and files the change makes wrong.",
        "A question about instruction files that asks for no edit stays Consult.",
        "/fuseforge:audit",
    )
    require(
        COMMAND,
        "This command has no frontend or backend side.",
        "hand nothing to Compforge or DomainForge.",
        "If neither path can be read, stop and report which paths failed.",
        "Never edit an instruction file without this workflow.",
        "Do not stop to ask which items to apply.",
        "Never change application source, tests, or tool settings.",
        "FUSEFORGE_ACTIVATION_PROBE",
        "FUSEFORGE_LOADED",
    )
    command = read(COMMAND)
    first = command.find("~/.claude/skills/fuseforge/workflow/audit.md")
    second = command.find("${CLAUDE_PLUGIN_ROOT}/skills/workflow/audit.md")
    if first < 0 or second < 0 or first > second:
        raise AssertionError(f"{COMMAND} must prefer the skill-directory path")


def main() -> None:
    check_status()
    check_scope()
    check_no_stop()
    check_method()
    check_delivery()
    check_routing()
    print("PASS audit workflow")


if __name__ == "__main__":
    main()
