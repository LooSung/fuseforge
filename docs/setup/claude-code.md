# FuseForge with Claude Code

Status: **Experimental; live activation and the full coordinator flow verified
through the skill-directory install**.

Install with [`install.md`](install.md), which links
`~/.claude/skills/fuseforge` and `~/.claude/commands/fuseforge` and also installs
Compforge and DomainForge.

Invoke:

```text
/fuseforge:craft <product request>
/fuseforge:consult <coordination question>
/fuseforge:crucible <one full-stack slice, plan to tested code>
/fuseforge:jira <card request, or the parent key for child tasks>
/fuseforge:review <pull request, branch, or nothing for the working tree>
/fuseforge:refactor <what to clean up>
/fuseforge:test <what to test>
/fuseforge:audit <what to audit, or nothing for this repository>
```

Each command but `audit` first says which side the request belongs to, as in
`Route: backend — <why>`. Work on one side runs that pack's own command, so
both specialists must be installed.

Activation probe:

```text
/fuseforge:craft FUSEFORGE_ACTIVATION_PROBE
/fuseforge:consult FUSEFORGE_CONSULT_PROBE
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

## Plugin marketplace (experimental)

Instead of the skill-directory install, add the `forge` catalog and install
FuseForge; the catalog declares Compforge and DomainForge as its dependencies, so
all three packs are installed:

```text
/plugin marketplace add LooSung/fuseforge
/plugin install fuseforge@forge
```

If `forge` is already added from Compforge or DomainForge, skip the first line. If
only Compforge or DomainForge is installed, the same install adds the missing one.
`doctor.sh` and `bootstrap.sh` check script installs only, so skip them on this
path; they report plugin-installed specialists as missing.

`/fuseforge:*` commands read their workflow from the plugin
folder. Plugin files live in `~/.claude/plugins/cache/`, outside your project, so
Claude Code asks before reading them. Approve the prompt when it appears, or
add this rule to `~/.claude/settings.json` (required for `claude -p`):

```json
{ "permissions": { "allow": ["Read(~/.claude/plugins/cache/forge/**)"] } }
```

Update with `claude plugin marketplace update forge` and
`claude plugin update <name>@forge`. An update does not add the dependencies to
a FuseForge installed alone before 0.13.0; run
`claude plugin install compforge@forge` and `domainforge@forge` once. Remove with
`claude plugin uninstall <name>@forge`. Uninstalling FuseForge leaves the two
dependencies installed until `claude plugin prune`. Use one install path, not both. A full
coordinator run from a plugin-only install has not been recorded yet. Evidence
and limits: [marketplace-2026-11-19](../verification/marketplace-2026-11-19.md).

## Session plugin alternative

`claude --plugin-dir <fuseforge-checkout>` also loads the plugin, but the
canonical policy then lives outside the working directory. Add the checkout as a
readable directory or the workflow file read is denied:

```bash
claude --plugin-dir ~/.fuseforge --add-dir ~/.fuseforge
```

The skill-directory install needs no extra flags and is the recommended path.

[`bootstrap.md`](bootstrap.md) adds missing Compforge and DomainForge packs on the
skill-directory path. It does not install or update FuseForge itself.

`/fuseforge:consult` is experimental advisory behavior. It does not implement
product work; use `/fuseforge:craft` for that.
