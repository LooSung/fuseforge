# FuseForge — agent notes

These notes are for agents changing **FuseForge itself**. To *use* FuseForge on a
product, follow `skills/SKILL.md` instead; it owns the workflow policy.

## What FuseForge is

A thin, experimental full-stack coordinator over
[Compforge](https://github.com/LooSung/compforge) (frontend) and
[DomainForge](https://github.com/LooSung/domainforge) (backend). It gives a developer
one feature-level workflow, one shared contract, and one integrated approval per
stage, while each specialist keeps its own scope.

Current state: Discovery, Design, Delivery Plan, Skeleton, the Implement slices
indexed in `docs/planning/implementation/README.md`, and the coordinator Test
checkpoint are approved. The whole flow ran once against a real product. Read
`docs/verification/calendar-slice-1-2026-08-27.md` before describing what
FuseForge has coordinated: one slice, one stack pair, one harness.

## Layout

| Path | Holds |
|---|---|
| `skills/SKILL.md` | Entry point; routes each request to its workflow file |
| `skills/workflow/` | `craft.md`, `consult.md`, `jira.md`, `review.md`, `refactor.md`, `audit.md`, `crucible.md`, and `route.md` |
| `skills/coordination/` | Workspace, shared contract, delegation (Design, Implement, Refactor, Test), stage barrier, connected verification |
| `skills/stability.json` | Interface maturity, explained in `docs/reference/skill-stability.md` |
| `commands/` | Claude Code entry points; each but `audit.md` carries a copy of `## Pick the side first` in `skills/workflow/route.md`, and `craft.md`, `review.md`, `test.md` also of its `## Side by side`, so edit that file first; `scripts/ci/check-route.py` keeps the copies equal |
| `.claude-plugin/`, `.codex-plugin/` | Harness packaging only; `.claude-plugin/marketplace.json` is the `forge` catalog of all three packs, kept identical across the three repositories except for which entry is `./` |
| `scripts/setup/` | `quickstart.sh` installs all three packs and `update-all.sh` updates them; `install.sh` installs FuseForge and `bootstrap.sh` the **specialists**, unlike the sibling packs; `doctor.sh` checks FuseForge and both specialists, `uninstall.sh` removes only FuseForge's links |
| `scripts/ci/` | Packaging, policy, and smoke checks |
| `docs/planning/` | Approved checkpoints and every slice's plan and evidence |
| `docs/verification/` | Packaging and behavior evidence |
| `evals/` | `claude plugin eval` suites |

## Checks

CI runs these; all must pass before a change is done:

```bash
bash -n scripts/setup/*.sh scripts/setup/lib/*.sh scripts/ci/*.sh
shellcheck scripts/setup/*.sh scripts/setup/lib/*.sh scripts/ci/*.sh
bash scripts/ci/lint-skills.sh        # packaging, skill registry, doc links
python3 scripts/ci/test-doc-links.py
python3 scripts/ci/check-release-readiness.py
python3 scripts/ci/check-selection-gate.py
python3 scripts/ci/check-workspace-contract.py
python3 scripts/ci/check-delegation-barrier.py
python3 scripts/ci/check-implement-delegation.py
python3 scripts/ci/check-connected-verification.py
python3 scripts/ci/check-consult.py
python3 scripts/ci/check-jira.py
python3 scripts/ci/check-crucible.py
python3 scripts/ci/check-review.py
python3 scripts/ci/check-refactor.py
python3 scripts/ci/check-audit.py
python3 scripts/ci/check-route.py
bash scripts/ci/bootstrap-smoke.sh
bash scripts/ci/install-smoke.sh
```

## Product boundaries

- FuseForge coordinates; it does not duplicate frontend or backend methodology.
  Compforge owns TypeScript and React discipline; DomainForge owns backend OOP/DDD
  discipline for Java Spring, Python FastAPI, and its experimental stacks.
- FuseForge never writes application source or runs a package manager.
  Specialists do that inside their own work target. Consult never implements
  product behavior. Specialist bootstrap is an explicit script, never an implicit
  Craft mutation.
- Audit is the one workflow outside full-stack coordination: in any
  repository, it checks the agent instruction files against the code and docs
  and fixes them. It writes instruction files, the docs or templates their text
  moves to, and files the change makes wrong; never application source, tests,
  or tool settings.
- The user approves product behavior in their own language. Internal terms and
  specialist contracts must not replace that checkpoint.
- The parent agent owns shared decisions and user interaction. Specialist work
  returns undecided cross-stack changes to the parent.
- Running the parts of a large request at the same time, one agent each, is the
  recommended way to work. Each file has one writer, and the API between the two
  sides of one feature is fixed first.
- FuseForge starts agents through the harness it runs in and lets the user
  decide every merge and push. It adds no daemon, scheduler, or agent runtime
  of its own.

## Rules for changing the pack

- A new capability goes through Discovery → Design → Delivery Plan → Skeleton →
  Implement → Test, with human approval between stages. Read the four approved
  checkpoints in `docs/planning/checkpoints/` before implementing behavior, and
  implement exactly one approved vertical slice at a time. Read a slice's plan before working on it
  and its evidence before reviewing it; `docs/planning/implementation/README.md`
  indexes every slice. Stage completion criteria live in
  `docs/planning/checkpoints/README.md`.
- Read `docs/reference/support-scope.md` before describing support and
  `docs/verification/README.md` before changing evidence claims. Do not describe
  later slices or unverified harnesses as implemented or supported.
- Separate observed facts, hypotheses, decisions, and open questions.
- Keep one source of truth for cross-stack semantics. Treat monorepo and
  polyrepo as distinct contexts; never assume atomic commits across repositories.
- Add no unrelated installers, CI, dependencies, or external services, and no
  calendar source.
- Skills, scripts, and enforceable policy are in English. Korean guidance lives
  in `README.ko.md` and `docs/reference/methodology.ko.md`.
- Record only completed user-visible changes in `CHANGELOG.md`. Follow
  `docs/reference/release-process.md`; automation never creates tags or GitHub
  Releases.
- Keep changes surgical and remove only artifacts created by the same change.
  Names, types, and checks carry intent; a comment carries only a why they
  cannot, anchored to an existing test or link. A comment is a claim, not
  evidence: never change code or policy only to match one.
