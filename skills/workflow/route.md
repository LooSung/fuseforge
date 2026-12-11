# Route

Contents: Pick the side first · Both sides: craft · Both sides: test

Status: **Experimental**.

Every Claude Code command decides which side a request belongs to before it
reads anything else. This file is the source of that rule. Each
`commands/<command>.md` carries a copy, because a plugin install asks before
every pack file it reads; `scripts/ci/check-route.py` keeps the copies equal.

## Pick the side first

Decide this before reading any other FuseForge file.

| What the request would change, or asks about | Side |
|---|---|
| Files under a `package.json` with `react` or `next` | frontend |
| Files under Gradle or Maven with Spring, Python with FastAPI, or a `package.json` with `@nestjs/core` | backend |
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

- **frontend:** invoke `compforge:<command>` with the request unchanged.
- **backend:** invoke `oopforge:<command>` with the request unchanged.
- **none:** for `jira`, invoke `oopforge:jira` the same way. Otherwise say what
  the files are and ask whether to do it without a pack.
- **both:** continue with the next section.

After a one-side hand-over the specialist's command governs alone, its
questions and stops included; ignore the rest of this file. If that command is
missing, do not do its work: name the pack to install, point to
`docs/setup/bootstrap.md`, and stop.

## Both sides: craft

When both sides already have application code and the feature has no
`docs/features/<feature-slug>/contract.md`, do this instead of
`workflow/craft.md`:

1. List the server part, the screen part, and the API between them in a few
   lines.
2. Invoke `oopforge:craft` for the server part.
3. When it reports done, invoke `compforge:craft` for the screen part, with the
   API that now exists.
4. When both sides can run here, do the connected check in
   `coordination/connected-verification.md`, citing that API instead of a
   contract revision. Otherwise say the two sides were not run together.

One part at a time, in this session. Each part's own questions and stops apply;
after the answer, finish that part and go on. The request is done only after
both parts.

## Both sides: test

1. Invoke `oopforge:test` for the server part.
2. When it reports done, invoke `compforge:test` for the screen part.

Report the two results apart. Neither shows that the two sides work together.
