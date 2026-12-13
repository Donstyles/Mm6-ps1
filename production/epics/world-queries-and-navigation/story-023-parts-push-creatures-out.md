# Story 023: Parts push creatures out (`push_by_part`), the push clipped against other bodies, a creature that cannot be cleared is reported, and no query is made in a frame where no part moved

> **Epic**: World queries, bodies and navigation
> **Status**: Ready
> **Layer**: Core (`src/core/world_query/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Decision 6 step 3: a moving part pushes a creature as it pushes the party, and a creature that cannot be pushed blocks the part, which the owner puts back. Parts never pass through creatures. `CylinderWalker.push_by_part` does it for one creature's body; Creature behaviour calls it per creature in bearer order (its own epic).

**GDD**: `docs/architecture/architecture.md` (§ 6.6). Platform module, no system GDD; the rule is creature-behaviour.md's moving-part rule (TR-behaviour-021).
**Requirement**: none of this module's own. Serves `TR-behaviour-021`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: Decision 6 step 3: for each part that moved this frame (none: no work, no query), every creature (awake or not) whose cylinder meets the part's bounding box, in bearer order, is tested with `overlap` and pushed as in step 2 with its own size (`CylinderWalker.push_by_part`), the push then clipped by `clip_move` against other bodies; a creature that cannot be pushed clear of both is reported through `BlockReporter`. Cost when parts move: one box test per creature near a moved part, then 3 queries (overlap, sweep, overlap) per creature touched. Sixth amendment: only Active and Still creatures have bodies in the registry.
**ADR Version**: ADR-0010 2026-12-13 (amendments to the sixth, 2026-12-14)
**ADR status check**: Accepted. Unit tests on `FakeWorldQuery` with a real `MoverRegistry`. Ready (one reading owed, see Implementation Notes; the builder takes the stated default if no ruling comes).

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none here (no engine API).

**Control Manifest Rules (Core, World queries)**:
- Required: a part's body is moved only by its owner, through `PartMover.move_part`. (ADR-0010 D6)
- Required: masks: `MASK_BODY` for every body move. (ADR-0010 D1)

---

## Acceptance Criteria

*From ADR-0010 Decision 6 step 3 and Validation 7 (unit share).*

- [ ] **GIVEN** no part moved this frame and 24 creature bodies in the registry, **WHEN** `push_by_part` is called for each, **THEN** the fake counts 0 queries of every kind and no body moves.
- [ ] **GIVEN** a door part swinging 0.2 m into a creature (r 0.375, h 2.0) with open floor behind it, **THEN** the creature's feet move by the door's flat displacement at its middle plus 0.002 m, the fake counts exactly 3 queries for it (overlap, sweep, overlap), and the overlap after is false; **GIVEN** a second creature not touching the door's box, **THEN** 0 queries for it.
- [ ] **GIVEN** the same door pushing the creature toward a second creature standing 0.1 m behind it, **THEN** the push is clipped by `clip_move` against the second (no two cylinders overlap after); **GIVEN** a wall behind with no room, **THEN** `report_blocked(&"door")` is called once and the creature stays where it was.
- [ ] **GIVEN** a lift part rising under a creature, **THEN** it is reported blocked (a part moving up onto a body, the narrower reading) and the creature is not moved.

---

## Implementation Notes

- **Reading owed (technical director), with the default the builder takes**: ADR-0010 names "the part's bounding box", but the registry keeps no part box (`PartRegistrar.add_part(part_id, body, xform)`). Default: `add_part` gains an optional `local_box: AABB = AABB()` that the registry keeps per part; the box test uses it moved by `now` and grown by the part's motion; a part entered with an empty box is tested by `overlap` for every creature (counts then 1 more per creature near no box). The builder records the chosen reading as an ADR-0010 amendment request in the completion notes.
- The push is the step 2 push (story 022) with the creature's own radius and height, `MASK_BODY`, swept excluding the pushing part; then `MoverRegistry.clip_move` with no ignore list.
- `push_by_part` appends events to `out_events` in order (`BLOCKED_PART` with the `part_id` on a block).

---

## Out of Scope

- Creature behaviour calling `push_by_part` in `w4_bodies` per creature in bearer order (its epic). Story 027: doors and lifts on creatures on a real space (Validation 7).

---

## Files

- `src/core/world_query/cylinder_walker.gd`
- `src/core/world_query/mover_registry.gd`, `src/core/world_query/part_registrar.gd` (only if the default box reading is taken)
- `tests/unit/world_query/world_query_walker_part_push_test.gd` (new)

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, no agent spawned, 2026-12-14). Gap accepted: the part's box source is a reading owed (default stated). Edge cases the criteria cover: no part moved; a creature clipped by another; no room; a vertical push. Edge case the builder adds: a Still creature (body present, not walked) is pushed like an Active one.

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/world_query/world_query_walker_part_push_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-022-riding-and-pushed-by-parts.md`
- Unlocks: `production/epics/world-queries-and-navigation/story-024-walker-queries-are-bounded.md`
