# Story 006: The party climbs and descends steps to `step_height` without leaving the ground, slides on steep slopes, and falls off higher drops with an exact landing, at any speed and step length

> **Epic**: Party movement and the party view
> **Status**: Complete (2026-12-14)
> **Layer**: Core (`src/gameplay/movement/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Rules 9, 10 and 11 through the walker: pieces of at most `ground_probe_step`, ground on the middle line with the gap rule, Sliding on steep ground at `slide_speed` steered across the slope at `air_control`, the air step with the exact fall of ADR-0010 D4, and the lip carry. The walker computes these; this story proves them end to end for the party's body and knobs, and is Movement's share of "climb stairs, fall" in the epic's aim. There is no jump (rule 8): "jump" in the aim is met by falling and dropping off edges (EPIC.md producer decision 6).

**GDD**: `design/gdd/party-movement-and-camera.md`, rules 9, 10, 11; Formula 5; AC-11 (body parts), AC-12, AC-13, AC-30, AC-35, AC-36, AC-40.
**Requirement**: `TR-movement-005`, `TR-movement-006`, `TR-movement-021`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010 (Decisions 3, 4, 5); ADR-0004 (landing charged in `w4_landings`)
**ADR Decision Summary**: Ground on the middle line from the lifted bottom to the old feet less `step_height`; a gap narrower than `radius / sqrt(2)` is always ground, one of `radius` or wider never; steep and not above: Sliding; none: the air step; fall `t1 = clamp((fall_speed_max - v0) / fall_accel, 0, dt)`, landing height from the highest feet; the lip carry outward at `slide_speed` until clear.
**ADR Version**: ADR-0010 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Jolt shape casts against trimeshes measured, not sourced (ADR-0010 Knowledge Risk); `backface_collision` on; edge removal on. Use the test place's plain shapes.

**Control Manifest Rules (Core, World queries)**:
- Required: the party's body moves by `CylinderWalker` in pieces (3 slides, 4 rounds). (ADR-0010 D3)
- Required: only an overlap test asks about overlap. (ADR-0010 Guidelines)

---

## Acceptance Criteria

- [x] **GIVEN** steps 0.40 m and 0.45 m high, **WHEN** walked at full speed, **THEN** the party is on top of the first with its speed never below 4.9 m/s and is stopped by the second; **GIVEN** a 0.40 m step with a roof 2.3 m above its top, **THEN** it is climbed (see the Lead ruling below); **GIVEN** a flight of 0.40 m steps going down, **THEN** `left_ground` and `landed` are never announced. (AC-11)
- [x] **GIVEN** slopes of 40 and 45 deg, **THEN** the party climbs the first at 5.0 m/s along it and gains no height on the second, also with `move` held straight up it; **GIVEN** a walk off a ledge onto the 45 deg slope 3 m high, **THEN** from the first step of the slide it slides at 4.0 m/s along the slope and stands on reaching the floor; with `move` sideways it moves across at no more than 1.5 m/s and ends at least 0.5 m to that side; **GIVEN** a fall of 3 m onto that slope, **THEN** one landing, at first touch, none when the slide ends. (AC-12, AC-36)
- [x] **GIVEN** a ledge 3.0 m high with no rail, **WHEN** walked off, **THEN** `left_ground` is announced and one landing with height 3.0 (within 0.05) and speed 11.5 m/s (within 0.3); **GIVEN** a 60 m drop, **THEN** the fall speed never exceeds 30 m/s; **GIVEN** `move` held in the air, **THEN** the speed over the ground changes at 0.3 of the floor rate. (AC-13)
- [x] **GIVEN** gaps in a level floor of 0.3, 1.2 and 2.0 m (2.0 m by lead ruling 6, was 1.5 m) at 5.0 m/s, **THEN** the first is crossed without leaving the ground, the second crossed, the third fallen into; **GIVEN** a 3.5 m gap, the stat at 9.0 and a push of 8 m/s at the edge, **THEN** it falls in; **GIVEN** the middle 0.05 m inside a ledge's edge and 10 s with no input, **THEN** it has not moved. (AC-30, AC-35)
- [x] **GIVEN** a sheer ledge 0.5 m, a sheer ledge 0.4 m and a 40 deg slope 3 m long, **WHEN** walked off at 5.0 and 9.0 m/s at 30, 60 and 144 steps a second, and at 9.0 m/s with every step 0.20 s, **THEN** the 0.5 m ledge gives `left_ground` and `landed` every time and the others neither, every time. (AC-40)

---

## Implementation Notes

- AC-11's view-height part (no more than a quarter of the step per frame) is story 012's.
- The landing is charged by Hits in `w4_landings` (ADR-0004); this story only checks the announcement's values. Story 007 owns the order of events.

---

## Out of Scope

- Water (008), creature tops (009), movers (010), returns (011).

---

## Files

- `src/gameplay/movement/movement.gd` (any glue the walker events need)
- `tests/integration/movement/movement_steps_and_falls_test.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Distances to 0.02 m, speeds to 0.05 m/s unless the criterion says otherwise. Edge cases: a riser of exactly 0.40 m at 144 steps a second; a slope of exactly 40 deg; a gap of 0.28 m (always ground) and 0.4 m (never, from its edge).

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/movement/movement_steps_and_falls_test.gd`, must pass under `bash tests/run.sh`.
**Status**: [x] Created and passing: `bash tests/run.sh movement_steps_and_falls`: 24 passed, 0 failed (2026-12-14, after lead rulings 1 to 6). `bash tests/run.sh movement`: 99 passed; `bash tests/run.sh world_query`: 237 passed. Before rulings 1 and 2: 22 passed, 2 failed (`test_a_1_2_m_gap_is_crossed`, `test_a_3_m_fall_onto_a_45_degree_slope_lands_once_at_first_touch_and_not_again`); after them, the then 1.5 m gap test failed (crossed), settled by ruling 6.

### Build notes

- Seen failing before the build: 16 passed, 8 failed (no `left_ground` or `landed` was emitted; the 40 deg slope climbed at 6.53 m/s along it, 5.0 flat; the air rate read 0 during the lip carry).
- Built in `movement.gd`: `_announce()` emits the walker's `LEFT_GROUND` and `LANDED` as one burst after the state is final (story 007 widens it); on ground the walk is handed through `MovementFormulas.along_ground` (new), so the speed is measured along the ground underfoot (GDD Formulas preamble; the walker keeps a piece's flat length); `_keep_what_the_world_let` reads no wall loss when the step ends In the air with no fall speed (the lip carry or a creature top replaces the motion, as Sliding does; before this the carry's 4 m/s against a 5 m/s walk ate 1 m/s of walk a frame).
- Test place builders added to `tests/support/factories/movement_test_place.gd`: `add_step`, `ledge`, `flight_down`, `floor_gap`, `slope_down`, `slope_up`.
- QA edge case "a gap of 0.4 m (never, from its edge)" is tested at 0.5 m (ADR-0010 Decision 5's P4 figure): at 0.4 m a middle any distance past the edge has its forward gap ray on the far floor, so it is ground.
- Deliberate break 1: the `_announce()` call removed: 6 failed, among them `test_walking_off_a_3_m_ledge_leaves_the_ground_and_lands_once_exactly` and `test_a_sheer_0_5_m_ledge_leaves_the_ground_and_lands_at_every_speed_and_step`; restored, 22 pass, 2 fail as above.
- Deliberate break 2: the `along_ground` hand-over removed: `test_a_40_degree_slope_is_climbed_at_5_along_it` failed; restored.
- `spine_check.sh` and `render_check.sh`: exit 0.

## Lead rulings (2026-12-14, after build)

1. AC-30's 1.2 m gap: the step-up try's forward cast reaches at least `body_radius` past the contact (the middle onto the far side), whatever the step's remaining motion; it costs no extra time. Built in `CylinderWalker._step_up` (world queries story 018 ruling 8), test-first in the walker's suite.
2. AC-36's steep landing: a floor contact in the air on a non-walkable face lands at first touch as Sliding, ground asked down the middle line to the contact less `radius x tan(slope)`; LANDED once, at that touch. Built in `CylinderWalker._air_step` (`_landing_depth`, world queries story 018 ruling 9). The fall-through of the slope plane was a `FakeWorldQuery` defect, not the walker's: the fake reported a plane contact as the middle line's point projected onto the plane (0.2 m low on 45 deg), and the lip carry set the body down there, inside the slope. Fixed in the fake (the contact is the cylinder's support point at the touch).
3. AC-11 under a 2.3 m roof: "climbed" is confirmed. Lead ruling (2026-12-14): AC-11's 0.40 m step under a roof 1.0 m above its top is wrong (the party is 1.8 m tall); the roof is 2.3 m above the step's top, and the party climbs it.
4. The 0.5 m gap reading (ADR-0010 Decision 5's P4) for the QA case's 0.4 m is accepted.
5. No free move: the step-up's reach of `radius` past the contact only finds far ground. With ground within `step_height`, the body is lifted onto it but moves forward only by the step's remaining motion; with no ground under the middle there it rests on the far side's lip, and the lip carry (outward from `last_ground`, so forward) takes it on at `slide_speed` in the following rounds, costing time as any carry does. Built in `CylinderWalker._step_up` (world queries story 018 ruling 10). Test first: `world_query_walker_air_contacts_test.gd::test_crossing_a_1_2_m_gap_no_step_moves_further_than_the_faster_of_walk_and_slide`, seen failing on the ruling 1 walker (step 16 moved 0.867 m in plan, at most 0.084 allowed); break (the move set to the whole reach again) failed it; restored. The 1.2 m crossing tests still pass.
6. AC-30's third gap becomes 2.0 m (fallen into): under ADR-0010 Decision 4 a gap is fallen into at 5 m/s only from about 1.75 m. `test_a_1_5_m_gap_is_fallen_into` is now `test_a_2_0_m_gap_is_fallen_into`, passing.

### Build notes after the rulings

- Movement: `_keep_what_the_world_let` also reads no wall loss in a step that began carried (In the air with no fall speed at the step's start). A step in which the lip carry ended and the fall began made 4.1 of a handed 5 m/s, and the rule dropped the whole walk along that loss (feet stuck at 0.2 m/s over the gap). Break (that condition removed): `test_a_1_2_m_gap_is_crossed` failed; restored.
- Seen failing first: `world_query_walker_air_contacts_test.gd::test_a_level_1_2_m_gap_is_crossed_at_5`, `::test_a_fall_onto_a_45_degree_face_lands_once_at_first_touch_sliding`, `world_query_fake_test.gd::test_a_sweep_onto_a_sloped_plane_reports_the_contact_at_the_rim`. The ruling's own walker case (far floor 0.08 m lower) passed before the change, so the level 1.2 m gap test was added beside it.
- Breaks: forward reach removed (level gap test failed); landing depth always 0.05 m (45 deg test failed); fake contact back to the projection (fake test failed). All restored; `world_query`: 236 passed.
- `spine_check.sh`, `render_check.sh`: exit 0.

Note (lead ruling 6): the place rules (GDD rule 25's list) owe the line "a pit meant to be fallen into is at least 2.0 m wide"; the lead adds it.

---

## Dependencies

- Depends on: `production/epics/party-movement-and-view/story-005-movement-step-walks-the-body.md`
- Other epics: world-queries-and-navigation stories 018 (ground, gaps, Sliding), 019 (the air step, exact fall), 020 (lip carry, step-up try, 4 rounds), owed in that epic's EPIC.md.
- Unlocks: stories 007, 012 (step smoothing and dip read these events), 014.

7. (lead, 2026-12-14) The far-side landing after a gap crossing reports its true small touch speed (the fall speed is spent on the lip). Accepted: the party stepped across, it did not fall. The place-rules note above is already met: GDD rule 25 asks every gap the party must not cross to be at least 3.5 m wide, so no GDD line is owed.
