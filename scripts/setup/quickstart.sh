#!/usr/bin/env bash
#
# FuseForge quickstart
# Clones or updates ~/.fuseforge, installs FuseForge into the harnesses it finds,
# then runs bootstrap.sh --apply so the Compforge and DomainForge specialist packs
# FuseForge delegates to are installed too. Safe to pipe from curl, and safe to
# rerun.
#
#   bash -c "$(curl -fsSL https://raw.githubusercontent.com/LooSung/fuseforge/main/scripts/setup/quickstart.sh)"
#
# Bootstrap only adds what is missing; it never updates or replaces a specialist
# pack or a link. If it is blocked, FuseForge stays installed, the blocked item is
# named, and this script exits non-zero. To update all three packs later, run
# scripts/setup/update-all.sh.
#
# Environment:
#   FUSEFORGE_HOME     Install location, default ~/.fuseforge
#   FUSEFORGE_REPO_URL Clone source, default the public GitHub repository
#   FUSEFORGE_BRANCH   Branch or tag to check out, default the remote default
#   FUSEFORGE_SPECIALISTS=0  Install FuseForge only; skip the specialist packs
#                            (COMPFORGE_HOME, DOMAINFORGE_HOME, COMPFORGE_REPO_URL,
#                            and DOMAINFORGE_REPO_URL are passed through to bootstrap)

set -euo pipefail

PACK_DIR="${FUSEFORGE_HOME:-$HOME/.fuseforge}"
REPO_URL="${FUSEFORGE_REPO_URL:-https://github.com/LooSung/fuseforge.git}"
BRANCH="${FUSEFORGE_BRANCH:-}"
SPECIALISTS="${FUSEFORGE_SPECIALISTS:-1}"

case "$SPECIALISTS" in
  0|1) ;;
  *)
    printf 'FUSEFORGE_SPECIALISTS must be 0 or 1 (got: %s)\n' "$SPECIALISTS" >&2
    exit 2
    ;;
esac

cyan() { printf '\033[36m%s\033[0m\n' "$*"; }
green() { printf '\033[32m%s\033[0m\n' "$*"; }
yellow() { printf '\033[33m%s\033[0m\n' "$*"; }
red() { printf '\033[31m%s\033[0m\n' "$*" >&2; }

for tool in git bash; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    red "$tool is required."
    exit 1
  fi
done

looks_like_fuseforge() {
  local root="$1"
  [ -f "$root/skills/SKILL.md" ] &&
    [ -f "$root/skills/workflow/craft.md" ] &&
    [ -f "$root/scripts/setup/install.sh" ]
}

cyan "==> FuseForge quickstart"
printf 'Install location: %s\n\n' "${PACK_DIR/#$HOME/~}"

if [ -e "$PACK_DIR" ] || [ -L "$PACK_DIR" ]; then
  if [ ! -d "$PACK_DIR/.git" ]; then
    red "Path exists but is not a Git checkout: $PACK_DIR"
    red "Move it aside, or set FUSEFORGE_HOME to a different location."
    exit 1
  fi
  if ! looks_like_fuseforge "$PACK_DIR"; then
    red "Path is a Git checkout but does not look like FuseForge: $PACK_DIR"
    exit 1
  fi
  cyan "--- Updating existing checkout"
  git -C "$PACK_DIR" fetch --quiet --tags origin
  if [ -n "$BRANCH" ]; then
    git -C "$PACK_DIR" checkout --quiet "$BRANCH"
  fi
  # Only fast-forward. Local commits or edits are the user's, not ours to discard.
  if git -C "$PACK_DIR" merge --ff-only --quiet '@{u}' 2>/dev/null; then
    green "Updated to $(git -C "$PACK_DIR" rev-parse --short HEAD)"
  else
    yellow "Left as is at $(git -C "$PACK_DIR" rev-parse --short HEAD); not fast-forwardable."
  fi
else
  cyan "--- Cloning"
  # Clone to a temporary path and move it into place only after it verifies, so a
  # failed clone cannot leave a half-installed pack at the real location.
  TEMP_DIR="${PACK_DIR}.quickstart-tmp.$$"
  if [ -e "$TEMP_DIR" ]; then
    red "Temporary path already exists: $TEMP_DIR"
    exit 1
  fi
  trap 'rm -rf "$TEMP_DIR"' EXIT
  mkdir -p "$(dirname "$PACK_DIR")"
  if [ -n "$BRANCH" ]; then
    git clone --quiet --branch "$BRANCH" "$REPO_URL" "$TEMP_DIR"
  else
    git clone --quiet "$REPO_URL" "$TEMP_DIR"
  fi
  if ! looks_like_fuseforge "$TEMP_DIR"; then
    red "Clone did not produce a FuseForge checkout."
    exit 1
  fi
  mv "$TEMP_DIR" "$PACK_DIR"
  trap - EXIT
  green "Cloned to ${PACK_DIR/#$HOME/~} at $(git -C "$PACK_DIR" rev-parse --short HEAD)"
fi

DISPLAY_DIR="${PACK_DIR/#$HOME/~}"

printf '\n'
FUSEFORGE_QUICKSTART=1 bash "$PACK_DIR/scripts/setup/install.sh"

if [ "$SPECIALISTS" = "1" ]; then
  printf '\n'
  cyan "==> Specialist packs (Compforge, DomainForge)"
  # stdin is closed so nothing in bootstrap can read what is left of a piped script.
  if ! bash "$PACK_DIR/scripts/setup/bootstrap.sh" --apply </dev/null; then
    printf '\n'
    red "FuseForge itself is installed. The Compforge and DomainForge specialist"
    red "packs may not be: bootstrap was blocked or failed (the blocked item is"
    red "named above). It never replaces an existing pack or link."
    red "Fix that, then run: bash $DISPLAY_DIR/scripts/setup/bootstrap.sh --apply"
    red "(without --apply it prints the plan first)"
    exit 1
  fi
fi

absolute_path() {
  case "$1" in
    /*) printf '%s' "$1" ;;
    *) printf '%s/%s' "$PWD" "$1" ;;
  esac
}

UPDATE_FUSEFORGE="$(absolute_path "$PACK_DIR")"
UPDATE_COMPFORGE="$(absolute_path "${COMPFORGE_HOME:-$HOME/.compforge}")"
UPDATE_DOMAINFORGE="$(absolute_path "${DOMAINFORGE_HOME:-$HOME/.domainforge}")"
if [ "$UPDATE_FUSEFORGE" = "$HOME/.fuseforge" ] &&
  [ "$UPDATE_COMPFORGE" = "$HOME/.compforge" ] &&
  [ "$UPDATE_DOMAINFORGE" = "$HOME/.domainforge" ]; then
  # shellcheck disable=SC2088 # printed for the user's shell to expand
  UPDATE_COMMAND="bash ~/.fuseforge/scripts/setup/update-all.sh"
  UPDATE_ALIAS="alias forge-update='$UPDATE_COMMAND'"
else
  # A one-off COMPFORGE_HOME or DOMAINFORGE_HOME is gone in the next shell, so the
  # printed command carries all three locations.
  UPDATE_COMMAND="$(printf 'FUSEFORGE_HOME=%q COMPFORGE_HOME=%q DOMAINFORGE_HOME=%q bash %q' \
    "$UPDATE_FUSEFORGE" "$UPDATE_COMPFORGE" "$UPDATE_DOMAINFORGE" \
    "$UPDATE_FUSEFORGE/scripts/setup/update-all.sh")"
  UPDATE_ALIAS="$(printf 'alias forge-update=%q' "$UPDATE_COMMAND")"
fi

printf '\n'
cyan "==> Next"
printf 'Verify:  bash %s/scripts/setup/doctor.sh\n' "$DISPLAY_DIR"
printf 'Update:  %s\n' "$UPDATE_COMMAND"
printf 'To type forge-update instead, add this line to ~/.zshrc or ~/.bashrc:\n'
printf '  %s\n' "$UPDATE_ALIAS"
if [ "$SPECIALISTS" = "1" ]; then
  printf '\nFuseForge, Compforge, and DomainForge are installed. Restart your agent, then\n'
  printf 'start with /fuseforge:craft (Claude Code) or "Use FuseForge craft: ..." (Codex, Antigravity).\n'
else
  printf 'Specialist packs:   bash %s/scripts/setup/bootstrap.sh --apply\n' "$DISPLAY_DIR"
  printf '\nFUSEFORGE_SPECIALISTS=0 skipped Compforge and DomainForge. FuseForge needs both\n'
  printf 'before a Craft request can be delegated. Bootstrap prints a plan without --apply.\n'
fi
