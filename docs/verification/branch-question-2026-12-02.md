# Branch question before delegation, 2026-12-02

OOPforge v1.16.0 and Compforge v1.13.0 stop before the first edit on `main`,
`develop`, or the default branch and ask. A delegated specialist cannot ask the
user, so `skills/SKILL.md` now has the parent ask once per work target, with
the approval that starts a stage that edits source, and name the answer in the
delegation prompt.

## Evidence

- Static: the repository lint, every coordinator check, the bootstrap smoke,
  and the install smoke pass on the release commit.
- Specialist side, live (Claude Code 2.1.330, headless, `sonnet`): an OOPforge
  Craft session on `main` stopped and asked in 3 of 3 runs, and did not ask
  with `OOPforge branch check: off`. The specialist records of the same date
  hold the details.

## Not exercised

- No live FuseForge delegation ran with this text. Whether the parent asks at
  the approval stop, and whether a delegated specialist then keeps silent, is
  unobserved.
- Codex CLI and Cursor Agent.

`docs/setup/harness-guardrails.md` is documentation only; FuseForge ships no
hooks, permission rules, or agent definitions.
