# Story 015: Creature bearers: `add_creature_bearer` and `remove_creature_bearer` in every party state, creature finals by the same combining rule, only `stat_changed` announced for them, and every hero call refused with `creature_bearer`

> **Epic**: Heroes and party
> **Status**: Ready
> **Layer**: Core (`src/party/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Rule 12a and ruling R68: two calls make and drop a creature bearer; Creature behaviour makes both (when a creature is made, when its body is removed). "Add" takes the creature's stat bases (from the kind's roster row), gives back a bearer whose finals are worked out at once, announces nothing. "Remove" drops the bearer with every modifier on it, announces nothing; any later call naming it is refused; given a hero or the party it is refused with `not_a_creature_bearer`. For a creature bearer only `stat_changed` is announced, in every party state. Calls about health, mana, Down, standing or restoring refuse a creature bearer with `creature_bearer`. ADR-0018 Decision 3 item 3: `add_creature_bearer(id, bases: Dictionary[StringName, float]) -> bool`, false with a fault when `id` is not a creature id, is in use, or a base names a stat the creature catalogue lacks; Guideline 6: Creature behaviour is the only caller (CI grep).

**GDD**: `design/gdd/heroes-and-party.md`, rules 12, 12a; Edge Cases (a creature bearer given to a hero call; a removed bearer named; a modifier on a creature bearer in No party); AC-31.
**Requirement**: `TR-party-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts (Decision 3 item 3; Decision 12; Guideline 6; GDD Requirements row TR-party-009)
**ADR Decision Summary**: The two calls are typed, accepted in every party state, called only from `src/gameplay/creatures/`; `max_modifiers_per_bearer` holds per creature bearer.
**ADR Version**: ADR-0018 2026-12-13 (amendment 2026-12-14 second: a creature's record is never changed by its tier)
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `Dictionary[StringName, float]` through an abstract base (4.4; ADR-0018 P1). `BearerId.for_creature(n)` is built (`src/core/ids/bearer_id.gd`).

**Control Manifest Rules (Core, Play module contracts; Creatures)**:
- Required: no `Dictionary` crosses an edge except the typed stat bases. (ADR-0018 D2)
- Forbidden: `add_creature_bearer` and `remove_creature_bearer` called outside `src/gameplay/creatures/` (CI grep). (ADR-0018 G6)

---

## Acceptance Criteria

- [ ] **GIVEN** a Live party and a test creature stat `t` (tier 2, whole, lowest 1, highest 1,000), **WHEN** `add_creature_bearer(c, {t: 40})` is called, **THEN** it answers true, final `t` is 40 and nothing is announced; **WHEN** a test source puts a flat +10 on its `t`, **THEN** final `t` is 50 and only `stat_changed` (c, `t`, 40, 50) is announced. (AC-31)
- [ ] **WHEN** `change_health`, `change_mana`, `spend_mana` or `restore_hero` is reached with that creature (through the hero receiver or a slot query, story 018), **THEN** each is refused with `creature_bearer` and nothing is announced; **WHEN** `remove_creature_bearer(c)` is called, **THEN** nothing is announced and a later modifier naming `c` is refused; **WHEN** it is called with slot 1's hero or the party, **THEN** false with `not_a_creature_bearer`. (AC-31)
- [ ] **GIVEN** No party, **WHEN** a creature bearer is added with `t` 40, given a flat +10 and removed, **THEN** all three are accepted and `stat_changed` is announced once (40 to 50); **WHEN** the same is done while Building, **THEN** the same. (AC-31; R68)
- [ ] **GIVEN** `add_creature_bearer` with a hero id, an id already in use, or a base for a stat the creature catalogue lacks, **THEN** false, one fault each, nothing made; **GIVEN** a creature stat with no base given, **THEN** its base is the row's constant (or the row's lowest when it is a `creature` base not given) and one report names it. Lead ruling needed on the last case (default as written).
- [ ] **GIVEN** the CI grep of Guideline 6, **WHEN** `add_creature_bearer(` or `remove_creature_bearer(` appears in any `src/` folder but `src/gameplay/creatures/` and `src/party/`, **THEN** the check fails (watched failing once, then restored).

---

## Implementation Notes

- Creature bearers live in the same `ModifierBook`, keyed by `BearerId`; `drop_party()` and the build never touch them (rule 12a).
- The grep goes beside the existing ban greps (`tools/ci/` or the spine check the movement and hits stories used; read `tests/run.sh` and `tools/ci/` for the house's form).
- `stat_value` and `list_stat` on a creature bearer work in every state.

---

## Out of Scope

- Creature behaviour's calls and its `move_speed` stat (creature-behaviour epic); the roster's `max_health` creature stat (roster epic); the creature receiver (roster).

---

## Files

- `src/party/heroes_and_party.gd` (`add_creature_bearer`, `remove_creature_bearer`)
- `tests/unit/party/party_creature_bearer_test.gd`
- the ban grep in the house's CI check script (`tools/ci/`)

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Edge cases: 32 creature bearers with 8 modifiers each hold (AC-27's set-up, story 023); a creature bearer at 128 modifiers refuses the next on its own, while a hero is unaffected; removing a bearer twice: the second is false with one fault.

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/party/party_creature_bearer_test.gd` passing, and the grep check watched failing once under `bash tests/run.sh`.
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/heroes-and-party/story-004-the-stat-catalogue.md`, `story-008-a-list-applied-whole-or-not-at-all.md`
- Unlocks: creature-behaviour's making story (its caller); `story-023-bounded-work-and-the-half-millisecond.md`

## Lead note (2026-12-14, from story 009)

- Story 009 tests the "removed creature bearer" listing with a creature never made. Add the made-then-removed case here.
