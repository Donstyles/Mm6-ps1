# Story 009: `PhysicsWorldQuery.ray` keeps to its mask, tells a part from a chunk by its RID, and follows the start rule in every case

> **Epic**: World queries, bodies and navigation
> **Status**: Ready
> **Layer**: Foundation (`src/core/world_query/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** a test space with a floor chunk on layer 1, a part (a closed box, and a one-quad door leaf) on layer 2 entered in a real `MoverRegistry`, and a body-only wall on layer 3, **WHEN** rays are cast with `MASK_WORLD`, **THEN** the floor answers `STATIC` with its face index of 0 or more, the part answers `PART` with its `part_id`, and the layer 3 wall is passed; with `MASK_PARTS` the floor is passed.
- [ ] **GIVEN** the start rule's five cases, **WHEN** a ray starts on the floor pointing away, on the floor pointing into it, on the door leaf pointing through it, grazing along the floor, and inside the closed box, **THEN** they answer clear, blocked at fraction 0 (`started_inside` true), blocked, clear, and a hit on the box; the hit normal faces the ray's side with back faces on; each answer used at most 2 engine queries.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-005-parts-moved-only-through-the-part-mover.md`, `production/epics/world-queries-and-navigation/story-008-world-query-base-records-and-fake.md`
- Other epics: Boot story 017 sets `project.godot`'s physics settings (`production/epics/boot-and-composition-root/story-017-physics-behaviour-check.md`); if it has not, this story adds them as that story's Implementation Notes list.
- Unlocks: stories 010 to 012, 014 of this epic
