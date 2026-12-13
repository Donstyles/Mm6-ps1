# Story 023: A solid blow pushes the party once, away from the striker, and a blow of no harm still jolts and pushes

> **Epic**: Hits, damage and defence
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-14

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

**Status**: [x] Created and passing: `tests/integration/hits/hits_party_push_test.gd` (9 tests)

---

## Dependencies

- Depends on: `production/epics/hits/story-009-a-blow-staggers-by-formula-6.md`, `production/epics/hits/story-016-an-immune-receiver-is-hit-for-nothing.md` (`PushSink`), `production/epics/hits/story-019-harm-reaches-heroes-through-change-health.md`
- Other epics: party-movement-and-view (`production/epics/party-movement-and-view/EPIC.md`, no stories yet): the party body, its `PushSink` and rule 15. Cannot be built until they exist.
- Unlocks: `production/epics/hits/story-024-pressing-through-a-creature-still-hits.md`

## Completion Notes (2026-12-14, Complete for Hits' half)

- Built in `src/gameplay/hits/hits.gd`: `_push` runs in `_apply` after the hit's stagger (rule 20's order: harm, stagger, push). A strike with push above 0 shoves what it landed on unless the hit was glancing or landed for nothing (quality NONE: immune, rule 18; touched for 0, rule 27). A hit that put its receiver down is still pushed (Edge Cases). A hero's hit pushes the party's body through `party_push` once per strike (`_party_pushed`, reset per strike), however many heroes it fell on; every such hero hit reports `pushed` and its account shows `push_speed`. A creature's hit goes to `creature_push`. `_push_direction`: a reach pushes flat from the striker's feet to the body's middle (along the striker's facing if the two middles are one); a shot along the way it flew in (its velocity when loosed, laid flat). The speed is the strike's own `push`, already held to 0 to 8 m/s by `strike_fault`; no new number in code.
- AC-27 needed no new harm code: a strike of high harm 0 already calls no "take harm" and still staggers (lead ruling 1 on story writing); the test proves it with the push.
- Test: `tests/integration/hits/hits_party_push_test.gd`, real `MoverRegistry`, `FakeWorldQuery`, `FixedChance` (pick, quality, harm), the rig's `RecordingPushSink`s. AC-33's four cases, AC-27, and three of rule 22's sources beyond the ACs: a shot, a hero's reach on a creature, and push 0.
- Seen failing before the code (7 of 9; the glancing and push-0 cases passed on empty code and were proved by breaks B and F): `line 98: one push expected 1, got 0`, `line 103: the hit reports the push`, `line 107: the account shows the push given expected 6.0 within 0.0001, got 0.0`, `line 139: one push on the party's one body expected 1, got 0`, `line 156: both pushes reach Movement expected 2, got 0`, `line 168: ... expected 2, got 0`, `line 189: the party is pushed expected 1, got 0`, `line 218: one push expected 1, got 0` (shot), `line 235: Creature behaviour is told expected 1, got 0`.
- Deliberate breaks, each caught, each restored (`hits.gd` compared byte for byte with its copy):
  - B, glancing pushes: `line 117: glancing: none expected 0, got 1`.
  - C, the party pushed once per hero: `line 139: one push on the party's one body expected 1, got 4`.
  - D, pushed toward the source: `line 86: ... due south, away from the striker expected at most 1.0, got 180.000005008956` in six tests, `line 238: due north ...` for the creature.
  - E, an immune hit pushed: `hits_immune_in_place_test.gd line 96: not pushed expected 0, got 1`.
  - F, push 0 still handed: `line 248: expected 0, got 1`.
  - H, a shot with no source: `line 218: one push expected 1, got 0`.
- Lead ruling needed:
  1. **Movement's rule 15 is not built** (party-movement-and-view has no stories). AC-33's "the party is carried at 6 m/s, not 3 m/s" and "the second replaces the first" are Movement's; this story proves Hits' half, both pushes handed to `party_push` in issue order (6 then 3; 6 then 6). The carrying belongs to Movement's push story, re-run against the real receiver, and that story should also wire `party_push` at `bind_actors`.
  2. **A direct strike pushes nothing**: rule 22 names a source for a reach, a shot and a burst only. A creature's direct strike (story 030's fall) could take its striker's body as the source if the designer wants one.
  3. **A burst pushes nothing yet**, on the party or on a creature: its source is the centre with `bearing_dead_zone`, which is story 028's. 028 should cover the party as well as a creature.
  4. **A reach whose striker stands on the body's middle** pushes along the striker's facing. Rule 22 does not say; the alternative is no push, as a burst inside the dead zone.
  5. **`pushed` on every hero hit**: with `all`, each hero hit that is not glancing reports `pushed` and its `push_speed`, while the party's body gets one push. If only the first hero's hit should say so, that is a one-line change.

## Lead rulings (2026-12-14)

1. **AC-33's carry is Movement's.** Hits proves both pushes reach `party_push` in issue order; Movement's rule 15 story proves the party is carried at 6 and the second replaces the first, and wires `party_push` at `bind_actors`.
2. **A direct strike pushes nothing:** rule 22 names no source for one. Accepted.
3. **A burst pushes nothing yet,** on the party or a creature. Story 028 builds the burst push from its centre and `bearing_dead_zone`, the party included.
4. **A striker standing on the body's middle pushes along its own facing.** A shove always has a way to go. Accepted.
5. **`falls_on all`:** each hero hit that is not glancing reports `pushed`; the party's body gets one push. Accepted.
