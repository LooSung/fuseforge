#!/usr/bin/env bash
#
# Forge update
# Updates FuseForge, Compforge, and OOPforge where they are installed: for each
# pack, a fast-forward-only git pull, then that pack's own
# `scripts/setup/install.sh update`, and finally every pack's doctor.sh. It runs
# only when the user runs it; FuseForge never updates anything during a request.
#
#   bash ~/.fuseforge/scripts/setup/update-all.sh
#
# A pack that is not installed is skipped with a notice. A pack with local
# changes, a detached HEAD (such as a pinned release), or no upstream branch is
# relinked but not pulled, and the reason is printed; nothing is overwritten. If
# one pack fails, the others still run, and the script exits non-zero naming it.
#
# Environment:
#   FUSEFORGE_HOME  FuseForge checkout, default ~/.fuseforge
#   COMPFORGE_HOME  Compforge checkout, default ~/.compforge
#   OOPFORGE_HOME   OOPforge checkout, default ~/.oopforge

set -euo pipefail

SETUP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/setup/lib/common.sh
source "$SETUP_DIR/lib/common.sh"

PACKS="fuseforge compforge oopforge"
UPDATED=""
NOT_PULLED=""
SKIPPED=""
FAILED=""

usage() {
  cat <<'USAGE'
Forge update

Usage:
  bash scripts/setup/update-all.sh

Updates FuseForge, Compforge, and OOPforge where they are installed: git pull
--ff-only, then each pack's install.sh update, then each pack's doctor.sh.

Environment:
  FUSEFORGE_HOME  FuseForge checkout, default ~/.fuseforge
  COMPFORGE_HOME  Compforge checkout, default ~/.compforge
  OOPFORGE_HOME   OOPforge checkout, default ~/.oopforge
USAGE
}

pack_label() {
  case "$1" in
    fuseforge) printf '%s\n' "FuseForge" ;;
    compforge) printf '%s\n' "Compforge" ;;
    oopforge) printf '%s\n' "OOPforge" ;;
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

# Prints why the checkout must not be pulled, or nothing when a fast-forward pull
# is safe to try.
pull_blocker() {
  local root="$1"
  if [ ! -e "$root/.git" ]; then
    printf '%s' "not a Git checkout"
  elif [ -n "$(git -C "$root" status --porcelain --untracked-files=no)" ]; then
    printf '%s' "local changes"
  elif ! git -C "$root" symbolic-ref --quiet HEAD >/dev/null; then
    printf '%s' "detached HEAD, such as a pinned release"
  elif ! git -C "$root" rev-parse --abbrev-ref --symbolic-full-name '@{u}' >/dev/null 2>&1; then
    printf '%s' "no upstream branch"
  fi
}

# Returns 0 when the pack is up to date and relinked, 1 when it failed, and 2
# when it is not installed.
update_pack() {
  local pack="$1"
  local root="$2"
  local label blocker before after

  label="$(pack_label "$pack")"
  cyan "==> $label (${root/#$HOME/~})"

  if [ ! -e "$root" ] && [ ! -L "$root" ]; then
    yellow "Not installed; skipped."
    return 2
  fi
  if [ ! -f "$root/scripts/setup/install.sh" ] || [ ! -f "$root/scripts/setup/doctor.sh" ]; then
    red "Not a $label checkout: missing scripts/setup/install.sh or doctor.sh"
    return 1
  fi

  blocker="$(pull_blocker "$root")"
  if [ -n "$blocker" ]; then
    yellow "Not pulled: $blocker. Left as is at $(git -C "$root" rev-parse --short HEAD 2>/dev/null || printf '%s' '-')."
    NOT_PULLED="$(append "$NOT_PULLED" "$label ($blocker)")"
  else
    before="$(git -C "$root" rev-parse --short HEAD)"
    # GIT_TERMINAL_PROMPT=0 makes a remote that wants credentials fail instead of
    # waiting on a prompt nobody is watching.
    if ! GIT_TERMINAL_PROMPT=0 git -C "$root" pull --ff-only --quiet </dev/null; then
      red "git pull --ff-only failed; $label was not relinked."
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

  for pack in $PACKS; do
    root="$(update_root "$pack")"
    label="$(pack_label "$pack")"
    status=0
    update_pack "$pack" "$root" || status=$?
    case "$status" in
      0) UPDATED="$UPDATED $pack" ;;
      2) SKIPPED="$(append "$SKIPPED" "$label")" ;;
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
    yellow "Not installed, skipped: $SKIPPED"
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

# A pull can rewrite this file while it runs; bash has already read all of main,
# and the exit on the same line keeps it from reading any further.
main "$@"; exit
