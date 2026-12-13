# Story 031: A stagger that lands as a tell ends is still announced, and its `stagger_rest` still runs

> **Epic**: Hits, damage and defence
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-14

## Context

Rule 21 with Creature behaviour (ruling R43): Hits decides a stagger and announces it whatever the receiver was doing; what a stagger costs is the receiver's owner's. A stagger in the frame a tell ends is "wasted" for the creature but still starts `stagger_rest`.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rule 21; AC-55)
**Requirement**: `TR-hits-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0006: Event architecture; ADR-0018: The play modules' contracts
**ADR Decision Summary**: ADR-0006: `staggered(receiver)` is wired to Creature behaviour as a D handler (deferred to the `Deferrer`). ADR-0018 Decision 5: `staggers` with `stagger_rest`.
**ADR Version**: ADR-0006 2026-12-12; ADR-0018 2026-12-13
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none.

**Control Manifest Rules (Foundation, events)**:
- Required: a handler records or defers to the one `Deferrer`, drained after each phase. (ADR-0006)

---

## Acceptance Criteria

*From Hits AC-55 (rule 21, with Creature behaviour; ruling R43):*

- [x] **GIVEN** a stand-in creature whose tell ends in frame F and a hero's blow that staggers it in F, **THEN** "staggered" is announced, and a second blow 1.0 s later whose jolt meets its footing does not stagger it.

---

## Implementation Notes

- Hits needs no new code if story 017 is right; this story proves it with the real Creature behaviour's tell.

---

## Out of Scope

- What a stagger does to a creature's act.

---

## Files

- `tests/integration/hits/hits_wasted_stagger_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/hits/hits_wasted_stagger_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: `tests/integration/hits/hits_wasted_stagger_test.gd` (3 tests)

---

## Dependencies

- Depends on: `production/epics/hits/story-017-a-stopped-world-holds-shots-and-stagger-rest.md`
- Other epics: creature-behaviour (no stories yet): tells and the `staggered` handler. Cannot be built until it exists.
- Unlocks: none

---

## Completion Notes

**Completed**: 2026-12-14

- No Hits code was needed (story 017's stagger rest holds). The test is `tests/integration/hits/hits_wasted_stagger_test.gd` (3 tests). It uses a real `FrameLoop` and a test-local `_StandInTell`, which stands in for Creature behaviour: its tell ends in a given frame and releases in `w2_creatures`, and it hears `staggered` as a D handler that defers to the rig's `Deferrer` (drained after the phase, ADR-0006). The stand-in lives inside the test file, not in any `src/` folder.
- Cases:
  - AC-55 F: the hero's W1 blow (jolt equal to the stand-in's footing) staggers it. "staggered" is announced once in F, the stand-in hears it at F's drain and counts it wasted, and the tell still releases in F.
  - AC-55, 1.0 s later: a second blow whose jolt meets the footing does not stagger, and no second "staggered" is announced. The test asserts that 1.0 s is under the data's `stagger_rest`.
  - Control: the same blow at `stagger_rest` + 0.1 s staggers again.
- Seen passing on first run, as expected: the story says no new code. Proved by breaks, each restored:
  - B7, `stagger_rest` not started (`last_staggered` not written): `line 170: the second blow does not stagger: stagger_rest runs`, `line 171: no second "staggered" expected 1, got 2`.
  - B8, `staggered` not emitted: `line 149: "staggered" is announced once, in F expected Array[int]([2]), got Array[int]([])`, plus lines 151, 152, 164, 171 and 186.
- Gates: the same runs as story 029, each exit 0.
- Lead ruling needed:
  1. **Creature behaviour's tell and its `staggered` D handler are not built.** `_StandInTell` stands in for them. Creature behaviour's tell story should re-run AC-55 against its real handler and wire `staggered` per ADR-0006's catalogue row (no signature change).

## Lead rulings (2026-12-14)

1. **Creature behaviour's tell and its `staggered` handler** re-run AC-55 against the real handler, wired per the catalogue row.
