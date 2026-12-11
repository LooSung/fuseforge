# FuseForge — Implementation Slice 19 Plan

- Status: Capability approved 2026-12-11 by the maintainer: drop Cursor Agent
  support and keep its past records, add Antigravity through a skill link
  only, in all three packs, with commit, push, release, and local install
  authorized.
- Amends: Design §4.1's harness table and §12, and the Delivery Plan and
  Skeleton file trees, which list a `.cursor-plugin/` adapter.

## Product-language outcome

A developer installs FuseForge once and uses it in Claude Code, Codex CLI, and
Antigravity. Cursor Agent is no longer a supported harness.

## Observed

- The Cursor surface is a wrapper skill under `.cursor-plugin/`, a link at
  `~/.agents/skills/fuseforge`, the specialists' links beside it made by
  `bootstrap.sh`, a doctor section, a setup page, and the checks that pin them.
- `inspect_pack` counts a specialist as compatible only when it has a
  `.cursor-plugin/plugin.json`. A released FuseForge therefore rejects a
  specialist that has dropped the manifest.
- Antigravity's own customization guide, shipped with the app and the `agy`
  CLI (1.5.27), says both read global skills from
  `~/.gemini/config/skills/<name>/SKILL.md` and workspace skills from
  `.agents/skills/`, in the same `SKILL.md` format Claude Code and Codex use.
- With `.agents/skills/fuseforge` linked to this checkout's `skills/` in a
  scratch workspace, `agy -p` answered the Craft activation probe with the
  three expected lines.

## Decisions

- Remove the `.cursor-plugin/` wrapper, the Cursor link, the Cursor doctor and
  bootstrap steps, the setup page, and the support claims. Keep every
  verification, planning, and release record that names Cursor Agent; they
  describe the versions they were written for.
- `install.sh update` and `uninstall.sh` still remove an earlier
  `~/.agents/skills/fuseforge` link that points at the same checkout. Links in
  that directory that belong to anything else are left alone.
- `inspect_pack` stops requiring `.cursor-plugin/plugin.json`, so a specialist
  with or without it is compatible. FuseForge is released before the
  specialists for that reason.
- Antigravity gets one link, `~/.gemini/config/skills/fuseforge`, to the
  canonical `skills/`, installed when `~/.gemini/config` exists or
  `INSTALL_ANTIGRAVITY=1`. It is called as on Codex:
  `Use FuseForge <command>: <request>`. No Antigravity plugin manifest.
- `bootstrap.sh` links the specialists into `~/.gemini/config/skills/` itself,
  as it did for Cursor, so the result does not depend on the specialist's
  version.
- Two commits: the removal, then the addition.

## Scope

- `scripts/setup/`, the smoke and packaging checks, `skills/workflow/` lines
  that name harnesses, setup docs, README, support scope, methodology,
  `AGENTS.md`, `.github/` templates.

## Out of scope

- An Antigravity plugin manifest or marketplace entry.
- Removing a specialist's own earlier `~/.agents/skills/` link.
- Rewriting past records.

## Verification

Every check in `docs/reference/release-process.md` at each commit. Then live
`agy -p` probes, with pass criteria fixed before the runs:

| Run | Expected |
|---|---|
| Craft probe, scratch workspace with the candidate linked under `.agents/skills/` | Exactly `FUSEFORGE_LOADED`, `Assumptions`, `Selection Gate` |
| Consult probe, same workspace | Exactly `FUSEFORGE_CONSULT_LOADED`, `Mode: answer`, `Write permission: none` |
| Craft probe, empty scratch workspace, no global link | None of the three Craft lines |
| Craft probe after the release is installed, from an empty folder | The three Craft lines, through `~/.gemini/config/skills/fuseforge` |
