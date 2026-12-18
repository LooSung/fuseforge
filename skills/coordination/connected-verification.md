# Connected Verification Interface

Status: **Experimental — parent-owned connected check**.

For each implemented product slice, FuseForge owns evidence that:

> The real frontend API client called a running backend and observed the
> approved request, response, and error meaning.

The evidence references the shared-contract revision and complements
specialist-owned frontend and backend tests.

OpenAPI-only validation is insufficient. Browser E2E, deployment, and
production readiness remain separate opt-in scopes.

## Ownership

The frontend specialist writes the connected check inside its own work target,
reading the backend base URL, and any required credential, from the environment. The parent starts the backend,
runs that one named check, and writes the evidence record.

The parent runs no specialist suite to manufacture specialist evidence. This
single commissioned check is the one exception, and it is parent-run by design.

The parent never writes the check, product source, or a test that replaces a
specialist's own suite.

## What the check proves

The check must use the actual frontend transport client and the actual backend
HTTP adapter, never a re-implementation or a mock of either side. It proves:

- at least one accepted product flow end to end;
- the error meaning the frontend state depends on;
- application-timezone offset behavior whenever the slice involves time;
- the shared-contract revision it ran against.

A browser is not required. Importing the real client module and pointing it at a
running backend is the actual client boundary.

Outside a browser the check does not exercise CORS. When one origin or a
development proxy serves both sides, CORS does not apply: record only that.
Otherwise compare the origins, methods, and headers the backend allows, on
error responses too, with the frontend's origin and the requests it sends.
A missing allowance makes the check failed.
When the comparison cannot be made, write `CORS not proven` under what was not
proven and continue; that alone does not block completion.

## Backend lifecycle

The parent:

1. confirms every required track is complete and current on the approved
   revision, and, when the contract requires authentication, that its named
   credential source is available;
2. starts the backend from the backend target using the command the backend
   specialist reported;
3. waits for readiness by polling the backend's own endpoint;
4. runs the one named connected check;
5. stops the backend, including on failure;
6. records the outcome.

Poll for readiness rather than sleeping a fixed interval. A readiness timeout is
a failed check, never a pass. Teardown always runs. Introduce no database server,
container, or external service the approved contract does not name.

Before step 2, check that the backend's port is free. A server already
listening there belongs to the user: never stop it, and never move to another
port. Report a port conflict instead of editing product source, record the
check as `blocked — port in use`, and stop.
Teardown ends when the process the parent started and its children have exited
and the port is free again, not when the stop command was sent. Report anything
still running with its PID and port.

### Harness launch support

When the harness provides a skill that launches and drives an application
(Claude Code: `run`), the parent may use it to carry out steps 2–5. It changes
how the steps run, not what they require: the port check, the readiness poll,
teardown, the one named check, and the evidence record below all still apply. It must not write
product source, install dependencies, or replace the named check with a browser
session. Without such a skill, run the steps directly.

## Authenticated backends

When an approved operation requires authentication, `rev-2` names how the
connected check obtains a credential, before Implement starts. Choose one:

- a test credential the user supplies through an environment variable the check
  reads;
- a local or test authentication profile the backend already provides;
- a token the user obtains and hands over for that one run.

The check reads the credential from the environment, as it reads the base URL.
The parent never creates accounts, edits authentication configuration, or writes
a credential to a file, the contract, or the evidence record.

If the credential is unavailable when the check runs, record the check as
`blocked — credentials`, never as passed. A browser E2E run or a manual session
may be recorded beside it as supplementary evidence that names what it showed;
it never satisfies the completion rule. Moving on to other work does not change
that record.

## Rerun and staleness

The named check is a committed test in the frontend work target that one
command reruns with no manual step, and the record names that command.

A record proves only the backend it ran against. When the backend is replaced
or re-implemented — another language, framework, or HTTP adapter for an
operation the check covers — or the contract revision changes, the record is
stale: rerun the check and write a new record before reporting the slice
complete. A record that cannot be rerun, such as a browser session alone, is
recorded as `not proven — manual only`.

## Evidence record

The parent writes the record in the product workspace, beside the contract it
cites:

```text
<coordination-root>/docs/features/<feature-slug>/connected-verification.md
```

Product evidence never lands in a pack repository. The record states:

- the date and the contract revision proven;
- the frontend and backend commands actually run;
- the accepted flow proven, in product language;
- the error case proven and the frontend state it maps to;
- the time behavior observed, when the slice involves time;
- what was not proven, including browser behavior and deployment;
- the specialist test results this complements.

Never record an outcome that was not observed. A blocked or failed check is
recorded as blocked or failed.

## Completion rule

A product slice is complete only when every required track is complete on the
approved revision and the connected check passed and was recorded. Until then,
report the feature as not proven end to end.
