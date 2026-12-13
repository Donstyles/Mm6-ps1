# Story 012: A shot in flight keeps the might it was loosed with, flies on if its striker goes down, and no more than 64 fly

> **Epic**: Hits, damage and defence
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rule 8: a shot is swept each step of the world clock in `w4_shots`. What it will do is fixed when it is loosed: the striker's `might` then, not when it lands; a striker that goes down while it flies does not stop it. At most `max_shots` (64) are in flight; one more is refused and reported, and the others fly on.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rule 8; Edge Cases on shots; AC-13, AC-15)
**Requirement**: `TR-hits-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation; ADR-0013: Performance budgets and the reference machine; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0010 Decision 10: a shot steps once a frame in `w4_shots`, its segment (with drop) one `ray` with `MASK_WORLD` and one `bodies_along` with `pad` = radius and `exclude` = issuer; the first by fraction of world hit, a receiver it may harm, or the range's end. ADR-0013 D8: `max_shots` 64 is a count that blocks now. ADR-0004 D2: `Hits.step_shots` is the step in `w4_shots`.
**ADR Version**: ADR-0010 2026-12-13; ADR-0013 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: Accepted, all. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Driven by `ManualClockSource` and `run_frames`; `FakeWorldQuery` answers the rays and counts them.

**Control Manifest Rules (Feature, Hits)**:
- Required: steps: `step_shots` in w4_shots. (ADR-0004 D2)
- Guardrail: at most 64 shots (`max_shots`). (ADR-0013 D4 row 5, D8)

---

## Acceptance Criteria

*From Hits AC-13 and AC-15 (rule 8):*

- [x] **GIVEN** a shot loosed by a striker whose `might` is 4, on a strike that uses might, **WHEN** the striker's `might` becomes 10 while the shot flies, **THEN** the harm is worked out with 4. **WHEN** the striker goes down while it flies, **THEN** it still resolves.
- [x] **GIVEN** 64 shots in flight, **WHEN** a 65th is issued, **THEN** it is refused and reported, and the 64 fly on.

---

## Implementation Notes

- `ShotsInFlight` in `hits_store.gd` holds each handed-over `Strike` with the striker's numbers taken at loosing; `step_shots(clocks)` reads `dt` once.
- A shot's answer comes one frame later, in `w4_shots` (ADR-0010 Decision 11); the shot that resolves still answers its issuer whether the striker stands or not.

---

## Out of Scope

- Story 015: what a shot meets in a real test place. Story 017: shots held while Stopped. Story 033: shots spent on leaving.

---

## Files

- `src/gameplay/hits/hits.gd`, `src/gameplay/hits/hits_store.gd`
- `tests/unit/hits/hits_shots_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/hits/hits_shots_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: `tests/unit/hits/hits_shots_test.gd`, 12 of 12 under `bash tests/run.sh tests/unit/hits` (152 of 152).

---

## Dependencies

- Depends on: `production/epics/hits/story-007-every-hit-worked-out-then-applied.md`; `MoverRegistry.bodies_along` (world-queries-and-navigation epic, no stories yet)
- Unlocks: `production/epics/hits/story-015-shots-fly-and-meet-what-is-in-their-path.md`, `production/epics/hits/story-017-a-stopped-world-holds-shots-and-stagger-rest.md`

## Completion Notes (2026-12-13, Complete)

- Seen failing first (test and `HitsStrikes.shot` written before any code): `SCRIPT ERROR: Parse Error: Cannot find member "FAULT_TOO_MANY_SHOTS" in base "Hits".`, `Cannot find member "FAULT_SHOT_PATH" in base "HitsRules".` (and `step_shots` did not exist; a shot was refused `shape_not_built`).
- Broken on purpose after green, each caught, then restored (12 of 12): might read on arrival gave `line 162: expected ("creature 1 14 shot"), got ("creature 1 20 shot")`, `line 165: the account adds 4, not 10 expected 4, got 10` and `line 210` (the creature's shot); a fixed cap of 65 in place of `max_shots` gave `line 290: refused and reported once: [] expected 1, got 0`, `line 293: ... expected 128, got 129`, `line 327`, `line 328`; a downed hero's shot dropped gave `line 180: it still resolves expected 1, got 0`, `line 182: the issuer is answered whether Corm stands or not`; no in-flight reuse check gave `line 341`, `line 344`; keenness and edge read on arrival gave `line 234: keenness when it left expected 5, got 30`, `line 235`; the striker's own body not left out gave `line 246: not met by step 28 expected 0, got 1`, `line 251: ... got ("w4_shots 1")`; the wall ignored gave `line 268: the wolf behind the wall is not touched expected 0, got 1`; a fixed 1/60 s in place of the world step gave `line 375: expected ("w4_shots 15"), got ()`.
- Built: in `hits_store.gd`, ADR-0018's `ShotsInFlight` as the inner record `HitsStore.ShotInFlight` (the handed-over `Strike`, start, velocity, age, life, and the striker's `might`, `keenness`, Fortune edge when loosed), the list `HitsStore.shots` (order loosed) and `HitsStore.flying` (instance ids, ADR-0018 Decision 2), emptied by `clear()`. In `hits_rules.gd`: `shot_fault(blow)` (`shot_path_out_of_limits`: no direction, speed or range 0 or less; Edge Cases, "Shots"), `shot_point(start, velocity, drop, time)`, `SHOT_TIME_EPSILON`. In `hits.gd`: `strike()` takes a shot into flight after the usual refusals, `shot_fault`, and the cap (`too_many_shots`, one fault, nothing in flight removed, no answer); `step_shots(clocks)` reads `world_step()` once and, in order loosed, sweeps each shot's segment with one `WorldQuery.ray` at `MASK_WORLD` and one `MoverRegistry.bodies_along` padded by `shot_radius`, leaving out the striker's own body (a hero's is the party's). The first by fraction wins: a receiver it may harm resolves the strike on that receiver alone, worked out with the numbers taken at loosing, announced and answered in `w4_shots` whether the striker stands or not; a wall or the range's end spends it with `whiffed` and an answer `touched = false`. A world step of 0 moves nothing and asks nothing. `_striking` is held through `step_shots`, so a listener's strike is refused `strike_in_progress`. A strike handed again while its shot flies is refused `strike_reused`. No new knob (`max_shots` is in `hits_tuning.json`), no new `class_name`.
- Test support: `HitsStrikes.shot(...)` and AC-11's shot constants added to `tests/support/factories/hits_strikes.gd` (an existing file).
- Lead ruling needed: (1) **`drop`** is read as a downward acceleration in m/s per second (the GDD says only "how fast it falls"); a shot's place is worked out from its start and flight time each step, so every step rate puts it in the same places. (2) **Range** ends at a flight time of `shot_range / speed`: the distance flown when `drop` is 0, a little more when it falls. (3) A shot loosed in frame N first steps in frame N's `w4_shots` (rule 27: releases, then bodies, then shots). (4) The shot path check is `HitsRules.shot_fault`, run by Hits only, not inside `strike_fault`, because an act row checked at Boot has no direction yet. (5) A body and the world at the same fraction: the body is met. (6) At loosing only the numbers the strike uses are read (might when it uses might; keenness and Fortune edge when it rolls quality). (7) A shot that meets a receiver while the actors are unbound is refused `actors_not_bound` there and spent with no answer, as an instant strike. (8) Left to their stories: sides (014), what a shot passes and the last-Down shot (015), a held shot while Stopped beyond "a step of 0 moves nothing" (017), a whiff's place and `HitResult.place` (015, 027), spending on leaving (033).

## Lead rulings (2026-12-13)

Every "Lead ruling needed" above is accepted as built. `drop` is a downward acceleration in m/s squared; the GDD's tuning-knob row gains that unit when it is next edited.
