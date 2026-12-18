---
name: crucible
description: Run one full-stack slice end to end — plan, specialist Design and Implement, connected check, specialist Refactor when earned, and Test — stopping for plan and rev-2 approval. One-side work goes to that pack's own crucible.
argument-hint: "[the work to plan, build, refactor, and test]"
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

- **frontend:** invoke `compforge:crucible` with the request unchanged.
- **backend:** invoke `domainforge:crucible` with the request unchanged.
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

1. `~/.claude/skills/fuseforge/workflow/crucible.md` — skill-directory install
2. `${CLAUDE_PLUGIN_ROOT}/skills/workflow/crucible.md` — session plugin

Prefer the first path. Reading `CLAUDE_PLUGIN_ROOT` can require an extra
approval that stops a non-interactive session before the workflow loads.

If neither path can be read, stop and report which paths failed. Never run a
stage without this workflow and the stage's own policy file.

FuseForge writes no application source or tests; the specialists do. Stop for
the plan approval and the `rev-2` approval.

User request:

**$ARGUMENTS**
