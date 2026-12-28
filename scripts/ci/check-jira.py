#!/usr/bin/env python3
"""Validate the FuseForge Jira workflow: specialist template, both tracks home."""

from __future__ import annotations

from policy_checks import (
    flatten,
    read,
    require,
    require_implemented,
    require_load_order,
)


POLICY = "skills/workflow/jira.md"
COMMAND = "commands/jira.md"


def check_template_source() -> None:
    """The template is read from a specialist pack, never copied or rebuilt."""
    text = flatten(read(POLICY))
    compforge = text.find("the loaded Compforge skill's")
    domainforge = text.find("the loaded DomainForge skill's")
    if compforge < 0 or domainforge < 0 or compforge > domainforge:
        raise AssertionError(f"{POLICY} must read Compforge first, then DomainForge")
    require(
        POLICY,
        "FuseForge keeps no Jira template of its own.",
        "report which one was read",
        "Never reconstruct the template, its sections, or its Jira-writing rules from memory.",
        "point to `docs/setup/bootstrap.md`",
    )
    if "## 개요" in read(POLICY):
        raise AssertionError(f"{POLICY} must not carry a copy of the template")


def check_children_overrides() -> None:
    """FuseForge owns both tracks, so F.E and B.E are home children."""
    require(
        POLICY,
        "Home: F.E+B.E",
        "Do not ask for a home track.",
        "`[F.E]` and `[B.E]` are both home children.",
        "Never use foreign-child wording for `[F.E]` or `[B.E]`.",
        "`[AI]` and `[DOC]` keep the specialist foreign-child rules.",
        "never invent an endpoint, a payload, or a revision.",
        "The specialist cap of six children applies.",
        "write the card first, then its children by the next section, in the same turn.",
    )


def check_write_boundary() -> None:
    require(
        POLICY,
        "Jira issues are the only write.",
        "Never write code, tests, configuration, the shared contract, a workspace, or `.craft/fuseforge/` state.",
        "Never write to Jira without an explicit request in this turn.",
        "Never write a single-track card or single-track children here.",
    )
    require(
        COMMAND,
        "Jira issues are the only write.",
        "If neither path can be read, stop and report which paths failed.",
        "Never write a card or a child without this workflow and the specialist template it names.",
    )


def check_routing() -> None:
    require(
        "skills/SKILL.md",
        "For a FuseForge Jira request:",
        "Read `workflow/jira.md`.",
        "never reconstruct the template.",
        "/fuseforge:jira",
    )
    require_load_order("jira")
    require(COMMAND, "FUSEFORGE_ACTIVATION_PROBE", "FUSEFORGE_LOADED")


def main() -> None:
    require_implemented("workflow/jira.md")
    require(POLICY, "Status: **Experimental**.")
    check_template_source()
    check_children_overrides()
    check_write_boundary()
    check_routing()
    print("PASS jira workflow")


if __name__ == "__main__":
    main()
