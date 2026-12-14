# Story 018: `hero_receivers()` answers Hits for heroes (side, harmable while Standing, no immunity, Fortune edge, harm as `change_health`), `party_pools()` is the `PartyPools` adapter, and the `change_health(` ban grep holds

> **Epic**: Heroes and party
> **Status**: Complete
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

- [x] **GIVEN** the first party Live and `hero_receivers()`, **THEN** for `BearerId.hero(1)`: `side_of` is `&"party"`, `can_be_harmed` true while Standing and false when Down, `is_untouchable` false, `is_immune_to_harm` false for every kind, `fortune_edge` equals `edge_of(1, &"fortune")` (Corm's Fortune 12 gives 0; with a flat +2, 1).
- [x] **GIVEN** the same, **WHEN** `take_harm(hero(1), 14, &"blow", taken)` is called on Corm at 92, **THEN** health is 78 and `taken` reports 14 applied and not went down; **WHEN** harm of 200 follows, **THEN** `taken` reports 78 applied and went down, and `hero_down` was announced; **WHEN** harm reaches a Down hero, **THEN** 0 applied.
- [x] **GIVEN** `hero_receivers()` asked about a creature or the party bearer, **THEN** one fault and the neutral answer (`&""`, false, 0, nothing taken).
- [x] **GIVEN** `party_pools()` called twice, **THEN** the same adapter both times, holding only Callables (no var of type `HeroesAndParty`); its three calls reach H&P's commands.
- [x] **GIVEN** the CI grep of Guideline 5, **WHEN** `change_health(` appears in a `src/` folder other than `src/gameplay/hits/`, `src/gameplay/hero_actions/` and `src/party/`, **THEN** the check fails (watched failing once, then restored).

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
**Status**: [x] Created and passing (`party_receivers_test.gd` 13 tests; the grep watched failing twice in `party_call_check_test.gd`)

---

## Dependencies

- Depends on: `production/epics/heroes-and-party/story-011-pools-change-and-spend.md`, `story-012-standing-down-and-bands.md`, `story-010-natural-values-rise-and-edge.md` (`edge_of`)
- Unlocks: `story-021-app-builds-heroes-and-party.md` (the router line, when the roster exists)

## Lead note (2026-12-14, from story 015)

- The hero receiver sends every bearer through `PartyRules.hero_call_refusal` (story 015 ruling 2).
- Add Guideline 5's `change_health(` check to `tools/ci/party_call_check.sh` (made in story 015).

## Builder notes (2026-12-14, gameplay-programmer)

Built: `src/party/hero_receivers_adapter.gd` (`HeroReceiversAdapter extends HarmReceivers`: three Callables, to the module's private `_change_health`, its new private `_harmable(slot)` and its public `edge_of`, plus the logger; no module reference); `HeroesAndParty.hero_receivers()` (made once in `_init`, beside `party_pools()`). `tools/ci/party_call_check.sh` gains Guideline 5's check: `change_health(` in any `src/` file outside `src/gameplay/hits/`, `src/gameplay/hero_actions/` and `src/party/` fails, a `func` line declaring it passes (as the creature-bearer check). New suite `tests/unit/party/party_receivers_test.gd` (13); `tests/integration/party/party_call_check_test.gd` gains two tests (6 in all).

Lead notes closed: every bearer goes through `PartyRules.hero_call_refusal` (a creature's fault names `creature_bearer`, the party's and null's `unknown_bearer`); the `change_health(` check is in `party_call_check.sh`, which `spine_check.sh` already runs.

Decisions made under the owner's standing approval (each may be struck):

1. **`HarmTaken.taken` is positive**: the health really taken, `-PoolAnswer.applied` (Hits' `harm_taken.gd`: "The health really taken: less than asked when the receiver had less"). `went_down` is the pool answer's.
2. **A negative amount** (which would heal through `change_health(slot, -amount)`) is refused in the adapter with one fault and nothing taken: Guideline 5 makes Hits the only negative caller, so a heal must not arrive through the harm door. An amount of 0 goes to `change_health` and is refused there (`zero_amount`, no fault), nothing taken, as the QA edge case says.
3. **`can_be_harmed`** is Standing in a Live party (`_harmable`): false while Building (pools unset, `change_health` refused), false with one fault in No party (no hero, `_hero_ok`, as every hero query).
4. **Neutral answers for a non-hero**: every one of the six calls logs one fault naming the call, the bearer and the word, and answers `&""`, false, false, false, 0, or `out` cleared. `is_untouchable` and `is_immune_to_harm` answer false for heroes without asking the module.
5. **Once the module is freed** every call that needs it is one fault ("Heroes and party was freed") and the neutral answer, as story 011's pools adapter does; tested, which also shows the adapter does not keep the module alive.
6. **"Holding only Callables"** is tested by reading each adapter's script variables: every one is a `Callable`, the `Log`, or a `StringName` (none today); a planted `RefCounted` var is caught.
7. No text rows (faults only). The router line in App (`Receivers.new(heroes.hero_receivers(), roster.creature_receivers(), logger)`) waits on the roster (story 021); no App change.

Deliberate breaks (each seen failing, then restored from a copy): a Down hero still harmable (1 fails); the edge read from Grit instead of Fortune (1 fails); `taken` given as the applied (negative) amount (1 fails); no `hero_call_refusal` (2 fail); a new adapter made on every call (1 fails); an object var planted in the adapter (1 fails); the `change_health(` check left out of the script (1 fails: the grep watched failing); the check excluding all of `src/gameplay/` (1 fails).

Test runs (2026-12-14): `bash tests/run.sh party` 391 passed, 0 failed, 24 suites; `movement` 251 passed; `hits` 359 passed; `app` 211 passed; `spine` 30 passed; `bash tools/ci/spine_check.sh .` exit 0. `godot --headless --path . --import --quit` run for the new `class_name` (`HeroReceiversAdapter`) and the suites' `.uid` files; `.uid` files kept.

Lead ruling needed: none blocking. Decision 2 (a negative `take_harm` amount refused in the adapter) is offered for confirmation.

## Lead rulings (2026-12-14, after build)

1. The builder's decisions are accepted as recorded in Builder notes. (016) `restore_hero` takes a slot, so a creature is refused `bad_slot` and the `hero_call_refusal` routing lives in story 018's receiver. (018) A negative `take_harm` amount is refused in the adapter with one fault.
2. (017) Story 019 or 020 changes the build-parts test's null-store assertion once `register_fields` sets the store.

Status: Complete.
