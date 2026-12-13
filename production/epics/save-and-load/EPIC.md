# Epic: Save and load

> **Layer**: Core
> **GDD**: docs/architecture/adr-0003-what-a-save-can-identify.md (system 27 has no GDD (Not Started); ADR-0003 stands in, and it is Proposed)
> **Architecture Module**: `src/persistence/save/` (slots, save and load modes, `CollectStep.collect()`, `SaveFile`)
> **Milestone**: 4 (The first loop): "saving"
> **Status**: Blocked: rests on ADR-0003 (Proposed)
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: Not yet created: run `/create-stories save-and-load`

## Overview

Save and load will own the slots, the pending save and the collect order: `CollectStep.collect()` runs each `SaveWriter.write_to(store)` in order, and World structure asks it to collect before a place unloads (architecture § 3.3, § 4.3).

**Status: Blocked.** It rests wholly on ADR-0003 (what a save can identify), which is Proposed, and system 27 has no GDD; the roadmap writes it at Milestone 4. No story is written until both exist.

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

- The whole module: `src/persistence/` is **Blocked until ADR-0003 is accepted** (manifest). Also the save size and time budget (ADR-0013 D6) and every save-touching part of the play modules (ADR-0018 D9).

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every validation item of the governing records that this module owns is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
- ADR-0003 is Accepted and system 27's GDD is approved before the first story is written
