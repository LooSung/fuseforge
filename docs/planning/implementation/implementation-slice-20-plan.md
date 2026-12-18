# FuseForge — Implementation Slice 20 Plan

- Status: Capability approved 2026-12-18 by the maintainer: accept a Rust Axum
  backend through DomainForge's experimental stack, and make the connected
  check rerunnable, released with DomainForge 2.1.0 and Compforge 1.18.0.
- Amends: the stack scope in `docs/reference/support-scope.md` and the
  Craft rule that refused a Rust backend.

## Product-language outcome

A developer whose backend is Rust Axum can use FuseForge for one feature on
both sides. FuseForge says the stack is experimental and that no FuseForge run
has coordinated one yet. A connected check proves only the backend it ran
against; a replaced backend means running it again.

## Observed

- Rust is refused in one place a text search finds, `skills/workflow/craft.md`,
  and missed in a second it does not: the backend row of the route table in
  `skills/workflow/route.md` lists no Cargo manifest, so a Rust backend request
  routes to `none`. The seven commands other than `audit` carry the same row,
  and `scripts/ci/check-route.py` compares them.
- In one of two private Rust workspaces compared with the packs, the team ran
  the check between the frontend and the Rust backend by hand.
- `connected-verification.md` requires the real client against a running
  backend, and `crucible.md` reruns the check when stage 5 changed a track's
  source. Neither says the check must rerun from one command, or that a record
  stops proving a backend that was replaced.
- `skills/workflow/craft.md` is at the 200-line skill limit.

## Decisions

- Craft accepts a Rust Axum backend, names it experimental, and leaves the
  structure to DomainForge's `lang/rust-axum.md` (DomainForge 2.1.0 adds the
  choice between a layered service and a workspace of feature slices). The
  file stays at 200 lines.
- The route row counts a `Cargo.toml` that lists `axum`, including a
  workspace member.
- `connected-verification.md` gains `## Rerun and staleness`: the check is a
  committed test one command reruns, a replaced backend or a new contract
  revision makes the record stale, and a record that cannot be rerun is
  `not proven — manual only`. Existing sentences stay as they are.
- `shared-contract.md` allows a committed OpenAPI document generated from one
  route table as the transport projection `rev-2` cites, with a freshness check
  in CI. It is still not the contract.
- Backend methodology, such as one route table for the router and the OpenAPI
  document, stays in DomainForge.

## Scope

- `skills/workflow/craft.md`, `skills/workflow/route.md` and the seven command
  copies, `skills/coordination/connected-verification.md`,
  `skills/coordination/shared-contract.md`, `docs/reference/support-scope.md`,
  `scripts/ci/check-connected-verification.py`, and the slice index.

## Out of scope

- `evals/selection-gate`: its graders are already narrower than the policy,
  and they do not change without a measurement.
- A live FuseForge run with a Rust backend.
- A generated SDK path between the two sides.

## Verification

Every check in `AGENTS.md`. In a copy, removing a sentence the new
`check_rerun()` looks for must fail `check-connected-verification.py`.
