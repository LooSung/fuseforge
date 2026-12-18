# Implementation slices

- [Slice 1](implementation-slice-1.md)
- [Slice 2 plan](implementation-slice-2-plan.md) and [evidence](implementation-slice-2.md)
- [Slice 3 plan](implementation-slice-3-plan.md) and [evidence](implementation-slice-3.md)
- [Slice 4 plan](implementation-slice-4-plan.md) and [evidence](implementation-slice-4.md)
- [Slice 5 plan](implementation-slice-5-plan.md) and [evidence](implementation-slice-5.md)
- [Slice 6 plan](implementation-slice-6-plan.md) and [evidence](implementation-slice-6.md)
- [Slice 7 plan](implementation-slice-7-plan.md) and [evidence](implementation-slice-7.md)
- [Slice 8 plan](implementation-slice-8-plan.md) and [evidence](implementation-slice-8.md)
- [Slice 9 plan](implementation-slice-9-plan.md) and [evidence](implementation-slice-9.md)
- [Slice 10 plan](implementation-slice-10-plan.md) and [evidence](implementation-slice-10.md)
- [Slice 11 plan](implementation-slice-11-plan.md) and [evidence](implementation-slice-11.md)
- [Slice 12 plan](implementation-slice-12-plan.md) and [evidence](implementation-slice-12.md)
- [Slice 13 plan](implementation-slice-13-plan.md) and [evidence](implementation-slice-13.md)
- [Slice 14 plan](implementation-slice-14-plan.md) and [evidence](implementation-slice-14.md)
- [Slice 15 plan](implementation-slice-15-plan.md) and [evidence](implementation-slice-15.md)
- [Slice 16 plan](implementation-slice-16-plan.md) and [evidence](implementation-slice-16.md)
- [Slice 17 plan](implementation-slice-17-plan.md) and [evidence](implementation-slice-17.md)
- [Slice 18 plan](implementation-slice-18-plan.md) and [evidence](implementation-slice-18.md)
- [Slice 19 plan](implementation-slice-19-plan.md) and [evidence](implementation-slice-19.md)
- [Slice 20 plan](implementation-slice-20-plan.md) and [evidence](implementation-slice-20.md)

Each slice preserves its approved scope and checkpoint evidence.

Slices 1 through 20 are implemented and statically verified. This pack contains no
calendar application source by design.

The coordinator flow has since been executed once end to end against a separate
product workspace, with a passing connected check. See
[calendar Slice 1](../../verification/calendar-slice-1-2026-08-27.md).

Slice 7 is the first slice verified by measuring live behavior before and after
the change, in
[track classification](../../verification/track-classification-2026-08-27.md).

Slice 8 gives FuseForge the installer, uninstaller, and self-aware doctor that its
sibling packs already had. Evidence:
[self-install](../../verification/self-install-2026-08-27.md).

Slice 9 turns `/fuseforge:consult` from a Skeleton interface into experimental
advisory behavior. Evidence:
[consult](../../verification/consult-2026-08-27.md).

Slice 10 closes three gaps one field run exposed: work-target write roots,
credentials for an authenticated connected check, and public-versus-internal
names. Evidence: [field gaps](../../verification/field-gaps-2026-11-18.md).

Slices 11 and 12 add `/fuseforge:jira` and `/fuseforge:crucible`, amending
Design §4.1 with the maintainer's approval. Evidence: [slice 11](implementation-slice-11.md),
[slice 12](implementation-slice-12.md).

Slice 13 adds `/fuseforge:review`. Evidence: [slice 13](implementation-slice-13.md).

Slice 14 adds `/fuseforge:refactor`. Evidence: [slice 14](implementation-slice-14.md).

Slice 15 hands one-side work in Claude Code to the specialist that owns it and
adds `/fuseforge:test`. Evidence: [slice 15](implementation-slice-15.md).

Slice 16 makes one FuseForge install set up all three packs. Evidence:
[slice 16](implementation-slice-16.md).

Slice 17 recommends running the parts of a request at the same time. Evidence:
[slice 17](implementation-slice-17.md).

Slice 18 adds `/fuseforge:audit`, the one workflow outside full-stack
coordination. Evidence: [slice 18](implementation-slice-18.md).

Slice 19 changes the harness set: Cursor Agent out, Antigravity in. Evidence:
[slice 19](implementation-slice-19.md).

Slice 20 accepts a Rust Axum backend through DomainForge's experimental stack
and makes the connected check rerunnable. Evidence:
[slice 20](implementation-slice-20.md).
