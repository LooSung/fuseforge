#!/usr/bin/env python3
"""Validate FuseForge harness packaging and skill registry contracts."""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

SEMVER_RE = re.compile(
    r"^(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)"
    r"(?:-[0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*)?"
    r"(?:\+[0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*)?$"
)


def load_json(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def frontmatter(path: Path) -> dict[str, str]:
    text = path.read_text(encoding="utf-8")
    assert text.startswith("---\n"), f"{path}: missing frontmatter"
    parts = text.split("---", 2)
    assert len(parts) == 3, f"{path}: unclosed frontmatter"
    values: dict[str, str] = {}
    for line in parts[1].splitlines():
        if ": " in line:
            key, value = line.split(": ", 1)
            values[key] = value
    return values


def check_manifests(root: Path) -> str:
    paths = (
        ".claude-plugin/plugin.json",
        ".codex-plugin/plugin.json",
    )
    claude, codex = [load_json(root / path) for path in paths]
    versions = {item["version"] for item in (claude, codex)}
    assert len(versions) == 1, "plugin manifest versions differ"
    version = versions.pop()
    assert SEMVER_RE.fullmatch(version), f"invalid SemVer: {version}"
    for manifest in (claude, codex):
        assert manifest["name"] == "fuseforge"
        assert manifest.get("license") == "MIT"
        assert isinstance(manifest.get("repository"), str)
    assert claude.get("skills") == ["./skills/"]
    assert claude.get("commands") == ["./commands/"]
    # A manifest dependency also applies to a plain folder load, so a FuseForge
    # loaded with --plugin-dir or `claude plugin eval` alone would not start.
    assert "dependencies" not in claude, (
        "declare plugin dependencies in .claude-plugin/marketplace.json"
    )
    assert codex.get("skills") == "./skills/"
    return version


def check_catalog(root: Path) -> None:
    """One plugin install must bring both specialists; without them every
    delegation fails."""
    plugins = load_json(root / ".claude-plugin/marketplace.json")["plugins"]
    entry = next(item for item in plugins if item["name"] == "fuseforge")
    assert entry.get("dependencies") == ["compforge", "domainforge"], (
        "the catalog's fuseforge entry must depend on compforge and domainforge"
    )


def check_registry(root: Path, version: str) -> None:
    registry = load_json(root / "skills/stability.json")
    assert registry["version"] == version, "manifest and registry versions differ"
    assert registry["status"] == "experimental"
    listed = registry["implemented"] + registry["skeleton"]
    assert len(listed) == len(set(listed)), "stability registry has duplicates"
    for relative in listed:
        assert (root / "skills" / relative).is_file(), (
            f"stability registry references missing file: {relative}"
        )
    actual = sorted(
        str(path.relative_to(root / "skills"))
        for path in (root / "skills").rglob("*.md")
        if path.name != "SKILL.md"
    )
    assert sorted(listed) == actual, "stability registry differs from policy files"
    for relative in registry["implemented"]:
        assert "Experimental" in (root / "skills" / relative).read_text(encoding="utf-8")
    for relative in registry["skeleton"]:
        assert "Skeleton only" in (root / "skills" / relative).read_text(
            encoding="utf-8"
        )


def check_skill_claims(root: Path) -> None:
    """SKILL.md must not contradict the registry about another file's status.

    Slice 6 promoted connected-verification.md and updated the registry but left
    SKILL.md calling it Skeleton, and every check passed, because each policy
    file's own status line was validated while SKILL.md's claims about other
    files were not.
    """
    registry = load_json(root / "skills/stability.json")
    skill = (root / "skills/SKILL.md").read_text(encoding="utf-8")
    marker = "Skeleton interface"
    claim = next(
        (
            " ".join(block.split())
            for block in skill.split("\n\n")
            if marker in block
        ),
        None,
    )
    if not registry["skeleton"]:
        assert claim is None, (
            "skills/SKILL.md still names a Skeleton interface after the "
            "registry has no skeleton entries"
        )
        return
    assert claim is not None, f"skills/SKILL.md must state which files are {marker}s"
    for relative in registry["implemented"]:
        assert relative not in claim, (
            f"skills/SKILL.md calls {relative} a {marker} while the registry "
            "lists it as implemented"
        )
    for relative in registry["skeleton"]:
        assert relative in claim, (
            f"skills/SKILL.md omits skeleton policy {relative} from its "
            f"{marker} statement"
        )


def check_required_paths(root: Path) -> None:
    required = (
        "commands/craft.md",
        "commands/consult.md",
        "commands/jira.md",
        "commands/review.md",
        "commands/refactor.md",
        "commands/audit.md",
        "commands/crucible.md",
        "commands/test.md",
        "skills/SKILL.md",
        "skills/workflow/route.md",
        "skills/workflow/craft.md",
        "skills/workflow/consult.md",
        "skills/workflow/jira.md",
        "skills/workflow/review.md",
        "skills/workflow/refactor.md",
        "skills/workflow/audit.md",
        "skills/workflow/crucible.md",
        "skills/coordination/logical-workspace.md",
        "skills/coordination/shared-contract.md",
        "skills/coordination/delegation.md",
        "skills/coordination/stage-barrier.md",
        "skills/coordination/connected-verification.md",
        "docs/setup/claude-code.md",
        "docs/setup/codex.md",
        "docs/setup/antigravity.md",
        "docs/reference/support-scope.md",
        "docs/setup/install.md",
    )
    for relative in required:
        assert (root / relative).is_file(), f"missing packaging path: {relative}"


def check_setup_parity(root: Path) -> None:
    """FuseForge requires an installer of every pack it accepts, in
    scripts/setup/lib/common.sh. Hold FuseForge itself to the same bar."""
    for relative in (
        "scripts/setup/install.sh",
        "scripts/setup/uninstall.sh",
        "scripts/setup/doctor.sh",
        "scripts/setup/quickstart.sh",
        "scripts/setup/update-all.sh",
    ):
        path = root / relative
        assert path.is_file(), f"missing setup script: {relative}"
        assert path.stat().st_mode & 0o111, f"not executable: {relative}"

    installer = (root / "scripts/setup/install.sh").read_text(encoding="utf-8")
    for flag in ("--dry-run", "--force", "update"):
        assert flag in installer, f"install.sh does not accept {flag}"

    uninstaller = (root / "scripts/setup/uninstall.sh").read_text(encoding="utf-8")
    flat = " ".join(uninstaller.replace("#", " ").split())
    assert "never deletes the pack source" in flat, (
        "uninstall.sh must state that it never deletes the pack source"
    )

    quickstart = (root / "scripts/setup/quickstart.sh").read_text(encoding="utf-8")
    assert "bootstrap.sh" in quickstart and "--apply" in quickstart, (
        "quickstart.sh must install the specialists with bootstrap.sh --apply"
    )
    assert "FUSEFORGE_SPECIALISTS" in quickstart, (
        "quickstart.sh must keep its FUSEFORGE_SPECIALISTS=0 opt-out"
    )

    updater = (root / "scripts/setup/update-all.sh").read_text(encoding="utf-8")
    assert "merge --ff-only --no-overwrite-ignore" in updater, (
        "update-all.sh must pull only by fast-forward, never over local work"
    )
    assert "install.sh\" update" in updater and "doctor.sh" in updater, (
        "update-all.sh must relink with each pack's install.sh update and run its doctor"
    )

    # A link path known to only some of the three scripts would leak on uninstall
    # or go unreported by doctor, so all three read one shared plan.
    common = (root / "scripts/setup/lib/common.sh").read_text(encoding="utf-8")
    assert "fuseforge_link_plan()" in common, "common.sh must define the link plan"
    for link in (
        "$HOME/.claude/skills/fuseforge|skills",
        "$HOME/.claude/commands/fuseforge|commands",
        "$HOME/.codex/skills/fuseforge|skills",
        "$HOME/.gemini/config/skills/fuseforge|skills",
    ):
        assert link in common, f"the link plan must hold {link}"
    for relative in (
        "scripts/setup/install.sh",
        "scripts/setup/uninstall.sh",
        "scripts/setup/doctor.sh",
    ):
        text = (root / relative).read_text(encoding="utf-8")
        assert "fuseforge_link_plan" in text, (
            f"{relative} must use fuseforge_link_plan instead of its own paths"
        )


def check_frontmatter(root: Path) -> None:
    expected = {
        "commands/craft.md": "craft",
        "commands/consult.md": "consult",
        "commands/jira.md": "jira",
        "commands/review.md": "review",
        "commands/refactor.md": "refactor",
        "commands/audit.md": "audit",
        "commands/crucible.md": "crucible",
        "commands/test.md": "test",
        "skills/SKILL.md": "fuseforge",
    }
    for relative, name in expected.items():
        metadata = frontmatter(root / relative)
        assert metadata.get("name") == name, f"{relative}: unexpected name"
        assert metadata.get("description"), f"{relative}: missing description"


def check_skill_size(root: Path) -> None:
    limit = 200
    for path in (root / "skills").rglob("*.md"):
        lines = len(path.read_text(encoding="utf-8").splitlines())
        assert lines <= limit, f"{path.relative_to(root)}: {lines} lines (limit {limit})"


def check_activation_probes(root: Path) -> None:
    for relative in (
        "commands/craft.md",
        "skills/SKILL.md",
    ):
        content = (root / relative).read_text(encoding="utf-8")
        assert "FUSEFORGE_ACTIVATION_PROBE" in content, f"missing probe: {relative}"
        assert "FUSEFORGE_LOADED" in content, f"missing probe result: {relative}"
    for relative in (
        "commands/consult.md",
        "skills/SKILL.md",
    ):
        content = (root / relative).read_text(encoding="utf-8")
        assert "FUSEFORGE_CONSULT_PROBE" in content, (
            f"missing consult probe: {relative}"
        )
        assert "FUSEFORGE_CONSULT_LOADED" in content, (
            f"missing consult probe result: {relative}"
        )


SPEC_FRONTMATTER_KEYS = {
    "name", "description", "license", "compatibility", "metadata", "allowed-tools",
}


def check_spec_frontmatter(root) -> None:
    """Keep SKILL.md loadable everywhere.

    Keys outside the Agent Skills spec are ignored by Claude Code but rejected
    by claude.ai uploads and the Skills API. An unquoted ': ' or ' #' in a
    value breaks YAML, and Claude Code then loads the skill with no fields.
    """
    paths = [root / "skills/SKILL.md"]
    for path in paths:
        relative = path.relative_to(root)
        block = path.read_text(encoding="utf-8").split("---", 2)[1]
        for line in block.splitlines():
            if not line or line[0] in " \t#":
                continue
            key, sep, value = line.partition(":")
            if not sep:
                raise SystemExit(f"{relative}: unparsable frontmatter line: {line}")
            if key not in SPEC_FRONTMATTER_KEYS:
                raise SystemExit(
                    f"{relative}: non-spec frontmatter key {key!r}; move it under metadata"
                )
            value = value.strip()
            if value and value[0] not in "'\"|>" and (": " in value or " #" in value):
                raise SystemExit(f"{relative}: unquoted ': ' or ' #' in {key} breaks YAML")


def main() -> None:
    root = Path(sys.argv[1] if len(sys.argv) > 1 else Path(__file__).parents[2]).resolve()
    version = check_manifests(root)
    check_catalog(root)
    check_registry(root, version)
    check_skill_claims(root)
    check_required_paths(root)
    check_setup_parity(root)
    check_frontmatter(root)
    check_spec_frontmatter(root)
    check_skill_size(root)
    check_activation_probes(root)
    print("PASS static harness packaging")


if __name__ == "__main__":
    main()
