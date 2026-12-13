# Story 009: `PhysicsWorldQuery.ray` keeps to its mask, tells a part from a chunk by its RID, and follows the start rule in every case

> **Epic**: World queries, bodies and navigation
> **Status**: Complete
> **Layer**: Foundation (`src/core/world_query/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

`PhysicsWorldQuery` is the real `WorldQuery`, reading the world's direct space state in each call (ADR-0010 Decision 2). The ray is first because sight, shots, aim, the read and Sound's walls all use it. A ray hits at its own start (P7), so the start rule decides whether a hit at the start stands.

**GDD**: `docs/architecture/architecture.md` (§ 6.6, § 13.3). Platform module, no system GDD.
**Requirement**: none of this module's own. Serves `TR-sound-008`, `TR-hits-007`, `TR-behaviour-004`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: ADR-0010 Decision 1: layers 1 chunks, 2 parts, 3 body-only walls; a part is told by its body's RID (`MoverRegistry.part_of`), never by layer. Decision 2: `ray` costs 1 engine query, 2 when the start rule re-casts. **The start rule**: a first hit within `ray_start_skin` (1 mm) of `from` stands at fraction 0 when the ray points into the surface (`dir.dot(normal) < -0.01`); otherwise one re-cast from `from + normal * ray_recast_offset` (2 mm), and a hit again within the skin of that start is ignored. Key Interfaces: `setup(world: World3D, registry, cells, kinds, knobs, logger)`. Guideline 2: never keep a `PhysicsDirectSpaceState3D` across frames.
**ADR Version**: ADR-0010 2026-12-13
**ADR status check**: Accepted. Built on hand-made test geometry; nothing of ADR-0001's bake. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Jolt (default since 4.6). `PhysicsRayQueryParameters3D` with `hit_back_faces` on and `hit_from_inside`; every test shape `backface_collision` on (ADR-0010 D15). `enable_ray_cast_face_index` must be on for `face_index` (P8). Read the space state inside the call (`world.direct_space_state`). Check each name against 4.7.2's class reference (`godot --doctool`).

**Control Manifest Rules (Core, World queries)**:
- Required: masks: `MASK_WORLD` for every ray. (ADR-0010 D1)
- Forbidden: never keep a `PhysicsDirectSpaceState3D` across frames. (ADR-0010 Guidelines)

---

## Acceptance Criteria

*From ADR-0010 Validation 1 (masks, kinds by RID, each start rule case):*

- [x] **GIVEN** a test space with a floor chunk on layer 1, a part (a closed box, and a one-quad door leaf) on layer 2 entered in a real `MoverRegistry`, and a body-only wall on layer 3, **WHEN** rays are cast with `MASK_WORLD`, **THEN** the floor answers `STATIC` with its face index of 0 or more, the part answers `PART` with its `part_id`, and the layer 3 wall is passed; with `MASK_PARTS` the floor is passed.
- [x] **GIVEN** the start rule's five cases, **WHEN** a ray starts on the floor pointing away, on the floor pointing into it, on the door leaf pointing through it, grazing along the floor, and inside the closed box, **THEN** they answer clear, blocked at fraction 0 (`started_inside` true), blocked, clear, and a hit on the box; the hit normal faces the ray's side with back faces on; each answer used at most 2 engine queries.

---

## Implementation Notes

- `src/core/world_query/physics_world_query.gd`: one `PhysicsRayQueryParameters3D` kept and refilled per call. `cells` and `kinds` may be null in this story's test (NOT_LOADED is story 012, ground kinds story 013): guard them and leave `ground_kind` &"".
- Count engine queries through a seam in the class (a counter incremented beside each engine call) so the test can assert it; ADR-0013 D10 asserts counts, never times.
- The test builds its space with `PhysicsServer3D` (or a `World3D` made in the test) and frees every RID in `after_each`. Geometry follows the world-query spike (`prototypes/world-query-spike/`).

---

## Out of Scope

- Story 010: `sweep`, `overlap`. Story 011: `ground_at`. Story 012: `NOT_LOADED`. Story 013: ground kinds.

---

## Files

- `src/core/world_query/physics_world_query.gd`
- `tests/integration/world_query/world_query_ray_test.gd`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/world_query/world_query_ray_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: `tests/integration/world_query/world_query_ray_test.gd`, 15 of 15 (`bash tests/run.sh tests/integration/world_query`: 27 of 27 with story 010; `tests/unit`: 1180 of 1180; `tests/integration`: 340 of 340)

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-005-parts-moved-only-through-the-part-mover.md`, `production/epics/world-queries-and-navigation/story-008-world-query-base-records-and-fake.md`
- Other epics: Boot story 017 sets `project.godot`'s physics settings (`production/epics/boot-and-composition-root/story-017-physics-behaviour-check.md`); if it has not, this story adds them as that story's Implementation Notes list.
- Unlocks: stories 010 to 012, 014 of this epic

## Completion Notes

**Completed**: 2026-12-13

- Built: `src/core/world_query/physics_world_query.gd` (`PhysicsWorldQuery extends WorldQuery`): `setup(world, registry, cells, kinds, knobs, logger)` and `ray` with Decision 2's start rule. The space state is read from `world.direct_space_state` inside every call (a body entered after `setup` is seen by the next ray: tested). One `PhysicsRayQueryParameters3D` is kept and refilled. Kind by RID through `MoverRegistry.part_of`; `face_index` and `body` from the engine; `ground_kind` stays &"" (story 013). Query-count seam: `ray_queries`, `cast_queries`, `rest_queries`, `overlap_queries`, `reset_query_counts()`, `engine_queries()`. `ground_at` logs one fault a call and answers no ground (story 011); `cell_state` answers QUERYABLE (story 012); `fall_out_height` -INF (story 013). Test helper `tests/support/factories/scratch_space.gd` (`ScratchSpace`: a `World3D` with server static bodies, trimesh `backface_collision` on, `free_all()` frees bodies, then shapes, then the world).
- `project.godot`: boot story 017 had not set the physics settings, so they are added as its Implementation Notes list (checked against 4.7.2's `--doctool` reference): `physics/3d/physics_engine="Jolt Physics"`, `physics/3d/run_on_separate_thread=false`, `physics/jolt_physics_3d/queries/use_enhanced_internal_edge_removal=true`, `physics/jolt_physics_3d/queries/enable_ray_cast_face_index=true`, `navigation/world/map_use_async_iterations=false`, `navigation/world/region_use_async_iterations=false`. Probed before: with the key absent the setting reads `DEFAULT` and the space state is `GodotPhysicsDirectSpaceState3D` (GodotPhysics3D, not Jolt); after, `JoltPhysicsDirectSpaceState3D`.
- Probes run (Jolt 4.7.2 headless, scratch project, scripts in the session scratchpad): (1) a ray starting exactly on a trimesh face, `hit_from_inside` off, hits at its start with the normal always facing back along the ray, whichever way it points (floor away: normal down; floor into: up; the leaf both ways: against the ray); with `hit_from_inside` on, that normal is zero. So Decision 2's `dir.dot(normal)` cannot tell into from away at an exact start. (2) With `hit_back_faces` off, a shape's `backface_collision` on does not override it: only the face whose front the ray goes into answers (floor away: miss; floor into: hit). (3) Inside a convex box shape: miss with `hit_from_inside` off; hit at the start, zero normal, `face_index` -1 with it on. Inside a closed trimesh box: the exit face, its normal toward the ray, either way. (4) A ray starting 0.5 mm off a face: into it, a hit with the face's normal toward the ray; away, a miss. Exactly grazing a face: a miss. (5) `face_index` 0 or more on every trimesh hit with the setting on. (6) Freeing a space (or a `World3D`) while bodies are still in it crashed the engine (signal 11): bodies are freed first.
- The start rule as built (doc comment on `ray`): first ray with back faces and `hit_from_inside` on. A first hit within `ray_start_skin` with a normal: stands at fraction 0 when `dir.dot(normal) < -0.01`, otherwise one re-cast from `from + normal * ray_recast_offset` (the line moved parallel), a hit within the skin of that start ignored. With a zero normal: inside a convex shape (shape type not a trimesh or height map) it stands, normal `-dir`; on a trimesh face the one re-cast is the same line with back faces off, and a hit within the skin whose normal faces the ray stands, otherwise that re-cast is the answer.
- Seen failing first (test before code): `SCRIPT ERROR: Parse Error: Could not find type "PhysicsWorldQuery" in the current scope.` and `Identifier "PhysicsWorldQuery" not declared in the current scope.` (`BROKEN ... world_query_ray_test.gd: the suite does not load`). With the code, 15 of 15 at once.
- Broken on purpose and restored: the side read with back faces on gave `line 154: straight up off the floor: clear` and `line 155: slanting up off the floor: clear`; kind by layer in place of the RID gave `line 107: the box's part id expected &"box_part", got &"x"`; no start rule gave `line 179: a first hit within the skin stands at fraction 0 expected 0.0, got 0.0004997...` and `line 225: started_inside`; no convex branch gave `line 222: a hit`; always re-casting gave `line 179: ... got 0.0024987...`.
- Deviations: a ray starting exactly on a face and pointing into it uses 2 engine queries, not 1 (the AC's at most 2 holds).
- Readings (Lead ruling needed):
  1. "Into the surface" at an exact start is read by the face's front (its winding), the only side Jolt can tell: on the one-quad leaf, a ray through it against its front is blocked; one leaving by its front is clear. In that leaving case the re-cast has back faces off, so a one-sided face met from behind further along that same line is missed. Only rays starting within 1 mm of a face take this path.
  2. A ray starting exactly on a convex shape's face is read as inside it (blocked at fraction 0): Jolt answers the same as inside.
  3. `setup` types `cells` and `kinds` as `RefCounted`: `CellStates` and `GroundKinds` do not exist yet (world structure's). Retype when they land (stories 012, 013).
  4. A miss leaves `point` at `from` and `fraction` 0, as `FakeWorldQuery` and `NoWorldQuery` do.
  5. The engine's answer `Dictionary` is made by the engine on each call; nothing else is allocated per call.
- Owed: boot story 017 finds its `project.godot` lines already in place (its Behaviour check is still its own). Story 014 hands the query to owners.

## Lead rulings (2026-12-13)

Every "Lead ruling needed" above is accepted as built and recorded in ADR-0010's third amendment of 2026-12-13 (start rule read by a back-faces-off re-cast; `body_of_part`; `cells` and `kinds` retyped when built). The `project.godot` physics lines are accepted; boot story 017 finds them in place.
