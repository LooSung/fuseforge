# FuseForge

> **One set of commands for frontend, backend, or both.**

FuseForge is where to start with the Forge packs. It is a thin,
**experimental** coordinator for coding agents: you describe the work, and it
goes to Compforge for the frontend, to DomainForge for the backend, or to both.

For a new full-stack feature, FuseForge also fixes one shared API contract and
proves the real frontend client against the running backend before it calls the
feature done. It writes no application code itself. Each specialist keeps its
own rules.

Installs into **Claude Code**, **Codex CLI**, and **Antigravity**; live
activation passed on all three. What each harness has actually run is in the
[support scope](docs/reference/support-scope.md#harness-evidence).

[English](./README.md) · [한국어](./README.ko.md)

## The Forge family

| Pack | For | Stack |
|---|---|---|
| [Compforge](https://github.com/LooSung/compforge) | Frontend | TypeScript + React |
| [DomainForge](https://github.com/LooSung/domainforge) | Backend | Java Spring · Python FastAPI · Kotlin Spring, TypeScript NestJS, and Rust Axum (experimental) |
| **FuseForge** (this repo) | Frontend, backend, or both | Start here: one set of commands that picks the right pack (experimental) |

FuseForge needs both specialists. Either install below sets up all three.

## Install

**Claude Code**, from the plugin marketplace (experimental):

```text
/plugin marketplace add LooSung/fuseforge
/plugin install fuseforge@forge
```

Installing FuseForge also installs Compforge and DomainForge as its dependencies.
If `forge` is already added from another Forge repo, skip the first line. Skip
`doctor.sh` and `bootstrap.sh` on this path; they check script installs only.
Plugin files sit outside your project, so allow reading them once:
[read permission](docs/setup/claude-code.md#plugin-marketplace-experimental).

**Codex CLI, Antigravity**, or Claude Code without plugins, with the install
scripts:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/LooSung/fuseforge/main/scripts/setup/quickstart.sh)"
```

That one line installs FuseForge into the harnesses it finds, then adds
Compforge and DomainForge if they are missing; it never updates or replaces a
specialist pack that is already installed. Check the result with `bash ~/.fuseforge/scripts/setup/doctor.sh`.
Pick one path per harness. Set `FUSEFORGE_SPECIALISTS=0` to install FuseForge
alone. Pinned releases and removal:
[install guide](docs/setup/install.md) · [bootstrap guide](docs/setup/bootstrap.md).

To update all three packs later, run one line:

```bash
bash ~/.fuseforge/scripts/setup/update-all.sh
```

It pulls each installed pack, relinks it, and runs its doctor; a pack with
local changes or a pinned release is relinked but not pulled. If the file is
missing, rerun the quickstart once first, or check out a newer release in a
pinned checkout. To type `forge-update` instead, add this line to `~/.zshrc` or
`~/.bashrc`:

```bash
alias forge-update='bash ~/.fuseforge/scripts/setup/update-all.sh'
```

**Windows** was checked once, in an administrator Git Bash. Run as written, the
quickstart fails yet exits 0 and says "installed". It needs a real `python3`
(install Python 3, or turn off the `python3` app execution alias) and native
links, which take Developer Mode or an administrator Git Bash:

```bash
MSYS=winsymlinks:nativestrict bash -c "$(curl -fsSL https://raw.githubusercontent.com/LooSung/fuseforge/main/scripts/setup/quickstart.sh)"
```

To update from PowerShell, see [Windows](docs/setup/install.md#windows). The
Claude Code activation probe has not been checked on Windows.

## Use

Start your agent in your project's folder, or in an empty folder for a new
product. Using two existing repositories together is not implemented yet.

```text
/fuseforge:craft Add a show-password button to the login form
/fuseforge:craft Users create a schedule and see it on the month view after saving
/fuseforge:test Strengthen the tests for cancelling an order
/fuseforge:review Review pull request 42
/fuseforge:refactor Split the order form and the order service without changing the API
/fuseforge:consult Should the error codes live in the shared contract?
/fuseforge:jira Write the frontend and backend child tasks of DEMO-12
/fuseforge:crucible Plan, build, clean up, and test the schedule-creation slice
/fuseforge:audit Check AGENTS.md and CLAUDE.md against the code and fix them
```

| Harness | How to call |
|---|---|
| Claude Code | `/fuseforge:<command> <request>` |
| Codex CLI · Antigravity | `Use FuseForge <command>: <request>` |

| Command | Use it for | It never |
|---|---|---|
| `craft` | One full-stack feature, from selection gate to connected check | Picks a stack you left unspecified, or writes app code itself |
| `consult` | Ask, compare, review, or write one planning document | Implements product behavior |
| `crucible` | Plan → build → specialist refactor → specialist test → connected check, for one slice (not yet run past the selection gate) | Skips the plan or `rev-2` approval, or writes app code itself |
| `jira` | One full-stack Jira card, or the `[F.E]` and `[B.E]` children of one epic or story | Writes anything but those issues, or copies its own template |
| `review` | One finished change in both tracks: each track by its own pack's review rules, plus cross-stack mismatches | Changes code, or judges one track by the other pack's rules |
| `refactor` | Behavior-preserving cleanup in both tracks, each by its own pack's refactor rules, with the API between them frozen | Edits before your approval, or changes behavior or the API |
| `audit` | A repository's agent instruction files (`AGENTS.md`, `CLAUDE.md`, rule files): checked against its code and docs, then fixed in two commits | Changes app code or tool settings, or cuts a rule to make a file shorter |
| `test` (Claude Code only) | Tests on both sides, each by its own pack's test rules | Writes tests itself, or calls passing tests proof that the two sides connect |

In Claude Code, every command but `audit` also takes frontend-only or backend-only work and
hands it to that pack's own command. In Codex CLI and Antigravity, call that
pack directly.

### Several jobs at once

In Claude Code, handing over a whole feature or several jobs in one request is
the recommended way to do large work:

```text
/fuseforge:craft Three jobs: coupons on orders, a sign-up form, and a login lock after five wrong passwords
```

FuseForge shows the split and asks once. Then each part gets its own agent, and
all of them work at the same time. Agents use more tokens, so work of about ten
files or fewer goes in order in one session
([measurements](docs/verification/side-by-side-2026-12-11.md)). Say "at the same
time" or "one at a time" to choose yourself. Merging and pushing stay yours.

## How it works

1. **Selection gate.** FuseForge asks for anything the request left open: which
   frontend and backend stack, monorepo or separate repositories, and whether
   data must outlive the browser.
2. **Shared contract.** After you confirm the exact workspace paths, it writes
   the product-semantics contract `rev-1`.
3. **Specialist Design, then Implement.** Compforge and DomainForge each design
   their side. You approve one integrated result (`rev-2`). Each specialist then
   implements inside its own write roots, and FuseForge rejects results that
   claim work they did not do.
4. **Connected check.** A slice is complete only after the real frontend client
   passes against the running backend, and the result is recorded.

## Status: what is proven

On 2026-08-27 the whole flow ran once, end to end, and produced a working
feature: *a user creates a schedule and sees it on the month view after it is
saved.* Evidence: [calendar Slice 1](docs/verification/calendar-slice-1-2026-08-27.md).

That is **one slice, one stack pair, one harness**. It shows that the flow works;
it does not promise other stacks, harnesses, or later slices. Read the
[support scope](docs/reference/support-scope.md) before relying on anything.

Out of scope for now: an agent runtime or daemon of its own, and merging or
pushing without you.

## Learn more

- Setup: [Install](docs/setup/install.md) · [Bootstrap](docs/setup/bootstrap.md) ·
  [Claude Code](docs/setup/claude-code.md) · [Codex](docs/setup/codex.md) ·
  [Antigravity](docs/setup/antigravity.md)
- [Support scope](docs/reference/support-scope.md) ·
  [Verification evidence](docs/verification/README.md) ·
  [All docs](docs/README.md)
- How it was built: [approved checkpoints](docs/planning/checkpoints/README.md) ·
  [implementation slices](docs/planning/implementation/README.md)
- [Changelog](CHANGELOG.md) · [Release process](docs/reference/release-process.md) ·
  [Contributing](.github/CONTRIBUTING.md) · [Agent notes for maintainers](AGENTS.md)

An overstated support claim is a defect; report one with the
[claim-gap template](.github/ISSUE_TEMPLATE/claim-gap.md).

## License

MIT
