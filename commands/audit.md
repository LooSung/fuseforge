---
name: audit
description: Check a repository's agent instruction files (AGENTS.md, CLAUDE.md, rule files) against its code and docs, then fix them — every verified change applied without asking which, in two commits. Works in any repository and has no frontend or backend side.
argument-hint: "[what to audit, or nothing for this repository]"
---

If the user request is exactly `FUSEFORGE_ACTIVATION_PROBE`, output these three
lines and stop without reading other files:

```text
FUSEFORGE_LOADED
Assumptions
Selection Gate
```

## No side

This command has no frontend or backend side. Do not pick one, and hand
nothing to Compforge or DomainForge.

Read and execute the first path that exists:

1. `~/.claude/skills/fuseforge/workflow/audit.md` — skill-directory install
2. `${CLAUDE_PLUGIN_ROOT}/skills/workflow/audit.md` — session plugin

Prefer the first path. Reading `CLAUDE_PLUGIN_ROOT` can require an extra
approval that stops a non-interactive session before the workflow loads.

If neither path can be read, stop and report which paths failed. Never edit an
instruction file without this workflow.

Do not stop to ask which items to apply. Never change application source,
tests, or tool settings.

User request:

**$ARGUMENTS**
