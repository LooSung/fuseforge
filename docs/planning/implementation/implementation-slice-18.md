# FuseForge — Implementation Slice 18

- Status: Implemented; statically verified, one live run on Claude Code
- Plan: [implementation-slice-18-plan.md](implementation-slice-18-plan.md)

## Result

`/fuseforge:audit` checks a repository's agent instruction files against its
code and docs and fixes them: every verified change applied without an
approval stop, and judgment calls in a second commit. It has no side and
writes no application source.

## Evidence

- `scripts/ci/check-audit.py` passes. Each of its 67 pinned markers was
  removed, one at a time and with line breaks ignored, in a copy of the
  repository, and the check failed every time. Removing the registry entry,
  swapping two policy sections, and preferring the plugin path also failed it.
- `scripts/ci/check-route.py` passes with `audit` named as the one command
  without a side. In a copy, it failed when `audit` gained the route rule or a
  `Route:` line, lost its `No side` heading, or was deleted; when `route.md`
  stopped naming it; when `refactor` lost a line of the rule; and when `jira`
  dropped the rule for a `No side` heading.
- Live run: see [audit-2026-12-11](../../verification/audit-2026-12-11.md). All
  six pass criteria, fixed before the run, held.

## Not verified

- More than one run; another model; a larger repository.
- The branch question, a repository without Git, rules shared across several
  tools' files, and several repositories in one workspace.
- Codex CLI and Cursor Agent: static checks only.
- An installed copy: nothing was pushed or released, so the installed packs do
  not have `audit` yet.
