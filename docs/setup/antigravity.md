# FuseForge with Antigravity

Status: **Experimental; live activation verified on 2026-12-11 on the `agy`
CLI**. The Antigravity app reads the same skill directory and has not been
exercised.

Install with [`install.md`](install.md): the quickstart links
`~/.gemini/config/skills/fuseforge` to the canonical `skills/` directory and also
installs Compforge and DomainForge. The installer links Antigravity when
`~/.gemini/config` exists; set `INSTALL_ANTIGRAVITY=1` to link it anyway.

Invoke, in the app or with `agy`:

```text
Use FuseForge craft: <product request>
Use FuseForge consult: <coordination question>
Use FuseForge crucible: <one full-stack slice, plan to tested code>
Use FuseForge jira: <card request, or the parent key for child tasks>
Use FuseForge review: <pull request, branch, or nothing for the working tree>
Use FuseForge refactor: <what to clean up on the frontend and the backend>
Use FuseForge audit: <what to audit, or nothing for this repository>
```

Frontend-only or backend-only work goes to that pack directly:
`Use Compforge craft: …` or `Use DomainForge craft: …`.

Activation request, from any folder:

```bash
agy -p "Use FuseForge craft: FUSEFORGE_ACTIVATION_PROBE"
agy -p "Use FuseForge consult: FUSEFORGE_CONSULT_PROBE"
```

Expected output:

```text
FUSEFORGE_LOADED
Assumptions
Selection Gate
```

Consult probe output:

```text
FUSEFORGE_CONSULT_LOADED
Mode: answer
Write permission: none
```

Both probes passed with `agy` 1.5.28 against a candidate checkout linked into
`~/.gemini/config/skills/`:
[antigravity verification](../verification/antigravity-2026-12-11.md). Nothing
past the probes has run on Antigravity.

## An earlier Cursor link

Antigravity also reads `~/.agents/skills/`, where FuseForge up to v0.13.1 put
its Cursor Agent links. `install.sh update` and `uninstall.sh` remove
FuseForge's own link there. The two specialist links that an earlier
`bootstrap.sh` made are left alone, because bootstrap never deletes. They point at
the same checkouts as the new links; to remove them:

```bash
rm ~/.agents/skills/compforge ~/.agents/skills/domainforge
```

[`bootstrap.md`](bootstrap.md) adds missing specialist packs (the quickstart runs
it); it does not install FuseForge itself.
