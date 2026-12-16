#!/usr/bin/env bash
#
# Prove install.sh, uninstall.sh, and quickstart.sh behavior inside a throwaway
# HOME. The real home directory is never touched, and nothing uses the network:
# quickstart clones local repositories.

set -euo pipefail

PACK_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

FAKE_HOME="$WORK/home"
FAILED=0

pass() { printf 'ok    %s\n' "$1"; }
fail() {
  printf 'FAIL  %s\n' "$1"
  FAILED=1
}

reset_home() {
  rm -rf "$FAKE_HOME"
  mkdir -p "$FAKE_HOME/.claude" "$FAKE_HOME/.codex" "$FAKE_HOME/.gemini/config"
}

# A pack that satisfies inspect_pack in scripts/setup/lib/common.sh. Without one,
# doctor fails for want of specialists and a FuseForge assertion cannot tell which
# condition it actually caught.
make_fake_pack() {
  local pack="$1"
  local root="$2"
  local markers

  case "$pack" in
    compforge)
      markers="TypeScript + React COMPFORGE_ACTIVATION_PROBE COMPFORGE_LOADED Assumptions Component Contract"
      ;;
    domainforge)
      markers="Java with Spring Python with FastAPI DOMAINFORGE_ACTIVATION_PROBE DOMAINFORGE_LOADED Assumptions OOP Contract"
      ;;
  esac

  mkdir -p "$root/skills" "$root/commands" "$root/docs/reference" \
    "$root/scripts/setup" "$root/.claude-plugin" "$root/.codex-plugin"
  printf '%s\n' "$markers" >"$root/skills/SKILL.md"
  printf '{"version":"9.9.9","implemented":[],"skeleton":[]}\n' \
    >"$root/skills/stability.json"
  printf 'craft\n' >"$root/commands/craft.md"
  printf 'consult\n' >"$root/commands/consult.md"
  printf 'scope\n' >"$root/docs/reference/support-scope.md"
  printf '#!/usr/bin/env bash\nexit 0\n' >"$root/scripts/setup/install.sh"
  printf '#!/usr/bin/env bash\nexit 0\n' >"$root/scripts/setup/doctor.sh"
  chmod +x "$root/scripts/setup/install.sh" "$root/scripts/setup/doctor.sh"
  for plugin in .claude-plugin .codex-plugin; do
    printf '{"name":"%s","version":"9.9.9"}\n' "$pack" >"$root/$plugin/plugin.json"
  done
}

install_fake_specialists() {
  local pack root
  for pack in compforge domainforge; do
    root="$FAKE_HOME/.$pack"
    make_fake_pack "$pack" "$root"
    mkdir -p "$FAKE_HOME/.claude/skills" "$FAKE_HOME/.claude/commands" \
      "$FAKE_HOME/.codex/skills"
    ln -s "$root/skills" "$FAKE_HOME/.claude/skills/$pack"
    ln -s "$root/commands" "$FAKE_HOME/.claude/commands/$pack"
    ln -s "$root/skills" "$FAKE_HOME/.codex/skills/$pack"
  done
}

run_doctor() {
  env HOME="$FAKE_HOME" COMPFORGE_HOME="$FAKE_HOME/.compforge" \
    DOMAINFORGE_HOME="$FAKE_HOME/.domainforge" \
    bash "$PACK_DIR/scripts/setup/doctor.sh" "$@" >"$WORK/out" 2>&1
}

run_install() {
  env HOME="$FAKE_HOME" bash "$PACK_DIR/scripts/setup/install.sh" "$@" >"$WORK/out" 2>&1
}

run_uninstall() {
  env HOME="$FAKE_HOME" bash "$PACK_DIR/scripts/setup/uninstall.sh" >"$WORK/out" 2>&1
}

tree_snapshot() {
  find "$FAKE_HOME" | sort
}

expected_links() {
  printf '%s\n' \
    "$FAKE_HOME/.claude/skills/fuseforge" \
    "$FAKE_HOME/.claude/commands/fuseforge" \
    "$FAKE_HOME/.codex/skills/fuseforge" \
    "$FAKE_HOME/.gemini/config/skills/fuseforge"
}

printf '==> FuseForge install smoke\n\n'

# 1. --dry-run must change nothing.
reset_home
before="$(tree_snapshot)"
run_install --dry-run
after="$(tree_snapshot)"
if [ "$before" = "$after" ]; then
  pass "--dry-run changes nothing"
else
  fail "--dry-run modified the tree"
fi
if grep -q "would link" "$WORK/out"; then
  pass "--dry-run reports the actions it would take"
else
  fail "--dry-run printed no planned actions"
fi

# 2. Install creates exactly the four expected links and nothing else.
reset_home
run_install
missing=0
while read -r link; do
  if [ ! -L "$link" ]; then
    missing=1
    printf '      missing link: %s\n' "$link"
  fi
done <<<"$(expected_links)"
if [ "$missing" -eq 0 ]; then
  pass "install creates all four links"
else
  fail "install did not create every link"
fi

actual_count="$(find "$FAKE_HOME" -type l | wc -l | tr -d ' ')"
if [ "$actual_count" = "4" ]; then
  pass "install creates no extra symlink"
else
  fail "expected 4 symlinks, found $actual_count"
fi

if [ "$(readlink "$FAKE_HOME/.claude/skills/fuseforge")" = "$PACK_DIR/skills" ]; then
  pass "link points at this checkout"
else
  fail "link does not point at this checkout"
fi

# 3. Rerunning is safe and reports already-linked.
before="$(tree_snapshot)"
run_install
after="$(tree_snapshot)"
if [ "$before" = "$after" ] && grep -q "Already linked" "$WORK/out"; then
  pass "rerun is idempotent and says so"
else
  fail "rerun was not idempotent"
fi

# 4. A foreign symlink is preserved without --force.
reset_home
mkdir -p "$FAKE_HOME/.claude/skills" "$WORK/other"
ln -s "$WORK/other" "$FAKE_HOME/.claude/skills/fuseforge"
run_install
if [ "$(readlink "$FAKE_HOME/.claude/skills/fuseforge")" = "$WORK/other" ]; then
  pass "foreign symlink preserved without --force"
else
  fail "foreign symlink was replaced without --force"
fi

# 5. --force replaces a foreign symlink.
run_install --force
if [ "$(readlink "$FAKE_HOME/.claude/skills/fuseforge")" = "$PACK_DIR/skills" ]; then
  pass "--force replaces a foreign symlink"
else
  fail "--force did not replace the foreign symlink"
fi

# 6. A real file at a link path is never replaced, even with --force.
reset_home
mkdir -p "$FAKE_HOME/.codex/skills"
printf 'user content\n' >"$FAKE_HOME/.codex/skills/fuseforge"
run_install --force
if [ -f "$FAKE_HOME/.codex/skills/fuseforge" ] &&
  [ "$(cat "$FAKE_HOME/.codex/skills/fuseforge")" = "user content" ]; then
  pass "a real file is never replaced, even with --force"
else
  fail "a real file was destroyed"
fi

# 7. Absent harness directories are skipped rather than created.
reset_home
rm -rf "$FAKE_HOME/.codex" "$FAKE_HOME/.gemini"
run_install
if [ ! -e "$FAKE_HOME/.codex" ] && [ ! -e "$FAKE_HOME/.gemini" ]; then
  pass "absent harness directories are not created"
else
  fail "install created a harness directory that did not exist"
fi

# 8. An override installs into an absent harness.
reset_home
rm -rf "$FAKE_HOME/.codex"
env HOME="$FAKE_HOME" INSTALL_CODEX=1 bash "$PACK_DIR/scripts/setup/install.sh" \
  >"$WORK/out" 2>&1
if [ -L "$FAKE_HOME/.codex/skills/fuseforge" ]; then
  pass "INSTALL_CODEX=1 installs into an absent harness"
else
  fail "INSTALL_CODEX=1 did not install"
fi

reset_home
rm -rf "$FAKE_HOME/.gemini"
env HOME="$FAKE_HOME" INSTALL_ANTIGRAVITY=1 bash "$PACK_DIR/scripts/setup/install.sh" \
  >"$WORK/out" 2>&1
if [ "$(readlink "$FAKE_HOME/.gemini/config/skills/fuseforge" 2>/dev/null)" = "$PACK_DIR/skills" ]; then
  pass "INSTALL_ANTIGRAVITY=1 installs into an absent harness"
else
  fail "INSTALL_ANTIGRAVITY=1 did not install"
fi

# 9. Uninstall removes its own links and keeps a foreign one and the source.
reset_home
run_install
ln -s "$WORK/other" "$FAKE_HOME/.codex/skills/other-pack"
run_uninstall
remaining="$(find "$FAKE_HOME" -type l -name fuseforge | wc -l | tr -d ' ')"
if [ "$remaining" = "0" ]; then
  pass "uninstall removes every own link"
else
  fail "uninstall left $remaining own link(s)"
fi
if [ -L "$FAKE_HOME/.codex/skills/other-pack" ]; then
  pass "uninstall leaves an unrelated link alone"
else
  fail "uninstall removed an unrelated link"
fi
if [ -f "$PACK_DIR/skills/SKILL.md" ]; then
  pass "uninstall does not delete the pack source"
else
  fail "uninstall damaged the pack source"
fi

# 10. Uninstall keeps a link owned by a different checkout.
reset_home
mkdir -p "$FAKE_HOME/.claude/skills"
ln -s "$WORK/other" "$FAKE_HOME/.claude/skills/fuseforge"
run_uninstall
if [ -L "$FAKE_HOME/.claude/skills/fuseforge" ]; then
  pass "uninstall keeps a link owned by another checkout"
else
  fail "uninstall removed another checkout's link"
fi

# 11. update reinstalls from a clean state.
reset_home
run_install
env HOME="$FAKE_HOME" bash "$PACK_DIR/scripts/setup/install.sh" update >"$WORK/out" 2>&1
actual_count="$(find "$FAKE_HOME" -type l | wc -l | tr -d ' ')"
if [ "$actual_count" = "4" ]; then
  pass "update leaves exactly the four links"
else
  fail "update left $actual_count symlinks"
fi

# 11b. update removes the link an earlier FuseForge made for Cursor Agent, and
# keeps a neighbor that is not its own.
reset_home
mkdir -p "$FAKE_HOME/.agents/skills"
ln -s "$PACK_DIR/skills" "$FAKE_HOME/.agents/skills/fuseforge"
ln -s "$WORK/other" "$FAKE_HOME/.agents/skills/other-pack"
env HOME="$FAKE_HOME" bash "$PACK_DIR/scripts/setup/install.sh" update >"$WORK/out" 2>&1
if [ ! -e "$FAKE_HOME/.agents/skills/fuseforge" ] && [ ! -L "$FAKE_HOME/.agents/skills/fuseforge" ] &&
  [ -L "$FAKE_HOME/.agents/skills/other-pack" ]; then
  pass "update removes the earlier Cursor link and nothing beside it"
else
  fail "update did not clean up the earlier Cursor link"
fi

# 12. With the specialists satisfied, doctor must pass. This pins the baseline the
# next two assertions depend on; without it they could pass for the wrong reason.
reset_home
install_fake_specialists
run_install
if run_doctor; then
  pass "doctor passes with FuseForge and both specialists installed"
else
  fail "doctor failed on a fully installed environment"
fi

# 13. Removing only the FuseForge links must fail doctor, with the specialists
# still satisfied, so the failure can only come from the FuseForge check.
run_uninstall
if run_doctor; then
  fail "doctor passed while only FuseForge was missing"
else
  if grep -q "FuseForge is not installed in any harness" "$WORK/out"; then
    pass "doctor fails on a missing FuseForge install alone"
  else
    fail "doctor failed without naming the FuseForge install"
  fi
fi

# 14. A partial FuseForge install is a defect, again with specialists satisfied.
reset_home
install_fake_specialists
run_install
rm "$FAKE_HOME/.claude/commands/fuseforge"
if run_doctor; then
  fail "doctor passed on a partial FuseForge install"
else
  if grep -q "FuseForge is partly installed" "$WORK/out"; then
    pass "doctor reports a partial install as a defect"
  else
    fail "doctor failed without naming the partial install"
  fi
fi

# 15. --specialists must pass with the specialists satisfied and FuseForge absent,
# because bootstrap.sh calls it and was not asked to install FuseForge.
reset_home
install_fake_specialists
if run_doctor --specialists; then
  if grep -q "FuseForge is not installed" "$WORK/out"; then
    fail "--specialists reported the FuseForge install it was told to skip"
  else
    pass "--specialists passes with FuseForge absent"
  fi
else
  fail "--specialists failed with both specialists satisfied"
fi

# 16. A non-FuseForge directory must be refused by the checkout guard by name.
# Asserting the message matters: link_path would also stop on a missing source, so
# a weaker assertion would pass even with the guard deleted.
reset_home
FAKE_PACK="$WORK/not-fuseforge"
rm -rf "$FAKE_PACK"
mkdir -p "$FAKE_PACK/scripts/setup/skills" "$FAKE_PACK/commands"
cp "$PACK_DIR/scripts/setup/install.sh" "$FAKE_PACK/scripts/setup/install.sh"
cp -r "$PACK_DIR/scripts/setup/lib" "$FAKE_PACK/scripts/setup/lib"
# Give it the directories a link would need, so only the guard can reject it.
mkdir -p "$FAKE_PACK/skills"
if env HOME="$FAKE_HOME" bash "$FAKE_PACK/scripts/setup/install.sh" >"$WORK/out" 2>&1; then
  fail "install accepted a directory that is not a FuseForge checkout"
elif ! grep -q "Not a FuseForge checkout" "$WORK/out"; then
  fail "install rejected the directory without the checkout guard"
elif [ "$(find "$FAKE_HOME" -type l | wc -l | tr -d ' ')" != "0" ]; then
  fail "install created links from a non-FuseForge checkout"
else
  pass "install refuses a non-FuseForge checkout without touching HOME"
fi

# 17-20. quickstart.sh installs FuseForge and both specialists from one command.
# Every clone source is a local repository, so no network is used.
git_commit_all() {
  git -C "$1" init -q
  git -C "$1" add -A
  git -C "$1" -c user.name="FuseForge Smoke" -c user.email="smoke@example.invalid" \
    commit -q -m fixture
}

make_fake_remote() {
  local pack="$1"
  local root="$2"
  make_fake_pack "$pack" "$root"
  # A fake installer that really links, as the real specialist installers do.
  cat >"$root/scripts/setup/install.sh" <<EOF
#!/usr/bin/env bash
set -euo pipefail
ROOT="\$(cd "\$(dirname "\${BASH_SOURCE[0]}")/../.." && pwd)"
mkdir -p "\$HOME/.claude/skills" "\$HOME/.claude/commands" "\$HOME/.codex/skills"
for link in "\$HOME/.claude/skills/$pack|skills" "\$HOME/.claude/commands/$pack|commands" \\
  "\$HOME/.codex/skills/$pack|skills"; do
  [ -L "\${link%%|*}" ] || ln -s "\$ROOT/\${link##*|}" "\${link%%|*}"
done
EOF
  git_commit_all "$root"
}

FF_REMOTE="$WORK/remotes/fuseforge"
mkdir -p "$FF_REMOTE"
# The checkout under test, uncommitted edits included.
git -C "$PACK_DIR" ls-files --cached --others --exclude-standard |
  while IFS= read -r file; do
    if [ -e "$PACK_DIR/$file" ]; then printf '%s\n' "$file"; fi
  done >"$WORK/ff-files"
tar -C "$PACK_DIR" -cf - -T "$WORK/ff-files" | tar -C "$FF_REMOTE" -xf -
git_commit_all "$FF_REMOTE"
make_fake_remote compforge "$WORK/remotes/compforge"
make_fake_remote domainforge "$WORK/remotes/domainforge"

run_quickstart() {
  env -u COMPFORGE_HOME -u DOMAINFORGE_HOME -u FUSEFORGE_BRANCH -u FUSEFORGE_SPECIALISTS \
    HOME="$FAKE_HOME" \
    FUSEFORGE_HOME="$FAKE_HOME/.fuseforge" \
    FUSEFORGE_REPO_URL="$FF_REMOTE" \
    COMPFORGE_REPO_URL="$WORK/remotes/compforge" \
    DOMAINFORGE_REPO_URL="$WORK/remotes/domainforge" \
    "$@" bash "$PACK_DIR/scripts/setup/quickstart.sh" </dev/null >"$WORK/out" 2>&1
}

link_snapshot() {
  find "$FAKE_HOME" -type l | sort | while IFS= read -r link; do
    printf '%s -> %s\n' "$link" "$(readlink "$link")"
  done
}

# 17. A fresh run links all three packs in Claude Code, Codex, and Antigravity.
reset_home
if run_quickstart; then
  missing=0
  for pack in fuseforge compforge domainforge; do
    for link in .claude/skills/$pack .claude/commands/$pack .codex/skills/$pack \
      .gemini/config/skills/$pack; do
      if [ ! -L "$FAKE_HOME/$link" ]; then
        missing=1
        printf '      missing link: %s\n' "$link"
      fi
    done
  done
  if [ "$missing" -eq 0 ] && [ "$(link_snapshot | wc -l | tr -d ' ')" = "12" ] &&
    [ "$(readlink "$FAKE_HOME/.claude/skills/fuseforge")" = "$FAKE_HOME/.fuseforge/skills" ]; then
    pass "quickstart links FuseForge and both specialists everywhere"
    if grep -q "alias forge-update='bash ~/.fuseforge/scripts/setup/update-all.sh'" "$WORK/out"; then
      pass "quickstart prints the update command and its alias"
    else
      fail "quickstart did not print the forge-update alias"
    fi
  else
    fail "quickstart did not produce exactly the twelve expected links"
  fi
else
  fail "quickstart failed on a clean home"
fi

# 18. A second run changes nothing and exits 0.
before="$(link_snapshot)"
if run_quickstart && [ "$before" = "$(link_snapshot)" ] &&
  grep -q "Already linked" "$WORK/out" && grep -q "No changes required." "$WORK/out"; then
  pass "quickstart rerun is clean and changes nothing"
else
  fail "quickstart rerun was not clean"
fi

# 18b. Without ~/.gemini/config, the quickstart links nothing for Antigravity
# and does not create the directory.
reset_home
rm -rf "$FAKE_HOME/.gemini"
if run_quickstart && [ ! -e "$FAKE_HOME/.gemini" ] &&
  [ "$(link_snapshot | wc -l | tr -d ' ')" = "9" ]; then
  pass "quickstart leaves an absent Antigravity alone"
else
  fail "quickstart touched ~/.gemini on a machine without Antigravity"
fi

# 19. FUSEFORGE_SPECIALISTS=0 installs FuseForge alone.
reset_home
if run_quickstart FUSEFORGE_SPECIALISTS=0 &&
  [ "$(link_snapshot | wc -l | tr -d ' ')" = "4" ] &&
  [ ! -e "$FAKE_HOME/.compforge" ] && [ ! -e "$FAKE_HOME/.domainforge" ]; then
  pass "FUSEFORGE_SPECIALISTS=0 installs FuseForge alone"
else
  fail "FUSEFORGE_SPECIALISTS=0 did not stop at FuseForge"
fi

# 20. A blocked bootstrap leaves FuseForge installed, preserves the blocker, says
# so, and exits non-zero.
reset_home
mkdir -p "$FAKE_HOME/.claude/skills"
ln -s "$WORK/other" "$FAKE_HOME/.claude/skills/compforge"
if run_quickstart; then
  fail "quickstart exited 0 while bootstrap was blocked"
elif ! grep -q "FuseForge itself is installed" "$WORK/out" ||
  ! grep -q "bootstrap.sh --apply" "$WORK/out"; then
  fail "quickstart did not explain the blocked specialists and the command to run"
elif [ ! -L "$FAKE_HOME/.claude/skills/fuseforge" ] ||
  [ "$(readlink "$FAKE_HOME/.claude/skills/compforge")" != "$WORK/other" ] ||
  [ -e "$FAKE_HOME/.domainforge" ]; then
  fail "a blocked quickstart lost FuseForge, replaced the blocker, or changed the specialists"
else
  pass "a blocked bootstrap keeps FuseForge, preserves the blocker, and exits non-zero"
fi

# 21. A bad opt-out value is refused before anything is cloned.
reset_home
if run_quickstart FUSEFORGE_SPECIALISTS=2; then
  fail "quickstart accepted FUSEFORGE_SPECIALISTS=2"
elif [ -e "$FAKE_HOME/.fuseforge" ]; then
  fail "quickstart cloned before validating FUSEFORGE_SPECIALISTS"
else
  pass "quickstart refuses a bad FUSEFORGE_SPECIALISTS value first"
fi

# 22-30. update-all.sh updates the three packs a quickstart installed. It runs
# from the installed copy, as the README tells users to, and every clone source
# is a local repository.
run_update_all() {
  env HOME="$FAKE_HOME" \
    FUSEFORGE_HOME="$FAKE_HOME/.fuseforge" \
    COMPFORGE_HOME="$FAKE_HOME/.compforge" \
    DOMAINFORGE_HOME="$FAKE_HOME/.domainforge" \
    "$@" bash "$FAKE_HOME/.fuseforge/scripts/setup/update-all.sh" </dev/null >"$WORK/out" 2>&1
}

commit_to_remote() {
  local remote="$1"
  printf '%s\n' "$2" >"$remote/UPDATE-MARKER"
  git -C "$remote" add -A
  git -C "$remote" -c user.name="FuseForge Smoke" -c user.email="smoke@example.invalid" \
    commit -q -m "$2"
}

# 22. On an up-to-date install it exits 0 and leaves the twelve links in place.
reset_home
run_quickstart
before="$(link_snapshot)"
if run_update_all && [ "$before" = "$(link_snapshot)" ] &&
  [ "$(link_snapshot | wc -l | tr -d ' ')" = "12" ]; then
  pass "update-all on an up-to-date install keeps all twelve links"
else
  fail "update-all failed or changed the links on an up-to-date install"
fi

# 23. A new commit upstream is pulled by fast-forward.
commit_to_remote "$WORK/remotes/compforge" "compforge update"
if run_update_all &&
  [ "$(git -C "$FAKE_HOME/.compforge" rev-parse HEAD)" = "$(git -C "$WORK/remotes/compforge" rev-parse HEAD)" ]; then
  pass "update-all pulls a new upstream commit"
else
  fail "update-all did not fast-forward to the new upstream commit"
fi

# 24. Local changes are never pulled over, and the reason is printed.
commit_to_remote "$WORK/remotes/domainforge" "domainforge update"
printf 'local edit\n' >"$FAKE_HOME/.domainforge/commands/craft.md"
oop_head="$(git -C "$FAKE_HOME/.domainforge" rev-parse HEAD)"
if run_update_all && grep -q "Not pulled: local changes" "$WORK/out" &&
  [ "$(git -C "$FAKE_HOME/.domainforge" rev-parse HEAD)" = "$oop_head" ] &&
  [ "$(cat "$FAKE_HOME/.domainforge/commands/craft.md")" = "local edit" ]; then
  pass "update-all keeps local changes and says why it did not pull"
else
  fail "update-all pulled over local changes or did not say why"
fi
git -C "$FAKE_HOME/.domainforge" checkout -q -- commands/craft.md

# 25. A pack whose pull fails is named, and the packs after it still update.
git -C "$FAKE_HOME/.compforge" remote set-url origin "$WORK/remotes/gone"
commit_to_remote "$WORK/remotes/domainforge" "domainforge pull-failure update"
if run_update_all; then
  fail "update-all exited 0 while a pack's pull failed"
elif ! grep -q "Failed: Compforge" "$WORK/out"; then
  fail "update-all did not name the pack whose pull failed"
elif [ "$(git -C "$FAKE_HOME/.domainforge" rev-parse HEAD)" != "$(git -C "$WORK/remotes/domainforge" rev-parse HEAD)" ]; then
  fail "a failed pull stopped the packs after it from updating"
else
  pass "update-all continues past a failed pull, names it, and exits non-zero"
fi
git -C "$FAKE_HOME/.compforge" remote set-url origin "$WORK/remotes/compforge"

# 25b. A failing doctor is named too.
printf '#!/usr/bin/env bash\nexit 1\n' >"$FAKE_HOME/.compforge/scripts/setup/doctor.sh"
git -C "$FAKE_HOME/.compforge" update-index --assume-unchanged scripts/setup/doctor.sh
commit_to_remote "$WORK/remotes/domainforge" "domainforge second update"
if run_update_all; then
  fail "update-all exited 0 while a pack's doctor failed"
elif ! grep -q "Failed: Compforge" "$WORK/out"; then
  fail "update-all did not name the failed pack"
elif [ "$(git -C "$FAKE_HOME/.domainforge" rev-parse HEAD)" != "$(git -C "$WORK/remotes/domainforge" rev-parse HEAD)" ]; then
  fail "a failing pack stopped the others from updating"
else
  pass "update-all names a pack whose doctor fails and exits non-zero"
fi

# 26. A pack that is not installed is skipped with a notice, and FuseForge's
# doctor still fails, because FuseForge cannot work without its specialists.
reset_home
run_quickstart FUSEFORGE_SPECIALISTS=0
if run_update_all; then
  fail "update-all exited 0 with both specialists missing"
elif grep -q "Skipped: Compforge, DomainForge" "$WORK/out" &&
  grep -q "Failed: FuseForge" "$WORK/out" &&
  [ ! -e "$FAKE_HOME/.compforge" ] && [ ! -e "$FAKE_HOME/.domainforge" ] &&
  [ -L "$FAKE_HOME/.claude/skills/fuseforge" ]; then
  pass "update-all skips a pack that is not installed and installs nothing"
else
  fail "update-all did not skip the missing packs cleanly"
fi

# 27. A local ignored file is never replaced by one the upstream starts tracking.
reset_home
run_quickstart
printf 'notes.txt\n' >>"$FAKE_HOME/.compforge/.git/info/exclude"
printf 'my notes\n' >"$FAKE_HOME/.compforge/notes.txt"
printf 'upstream notes\n' >"$WORK/remotes/compforge/notes.txt"
commit_to_remote "$WORK/remotes/compforge" "track notes"
if run_update_all; then
  fail "update-all exited 0 while an ignored file blocked the merge"
elif [ "$(cat "$FAKE_HOME/.compforge/notes.txt")" != "my notes" ]; then
  fail "update-all replaced a local ignored file"
elif ! grep -q "Failed: Compforge" "$WORK/out"; then
  fail "update-all did not name the pack whose ignored file blocked the merge"
else
  pass "update-all keeps a local ignored file the upstream starts tracking"
fi
rm "$FAKE_HOME/.compforge/notes.txt"

# 28. An inherited GIT_DIR and GIT_WORK_TREE do not redirect the update to
# another repository.
git clone -q "$WORK/remotes/domainforge" "$WORK/other-domainforge"
other_head="$(git -C "$WORK/other-domainforge" rev-parse HEAD)"
commit_to_remote "$WORK/remotes/domainforge" "domainforge env update"
if run_update_all GIT_DIR="$WORK/other-domainforge/.git" GIT_WORK_TREE="$WORK/other-domainforge" &&
  [ "$(git -C "$WORK/other-domainforge" rev-parse HEAD)" = "$other_head" ] &&
  [ "$(git -C "$FAKE_HOME/.domainforge" rev-parse HEAD)" = "$(git -C "$WORK/remotes/domainforge" rev-parse HEAD)" ]; then
  pass "update-all ignores an inherited GIT_DIR and updates the pack itself"
else
  fail "update-all followed an inherited GIT_DIR or did not update the pack"
fi

# 29. update-all really relinks: removed links come back.
rm "$FAKE_HOME/.claude/commands/fuseforge" "$FAKE_HOME/.codex/skills/compforge"
if run_update_all && [ -L "$FAKE_HOME/.claude/commands/fuseforge" ] &&
  [ -L "$FAKE_HOME/.codex/skills/compforge" ]; then
  pass "update-all runs each pack's install.sh update and restores its links"
else
  fail "update-all did not restore removed links"
fi

# 30. A folder with the same setup scripts but another pack's manifest is skipped
# without running its installer.
IMPOSTOR="$WORK/impostor"
mkdir -p "$IMPOSTOR/scripts/setup" "$IMPOSTOR/.claude-plugin"
printf '{"name":"something-else"}\n' >"$IMPOSTOR/.claude-plugin/plugin.json"
printf '#!/usr/bin/env bash\ntouch "%s/ran"\n' "$IMPOSTOR" >"$IMPOSTOR/scripts/setup/install.sh"
printf '#!/usr/bin/env bash\nexit 0\n' >"$IMPOSTOR/scripts/setup/doctor.sh"
run_update_all COMPFORGE_HOME="$IMPOSTOR" || true
if grep -q "not a Compforge checkout" "$WORK/out" && [ ! -e "$IMPOSTOR/ran" ]; then
  pass "update-all skips a folder that is not the pack and names why"
else
  fail "update-all ran the installer of a folder that is not the pack"
fi

printf '\n'
if [ "$FAILED" -eq 0 ]; then
  printf 'FuseForge install smoke checks passed\n'
else
  printf 'FuseForge install smoke checks failed\n' >&2
  exit 1
fi
