# Story 017: While the world is Stopped shots do not move, strikes are refused, and the time does not count toward `stagger_rest`

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rules 8, 21 and 27 with Game flow: shots fly on the world clock, so a Stopped level holds them where they are; a strike issued while Stopped is refused and reported; `stagger_rest` (1.5 s) is measured on the world clock, so Stopped time does not count.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rules 8, 21, 27; AC-14, AC-32)
**Requirement**: `TR-hits-017`, `TR-hits-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks; ADR-0018: The play modules' contracts
**ADR Decision Summary**: ADR-0004: one `FrameLoop._process`; Game flow alone writes the world clock in F1; a level in force of Stopped gives a world step of 0; a mode change accepted in frame N applies in F0 of N+1. ADR-0018 Decision 5: `strike_fault` refuses a strike while the world is not Running.
**ADR Version**: ADR-0004 2026-12-12; ADR-0018 2026-12-13
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: drive with `ManualClockSource`, `FrameLoop.setup(driven_by_engine = false)` and `run_frames` (Test Rules).

**Control Manifest Rules (Foundation, frame loop)**:
- Required: drive the loop with `ManualClockSource` in tests. (ADR-0004 D10)

---

## Acceptance Criteria

*From Hits AC-14 (rules 8 and 27, with Game flow) and AC-32 (rule 21, with Game flow):*

- [ ] **GIVEN** a shot in flight, **WHEN** the level in force is Stopped for 2 s and then Running, **THEN** the shot has not moved during the 2 s and goes on afterwards. **WHEN** a strike is issued while Stopped, **THEN** it is refused and reported.
- [ ] **GIVEN** a receiver staggered at time 0, **WHEN** a second blow that would stagger lands at 1.4 s, **THEN** it does its harm and does not stagger; at 1.6 s it does. **WHEN** the world is Stopped for 5 s in between, **THEN** those 5 s do not count.

---

## Implementation Notes

- Hits reads "is Running" through the `ClockView` it was handed (ADR-0005); no other time source (story 011).
- The last stagger time per receiver is kept in `hits_store.gd` as world-clock seconds.

---

## Out of Scope

- Story 018: step rates. Story 031: the rest after a wasted stagger.

---

## Files

- `src/gameplay/hits/hits.gd`, `src/gameplay/hits/hits_store.gd`
- `tests/integration/hits/hits_stopped_world_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/hits/hits_stopped_world_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hits/story-009-a-blow-staggers-by-formula-6.md`, `production/epics/hits/story-012-shots-in-flight-keep-their-strike.md`; the frame-loop-and-modes epic's world clock and levels (`production/epics/frame-loop-and-modes/EPIC.md`, stories written)
- Unlocks: `production/epics/hits/story-018-the-same-fight-at-three-step-rates.md`, `production/epics/hits/story-031-a-wasted-stagger-still-rests.md`
