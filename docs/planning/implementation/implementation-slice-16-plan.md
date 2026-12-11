# FuseForge — Implementation Slice 16 Plan

- Status: Capability approved 2026-12-11 by the maintainer, with
  implementation, commit, push, and release authorized.
- Amends: slice 8, which kept the specialist packs a separate step that
  `quickstart.sh` only printed.

## Product-language outcome

A new developer installs FuseForge once and has all three packs.

## Observed

- The plugin install of FuseForge brought FuseForge alone; the other two packs
  were two more lines to type.
- `quickstart.sh` installed FuseForge and printed the bootstrap command. Until
  that ran, FuseForge could not hand work to either pack.
- A Claude Code plugin can declare other plugins of the same marketplace as
  dependencies, and installing it installs them.

## Decisions

- The `fuseforge` entry of `.claude-plugin/marketplace.json` declares `compforge`
  and `oopforge` as dependencies. `plugin.json` does not: there the list would
  also apply to `--plugin-dir` and `claude plugin eval`, where FuseForge alone
  then loads nothing.
- `quickstart.sh` runs `bootstrap.sh --apply` after `install.sh`. Bootstrap
  still adds only what is missing and never replaces a pack or a link.
- `FUSEFORGE_SPECIALISTS=0` installs FuseForge alone. A blocked bootstrap leaves
  FuseForge installed, names the blocked item, and exits non-zero.
- Craft still never installs anything.

## Scope

- The two changes above, their checks in `check-harness-packaging.py` and
  `install-smoke.sh`, and the install documentation.

## Out of scope

- Compforge and OOPforge, which still install and run on their own.
- Dependencies for Codex CLI and Cursor Agent plugins.
- Which harnesses `bootstrap.sh` links the specialists into.

## Verification

Every check in `docs/reference/release-process.md`; the dependency check proven
to fail when one is removed; the quickstart in a temporary home without network;
and a plugin install in an isolated home with the two packs fetched from GitHub.
