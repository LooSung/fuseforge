# One-step install — 2026-12-11

- Subject: slice 16, one FuseForge install that sets up all three packs.
- Environment: macOS, Claude Code 2.1.341, isolated home folders. The real
  home was not used.

## Plugin marketplace

The `forge` catalog was added from this checkout's path. Both specialists were
fetched from their GitHub URLs in the catalog.

| Step | Result |
|---|---|
| `claude plugin install fuseforge@forge` | `(+ 2 dependencies: compforge, oopforge)`; all three enabled |
| Update of an installed FuseForge 0.12.0, from a local copy of the catalog | Both packs added |
| Install of OOPforge alone, from a local copy of the catalog | Still installs alone |
| Uninstall of FuseForge, from a local copy of the catalog | Both packs stay until `claude plugin prune` |

## Quickstart

`scripts/ci/install-smoke.sh` runs it in a temporary home with local clones and
no network:

- all three packs are linked for Claude Code, Codex CLI, and Cursor Agent;
- a second run changes nothing;
- `FUSEFORGE_SPECIALISTS=0` installs FuseForge alone;
- a blocked bootstrap keeps FuseForge, names the blocked item, and exits
  non-zero;
- an unknown value of that variable is refused before anything is cloned.

## Limits

- `bootstrap.sh` links the specialists for all three harnesses, including one
  that is not installed. `install.sh` links FuseForge only into harnesses it
  finds.
- The quickstart was not run against the live GitHub remotes.
