# Jira parent and children in one turn — 2026-12-28

Claude Code only, `claude-sonnet-5-6`, no Jira connection: every run asked for
text to paste. One run per case, on candidate wording before the last edits.

| Request | Result |
|---|---|
| A new story with one `[F.E]` and one `[B.E]` child | One card, then both children in the same turn, `Home: F.E+B.E` |
| A new epic with seven children | Nothing written; asked which six to write |

Both runs read the installed specialist templates of Compforge 1.20.2 and
DomainForge 2.3.2, which still defer children to the next turn.

Not run: writing to Jira, a rewritten parent, Codex, and Antigravity.
