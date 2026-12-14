# Story 027: On a real space, P2's moving parts and a door or lift closing on a creature never leave a body inside a part, identically twice

> **Epic**: World queries, bodies and navigation
> **Status**: Complete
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

- [x] **GIVEN** a lift rising 3 m at 6 m/s, held 0.5 s, then down, the party on it, **THEN** every frame the feet are on its top within 0.0001 m; **GIVEN** a platform sliding 6 m and turning 90 degrees, **THEN** carried within 0.0001 m of the part's transform applied to the feet every frame.
- [x] **GIVEN** a lift rising into a roof with the party on it, and a block pushing the party into a wall, **THEN** the block is reported, the scripted owner puts the part back to its frame-start transform, and no frame ends with `overlap` of the party (`MASK_BODY`) true; **GIVEN** two parts pushing at once, **THEN** taken in `part_id` order and no overlap at any frame's end.
- [x] **GIVEN** a door closing on a creature body with room behind it, **THEN** the creature is pushed clear; **GIVEN** no room, **THEN** the door is reported and put back; **GIVEN** a lift rising under a creature, **THEN** blocked and put back; in every case no frame ends with the creature inside a part.
- [x] **GIVEN** frames in which no part moved, **THEN** the creature push makes 0 queries (the counting wrapper of story 025).
- [x] **GIVEN** each scene, run twice, **THEN** identical logs (feet, part transforms, reports, per frame).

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

**Status**: [x] Created and passing (2026-12-14): `bash tests/run.sh world_query_walker_p2_parts` 12 passed, 0 failed; `bash tests/run.sh world_query` 337 passed, 0 failed (34 suites).

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-026-p3-seams-and-p4-falls-on-a-real-space.md`
- Unlocks: `production/epics/world-queries-and-navigation/story-028-deep-water-edge-walls-on-a-real-space.md`

## Completion notes (2026-12-14)

Files: `tests/integration/world_query/world_query_walker_p2_parts_test.gd` (new, 12 tests); `tests/support/factories/walker_scenes.gd` (scenes `P2_LIFT` (with an optional roof), `P2_PLATFORM`, `P2_BLOCK` (optional wall), `P2_TWO_BLOCKS` (optional corner), `P2_DOOR` (optional wall); parts entered at their home place with the identity transform and their boxes; `PartsOwner`, the scripted parts' owner; the `Runner` additions of story 028). No walker change.

- **Deviation (file)**: the scripted parts' owner is `WalkerScenes.PartsOwner` in `tests/support/factories/walker_scenes.gd`, not `tests/support/fakes/scripted_parts_owner.gd`: this build's edit scope named the factory and not that new file. It holds the `PartMover`, moves each part to its script's transform at the part's own time (only when that differs from where it stands, so a still part is not "moved" that frame), and settles in `part_id` order: `take_blocked` true, put back to `frame_start_xform`, stopped for the rest of the run.
- Frame order as Decision 6: `next_frame`, owner moves, the party's step, `push_by_part` per creature in bearer order, owner settles; then the frame-end overlaps, and a log line (party feet and events from the runner, creature feet, each part's origin and turn, settled parts, creature reports).
- **Reading (the frame-end overlap)**: `overlap` is asked 0.00001 m above the feet. Probed on 4.7.2 Jolt: a body resting exactly on a face reads as overlapping it for some sizes (r 0.375, h 2.0 or 1.8 on a floor: true at its feet, false 0.000001 m up; r 0.4, h 1.8: false), and a carried party's feet are within float32 rounding of the part's top (19 frames of 120 read true at the exact feet at 1/60 s on the lift, none 0.00001 m up). Resting is not being inside; the lift is a tenth of the criterion's 0.0001 m.
- Doors are sliding slabs (translation); a part's turn is covered by the platform. Decision 6 pushes by the part's whole displacement at the middle plus 2 mm each frame it is met, so a pushed creature runs ahead of the door by 2 mm a frame of contact (0.033 m over the 1/60 s run, 0.245 m at 0.1 s from a 0.225 m start); the test asserts it is ahead of the door's face, never behind it.
- Measured: lift (up 3 m at 6 m/s, held 0.5 s, down) and platform (6 m and 90 degrees over 2 s): feet within 0.0001 m every frame at 1/60 and 0.1 s. Lift into a roof at 2.5 m: reported once, put back with its top within one frame's travel under 0.7 m. Block into a wall: reported once, put back behind the party. Two blocks with room: both push the party out of both lanes; into a corner: both reported and put back in `part_id` order (`block_a`, `block_b`, though entered b first). Door with room: pushed clear, never reported; with a wall: reported once and put back; lift under a creature: reported and put back in its first moving frame; door on a creature 1 mm from the party (the builder's edge case): the push clipped by `clip_move`, the door reported and put back, the bodies never closer than their radii, the party unmoved. No frame ends with a body inside anything. Frames with no part moved: 0 engine and 0 counted creature-push queries. Every scene twice at both step lengths: identical logs.
- Seen failing first: 7 of 12, every one a test-side measure, none a walker defect: the frame-end overlap at the exact feet (resting contact, above) failed the lift ride, the lift into a roof (1 frame at 1/60), the three door tests and the lift under a creature; the door test first asserted the creature exactly 2 mm ahead (Decision 6's per-frame clearance, above); the two-block test first asserted the full 1.15 m push (the party leaves each 1 m wide lane at 0.9 m). Passed first time: the block into a wall, the corner, the no-query test, the twice-run test, the platform.
- Deliberate breaks in `cylinder_walker.gd`, each restored: (1) a blocked carry not reported failed `test_a_lift_rising_into_a_roof_with_the_party_on_it_is_reported_put_back_and_no_frame_ends_in_an_overlap`; (2) a party push not swept failed `test_a_block_pushing_the_party_into_a_wall_is_reported_put_back_and_no_frame_ends_in_an_overlap` and `test_two_parts_pushing_the_party_into_a_corner_are_reported_and_put_back_in_part_id_order`; (3) `push_by_part` asking when no part moved failed `test_frames_in_which_no_part_moved_cost_the_creature_push_no_query`; (4) a still-met pusher not reported failed `test_a_door_closing_on_a_creature_against_the_party_is_put_back_and_no_bodies_overlap`; (5) no carry failed the lift ride, platform and roof tests; (6) the creature push not applied failed `test_a_door_closing_on_a_creature_with_room_behind_pushes_it_clear`; (7) only the first part pushing the party failed both two-block tests; (8) the creature push's sweep skipped failed `test_a_door_closing_on_a_creature_with_no_room_is_reported_and_put_back`; (9) a part moving up onto a creature not reported failed `test_a_lift_rising_under_a_creature_is_reported_and_put_back`.
- Not proven by a break: `test_every_scene_run_twice_gives_identical_logs` (as story 025's twice-run tests).

Lead ruling needed: the scripted parts' owner lives in `WalkerScenes.PartsOwner` (`tests/support/factories/walker_scenes.gd`) in place of the story's `tests/support/fakes/scripted_parts_owner.gd`, which was outside this build's edit scope. Accept, or move it to its own file.
Lead ruling needed: "no frame ends with `overlap` true" is asked 0.00001 m above the feet, because on 4.7.2 Jolt a body resting exactly on a face (r 0.375 on a floor) or carried to float32 rounding of a part's top reads as overlapping it. Confirm this reading for Validations 5 and 7 (ADR-0010's next revision), or name another (only the parts listed by `overlap` at the exact feet).


## Lead rulings (2026-12-14, after build)

1. The scripted parts' owner stays as `WalkerScenes.PartsOwner` in `tests/support/factories/walker_scenes.gd`. It is used only with the real-space runner; it moves to its own file if a second user appears.
2. "No frame ends with `overlap` true" (ADR-0010 Validations 5 and 7) is asked 0.00001 m above the feet. On 4.7.2 Jolt a body resting exactly on a face, or carried to float32 rounding of a part's top, reads as overlapping it. Owed to ADR-0010's next revision.
