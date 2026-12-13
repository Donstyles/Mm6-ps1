# Story 005: The `LoadedPlace` ledger records every body, shape, region and node of the held place, frees them in Decision 6's order, and answers through its four read views

> **Epic**: World structure and area loading
> **Status**: Complete
> **Layer**: Core (`src/world/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-13 (built test-first)

## Context

Decision 6: one `LoadedPlace` record per held place (made at Boot stage 7, refilled in place, never replaced): per cell its bodies and the shapes they use, its regions, its scene node; per part its body, shape and picture. Every RID is entered in the call that makes it and leaves in the call that frees it. `free_all` frees per body `free_rid` and then drops its shape, per region `free_rid`, parts out through `PartRegistrar.remove_part`, `Place` removed and `free()`d, the record cleared. Its four read views, made once with it: `ground_view()` (`GroundKinds`, for `PhysicsWorldQuery`), `room_sound_view()` (`RoomSounds`, for Sound), `chunk_light_view()` (`ChunkLightView`, for Figures), `render_view()` (`PlaceRenderView`, for the render bridge). None allocates per call.

`PlaceRenderView` already exists as an abstract base (period-rendering story 005, with `manifest()` from story 029, `suns()` and `door_shut()`); this story writes the real view over the ledger. ADR-0020's additions to it (instance RIDs per piece and part picture) are place-pipeline story 076's, built in this module's files; `PieceTable` is place-pipeline story 068's. World queries stories 013 and the sound epic's story 025 stand these views in today.

**GDD**: none (system 3 has no GDD until Milestone 2); `docs/architecture/adr-0008-scene-management-and-area-loading.md` stands in (architecture § 3.2).
**Requirement**: none of this module's own. Serves TR-movement-022 (ground kind and fall-out height) and TR-feedback-020 through the views.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0008: Scene management and area loading (Decision 6, Guidelines 2 and 12, Key Interfaces `LoadedPlace`, `GroundKinds`, `ChunkLight`, `ChunkLightView`, `PlaceRenderView`, `RoomSounds`; amendment 2026-12-14); ADR-0010: Collision, bodies and navigation (Decisions 7 and 9); ADR-0001: How places are made (face tables, rooms)
**ADR Decision Summary**: ADR-0008 Decision 6: free server RIDs by hand (P2), hold the shape while its body lives (P2), free everything before shutdown (P3, P7), `free()` never `queue_free()`, `live_rid_count()` for tests. Views answer for whichever place is held and change only inside the two place tasks. ADR-0010 Decision 7: a hit's kind from `GroundKinds.ground_kind(body, face_index)`; Decision 9: `fall_out_height()` is -INF when no place is held. Amendment 2026-12-14: `PlaceRenderView` gains piece RIDs (place-pipeline 076).
**ADR Version**: ADR-0008 2026-12-13 (amended 2026-12-14); ADR-0010 2026-12-13; ADR-0001 2026-12-12, accepted 2026-12-14
**ADR status check**: Accepted, all. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `PhysicsServer3D.body_create`, `body_add_shape`, `free_rid`; `Shape3D.get_rid`; `ConcavePolygonShape3D.get_faces`. Order measured by P2, P3, P7: body freed before its shape reference is dropped. Check each name in the 4.7.2 class reference.

**Control Manifest Rules (Core, Places and loading)**:
- Required: world bodies are server bodies made with `PhysicsServer3D`, each RID in the ledger; free with `free_rid` by hand, shape after body. (ADR-0008 D6)
- Required: place nodes are freed with `free()`. (ADR-0008 D6)
- Forbidden: `queue_free` anything under PlaceRoot. (ADR-0008 D6)
- Forbidden: sound culled by the piece table. (ADR-0020 D3, G5) (`RoomSounds` reads rooms only)

---

## Acceptance Criteria

- [x] **GIVEN** a ledger in which a test enters two cells of two chunk bodies each (made with `PhysicsServer3D` in a test space), one region a cell and one part, **THEN** `rid_count()` counts every body and region entered, `cell_ids()` gives both cells in entry order; **WHEN** `free_all` runs, **THEN** every body and region RID is invalid on its server afterwards, each body was freed before its shape reference was dropped (recorded order), the part went through `PartRegistrar.remove_part`, the place node is freed (not queued), and `rid_count()` is 0.
- [x] **GIVEN** the views taken from the ledger before any place is entered and kept, **WHEN** a place is entered, freed, and another entered, **THEN** each view object is the one taken at the start and answers for the place held at each point; with none held `ground_kind` is `&""`, `fall_out_height()` is -INF, `chunk_light` is null, `manifest()` is null and `room_at` is -1.
- [x] **GIVEN** a held place, **THEN** `ground_kind(chunk_body, face)` gives the kind from that chunk's face table (and from the part's table for the part's body), `&""` for a body not of the place; `chunk_light(body)` holds that chunk's `get_faces()` and `face_light`, made once at entry; `render_view().manifest()` is null until the ledger is marked `done`, then the place's manifest; `room_at` follows `RoomAt.in_cell` over the cell containing the point.
- [x] **GIVEN** the test place's two rooms (one with a sound id), **THEN** `room_sound_at` gives the baked id in that room and `&""` in the other room, in no box, and before the place is marked played (Validation 15b); 1,000 calls of each view's answer allocate nothing.

---

## Implementation Notes

- `PlaceRenderView` is the abstract base already in `src/world/place_render_view.gd`; the ledger's view is a subclass (`LedgerRenderView` or similar) and must answer `suns()` from the held `Place` node's one `DirectionalLight3D`. `door_shut` stays the base's `false` until a door's state has an owner (period-rendering story 030's open ruling).
- World queries stories 012 and 013 retype their `RefCounted` fields and drop `StandInCellStates` and `StandInGroundKinds` once this and story 001 land: their epic's follow-up, named in their rulings.
- `RoomSounds` needs the played flag, which the ledger holds (`played`), set by World structure (story 008).

---

## Out of Scope

- Piece RIDs, far forms in the ledger: `production/epics/place-pipeline/story-076-loader-records-piece-rids.md`. `PieceTable`: `production/epics/place-pipeline/story-068-pieces-and-piece-at.md`.
- Filling the ledger from a real load (stories 006, 007).

---

## Files

- `src/world/loaded_place.gd`, `src/world/ground_kinds.gd`, `src/world/chunk_light.gd`, `src/world/chunk_light_view.gd`, `src/world/room_sounds.gd`, `src/world/ledger_render_view.gd`
- `tests/integration/world/loaded_place_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: the producer applied the QA lens; criterion 1's "freed before its shape was dropped" needs the ledger to log its free order for the test, a seam the implementer adds. The qa-lead agent was not run, per the coordinator's brief.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/world/loaded_place_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (2026-12-13)

- `tests/integration/world/loaded_place_test.gd`: 11 tests, 11 pass, exit 0, no `WARNING` or `ERROR` line (so no "RID allocations ... leaked at exit" line: `tests/run.sh` fails on one). Criterion 1: two cells of two chunk bodies (made with `PhysicsServer3D` in a scratch `World3D`), a region a cell on class 0's map, one part with its picture under `Place/Parts`; `cell_ids()` `["0_0", "1_0"]`, `rid_count()` 7; after `free_all` the recorded order is exactly `free_body`/`drop_shape` per body, then `free_region` per region, then `remove_part`, the part's `free_body` and `drop_shape`, then `free_place`; the `RecordingPartRegistrar` saw `remove_part`; the place node and picture are invalid in the same call; a `WeakRef` to a chunk shape is empty; rays at both floors and the part miss in the same call; the map holds no region two ticks later; `rid_count()` 0. Also: `free_all` clears `CellStates` and is safe twice; the entry reads (`bodies_of`, `chunk_of`, `scene_of`, `region_of`, `iteration_id_of`, `largest_iteration_id`, `part_body`). Criterion 2: the four views taken before any place answer `&""`, -INF, null, null, -1, `&""` and no suns; after a place, its answers; after `free_all`, the none-held answers again; after a second place (other fall-out height and hall sound), the same four objects give the second place's answers. Criterion 3: kinds from the chunk runs (last stone face, first wade face), from the part's own table, `&""` for a body not of the place and a face below 0; `chunk_light` holds `get_faces()`, `face_light` and identity `to_local`, the same object on every call, and is null for a part; `manifest()` null until `done`, then the manifest; `room_at` equal to `RoomAt.in_cell` over the containing cell, -1 in no box and outside every cell; `suns()` is the `Place` node's `Sun`. Criterion 4: `room_sound_at` gives `hall_hum` in the hall, `&""` in the yard, in no box, outside every cell, and before `played`; 1,000 calls of each view's answer (six answers) change neither `OBJECT_COUNT` nor `OS.get_static_memory_usage()`. Plus: the ledger's `ground_view()` handed to `PhysicsWorldQuery.setup` in place of `StandInGroundKinds` gives `wade` for a ray on cell 0_0's second chunk and `wood` on the part, and the place's fall-out height.
- Seen failing: `BROKEN res://tests/integration/world/loaded_place_test.gd: the suite does not load` (Parse Error: Could not find type "LoadedPlace", "GroundKinds", "RoomSounds", "ChunkLightView") before the classes existed.
- Deliberate break 1: the chunk bodies' `PhysicsServer3D.free_rid` in `free_all` replaced by `pass`; the run crashed (signal 11, exit 134) after the first test: the shapes were dropped while their bodies lived, ADR-0008's P3. Restored, 11 pass.
- Deliberate break 2: `parts.remove_part` skipped in `free_all`; `test_two_cells_counted_in_entry_order...` (order without `remove_part`, the registrar never told) and `test_free_all_sets_every_cell...` FAILED, 9 passed 2 failed. Restored, 11 pass.
- Deliberate break 3: the regions' `NavigationServer3D.free_rid` replaced by `pass`; `test_two_cells...` FAILED (`every region freed expected 0, got 2`) and the run printed `ERROR: 24 RID allocations of type '11NavRegion3D' were leaked at exit` (TEST RUN FAILED, exit 3). Restored, 11 pass.

### Choices made

- The views do not hold the ledger: all four and the ledger share one `HeldPlace` (`src/world/held_place.gd`, a file this story's list did not name), refilled per place and never replaced, so no reference cycle and no `Callable` per call.
- Lead ruling needed: accept these additions to ADR-0008's Key Interfaces `LoadedPlace`: `hold(place_name, manifest, place_node)` (the views need the manifest for `fall_out_height` and `room_at` from the load's start; `place_name` and `place_node` are read-only properties set by it), `add_scene(cell_id, scene)`, `set_part_picture(part_id, picture)` (a part's body is entered in the call that makes it, before its picture exists, so `add_part`'s `picture` may be null), the reads `bodies_of`, `chunk_of`, `scene_of`, `region_of`, `iteration_id_of`, `largest_iteration_id` (for `LoadPlaceTask` step 3's sync check), `part_count`, `part_body`, `part_picture`, and the tests' seam `record_free_order(log)`.
- Lead ruling needed: `PlaceRenderView.suns()` (period-rendering story 029's seam) is confirmed by the real view: it answers every `DirectionalLight3D` under the held `Place` node (`find_children`, owned false), allocating, read once per `place_loaded`. ADR-0008's Key Interfaces should list it.
- `room_at` answers for the held place from `hold`, not only after `done` (ADR-0008 says "-1 ... with no place held"); `manifest()` is null until `done`. `RoomSounds` answers only once `played`.
- Every chunk gets a `ChunkLight`, a `body_only` one too (faces, empty `face_light`); the view is null only for a body that is not a chunk (a part included).
- `free_all(cells, parts)` clears `CellStates` with `clear_all()` (every point `NOT_LOADED`); it does not touch `NavMaps`: `free_held` calls `NavMaps.clear_regions()` after it (story 008). The scratch space is not entered yet: `LoadPlaceTask` makes it (story 007), which should add `add_space`/its free if the ledger is to count it.
- `StandInGroundKinds` (`tests/support/fakes/stand_in_ground_kinds.gd`) is kept. It can go once `tests/integration/world_query/world_query_ground_kinds_test.gd` (world queries' file, not this story's) builds a `LoadedPlace` and reads `ground_view()`; that test also reads the stand-in's `kind_reads` counter, which the real view does not have (it would assert `engine_queries()` alone). `PhysicsWorldQuery.setup` can then type `kinds` as `GroundKinds` (world queries follow-up, their epic's ruling).
- New test support: `tests/support/fakes/recording_part_registrar.gd` (`RecordingPartRegistrar`), and the test place `tests/support/factories/test_place.gd` (`TestPlace`) and `test_place_maker.gd` (`TestPlaceMaker`), story 006's, built here first because criterion 4 reads its rooms.

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-001-place-data-classes-round-trip.md`; world queries `story-005-parts-moved-only-through-the-part-mover.md` (`PartRegistrar`)
- Unlocks: `story-006-cell-and-part-jobs.md`, `story-008-leave-place-task-and-free-held.md`; place-pipeline `story-076-loader-records-piece-rids.md`; world queries `story-013-ground-kinds-and-the-fall-out-height.md` (stand-in retired), `story-014-app-hands-the-physics-world-query.md`; sound `story-025-room-sound-with-a-stand-in-view.md` (stand-in retired)
