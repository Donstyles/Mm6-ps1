# Story 037: The busiest frame's per-hit and per-burst work is cut until Hits fits its row

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-14 (written by the lead from story 035's ruling 1)

## Context

Story 035 timed AC-47's busiest frame (32 bursts over 16 receivers, plus 64 shots) in the agents' container. Hits took a mean of **13.3 ms**, about 26 times ADR-0013 row 5's 0.5 ms. A throwaway probe put the time here:
- **The 32 bursts:** about 13.0 ms, about 444 µs each.
- **`_gather_burst`:** about 184 µs of each burst, including the registry's `bodies_near` (about 30 µs) and 16 engine rays (about 29 µs).
- **Working out, applying and announcing a burst's 8 hits:** about 260 µs, about 32 µs a hit.
- **`step_shots`:** about 0.39 ms in all.

The container is not the reference class, so the figure is a note and not a fail. Even so, a figure most of a 16.67 ms frame long is not left to chance. The row stays at 0.5 ms; this story makes Hits cheaper instead of moving the row.

**GDD**: `design/gdd/hits-damage-and-defence.md` (AC-47, AC-47a)
**ADR Governing Implementation**: ADR-0013 (row 5, Decision 8 (a), Decision 10); ADR-0010 (shapes and rays)
**ADR status check**: Accepted. Ready.

## Acceptance Criteria

- [ ] **GIVEN** AC-47's busiest frame built by `HitsBusyFrame` with the quiet doubles, **WHEN** `tests/perf/hits/hits_busy_frame_time_perf.gd` runs in the agents' container, **THEN** Hits' mean falls to **2.0 ms or less**. This is a working target for the container, not ADR-0013's row; the row is judged on the reference class.
- [ ] **GIVEN** every Hits suite that passes before this story, **WHEN** the story is done, **THEN** each passes unchanged. Story 034's counts still hold: 512 sight rays, 64 path rays, no node added. Every hit's quality, harm, place and announcement are unchanged.
- [ ] **GIVEN** story 034's counting suite, **WHEN** the story is done, **THEN** it builds its frame through `HitsBusyFrame`, so there is one setup, not two (story 035 ruling 3).

## Implementation Notes

- Measure first. Keep a probe in the scratchpad, not in the repo.
- Likely targets: values or arrays built for every hit that could be built once per strike or reused (ADR-0013 Decision 8 (a): no allocation that grows with the frame where a kept buffer serves); string work on a path that is not a fault; dictionary lookups repeated per hit; signals emitted per hit where the GDD's rule 26 asks for one announcement per strike.
- Change no rule. A faster path that changes a number, an order or an announcement is a defect.
- Record the container figure before and after in the Completion Notes, from three runs each.

## Out of Scope

- The reference-class run (the measuring-and-budgets epic).
- Receivers' own cost (their rows).

## Dependencies

- Story 035 (the timing script and `HitsBusyFrame`), story 034 (the counts).
