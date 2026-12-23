# FuseForge Install

Status: **Experimental; verified on 2026-08-27 for Claude Code and Codex CLI,
and on 2026-12-11 for Antigravity**.

FuseForge is a policy pack. Installing it means placing its canonical
[`skills/`](../../skills/) directory where a harness looks for agent skills. The
installer does that for every harness it finds, and nothing else.

## Quickstart

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/LooSung/fuseforge/main/scripts/setup/quickstart.sh)"
```

This clones or updates `~/.fuseforge`, installs FuseForge into the harnesses
present on the machine, then runs `bootstrap.sh --apply` to add Compforge and
DomainForge when they are missing. It is safe to rerun and safe to pipe from curl.
Bootstrap never updates or replaces an existing pack or link.

If bootstrap is blocked, FuseForge itself stays installed, the blocked item is
printed, and the script exits non-zero; resolve it and run
`bash ~/.fuseforge/scripts/setup/bootstrap.sh --apply`. Set
`FUSEFORGE_SPECIALISTS=0` to install FuseForge alone and skip bootstrap.

Then confirm the install:

```bash
bash ~/.fuseforge/scripts/setup/doctor.sh
```

## Update

Bootstrap never updates a specialist pack that is already installed, and the
quickstart only fast-forwards FuseForge. To update FuseForge, Compforge, and DomainForge together:

```bash
bash ~/.fuseforge/scripts/setup/update-all.sh
```

For each pack that is installed, it runs `git fetch` and
`git merge --ff-only --no-overwrite-ignore`, then that pack's
own `scripts/setup/install.sh update`, and after all three, each pack's
`doctor.sh`. A pack that is not installed is skipped with a notice. A pack with
local changes to tracked files, a detached HEAD such as a pinned release, or no
upstream branch is relinked but not pulled, and the reason is printed; nothing
is overwritten. If one pack fails, the others still run, and the script exits
non-zero and names the failed pack. FuseForge's check fails while Compforge or
DomainForge is missing, because FuseForge cannot run a feature without them. It finds the packs at `FUSEFORGE_HOME`,
`COMPFORGE_HOME`, and `DOMAINFORGE_HOME`, defaulting to `~/.fuseforge`,
`~/.compforge`, and `~/.domainforge`.

To type `forge-update` instead, add this line to `~/.zshrc` or `~/.bashrc`:

```bash
alias forge-update='bash ~/.fuseforge/scripts/setup/update-all.sh'
```

It updates only when you run it. A checkout from before `update-all.sh` existed
does not have it yet: rerun the quickstart once, which fast-forwards
`~/.fuseforge`, or in a pinned checkout check out a newer release. A plugin
marketplace install is updated from Claude Code's `/plugin` instead.

### Windows

Checked once on one Windows PC, in Git Bash, in an administrator session only.
Run as written, the quickstart fails yet exits 0 and says "installed", for two
reasons:

- `python3` is the Microsoft Store alias, not Python. Install Python 3, or turn
  off the `python3` app execution alias, so `python3` runs a real Python.
- Git Bash's default `ln -s` makes a copy instead of a link. Set
  `MSYS=winsymlinks:nativestrict`, which needs Developer Mode or an
  administrator Git Bash; only the administrator session was tried.

Then install from Git Bash:

```bash
MSYS=winsymlinks:nativestrict bash -c "$(curl -fsSL https://raw.githubusercontent.com/LooSung/fuseforge/main/scripts/setup/quickstart.sh)"
```

To update from PowerShell, add this function to `$PROFILE`. The execution
policy must allow it (`RemoteSigned`), and the full Git Bash path matters,
because a bare `bash` starts WSL:

```powershell
function forge-update { & "$env:ProgramFiles\Git\bin\bash.exe" -lc 'MSYS=winsymlinks:nativestrict bash ~/.fuseforge/scripts/setup/update-all.sh' }
```

This function exited 0, pulled a new OOPforge commit, and recreated the links
as real symbolic links. Nothing in the scripts checks `python3` or sets `MSYS`
for you. The Claude Code activation probe has not been checked on Windows.

## Claude Code plugin marketplace (experimental)

Claude Code can install all three packs from the `forge` catalog instead:
`/plugin install fuseforge@forge` also installs Compforge and DomainForge. See
[Claude Code setup](claude-code.md#plugin-marketplace-experimental).

## Install a fixed release instead

The quickstart tracks `main`. To pin a release:

```bash
git clone https://github.com/LooSung/fuseforge.git ~/.fuseforge
cd ~/.fuseforge
git checkout v0.20.1
chmod +x scripts/setup/*.sh
./scripts/setup/install.sh
./scripts/setup/doctor.sh
```

`update-all.sh` relinks a pinned checkout but does not pull it; move it to a
newer release with `git checkout` yourself.

The checkout location matters. Harnesses restrict file reads to the workspace and
the home directory, so a checkout outside `$HOME` loads `SKILL.md` but then fails
to read `skills/workflow/craft.md`. Use `~/.fuseforge` to match the sibling
`~/.compforge` and `~/.domainforge` convention.

## Installer options

```bash
./scripts/setup/install.sh             # install, skipping paths already linked
./scripts/setup/install.sh update      # remove this checkout's links, then reinstall
./scripts/setup/install.sh --force     # replace symlinks pointing elsewhere
./scripts/setup/install.sh --dry-run   # print the actions and change nothing
```

By default a harness is installed only when its config directory exists. Set
`INSTALL_CLAUDE=1`, `INSTALL_CODEX=1`, or `INSTALL_ANTIGRAVITY=1` to install
anyway. Antigravity's directory is `~/.gemini/config`.

The installer creates only these four symlinks and writes nothing else:

| Harness | Link |
|---|---|
| Claude Code | `~/.claude/skills/fuseforge`, `~/.claude/commands/fuseforge` |
| Codex CLI | `~/.codex/skills/fuseforge` |
| Antigravity | `~/.gemini/config/skills/fuseforge` |

It never replaces a path that is not a symlink, even with `--force`, and it never
replaces a symlink pointing at another checkout without `--force`.

## Manual install

`install.sh` installs FuseForge only; `quickstart.sh` is the one that also runs
bootstrap. The installer is a convenience. These commands are equivalent:

```bash
ln -s ~/.fuseforge/skills ~/.claude/skills/fuseforge
ln -s ~/.fuseforge/commands ~/.claude/commands/fuseforge
ln -s ~/.fuseforge/skills ~/.codex/skills/fuseforge
mkdir -p ~/.gemini/config/skills && ln -s ~/.fuseforge/skills ~/.gemini/config/skills/fuseforge
```

## Confirm activation

`doctor.sh` checks the pack and its links; it does not prove the skill loaded.
Run the probe for each harness you installed and expect exactly three lines:

```text
FUSEFORGE_LOADED
Assumptions
Selection Gate
```

See [`claude-code.md`](claude-code.md), [`codex.md`](codex.md), and
[`antigravity.md`](antigravity.md) for the per-harness invocation.

## Specialist packs

FuseForge delegates to Compforge and DomainForge and cannot run a feature without
them. The quickstart already installs them; after a manual `install.sh`, or after
a blocked or skipped quickstart, install them with [`bootstrap.md`](bootstrap.md):

```bash
bash ~/.fuseforge/scripts/setup/bootstrap.sh          # print a plan
bash ~/.fuseforge/scripts/setup/bootstrap.sh --apply  # create missing items only
```

Unlike Compforge and DomainForge, where `bootstrap.sh` installs the pack itself,
FuseForge's `bootstrap.sh` installs its *specialists*. FuseForge itself is
`install.sh`. FuseForge never installs or updates anything during a Craft request.

## Uninstall

```bash
bash ~/.fuseforge/scripts/setup/uninstall.sh
```

This removes only links that point at that checkout. It leaves links owned by
another checkout, paths that are not symlinks, the specialist packs, and the pack
source itself. It also removes `~/.agents/skills/fuseforge` when an earlier
version linked it for Cursor Agent. To remove the source too:

```bash
rm -rf ~/.fuseforge
```

## Unsupported install paths

`claude --plugin-dir <fuseforge-checkout>` does load the plugin, but it needs an
extra `--add-dir <fuseforge-checkout>` grant when the working directory differs
from the checkout. The skill-directory install above avoids that.

Evidence is recorded in
[released-flow acceptance](../verification/released-flow-acceptance-2026-08-27.md)
and [self-install](../verification/self-install-2026-08-27.md).
