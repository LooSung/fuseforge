---
name: jira
description: Write one full-stack Jira issue, the frontend and backend child tasks of one epic or story, or both together, from the specialist template without changing code. A one-side request goes to that pack's own jira.
argument-hint: "[card request, or the parent key for child tasks]"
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

- **frontend:** invoke `compforge:jira` with the request unchanged.
- **backend:** invoke `domainforge:jira` with the request unchanged.
- **none:** for `jira`, invoke `domainforge:jira` the same way. Otherwise say what
  the files are and ask whether to do it without a pack.
- **both:** continue with the next section.
- **several separate jobs:** pick a side for each, then follow *Side by side*
  when this file has it. Otherwise do them one at a time.

After a one-side hand-over the specialist's command governs alone, its
questions and stops included; ignore the rest of this file. If that command is
missing, do not do its work: name the pack to install, point to
`docs/setup/bootstrap.md`, and stop.

## Both sides

Read and execute the first path that exists:

1. `~/.claude/skills/fuseforge/workflow/jira.md` — skill-directory install
2. `${CLAUDE_PLUGIN_ROOT}/skills/workflow/jira.md` — session plugin

Prefer the first path. Reading `CLAUDE_PLUGIN_ROOT` can require an extra
approval that stops a non-interactive session before the workflow loads.

If neither path can be read, stop and report which paths failed. Never write a
card or a child without this workflow and the specialist template it names.

Jira issues are the only write. Never change code, tests, the shared contract,
or coordinator state.

User request:

**$ARGUMENTS**
