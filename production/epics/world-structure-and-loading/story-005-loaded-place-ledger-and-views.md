# Story 005: The `LoadedPlace` ledger records every body, shape, region and node of the held place, frees them in Decision 6's order, and answers through its four read views

> **Epic**: World structure and area loading
> **Status**: Ready
> **Layer**: Core (`src/world/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** a ledger in which a test enters two cells of two chunk bodies each (made with `PhysicsServer3D` in a test space), one region a cell and one part, **THEN** `rid_count()` counts every body and region entered, `cell_ids()` gives both cells in entry order; **WHEN** `free_all` runs, **THEN** every body and region RID is invalid on its server afterwards, each body was freed before its shape reference was dropped (recorded order), the part went through `PartRegistrar.remove_part`, the place node is freed (not queued), and `rid_count()` is 0.
- [ ] **GIVEN** the views taken from the ledger before any place is entered and kept, **WHEN** a place is entered, freed, and another entered, **THEN** each view object is the one taken at the start and answers for the place held at each point; with none held `ground_kind` is `&""`, `fall_out_height()` is -INF, `chunk_light` is null, `manifest()` is null and `room_at` is -1.
- [ ] **GIVEN** a held place, **THEN** `ground_kind(chunk_body, face)` gives the kind from that chunk's face table (and from the part's table for the part's body), `&""` for a body not of the place; `chunk_light(body)` holds that chunk's `get_faces()` and `face_light`, made once at entry; `render_view().manifest()` is null until the ledger is marked `done`, then the place's manifest; `room_at` follows `RoomAt.in_cell` over the cell containing the point.
- [ ] **GIVEN** the test place's two rooms (one with a sound id), **THEN** `room_sound_at` gives the baked id in that room and `&""` in the other room, in no box, and before the place is marked played (Validation 15b); 1,000 calls of each view's answer allocate nothing.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-001-place-data-classes-round-trip.md`; world queries `story-005-parts-moved-only-through-the-part-mover.md` (`PartRegistrar`)
- Unlocks: `story-006-cell-and-part-jobs.md`, `story-008-leave-place-task-and-free-held.md`; place-pipeline `story-076-loader-records-piece-rids.md`; world queries `story-013-ground-kinds-and-the-fall-out-height.md` (stand-in retired), `story-014-app-hands-the-physics-world-query.md`; sound `story-025-room-sound-with-a-stand-in-view.md` (stand-in retired)
