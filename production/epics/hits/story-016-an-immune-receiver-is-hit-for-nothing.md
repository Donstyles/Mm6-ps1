# Story 016: A blow on a receiver immune to its kind lands, is reported immune with harm 0, and neither staggers nor pushes, open or not

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 18: a receiver immune to a kind is still hit: the blow lands and is reported, with harm 0, and "take harm" is not called; it is neither staggered nor pushed, and it is not a whiff. Rule 16: being open does not undo immunity.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rules 16, 18; AC-28, AC-52)
**Requirement**: `TR-hits-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts; ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: ADR-0018 Decision 4: `is_immune_to_harm(bearer, kind_id)`; creatures answer from the kind's `immune_to`. ADR-0010 Decision 11: a push is `PushSink.push(bearer, direction, speed)`, so "not pushed" is no call.
**ADR Version**: ADR-0018 2026-12-13; ADR-0010 2026-12-13
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: as story 013.

**Control Manifest Rules (Feature, Hits)**:
- Required: harm reaches a bearer only through the `HarmReceivers` router. (ADR-0018 D4)

---

## Acceptance Criteria

*From Hits AC-28 (rule 18) and AC-52 (rules 16 and 18):*

- [ ] **GIVEN** a stand-in creature immune to `bodily`, **WHEN** a hero's blow with jolt 100 and push 8 m/s lands on it, **THEN** the hit is reported as landed and immune with harm 0, "take harm" is not called, the creature is neither staggered nor pushed, and no whiff is announced.
- [ ] **GIVEN** a stand-in creature that is open and immune to `bodily`, **WHEN** a blow that rolls quality, with jolt 100 and push 8 m/s, lands on it, **THEN** the hit is reported as landed and immune with harm 0, "take harm" is not called, and it is neither staggered nor pushed.

---

## Implementation Notes

- AC-52 is a Logic criterion in the GDD; it is run in `tests/unit/hits/hits_immune_test.gd` with fakes. AC-28 runs in the test place. `tests/support/fakes/recording_push_sink.gd` records pushes for both.

---

## Out of Scope

- Story 023: pushes that do happen.

---

## Files

- `src/gameplay/hits/hits.gd`, `src/gameplay/hits/push_sink.gd`
- `tests/support/fakes/recording_push_sink.gd`
- `tests/unit/hits/hits_immune_test.gd`, `tests/integration/hits/hits_immune_in_place_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/hits/hits_immune_in_place_test.gd` and `tests/unit/hits/hits_immune_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hits/story-008-an-open-creature-takes-a-telling-blow.md`, `production/epics/hits/story-009-a-blow-staggers-by-formula-6.md`, `production/epics/hits/story-013-reach-in-the-world-height-sight-untouchable.md`
- Note: `PushSink` is declared by ADR-0010 Key Interfaces for Movement and Creature behaviour; if neither epic has made the base yet, this story adds it under `src/gameplay/hits/` as Hits is its only caller, and says so in its completion notes.
- Unlocks: none
