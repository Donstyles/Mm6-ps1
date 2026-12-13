# Epic: World structure and area loading

> **Layer**: Core
> **GDD**: docs/architecture/adr-0008-scene-management-and-area-loading.md (system 3 has no GDD yet; the roadmap writes it at Milestone 2. ADR-0008 stands in (architecture § 3.2))
> **Architecture Module**: `src/world/` (`PlaceRoot`, the held `Place`, `CellStates`, `NavMaps`, the RID ledger, `PlaceTasks`: `LeavePlaceTask`, `LoadPlaceTask`; `MemoryPlaceFiles` for tests)
> **Milestone**: 2 (The walk). Only its non-blocked parts are ready
> **Status**: Ready (parts Blocked: ADR-0001, ADR-0003)
> **Unblocked 2026-12-13**: ADR-0002 Accepted (its parts lifted; ADR-0001 and ADR-0003 are still Proposed)
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: Not yet created: run `/create-stories world-structure-and-loading`

## Overview

World structure holds the place the party is in. ADR-0008: a whole place loads behind the Loading screen and nothing streams in play. World structure is the `PlaceRoot` node and swaps one `Place` node under it, never by `change_scene_to_*`. It hands Loading two tasks: `LeavePlaceTask` (run once: tell travellers, collect, announce `area_left`, free everything by hand in one slice) and `LoadPlaceTask` (re-run by "try again": threaded requests, then one main-thread step a slice). Every RID it makes is in one ledger and freed by hand. It announces `place_change_began`, `area_left`, `cell_loaded`, `cell_unloaded` and `place_loaded`, and exposes read views (`GroundKinds`, `RoomSounds`, `ChunkLightView`, `PlaceRenderView`).

What can be built now, under the manifest: `PlaceRoot` and the swap, the two tasks as Loading tasks over a place given by `MemoryPlaceFiles` or a hand-built test place (ADR-0008 Decision 12, the harness), cell states, nav maps, the RID ledger and its freeing, the announcements, and the `CollectStep` seam (taken in `setup`, implemented later by Save and load). What a baked place is and what the store holds wait on ADR-0001 and ADR-0003. Warming the renderer (`WarmUpTask`) no longer waits: ADR-0002 was accepted on 2026-12-13.

Milestone 2 asks for "one real place made through the real pipeline"; that place cannot load until ADR-0001 is accepted. The roadmap's Milestone 1 exit (every record accepted) is what unblocks it.

Risks: Knowledge risk HIGH (Jolt default from 4.6). No GDD: system 3's document is due at Milestone 2 and ADR-0008 is to be read again then (roadmap, Open).

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0008: Scene management and area loading | A whole place loads behind Loading; `PlaceRoot` swaps one `Place` node; `LeavePlaceTask` and `LoadPlaceTask`; every RID kept in one ledger and freed by hand | HIGH |
| ADR-0004: Frame order, modes and clocks | One `FrameLoop._process` runs the same phases every frame; Game flow alone writes the world, stage and interface clocks in F1; a mode change accepted in frame N applies in F0 of N+1; Loading runs tasks a bounded slice a frame | HIGH |
| ADR-0005: State and dependency injection | No autoloads or lookup; App builds every service in Boot stages into one `Services` record; narrow `@abstract` bases; capabilities are handed out; named chance streams; `teardown()` after the last frame | HIGH |
| ADR-0006: Event architecture | Typed past-tense signals on the narrowest base, no bus; only App connects, in one wiring order; a handler records or defers to the one `Deferrer`, drained after each phase | HIGH |
| ADR-0010: Collision, bodies and navigation | The engine holds only static bodies; party and creature cylinders live in the `MoverRegistry`; every world question goes through `WorldQuery`; one `CylinderWalker`; one nav map per size class, 3 x 3 cells, first-in first-out `PathQueue` | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| none | No registered requirement belongs to this module alone; see Requirements served below | not applicable |

**Requirements covered by Accepted ADRs**: 0 / 0

### Untraced Requirements

None.

### Requirements served (stories live in the owning epic)

These cite ADR-0008, which this module implements; each is listed once, in its own system's epic, and its story there depends on this epic's.

TR-flow-012, TR-flow-013, TR-movement-013, TR-movement-022, TR-behaviour-014, TR-behaviour-017, TR-hits-018, TR-conditions-016, TR-feedback-020

## Blocked Parts

Marked as `docs/architecture/control-manifest.md` (Manifest Version 2026-12-13) marks them. No story is written for these parts until the record is accepted.

- Baked chunks, manifests and loading a baked place: **Blocked until ADR-0001 is accepted** (ADR-0008 D3, D11).
- Store calls, `set_place` and moving a record's place through a `FieldWriter`: **Blocked until ADR-0003 is accepted** (ADR-0008 D4, D9).
- `WarmUpTask` and the render bridge on `place_loaded`: **Unblocked 2026-12-13: ADR-0002 Accepted** (ADR-0008 D4; manifest 2026-12-13.2, Blocked Until Accepted). Stories for them can now be written.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every validation item of the governing records that this module owns is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
- A test proves every RID a place made is freed when it is left (ADR-0008 D6)
