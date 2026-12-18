# FuseForge — Implementation Slice 20

- Status: Implemented; statically verified, no live run
- Plan: [implementation-slice-20-plan.md](implementation-slice-20-plan.md)

## Result

Craft accepts a Rust Axum backend as an experimental DomainForge stack, lets
DomainForge choose its structure, and says that no FuseForge run has
coordinated one. The route table sends a request under a `Cargo.toml` that
lists `axum` to the backend. Connected verification gains
`## Rerun and staleness`, and the shared contract allows a generated OpenAPI
document as the transport projection `rev-2` cites.

## Evidence

- Every check in `AGENTS.md` passed on the working tree with this slice's
  files.
- `scripts/ci/check-route.py` passed with the new backend row in `route.md`
  and in the seven command copies.
- `scripts/ci/check-connected-verification.py` gains `check_rerun()`, which
  looks for the section heading, `one command reruns`, `the record is stale`,
  and `not proven — manual only`. In a copy, changing `the record is` to
  `the record was` failed the check with that marker named.
- `scripts/ci/check-workspace-contract.py` passed with the new sentence in
  `shared-contract.md`.
- `skills/workflow/craft.md` stays at 200 lines.

## Not verified

- A FuseForge run, on any harness, with a Rust Axum backend.
- The route rule picking the backend for a Rust request in a live session.
- A connected check rerun after a backend was replaced.
- A committed OpenAPI document with a freshness check, in any product
  workspace.
