#!/usr/bin/env bash
#
# Forge update
# Updates FuseForge, Compforge, and DomainForge where they are installed: for each
# pack, git fetch and a fast-forward-only merge, then that pack's own
# `scripts/setup/install.sh update`, and finally every pack's doctor.sh. It runs
# only when the user runs it; FuseForge never updates anything during a request.
#
#   bash ~/.fuseforge/scripts/setup/update-all.sh
#
# A pack that is not installed is skipped with a notice. A pack with local
# changes, a detached HEAD (such as a pinned release), or no upstream branch is
# relinked but not pulled, and the reason is printed; nothing is overwritten,
# ignored files included. A folder that is not that pack is skipped. If one pack
# fails, the others still run, and the script exits non-zero naming it.
#
# Git never prompts: askpass is disabled and the default ssh runs with
# BatchMode=yes. A GIT_SSH_COMMAND, GIT_SSH, or global core.sshCommand of your
# own is used as is, so it must not prompt either.
#
# Environment:
#   FUSEFORGE_HOME    FuseForge checkout, default ~/.fuseforge
#   COMPFORGE_HOME    Compforge checkout, default ~/.compforge
#   DOMAINFORGE_HOME  DomainForge checkout, default ~/.domainforge

set -euo pipefail

SETUP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/setup/lib/common.sh
source "$SETUP_DIR/lib/common.sh"

PACKS="fuseforge compforge domainforge"
UPDATED=""
NOT_PULLED=""
SKIPPED=""
SKIPPED_REASON=""
FAILED=""

usage() {
  cat <<'USAGE'
Forge update

Usage:
  bash scripts/setup/update-all.sh

Updates FuseForge, Compforge, and DomainForge where they are installed: git fetch
and merge --ff-only, then each pack's install.sh update, then each pack's
doctor.sh.

Environment:
  FUSEFORGE_HOME    FuseForge checkout, default ~/.fuseforge
  COMPFORGE_HOME    Compforge checkout, default ~/.compforge
  DOMAINFORGE_HOME  DomainForge checkout, default ~/.domainforge
USAGE
}

pack_label() {
  case "$1" in
    fuseforge) printf '%s\n' "FuseForge" ;;
    compforge) printf '%s\n' "Compforge" ;;
    domainforge) printf '%s\n' "DomainForge" ;;
  esac
}

update_root() {
  case "$1" in
    fuseforge) printf '%s\n' "${FUSEFORGE_HOME:-$HOME/.fuseforge}" ;;
    *) pack_root "$1" ;;
  esac
}

append() {
  local current="$1"
  local item="$2"
  if [ -z "$current" ]; then
    printf '%s' "$item"
  else
    printf '%s, %s' "$current" "$item"
  fi
}

# A folder whose plugin manifest names another pack is not this pack, even when
# it has the same setup scripts.
is_pack() {
  local pack="$1"
  local root="$2"
  [ -f "$root/scripts/setup/install.sh" ] && [ -f "$root/scripts/setup/doctor.sh" ] &&
    grep -Eq "\"name\"[[:space:]]*:[[:space:]]*\"$pack\"" "$root/.claude-plugin/plugin.json" 2>/dev/null
}

# Returns 0 when the pack is up to date and relinked, 1 when it failed, and 2
# when it is not installed.
update_pack() {
  local pack="$1"
  local root="$2"
  local label blocker before after top changes

  label="$(pack_label "$pack")"
  cyan "==> $label (${root/#$HOME/~})"

  if [ ! -e "$root" ] && [ ! -L "$root" ]; then
    yellow "Not installed; skipped."
    return 2
  fi
  if ! is_pack "$pack" "$root"; then
    yellow "Not a $label checkout: no .claude-plugin/plugin.json naming $pack; skipped."
    SKIPPED_REASON=" (not a $label checkout)"
    return 2
  fi

  blocker=""
  if [ ! -e "$root/.git" ]; then
    blocker="not a Git checkout"
  else
    if ! top="$(git -C "$root" rev-parse --show-toplevel)"; then
      red "git rev-parse failed in $root."
      return 1
    fi
    if [ "$(cd "$top" && pwd -P)" != "$(cd "$root" && pwd -P)" ]; then
      red "Git resolves $root to the repository at $top; not updated."
      return 1
    fi
    if ! changes="$(git -C "$root" status --porcelain --untracked-files=no)"; then
      red "git status failed in $root."
      return 1
    fi
    if [ -n "$changes" ]; then
      blocker="local changes"
    elif ! git -C "$root" symbolic-ref --quiet HEAD >/dev/null; then
      blocker="detached HEAD, such as a pinned release"
    elif ! git -C "$root" rev-parse --abbrev-ref --symbolic-full-name '@{u}' >/dev/null 2>&1; then
      blocker="no upstream branch"
    fi
  fi

  if [ -n "$blocker" ]; then
    yellow "Not pulled: $blocker. Left as is at $(git -C "$root" rev-parse --short HEAD 2>/dev/null || printf '%s' '-')."
  else
    before="$(git -C "$root" rev-parse --short HEAD)"
    if ! git -C "$root" fetch --quiet </dev/null; then
      red "git fetch failed; $label was not relinked."
      return 1
    fi
    # Unlike a plain pull, this refuses to replace a local ignored file with one
    # the upstream starts tracking.
    if ! git -C "$root" merge --ff-only --no-overwrite-ignore --quiet '@{u}' </dev/null; then
      red "git merge --ff-only failed; $label was not relinked."
      return 1
    fi
    after="$(git -C "$root" rev-parse --short HEAD)"
    if [ "$before" = "$after" ]; then
      green "Already up to date at $after"
    else
      green "Pulled: $before -> $after"
    fi
  fi

  if ! bash "$root/scripts/setup/install.sh" update </dev/null; then
    red "$label install.sh update failed."
    return 1
  fi
  if [ -n "$blocker" ]; then
    NOT_PULLED="$(append "$NOT_PULLED" "$label ($blocker)")"
  fi
  return 0
}

main() {
  local pack root status label

  while [ "$#" -gt 0 ]; do
    case "$1" in
      --help|-h)
        usage
        exit 0
        ;;
      *)
        red "Unknown argument: $1"
        usage >&2
        exit 2
        ;;
    esac
  done

  if ! command -v git >/dev/null 2>&1; then
    red "git is required."
    exit 1
  fi

  # An inherited GIT_DIR or GIT_WORK_TREE would point every git -C below at one
  # other repository.
  # shellcheck disable=SC2046
  unset $(git rev-parse --local-env-vars)
  export GIT_TERMINAL_PROMPT=0 GIT_ASKPASS=/bin/false SSH_ASKPASS=/bin/false
  if [ -z "${GIT_SSH_COMMAND:-}" ] && [ -z "${GIT_SSH:-}" ] &&
    [ -z "$(git config --global --get core.sshCommand 2>/dev/null || true)" ]; then
    export GIT_SSH_COMMAND="ssh -o BatchMode=yes"
  fi

  for pack in $PACKS; do
    root="$(update_root "$pack")"
    label="$(pack_label "$pack")"
    status=0
    SKIPPED_REASON=""
    update_pack "$pack" "$root" || status=$?
    case "$status" in
      0) UPDATED="$UPDATED $pack" ;;
      2) SKIPPED="$(append "$SKIPPED" "$label$SKIPPED_REASON")" ;;
      *) FAILED="$(append "$FAILED" "$label")" ;;
    esac
    printf '\n'
  done

  # Doctors run after every pack is updated, because FuseForge's doctor also
  # inspects the specialists.
  for pack in $UPDATED; do
    root="$(update_root "$pack")"
    label="$(pack_label "$pack")"
    cyan "==> Checking $label"
    if ! bash "$root/scripts/setup/doctor.sh" </dev/null; then
      red "$label doctor.sh failed."
      FAILED="$(append "$FAILED" "$label")"
    fi
    printf '\n'
  done

  cyan "==> Summary"
  if [ -n "$SKIPPED" ]; then
    yellow "Skipped: $SKIPPED"
  fi
  if [ -n "$NOT_PULLED" ]; then
    yellow "Relinked but not pulled: $NOT_PULLED"
  fi
  if [ -n "$FAILED" ]; then
    red "Failed: $FAILED"
    exit 1
  fi
  if [ -z "$UPDATED" ]; then
    red "No Forge pack is installed."
    exit 1
  fi
  green "Done. Restart each agent to pick up changes."
}

# A merge can rewrite this file while it runs; bash has already read all of main,
# and the exit on the same line keeps it from reading any further.
main "$@"; exit
