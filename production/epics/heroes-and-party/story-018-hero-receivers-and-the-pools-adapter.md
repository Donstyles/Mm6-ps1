# Story 018: `hero_receivers()` answers Hits for heroes (side, harmable while Standing, no immunity, Fortune edge, harm as `change_health`), `party_pools()` is the `PartyPools` adapter, and the `change_health(` ban grep holds

> **Epic**: Heroes and party
> **Status**: Ready
> **Layer**: Core (`src/party/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

ADR-0018 Decision 4: Hits harms through one base, `HarmReceivers` (built in `src/gameplay/hits/harm_receivers.gd`), every method taking a `BearerId`. Heroes are answered by `HeroesAndParty.hero_receivers()`, an adapter: side `party`; can be harmed while Standing; untouchable false; immune to no kind of harm (Hits rule 2); Fortune edge from final Fortune (formula 2); `take_harm` is `change_health(slot, -amount, reason, out)`. App's `Receivers` router (built in `src/gameplay/hits/receivers.gd`) sends hero calls here. Guideline 5: Hits is the only caller of `change_health` with a negative amount; a CI grep keeps `change_health(` out of every folder but `hits/`, `hero_actions/` and the hero receiver adapter.

**GDD**: `design/gdd/heroes-and-party.md`, rules 8, 9 (who can be harmed); Interactions table rows 9 (Hits) and 8 (Hero actions).
**Requirement**: `TR-party-005` (only this system writes a pool); serves `TR-hits-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts (Decision 4; Guideline 5; Key Interfaces `hero_receivers`, `party_pools`); ADR-0005: State and dependency injection (Decision 3: an adapter holds Callables, never its owner)
**ADR Decision Summary**: Two adapters over H&P's private commands; no adapter holds the module.
**ADR Version**: ADR-0018 2026-12-13; ADR-0005 2026-12-12
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `HarmTaken` (built, `src/gameplay/hits/harm_taken.gd`) is filled from the `PoolAnswer`; overrides return explicitly (4.7).

**Control Manifest Rules (Foundation, Composition root; Core, Heroes and party)**:
- Required: an adapter holds Callables, never its owner. (ADR-0005 D3)
- Forbidden: never `change_health(` outside `hits/`, `hero_actions/` and the hero receiver adapter; only Hits passes a negative amount. (ADR-0018 G5)

---

## Acceptance Criteria

- [ ] **GIVEN** the first party Live and `hero_receivers()`, **THEN** for `BearerId.hero(1)`: `side_of` is `&"party"`, `can_be_harmed` true while Standing and false when Down, `is_untouchable` false, `is_immune_to_harm` false for every kind, `fortune_edge` equals `edge_of(1, &"fortune")` (Corm's Fortune 12 gives 0; with a flat +2, 1).
- [ ] **GIVEN** the same, **WHEN** `take_harm(hero(1), 14, &"blow", taken)` is called on Corm at 92, **THEN** health is 78 and `taken` reports 14 applied and not went down; **WHEN** harm of 200 follows, **THEN** `taken` reports 78 applied and went down, and `hero_down` was announced; **WHEN** harm reaches a Down hero, **THEN** 0 applied.
- [ ] **GIVEN** `hero_receivers()` asked about a creature or the party bearer, **THEN** one fault and the neutral answer (`&""`, false, 0, nothing taken).
- [ ] **GIVEN** `party_pools()` called twice, **THEN** the same adapter both times, holding only Callables (no var of type `HeroesAndParty`); its three calls reach H&P's commands.
- [ ] **GIVEN** the CI grep of Guideline 5, **WHEN** `change_health(` appears in a `src/` folder other than `src/gameplay/hits/`, `src/gameplay/hero_actions/` and `src/party/`, **THEN** the check fails (watched failing once, then restored).

---

## Implementation Notes

- `src/party/hero_receivers_adapter.gd` (`extends HarmReceivers`) and `src/party/party_pools_adapter.gd` (story 011 may have made it).
- `HarmTaken`'s fields: read the built class; map `applied` as a positive amount taken if that is its convention (check `hits.gd`'s use).
- App's router line (`Receivers.new(heroes.hero_receivers(), roster.creature_receivers(), logger)`) waits on the roster (story 021 notes it).

---

## Out of Scope

- The router and Hits (built); creature receivers (roster epic).

---

## Files

- `src/party/hero_receivers_adapter.gd`, `src/party/heroes_and_party.gd` (`hero_receivers`)
- `tests/unit/party/party_receivers_test.gd`
- the ban grep in the house's CI check script (`tools/ci/`)

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Edge cases: `take_harm` with amount 0 is refused by `change_health` (zero amount) and `taken` says nothing applied; Hits' own `hits_receivers_test.gd` keeps using `RecordingReceivers` and is not changed.

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/party/party_receivers_test.gd` passing, and the grep watched failing once.
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/heroes-and-party/story-011-pools-change-and-spend.md`, `story-012-standing-down-and-bands.md`, `story-010-natural-values-rise-and-edge.md` (`edge_of`)
- Unlocks: `story-021-app-builds-heroes-and-party.md` (the router line, when the roster exists)

## Lead note (2026-12-14, from story 015)

- The hero receiver sends every bearer through `PartyRules.hero_call_refusal` (story 015 ruling 2).
- Add Guideline 5's `change_health(` check to `tools/ci/party_call_check.sh` (made in story 015).
