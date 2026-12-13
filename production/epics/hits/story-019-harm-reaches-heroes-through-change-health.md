# Story 019: A hero's harm goes through one "change health" call each, the health announcements come before "strike resolved", and a turned blow is told

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rules 1, 20 and 26 with Heroes and party: a hero's loss of health is one "change health" call with the reason; no other health call is made by this system. A strike on `all` gives "health changed" for each hero in slot order, then one "strike resolved" listing the hits; the issuer's answer lists the same. A hit where armour took at least `turned_share` of the blow says turned.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rules 1, 20, 26; AC-01, AC-41)
**Requirement**: `TR-hits-011`, `TR-hits-016`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts; ADR-0006: Event architecture
**ADR Decision Summary**: ADR-0018 Decision 4: the hero receiver is `HeroesAndParty.hero_receivers()`, whose `take_harm` is `change_health(slot, -amount, reason, out)`; App builds `Receivers` at stage 9. ADR-0006: a handler records or defers to the one `Deferrer`; `strike_resolved` once per strike.
**ADR Version**: ADR-0018 2026-12-13; ADR-0006 2026-12-12
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: as story 007.

**Control Manifest Rules (Feature, Heroes and party)**:
- Forbidden: never `change_health(` outside `hits/`, `hero_actions/` and the hero receiver adapter; only Hits passes a negative amount. (ADR-0018 G5)

---

## Acceptance Criteria

*From Hits AC-01 (rules 1 and 20, with Heroes and party) and AC-41 (rule 26, with Heroes and party):*

- [ ] **GIVEN** a stand-in creature 1 m in front of the party, **WHEN** it issues a strike of harm 10 to 10 that does not roll quality and it falls on Aldith, **THEN** "change health" is called exactly once, for Aldith, with -6 and the reason "blow", and no other system's health call is made by this system in that frame.
- [ ] **GIVEN** a strike that falls on `all` and lands on the four heroes, **THEN** these come in this order: "health changed" for Aldith, Corm, Wenna and Tobin, then one "strike resolved" listing the four hits; and the issuing system's answer lists the four. **GIVEN** a blow of 10 after quality against `armour` 5, **THEN** the hit says turned; against `armour` 4 it does not.

---

## Implementation Notes

- Real `HeroesAndParty` with the first party (Heroes and party rule 22) and the starting kit (story 020 may land first; if not, armour is set by a test modifier source).
- A ban check for `change_health(` outside the three allowed places may sit with Heroes and party's own; this story adds none of its own.

---

## Out of Scope

- Story 020: the six stats and the kit. Story 027: the place and reason fields.

---

## Files

- `src/gameplay/hits/hits.gd`
- `tests/integration/hits/hits_hero_harm_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/hits/hits_hero_harm_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hits/story-007-every-hit-worked-out-then-applied.md`, `production/epics/hits/story-010-chance-and-the-account-of-a-blow.md`
- Other epics: heroes-and-party (`production/epics/heroes-and-party/EPIC.md`, no stories yet): `hero_receivers()`, `change_health`, `health_changed` and the first party. Cannot be built until they exist.
- Unlocks: `production/epics/hits/story-020-six-stats-and-the-starting-kit.md`, `production/epics/hits/story-021-direct-strikes-name-their-receivers.md`, `production/epics/hits/story-022-blows-spread-across-standing-heroes.md`
