# One-step install — 2026-12-11

- Subject: slice 16, one FuseForge install that sets up all three packs.
- Environment: macOS, Claude Code 2.1.341, isolated home folders. The real
  home was not used.

## Plugin marketplace

The `forge` catalog was added from this checkout's path. Both specialists were
fetched from their GitHub URLs in the catalog.

| Step | Result |
|---|---|
| `claude plugin install fuseforge@forge` | `(+ 2 dependencies: oopforge, compforge)`; all three enabled |
| The README's two lines, from GitHub on the day of v0.13.0 | All three installed; FuseForge's commands load |
| Update of a FuseForge 0.12.0 installed alone, from a local copy of the catalog | Updated and still loads; no pack added |
| Install of OOPforge alone | Still installs alone |
| Uninstall of FuseForge, from a local copy of the catalog | Both packs stay until `claude plugin prune` |

The dependency list sits in the catalog entry. Declared in `plugin.json`
instead, it also reached folder loads:

| Load | In `plugin.json` | In the catalog |
|---|---|---|
| `claude --plugin-dir <fuseforge>` alone | `dependency-unsatisfied`; no command loads | Loads |
| `claude plugin eval <fuseforge> --case activation-probe` | 0.00 | 1.00 |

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
