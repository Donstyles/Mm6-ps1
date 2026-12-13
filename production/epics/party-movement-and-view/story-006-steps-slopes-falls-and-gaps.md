# Story 006: The party climbs and descends steps to `step_height` without leaving the ground, slides on steep slopes, and falls off higher drops with an exact landing, at any speed and step length

> **Epic**: Party movement and the party view
> **Status**: Ready (starts when world-queries stories 018 to 020 are Complete)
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

- [ ] **GIVEN** steps 0.40 m and 0.45 m high, **WHEN** walked at full speed, **THEN** the party is on top of the first with its speed never below 4.9 m/s and is stopped by the second; **GIVEN** a 0.40 m step with a roof 1.0 m above its top, **THEN** it is stopped; **GIVEN** a flight of 0.40 m steps going down, **THEN** `left_ground` and `landed` are never announced. (AC-11)
- [ ] **GIVEN** slopes of 40 and 45 deg, **THEN** the party climbs the first at 5.0 m/s along it and gains no height on the second, also with `move` held straight up it; **GIVEN** a walk off a ledge onto the 45 deg slope 3 m high, **THEN** from the first step of the slide it slides at 4.0 m/s along the slope and stands on reaching the floor; with `move` sideways it moves across at no more than 1.5 m/s and ends at least 0.5 m to that side; **GIVEN** a fall of 3 m onto that slope, **THEN** one landing, at first touch, none when the slide ends. (AC-12, AC-36)
- [ ] **GIVEN** a ledge 3.0 m high with no rail, **WHEN** walked off, **THEN** `left_ground` is announced and one landing with height 3.0 (within 0.05) and speed 11.5 m/s (within 0.3); **GIVEN** a 60 m drop, **THEN** the fall speed never exceeds 30 m/s; **GIVEN** `move` held in the air, **THEN** the speed over the ground changes at 0.3 of the floor rate. (AC-13)
- [ ] **GIVEN** gaps in a level floor of 0.3, 1.2 and 1.5 m at 5.0 m/s, **THEN** the first is crossed without leaving the ground, the second crossed, the third fallen into; **GIVEN** a 3.5 m gap, the stat at 9.0 and a push of 8 m/s at the edge, **THEN** it falls in; **GIVEN** the middle 0.05 m inside a ledge's edge and 10 s with no input, **THEN** it has not moved. (AC-30, AC-35)
- [ ] **GIVEN** a sheer ledge 0.5 m, a sheer ledge 0.4 m and a 40 deg slope 3 m long, **WHEN** walked off at 5.0 and 9.0 m/s at 30, 60 and 144 steps a second, and at 9.0 m/s with every step 0.20 s, **THEN** the 0.5 m ledge gives `left_ground` and `landed` every time and the others neither, every time. (AC-40)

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
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/party-movement-and-view/story-005-movement-step-walks-the-body.md`
- Other epics: world-queries-and-navigation stories 018 (ground, gaps, Sliding), 019 (the air step, exact fall), 020 (lip carry, step-up try, 4 rounds), owed in that epic's EPIC.md.
- Unlocks: stories 007, 012 (step smoothing and dip read these events), 014.
