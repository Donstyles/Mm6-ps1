# Story 011: Hits reads no time but the world clock

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** this system's code, **WHEN** it is searched for any reading of time other than the world clock, **THEN** none is found.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hits/story-007-every-hit-worked-out-then-applied.md`
- Unlocks: none
