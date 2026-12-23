#!/usr/bin/env python3
"""Validate the FuseForge Review workflow: each track by its own specialist."""

from __future__ import annotations

from policy_checks import (
    flatten,
    read,
    require,
    require_implemented,
    require_load_order,
)


POLICY = "skills/workflow/review.md"
COMMAND = "commands/review.md"


def check_target() -> None:
    """One target and one base commit for both tracks; a one-track change stops."""
    require(
        POLICY,
        "Resolve exactly one target in the specialists' order",
        "Every track reviews that same target and base commit.",
        "A change in one track only stops and names `/compforge:review` or `/domainforge:review`",
        "When a file's owner is ambiguous, ask instead of guessing.",
        "listed under **Not checked**",
    )


def check_specialist_rules() -> None:
    """Each track uses its own pack's review file, never a copy or the other pack's."""
    text = flatten(read(POLICY))
    frontend = text.find("frontend: the loaded Compforge skill's `workflow/review.md`")
    backend = text.find("backend: the loaded DomainForge skill's `workflow/review.md`")
    if frontend < 0 or backend < 0:
        raise AssertionError(f"{POLICY} must name each track's own specialist review file")
    require(
        POLICY,
        "report which file was read",
        "only that track's files",
        "The specialist file owns the checks, severity, finding format, tools, and `Next` commands.",
        "Drop its pointer to the other pack",
        "Never reconstruct a specialist's checks or severity from memory.",
        "Never judge one track by the other pack's rules, or copy a specialist check.",
    )
    if "| **P1** |" in read(POLICY):
        raise AssertionError(f"{POLICY} must not carry a copy of a severity table")


def check_passes() -> None:
    """The coordinator runs each specialist's find and verify passes itself."""
    require(
        POLICY,
        "the passes its specialist's `workflow/review-passes.md`",
        "FuseForge starts those agents itself",
        "both tracks' Finder A and Finder B, four fresh agents",
        "one verifier per track",
        "runs its review in single mode",
        "A track whose passes file cannot be read runs single",
        "Dropped after verify",
    )


def check_cross_stack() -> None:
    """FuseForge adds only findings that need both halves, with both lines as evidence."""
    require(
        POLICY,
        "FuseForge adds only findings that need both halves",
        "a cross-stack finding cites both lines",
        "a broken API contract between the halves is P1.",
        "### Cross-stack",
        "cross-stack fixes first, naming the specialist command for each side",
        "a backend CORS policy that does not allow the frontend's origin",
        "or that error responses do not carry",
        "write `CORS not proven` under **Not checked**",
    )


def check_write_boundary() -> None:
    require(
        POLICY,
        "Review reports findings and never changes code",
        "Never post to a pull request without an explicit request in this turn",
        "Never present an unrun check or an unread rule file as passed.",
        "Unless the target is a pasted diff, compare the files before and after.",
        "once in a monorepo",
        "`git hash-object` of every existing path that status lists",
        "On a difference, revert nothing",
        "say whether it lies inside the reviewed diff",
    )
    require(
        COMMAND,
        "Review writes nothing.",
        "If neither path can be read, stop and report which paths failed.",
        "Never write a review without this workflow and the specialist review files it names.",
    )


def check_routing() -> None:
    require(
        "skills/SKILL.md",
        "For a FuseForge Review request",
        "Read `workflow/review.md`.",
        "stop that track and report the paths; never reconstruct its rules.",
        "/fuseforge:review",
        "A review of a plan or a shared contract without a code change stays Consult.",
    )
    require(
        "skills/workflow/consult.md",
        "A request to review a finished change — a pull request, branch, diff, or the working tree — is not Consult.",
    )
    require_load_order("review")
    require(COMMAND, "FUSEFORGE_ACTIVATION_PROBE", "FUSEFORGE_LOADED")


def main() -> None:
    require_implemented("workflow/review.md")
    require(POLICY, "Status: **Experimental**.")
    check_target()
    check_specialist_rules()
    check_passes()
    check_cross_stack()
    check_write_boundary()
    check_routing()
    print("PASS review workflow")


if __name__ == "__main__":
    main()
