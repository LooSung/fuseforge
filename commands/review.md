---
name: review
description: Review one full-stack diff, branch, or pull request with each track's specialist review rules plus cross-stack checks, without changing code. A one-side change goes to that pack's own review.
argument-hint: "[pull request, branch, or nothing for the working tree]"
---

If the user request is exactly `FUSEFORGE_ACTIVATION_PROBE`, output these three
lines and stop without reading other files:

```text
FUSEFORGE_LOADED
Assumptions
Selection Gate
```

## Pick the side first

Decide this before reading any other FuseForge file.

| What the request would change, or asks about | Side |
|---|---|
| Files under a `package.json` with `react` or `next` | frontend |
| Files under Gradle or Maven with Spring, Python with FastAPI, a `package.json` with `@nestjs/core`, or a `Cargo.toml` that lists `axum` (a workspace member counts) | backend |
| Anything else | none |

- Check the manifests first. A repository with one side needs no more reading,
  unless the request itself asks for work on the other side.
- With both sides, search for the screen, route, or name in the request; for
  review, the changed files decide.
- `both` only when the request needs work on each side, asks how the two fit
  together, or continues a feature with a
  `docs/features/<feature-slug>/contract.md`.
- No application code yet: a request for nothing but a server or an API is
  `backend`, and one that says it is frontend-only is `frontend`. Any other
  request about an app or a feature is `both`; that settles no track, so the
  selection gate still asks.
- Still two readings after the search: `ask` one question and stop.

Then write one line, before any hand-over or question:
`Route: frontend | backend | both | none | ask — <evidence>`.

- **frontend:** invoke `compforge:review` with the request unchanged.
- **backend:** invoke `domainforge:review` with the request unchanged.
- **none:** for `jira`, invoke `domainforge:jira` the same way. Otherwise say what
  the files are and ask whether to do it without a pack.
- **both:** continue with the next section.
- **several separate jobs:** pick a side for each, then follow *Side by side*
  when this file has it. Otherwise do them one at a time.

After a one-side hand-over the specialist's command governs alone, its
questions and stops included; ignore the rest of this file. If that command is
missing, do not do its work: name the pack to install, point to
`docs/setup/bootstrap.md`, and stop.

## Side by side

For several separate reviews in one request. One change that touches both sides
goes to the next section instead.

Running the parts of a large request at the same time, one agent each, is the
recommended way to work: the two sides of one feature, or separate jobs. Do it
without being asked.

1. **Split.** List the parts in a short table: the job, its side, and the files
   only it writes. Jobs that write the same file, compile in the same Gradle or
   Maven module, or need each other's result are one part. The two sides of one
   feature are two parts once you fix the API between them: method, path,
   request, response, and errors.
2. **Decide.** Two or more parts that together change more than about ten files
   run side by side. Do smaller work in order in this session, server first,
   where it finishes sooner and costs less: invoke each part's `review`, and
   start the next when it reports done. When the user asks for one way or the
   other, do that.
3. **Ask once.** Show the split and the branch to work on in one message, and
   stop. On `main`, `develop`, or the default branch, propose a new one, named
   in full (`feature/…`, `refactor/…`, or `bugfix/…`), and ask whether you
   create it or the user does. That answer covers every part. Skip this when
   the request already approved the work and the branch, or when the parts only
   read.
4. **Start one agent per part, all in the same message**, at most four at once,
   on that branch. Tell each agent:
   - to invoke `compforge:review` or `domainforge:review` first, with the
     Skill tool (neither for `none`);
   - its job in the user's words, and the API;
   - the only files it may write;
   - that the plan and the branch are approved, so it asks nothing, runs only
     its own tests, commits nothing, and returns a question as its result;
   - to report the files it changed, its test results, any API change, and
     what it could not check, with the reason.
5. **Join.** When all have returned, compare both sides with the API and send a
   mismatch back to its agent. Run every side's tests once, then give one
   result: what each part changed, what was checked, and what was not. Merging
   and pushing stay the user's decision.

If this session cannot start agents, do the parts in order. When a part needs
its own branch or another kind of agent and Orca is running, use Orca's
`orchestration` skill for it.

## Both sides

Read and execute the first path that exists:

1. `~/.claude/skills/fuseforge/workflow/review.md` — skill-directory install
2. `${CLAUDE_PLUGIN_ROOT}/skills/workflow/review.md` — session plugin

Prefer the first path. Reading `CLAUDE_PLUGIN_ROOT` can require an extra
approval that stops a non-interactive session before the workflow loads.

If neither path can be read, stop and report which paths failed. Never write a
review without this workflow and the specialist review files it names.

Review writes nothing. Never change code, tests, the shared contract, or
coordinator state.

User request:

**$ARGUMENTS**
