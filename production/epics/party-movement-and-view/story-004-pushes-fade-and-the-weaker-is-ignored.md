# Story 004: A push is added to the walk and fades over `push_decay_time`; a weaker push is ignored; `push_sink()` only records

> **Epic**: Party movement and the party view
> **Status**: Complete (2026-12-13)
> **Layer**: Core (`src/gameplay/movement/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Rule 15 and formula 6: a push is a direction and a speed, capped at `push_speed_max`, flattened (an upward part never lifts the feet), fading at a steady rate to nothing over `push_decay_time`. A new push replaces what is left only if it is at least as fast; two in one step keep the faster, and two equal take the later (ruling R52). Movement's `PushSink` adapter (ADR-0010 D11; `src/gameplay/hits/push_sink.gd` is the base) records the push for the next `w4_bodies` step and does nothing else.

**GDD**: `design/gdd/party-movement-and-camera.md`, rule 15; Formula 6; AC-17 (its arithmetic), AC-33.
**Requirement**: `TR-movement-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010 (Decision 11, `PushSink`); ADR-0018 (rules as static functions; handlers record); ADR-0006 (a handler records or defers)
**ADR Decision Summary**: Hits hands pushes through `PushSink.push(bearer, direction, speed)`; Movement's adapter is handed to `Hits.bind_actors` at stage 9; a sink records only.
**ADR Version**: ADR-0010 2026-12-13; ADR-0018 2026-12-13; ADR-0006 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (project-wide)
**Engine Notes**: none.

**Control Manifest Rules (Core, Play module contracts; Feature, Hits)**:
- Required: `StrikeIssuer.answered` and sinks only record. (ADR-0010 D11)
- Required: every caller of a base runs through that base's fake in a unit test. (ADR-0018 G3)

---

## Acceptance Criteria

- [x] **GIVEN** the party standing, **WHEN** pushed at 6 m/s, **THEN** the push alone moves it 0.9 m (within 0.05) and it is gone 0.3 s later; **WHEN** pushed at 20 m/s, **THEN** it is capped at 8 and moves it 1.2 m. (AC-17)
- [x] **GIVEN** a push of 6 m/s, **WHEN** a second of 6 m/s in another direction arrives 0.1 s later, **THEN** the motion from then on is the second's alone; **WHEN** instead the second is 2 m/s, **THEN** it is ignored and the first fades as it would alone; **GIVEN** a push with an upward part, **THEN** the push velocity has no upward part. (AC-17)
- [x] **GIVEN** pushes of 3 and 6 m/s in the same step in either order, **THEN** the push moves 0.9 m along the 6 m/s one; **GIVEN** two of 6 m/s in different directions in one step, **THEN** 0.9 m along the later one. (AC-33)
- [x] **GIVEN** Movement's `push_sink()`, **WHEN** `push` is called for the party's bearer and for any other bearer, **THEN** the party's is recorded for the next step, the other is ignored with one `warn`, and the call queries nothing and emits nothing.

---

## Implementation Notes

- The push's motion over a step is the exact integral of the linear fade, so it is the same at any step length (rule 24).
- `move` held across a push (AC-17's last part) is shown in story 005's integration test, where walk and push add.

---

## Files

- `src/gameplay/movement/movement_formulas.gd` (push fade), `src/gameplay/movement/party_push_sink.gd`
- `tests/unit/movement/movement_push_test.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Edge cases: a push of exactly what is left (replaces); a zero-length direction (ignored, one `warn`); a step longer than `push_decay_time`.

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/movement/movement_push_test.gd`, must pass under `bash tests/run.sh`.
**Status**: [x] Created and passing: `bash tests/run.sh tests/unit/movement/movement_push_test.gd`: 12 passed, 0 failed (2026-12-13).

- Seen failing: parse error, type `PartyPush` not found and `push_step()` not in `MovementFormulas`, 2026-12-13.
- Deliberate break: in `push_step`, `if push.pending_speed >= push.left:` changed to `if true:`: `test_a_weaker_push_is_ignored_and_the_first_fades_as_alone` failed (expected 0.9, got 0.583); restored, 12 pass.

### Build notes

Files: `src/gameplay/movement/party_push.gd` (state, not sealed), `party_push_sink.gd`, `movement_formulas.gd` (`push_offer`, `push_step`, `PUSH_SPENT_SHARE`); `tests/unit/movement/movement_push_test.gd`.

A push with an upward part is flattened and made unit again, keeping its speed (the sink's base says Hits sends flat unit directions). A remainder under a millionth of the push's start is taken as spent, so a fade summed in steps ends at exactly 0 (fixed in code). Of pushes offered before one step the faster is kept, equal takes the later; the kept one replaces the running push when at least as fast as what is left.
Lead ruling needed: a push whose direction has an upward part keeps its full speed along the flattened direction (not the shorter flat part of the velocity). Confirm, or the GDD should say which.

---

## Dependencies

- Depends on: `production/epics/party-movement-and-view/story-001-movement-knobs-checked-at-load.md`
- Unlocks: story 005, story 015 (handed to `Hits.bind_actors`).
