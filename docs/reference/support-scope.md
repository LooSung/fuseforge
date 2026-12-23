# FuseForge support scope

This document records tested experimental scope, not a hosted-service SLA or a
claim that the complete calendar workflow is available.

## Implemented coordinator scope

- request context, intent, required-track, stack, and topology selection gate;
- read-only specialist doctor and explicit missing-only bootstrap;
- exact-path greenfield monorepo or three-work-target workspace setup;
- product-semantics shared contract `rev-1` and local continuity state;
- Design-only specialist delegation, result validation, stale handling, and
  approval-gated `rev-2` policy;
- Implement-stage delegation policy for calendar Slice 1, covering write roots,
  dependency ownership, result validation, and partial-completion reporting;
- parent-owned connected-verification policy, covering the real client and HTTP
  adapter boundary, backend lifecycle, evidence record, and the rule that a
  slice is incomplete without a passing recorded check;
- connected-check credentials for an authenticated backend, named in `rev-2`,
  with an unavailable credential recorded as blocked rather than passed;
- read-only Consult: answer, compare, review, or write one planning document
  without implementing product behavior;
- Jira: one full-stack card, or the `[F.E]` and `[B.E]` home children of one
  epic or story, from the specialist Jira template;
- Review: one finished change in both tracks, each by its own specialist's
  review rules, plus cross-stack findings citing both sides;
- Refactor: behavior-preserving cleanup in both tracks, each by its own
  specialist's refactor rules, with the wire surface frozen and one approval
  before any edit;
- Audit: a repository's agent instruction files checked against its code and
  docs and fixed, every verified change applied without an approval stop and
  the judgment calls in a second commit. It has no side and writes no
  application source;
- Crucible: one slice from plan through specialist Design, Implement, the
  connected check, specialist Refactor when earned, and Test, keeping the plan
  and `rev-2` approvals;
- Route, in Claude Code only: every command but `audit` first finds the side a request
  belongs to and hands one-side work to that pack's own command. `test` exists
  only through this hand-over;
- Side by side, in Claude Code: `craft`, `test`, and `review` split a large
  request, ask once, and run one agent per part at the same time. Work of about
  ten files or fewer goes in order in one session.

Jira and Crucible were added in slices 11 and 12. Jira passed a live Claude
Code run on a pasted parent, plus a stop when its workflow was unreadable.
Crucible passed a live Claude Code run to its first stop, the selection gate. Evidence:
[jira and crucible](../verification/jira-crucible-2026-11-19.md).
No Crucible run has reached Design, Refactor, or Test yet, and Codex and
Antigravity are covered by static checks only.

Review was added in slice 13 and passed one live Claude Code run on a seeded
branch: [review](../verification/review-2026-11-25.md). Refactor was added in
slice 14 and passed one live Claude Code run to its approval stop:
[refactor](../verification/refactor-2026-11-25.md); no run has edited code
after approval yet. Codex and Antigravity are covered by static checks only.

Route and `test` were added in slice 15. In 13 of 13 live Claude Code runs the
request took the expected route: [route](../verification/route-2026-12-11.md).
Those runs ended at the specialist's first stop.

Side by side was added in slice 17. On one scratch project, live Claude Code
runs started one agent per part for a feature on both sides, and none for small
jobs or a small review: [side by side](../verification/side-by-side-2026-12-11.md).
It costs more than one session, and finished clearly sooner only on the largest
request.
`test`, Gradle and Maven projects, Orca, both tracks of Design, Implement, or
`refactor` at the same time, Codex CLI, and Antigravity are not exercised.

Audit was added in slice 18 and passed one live Claude Code run on a scratch
repository with planted defects: [audit](../verification/audit-2026-12-11.md).
The branch question, a repository without Git, and several repositories in one
workspace are not exercised, and Codex and Antigravity are covered by static
checks only.

Implement delegation and connected verification have been exercised once, end to
end, on Cursor Agent with Compforge 1.3.1 and OOPforge 1.4.2, while Cursor Agent
was still supported: calendar Slice 1 was built by delegated specialists and the
real frontend client was proven against a running backend. See
[calendar Slice 1](../verification/calendar-slice-1-2026-08-27.md).

Consult is experimental advisory policy. Live probe evidence is in
[consult](../verification/consult-2026-08-27.md).

That is one slice of one product with one stack pair. It is evidence that the
flow works, not a guarantee for other stacks, harnesses, or later slices.

## Classification stability

A request that does not say whether its data must outlive the browser leaves the
backend track unresolved, and the selection gate asks. Measured on Claude Code
over eight runs of one request, the gate asked in 8 of 8, against 3 of 8 at
`v0.2.0`. See
[track classification](../verification/track-classification-2026-08-27.md).

Eight runs are a distribution, not a guarantee, and only one phrasing on one
harness was measured. Context, intent, and topology classification have not been
measured this way.

## Installation

`scripts/setup/install.sh` installs FuseForge into Claude Code, Codex CLI, and
Antigravity, and `scripts/setup/uninstall.sh` removes it. Both were exercised on
2026-08-27 in a throwaway `HOME` across nineteen cases and once live, including
an activation probe and a return to the prior state. Evidence:
[self-install](../verification/self-install-2026-08-27.md).

The installer creates four symlinks and writes nothing else. It never replaces a
path that is not a symlink, and never replaces a symlink owned by another
checkout without `--force`. `uninstall.sh` removes only links pointing at its own
checkout and never deletes a pack source.

`scripts/setup/bootstrap.sh` installs the *specialist* packs. In Compforge and
DomainForge that filename is the self-install entry point, so the habit transfers to
the wrong action; FuseForge itself is `install.sh`. `scripts/setup/quickstart.sh`
runs both: `install.sh`, then `bootstrap.sh --apply`, which adds only what is
missing (`FUSEFORGE_SPECIALISTS=0` skips it). Evidence:
[one-step-install-2026-12-11](../verification/one-step-install-2026-12-11.md).

Claude Code can instead install all three packs from the `forge` plugin
marketplace: `/plugin marketplace add LooSung/fuseforge`, then
`/plugin install fuseforge@forge`; the catalog declares `compforge` and
`domainforge` as its dependencies. This path is **experimental**: install, update,
removal, and positive live probes passed, but a clean negative control and a full
coordinator run from a plugin-only install are still pending. Evidence:
[marketplace-2026-11-19](../verification/marketplace-2026-11-19.md) and
[one-step-install-2026-12-11](../verification/one-step-install-2026-12-11.md).
Use one Claude Code path, not both.

`scripts/setup/update-all.sh` updates the installed packs when the user runs
it: a fetch and fast-forward-only merge, each pack's own `install.sh update`,
then each pack's doctor. It never pulls a checkout with local changes, a
detached HEAD, or no upstream branch.

Windows was checked once, and only under these conditions: Git Bash, a real
`python3` rather than the Microsoft Store alias, and native symbolic links
(`MSYS=winsymlinks:nativestrict`, in an administrator session). Nothing detects
or sets these, and without them the quickstart fails while exiting 0; see
[Windows](../setup/install.md#windows). The Claude Code activation probe was not
run there.

Not covered: Windows outside those conditions, a package registry, updating a
pack without the user running `update-all.sh`, and repairing a pack that is
already installed. Isolated `install-smoke.sh` also runs on GitHub Actions
`ubuntu-latest`. A live `install.sh` round trip has been run on macOS, and the
quickstart and `update-all.sh` once on Windows as above.

## Harness evidence

Support requires the skill-directory install in
[setup/install.md](../setup/install.md).

| Harness | Invocation | Evidence |
|---|---|---|
| Claude Code | `/fuseforge:craft …`, `/fuseforge:consult …`, `/fuseforge:crucible …`, `/fuseforge:jira …`, `/fuseforge:review …`, `/fuseforge:refactor …`, `/fuseforge:test …`, `/fuseforge:audit …` | Live Craft activation, the full coordinator flow, the Consult probe, and the one-side hand-over passed |
| Codex CLI | `Use FuseForge craft: …`, `consult: …`, `crucible: …`, `jira: …`, `review: …`, `refactor: …`, `audit: …` | Live Craft and Consult activation passed; one live Consult comparison loaded `consult.md` |
| Antigravity (app and `agy` CLI) | the same requests as Codex CLI | On the `agy` CLI, live Craft and Consult activation passed through a link in `~/.gemini/config/skills/`; the app is not exercised |

The Craft activation response is:

```text
FUSEFORGE_LOADED
Assumptions
Selection Gate
```

The Consult probe response is:

```text
FUSEFORGE_CONSULT_LOADED
Mode: answer
Write permission: none
```

A FuseForge checkout outside `$HOME` is unsupported because the canonical
workflow files then become unreadable.

Antigravity evidence is in
[antigravity](../verification/antigravity-2026-12-11.md): the activation probes
and nothing past them. The Antigravity link was added after the 2026-08-27
installer run above and is covered by the install smoke and that record.

Cursor Agent was supported through v0.13.1. Records under `docs/verification/`
that name it describe those versions.

## Specialist and stack scope

FuseForge offers only capabilities observed in compatible loaded specialist
packs. Current families are:

- Compforge: TypeScript + React with Vite or Next.js;
- DomainForge: Java Spring or Python FastAPI;
- Kotlin Spring and TypeScript NestJS backends: named as DomainForge's
  experimental stacks; no connected run is recorded;
- Rust Axum backend: accepted through DomainForge's experimental stack; static
  checks only, no live run.

FuseForge does not silently choose stacks and does not offer planned specialist
capabilities.

## Not currently implemented

- calendar slices 2 through 6;
- the one-side hand-over and `test` in Codex CLI and Antigravity;
- attaching two existing repositories as a coordinator flow; one field run
  decided the contract location and per-track approval ad hoc;
- browser-driven end-to-end coverage;
- calendar application source inside this pack, which is by design;
- production deployment;
- automatic updates (the user runs `update-all.sh`) or repair of existing
  specialist installations;
- an agent runtime, scheduler, or automatic merge of its own.

See
[released-flow acceptance](../verification/released-flow-acceptance-2026-08-27.md)
for the current evidence boundary and
[coordinator Test evidence](../verification/coordinator-test-2026-08-27.md)
for the approved checkpoint it re-verified.
