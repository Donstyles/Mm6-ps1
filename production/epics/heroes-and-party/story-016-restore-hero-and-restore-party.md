# Story 016: `restore_hero` and `restore_party` fill pools to their limits, raising a Down hero, announce only what changed, and take away no modifier

> **Epic**: Heroes and party
> **Status**: Ready
> **Layer**: Core (`src/party/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Rule 21: "Restore hero" fills one hero's health and mana to their limits, which also raises a Down hero; "restore party" does it for all four. They exist for system 15 (rest and return); they take away no modifier. Game flow's "Try again" does not call them (ruling R69; it rebuilds the party, story 022). ADR-0018 Decision 3: both stay on the concrete `HeroesAndParty` until 15 is designed.

**GDD**: `design/gdd/heroes-and-party.md`, rule 21; Edge Cases ("restore hero" on a full Standing hero); AC-24.
**Requirement**: `TR-party-005` (pools written only here)
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts (Decision 3; Key Interfaces `restore_hero`, `restore_party`)
**ADR Decision Summary**: Two concrete commands for system 15, each a pool change per pool, announced in rule 19's order.
**ADR Version**: ADR-0018 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic level)
**Engine Notes**: none.

**Control Manifest Rules (Core, Heroes and party)**:
- Required: an owner makes its state final, sets `_announcing`, emits the burst. (ADR-0006 D6)

---

## Acceptance Criteria

- [ ] **GIVEN** the first party with slot 1 Down, slot 2 at 46 of 92 health (Hurt), slot 3 full, slot 4 full health with 10 of 66 mana, and three modifiers on each, **WHEN** `restore_party(&"rest")` is called, **THEN** every pool is at its limit and the announcements are exactly: slot 1 `health_changed` (0 to 108), `band_changed` (Down to Whole), `hero_raised`; slot 2 `health_changed` (46 to 92), `band_changed` (Hurt to Whole); slot 4 `mana_changed` (10 to 66); nothing for slot 3; every modifier remains. (AC-24)
- [ ] **GIVEN** a Standing hero with full pools, **WHEN** `restore_hero` is called, **THEN** nothing changes and nothing is announced. (Edge Cases)
- [ ] **GIVEN** No party or Building, **WHEN** either is called, **THEN** it is refused with one fault (States table); **GIVEN** slot 4 or a creature id's slot, **THEN** refused.
- [ ] **GIVEN** the party down (story 013's mark Down), **WHEN** `restore_party` raises heroes, **THEN** the mark is Up and no `party_down` follows at F5.

---

## Implementation Notes

- One burst per hero, in slot order, each in rule 19's order (health, mana, band, raised). Lead ruling needed: rule 19 orders "health or mana changed"; when one restore changes both, the order between them. Default: health then mana, then band, then raised.

---

## Out of Scope

- System 15's rest and return (not designed); "Try again" (story 022).

---

## Files

- `src/party/heroes_and_party.gd` (`restore_hero`, `restore_party`)
- `tests/unit/party/party_restore_test.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Edge cases: a hero with a mana limit of 0 announces no mana change; restore during an announcement is refused (re-entry).

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/party/party_restore_test.gd`, must exist and pass under `bash tests/run.sh`.
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/heroes-and-party/story-012-standing-down-and-bands.md`, `story-013-party-down-at-the-end-of-the-frame.md`
- Unlocks: None in this epic (system 15 when designed)

## Lead note (2026-12-14, from stories 013 and 015)

- Send every bearer through `PartyRules.hero_call_refusal` (story 015 ruling 2).
- A restore that raises a hero clears the party-down mark by going through the same raise path as `_change_health`.
