# Story 005: `Movement`'s `w4_bodies` step walks the party's cylinder through `CylinderWalker` once a frame, holds it while the world is held, slides it along walls, and keeps its state readable

> **Epic**: Party movement and the party view
> **Status**: Ready (starts when world-queries stories 016 and 017 are Complete)
> **Layer**: Core (`src/gameplay/movement/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

The module class and its one store (ADR-0018 D1): `Movement` holds one `WalkerState` (ADR-0010 Key Interfaces) and its own `MovementState` (velocity, push, held flag, `walk_slowly` held), made in `_init` with `ClockView`, `InputActions`, `PartyStats`, `WorldQuery`, `MoverRegistry`, `BlockReporter`, the knobs, `Deferrer` and `Log`. Its `w4_bodies` step, each frame: read `world_step` once; when the level in force is not Running, hold (no motion, speed kept); else read `move`, `walk_slowly` (from events, not `is_down`) and `look`, turn and tilt (story 002), build the flat velocity (stories 003, 004) and hand it to `CylinderWalker.step(state, flat_velocity, dt, MASK_BODY, events)`; then `MoverRegistry.set_body` for the party's bearer. Movement does not build the walker: world-queries stories 016 to 024 do.

**GDD**: `design/gdd/party-movement-and-camera.md`, rules 1, 2, 4, 5, 12, 22, 24; AC-01, AC-02, AC-07, AC-10, AC-14, AC-24 (its second part).
**Requirement**: `TR-movement-001`, `TR-movement-002`, `TR-movement-007`, `TR-movement-015`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010 (Decisions 3, 8; `CylinderWalker`, `WalkerState`, `MASK_BODY`); ADR-0004 (one `_process`, `w4_bodies`, held levels, `world_step`); ADR-0009 (readers copy events); ADR-0018 (one store, module as glue); ADR-0005 (`_init` injection, narrow bases)
**ADR Decision Summary**: One body move a frame of `world_step`, no fixed step; swept, at most 3 slides a piece, 4 rounds a step; a body never moves while the level in force is not Running; bodies live in `MoverRegistry`, written only by their owner in `w4_bodies`.
**ADR Version**: ADR-0010 2026-12-13 (amendments to 2026-12-14); ADR-0004 2026-12-12; ADR-0009 2026-12-13; ADR-0018 2026-12-13; ADR-0005 2026-12-12
**ADR status check**: Accepted. ADR-0010 and ADR-0005 name ADR-0003 (Proposed) in Depends On only for saving: this story saves nothing (EPIC.md producer decision 2). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Jolt is the default (4.6); never `CharacterBody3D`, `move_and_slide` or `_physics_process` (ADR-0010 Avoided). Integration tests use a scratch space or ADR-0008's harness with plain shapes, as world-queries stories 009 to 011 do.

**Control Manifest Rules (Core, World queries; Feature, Movement)**:
- Required: the party's body moves by `CylinderWalker` in pieces (3 slides, 4 rounds). (ADR-0010 D3)
- Required: Movement steps in `w4_bodies` after the parts' owner. (ADR-0004 D2; ADR-0010 D6)
- Required: readers copy the `ActionEvent` and read events, not `is_down`. (ADR-0009 Guidelines)
- Forbidden: `CharacterBody3D`/`move_and_slide`, kinematic bodies, capsules. (ADR-0010 Alternatives)

---

## Acceptance Criteria

- [ ] **GIVEN** two gaps between walls 0.85 m and 0.75 m wide and two roofs 1.85 m and 1.75 m high, **WHEN** the party walks at each, **THEN** it passes the 0.85 m gap and the 1.85 m roof and is stopped by the other two; the registry holds its body at radius 0.4 and height 1.8 every frame. (AC-01)
- [ ] **GIVEN** the party walking at full speed, **WHEN** the level in force is Stopped for 2 s and then Running, **THEN** the body does not move during the 2 s and on the first step after it its speed and direction are what they were. (AC-02)
- [ ] **GIVEN** a long wall, **WHEN** the party walks into it at 45 deg, **THEN** it moves along it at 3.5 m/s (within 0.2); **GIVEN** an inside corner walked into for 2 s and `move` then pointed straight away, **THEN** it moves away on the next step; **GIVEN** a wall 0.05 m thick, the stat at 9.0, `max_world_step` 0.20 and one step of 0.20 s from 0.5 m away, **THEN** it is on the near side after the step. (AC-14)
- [ ] **GIVEN** a modifier on `FakePartyStats` that would take `party_walk_speed` to 0, **THEN** the party walks at 1.5 m/s; **GIVEN** a stand-in hero mid-act and no modifier, **THEN** 5.0. (AC-07, against the fake; the real H&P floor is that epic's test)
- [ ] **GIVEN** the party standing on the flat floor, **WHEN** every action of the Exploring context is pressed in turn through `ScriptedInputActions`, **THEN** the feet never leave the floor (no jump, rule 8); **GIVEN** any frame, **THEN** `PartyBodyView` answers feet, velocity, facing and `where` as the walker left them; **GIVEN** a push of 6 m/s with `move` held across it, **THEN** the party ends to that side of where it ends with no input. (AC-10, AC-24 second part, AC-17 last part)

---

## Implementation Notes

- `PartyBodyView` (ADR-0006 Key Interfaces, `src/gameplay/movement/party_body_view.gd`) is made here with its queries; its six signals are declared here and emitted by story 007.
- The party's `BearerId` is Heroes and party's party bearer; ask `PartyStats` for it as Hits does.
- Order inside the step (ADR-0017 D8): body, then turn and tilt, then `keeper.set_eyes` (story 012 adds the call; until then the step leaves a hook).

---

## Out of Scope

- Steps, slopes, falls (006); water (008); creatures (009); movers (010); returns and placing (011); App wiring (015).

---

## Files

- `src/gameplay/movement/movement.gd`, `movement_state.gd`, `party_body_view.gd`
- `tests/integration/movement/movement_walk_test.gd`; `tests/support/factories/movement_test_place.gd` (the GDD's plain-shape test place); `tests/support/fakes/fixed_party_body_view.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Loop driven with `ManualClockSource` and `run_frames`. Edge cases: Staged instead of Stopped holds the same way; a step of 0 s moves nothing and emits nothing.

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/movement/movement_walk_test.gd`, must pass under `bash tests/run.sh`.
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: stories 001, 002, 003, 004 of this epic.
- Other epics: world-queries-and-navigation stories 016 (flat walk in pieces) and 017 (lifted sweep, slides), planned in `production/epics/world-queries-and-navigation/EPIC.md` "Stories owed", not yet written; story 014 (`PhysicsWorldQuery` handed out).
- Unlocks: stories 006 to 011, 014, 015; input story 033 (move, turn and attack in one frame).
