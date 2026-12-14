# Epic: World structure and area loading

> **Layer**: Core
> **GDD**: docs/architecture/adr-0008-scene-management-and-area-loading.md (system 3 has no GDD yet; the roadmap writes it at Milestone 2. ADR-0008 stands in (architecture § 3.2))
> **Architecture Module**: `src/world/` (`PlaceRoot`, the held `Place`, `CellStates`, `NavMaps`, the RID ledger, `PlaceTasks`: `LeavePlaceTask`, `LoadPlaceTask`; `MemoryPlaceFiles` for tests)
> **Milestone**: 2 (The walk). Only its non-blocked parts are ready
> **Status**: Ready (stories written 2026-12-14; story 014 Blocked: ADR-0003)
> **Unblocked 2026-12-13**: ADR-0002 Accepted (its parts lifted)
> **Unblocked 2026-12-14**: ADR-0001 Accepted (baked chunks, manifests and loading a baked place lifted); ADR-0020 Accepted (pieces, culling and far forms, built in the place-pipeline and period-rendering epics). ADR-0003 is still Proposed
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-14.1
> **Stories**: 14 (13 Ready, 1 Blocked): see Stories below

## Overview

World structure holds the place the party is in. ADR-0008: a whole place loads behind the Loading screen and nothing streams in play. World structure is the `PlaceRoot` node and swaps one `Place` node under it, never by `change_scene_to_*`. It hands Loading two tasks: `LeavePlaceTask` (run once: tell travellers, collect, announce `area_left`, free everything by hand in one slice) and `LoadPlaceTask` (re-run by "try again": threaded requests, then one main-thread step a slice). Every RID it makes is in one ledger and freed by hand. It announces `place_change_began`, `area_left`, `cell_loaded`, `cell_unloaded` and `place_loaded`, and exposes read views (`GroundKinds`, `RoomSounds`, `ChunkLightView`, `PlaceRenderView`).

What can be built now, under the manifest: `PlaceRoot` and the swap, the two tasks as Loading tasks over a place given by `MemoryPlaceFiles` or a hand-built test place (ADR-0008 Decision 12, the harness), cell states, nav maps, the RID ledger and its freeing, the announcements, and, since ADR-0001 was accepted on 2026-12-14, the catalog of baked manifests and loading a baked place. What the store holds (and the `CollectStep` seam) waits on ADR-0003 (story 014). Warming the renderer (`WarmUpTask`) no longer waits: ADR-0002 was accepted on 2026-12-13.

Milestone 2 asks for "one real place made through the real pipeline"; with ADR-0001 accepted on 2026-12-14 it can load (story 013, after place-pipeline story 017 bakes `gate_court`).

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

- Baked chunks, manifests and loading a baked place: **Unblocked 2026-12-14: ADR-0001 Accepted** (ADR-0008 D3, D11; manifest 2026-12-14.1). Stories 004, 012 and 013.
- Store calls, `set_place` and moving a record's place through a `FieldWriter`: **Blocked until ADR-0003 is accepted** (ADR-0008 D4, D9). Story 014, written as Blocked.
- `WarmUpTask` and the render bridge on `place_loaded`: **Unblocked 2026-12-13: ADR-0002 Accepted** (ADR-0008 D4; manifest 2026-12-13.2, Blocked Until Accepted). Stories for them can now be written.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every validation item of the governing records that this module owns is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
- A test proves every RID a place made is freed when it is left (ADR-0008 D6)

## Stories

In dependency order. Manifest Version 2026-12-14.1 on every story.

| # | Story | Type | Estimate | Status | ADR |
|---|-------|------|----------|--------|-----|
| 001 | [`CellStates`: query state and navigation readiness per cell, `NOT_LOADED` outside every cell](story-001-cell-states.md) | Logic | S | Complete (2026-12-14) | ADR-0008, ADR-0010 |
| 002 | [`NavMaps`: one active map per size class, async off, regions per cell, maps freed at teardown](story-002-nav-maps.md) | Integration | M | Complete (2026-12-14) | ADR-0008, ADR-0010 |
| 003 | [`PlaceFiles`: `MemoryPlaceFiles` and a never-blocking `ThreadedPlaceFiles`, each request taken once](story-003-place-files.md) | Integration | M | Complete (2026-12-14) | ADR-0008 |
| 004 | [`PlaceCatalog`: manifests read once, bad ones `REFUSED`](story-004-place-catalog.md) | Logic | M | Complete (2026-12-14) | ADR-0008, ADR-0001 |
| 005 | [The `LoadedPlace` ledger, its free order, and its four read views](story-005-loaded-place-ledger-and-views.md) | Integration | L | Complete (2026-12-13) | ADR-0008, ADR-0010, ADR-0001 |
| 006 | [`CellJob` and `PartJob`: chunk bodies built in scratch, moved, probed, scene, regions; the in-memory test place](story-006-cell-and-part-jobs.md) | Integration | L | Complete (2026-12-13) | ADR-0008, ADR-0010, ADR-0001 |
| 007 | [`PlaceRoot` and `LoadPlaceTask`: a whole place a bounded slice a frame, `cell_loaded` and `place_loaded` at `DONE`; the place harness](story-007-place-root-and-load-place-task.md) | Integration | L | Complete (2026-12-13) | ADR-0008, ADR-0004, ADR-0005, ADR-0006 |
| 008 | [`LeavePlaceTask` and `free_held`: the played flag, `place_change_began`, `area_left`, every RID freed, `cell_unloaded`](story-008-leave-place-task-and-free-held.md) | Integration | M | Complete (2026-12-14) | ADR-0008, ADR-0004, ADR-0006 |
| 009 | [Failures name their key, abandon keeps finished cells, "try again" rebuilds, strays are taken](story-009-failures-abandon-retry-and-strays.md) | Integration | M | Complete (2026-12-14) | ADR-0008, ADR-0004 |
| 010 | [`teardown()` frees everything, safe twice, no leak line at quit](story-010-teardown-frees-everything.md) | Integration | S | Complete (2026-12-14) | ADR-0008, ADR-0005 |
| 011 | [`arrival(arrival_id, out)` for Movement's `place_at`](story-011-arrival-placements.md) | Logic | S | Complete | ADR-0008, ADR-0001 |
| 012 | [A place written by the real bake loads from disk through `ThreadedPlaceFiles`, equal to `MemoryPlaceFiles`](story-012-real-baked-place-through-threaded-files.md) | Integration | M | Complete (2026-12-13) | ADR-0008, ADR-0001 |
| 013 | [App builds World structure at Boot, `gate_court` loads behind Loading, the lead wires `place_loaded` to the render bridge (wiring 19)](story-013-app-builds-world-structure-and-loads-gate-court.md) | Integration | L | Complete | ADR-0008, ADR-0005, ADR-0006, ADR-0002, ADR-0004 |
| 013b | [The game closes clean after a place has loaded](story-013b-clean-exit-after-a-place-load.md) | Integration | M | Ready | ADR-0005, ADR-0002 |
| 013c | [The launch Loading places the party at the arrival point](story-013c-launch-places-the-party-at-arrival.md) | Integration | S | Complete | ADR-0005, ADR-0010 |
| 014 | [The store: collect, `cell_loaded` and `cell_unloaded`, `game/world.place`, `load_place_task(&"")`, `PlaceTasks`](story-014-store-collect-and-place-tasks.md) | Integration | L | Complete (App lines carried by 013) | ADR-0003, ADR-0008, ADR-0005 |

Owned elsewhere, cross-referenced and not duplicated here (ADR-0020 and ADR-0008's amendment of 2026-12-14): piece numbering and `PieceTable` (place-pipeline story 068); the loader's piece and part-picture instance RIDs in `PlaceRenderView` and far forms at load (place-pipeline story 076, its code in this module's files); `PieceCuller` and culling checks (place-pipeline stories 022, 077, 078); `LightPool` and hidden lights (period-rendering story 032); the far picture and its camera (period-rendering stories 033 to 036); `WarmUpTask` (period-rendering story 025, Complete); the bridge's `_on_place_loaded` (period-rendering story 029).

## Producer decisions (2026-12-14)

Made under the owner's standing instruction ("i auto approve everything", on the decisions page) and `automation: guided`; the coordinator asked for no questions.

1. **Scope: 14 stories, the smallest set that loads, swaps, frees and announces a baked place.** The aim was the baked `gate_court` behind Loading, under `PlaceRoot`, every RID freed on leave, the five signals announced, the party able to stand in it (`arrival` for Movement's `place_at`). Left out on purpose, no story yet: crossings in play (`cross_to`, Crossing mode, Decision 10's displaced crossing: they need a second place and the Crossing screen), Validation 11, and the reference-machine checks (Validation 16 to 19, by hand under ADR-0013).
2. **AC load per story: 2 to 5, not 1.** `story_granularity` resolves to `fine` (one criterion a story) at `rigor: full`; that would have made about 45 stories against the coordinator's aim of 8 to 14. The place-pipeline stories, the format model, carry 4 to 6. Each story here is one implementable behaviour with 2 to 5 GIVEN/THEN criteria.
3. **The store is cut out of every Ready story and gathered in story 014 (Blocked on ADR-0003).** Stories 007 and 008 build `setup` without `store` and `collect_step`, `LoadPlaceTask` `DONE` without `WorldState.cell_loaded` and the `game/world.place` write, and `LeavePlaceTask` slice 2 without the collect. Boot story 006 lists `CollectStep` and `PlaceTasks` as blocked on ADR-0003, so the `WorldPlaceTasks` adapter is in 014 too; until then the tasks are made by `WorldStructure` methods of the same names. ADR-0005 and ADR-0008 list ADR-0003 in `depends_on`; the skill's rule would block every story on that, but the control manifest scopes the block to the store parts, so the other stories are Ready (the same reading the other epics used).
4. **ADR-0020 work is cross-referenced, not duplicated.** Place-pipeline story 076 builds the loader's piece RIDs and far forms in this module's files (its own note says it moves here once these stories exist; it stays there, since it is written and Ready; it needs stories 005 and 007 here, which its own Dependencies do not yet list, a one-line edit for that epic's owner). `PieceTable` stays with place-pipeline story 068.
5. **The place harness and the in-memory test place are built by the first stories that need them** (test place in 006, harness in 007), not as a story of their own.
6. **Real baked files without waiting for `gate_court`.** Story 012 loads the bake's own fixture court, baked to `user://`, so the threaded loader is proved against real bake output now. `gate_court` loads at Boot in story 013, which depends on place-pipeline story 017's bake criterion; 017's load criterion is in turn met by this epic's loader (stories 007 and 012). The two epics meet at that one point, with no cycle.
7. **Story 013 is the App story, and its last criterion is the lead's wiring.** `src/app/` is the lead's: stages 7, 10 (e), 11 and 13, the `Services` fields, `wire_world_structure` and wiring 19 (`world_structure.place_loaded` to `render_bridge._on_place_loaded`). It also removes the stale `"render bridge": "ADR-0002 (Proposed)"` entry in `WiringCatalogue.BLOCKED` (ADR-0002 was accepted 2026-12-13). The launch list for this milestone is `[load_place_task(launch_place), warm_up_task()]`; other tasks join as their owners land. `launch_place` is data in `world_knobs.json` (lead ruling flagged, default there).
8. **External gaps named as dependencies, not taken on.** App's stage 9 `WorldDisplay` and stage 10 (b) render-bridge lines are owed to the boot epic with no story written (period-rendering story 006 names them); `world_nav_classes.json` is world queries story 029's (not yet a file); a Loading screen does not exist in `src/ui/`. Story 013 depends on the first two and records the third in its notes. These are the main schedule risks to Milestone 2's "one real place".
9. **Open lead rulings left with defaults in the stories**: who calls `WorldQuery.forget_faults()` at the end of a visit (008; default an App row on `area_left`); whether `arrival` answers before `DONE` (011; default false); whether `src/world/` is on the list of folders allowed to name engine servers (002; default add it); `launch_place` in `world_knobs.json` (013).
10. **QA review applied by the producer.** `review_mode: full` asks for the `QL-STORY-READY` gate through the qa-lead agent; the coordinator's brief said to apply the QA lens myself and spawn no agent. Every criterion was checked for a fixture and one observable result; each story's QA Test Cases point at `/qa-plan`. Story 014 is `NOT ASSESSED` (its record is Proposed).
11. **`production/epics/index.md` is not updated**: the brief allowed writes only inside this epic's folder. Its row for this epic should read "14 stories".

## Lead rulings (2026-12-14)

1. ADR-0003 was accepted on 2026-12-14 (manifest 2026-12-14.2), so story 014 is Ready. It is built after 007 and 008.
2. The open defaults written in the stories are accepted:
   - an App row on `area_left` calls `WorldQuery.forget_faults()` (008);
   - `arrival` answers false before `DONE` (011);
   - `src/world/` may name `NavigationServer3D` and `PhysicsServer3D` for the ledger and the maps, which the control manifest already allows (Forbidden list, ADR-0010 Guidelines) (002);
   - `launch_place` is data in `world_knobs.json` (013).
3. The QA lens the producer applied stands. `/qa-plan` runs before the sprint.
4. The boot epic owes stories for App's stage 9 `WorldDisplay` and stage 10 (b) render-bridge lines. The lead writes them before story 013.
5. The Loading screen belongs to the interface-kit and game-flow epics. If it is missing when 013 is built, 013 uses the fallback its story names.

## Lead rulings (2026-12-14, stories 001 to 004)

1. `CellStates.cell_size` is a read-only property, because `PhysicsWorldQuery.setup` reads it as one. The technical director adds `var cell_size: float  # read-only` to ADR-0008's Key Interfaces in its next revision.
2. The navigation timing probe is in `docs/engine-reference/godot/modules/navigation.md`.
3. `PlaceCatalog.add_manifest(manifest, report, place_name = &"")` is accepted. Story 007's harness passes the test place's name.
4. A folder under `assets/baked/` with no `manifest.res` is one `REFUSED`. Accepted.
5. `test_threaded_files_written_class_comes_back` failed once and has not failed since. Its assertion now names what came back. It stays open in story 003. If it fails again, the run's message is the evidence, and story 012 (a really baked place through `ThreadedPlaceFiles`) does not close until it is explained.
6. `StandInCellStates` goes when world queries retypes `PhysicsWorldQuery` to `CellStates` (a world-queries follow-up). `StandInGroundKinds` stays until story 005.

## Lead rulings (2026-12-14, stories 005 and 006)

1. The additions to `LoadedPlace` are accepted: `hold(place_name, manifest, place_node)`, `add_scene`, `set_part_picture`, the read calls and the test seam `record_free_order`. So are `HeldPlace` as the shared state behind the views, and `PlaceRenderView.suns()` answered from the held place's suns once per `place_loaded`. The technical director lists them in ADR-0008's Key Interfaces at its next revision.
2. `PartJob.run_step(files, ledger, space, scratch, registrar, part_bodies)` is accepted.
3. A part body that fails `body_get_space` reports `sys.loading.cell_probe_failed`. Accepted.
4. The `sys.loading.*` keys have no text file yet. Story 009 (failures name their key) adds them to the text table with their words.
5. `StandInGroundKinds` goes when world queries' ground-kinds test reads a real `LoadedPlace`. That is a world-queries follow-up, after story 018.
