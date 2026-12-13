# Story 008: Game flow writes the world step by formula 2 and cuts a frame at 1.0 s

> **Epic**: Frame loop, clocks and modes
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (system 6 Game flow, `src/flow/`)
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

After a hitch the world must not jump: `max_world_step` holds the world step, and `max_play_step` (1.0 s) holds every clock against the machine sleeping. Formula 2 is the one place the world's time comes from. This story completes `advance` in Game flow's clock adapter.

**GDD**: `design/gdd/game-flow.md` (rule 6; formulas 2 and 4; AC-07)
**Requirement**: `TR-flow-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: Decision 5, steps 1, 2, 6 and 8: `ft = frame_time`, NaN, infinite or negative read as 0 with one fault, then `min(ft, MAX_FRAME_TIME)`; `capped = min(ft, max_world_step)`; `world_step = capped * world_speed * (world_running ? 1 : 0)`; `stage_step = capped * (level <= STAGED ? 1 : 0)`; `interface_step = ft`; then one `writer.write(...)`. `advance` emits and defers nothing. Decision 6 case (d): a 2 s hitch gives world 0.10, stage 0.10, interface 1.0.
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `is_nan` and `is_inf` on the float; no engine time read.

**Control Manifest Rules (Foundation)**:
- Required: clocks are written once a frame in F1 by Game flow only; frame time is capped at `MAX_FRAME_TIME` 1.0 s. (ADR-0004 D5)
- Required: gameplay values are data-driven: `max_world_step` comes from `FlowTuning`, never a const. (Coding standards; ADR-0005 D1)
- Forbidden: machine time in game code. (ADR-0004 G4)

---

## Acceptance Criteria

*From GDD AC-07 and ADR-0004 Validation 3:*

- [x] **GIVEN** Game flow with `max_world_step` 0.10 and Exploring on top (Running, full speed, `resume_delay` 0), **WHEN** frames of 0.0167, 0.75, 0, 2.0, -1, NaN and INF run, **THEN** the world steps are 0.0167, 0.10, 0, 0.10, 0, 0 and 0 and the 2.0 frame gives stage 0.10 and interface 1.0, with exactly one fault for each of -1, NaN and INF; **AND** with world speed 0.2 a 0.0167 frame gives 0.0033; with a Stopped overlay on top the world step is 0; and ten frames of 0.2 move the world clock 1.0 and the interface clock 2.0 (to within 0.0001 s).

---

## Implementation Notes

*Derived from ADR-0004 Decisions 5 and 6:*

- `MAX_FRAME_TIME` is the const declared in story 007; switch story 004's test to it if it holds a literal.
- World speed 0.2 in this test comes from one `slow(0.2, 1.0)` request; the slow rules themselves are story 017, so this story implements only "lowest live speed, or 1" with the request's duration cut.
- `TIME_EPSILON` 1e-6 is a numerical guard, a const (Decision 5).
- Play time (step 7) is story 019; the resume delay (step 5) is story 018.

---

## Out of Scope

- Story 016: the stage and interface clocks across levels (AC-05). Story 017: slow requests. Story 018: `resume_delay`. Story 019: play time.

---

## Files

- `src/flow/game_flow.gd`
- `tests/unit/flow/flow_world_step_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/flow/flow_world_step_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-007-game-flow-applies-requests-next-frame.md`, `production/epics/frame-loop-and-modes/story-004-physics-pins-match-the-frame-cap.md`
- Unlocks: `production/epics/frame-loop-and-modes/story-009-flow-schema-reads-knobs-and-modes.md`, `production/epics/frame-loop-and-modes/story-016-stopped-and-staged-hold-their-clocks.md`

---

## Implementation Notes (as built, 2026-12-13)

- `advance` is complete for formula 2 steps 1, 2, 3, 6 and 8 (NaN, infinite or negative frame time is one fault, read as 0; cap at `MAX_FRAME_TIME`; `max_world_step` from `FlowTuning`). `slow(speed, duration)` is the minimal form the story names (speed held to 0..1, duration cut to `slow_max_duration`, lowest live speed); story 017 adds its other rules. The resume delay and play time stay with 018 and 019. `TIME_EPSILON` is a const.
- `tests/unit/frame/frame_physics_pins_test.gd` now reads `GameFlow.MAX_FRAME_TIME` as its expected cap.
- Test-first: ran against story 007's minimal `advance` and failed on the cap, faults and slow before the code was added (the 0.0033 check needed a 0.0001 tolerance, 0.0167 x 0.2 being 0.00334).
