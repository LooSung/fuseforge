# Audit Workflow

Contents: When to use · No approval stop · Step 0 · What to change · How to change it · Commits and delivery · Do not touch · Report

Status: **Experimental**.

Audit a repository's agent instruction files against the actual code and docs,
then fix them. The only writes are those files, the docs or templates their
text moves to, and other files the change makes wrong. Never change
application source, tests, or tool settings.

Why:

- These files are read in full at the start of every session. The longer they
  are, the less reliably their rules are followed, and a wrong sentence sends
  an agent in the wrong direction.
- The goal is not a line count. It is a file that is correct, says each thing
  once, and holds only what an agent must know before it writes. Never cut a
  rule to reach a number.

## When to use

Use in any repository, with or without a frontend or a backend. This workflow
has no side, no selection gate, and no specialist: FuseForge does the audit
itself. A question about the instruction files that asks for no edit stays
Consult.

With several repositories in one workspace, audit each on its own: its own
map, its own commits, and its own line in the report.

## No approval stop

Do not stop to ask which items to apply: apply every change you verified, and
apply judgment calls when the rule is preserved. Report in the user's
language.

One question may come before the first edit. On `main`, `develop`, or the
default branch, ask once whether to work there or on a new branch named in
full by the repository's branch rules, and who creates it. Skip it without
Git, when the request already named the branch, or when the repository's
instructions turn the branch check off.

## Step 0: map the setup before changing anything

- Which instruction files exist and how they load: `CLAUDE.md`, `AGENTS.md`,
  nested copies, `@imports`, `.claude/rules/`, other tools' rule files. Follow
  imports; an imported file costs the same as inline text.
- Whether the rules are shared by several coding tools or belong to one tool
  only. If you cannot tell, assume shared.
- What can verify a claim: build config, lint/format/type settings, test
  folders, check and CI scripts, PR and commit templates, the docs folder.
- Every place that cites these instructions, by section number or by what the
  section says: code comments, tests, docs. Read each citation's sentence, not
  just the count. A section must keep the sentence it is cited for.

## What to change

1. Statements that disagree with the repository: missing files, classes,
   tests, commands; a folder diagram that differs from the tree; a state that
   is no longer true; example code that differs from the real code; defaults
   that differ from the config. Also the reverse: enforced checks the
   instructions list incompletely.
2. History that is not a rule: dates, release history, PR or ticket numbers,
   finished plans. Rewrite a finished plan as the rule it left behind. The
   "why" next to a rule stays.
3. The same thing said twice. Keep the copy that carries the reason. Leave a
   pair alone when one side is an index other files cite.
4. Detail needed only when touching one area. Move it to an existing doc or
   template and leave the rule plus one line saying when to read that doc.
5. Example code or tables that repeat a real file: replace with a pointer to
   that file, but only when the agent has to open that file anyway to do the
   task.

## How to change it

- Shared rules may move only to places every tool reads (the docs folder,
  repository templates). Use a location only one tool reads, such as
  `.claude/rules/`, only if Step 0 found the rules belong to that tool alone.
- Never renumber or remove a section. Retitling is fine when citations are by
  number.
- Write the destination first, then cut the source. Before cutting, confirm
  the destination already says it or add it there. Move text you could not
  verify word for word; add nothing to it. Follow the destination's language
  and conventions.
- When you rewrite a passage, list every instruction in the old text first and
  check each one survives.
- Keep a rule that a test enforces if the agent must know it before writing.
- Verify every change with a file or a command. If you verified half a
  sentence, change only that half.
- Fix other files your change makes wrong: a README line that points at a
  table you removed, a template that must now carry the guidance.

## Commits and delivery

- Two commits: first the changes backed by evidence, then the judgment calls
  (generic conventions shortened, plans rewritten, roadmap lines removed), so
  the second can be reverted alone. Without Git, make no commit and keep the
  two groups apart in the report.
- Run the project's full check before pushing. Follow the repository's commit
  and branch rules. Push or open a pull request only if the user said to in
  this request; otherwise stop at local commits.
- After editing, re-run the existence checks on the new file: every path, test
  name, and cited sentence.

## Do not touch

Code problems you find along the way, tool settings such as deny rules, config
outside the repository, and docs that cite sections that never existed. List
them.

## Report

- One line first: lines and bytes before and after, measured.
- What changed, grouped by the five kinds above, one line each, with the
  evidence.
- Judgment calls, named first and separately, so the user can revert them.
- What you left and why. What you could not verify. Whether checks passed.
