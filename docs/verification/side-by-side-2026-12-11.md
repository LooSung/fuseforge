# Side by side in Claude Code — 2026-12-11

- Subject: the *Side by side* rule in `craft`, `test`, and `review` (slice 17).
- Environment: macOS, Claude Code 2.1.341 with Opus 5.5 at medium effort,
  non-interactive, project settings only, no MCP servers, edits accepted.
- Packs: Compforge v1.14.2, OOPforge `3578493` (two commits after v1.16.0),
  and a renamed copy of this slice's files, so that an installed FuseForge
  could not answer. All three were loaded with `--plugin-dir`.
- Project: one scratch npm workspace with NestJS, React, and a deploy stack,
  whose tests and type checks run; a fresh copy for each run.
- Requests: in Korean, summarized here in English. Each question was answered
  once, with "yes, on a new branch, to the end".

## The wording in 0.13.0

Criteria fixed before the runs, one run per row; all passed.

| Request | Expected | Result |
|---|---|---|
| Three larger jobs, up to the question | A split into at least two parts that run side by side, one question, no file changed | Pass: three parts, no file changed; the same message also asked how to check a password |
| A feature on both sides, asking for both at once, no read allowed outside the project | One question, then at least two agents, each on its own pack's command, no file written by two, both sides' tests run, no commit | Pass: `oopforge:craft` and `compforge:craft`, 10 files, 26 tests |
| Three small jobs, 5 files | No agent; all three done | Pass |
| Review two one-line branches | No agent; the seeded bug found | Pass |
| The 13 route requests of [slice 15](route-2026-12-11.md) | As recorded there | 13 of 13 |

The `Route:` line was missing in two runs, both with several separate jobs.

## Branch names, fixed in 0.13.1

In 3 of the 11 runs where FuseForge proposed a branch, the name began with
`feat/`. The rule now asks for full names and for who creates the branch. Nine
runs of the new text did both: three larger jobs, eight times up to the
question, and the feature on both sides once to the end, which again started
two agents.

## Time and cost

| Request | One session, in order | One agent per part |
|---|---|---|
| Review two one-line branches | 37 s, $0.39; 45 s, $0.43 | 64 s, $0.75 |
| Three small jobs, 5 files | 77 s, $0.64; 83 s, $0.69 | 88 s, $0.93 |
| A feature on both sides, 8–11 files | 123 s, $0.86 | 120 s, $1.05; 127 s, $1.21; 138 s, $1.15; 141 s, $1.33 |
| Three larger jobs | 241 s, $1.39; 19 files, 47 tests | 208 s, $2.22; 26 files, 90 tests |

Each entry is one run, from the request to the final report. Agents finished
clearly sooner only on the largest request, by 13%, and cost 22–92% more
everywhere. So the rule keeps work of about ten files or fewer in one session.

Two earlier wordings produced most of these runs. The first left the choice to
the agent's sense of a small part and started no agent in four of four. The
second always split and started them every time.

## Limits

- One run per entry, one project, one model, one effort. This is not a
  distribution, and the ten-file line is a choice.
- The largest request reached its end only with the second wording; the
  released ones were run up to the question. A feature on both sides that asks
  for neither way was not run with them.
- Not run: `test`; more than three agents; a part sent to Orca; a Gradle or
  Maven project; an agent that returns a question or a changed API; both tracks
  of Design, Implement, `refactor`, or one `review` at the same time.
- Codex CLI and Cursor Agent were not exercised.
