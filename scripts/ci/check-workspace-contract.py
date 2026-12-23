#!/usr/bin/env python3
"""Validate the greenfield workspace and rev-1 policy slice."""

from __future__ import annotations

from policy_checks import read, require, require_implemented


def main() -> None:
    require(
        "skills/SKILL.md",
        "Before exact path confirmation, remain read-only.",
        "product-semantics contract `rev-1`",
        "Do not create frontend or backend source",
    )
    require(
        "skills/workflow/craft.md",
        "A prior generic approval is not path confirmation.",
        "Confirmation is incomplete unless it covers coordination, frontend,"
        " backend, contract, local-state, and `.gitignore` paths from the"
        " current plan.",
        "existing empty directories may be reused only when named",
        "a non-empty directory, file, or symlink blocks",
        "Stop after workspace creation. Specialist Design begins only",
    )
    require(
        "skills/coordination/logical-workspace.md",
        "<base>/<product-slug>/",
        "<base>/<product-slug>-coordination/",
        "Never run `git init`.",
        ".craft/fuseforge/task-<feature-slug>.md",
        "meaning must not be copied into local state.",
    )
    require(
        "skills/coordination/shared-contract.md",
        "Revision: rev-1",
        "Product semantics approved; wire semantics unresolved",
        "## Unresolved wire decisions",
        "Absolute paths, pack versions, harness identity, and session progress",
        "specialist design. Do not guess",
    )

    require_implemented("coordination/shared-contract.md")

    require(
        "commands/craft.md",
        "${CLAUDE_PLUGIN_ROOT}/skills/workflow/craft.md",
    )

    print("FuseForge workspace-contract checks passed")


if __name__ == "__main__":
    main()
