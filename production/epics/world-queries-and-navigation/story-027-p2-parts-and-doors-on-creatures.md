# Story 027: On a real space, P2's moving parts and a door or lift closing on a creature never leave a body inside a part, identically twice

> **Epic**: World queries, bodies and navigation
> **Status**: Ready
> **Layer**: Core (`src/core/world_query/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Probe P2 and Validation 7 as tests: parts moved through the one `PartMover` with `body_set_state`, the party carried and pushed (story 022), creatures pushed (story 023), and a scripted parts owner settling blocked parts (`take_blocked`, `frame_start_xform`) in Decision 6's order. No frame may end with a body inside a part.

**GDD**: `docs/architecture/architecture.md` (§ 6.6). Platform module, no system GDD; movement rule 16 and the creature-behaviour moving-part rule.
**Requirement**: none of this module's own. Serves `TR-movement-011`, `TR-behaviour-021`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: Validation 5: P2: lift, slider, turner, lift into a roof, block into a wall, two parts pushing at once (taken in `part_id` order): no frame ends with an overlap; run twice, identical. P2 figures: a lift up at 6 m/s, held, down: feet on its top within 0.0 mm every frame; platforms sliding 6 m and turning 90 degrees: carried within 0.1 mm; a lift into a roof and a block pushing into a wall: blocked reported, the part put back, never an overlap. Validation 7: a door closing on a creature (pushed, or blocked and put back) and a lift rising under one (blocked and put back): no frame ends with a creature inside a part; no queries in a frame where no part moved. Decision 6's order in `w4_bodies`: owner moves parts, Movement, creatures pushed, owner settles. A blocked part stops up to one frame's travel short (0.6 m at `platform_speed_max` x `max_world_step`).
**ADR Version**: ADR-0010 2026-12-13 (amendments to the sixth, 2026-12-14)
**ADR status check**: Accepted. Test geometry only. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: parts are static bodies moved by `PartMover.move_part` (`body_set_state` in the same call); never kinematic or `AnimatableBody3D` (one tick late). As story 025 for Jolt and freeing.

**Control Manifest Rules (Core, World queries)**:
- Required: a part's body is moved only by its owner, through `PartMover.move_part`. (ADR-0010 D6)
- Forbidden: never move a part by changing its layer or as a kinematic body. (ADR-0010 D6)

---

## Acceptance Criteria

*From ADR-0010 Validations 5 and 7 and P2. Steps of 1/60 and 0.1 s.*

- [ ] **GIVEN** a lift rising 3 m at 6 m/s, held 0.5 s, then down, the party on it, **THEN** every frame the feet are on its top within 0.0001 m; **GIVEN** a platform sliding 6 m and turning 90 degrees, **THEN** carried within 0.0001 m of the part's transform applied to the feet every frame.
- [ ] **GIVEN** a lift rising into a roof with the party on it, and a block pushing the party into a wall, **THEN** the block is reported, the scripted owner puts the part back to its frame-start transform, and no frame ends with `overlap` of the party (`MASK_BODY`) true; **GIVEN** two parts pushing at once, **THEN** taken in `part_id` order and no overlap at any frame's end.
- [ ] **GIVEN** a door closing on a creature body with room behind it, **THEN** the creature is pushed clear; **GIVEN** no room, **THEN** the door is reported and put back; **GIVEN** a lift rising under a creature, **THEN** blocked and put back; in every case no frame ends with the creature inside a part.
- [ ] **GIVEN** frames in which no part moved, **THEN** the creature push makes 0 queries (the counting wrapper of story 025).
- [ ] **GIVEN** each scene, run twice, **THEN** identical logs (feet, part transforms, reports, per frame).

---

## Implementation Notes

- The scripted parts owner lives in `tests/support/fakes/scripted_parts_owner.gd`: it holds the `PartMover`, moves its parts by a script each frame, and after the walker's turn settles every part whose `take_blocked` answers true.
- Frame order in the test follows Decision 6: owner moves, party walker step, `push_by_part` per creature in bearer order, owner settles.

---

## Out of Scope

- Story 028: a part carrying the party over deep water. The real parts' owner (system 14): its own epic.

---

## Files

- `tests/integration/world_query/world_query_walker_p2_parts_test.gd` (new)
- `tests/support/fakes/scripted_parts_owner.gd` (new)
- `tests/support/factories/walker_scenes.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, no agent spawned, 2026-12-14). Edge cases the criteria cover: lift held and reversing; a part put back; two parts in one frame; creatures with and without room. Edge case the builder adds: a door closing on a creature that stands against the party (both bodies clipped, no overlap).

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/world_query/world_query_walker_p2_parts_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-026-p3-seams-and-p4-falls-on-a-real-space.md`
- Unlocks: `production/epics/world-queries-and-navigation/story-028-deep-water-edge-walls-on-a-real-space.md`
