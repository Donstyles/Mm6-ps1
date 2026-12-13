# Story 011: Hits reads no time but the world clock

> **Epic**: Hits, damage and defence
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rule 27: this system keeps time on Game flow's world clock only. A search of its code finds no other reading of time. Game flow carries the same criterion for every world system.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rule 27; AC-45)
**Requirement**: `TR-hits-017`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks; ADR-0013: Performance budgets and the reference machine
**ADR Decision Summary**: ADR-0004: Game flow alone writes the world, stage and interface clocks in F1; a step reads the world step once from `ClockView` and passes `dt` down. ADR-0013: `FrameTimer` is the one machine clock, and no play module holds it.
**ADR Version**: ADR-0004 2026-12-12; ADR-0013 2026-12-13
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: The search names `Time.`, `OS.get_ticks`, `get_process_delta_time`, `get_physics_process_delta_time`, `Engine.get_frames_drawn`, `Engine.time_scale` and `FrameTimer` under `src/gameplay/hits/`.

**Control Manifest Rules (Core, play module contracts)**:
- Required: a step reads the world step once and passes `dt` down. (ADR-0018 D1)

---

## Acceptance Criteria

*From Hits AC-45 (rule 27, with Game flow's own criterion):*

- [x] **GIVEN** this system's code, **WHEN** it is searched for any reading of time other than the world clock, **THEN** none is found.

---

## Implementation Notes

- A ban-check test in the style of Sound's story 018: read every `.gd` under `src/gameplay/hits/` as text and fail on each forbidden pattern, naming file and line; plant each pattern in a fixture string to see the check fail first.

---

## Out of Scope

- Story 017: behaviour while the world is Stopped. Story 018: behaviour across step rates.

---

## Files

- `tests/unit/hits/hits_clock_ban_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/hits/hits_clock_ban_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: `tests/unit/hits/hits_clock_ban_test.gd`, 6 of 6 under `bash tests/run.sh tests/unit/hits` (152 of 152).

---

## Dependencies

- Depends on: `production/epics/hits/story-007-every-hit-worked-out-then-applied.md`
- Unlocks: none

## Completion Notes (2026-12-13, Complete)

- Seen failing first (the test written with its checker's body returning nothing): `line 102: planted 0 (var now: int = Time.get_ticks_msec()): [] expected 1, got 0` and the same for each of the ten planted lines (OS ticks, both deltas, the engine's frame counters, `time_scale`, `FrameTimer`, a node's own `_process`, an engine timer, `clocks.interface_step()`), and `line 112: [] expected 1, got 0` (a planted line in a comment). Then the checker was written: 6 of 6.
- Broken on purpose after green, each caught, then restored: `Time.get_ticks_usec()` planted in `hits.gd` gave `line 136: res://src/gameplay/hits/hits.gd:431: the engine's Time singleton: ...`; `clocks.interface_time()` planted in `hits_rules.gd` gave `line 136: res://src/gameplay/hits/hits_rules.gd:342: a clock other than the world's: ...`; the `time_scale` pattern taken out of the list gave `line 92: expected 9, got 10` and `line 101: planted 5 (Engine.time_scale = 0.5): [] expected 1, got 0`.
- Built: the test alone (no game code changed). It reads every `.gd` under `src/gameplay/hits/` (recursively, sorted) as text and reports `file:line: what it reads: the line` for: the engine's `Time` singleton, `OS.get_ticks*`/`get_unix_time`/`get_system_time`, `get_process_delta_time`, `get_physics_process_delta_time`, `Engine.get_frames_drawn`/`get_process_frames`/`get_physics_frames`/`get_frames_per_second`, `time_scale`, `FrameTimer`, `func _process`/`_physics_process`, `create_timer`/`SceneTreeTimer`/`Timer`, and `ClockView`'s other clocks (`interface_step`, `interface_time`, `stage_step`, `stage_time`). World-clock reads (`world_step`, `world_time`, `frame_index`, `world_running`) are shown to pass. As `tools/ci/spine_check.sh`, a match in a comment or string fails too.
- Lead ruling needed: (1) "any reading of time other than the world clock" is read to include `ClockView`'s stage and interface clocks, not only machine time (ADR-0004 Decision 5 names them separate clocks); `frame_index()` stays allowed, since Hits' `strike_reused` list keys on it (ADR-0018 Decision 2). (2) The check lives in the unit test, as the story's Implementation Notes say, not in `tools/ci/`; `spine_check.sh` already covers machine time for all of `src/`.

## Lead rulings (2026-12-13)

Every "Lead ruling needed" above is accepted as built.
