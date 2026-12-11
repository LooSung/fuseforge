# FuseForge — Implementation Slice 19

- Status: Implemented; statically verified, activation probes on the `agy` CLI
- Plan: [implementation-slice-19-plan.md](implementation-slice-19-plan.md)

## Result

FuseForge installs into Claude Code, Codex CLI, and Antigravity. Cursor Agent
is no longer supported: its wrapper, link, doctor and bootstrap steps, setup
page, and support claims are gone, and its earlier records are kept.
Antigravity gets one link, `~/.gemini/config/skills/fuseforge`, and bootstrap
links the two specialists beside it.

## Evidence

- Every check in `AGENTS.md` passed at the removal commit and at the addition
  commit.
- `scripts/ci/install-smoke.sh` covers, in a temporary `HOME`: four links and
  no other; `INSTALL_ANTIGRAVITY=1` into an absent harness; no directory
  created for an absent harness; `update` removing an earlier
  `~/.agents/skills/fuseforge` link and leaving a neighbor; the quickstart
  linking all three packs under `~/.gemini/config/skills/`.
- `scripts/ci/bootstrap-smoke.sh` covers the two Antigravity specialist links
  where `~/.gemini/config` exists or `INSTALL_ANTIGRAVITY=1`, a clean second
  apply, and that nothing is created under `~/.gemini` otherwise. The install
  smoke runs the quickstart in a home without `~/.gemini` and finds nine links
  and no such directory.
- `scripts/ci/check-harness-packaging.py` requires the four links in the link
  plan and the Antigravity setup page. In a copy, removing the Antigravity
  line from the link plan failed that check and the install smoke.
- Live: see [antigravity-2026-12-11](../../verification/antigravity-2026-12-11.md).
  The plan's workspace-link runs could not tell the candidate from the
  installed copy, so six runs through `~/.gemini/config/skills/` replaced
  them; all passed. After v0.14.0 was installed, the installed pack answered
  the Craft and Consult probes and named its Audit workflow file through
  `~/.gemini/config/skills/fuseforge`.

## Not verified

- The Antigravity app, and anything past the activation probes on Antigravity.
- A specialist loaded on Antigravity through the link bootstrap makes.
- Whether Antigravity discovers a symlinked skill in a workspace's
  `.agents/skills/`.
- Codex CLI after this change: static checks only.
