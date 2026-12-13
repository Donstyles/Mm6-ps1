# Story 023: Parts push creatures out (`push_by_part`), the push clipped against other bodies, a creature that cannot be cleared is reported, and no query is made in a frame where no part moved

> **Epic**: World queries, bodies and navigation
> **Status**: Complete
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

- [x] **GIVEN** no part moved this frame and 24 creature bodies in the registry, **WHEN** `push_by_part` is called for each, **THEN** the fake counts 0 queries of every kind and no body moves.
- [x] **GIVEN** a door part swinging 0.2 m into a creature (r 0.375, h 2.0) with open floor behind it, **THEN** the creature's feet move by the door's flat displacement at its middle plus 0.002 m, the fake counts exactly 3 queries for it (overlap, sweep, overlap), and the overlap after is false; **GIVEN** a second creature not touching the door's box, **THEN** 0 queries for it.
- [x] **GIVEN** the same door pushing the creature toward a second creature standing 0.1 m behind it, **THEN** the push is clipped by `clip_move` against the second (no two cylinders overlap after); **GIVEN** a wall behind with no room, **THEN** `report_blocked(&"door")` is called once and the creature stays where it was.
- [x] **GIVEN** a lift part rising under a creature, **THEN** it is reported blocked (a part moving up onto a body, the narrower reading) and the creature is not moved.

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

**Status**: [x] Created and passing: `bash tests/run.sh world_query_walker_part_push` gives 8 passed, 0 failed; the whole `world_query` folder 273 passed; `movement` 179 passed; `tools/ci/spine_check.sh` and `render_check.sh` exit 0 (2026-12-14).

- **Seen failing**: before the build, the run of the 8 tests failed with script errors (`Nonexistent function 'push_by_part'`, no `set_part_box`): `TEST RUN FAILED`.
- **Deliberate break 1**: the `clip_move` fraction ignored (the whole push made): `test_a_push_toward_a_creature_0_1_m_behind_is_clipped_against_it` and `test_a_clipped_push_that_leaves_the_creature_in_the_door_is_reported_and_not_made` failed. Restored.
- **Deliberate break 2**: no pushing part counted as still met after (the after overlap ignored): `test_a_clipped_push_that_leaves_the_creature_in_the_door_is_reported_and_not_made` failed. Restored.
- **Deliberate break 3**: the box test always true: `test_a_door_swinging_0_2_m_into_a_creature_pushes_it_by_the_swing_plus_2_mm_in_3_queries` failed (the far creature got an overlap). Restored: 8 passed.

**Built**: `CylinderWalker.push_by_part(state, out_events)`. `MoverRegistry.moved_parts` empty: return, no query. Box test (arithmetic, `_near_moved_part`): the creature's cylinder against each moved part's box, `now * box` merged with `before * box`, touching counted; a moved part with no box sends every creature on to the overlap. Then one `overlap` of the unlifted body in `MASK_BODY`; each moved part in it, in `part_id` order: the narrower reading as in story 022 (`|d.y| > |(d.x, d.z)|` or no flat part: reported, no sweep); else the push (flat displacement at the body's middle plus `PUSH_CLEARANCE`) swept from the feet plus `skin` excluding the part, a hit reported; else `clip_move(state.id, feet, push, [], 0.0)` and the push scaled by its fraction (no slide). With any push made, one `overlap` after: every pushing part still in it is reported, and then the body stays where it was; else the feet are set and `set_body` written. Events: `BLOCKED_PART` with the part's id per report, in order. `MoverRegistry.set_part_box(part_id, local_box)` and `part_box(part_id)` keep a box per part (see the deviation below).

**Movement story 009 ruling 6 check**: `push_by_part` never reaches `_air_step`, `_on_creature_top` or `_carry`; it moves the body only by a flat sweep clipped by `clip_move`, which ignores bodies whose heights do not overlap. A pushed creature is never left on another's top by this path. A creature already standing on another's top (the walker's STUCK path) whose lower creature is pushed away is left over air; its own next `step` finds no ground and it falls.

**Deviation from the stated default and EPIC lead ruling 1 (part box)**: `PartRegistrar.add_part` was not given the optional `local_box`. Probed on 4.7.2: adding an optional parameter to the abstract method makes every override with three parameters a parse error ("The function signature doesn't match the parent"), and `tests/support/fakes/recording_part_registrar.gd` (used by `cell_job_test`, `loaded_place_test`) overrides it with three, outside this story's files. The box is set by `MoverRegistry.set_part_box` instead; nothing in the game calls it yet, so every part is box-less there and each creature near no box costs 1 overlap per frame in which any part moved.

**ADR-0010 amendment request**: Decision 6 step 3's "part's bounding box" is the box given by `set_part_box` (or `add_part`'s `local_box`, per the ruling below), in the part's frame, moved by its transform now and grown by merging with its frame-start box; a part without a box is tested by `overlap` for every creature. A push is clipped by `clip_move`'s fraction only (no slide). When a pushing part is still met after, the creature is not moved at all.

- Lead ruling needed: the part box. Either `tests/support/fakes/recording_part_registrar.gd` gains `local_box: AABB = AABB()` in its `add_part` override and the abstract `PartRegistrar.add_part` takes it (EPIC lead ruling 1 as written), or `set_part_box` stays and World structure's `part_job.gd` calls it after `add_part` with the part shape's AABB. Until one lands, no game part has a box.
- Lead ruling needed: with two pushing parts, if one is still met after the pushes the creature is not moved at all, so a second part that pushed it cleanly ends the frame inside it (only the still-met part is reported). Rare (two parts moving into one creature in one frame); the alternative is to report every pusher in that case.
- Lead ruling needed: the push takes `clip_move`'s fraction only, not its `slid_motion`, since the slide is not swept against the world.

---

## Lead rulings (2026-12-14, after build)

1. The part box: EPIC lead ruling 1 as written. `PartRegistrar.add_part` takes `local_box: AABB = AABB()`, the registry's `_Registrar` and `RecordingPartRegistrar` take it too (the fake keeps `boxes`), and `set_part_box` is removed. The lead made this change after the build. World structure's `part_job.gd` passes the part shape's box when World structure story 014 next touches part loading; until then a game part has no box and every creature is tested by `overlap`, which is correct, only slower.
2. Two pushing parts with one still met: the creature is not moved and only the still-met part is reported. Accepted as built.
3. The push takes `clip_move`'s fraction only, not `slid_motion`. Accepted as built.
4. The ADR-0010 amendment request (box source, fraction only, still-met leaves the creature unmoved) joins the owed ADR-0010 revision.

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-022-riding-and-pushed-by-parts.md`
- Unlocks: `production/epics/world-queries-and-navigation/story-024-walker-queries-are-bounded.md`
