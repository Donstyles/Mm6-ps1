# Story 031: A stagger that lands as a tell ends is still announced, and its `stagger_rest` still runs

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** a stand-in creature whose tell ends in frame F and a hero's blow that staggers it in F, **THEN** "staggered" is announced, and a second blow 1.0 s later whose jolt meets its footing does not stagger it.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hits/story-017-a-stopped-world-holds-shots-and-stagger-rest.md`
- Other epics: creature-behaviour (no stories yet): tells and the `staggered` handler. Cannot be built until it exists.
- Unlocks: none
