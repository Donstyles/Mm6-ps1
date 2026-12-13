# Story 028: A burst pushes a creature from its centre, and not at all inside `bearing_dead_zone`

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 22 with Creature behaviour: a burst's push points from its centre to the receiver's middle; with the centre within `bearing_dead_zone` (0.2 m) of the middle there is no direction and no push.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rule 22; AC-51)
**Requirement**: `TR-hits-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation; ADR-0018: The play modules' contracts
**ADR Decision Summary**: ADR-0018 Decision 6: `creature_push: PushSink` is Creature behaviour's to carry; what it cannot spend this frame rides into the next. ADR-0010 Decision 11: a push is a directed tell.
**ADR Version**: ADR-0010 2026-12-13; ADR-0018 2026-12-13
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none.

**Control Manifest Rules (Feature, Hits)**:
- Required: `Hits.bind_actors` is called once at stage 9. (ADR-0018 D6)

---

## Acceptance Criteria

*From Hits AC-51 (rule 22, with Creature behaviour):*

- [ ] **GIVEN** a burst with push 4 m/s centred 0.1 m from a stand-in creature's middle, **WHEN** it lands solid, **THEN** no push is reported. **GIVEN** it centred 0.3 m from the middle, **THEN** one push of 4 m/s is reported, pointing from the centre to the creature's middle.

---

## Implementation Notes

- "Reported" is the push Creature behaviour's `PushSink` receives.

---

## Out of Scope

- What Creature behaviour does with a push.

---

## Files

- `src/gameplay/hits/hits.gd`
- `tests/integration/hits/hits_burst_push_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/hits/hits_burst_push_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hits/story-014-sides-and-bursts.md`, `production/epics/hits/story-016-an-immune-receiver-is-hit-for-nothing.md` (`PushSink`)
- Other epics: creature-behaviour (`production/epics/creature-behaviour/EPIC.md`, no stories yet): its `PushSink` adapter. Cannot be built until it exists.
- Unlocks: none
