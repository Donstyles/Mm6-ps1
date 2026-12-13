# Story 018: After Running returns, the world clock waits resume_delay on the interface clock

> **Epic**: Frame loop, clocks and modes
> **Status**: Complete
> **Layer**: Foundation (system 6 Game flow, `src/flow/`)
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

`resume_delay` gives the player time to get their hands back on the controls. During it the level is Running but `world_running()` is false, which is what W1 reads to drop a play press (TR-flow-011; the drop itself is Hero actions').

**GDD**: `design/gdd/game-flow.md` (rules 14, 15; AC-15)
**Requirement**: `TR-flow-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time. Also serves TR-flow-011's Game flow part.)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: Decision 5 step 5: when `level` turns Running, `running_since = frame_start`; `world_running` is true when level is Running and `frame_start - running_since >= resume_delay - TIME_EPSILON`. "A press during the resume delay" is dropped by W1 while `world_running()` is false.
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: None.

**Control Manifest Rules (Foundation)**:
- Required: world rules that say "while the world is not Running" read `world_running()`. (ADR-0004 G5)

---

## Acceptance Criteria

*From GDD AC-15 and ADR-0004 Validation 4 (Game flow's part):*

- [ ] **GIVEN** Pause over Exploring and `resume_delay` 0, **WHEN** Pause's leave is asked in frame N, **THEN** frame N+1 is the first at Running (frame R) and its world step is at most `max_world_step`; **AND GIVEN** `resume_delay` 0.5 and frames of 0.1 s, **THEN** `world_running()` is false and the world clock moves 0 in frames R to R+4, and the world first moves in frame R+5.

---

## Implementation Notes

*Derived from ADR-0004 Decision 5:*

- "Frame start" is `view.interface_time()` before this frame's addition (step 2).
- The W1 drop is `production/epics/hero-actions/EPIC.md`'s (ADR-0004 Validation 4, second half).

---

## Out of Scope

- A play press dropped during the delay: Hero actions' epic.

---

## Files

- `src/flow/game_flow.gd`
- `tests/unit/flow/flow_resume_delay_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/flow/flow_resume_delay_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-017-slow-requests.md`
- Unlocks: `production/epics/frame-loop-and-modes/story-019-play-time.md`

## Implementation Notes (built)

`_advance` tracks `_level_before_frame` and `_running_since` (frame start when the level turns Running); `world_running` needs `frame_start - running_since >= resume_delay - TIME_EPSILON`. Tests turn the level Running by a Loading to Exploring base change, since leaving Pause is story 022.
Seen failing: `FAIL tests/unit/flow/flow_resume_delay_test.gd::test_a_delay_holds_the_world_clock_for_frames_r_to_r_plus_4_and_frame_r_plus_5_moves_it` / `line 63: frame R+0 expected 0.0, got 0.1`; and `FAIL ...::test_the_delay_counts_from_the_frame_the_level_turned_running` / `line 78: R+3 is still held`.
CLOSED (story 022): `test_leaving_pause_with_no_delay_...` and `test_leaving_pause_with_a_delay_holds_the_world_for_five_frames` added to `flow_resume_delay_test.gd`. Seen failing: mutation (leave does not pop) gave `FAIL ...::test_leaving_pause_with_no_delay_runs_the_world_in_the_next_frame_by_at_most_the_cap` / `line 117: expected 0, got 2` and `FAIL ...::test_leaving_pause_with_a_delay_holds_the_world_for_five_frames` / `line 129: frame R+0 expected 0, got 2`. Code restored.
