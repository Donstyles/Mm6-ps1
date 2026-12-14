# Story 011: Pools: `change_health` and `change_mana` apply formula 6 and answer the applied amount, `spend_mana` takes all or nothing, and every bad amount is refused

> **Epic**: Heroes and party
> **Status**: Complete
> **Layer**: Core (`src/party/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (built by the gameplay-programmer)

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

- [x] **GIVEN** a hero with health 30 of 108, **WHEN** health is changed by 100, **THEN** `applied` is 78, health is 108, `went_down` is false and `health_changed` (30, 108, 78, reason) is announced once (then `band_changed`, story 012); **WHEN** it is changed by 5 more, **THEN** `applied` is 0 and nothing is announced; **WHEN** the amount is 0, **THEN** the call is refused (`zero_amount`) and nothing changes. (AC-09)
- [x] **GIVEN** a Standing hero with 20 mana, **WHEN** 21 is spent, **THEN** the answer is false and mana is 20; **WHEN** 20 is spent, **THEN** true and mana is 0 with `mana_changed` (20, 0, -20, reason) announced; **WHEN** 0 is spent, **THEN** true and nothing is announced; **WHEN** -1 is spent, **THEN** false and mana unchanged. (AC-10)
- [x] **GIVEN** a Down hero with 20 mana, **WHEN** 1 is spent, **THEN** false; **GIVEN** a Down Scrivener with 20 of 66 mana, **WHEN** mana is changed by 10, **THEN** mana is 30, `mana_changed` is announced, and the hero is still Down. (AC-10, AC-30)
- [x] **GIVEN** a hero with a mana limit of 0, **WHEN** mana is changed by 5, **THEN** `applied` is 0 and nothing is announced; **GIVEN** a `PoolAnswer` filled by an earlier refusal, **WHEN** it is reused for an accepted change, **THEN** `refused` is `&""`.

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
**Status**: [x] `tests/unit/party/party_pools_test.gd`, 22 tests, passing (`bash tests/run.sh party_pools`, exit 0). `bash tests/run.sh party` 241 of 241, `movement` 251 of 251, `hits` 359 of 359, `app` 180 of 180, each exit 0; `bash tools/ci/spine_check.sh .` exit 0. Seen failing before the code existed: the suite ran with script errors (`party_pools` not on the module; run exit 3). Deliberate breaks, each restored from a copy:
  - `_change_health` set `applied` to the amount instead of formula 6 (AC-09): `test_health_30_of_108_healed_by_100_...` (`applied expected 78, got 100`), `test_a_heal_on_full_health_applies_0_...` and `test_an_answer_that_went_down_is_cleared_when_reused`.
  - `PartyRules.can_spend` read `cost < mana` (AC-10, all or nothing): `test_spending_exactly_the_mana_...` (`20 of 20 taken`) and `test_spending_the_whole_pool_on_a_hero_with_1_health_is_accepted`.
  - `can_spend` without `health > 0` (AC-10 Down half): `test_a_down_hero_cannot_spend_mana` (`expected 20, got 19`).
  - `_change_health` without `out.clear()` (the reused answer): first survived every test, since each field happened to be rewritten; `test_an_answer_that_went_down_reused_for_harm_on_the_down_hero_or_a_refusal_is_cleared` was added and failed (`applied expected 0, got 7`), then passed restored.

---

## Builder notes (2026-12-14, gameplay-programmer)

Built: `src/party/party_pools_adapter.gd` (`PartyPoolsAdapter extends PartyPools`: three Callables and the logger, no module reference); `HeroesAndParty.party_pools()` (the adapter, made once in `_init`) and the private commands `_change_health`, `_change_mana`, `_spend_mana` with `_pool_refusal`; `PartyRules.ZERO_AMOUNT` and `PartyRules.can_spend(health, mana, cost)` (pure); `HeroesAndParty.BUILDING`.

Decisions made under the owner's standing approval (each may be struck):

1. Refusal order for the three commands: `announcing` (one fault naming Heroes and party and the command, ADR-0006 D6), `bad_slot` for a slot outside 0 to 3 (one fault, as the queries), `no_party`, `building`, then `zero_amount`. Only the first two are faults; the others are the answer alone (as story 006 decision 6: the caller turns them into its own answer). Story 017 keeps its own `no_party`/`building` tests; one `no_party` test is here because the guard had to exist.
2. `spend_mana` answers only a bool (the base's shape), so its refusals carry no word. A cost of 0 on a Standing hero is true and silent; on a Down hero it is false (rule 9: "spend mana" is refused for a Down hero; rule 8's "always yes" names a standing hero).
3. An applied amount of 0 (full pool healed, a mana limit of 0, harm to a Down hero) is accepted (`refused` empty), changes nothing and announces nothing (rule 19).
4. The burst in this story is `health_changed` or `mana_changed` alone, inside `_announcing`; story 012 adds `band_changed`, `hero_down` and `hero_raised` to the health burst.
5. The adapter, once the module is freed, answers `refused` `no_party` (or false) with one fault "... was freed" (as Game flow's `_Quit`); tested, which also proves the adapter does not keep the module alive.
6. `went_down` is set only on a health change that applies something (Standing before, 0 after); every field of `out` is cleared first (tested with a reused answer).
7. `apply` refuses while announcing with `announcing` but, unlike the pool commands, logs no fault (story 006's behaviour, left as built). ADR-0006 D6 asks one fault for every command; noted for story 008, which rewrites `apply`'s list path.

Lead ruling needed: none blocking. Decision 7 is a small mismatch with ADR-0006 D6 for story 008 to close.

---

## Dependencies

- Depends on: `production/epics/heroes-and-party/story-005-the-first-party-built-from-new.md`, `story-002-party-formulas.md`
- Unlocks: `story-012-standing-down-and-bands.md`, `story-016-restore-hero-and-restore-party.md`, `story-018-hero-receivers-and-the-pools-adapter.md`

## Lead rulings (2026-12-14, after build)

1. The builder's decisions are accepted as recorded in Builder notes.
2. Story 008 closes two gaps: `apply` refused with `announcing` logs one fault (ADR-0006 D6), and the band-after-a-limit-cut half is tested once pools are cut.

Status: Complete.
