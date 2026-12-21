# Changelog

Completed user-visible changes are recorded under `Unreleased` before a
release. This file follows [Keep a Changelog](https://keepachangelog.com/);
future plans, private backlogs, and unsupported claims do not belong here.

## [Unreleased]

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

### Removed

- Cursor Agent support. The installer no longer links
  `~/.agents/skills/fuseforge`, bootstrap no longer links the specialists
  there, and the `.cursor-plugin/` wrapper and its setup page are gone.
  `install.sh update` and `uninstall.sh` still remove the link an earlier
  version made. A specialist pack no longer needs a `.cursor-plugin/` manifest
  to count as compatible. Earlier verification records that name Cursor Agent
  stay as they were (slice 19).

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
  to `/oopforge:jira`. Codex CLI and Cursor Agent are unchanged.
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

- `/fuseforge:refactor` (Codex and Cursor: `Use FuseForge refactor:`) cleans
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

- `/fuseforge:review` (Codex and Cursor: `Use FuseForge review:`) reviews one
  finished change — pull request, branch, pasted diff, or working tree — that
  touches both tracks. Changed files are split by work target; each track runs
  its own pack's `workflow/review.md` on its files only, and the report names
  the file read. FuseForge adds only cross-stack findings: a field, status, or
  error shape the backend changed while frontend code still uses the old one,
  or a frontend call to an operation the backend does not provide, each citing
  both lines. A one-track change stops and names the specialist review; a plan
  or contract review stays Consult. It never changes code. Evidence:
  `docs/verification/review-2026-11-25.md` (slice 13).

## [0.9.2] - 2026-11-25

OOPforge's TypeScript backend stack is NestJS.

### Changed

- Craft's orientation names OOPforge's experimental Kotlin Spring and
  TypeScript NestJS stacks: OOPforge v1.15.0 removed the Next.js server-code
  stack and added NestJS. The monorepo topology no longer mentions a Next.js
  server track. FuseForge's support scope is unchanged until a connected run
  with a NestJS backend is recorded. Positioning, the sister pack tables, and
  the forge marketplace entry for OOPforge match. A live Crucible run on a
  NestJS + Next.js repository reached the scope question without a stack
  stop: `docs/verification/nestjs-selection-2026-11-25.md`.

## [0.9.1] - 2026-11-25

Tag pushes now run CI.

### Fixed

- A `v*` tag push now runs the Lint workflow, so the release readiness check
  compares the tag with the repository version, as
  `docs/reference/release-process.md` described. Until now CI ran only on
  `main` and pull requests, so the tag was checked only by hand. The release
  procedure now waits for that run before creating the GitHub Release.
  Evidence: `docs/verification/tag-ci-2026-11-25.md`.

## [0.9.0] - 2026-11-25

Narrow reading in delegation and a lower agent replacement threshold.

### Changed

- Specialist delegation carries a `read_first` field: the exact paths a
  specialist reads in full first. Beyond them, it searches only for what they
  name, reads only the needed range of target source, and quotes summaries and
  failures from command output rather than full logs. The parent reads target
  source and logs the same way, and still reads policy files, plans, the shared
  contract, and result envelopes whole.
- A long-running specialist agent is now replaced when its context passes
  about 200K tokens instead of 400K, since every request re-reads the whole
  context. This is a policy change; no run has measured its effect.
- Craft's orientation now names OOPforge's experimental Kotlin Spring and
  TypeScript Next.js stacks: the selection gate offers them only as
  experimental, and a Next.js server track in the same app uses the monorepo
  topology. FuseForge's support scope is unchanged until a connected run with
  either backend is recorded. The sister pack tables and the `forge`
  marketplace entry for OOPforge match.

## [0.8.0] - 2026-11-19

`/fuseforge:jira` and `/fuseforge:crucible`.

### Added

- `/fuseforge:jira` (slice 11): one full-stack Jira card, or the `[F.E]` and
  `[B.E]` children of one epic or story, both written as home children. The
  template is read from the loaded Compforge skill, then OOPforge; FuseForge
  keeps no copy and stops instead of reconstructing it.
- `/fuseforge:crucible` (slice 12): one slice through the gate, a plan,
  specialist Design and Implement, the connected check, specialist Refactor when
  earned, specialist Test, and a connected recheck when source changed. It keeps
  the selection gate, path confirmation, plan approval, and `rev-2` approval; an
  approved plan carries the slice past the Implement checkpoint only when that
  barrier is ready and the connected check passed.
- Refactor and Test delegation in `delegation.md`, and `check-jira.py` and
  `check-crucible.py` in CI.

## [0.7.2] - 2026-11-19

Documentation cleanup only; no behavior change.

### Removed

- Placeholder `docs/assets/`, `docs/guides/`, and `docs/proof/` READMEs that
  only reserved empty directories, and their lines in `docs/README.md`.

## [0.7.1] - 2026-11-19

Comment discipline aligned with Compforge and OOPforge.

### Changed

- `AGENTS.md`: a comment carries only a why that names, types, and checks
  cannot, anchored to an existing test or link, and is a claim rather than
  evidence; never change code or policy only to match one. Matches the
  Compforge and OOPforge comment discipline.

## [0.7.0] - 2026-11-19

Forge marketplace and shorter README, AGENTS, and CLAUDE files.

### Added

- Claude Code plugin marketplace `forge` (`.claude-plugin/marketplace.json`,
  experimental): `/plugin marketplace add LooSung/fuseforge`, then install
  `compforge@forge`, `oopforge@forge`, and `fuseforge@forge`. Plugin files sit
  outside the project, so reads need one approval or the
  `Read(~/.claude/plugins/cache/forge/**)` rule. Evidence:
  `docs/verification/marketplace-2026-11-19.md`.

### Changed

- Rewrote `README.md` and `README.ko.md` as a short page: install (all three
  packs), usage, how it works, and what is proven. Added the Forge family table.
- Reduced `AGENTS.md` to a map for agents changing this repository: layout, CI
  checks, product boundaries, and rules. Stage completion criteria moved to
  `docs/planning/checkpoints/README.md`.
- `CLAUDE.md` now imports `AGENTS.md` and adds only Claude packaging notes.

### Removed

- Twelve `docs/*.md` compatibility stubs that only pointed to their moved
  documents under `docs/planning/` and `docs/verification/`.

## [0.6.1] - 2026-11-18

### Removed

- The "accepted but not proven" status for a slice whose connected check is
  blocked. The completion rule already reports such a slice as not proven end to
  end; a separate accepted status read as approval and invited skipping the
  check. The policy check now rejects that wording.

### Fixed

- The Korean methodology guide no longer says connected verification does not
  exist, and states the current coordinator scope.

## [0.6.0] - 2026-11-18

### Added

- Authenticated backends: `rev-2` names how the connected check obtains a
  credential. An unavailable credential is recorded as `blocked — credentials`;
  browser E2E stays supplementary and never completes a slice.
- Names: specialist Design asks only about public names — endpoint paths, error
  codes, user-visible text, domain concepts — and lists internal names as
  defaults the user may override.
- Long-running delegation: a fresh agent per phase by default; replace a running
  agent after automatic summarization, ten minutes without file progress, repeated
  finished steps, or about 400K tokens of usage, and tell the user first.

### Fixed

- Implement write roots come from the confirmed frontend and backend work
  targets. They were fixed under the coordination root, which is wrong for the
  three-work-target layout.

## [0.5.0] - 2026-11-16

### Added

- Connected verification may use a harness launch skill (Claude Code: `run`)
  to start the backend, poll readiness, run the one named check, and tear down.
  The lifecycle, evidence record, and no-install rules are unchanged.
- `evals/` holds three `claude plugin eval` cases: the activation probe, the
  selection gate asking about server persistence and topology, and a read-only
  Consult answer. Each run compares the plugin against a no-plugin baseline.

### Changed

- Coordinator policy no longer names one product. The `rev-1` contract template,
  Design and Implement delegation, the stage barriers, and connected
  verification use `<feature-slug>` and the slice recorded in the approved
  contract. The calendar slice that first proved the flow stays as evidence
  under `docs/verification/`. A check keeps product names out of the policy
  files.
- `skills/SKILL.md` and the Cursor wrapper describe the whole implemented flow
  in the third person, and tell the agent to re-read policy files after context
  compaction. Long policy files open with a one-line contents list. Commands
  carry an `argument-hint`.
- The packaging check rejects SKILL.md frontmatter keys outside the Agent
  Skills spec and unquoted `: ` that would break YAML.

### Fixed

- A moved checkout left the Claude Code, Codex, and Cursor links pointing at
  the old path, so FuseForge did not load. Re-running
  `scripts/setup/install.sh --force` from the new checkout repairs them.

## [0.4.0] - 2026-08-27

### Added

- `/fuseforge:consult` is no longer a Skeleton interface. It answers
  coordination questions, compares coordinator choices, reviews shared-contract
  alignment, or writes one explicitly requested planning document. It does not
  implement product behavior, settle a silent stack or track, or impersonate
  Compforge or OOPforge Consult.

### Known limitations

- Consult `review` and `document` modes were not exercised live. One comparison
  on Codex CLI loaded the policy, started with `Mode: proposal`, and wrote
  nothing.
- Non-interactive `claude -p` still cannot read `~/.claude/skills/` without
  `--add-dir`. A granted Claude Consult chose Proposal and wrote nothing, but
  spoke before the Mode header.
- A live `install.sh` round trip has been run on macOS only. Isolated
  `install-smoke.sh` already runs on GitHub Actions `ubuntu-latest`.
- Everything carried over from `0.3.1` still stands: one calendar slice, one
  stack pair, one harness of connected evidence, and classification measured
  for one phrasing.

## [0.3.1] - 2026-08-27

### Fixed

- `doctor.sh` told a user to run `install.sh` whenever anything failed, including
  when FuseForge was installed and only the specialist packs were missing. The
  closing hint now names only the part that actually failed.
- `install.sh` and `quickstart.sh` printed the same next steps twice during a
  first install.

## [0.3.0] - 2026-08-27

### Added

- `scripts/setup/install.sh` and `scripts/setup/uninstall.sh`. FuseForge was the
  only one of the three packs with no installer; its install was a clone plus four
  symlinks typed by hand. The installer takes the sibling packs' `update`,
  `--force`, and `--dry-run` arguments and `INSTALL_CLAUDE`, `INSTALL_CODEX`, and
  `INSTALL_CURSOR` overrides.
- `scripts/setup/quickstart.sh`, a curl-able entry point that clones or updates
  `~/.fuseforge` and installs it. It installs FuseForge only and prints the
  specialist bootstrap command rather than running it.
- An install and uninstall smoke check that runs in a throwaway `HOME`, covering
  dry-run, idempotent rerun, foreign symlinks, real files at link paths, absent
  harnesses, partial installs, and a directory that is not a FuseForge checkout.

### Fixed

- `doctor.sh` inspected only the specialist packs, so it could report a ready
  environment while FuseForge itself was installed in no harness. It now reports
  FuseForge's own installation and fails when it is absent or partial.
- No setup script was executable in Git, which is why installing required a
  `chmod +x` step.
- `skills/SKILL.md` and `AGENTS.md` still said six approved implementation
  slices after `0.2.1` shipped the seventh, and the README slice table omitted it.

### Changed

- `bootstrap.sh` now states that it installs the specialist packs and that
  FuseForge itself is `install.sh`. In the sibling packs `bootstrap.sh` is the
  self-install entry point, so the name transfers to the wrong action here.
- `doctor.sh --specialists` checks the specialist packs only. `bootstrap.sh` uses
  it, so installing the specialists no longer fails on a FuseForge install that
  bootstrap was never asked to create.
- Packaging checks require the installer, uninstaller, and quickstart to exist
  and be executable, and require all three link-touching scripts to read one
  shared link plan so a path cannot be known to only some of them.

### Known limitations

- Installation was exercised on macOS only. Windows is not supported by any of
  the three packs.
- Only Claude Code was probed live after installing. Codex CLI and Cursor Agent
  links were confirmed by `doctor.sh`, which is weaker than an activation probe.
- The quickstart update path was not exercised against a remote with local
  commits present.
- Everything carried over from `0.2.1` still stands: one slice, one stack pair,
  one harness of connected evidence, and classification measured for one phrasing.

## [0.2.1] - 2026-08-27

### Fixed

- A request that did not say whether its data must outlive the browser was
  classified as frontend-only in most runs, which dropped the backend track
  without asking and took a product decision from the user. An unresolved track
  is now a selection-gate question. Measured on Claude Code, the gate asks in 8
  of 8 runs against 3 of 8 before.
- `skills/SKILL.md` required a parent-owned connected check for slice completion
  and, two sentences later, called that policy a Skeleton interface. Shipped in
  `0.2.0`.
- Nothing stopped the coordinator from emitting `Assumptions` and `Selection
  Gate` without having read the policy that defines them. An unreadable required
  policy file now stops the turn.

### Changed

- Static checks now compare `SKILL.md`'s claims about other policy files against
  the stability registry, which is the gap that let the `0.2.0` contradiction
  ship with every check passing.
- Policy assertions no longer depend on Markdown line wrapping, so rewrapping a
  paragraph cannot fail a check that its meaning still satisfies.

### Known limitations

- The classification measurement covers one request phrasing on Claude Code.
  Eight runs are a distribution, not a guarantee, and context, intent, and
  topology classification were not measured this way.
- One post-fix run omitted the "no product files have been created" sentence
  while still writing nothing.
- `skills/workflow/craft.md` is at 199 of its 200-line cap, so the next slice
  needing Craft routing must move detail into a coordination policy file.

## [0.2.0] - 2026-08-27

### Added

- Implement-stage delegation for calendar Slice 1. Specialists create source and
  install dependencies inside their own work target; FuseForge runs no package
  manager and writes no application source.
- Parent-owned connected verification. The real frontend API client must be
  proven against a running backend before a slice is reported complete, with
  polled readiness, guaranteed teardown, and an evidence record in the product
  workspace.
- `docs/verification/calendar-slice-1-2026-08-27.md` recording the first
  execution of the whole coordinator flow, including a passing connected check
  and a Design result the barrier rejected and made retry.

### Changed

- A half-finished feature can no longer read as success. When one track
  completes and the other fails, the checkpoint states that the feature does not
  work end to end and offers retry of the failed track only.
- `skills/coordination/connected-verification.md` moved from Skeleton to
  implemented policy.
- Support scope now distinguishes what has been exercised end to end from what
  remains policy only.
- The READMEs lead with what the coordinator has actually produced, with the
  one-slice, one-stack-pair limit attached to it.

### Fixed

- `doctor.sh` reported a working environment as not ready when a harness you do
  not use had no links. Readiness now requires both packs and at least one
  harness that can load them, while a partly linked harness still fails.
- `doctor.sh` reported Cursor Agent as missing the packs even when they were
  loadable. Cursor reads `~/.claude/skills/`, `~/.codex/skills/`, and
  `~/.agents/skills/`, so packs linked for Claude or Codex already reach it, and
  doctor now names the directory that supplies them.

### Known limitations

- The whole flow has been executed once, for one slice, on one harness, with one
  stack pair: React with Vite and Python FastAPI on Cursor Agent. Other stacks
  and harnesses are supported by policy, not by evidence.
- Required-track classification is still not stable across runs. No run has
  invented a stack or created a file.
- The connected check exercises the frontend transport client, not a browser, so
  rendering is covered by specialist tests only.
- FuseForge has no self-installer; install is a documented clone plus symlinks.

## [0.1.1] - 2026-08-27

### Added

- `docs/setup/install.md` with the verified skill-directory install for Claude
  Code, Codex CLI, and Cursor Agent.
- `docs/verification/released-flow-acceptance-2026-08-27.md` recording
  clean-checkout acceptance of `v0.1.0`, including live Codex activation.
- Contribution, conduct, security, pull-request, and issue guidance under
  `.github/`, including a template for reporting an overstated support claim.

### Changed

- Bootstrap and doctor now manage `~/.agents/skills/{compforge,oopforge}`
  instead of `~/.cursor/plugins/local/`, which had no observed effect on skill
  availability in Cursor Agent.
- The Claude `craft` command adapter prefers the skill-directory path so a
  non-interactive session is not stopped by a plugin-root approval prompt.
- Setup, support-scope, verification, and README harness claims now describe the
  install path that was actually verified.

### Fixed

- `cursor-agent --plugin-dir` was documented as a working install path but did
  not load the FuseForge skill.
- `claude --plugin-dir` needed an undocumented `--add-dir` grant when the
  working directory differed from the checkout.
- A checkout outside the home directory loaded the skill but could not read its
  own workflow files.
- `doctor.sh` reported a working environment as not ready.
- The selection gate could stop with the bootstrap blocker when a specialist
  pack's support-scope document was unreadable, even though the loaded
  specialist skill already stated its supported stacks.

### Known limitations

- Required-track classification is not stable across runs; a request may be
  classified as both tracks, frontend-only, or returned as a question. No run
  invented a stack or created a file.
- Calendar product source and connected frontend-to-backend evidence still have
  not been authorized or created.

## [0.1.0] - 2026-08-27

### Added

- Experimental full-stack selection, greenfield workspace, shared-contract,
  specialist Design delegation, and stage-barrier coordinator policy.
- Missing-only Compforge and OOPforge bootstrap with read-only diagnosis and
  isolated smoke coverage.
- English and Korean repository entry points with structured setup, reference,
  planning, and verification documentation.
- Repository packaging and Markdown-link lint with GitHub pull-request CI.
- MIT licensing, release-readiness checks, and a manual release process.

### Known limitations

- Codex live activation remains unverified because the isolated checkpoint
  environment returned HTTP 401; static packaging evidence passes.
- Calendar product source and connected frontend-to-backend evidence have not
  been authorized or created.
