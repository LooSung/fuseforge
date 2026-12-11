# FuseForge with Cursor Agent

Status: **Experimental; live activation verified through the skill-directory
install**.

Install with [`install.md`](install.md): the quickstart links
`~/.agents/skills/fuseforge` to the canonical `skills/` directory and also installs
Compforge and OOPforge.

Invoke:

```text
Use FuseForge craft: <product request>
Use FuseForge consult: <coordination question>
Use FuseForge crucible: <one full-stack slice, plan to tested code>
Use FuseForge jira: <card request, or the parent key for child tasks>
Use FuseForge review: <pull request, branch, or nothing for the working tree>
Use FuseForge refactor: <what to clean up on the frontend and the backend>
Use FuseForge audit: <what to audit, or nothing for this repository>
```

Activation probe:

```bash
cursor-agent --trust -p "FUSEFORGE_ACTIVATION_PROBE"
cursor-agent --trust -p "FUSEFORGE_CONSULT_PROBE"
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

`cursor-agent --plugin-dir <fuseforge-checkout>` does not load the skill and is
not a supported install path. See
[`install.md`](install.md#unsupported-install-paths) for the observed behavior.

Consult is experimental advisory behavior. It does not implement product work;
use Craft for that. Current harness evidence is in
[support scope](../reference/support-scope.md) and
[consult verification](../verification/consult-2026-08-27.md).
