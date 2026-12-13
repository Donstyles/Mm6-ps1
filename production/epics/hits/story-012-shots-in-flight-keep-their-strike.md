# Story 012: A shot in flight keeps the might it was loosed with, flies on if its striker goes down, and no more than 64 fly

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** a shot loosed by a striker whose `might` is 4, on a strike that uses might, **WHEN** the striker's `might` becomes 10 while the shot flies, **THEN** the harm is worked out with 4. **WHEN** the striker goes down while it flies, **THEN** it still resolves.
- [ ] **GIVEN** 64 shots in flight, **WHEN** a 65th is issued, **THEN** it is refused and reported, and the 64 fly on.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hits/story-007-every-hit-worked-out-then-applied.md`; `MoverRegistry.bodies_along` (world-queries-and-navigation epic, no stories yet)
- Unlocks: `production/epics/hits/story-015-shots-fly-and-meet-what-is-in-their-path.md`, `production/epics/hits/story-017-a-stopped-world-holds-shots-and-stagger-rest.md`
