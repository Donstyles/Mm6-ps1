# Epic: World state and object identity

> **Layer**: Foundation
> **GDD**: design/gdd/world-state-and-object-identity.md
> **Architecture Module**: `src/persistence/world_state/` (ADR-0003's field store; `FieldWriter` per owner)
> **Milestone**: 4 (The first loop): two regions joined, saving
> **Status**: Blocked: rests on ADR-0003 (Proposed)
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: Not yet created: run `/create-stories world-state`

## Overview

World state and object identity gives every lasting thing in the kingdom a name that is its own for good and keeps what has happened to it, in one store, whether or not its area is loaded: an opened gate stays open, an emptied chest stays empty, nothing is given twice, even after the world is changed by an update (GDD Summary and Overview).

**Status: Blocked.** Its store is ADR-0003's, and ADR-0003 is Proposed. No story is written until it is accepted.

**Requirement gap.** The GDD was approved on 2026-12-13, after the architecture review registered requirement ids; `docs/architecture/tr-registry.yaml` holds none for this system. `/architecture-review` must register them before `/create-stories` can trace this epic.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0005: State and dependency injection | No autoloads or lookup; App builds every service in Boot stages into one `Services` record; narrow `@abstract` bases; capabilities are handed out; named chance streams; `teardown()` after the last frame | HIGH |
| ADR-0008: Scene management and area loading | A whole place loads behind Loading; `PlaceRoot` swaps one `Place` node; `LeavePlaceTask` and `LoadPlaceTask`; every RID kept in one ledger and freed by hand | HIGH |

The record this module rests on, ADR-0003, is Proposed and is not a governing ADR until it is accepted. The table lists the Accepted records that already bind the module's edges.

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| none | No registered requirement belongs to this module alone; see Requirements served below | not applicable |

**Requirements covered by Accepted ADRs**: 0 / 0

### Untraced Requirements

None.

### Requirements served (stories live in the owning epic)

These cite ADR-0003, which this module implements; each is listed once, in its own system's epic, and its story there depends on this epic's.

TR-movement-016, TR-party-001, TR-party-015, TR-conditions-015

## Blocked Parts

Marked as `docs/architecture/control-manifest.md` (Manifest Version 2026-12-13) marks them. No story is written for these parts until the record is accepted.

- The whole module: `src/persistence/` is **Blocked until ADR-0003 is accepted** (manifest, Source Folder Layout; ADR-0005 D6).

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/world-state-and-object-identity.md that this epic's milestone reaches is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
- ADR-0003 is Accepted and the GDD's requirements are registered before the first story is written
