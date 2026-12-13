# Story 023: A solid blow pushes the party once, away from the striker, and a blow of no harm still jolts and pushes

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 22 with Party movement and camera: a strike with a push shoves what it lands on away from the striker, as a directed tell; a glancing blow does not push; one strike on four heroes is one push on the party's one body. Two pushes in a frame both reach Movement in order, and its rule 15 keeps the faster (ruling R52). Rules 17 and 21: a strike whose high harm is 0 calls no "change health" but still staggers and pushes.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rules 17, 21, 22; AC-33, AC-27)
**Requirement**: `TR-hits-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation; ADR-0018: The play modules' contracts; ADR-0006: Event architecture
**ADR Decision Summary**: ADR-0010 Decision 11: `PushSink.push(bearer, direction, speed)` is recorded and applied at the owner's next `w4_bodies`. ADR-0018 Decision 6: `party_push` is handed in by `bind_actors`.
**ADR Version**: ADR-0010 2026-12-13; ADR-0018 2026-12-13; ADR-0006 2026-12-12
**ADR status check**: Accepted, all. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: direction to within 1°.

**Control Manifest Rules (Feature, Hits)**:
- Required: `Hits.bind_actors` is called once at stage 9, after Movement. (ADR-0018 D6)

---

## Acceptance Criteria

*From Hits AC-33 (rule 22, with Party movement and camera) and AC-27 (rules 17 and 21):*

- [ ] **GIVEN** a stand-in creature due north of the party, **WHEN** its strike with push 6 m/s lands solid on a hero, **THEN** Party movement and camera receives one push, due south to within 1°, at 6 m/s. **WHEN** it lands glancing, **THEN** none. **WHEN** it falls on `all` and lands on four heroes, **THEN** one. **WHEN** two strikes land solid in one frame, the first with push 6 m/s and the second with push 3 m/s, **THEN** Party movement and camera receives both pushes in that order and the party is carried at 6 m/s, not 3 m/s (its rule 15; ruling R52). **WHEN** the second has push 6 m/s as well, **THEN** the second replaces the first.
- [ ] **GIVEN** a strike whose high harm is 0, with jolt 50 and push 4 m/s, **WHEN** it lands solid on Corm, **THEN** "change health" is not called, Corm is staggered and the party is pushed.

---

## Implementation Notes

- Hits' half is "one push per strike on the party, in issue order"; how the party is carried is Movement's rule 15, observed through the real party movement.

---

## Out of Scope

- Story 028: a burst's push on a creature.

---

## Files

- `src/gameplay/hits/hits.gd`
- `tests/integration/hits/hits_party_push_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/hits/hits_party_push_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hits/story-009-a-blow-staggers-by-formula-6.md`, `production/epics/hits/story-016-an-immune-receiver-is-hit-for-nothing.md` (`PushSink`), `production/epics/hits/story-019-harm-reaches-heroes-through-change-health.md`
- Other epics: party-movement-and-view (`production/epics/party-movement-and-view/EPIC.md`, no stories yet): the party body, its `PushSink` and rule 15. Cannot be built until they exist.
- Unlocks: `production/epics/hits/story-024-pressing-through-a-creature-still-hits.md`
