# FuseForge changelog — 0.5.0 to 0.9.2

Archived from the root changelog. Newest release first.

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
