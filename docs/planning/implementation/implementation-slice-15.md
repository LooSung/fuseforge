# FuseForge — Implementation Slice 15

- Status: Implemented; statically verified, live to the hand-over on Claude Code
- Plan: [implementation-slice-15-plan.md](implementation-slice-15-plan.md)

## Result

In Claude Code, every `/fuseforge:` command first decides which side a request
belongs to and hands one-side work to that pack's own command. `test` is a new
command built on the same rule.

## Evidence

- `scripts/ci/check-route.py` passes. In a copy of the repository, each of 41
  single changes to the rule, its place in a command, or the command files made
  it fail. Four rewordings of the both-sides part, which the check leaves
  free, still passed.
- Live runs: 13 of 13 met criteria fixed before the runs. See
  [route-2026-12-11](../../verification/route-2026-12-11.md).

## Not verified

- A request for both sides of existing code, in `craft` or `test`.
- Any edit after a hand-over.
- One-side `consult`, `crucible`, and `refactor`; a feature with a shared
  contract; a missing specialist; a marketplace install.
- Codex CLI and Cursor Agent, which do not use the rule.
