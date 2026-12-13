# Story 005: `Movement`'s `w4_bodies` step walks the party's cylinder through `CylinderWalker` once a frame, holds it while the world is held, slides it along walls, and keeps its state readable

> **Epic**: Party movement and the party view
> **Status**: Complete (2026-12-14)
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

- [x] **GIVEN** two gaps between walls 0.85 m and 0.75 m wide and two roofs 1.85 m and 1.75 m high, **WHEN** the party walks at each, **THEN** it passes the 0.85 m gap and the 1.85 m roof and is stopped by the other two; the registry holds its body at radius 0.4 and height 1.8 every frame. (AC-01)
- [x] **GIVEN** the party walking at full speed, **WHEN** the level in force is Stopped for 2 s and then Running, **THEN** the body does not move during the 2 s and on the first step after it its speed and direction are what they were. (AC-02)
- [x] **GIVEN** a long wall, **WHEN** the party walks into it at 45 deg, **THEN** it moves along it at 3.5 m/s (within 0.2); **GIVEN** an inside corner walked into for 2 s and `move` then pointed straight away, **THEN** it moves away on the next step; **GIVEN** a wall 0.05 m thick, the stat at 9.0, `max_world_step` 0.20 and one step of 0.20 s from 0.5 m away, **THEN** it is on the near side after the step. (AC-14)
- [x] **GIVEN** a modifier on `FakePartyStats` that would take `party_walk_speed` to 0, **THEN** the party walks at 1.5 m/s; **GIVEN** a stand-in hero mid-act and no modifier, **THEN** 5.0. (AC-07, against the fake; the real H&P floor is that epic's test)
- [x] **GIVEN** the party standing on the flat floor, **WHEN** every action of the Exploring context is pressed in turn through `ScriptedInputActions`, **THEN** the feet never leave the floor (no jump, rule 8); **GIVEN** any frame, **THEN** `PartyBodyView` answers feet, velocity, facing and `where` as the walker left them; **GIVEN** a push of 6 m/s with `move` held across it, **THEN** the party ends to that side of where it ends with no input. (AC-10, AC-24 second part, AC-17 last part)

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
**Status**: [x] Created and passing: `bash tests/run.sh movement_walk`: 17 passed, 0 failed (2026-12-14, after lead ruling 1's walker change). Before that ruling: 16 passed, 1 failed (`test_a_roof_at_1_85_m_is_walked_under`, feet z -1.599 held at the roof's edge).

- Seen failing: the suite does not load, `MovementRig` (and `Movement`) not declared (parse error), before any source was written.
- Deliberate break 1: the held branch's `return` removed from `Movement.step`: `test_a_stopped_world_holds_the_body_and_it_goes_on_as_it_was` and `test_a_staged_world_holds_the_body_the_same_way` failed; restored.
- Deliberate break 2: the call `_keep_what_the_world_let(was, handed)` removed: `test_an_inside_corner_left_straight_away_is_left_on_the_next_step` failed; restored, 16 pass and the roof test fails as before.
- Other movement suites: `bash tests/run.sh movement`: 75 passed, 0 failed. Walker suites: `bash tests/run.sh world_query_walker`: 50 passed, 0 failed; `bash tests/run.sh world_query`: 232 passed, 0 failed.
- Walker change (ruling 1): roof tests added to `tests/unit/world_query/world_query_walker_ground_test.gd` first and seen failing (feet x 1.599 at the 1.85 m and 2.0 m roofs); break (always keep the lifted sweep) seen failing on both; restored. A first, wider form (unlifted try on every blocked piece) broke three walker tests (a 45 degree ramp and two seam-retry tests), so the try is kept to contacts above the unlifted body's top.
- `tools/ci/spine_check.sh` and `tools/ci/render_check.sh` list nothing in this story's files; no em dashes.

### Build notes

Files: `src/gameplay/movement/movement.gd` (`Movement extends PartyBodyView`: `_init`, `start_at`, `push_sink`, `step`, `teardown`, the queries), `src/gameplay/movement/movement_state.gd`, `src/gameplay/movement/party_body_view.gd` (six signals, `is_announcing`, `feet`, `velocity`, `facing`, `tilt`, `where`); tests: `tests/integration/movement/movement_walk_test.gd` (17 tests), `tests/support/factories/movement_test_place.gd`, `tests/support/factories/movement_rig.gd`, `tests/support/fakes/fixed_party_body_view.gd`. `.uid` files kept.

Choices made (each also a Lead ruling needed line below):
- The step: `walk_slowly` from this frame's events (also while held, so a release is not lost); held when `level_in_force()` is not Running (no motion, walk kept); else formula 3's target at the facing before this frame's look, eased by formula 4 (`air_control` in the air), plus the push's motion over the step, handed to `CylinderWalker.step` with `MASK_BODY`; then the look (ADR-0017 D8 order: body, then turn and tilt); a seam for story 012's `set_eyes`. The walker writes the body to the registry; `start_at` writes it before the first step.
- Never sticks (rule 12, AC-14's corner): after the move, the part of the eased walk along the world's loss (flat velocity handed less flat velocity made) is dropped, so turning away from a corner moves on the next step. Not read while Sliding. A numerical floor `LOST_SPEED_MIN` 0.001 m/s is fixed in code.
- `velocity()` answers the body's velocity over the last world step that moved it (kept while held).
- Rule 2's "only while Exploring is live" is left to Input (Movement reads `move`, `look` and the events Input gives).

Lead ruling needed: AC-01's 1.85 m roof cannot be walked under. The walker lifts every piece by the up cast's full `step_height` (0.4 m) before the lifted sweep; the up cast looks only straight up, so outside a roof the body is lifted to a top of 2.2 m and its lifted sweep meets the roof's front face; the piece is undone and the walk ends at the edge (feet z -1.599 against a face at -2.0, the radius plus `skin`). Any roof or lintel under `body_height + step_height` (2.2 m) stops the party at its edge, so rule 25's 2.0 m passages would too. Movement cannot fix this; it is `CylinderWalker._walk` / `_lifted_sweep`. Proposed: when the lifted sweep makes no progress, retry the piece unlifted (from the feet plus `skin`) before undoing it. The walker's roof tests use an endless roof plane (no front face), so they do not see it.
Lead ruling needed: `Movement._init` takes `CollisionKnobs`, the `GroundKind` rows (`kinds: Array`), `ViewKnobs` (`pitch_limit_deg`, and `step_length` for story 007) and Game flow's `max_world_step: float` on top of the story's list, and makes the party's `CylinderWalker` itself from `knobs.body`; `stats` is typed `RefCounted` (answering `stat_value`) until Heroes and party's `PartyStats` base exists, as Hits does. Story 015 hands these.
Lead ruling needed: `PartyBodyView`'s queries are not written in ADR-0018 (ADR-0006 says ADR-0018 owns them). Built: `feet() -> Vector3`, `velocity() -> Vector3` (the last moved step's, kept while held), `facing() -> float` (yaw), `tilt() -> float`, `where() -> CylinderWalker.Where`.
Lead ruling needed: `Movement.start_at(feet, yaw)` stands the party before its first step until story 011's `place_at` (nearest free ground, `placed`) exists; 011 may fold it in.
Lead ruling needed: the test place is `FakeWorldQuery` plain shapes (planes and boxes), not a Jolt scratch space, as the walker's own suites do; a Jolt run of the same walk is left to story 014 or 017.

## Lead rulings (2026-12-14, after build)

1. Roof: `CylinderWalker` sweeps a blocked piece unlifted too (from the feet plus `skin`) and keeps whichever moves further; ties go to the lifted one. Built test-first in the walker's suite; noted as ruling 7 in world-queries story 018. As built, the unlifted try is made only when the blocked lifted sweep's last contact is above the unlifted body's top (see the Lead ruling needed line below).
2. `Movement._init`'s extra arguments (`CollisionKnobs`, `kinds`, `ViewKnobs`, `max_world_step`) and `stats` typed `RefCounted`: accepted; story 015 hands them.
3. `PartyBodyView` queries `feet`, `velocity`, `facing`, `tilt`, `where`: accepted; ADR-0018 gets them at its next revision.
4. `start_at` stands until story 011's `place_at`; 011 folds it in.
5. `FakeWorldQuery` plain shapes are accepted for 005; the Jolt run is story 014's or 017's.
6. Story 006's 0.40 m step under a 1.0 m roof: the criterion is wrong (the party is 1.8 m tall); story 006 changes it to a roof 2.3 m above the step, with a ruling line.

Lead ruling needed: ruling 1 is built narrower than worded: the unlifted try is made only when the blocked lifted sweep's last contact point is above the unlifted body's top (feet plus `skin` plus `height`). Made on every blocked piece, it broke three walker tests: a 45 degree ramp met from below was entered 0.1 m (the fake's ramp met lower), and the two seam-retry tests' pieces were no longer undone (the fake scripts ghost contacts only at the lifted start, so the unlifted sweep never meets them). Confirm the narrower form.

---

## Dependencies

- Depends on: stories 001, 002, 003, 004 of this epic.
- Other epics: world-queries-and-navigation stories 016 (flat walk in pieces) and 017 (lifted sweep, slides), planned in `production/epics/world-queries-and-navigation/EPIC.md` "Stories owed", not yet written; story 014 (`PhysicsWorldQuery` handed out).
- Unlocks: stories 006 to 011, 014, 015; input story 033 (move, turn and attack in one frame).

7. (lead, 2026-12-14, after the roof fix) The narrower form is confirmed: the unlifted try is made only when the blocked lifted sweep's contact is above the unlifted body's top. That is exactly a roof or lintel hit; a step face or ramp met low keeps the lifted rule.
