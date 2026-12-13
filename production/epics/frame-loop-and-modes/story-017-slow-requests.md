# Story 017: The slowest live slow request sets world speed, each cut at slow_max_duration on the interface clock

> **Epic**: Frame loop, clocks and modes
> **Status**: Complete
> **Layer**: Foundation (system 6 Game flow, `src/flow/`)
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Combat presentation asks for slowed moments with `slow(speed, duration)` from `f6_present`; a faulty request must not hold the world slow for long. Requests live on the interface clock, so a slow request made while the world is stopped has expired by the time it runs again.

**GDD**: `design/gdd/game-flow.md` (rule 7; formula 3; AC-08, AC-25)
**Requirement**: `TR-flow-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: Decision 5 step 3: slow requests live while `now - made_at < min(asked, slow_max_duration) - TIME_EPSILON`; `world_speed` is the lowest live speed, or 1; dead ones are dropped. `slow()` records `made_at = clocks.interface_time()`; called in F6, it first counts at F1 of the next frame. Key Interfaces: speed clamped into 0..1.
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: None.

**Control Manifest Rules (Foundation)**:
- Required: f6_present steps call only `ModeRequests.slow`, `SoundRequests` and `VibrationRequests.vibrate` across modules. (ADR-0004 G8)
- Guardrail: Game flow keeps nothing new per frame (TR-flow-022): a fixed-size request list, reused.

---

## Acceptance Criteria

*From GDD AC-08 and AC-25:*

- [ ] **GIVEN** Exploring and frames of 0.05 s, **WHEN** `slow(0.2, 0.08)` and `slow(0.5, 0.30)` are made in one frame, **THEN** world speed is 0.2 at 0.05 s, 0.5 at 0.20 s and 1 at 0.35 s after; `slow(1.5, x)` counts as 1 and `slow(-1, x)` as 0; `slow(0.5, 60)` ends at 1.0 s (`slow_max_duration`); **AND GIVEN** a stopped world, **WHEN** `slow(0.2, 0.5)` is made and the world runs again 1 s later, **THEN** world speed is 1.

---

## Implementation Notes

*Derived from ADR-0004 Decision 5:*

- Bound the live list (a few slots; the GDD names no count): drop the oldest with a fault if full, and say the bound in a doc comment; take the bound from the technical director if one is set later.

---

## Out of Scope

- Combat presentation's calls: its epic.

---

## Files

- `src/flow/game_flow.gd`
- `tests/unit/flow/flow_slow_requests_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/flow/flow_slow_requests_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-016-stopped-and-staged-hold-their-clocks.md`
- Unlocks: `production/epics/frame-loop-and-modes/story-018-resume-delay.md`

## Implementation Notes (built)

`slow()` now uses a fixed pool of `SLOW_SLOTS` (8) records made in `_init`, reused; `_live_speed` compacts in place (no per-frame allocation, TR-flow-022). Full list drops the oldest with one fault.
Seen failing: `FAIL tests/unit/flow/flow_slow_requests_test.gd::test_a_full_list_drops_the_oldest_with_one_fault` / `line 106: expected 1, got 0`.
Other 6 tests passed on the existing logic (clamp, cut at slow_max_duration, stopped-world expiry via Loading to Exploring base change).
QUESTION for lead: is a code constant `SLOW_SLOTS = 8` acceptable, or should it be a knob in flow_tuning.json? NaN speed or duration is not specified by the GDD and is not handled.

**Lead ruling, 2026-12-13:** `SLOW_SLOTS = 8` stays a code constant. It is the size of a reused
pool (plumbing), not a gameplay value, and the GDD names no count. A NaN speed or duration stays
unhandled until the GDD says what it means.
