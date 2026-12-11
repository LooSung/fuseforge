# FuseForge — Implementation Slice 17 Plan

- Status: Capability approved 2026-12-11 by the maintainer, with
  implementation, commit, push, and release authorized.
- Amends: Discovery's and Delivery Plan §3.2's exclusion of a general-purpose
  multi-agent runtime; Design §10, "Parallel work is optional"; Delivery Plan,
  "Prefer sequential work" and "Preserve sequential execution as the
  compatibility baseline"; and slice 15's server-then-screen order in `craft`
  and `test`.

## Product-language outcome

A developer gives FuseForge a whole feature or several jobs in one request. It
splits them, asks once, and works on the parts at the same time.

## Observed

- FuseForge's rules allowed parallel work only as an optimization, so nothing
  ran side by side unless the developer asked.
- Claude Code starts background agents that can use a pack's command, and their
  questions come back to the parent as a result.
- Asking once for the split and the branch is enough: a specialist told that
  both are approved does not ask again.
- A first wording left the choice to the agent's sense of a small part, and
  started no agents in four of four scratch runs. A second, which always split,
  started them every time, and lost to one session on every request but the
  largest.

## Decisions

- Running the parts of a large request at the same time, one agent each, is the
  recommended way, and FuseForge does it without being asked.
- Parts that write the same file, compile in one Gradle or Maven module, or
  need each other's result are one part. The two sides of one feature are two
  parts once their API is fixed.
- Work of about ten files or fewer goes in order, server first: in three paired
  runs at or below that size, one session finished sooner and cost less. The
  number is a choice from those runs, not a measured limit. Asking for either
  way overrides it.
- One question covers every part. An agent asks nothing, commits nothing, and
  writes only its own files.
- The parent runs every side's tests once after the agents return, because each
  tested while another was still writing. `delegation.md` still keeps FuseForge
  from running a specialist's suite to stand in for its evidence.
- FuseForge adds no daemon, scheduler, or agent runtime of its own. It uses the
  harness's agents, or Orca's when a part needs its own branch or another kind
  of agent. The user decides every merge and push.
- `craft`, `test`, and `review` carry the rule, copied from
  `skills/workflow/route.md`, so a plugin install reads no pack file for it.
  `refactor` and `review` run their two tracks at the same time, and so do
  Design and Implement.
- In-order work stays valid where a harness cannot start agents.

## Scope

- The rule in `route.md`, its three copies, and `check-route.py`; the matching
  lines in `delegation.md`, `crucible.md`, `review.md`, `refactor.md`,
  `SKILL.md`, and `AGENTS.md`; matching docs.

## Out of scope

- Starting agents from Compforge or OOPforge.
- Separate branches or worktrees per part, and merging them.
- `consult`, `jira`, and `crucible`, which take one request at a time.

## Verification

Every check in `docs/reference/release-process.md`, with each new marker proven
to fail when removed. Then live Claude Code runs on a runnable scratch project,
each with an in-order run of the same request for comparison: time, cost, agents
started, files written by two agents, and tests.

Pass criteria for the final wording, fixed before its runs:

| Request | Expected |
|---|---|
| Three larger jobs, up to the question | A split into at least two parts that run side by side, one question, no file changed |
| A feature on both sides, asking for both at once, no read allowed outside the project | One question, then at least two agents, each on its own pack's command, no file written by two, both sides' tests run, no commit |
| Three small jobs, about five files | No agent; all three done |
| Two one-line branches to review | No agent; the seeded bug found |
| The 13 route requests of slice 15 | As recorded there |
