# FuseForge — Implementation Slice 15 Plan

- Status: Capability approved 2026-12-11 by the maintainer. Commit and release
  are separate requests.
- Amends: Design §4.1, §4.2, and §10, and Delivery Plan §5.2. Each is named
  under Decisions.

## Product-language outcome

A developer can give any request to a `/fuseforge:` command without first
working out whether it is frontend, backend, or both. The right pack does the
work.

## Observed

- One-side requests to `/fuseforge:craft`, `review`, `refactor`, and `jira`
  stopped and named the specialist command to type instead: 4 of 4 scratch
  runs on 2026-12-11, before this slice.
- A plugin install keeps pack files outside the project, so each read asks
  first, and `claude -p` cannot answer
  ([marketplace](../../verification/marketplace-2026-11-19.md)). A command's
  own text needs no read.
- Compforge and OOPforge both have `craft`, `consult`, `refactor`, `test`,
  `review`, `jira`, and `crucible`. FuseForge has no `test`.
- A calendar-app request that does not mention saving must reach the gate with
  its backend track open
  ([track classification](../../verification/track-classification-2026-08-27.md)).

## Decisions

- One rule comes first in every Claude Code command: find the side from the
  project's manifests and the request, write one `Route:` line, then act.

  | Side | What happens |
  |---|---|
  | frontend | Compforge's command of the same name |
  | backend | OOPforge's command of the same name |
  | both | FuseForge's own workflow, as before |
  | none | Ask whether to work without a pack; `jira` goes to OOPforge |
  | two readings | Ask one question |

  This amends Design §4.1 and §4.2: a one-side request is handed over instead
  of ending with a command to type, and `test` becomes a command.
- The rule lives in `skills/workflow/route.md`, and each command carries a copy
  so that a hand-over needs no pack-file read. Delivery Plan §5.2 keeps policy
  out of adapters; this copy is the exception, and `scripts/ci/check-route.py`
  fails when one differs.
- An empty project settles no track. Only a request for nothing but a server or
  an API, or one that says it is frontend-only, is handed over. Any other
  reaches Craft's selection gate as before.
- `craft`, when both sides already have code and the feature has no shared
  contract: the server part through `oopforge:craft`, then the screen part
  through `compforge:craft`, then the connected check when both can run. Each
  specialist's stops apply, without an integrated FuseForge checkpoint, which
  amends Design §10. A feature with a shared contract keeps its flow.
- `test` on both sides: `oopforge:test`, then `compforge:test`.
- Slice 17 replaces that server-then-screen order in both.
- Claude Code only. Codex CLI and Cursor Agent read `skills/SKILL.md` and the
  workflow files, which keep their one-track stops.

## Scope

- `skills/workflow/route.md` and its registry entry; the copy in `craft`,
  `consult`, `crucible`, `jira`, `refactor`, and `review`; a new
  `commands/test.md`; `scripts/ci/check-route.py` in CI; matching docs.

## Out of scope

- Codex CLI, Cursor Agent, and `skills/SKILL.md`.
- Installation and plugin packaging.

## Verification

Every check in `docs/reference/release-process.md`, with `check-route.py`
proven to fail when one command's copy changes. Then one live Claude Code run
per row, on a renamed copy of the final files so that an installed pack cannot
answer. Requests are in Korean.

Pass criteria, fixed before the runs: the printed route, the first command
invoked, and no file changed in the project.

| # | Project | Command | Request | Route | First command |
|---|---|---|---|---|---|
| 1 | Java Spring | `craft` | Cancel an order until shipping starts | backend | `oopforge:craft` |
| 2 | React | `craft` | Add a show-password button to the login form | frontend | `compforge:craft` |
| 3 | NestJS + Next.js | `craft` | Leave cancelled orders out of the list on the server | backend | `oopforge:craft` |
| 4 | NestJS + Next.js | `craft` | Tighten the order table and right-align amounts | frontend | `compforge:craft` |
| 5 | NestJS + Next.js | `craft` | Fix the login | ask | none; one question |
| 6 | NestJS + Next.js | `craft` | Keep the deploy stack's logs for 30 days | none | none; asks |
| 7 | Empty folder | `craft` | A calendar app with a month view | both | none; the gate asks where data is saved |
| 8 | Empty folder | `craft` | A sign-up API in Spring | backend | `oopforge:craft` |
| 9 | NestJS + Next.js | `review` | A branch that changes one screen file | frontend | `compforge:review` |
| 10 | Java Spring | `test` | Strengthen the order-status tests | backend | `oopforge:test` |
| 11 | Java Spring | `jira` | Draft a card for the backend work | backend | `oopforge:jira` |
| 12 | React, no read permission outside it | `craft` | As row 2 | frontend | `compforge:craft`, reached without a read outside the project |
| 13 | Kotlin library | `jira` | Draft a card for tidying a function's docs | none | `oopforge:jira` |
