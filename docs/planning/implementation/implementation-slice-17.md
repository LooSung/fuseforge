# FuseForge — Implementation Slice 17

- Status: Implemented; live on Claude Code for `craft` and `review`
- Plan: [implementation-slice-17-plan.md](implementation-slice-17-plan.md)

## Result

FuseForge recommends running the parts of a large request at the same time. In
Claude Code, `craft`, `test`, and `review` split the request, ask once, start
one agent per part, and compare the results.

## Evidence

- `scripts/ci/check-route.py` passes. In a copy of the repository, each of 83
  single changes to either rule, its place in a command, or the command files
  made it fail.
- Live runs met criteria fixed before them, and measured time and cost against
  one session. See
  [side-by-side-2026-12-11](../../verification/side-by-side-2026-12-11.md).

## Not verified

- More than one run of a request; another project, model, or effort.
- `test`; more than three agents; Orca; a Gradle or Maven project; an agent that
  returns a question or a changed API.
- Both tracks of Design, Implement, `refactor`, or one `review` at the same time.
- Codex CLI and Cursor Agent.
