# Story 011: Pools: `change_health` and `change_mana` apply formula 6 and answer the applied amount, `spend_mana` takes all or nothing, and every bad amount is refused

> **Epic**: Heroes and party
> **Status**: Ready
> **Layer**: Core (`src/party/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Rules 7 and 8: a hero has two whole-number pools; only this system writes a pool; others go through three calls. "Change health" and "change mana" (hero, amount, reason): a whole non-zero amount, held between 0 and the limit, answering the amount really applied (formula 6); "change health" also answers `went_down`. "Spend mana" (hero, cost): a whole cost of 0 or more; taken only if the hero is Standing and has enough; no part payment. ADR-0018 Decision 3 item 2: the two change calls fill a caller-owned `PoolAnswer` (`applied`, `went_down`, `refused`); `party_pools()` is the `PartyPools` adapter (Callables only, story 018 hands it out).

**GDD**: `design/gdd/heroes-and-party.md`, rules 7, 8; Formula 6; Edge Cases "Health, mana and falling" (spend refusals; a negative cost never adds mana); AC-09, AC-10, AC-30.
**Requirement**: `TR-party-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts (Decision 3 item 2; Key Interfaces `PartyPools`, `PoolAnswer`); ADR-0005: State and dependency injection (Decision 5, one owner per state)
**ADR Decision Summary**: Pools are written only by H&P through `PartyPools`; amounts arrive whole; refusals carry a reason in `PoolAnswer.refused`.
**ADR Version**: ADR-0018 2026-12-13; ADR-0005 2026-12-12
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic level)
**Engine Notes**: `amount: int` in the base, so the GDD's "2.5 refused" is a caller-side type matter (see story 010's note); the refusal of 0 and, for spend, of a negative cost are this story's.

**Control Manifest Rules (Core, Heroes and party)**:
- Forbidden: never `change_health(` outside `hits/`, `hero_actions/` and the hero receiver adapter; only Hits passes a negative amount. (ADR-0018 G5; the CI grep is story 018's)
- Required: callers own `out` records; the callee clears before filling. (ADR-0018 G4)

---

## Acceptance Criteria

- [ ] **GIVEN** a hero with health 30 of 108, **WHEN** health is changed by 100, **THEN** `applied` is 78, health is 108, `went_down` is false and `health_changed` (30, 108, 78, reason) is announced once (then `band_changed`, story 012); **WHEN** it is changed by 5 more, **THEN** `applied` is 0 and nothing is announced; **WHEN** the amount is 0, **THEN** the call is refused (`zero_amount`) and nothing changes. (AC-09)
- [ ] **GIVEN** a Standing hero with 20 mana, **WHEN** 21 is spent, **THEN** the answer is false and mana is 20; **WHEN** 20 is spent, **THEN** true and mana is 0 with `mana_changed` (20, 0, -20, reason) announced; **WHEN** 0 is spent, **THEN** true and nothing is announced; **WHEN** -1 is spent, **THEN** false and mana unchanged. (AC-10)
- [ ] **GIVEN** a Down hero with 20 mana, **WHEN** 1 is spent, **THEN** false; **GIVEN** a Down Scrivener with 20 of 66 mana, **WHEN** mana is changed by 10, **THEN** mana is 30, `mana_changed` is announced, and the hero is still Down. (AC-10, AC-30)
- [ ] **GIVEN** a hero with a mana limit of 0, **WHEN** mana is changed by 5, **THEN** `applied` is 0 and nothing is announced; **GIVEN** a `PoolAnswer` filled by an earlier refusal, **WHEN** it is reused for an accepted change, **THEN** `refused` is `&""`.

---

## Implementation Notes

- `change_health`, `change_mana`, `spend_mana` live on `HeroesAndParty` as private methods; `party_pools()` returns an adapter holding their Callables (ADR-0005 D3), made once.
- The burst for one change follows rule 19: `health_changed`/`mana_changed`, then `band_changed`, then `hero_down`/`hero_raised` (story 012 adds the last two parts).
- `spend_mana`'s reason is passed on in `mana_changed` (ADR-0018 Consequences: `PartyPools` keeps a reason on `spend_mana`).
- No-party and Building refusals are story 017's; creature-bearer refusals are story 015's (pools take a slot, so a creature is refused at the hero receiver and the router, not here).

---

## Out of Scope

- Down, raised and bands (story 012); party down (story 013); the hero receiver (story 018).

---

## Files

- `src/party/heroes_and_party.gd` (pool commands, `party_pools()`), `src/party/party_pools_adapter.gd`
- `tests/unit/party/party_pools_test.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Unit tests through `PartyRig` and through `party_pools()` (Guideline 9: callers run through the base). Edge cases: an amount of -999,999 on full health applies exactly -health; +999,999 applies exactly limit minus health; spending exactly the pool on a hero with 1 health is accepted.

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/party/party_pools_test.gd`, must exist and pass under `bash tests/run.sh`.
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/heroes-and-party/story-005-the-first-party-built-from-new.md`, `story-002-party-formulas.md`
- Unlocks: `story-012-standing-down-and-bands.md`, `story-016-restore-hero-and-restore-party.md`, `story-018-hero-receivers-and-the-pools-adapter.md`
