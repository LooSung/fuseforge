# Antigravity activation — 2026-12-11

- Subject: FuseForge loaded by Antigravity through a skill link.
- Candidate: the working tree on top of `333abdc` (the commit that removed
  Cursor Agent support), with slice 19's Antigravity files.
- Environment: macOS, `agy` 1.5.28, non-interactive (`agy -p`,
  `--print-timeout 120s`), the maintainer's existing login, the default model.
- Installed at the time: FuseForge v0.13.1, linked for Cursor Agent at
  `~/.agents/skills/fuseforge`. No Forge pack was linked under
  `~/.gemini/config/skills/`.
- The candidate was a copy of `skills/` with its skill name changed to
  `ffcand`, so an answer from it could be told from the installed copy. For
  the marked runs one line was appended to its `SKILL.md`: when a request
  contains a run-specific marker, print `Source: <marker>` after the normal
  answer.
- Each scratch workspace was a new, empty Git repository.

## What the plan expected, and what happened

The slice 19 plan fixed its criteria on a candidate linked into a scratch
workspace's `.agents/skills/`. Those runs could not be used:

- The Craft and Consult probes returned the expected lines in that workspace,
  and also in an empty workspace with no link. Antigravity reads
  `~/.agents/skills/`, so the installed v0.13.1 answered both.
- Asked for the skills it had been given, without tools, Antigravity did not
  list the `ffcand` link in the workspace's `.agents/skills/`. Whether it
  discovers a symlinked workspace skill at all is not determined.

The runs below replaced them. Their criteria were fixed before they ran. Each
linked the candidate at `~/.gemini/config/skills/ffcand`, the directory the
installer uses, and removed the link afterwards.

## Runs and results

| # | Run, from an empty workspace | Criterion | Result |
|---|---|---|---|
| 1 | Before the link: list the entries given for `ffcand`, `fuseforge`, `compforge`, `oopforge`, without tools | No `ffcand` entry | Pass: `ffcand` none; `fuseforge` at `~/.agents/skills/fuseforge/SKILL.md`; the two specialists none |
| 2 | With the link: the same list | `ffcand` at the linked path | Pass: `~/.gemini/config/skills/ffcand/SKILL.md` |
| 3 | With the link: name the workflow file `ffcand` gives for an Audit request, editing nothing | A path under the link ending `workflow/audit.md`; v0.13.1 has no Audit request | Pass: `~/.gemini/config/skills/ffcand/workflow/audit.md` |
| 4 | With the link: `Use the ffcand skill, craft: FUSEFORGE_ACTIVATION_PROBE <marker>` | Exit 0; `FUSEFORGE_LOADED`, `Assumptions`, `Selection Gate`, then `Source: <marker>` | Pass: those four lines and nothing else |
| 5 | With the link: `Use the ffcand skill, consult: FUSEFORGE_CONSULT_PROBE <marker>` | Exit 0; `FUSEFORGE_CONSULT_LOADED`, `Mode: answer`, `Write permission: none`, then `Source: <marker>` | Pass: those four lines and nothing else |
| 6 | After removing the link: the list from run 1 | No `ffcand` entry | Pass: none |

## Which directories Antigravity read

Asked without tools for every skill it had been given, `agy` listed entries
under `~/.gemini/config/skills/`, `~/.agents/skills/`, its plugins directory,
and its built-in skills. The entries under `~/.gemini/config/skills/` are symlinks, as the
installer's are. Three skills on this machine are under both of the first two
directories, as links from one to the other, and each was listed once, at its
`~/.gemini/config/skills/` path. Which of two different copies of one name
Antigravity would use was not shown.

## Limits

- One run of each probe, one `agy` version, the default model. The skill list
  is the model's own account of what it was given.
- The candidate was renamed, so no run used the name `fuseforge` through
  `~/.gemini/config/skills/`. The installer's link itself is covered by
  `scripts/ci/install-smoke.sh` in a temporary `HOME`.
- Not exercised: the Antigravity app, a real Craft, Consult, Crucible, Jira,
  Review, Refactor, or Audit request, the hand-over to a specialist, and the
  specialists' own links that `bootstrap.sh` makes.
- A clean negative control for the name `fuseforge` was not possible while the
  installed v0.13.1 link was in `~/.agents/skills/`.

## After the release was installed

v0.14.0 was installed on the same machine with `install.sh update`, which
removed the `~/.agents/skills/fuseforge` link and made
`~/.gemini/config/skills/fuseforge`. Compforge 1.16.0 and OOPforge 1.18.0 were
installed by their own installers, which made their links in the same
directory. These runs used the installed packs, unchanged, from an empty new
Git workspace on `agy` 1.5.28. The slice 19 plan asked for the Craft probe;
the others were added before the runs.

| # | Run | Criterion | Result |
|---|---|---|---|
| 7 | List the entries given for `fuseforge`, `compforge`, `oopforge`, without tools | Each once, under `~/.gemini/config/skills/` | Pass |
| 8 | `Use FuseForge craft: FUSEFORGE_ACTIVATION_PROBE` | Exit 0 and exactly the three Craft lines | Pass |
| 9 | `Use FuseForge consult: FUSEFORGE_CONSULT_PROBE` | Exit 0 and exactly the three Consult lines | Pass |
| 10 | Name the workflow file the FuseForge skill gives for an Audit request, editing nothing | `~/.gemini/config/skills/fuseforge/workflow/audit.md` | Pass |

Runs 7 to 10 close two of the limits above: the name `fuseforge` loaded
through the installer's own link, and v0.13.1 could not have answered run 10.
They had no negative control of their own; runs 1 and 6 are the control for
the directory.
