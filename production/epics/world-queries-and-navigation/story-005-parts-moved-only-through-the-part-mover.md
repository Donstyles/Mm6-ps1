# Story 005: A part is entered through `PartRegistrar`, moved only through the one `PartMover`, and its motion reads as moved only in the frame it moved

> **Epic**: World queries, bodies and navigation
> **Status**: Ready
> **Layer**: Foundation (`src/core/world_query/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Parts (doors, lifts, platforms) are server static bodies on layer 2. Only their owner moves them, through one `PartMover` capability that records the transform and sets it on the body in the same call, so a query in that frame sees the part where it now is (ADR-0010 Decision 6). The registry keeps, per part, its transform at the frame's start and now; Movement and the creature push read `PartMotion` and `moved_parts` to ride and to be pushed.

**GDD**: `docs/architecture/architecture.md` (§ 6.6). Platform module, no system GDD.
**Requirement**: none of this module's own. Serves `TR-movement-011`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation; ADR-0005: State and dependency injection
**ADR Decision Summary**: ADR-0010 Decision 6 and Key Interfaces: `registrar().add_part(part_id, body, xform)` and `remove_part`; `part_of(body: RID) -> StringName` (&"" when not a part's); `take_part_mover()` the one capability; `move_part(part_id, xform)` records xform and calls `body_set_state` in the same call; `part_motion(part_id, out)` with `moved` true only when the last move's frame index is this frame's; `moved_parts(out)` by `part_id`; `frame_start_xform(part_id)`. ADR-0005: `PartMover` is a capability, taken by App when it builds the registry and handed only to the parts' owner; if asked twice the registry logs a fault (ADR-0010 Asks, ADR-0005 row).
**ADR Version**: ADR-0010 2026-12-13; ADR-0005 2026-12-12
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `PhysicsServer3D.body_set_state(body, BODY_STATE_TRANSFORM, xform)` on a server static body, seen by a query in the same call (measured, ADR-0010 P2). Server RIDs are freed by hand by their maker (World structure), never here. The frame index is `ClockView`'s (ADR-0004).

**Control Manifest Rules (Core, World queries)**:
- Required: a part's body is moved only by its owner, through `PartMover.move_part`. (ADR-0010 D6)
- Forbidden: never move a part by changing its layer or as a kinematic body. (ADR-0010 D6)

---

## Acceptance Criteria

*From ADR-0010 Validation 9 (`take_part_mover` once, `PartMotion.moved` false the frame after a move):*

- [ ] **GIVEN** a registry and a part body made in a scratch physics space, added through `registrar()`, **WHEN** `take_part_mover()` is called twice, **THEN** the first answers the mover and the second answers null and logs one fault; `part_of` answers the part's id for its RID and &"" for any other RID.
- [ ] **GIVEN** the part moved by `move_part` in frame 5, **WHEN** `part_motion` is read in frame 5, **THEN** `moved` is true, `before` is its frame-start transform and `now` the new one, the body's server transform is already the new one, and `moved_parts` lists it (parts in `part_id` order); **WHEN** read in frame 6 with no move, **THEN** `moved` is false and `moved_parts` is empty.

---

## Implementation Notes

- `src/core/world_query/part_mover.gd`, `part_registrar.gd` (the `@abstract` base and the registry's private implementation), `part_motion.gd`.
- `frame_start_xform` is the transform the part had when the frame began: recorded on the first move of a frame.
- The test makes its own space with `PhysicsServer3D.space_create()` and frees every RID in `after_each`; no tree needed.

---

## Out of Scope

- Story 006: `BlockReporter` and `take_blocked`. World structure's loader calling `add_part`: that epic.

---

## Files

- `src/core/world_query/mover_registry.gd`, `part_mover.gd`, `part_registrar.gd`, `part_motion.gd`
- `tests/unit/world_query/world_query_parts_test.gd`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/world_query/world_query_parts_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-002-mover-registry-holds-bodies-in-a-grid.md`
- Unlocks: stories 006, 007, 022 of this epic
