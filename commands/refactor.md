---
name: refactor
description: Restructure existing code in both tracks without behavior changes — each track by its own specialist's refactor rules, the API between them frozen, one approval before any edit. One-side cleanup goes to that pack's own refactor.
argument-hint: "[what to clean up]"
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

- **frontend:** invoke `compforge:refactor` with the request unchanged.
- **backend:** invoke `domainforge:refactor` with the request unchanged.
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

1. `~/.claude/skills/fuseforge/workflow/refactor.md` — skill-directory install
2. `${CLAUDE_PLUGIN_ROOT}/skills/workflow/refactor.md` — session plugin

Prefer the first path. Reading `CLAUDE_PLUGIN_ROOT` can require an extra
approval that stops a non-interactive session before the workflow loads.

If neither path can be read, stop and report which paths failed. Never edit
code without this workflow and the specialist refactor files it names.

Stop for approval before any edit. FuseForge writes no application source;
each track writes only inside its own work target.

User request:

**$ARGUMENTS**
