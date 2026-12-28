# Changelog

Completed user-visible changes are recorded under `Unreleased` before a
release. This file follows [Keep a Changelog](https://keepachangelog.com/);
future plans, private backlogs, and unsupported claims do not belong here.

## [Unreleased]

## [0.21.0] - 2026-12-28

### Changed

- `jira`: when one request asks for a new or rewritten epic or story and its
  children, questions come first, then the card, then its children in the same
  turn. Before, the children waited for the next turn. The cap of six children
  stays.

## [0.20.2] - 2026-12-23

### Changed

- The policy checks share one helper module, `scripts/ci/policy_checks.py`, and
  match sentences regardless of line wrapping. The setup pages state install,
  update, and probe output once, in `docs/setup/install.md`.

### Removed

- `docs/planning/`: finished checkpoints and slice plans. They stay in the
  v0.20.1 tag, as do the older release notes.
- `install.sh update` and `uninstall.sh` no longer remove the
  `~/.agents/skills/fuseforge` link that versions before 0.14.0 could create.

## [0.20.1] - 2026-12-23

### Changed

- The skill description, the Korean guide, and the support scope now name the
  experimental Kotlin Spring, TypeScript NestJS, and Rust Axum backends that
  Craft already accepts, so a request for one of them can find FuseForge.
  Support itself is unchanged: no connected run with any of them is recorded.
- Release notes for 0.9.2 and older moved unchanged to
  [`docs/releases/`](https://github.com/LooSung/fuseforge/tree/v0.20.1/docs/releases).

### Fixed

- The contributing guide and the release process listed only part of the checks
  CI runs; both now point to the full list in `AGENTS.md`. The contributing
  guide no longer mentions compatibility stubs that were removed.

## [0.20.0] - 2026-12-21

### Added

- **Review runs each specialist's find and verify passes.** Compforge 1.19.0
  and DomainForge 2.2.0 read a change in two blind find passes, then one verify
  pass that keeps only the findings the code confirms
  (`workflow/review-passes.md`). Since an agent FuseForge starts may not start
  more, the coordinator starts them: both tracks' two finders, four agents in
  one message, then one verifier per track. A track whose passes file says
  single (opt-out line, diff over its limit), or whose passes file cannot be
  read, runs one agent in single mode; without agents both tracks run single
  in this session. The report adds a `Passes` line. Checked by
  `check-review.py`.

## [0.19.0] - 2026-12-18

### Added

- **Rust Axum backend accepted (slice 20).** Craft no longer refuses a Rust
  backend: Rust Axum is an experimental DomainForge stack, and DomainForge
  chooses its structure. No FuseForge run has coordinated one yet. The route
  rule treats a `Cargo.toml` that lists `axum` (a workspace member counts) as
  a backend, in `route.md` and its seven command copies.
- **Rerun and staleness** in connected verification: the named check is a
  committed test that one command reruns, and a record is stale when the
  backend is replaced or re-implemented or the contract revision changes;
  a record that cannot be rerun is `not proven — manual only`. Checked by
  `check-connected-verification.py`.
- Shared contract: an OpenAPI document generated from one route table may be
  committed as the transport projection `rev-2` cites, with a freshness check
  in CI; it is still not the contract.

## [0.18.0] - 2026-12-16

### Changed

- **Breaking:** the backend specialist OOPforge is now DomainForge 2.0.0.
  FuseForge delegates to `domainforge:<command>` (`Use DomainForge …` in Codex
  and Antigravity), installs and checks `~/.domainforge` and the
  `domainforge` harness links, reads `DOMAINFORGE_HOME`,
  `DOMAINFORGE_REPO_URL`, and `DOMAINFORGE_BRANCH`, and expects the
  `DOMAINFORGE_ACTIVATION_PROBE` / `DOMAINFORGE_LOADED` markers. The old
  `oopforge` name, path, and variables are no longer read, and an OOPforge
  1.x install reports as missing, and `update-all.sh` skips it. Remove the
  old `oopforge` links and `~/.oopforge` as DomainForge's install guide shows
  ("Upgrade from OOPforge 1.x"), then run the quickstart or bootstrap again. The `forge` catalog entry is
  `domainforge`. Doctor and bootstrap tables have a wider pack column.
  Dated records keep the name OOPforge.

## [0.17.0] - 2026-12-16

### Added

- `scripts/setup/update-all.sh` updates FuseForge, Compforge, and OOPforge in
  one command: for each installed pack, `git fetch` and a fast-forward-only
  merge that never overwrites ignored files, that pack's `install.sh update`,
  then every pack's doctor. Git never prompts. It skips a pack that is not
  installed or whose plugin manifest names another pack, relinks without
  pulling a pack with local changes, a detached HEAD, or no upstream branch,
  and exits non-zero naming any pack that failed while
  the others still run. The README, install guide, and quickstart output show
  the command and an optional `forge-update` shell alias.
- The README and install guide describe the one Windows setup that was checked:
  Git Bash with a real `python3` and `MSYS=winsymlinks:nativestrict`, and a
  PowerShell `forge-update` function.

### Known limitations

- On Windows, the quickstart run as written fails yet exits 0 when `python3` is
  the Microsoft Store alias or Git Bash's `ln -s` copies instead of linking.
  Nothing checks `python3` or sets `MSYS` yet.

## [0.16.0] - 2026-12-16

### Changed

- The connected check confirms the backend's port is free before starting it.
  On a conflict it never stops the user's server or moves to another port: it
  records the check as `blocked — port in use` and stops. Teardown counts as
  done only when the started process and its children have exited and the port
  is free; anything left is reported with its PID and port.
- The connected check compares the backend's CORS allowances with the
  frontend's origin and requests. A missing allowance fails the check; one
  origin or a development proxy is recorded as CORS not applying; a comparison
  that cannot be made is recorded as `CORS not proven` without blocking
  completion. Review flags a CORS policy that misses the frontend or its error
  responses.
- Review, unless the target is a pasted diff, compares each listed file in
  every work target's Git repository before and after the track reviews and,
  on a difference, names the changed files and whether they lie inside the
  reviewed diff, without reverting them.
- Side-by-side agents (Craft, Review, Test) and specialist results in the
  delegation result envelope also report what could not be checked, and why.

## [0.15.0] - 2026-12-16

### Changed

- The integrated Design checkpoint treats backend outbound port candidates as
  internal names: backend Implement may drop or add them without a new
  contract revision while the approved wire semantics hold.

## [0.14.1] - 2026-12-14

### Changed

- The sister pack tables, positioning, and the forge marketplace entry name
  OOPforge's experimental Rust Axum stack, which OOPforge adds in v1.19.0.
- Craft's selection gate does not offer or accept a Rust backend, even when the
  loaded OOPforge names one, and points the user to OOPforge alone for it.
  FuseForge's support scope is unchanged.

## [0.14.0] - 2026-12-11

### Added

- `/fuseforge:audit` (Codex: `Use FuseForge audit:`) checks a
  repository's agent instruction files (`AGENTS.md`, `CLAUDE.md`, rule files)
  against its code and docs, then fixes them. It works in any repository, has
  no frontend or backend side, and does not stop for approval: every verified
  change is applied, and judgment calls go in a second commit that can be
  reverted alone. It never changes application source, tests, or tool
  settings (slice 18).
- Antigravity support, through one skill link. The installer links
  `~/.gemini/config/skills/fuseforge` when `~/.gemini/config` exists or
  `INSTALL_ANTIGRAVITY=1`, bootstrap links the two specialists beside it, and
  doctor checks all three. Call it as on Codex:
  `Use FuseForge <command>: <request>`. On the `agy` CLI the Craft and Consult
  activation probes passed; nothing past them has run there (slice 19).

## [0.13.1] - 2026-12-11

### Fixed

- Side by side: on `main`, `develop`, or the default branch, the one question
  now proposes a branch named in full (`feature/…`, `refactor/…`, or
  `bugfix/…`) and asks who creates it, as Compforge and OOPforge do. It could
  propose `feat/…` before.

## [0.13.0] - 2026-12-11

FuseForge is the one place to start: one install, one set of commands for either
side or both, and large work done side by side.

### Added

- `/fuseforge:test` (Claude Code only) runs the test command of the pack that
  owns the request, or both packs' test commands when it covers both sides.
- Side by side: running the parts of a large request at the same time, one agent
  each, is now the recommended way to work. In Claude Code, `craft`, `test`, and
  `review` split the request, ask once, and start the agents. Work of about ten
  files or fewer goes in order; "at the same time" or "one at a time" overrides
  that. Each file has one writer, and merging and pushing stay with the user.
  Evidence, with time and cost: `docs/verification/side-by-side-2026-12-11.md`
  (slice 17).

### Changed

- One install sets up all three packs: installing FuseForge from the `forge`
  plugin catalog also installs Compforge and OOPforge, and `quickstart.sh` adds
  the missing ones (`FUSEFORGE_SPECIALISTS=0` installs FuseForge alone).
  Evidence: `docs/verification/one-step-install-2026-12-11.md` (slice 16).
- Design, Implement, `refactor`, and a two-track `review` start both
  specialists at the same time where the harness has agents. Not exercised yet.
- The READMEs and the plugin catalog name FuseForge as the place to start.
- Claude Code: each `/fuseforge:` command first writes one `Route:` line. Work
  on one side goes to the `/compforge:` or `/oopforge:` command of the same
  name, where it used to stop and name that command. A request for neither
  side, or with two readings, gets one question; `jira` for neither side goes
  to `/oopforge:jira`. Codex CLI is unchanged.
- The rule is `skills/workflow/route.md`. Each command carries a copy, so a
  plugin install hands over without reading a pack file, and
  `scripts/ci/check-route.py` keeps the copies equal. Evidence:
  `docs/verification/route-2026-12-11.md` (slice 15).

## [0.12.0] - 2026-12-02

The parent asks the branch question once before delegating, for the specialists' new Startup step.

### Added

- `docs/setup/harness-guardrails.md`: how to enforce rules that otherwise live
  only in a prompt, with harness settings (hooks, permission rules, read-only
  agent definitions). Documentation only; FuseForge ships none of them.

### Changed

- `skills/SKILL.md`: before delegating a stage that edits source, the parent
  checks each work target's branch. On `main`, `develop`, or the default
  branch it asks the user once, together with the approval that starts the
  stage, and names the answer in the prompt. A specialist never asks it. It
  is skipped without Git, or when the target's `AGENTS.md` turns the
  specialist's branch check off.
- `docs/reference/methodology.ko.md`: the delegation section explains the
  branch question and where the long-run rules live.

## [0.11.1] - 2026-12-01

### Changed

- Review comments now explain the impact in a short paragraph and highlight one concrete, respectfully phrased request on its own line.

## [0.11.0] - 2026-11-25

`/fuseforge:refactor`.

### Added

- `/fuseforge:refactor` (Codex: `Use FuseForge refactor:`) cleans
  up existing code in both tracks without behavior changes. Each track runs its
  own pack's `workflow/refactor.md` inside its work target. FuseForge freezes
  the wire surface between the tracks — routes, request and response shapes,
  status and error codes, frontend calls — and stops once before any edit to
  show the write roots, each track's job contract, the frozen surface, and the
  test commands for before and after. A track result that changes behavior, a
  public name, or the frozen surface, or lacks the test runs, is rejected. A
  one-track or behavior-changing request stops; Crucible's stage 5 is
  unchanged. Evidence: `docs/verification/refactor-2026-11-25.md` (slice 14),
  live to the approval stop only.

## [0.10.0] - 2026-11-25

`/fuseforge:review`.

### Added

- `/fuseforge:review` (Codex: `Use FuseForge review:`) reviews one
  finished change — pull request, branch, pasted diff, or working tree — that
  touches both tracks. Changed files are split by work target; each track runs
  its own pack's `workflow/review.md` on its files only, and the report names
  the file read. FuseForge adds only cross-stack findings: a field, status, or
  error shape the backend changed while frontend code still uses the old one,
  or a frontend call to an operation the backend does not provide, each citing
  both lines. A one-track change stops and names the specialist review; a plan
  or contract review stays Consult. It never changes code. Evidence:
  `docs/verification/review-2026-11-25.md` (slice 13).

## Older releases

0.9.2 and older: [`docs/releases/` at v0.20.1](https://github.com/LooSung/fuseforge/tree/v0.20.1/docs/releases).
