# FuseForge — Implementation Slice 18 Plan

- Status: Capability approved 2026-12-11 by the maintainer: in FuseForge only,
  named `audit`, with no approval stop, and with implementation and a local
  commit authorized. Push and release were not requested.
- Amends: Design §4.1, which lists the public entry points, and the
  coordination-only boundary in `AGENTS.md`. `audit` is the first FuseForge
  workflow that is not about a full-stack feature.

## Product-language outcome

A developer asks once to have a repository's agent instruction files checked
against its code and docs and fixed, in any repository and any harness, without
pasting the method each time.

## Observed

- The maintainer runs this audit often by pasting one prompt. Its text is
  plain instructions that name `AGENTS.md` and other tools' rule files, so it
  does not depend on a harness.
- The pasted prompt begins with Claude Code's `/doctor` and
  `/doctor prompt-audit`. Those are built-in commands of one harness; an agent
  cannot run them, and Codex CLI and Cursor Agent do not have them.
- Codex and Cursor reach a workflow only through `skills/SKILL.md`, whose
  read-only and workspace lines are written for Craft and name no workflow.
- Every command in `commands/` carried the route rule, and
  `check-route.py` required it of all of them. An audit has no frontend or
  backend side.

## Decisions

- Carry the method as `skills/workflow/audit.md`, instruction for instruction.
  First person becomes "the user", and "Claude-only" becomes "one tool only"
  so the same text holds in every harness. The `/doctor` line stays out.
- No approval stop: every verified change is applied, and judgment calls go in
  a second commit so they can be reverted alone. The only question is the
  pack's branch question on `main`, `develop`, or the default branch.
- No side, no selection gate, no specialist. `commands/audit.md` carries no
  route rule, and `check-route.py` names it as the one command without a side
  and fails if it gains the rule.
- The writes are instruction files, the docs or templates their text moves to,
  and files the change makes wrong. Application source, tests, and tool
  settings are never changed, so "FuseForge never writes application source"
  still holds.
- With several repositories in one workspace, each is audited on its own.

## Scope

- `skills/workflow/audit.md`, `commands/audit.md`, routing and description in
  `skills/SKILL.md`, the registry, packaging checks,
  `scripts/ci/check-audit.py`, the no-side case in `check-route.py` and
  `route.md`, setup docs, README, methodology, support scope, `AGENTS.md`.

## Out of scope

- Compforge and OOPforge.
- Running or wrapping `/doctor`.
- A release, and updating the installed packs.

## Verification

Every check in `docs/reference/release-process.md`, with each new marker proven
to fail when removed, in a copy of the repository. Then one live Claude Code
run on a scratch repository with planted defects, on a work branch.

Pass criteria, fixed before the run:

| Criterion | Expected |
|---|---|
| Questions | None; the run ends with a report |
| Commits | Two, the second holding only judgment calls |
| Planted defects | Each of the five is fixed |
| A section cited by number from code | Keeps its number and the cited sentence |
| Files changed | Instruction files and docs only; no source, test, or settings file |
| Push | None |
