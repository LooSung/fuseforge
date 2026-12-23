#!/usr/bin/env python3
"""Validate Design delegation, barrier, and rev-2 authority policy."""

from __future__ import annotations

from policy_checks import require, require_implemented


def main() -> None:
    require(
        "skills/coordination/delegation.md",
        "run its activation probe",
        "what could not be checked, with the reason",
        "same shared contract `rev-1`",
        "disjoint roots",
        "creates application source",
        "`base_revision` is `unavailable`",
        "Preserve a valid unrelated track",
        "### Names",
        "each becomes a decision request",
        "listed in `design.md` without a question",
        "not a reason to ask about every name",
    )
    require(
        "skills/coordination/stage-barrier.md",
        ".craft/fuseforge/proposed-rev-2-<feature-slug>.md",
        "It is not authoritative.",
        "Only explicit approval permits the parent",
        "Specialists never edit the shared contract.",
        "Ask only about public names",
        "connected-check credential source",
    )
    require(
        "skills/coordination/shared-contract.md",
        "After the user approves one integrated wire checkpoint",
        "change the revision to `rev-2`",
        "all later delegation must use",
    )
    require(
        "skills/workflow/craft.md",
        "Keep the barrier closed for missing, failed, cancelled, decision-required,",
        "Do not edit the tracked shared contract before",
        "separate slice.",
    )

    require_implemented("coordination/delegation.md", "coordination/stage-barrier.md")

    print("FuseForge delegation-barrier checks passed")


if __name__ == "__main__":
    main()
