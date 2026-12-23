#!/usr/bin/env python3
"""Validate the first FuseForge implementation slice without dependencies."""

from __future__ import annotations

from policy_checks import forbid, read, require


PROBE_LINES = (
    "FUSEFORGE_LOADED",
    "Assumptions",
    "Selection Gate",
)


def main() -> None:
    probe_sources = (
        "skills/SKILL.md",
        "commands/craft.md",
    )
    for source in probe_sources:
        require(source, "FUSEFORGE_ACTIVATION_PROBE", *PROBE_LINES)

    require(
        "skills/workflow/craft.md",
        "This slice is read-only.",
        "An unresolved track and a missing required stack are always user",
        "Ask all missing stack and topology choices in one checkpoint.",
        "Never ask the user to select a harness",
        "After presenting unresolved choices, stop.",
    )

    require(
        "skills/workflow/craft.md",
        "### 2.1 A track is never inferred from silence",
        "A track is settled only when the request states it or an existing"
        " project shows it. Silence is not a decision.",
        "If the request does not say whether the data must still be there"
        " after the browser is closed, the backend track is unresolved and"
        " belongs in the selection gate. Ask; do not choose.",
        "unresolved track, stack, and topology choices",
    )

    # A self-made frontend-only classification must not forbid the backend question.
    forbid("skills/workflow/craft.md", "a backend choice for frontend-only work")

    require(
        "skills/SKILL.md",
        "If a required policy file cannot be read, stop and report which"
        " file and why.",
        "Never reconstruct the workflow from memory, and never emit"
        " `Assumptions`, `Selection Gate`, `Mode`, or any other section of the"
        " response contract without having read the policy that defines it.",
        "Never settle a frontend or backend track that the request left"
        " silent.",
    )

    require(
        "commands/craft.md",
        "${CLAUDE_PLUGIN_ROOT}/skills/workflow/craft.md",
        "~/.claude/skills/fuseforge/workflow/craft.md",
        "**$ARGUMENTS**",
    )

    print("FuseForge selection-gate checks passed")


if __name__ == "__main__":
    main()
