---
name: fuseforge
description: Coordinates one full-stack feature across Compforge (frontend) and DomainForge (backend) — selection gate, confirmed greenfield workspace, shared contract, specialist Design and Implement delegation, connected client-to-backend verification, read-only consult, full-stack Jira cards, full-stack review and refactor, crucible (plan → build → refactor → test for one slice), and an audit that checks a repository's agent instruction files against its code and fixes them. Use when one feature spans a TypeScript + React frontend and a Java Spring, Python FastAPI, or experimental Kotlin Spring, TypeScript NestJS, or Rust Axum backend, to audit AGENTS.md or CLAUDE.md, or for the /fuseforge:craft, /fuseforge:consult, /fuseforge:jira, /fuseforge:review, /fuseforge:refactor, /fuseforge:crucible, and /fuseforge:audit prompts.
---

# FuseForge

Status: **Experimental**.

For `FUSEFORGE_ACTIVATION_PROBE`, output these three lines and stop without
reading other files:

```text
FUSEFORGE_LOADED
Assumptions
Selection Gate
```

For `FUSEFORGE_CONSULT_PROBE`, output these three lines and stop without
reading other files:

```text
FUSEFORGE_CONSULT_LOADED
Mode: answer
Write permission: none
```

For a FuseForge Consult request:

1. Read `workflow/consult.md`.
2. Execute only the implemented Consult workflow.
3. Never implement product behavior, change specialist source, or create a
   shared contract from Consult.

If a required Consult policy file cannot be read, stop and report which file
and why. Never reconstruct Consult from memory, and never emit `Mode` or any
other section of the Consult response contract without having read the policy
that defines it.

For a FuseForge Jira request:

1. Read `workflow/jira.md`.
2. Read the specialist Jira template it names. If neither specialist file can
   be read, stop; never reconstruct the template.
3. Write Jira issues only, and only on an explicit request.

For a FuseForge Review request — a finished change (pull request, branch, pasted
diff, or working tree) that touches both tracks:

1. Read `workflow/review.md`.
2. Read each track's specialist review file it names. If one cannot be read,
   stop that track and report the paths; never reconstruct its rules.
3. Never change code, tests, the shared contract, or coordinator state.

A review of a plan or a shared contract without a code change stays Consult.

For a FuseForge Refactor request — behavior-preserving cleanup in both tracks:

1. Read `workflow/refactor.md` and `coordination/delegation.md`.
2. Read each track's specialist refactor file it names. If one cannot be read,
   stop and report the paths; never reconstruct its rules.
3. Stop for approval before any edit. Never write application source yourself;
   each track writes only inside its own work target.

For a FuseForge Audit request — check a repository's agent instruction files
(`AGENTS.md`, `CLAUDE.md`, rule files) against its code and docs, and fix them:

1. Read `workflow/audit.md`.
2. It has no side, no selection gate, and no approval stop: apply every
   verified change without asking which. The read-only and workspace rules
   further down are Craft's and do not apply.
3. Write only instruction files, the docs or templates their text moves to,
   and files the change makes wrong. Never change application source, tests,
   or tool settings.

A question about instruction files that asks for no edit stays Consult.

For a FuseForge Crucible request:

1. Read `workflow/crucible.md`, then each stage's policy file when that stage
   starts.
2. Stop for the plan approval and the `rev-2` approval, and wherever Craft's
   own checkpoints stop.
3. Never write application source or tests; delegate them.

For a FuseForge Craft request:

1. Read `workflow/craft.md`.
2. Read `coordination/logical-workspace.md`.
3. Read `coordination/shared-contract.md`.
4. For an approved Design or Implement turn, read `coordination/delegation.md`
   and `coordination/stage-barrier.md`.
5. Before reporting a product slice complete, read
   `coordination/connected-verification.md`.
6. Execute only the implemented selection-gate, confirmed greenfield workspace,
   Design-integration, Implement-delegation, and connected-verification slices.

After context compaction, read the policy files the current step needs again
before continuing: files read earlier in the session are not re-attached.

Read narrowly in target source and logs: search first, read only the needed
range, and keep command output to summaries and failures. Read policy files,
plans, the shared contract, and result envelopes whole.

Run the parts of a large request at the same time, one agent each, where the
harness has agents. That is the recommended way: the two sides of one feature,
or separate jobs. The *Side by side* section of `workflow/route.md` says how
large, and how to split, ask once, start, and join them. Each file has one
writer, and the user decides every merge and push.

Before delegating a stage that edits source, check each work target's branch.
When it is `main`, `develop`, or the default branch, ask the user once,
together with the approval that starts the stage: work there, or on a work
branch, and who creates it. Name the answer in the prompt; a specialist never
asks it. Skip it without Git, or when the target's `AGENTS.md` turns the
specialist's branch check off.

If a required policy file cannot be read, stop and report which file and why.
Never reconstruct the workflow from memory, and never emit `Assumptions`,
`Selection Gate`, or any other section of the response contract without having
read the policy that defines it. Output shaped like the gate, produced without
the gate, is indistinguishable from the real thing to the reader.

Never settle a frontend or backend track that the request left silent. Section
2.1 of `workflow/craft.md` makes an unresolved track a user decision.

Before exact path confirmation, remain read-only. After confirmation, create
only the approved workspace directories, product-semantics contract `rev-1`,
local task state, and `.craft/` ignore entry.

Do not create frontend or backend source, initialize Git, or install
dependencies. Those belong to the specialist that owns the track, inside its own
work target, and only under an approved Implement delegation. Wire semantics
become authoritative only through the integrated checkpoint and parent-owned
`rev-2`.

A product slice is complete only after the parent-owned connected check passed
and was recorded. Never claim that a frontend client was proven against a
running backend without that record.
