#!/usr/bin/env python3
"""Validate the FuseForge Consult workflow and its Craft boundary."""

from __future__ import annotations

from policy_checks import read, require, require_implemented


POLICY = "skills/workflow/consult.md"
CONSULT_PROBE_LINES = (
    "FUSEFORGE_CONSULT_LOADED",
    "Mode: answer",
    "Write permission: none",
)


def check_modes() -> None:
    """Four sibling modes, comparison is Proposal, and the Mode header is required."""
    require(
        POLICY,
        "Select exactly one mode using the priority below.",
        "Begin with `Mode: <token> | Write permission: <none|one document>`",
        "exact lowercase mode token",
        "**Document**",
        "**Review**",
        "**Proposal**",
        "**Answer**",
        "always Proposal, even when",
        "complete Review or Answer only",
        "Do not change mode silently and do not implement",
    )


def check_read_only_default() -> None:
    """Consult must not implement or create coordinator product state."""
    require(
        POLICY,
        "read-only by default",
        "must not implement product behavior, change specialist source, or",
        "bypass workflow checkpoints",
        "Never implement product behavior or change specialist source.",
        "Never create a shared contract, workspace, or `.craft/fuseforge/` state.",
        "Never write a document without explicit document wording",
        "Write permission: one planning document",
        "Never write product source, specialist source, tests, configuration, CI, or",
    )


def check_craft_boundary() -> None:
    """Silent track, stack, and topology choices stay in Craft."""
    require(
        POLICY,
        "Never settle a silent track, stack, or topology.",
        "That decision belongs to Craft's selection gate",
        "Never emit Craft's `Assumptions` or `Selection Gate` from Consult.",
        "Do not switch to Craft because the",
        "question would be easier to answer by implementing",
    )


def check_specialist_boundary() -> None:
    """Consult does not impersonate Compforge or DomainForge methodology."""
    require(
        POLICY,
        "It does not duplicate",
        "A purely frontend question stops and names Compforge Consult.",
        "A purely backend question stops and names DomainForge Consult.",
        "Do not impersonate the specialist.",
        "Never claim a specialist Consult was executed.",
    )


def check_unread_policy() -> None:
    """An unreadable Consult file must stop the turn."""
    require(
        POLICY,
        "If it cannot be read, stop and",
        "Never reconstruct Consult from memory",
        "never emit `Mode`",
        "without having read the",
        "policy that defines it",
    )
    require(
        "skills/SKILL.md",
        "For a FuseForge Consult request:",
        "Read `workflow/consult.md`.",
        "If a required policy file cannot be read, stop and report which file and why.",
        "Never reconstruct the workflow from memory",
        "`Mode`, or any other section",
    )


def check_routing() -> None:
    """The Claude command routes Consult without duplicating policy."""
    require(
        "commands/consult.md",
        "FUSEFORGE_CONSULT_PROBE",
        *CONSULT_PROBE_LINES,
        "~/.claude/skills/fuseforge/workflow/consult.md",
        "${CLAUDE_PLUGIN_ROOT}/skills/workflow/consult.md",
        "**$ARGUMENTS**",
        "must not implement product behavior",
    )
    require(
        "skills/SKILL.md",
        "FUSEFORGE_CONSULT_PROBE",
        *CONSULT_PROBE_LINES,
        "Execute only the implemented Consult workflow.",
    )


def main() -> None:
    require_implemented("workflow/consult.md")
    check_modes()
    check_read_only_default()
    check_craft_boundary()
    check_specialist_boundary()
    check_unread_policy()
    check_routing()
    print("FuseForge consult checks passed")


if __name__ == "__main__":
    main()
