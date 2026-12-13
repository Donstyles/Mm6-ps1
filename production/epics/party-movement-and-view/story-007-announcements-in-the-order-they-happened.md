# Story 007: `PartyBodyView` announces footfall, left ground, landed, returned, placed and pressed through in one burst a move, in the order they happened

> **Epic**: Party movement and the party view
> **Status**: Complete
> **Layer**: Core (`src/gameplay/movement/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Rule 22 and formula 7's footfall cadence. The walker appends `WalkEvent`s in move order; Movement turns them, with its own footfall count (one footfall each `step_length` of ground walked: 0.30 s at 5.0 m/s) and its own events (returned, placed, pressed through), into the six `PartyBodyView` signals, emitted once its state is final, as one burst (ADR-0006; ADR-0010 D3 step 5). Signals carry plain values; no record is reused after it is announced.

**GDD**: `design/gdd/party-movement-and-camera.md`, rule 22; Formula 7 (footfalls); AC-24; AC-21 (footfall every 0.30 s; footfalls still announced with `view_bob` off).
**Requirement**: `TR-movement-019`, `TR-movement-015`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0006: Event architecture (typed past-tense signals on the narrowest base, one burst, `is_announcing()`); ADR-0010 (Decision 3 step 5; `WalkEvent`)
**ADR Decision Summary**: `PartyBodyView: footfall(ground_kind: StringName), left_ground(), landed(height: float, speed: float), returned(cause: StringName), placed(), pressed_through(creature: BearerId)`, emitted in `w4_bodies`, one burst per body move after the state is final.
**ADR Version**: ADR-0006 2026-12-12; ADR-0010 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (project-wide)
**Engine Notes**: typed signals; no `await`.

**Control Manifest Rules (Foundation, Events)**:
- Required: typed past-tense signals on the narrowest base; only App connects. (ADR-0006)
- Forbidden: emitting before the state is final. (ADR-0010 G4)

---

## Acceptance Criteria

- [x] **GIVEN** the party starting from standing and walking 3.0 m over stone, off a 1 m ledge onto earth, into a stand-in creature and through it, **THEN** a recording listener hears, in order: two footfalls on stone, left the ground, landed (1.0 m), footfalls on earth, pressed through (that creature). (AC-24)
- [x] **GIVEN** the party walking at 5.0 m/s on flat ground, **THEN** a footfall is announced every 0.30 s (within one step), with `view_bob` on and off alike; **GIVEN** the party standing, **THEN** none. (AC-21, footfall part)
- [x] **GIVEN** any move, **THEN** every signal of it is emitted inside one burst (`is_announcing()` true in each handler, false after), after `PartyBodyView`'s queries already answer the final state, and a move with no events emits nothing.

---

## Implementation Notes

- The ground kind is `GroundHit.ground_kind` (world-queries story 013). Footfalls on a wade kind are announced like any other.
- `pressed_through` is emitted by story 009's logic; `returned` and `placed` by story 011's. This story owns the burst and the order; it is tested with the walker's events and a scripted `returned`.

---

## Files

- `src/gameplay/movement/movement.gd`, `party_body_view.gd`; `src/gameplay/movement/movement_formulas.gd` (footfall count)
- `tests/integration/movement/movement_announcements_test.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Edge cases: a footfall due on the same step as leaving the ground (the footfall first, as it happened first along the move); a step at 144 steps a second with no footfall.

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/movement/movement_announcements_test.gd`, must pass under `bash tests/run.sh`.
**Status**: [x] Created and passing: `bash tests/run.sh movement_announcements`: 11 passed, 0 failed (2026-12-14). `bash tests/run.sh movement`: 110 passed, 0 failed.

- Seen failing before the build: 4 passed, 7 failed, 3 more ending in script errors (`_note_returned` and `_note_pressed_through` not declared); no footfall was heard. One test was wrong and fixed before the build: the 20 m fall needs about 1.35 s, so `test_no_footfall_is_heard_in_the_air` runs 2 s, not 1.
- Deliberate break 1: footfalls always sent after the walker's events (`_footfall_at` never moved to the first LEFT_GROUND or LANDED): `test_a_footfall_due_in_the_step_that_leaves_the_ground_is_heard_before_left_ground` failed (from 1.9: `["left_ground", "footfall stone"]`); restored. The first form of that test passed against this break: it read the entry before `left_ground`, which could come from an earlier step. It now compares that step's own entries.
- Deliberate break 2: the reset of `step_phase` to 0.5 on standing removed: `test_the_first_footfall_from_standing_comes_after_half_a_step_length_and_again_after_a_stop` failed (0.32 m after the stop, 0.79 expected); restored, 11 pass.
- `tools/ci/spine_check.sh` and `tools/ci/render_check.sh` list nothing in this story's files; no em dashes; no new `class_name`.

### Build notes

Files: `src/gameplay/movement/movement.gd` (`_count_footfalls`, the widened `_announce`, `_say_footfalls`, `_say_note`, `_note_returned`, `_note_placed`, `_note_pressed_through`; `start_at` sets `step_phase` 0.5; `teardown` clears the notes), `src/gameplay/movement/movement_formulas.gd` (`footfalls_due`, `step_phase_next`, formula 7); tests: `tests/integration/movement/movement_announcements_test.gd` (11 tests). `party_body_view.gd` is unchanged (its six signals were declared in 005).

- Burst order: Movement's notes made before the walk (and between steps) first, then the walker's events with the footfalls walked before the first LEFT_GROUND or LANDED placed before it, then notes made after the walk (where story 011's returns will be noted). Nothing to announce, nothing emitted.
- Formula 7: the ground walked is the feet's motion over a step that began On ground; a step that leaves the ground counts from its start to `last_ground`, its footfalls on the kind it left. A landing sets `step_phase` to 0.5. A step On ground under `STANDING_SPEED_MAX` (0.001 m/s, a numerical floor fixed in code as `LOST_SPEED_MIN` is) is standing and sets `step_phase` to 0.5. `step_length` is `ViewKnobs.step_length`.
- AC-24's creature is a scripted `_note_pressed_through(BearerId.for_creature(7))` once the party has walked on earth; returned and placed are scripted the same way.

Lead ruling needed: footfalls are counted only in steps that begin On ground. Sliding gives none (a slide is not walking), and On a mover is left to story 010's seam. The ground walked is the feet's 3D motion, so a stair's risers count toward `step_length`.
Lead ruling needed: ground walked after a landing in the same step is not counted (the walker's events carry no place). It is under half a `step_length` at any speed and step Game flow allows, so no footfall is lost; the phase loses that bit.
Lead ruling needed: Movement's own announcements come from private `_note_returned(cause)`, `_note_placed()` and `_note_pressed_through(creature)` (for stories 011 and 009; tests call them, as the hits suites call `_on_party_ready`). Notes made between steps go first in the next burst. Notes made while the world is held wait for the next move that runs, so a `placed` made during a staged load is heard on the first running step.
Lead ruling needed: AC-21's "with `view_bob` on and off alike" is held by construction: Movement reads no view option, so footfalls cannot depend on `view_bob`. No test toggles it; story 012's eye pose reads `view_bob`.
Lead ruling needed: ADR-0006 Decision 6's re-entry check (a command of an announcing owner faults and returns) is not built on Movement's commands (`step`, `start_at`, the notes). ADR-0006 lists Movement as a leaf that nothing calls back during its burst, so 007 leaves it. Say if it is wanted.

---

## Dependencies

- Depends on: `production/epics/party-movement-and-view/story-006-steps-slopes-falls-and-gaps.md`
- Other epics: world-queries-and-navigation story 013 (ground kinds, Complete).
- Unlocks: stories 009, 011, 015 (wiring to Hits and Creature behaviour).

## Lead rulings (2026-12-14, after build)

1. Footfalls only in steps that begin On ground; Sliding gives none; On a mover is story 010's. Risers count toward `step_length`. Accepted.
2. Ground walked after a landing in the same step is not counted. Accepted (under half a step length at any allowed step).
3. The private `_note_returned`, `_note_placed` and `_note_pressed_through`, with notes between steps first in the next burst and notes made while held waiting for the next running move. Accepted; stories 009 and 011 call them.
4. AC-21's `view_bob` independence is held by construction. Accepted.
5. No re-entry check on Movement's commands: ADR-0006 lists Movement as a leaf. Not wanted.
