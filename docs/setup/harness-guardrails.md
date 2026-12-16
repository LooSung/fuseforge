# Harness guardrails for long or parallel runs

FuseForge's rules are text an agent reads. A rule that lives only in a prompt is a
promise, and over a long run or across several sessions promises drift. Before
you hand an agent more, make its result checkable without re-reading all of
it, and make the rules that hurt impossible to skip.

The loop this protects:

```text
requirement (spec, constraints) → agent (design, build)
  → automatic check (tests, build, lint) → human approval (review, pull request)
```

A failed check gets a bounded retry and a stated cause. After that it goes to a
person.

FuseForge ships none of the settings below. They belong to your harness and your
project. The names are Claude Code's; Codex CLI and Antigravity have their own
equivalents, which this page does not cover and FuseForge has not exercised.

## What to enforce

- **Block what must never happen.** A pre-tool hook (`PreToolUse`) that refuses
  `git push`, an edit under a working tree you want left alone, or a commit
  message that breaks a team rule.
- **Allow what runs constantly.** Permission allow rules for the build and test
  commands the workflow runs all the time, so an unattended run does not stall
  on a prompt.
- **Give read-only roles no write tools.** A survey or review session gets an
  agent definition whose tool list has no edit tools.
- **Keep standing rules in one place.** One project skill or command holds
  them, so each session prompt is a line and the rules have one source.

## What the pack already asks for

- [`skills/SKILL.md`](../../skills/SKILL.md) has the parent ask once, before a
  stage that edits source, whether to work on `main`, `develop`, or the default
  branch. A delegated specialist never asks.
- [`skills/coordination/delegation.md`](../../skills/coordination/delegation.md)
  keeps each track inside its own write root and rejects a result that reports
  a pass without a command and an observed result.
- The *Side by side* section of
  [`skills/workflow/route.md`](../../skills/workflow/route.md) gives each agent
  its own files and leaves commits, merges, and pushes to the parent and the
  user.
- Each specialist pack carries its own rules for long runs and parallel
  sessions (`workflow/long-run.md` in DomainForge and Compforge).


These are instructions. A hook or a permission rule is what makes one of them
hold when nobody is watching.
