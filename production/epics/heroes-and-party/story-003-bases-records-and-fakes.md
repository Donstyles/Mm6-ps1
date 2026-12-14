# Story 003: The narrow bases `PartyStats`, `PartyPools` and `PartyBuildPart`, the records that cross the edge, and `FakeParty`; Hits and Movement hold `PartyStats` by its type

> **Epic**: Heroes and party
> **Status**: Complete
> **Layer**: Core (`src/party/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2 (Movement reads `party_walk_speed` through `PartyStats`)
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

ADR-0018 Key Interfaces writes Heroes and party's surface whole: `PartyStats` (queries, `apply`, the two creature-bearer calls and the nine signals of ADR-0006's catalogue), `PartyPools` (three pool commands), `PartyBuildPart` (one participant of the building step), and the records `ModifierChange`, `ChangeAnswer`, `ModifierEntry`, `StatListing`, `PoolAnswer`, `HeroRecord`. ADR-0005 Decision 3: a base is a narrow `@abstract` class with no state and no `_init` parameters. Hits and Movement are built and hold the party's stats as a bare `RefCounted` "until Heroes and party's `PartyStats` base exists" (`hits.gd`, `movement.gd`); the Hits suites use `FakePartyStats` and `QuietPartyStats`, whose doc says "when the real base exists this becomes `extends PartyStats`".

**GDD**: `design/gdd/heroes-and-party.md`, rules 2, 8, 12a, 13, 17, 19 (the surface the rules need).
**Requirement**: `TR-party-001` (the hero record), `TR-party-014` (the nine signals and their order of declaration)
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts (Decisions 2, 3; Key Interfaces; Guidelines 3, 11); ADR-0005: State and dependency injection (Decision 3, bases and adapters; the fakes table); ADR-0006: Event architecture (Decision 2; the catalogue's `PartyStats` rows)
**ADR Decision Summary**: Bases hold no state and declare every signal and method; records crossing an edge are global `class_name extends RefCounted` with typed vars, caller-owned `out` records reused, announced records made new; one fake per base in `tests/support/fakes/` (`FakeParty` for `PartyStats` and `PartyPools`, `RecordingBuildPart` for `PartyBuildPart`).
**ADR Version**: ADR-0018 2026-12-13; ADR-0005 2026-12-12; ADR-0006 2026-12-12
**ADR status check**: Accepted, all. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `@abstract` (4.5; ADR-0005 P1: a subclass missing an override is a parse error); typed `Dictionary[StringName, float]` on an abstract method (4.4; ADR-0018 P1); an untyped `Array` passed to `Array[ModifierChange]` fails only at run time (P1, P2); every override of a typed method returns explicitly (4.7, `breaking-changes.md`). No default arguments on abstract methods (ADR-0018 Engine Compatibility, Avoided).

**Control Manifest Rules (Foundation, Composition root; Events; Core, Play module contracts)**:
- Required: a base is a narrow `@abstract` class: no state, no `_init` parameters, declares its signals and all its methods; fakes live in `tests/support/fakes/`. (ADR-0005 D3)
- Required: a signal is declared on its owner's narrowest base; arguments are built-in types, global enums or global `class_name`s. (ADR-0006 D2)
- Forbidden: never an inner class for a record that crosses an edge; never untyped `Array`/`Dictionary` in a signature. (ADR-0018 Engine Compatibility)

---

## Acceptance Criteria

- [x] **GIVEN** the scripts in `src/party/`, **THEN** `PartyStats` declares exactly the nine signals of the catalogue's `PartyStats` rows with their argument names and types (`attribute_raised`, `stat_changed`, `health_changed`, `mana_changed`, `band_changed`, `hero_down`, `hero_raised`, `party_down`, `party_ready`), the enums `Band { WHOLE, HURT, GRAVE, DOWN }` and `PartyState { NO_PARTY, BUILDING, LIVE }`, and every query and command of Key Interfaces; `PartyPools` and `PartyBuildPart` declare theirs; none of the three holds a `var` or takes an `_init` parameter; and `app_wiring_catalogue_test.gd` still passes with any `UNBUILT_TYPES` entry these classes build removed.
- [x] **GIVEN** `FakeParty extends PartyStats`, **WHEN** a test sets a final value, a health, a band, a party state and a hero record, **THEN** each query answers it; **WHEN** `apply`, `change_health`, `change_mana`, `spend_mana`, `add_creature_bearer` or `remove_creature_bearer` is called, **THEN** the call and its typed arguments are recorded in order and the answer is the one the test set; and `FakeParty.pools()` is a `PartyPools` whose calls land in the same record; `RecordingBuildPart` records each `rebuild_party(store, from_save)` with an order counter shared across parts.
- [x] **GIVEN** `FakePartyStats` and `QuietPartyStats` rebased on `FakeParty`, and `Hits._init` and `Movement._init` taking `stats: PartyStats` (their `_stats` vars typed `PartyStats`), **WHEN** `bash tests/run.sh hits` and `bash tests/run.sh movement` run, **THEN** both pass with the same counts as before the change, and no file under `src/` declares a party stats parameter as bare `RefCounted`.
- [x] **GIVEN** `ModifierChange`, `ChangeAnswer`, `ModifierEntry`, `StatListing`, `PoolAnswer` and `HeroRecord`, **THEN** each is a global class with exactly Key Interfaces' typed fields and a `clear()` that resets every field (an `out` record's callee clears before filling, Guideline 4); `ChangeAnswer.failed_index` clears to -1 and `PoolAnswer.refused` to `&""`.

---

## Implementation Notes

*Derived from ADR-0018 Key Interfaces and Guidelines 3, 11; ADR-0005 Decision 3:*

- File names as the manifest's folder table: `src/party/party_stats.gd`, `party_pools.gd`, `party_build_part.gd`, and one file per record (`modifier_change.gd`, `change_answer.gd`, `modifier_entry.gd`, `stat_listing.gd`, `pool_answer.gd`, `hero_record.gd`).
- `PartyStats.is_announcing()` is ADR-0006 Decision 6's test seam.
- `PartyStats.Band` and `PartyState` values are the Key Interfaces' numbers (0 to 3, 0 to 2); `band_changed` carries them as `int`s (the catalogue's row).
- `MovementStatValues` keeps working: once Movement's `stats` is typed `PartyStats`, `MovementStatValues` must `extends PartyStats` for App's stage 9 to compile until story 021 hands the real module. Default: make it `extends PartyStats` with every other method a neutral answer and one fault, as a stand-in; story 021 removes its `stat_value` role. Lead ruling needed if the lead prefers a stand-in in `src/app/stand_ins/` instead (party-movement story 015, lead ruling 3, keeps it in Movement's folder "until Heroes and party builds `PartyStats`").
- The edit to `hits.gd` and `movement.gd` is a type annotation and a doc line only; their owners' docs already ask for it.

---

## Out of Scope

- Any behaviour behind the bases (stories 004 to 018). `HarmReceivers` exists already (`src/gameplay/hits/harm_receivers.gd`); the hero adapter is story 018.

---

## Files

- `src/party/party_stats.gd`, `party_pools.gd`, `party_build_part.gd`, `modifier_change.gd`, `change_answer.gd`, `modifier_entry.gd`, `stat_listing.gd`, `pool_answer.gd`, `hero_record.gd`
- `src/gameplay/hits/hits.gd`, `src/gameplay/movement/movement.gd`, `src/gameplay/movement/movement_stat_values.gd` (typing only)
- `tests/support/fakes/fake_party.gd`, `recording_build_part.gd`; `tests/support/fakes/fake_party_stats.gd`, `quiet_party_stats.gd` (rebased)
- `tests/unit/party/party_bases_test.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). The base test reads each script's signal and method lists (`get_script_signal_list`, `get_script_method_list`) against a table written in the test. Edge cases: a fake answering `apply` called with an `Array[ModifierChange]` built by the test's own code (Guideline 3); `clear()` on a record whose `Array` field was filled leaves it empty, not null.

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/party/party_bases_test.gd` passing, and the full `hits` and `movement` suites passing unchanged under `bash tests/run.sh`.
**Status**: [x] Created and passing: `tests/unit/party/party_bases_test.gd` (31 tests, `bash tests/run.sh party_bases`, exit 0); `bash tests/run.sh hits` 359 of 359 in 44 suites and `bash tests/run.sh movement` 250 of 250 in 20 suites, the same counts as before the change

---

## Dependencies

- Depends on: None in this epic (`BearerId` in `src/core/ids/` is built)
- Unlocks: every later story of this epic

---

## Completion Notes (2026-12-14, Complete)

- Built: `src/party/party_stats.gd` (`@abstract PartyStats`: the nine signals in rule 19's order with the catalogue's argument names and types, `Band`, `PartyState`, the fourteen queries and commands of Key Interfaces), `party_pools.gd` (three commands), `party_build_part.gd` (`rebuild_party`), and one file per record (`modifier_change.gd` with `Op` and `Kind`, `change_answer.gd`, `modifier_entry.gd`, `stat_listing.gd`, `pool_answer.gd`, `hero_record.gd`), each with Key Interfaces' typed fields and a `clear()`. A new record starts cleared (`ChangeAnswer.failed_index` -1). `StatListing.clear()` empties `entries` in place.
- Fakes: `FakeParty extends PartyStats` (setters for every query; `calls` records `apply`, `change_health`, `change_mana`, `spend_mana`, `add_creature_bearer`, `remove_creature_bearer` in order, `apply`'s list and the bases kept as typed copies; answers set by `set_apply_answer`, `set_pool_answer` and three answer vars; `pools()` hands an inner-class `PartyPools` that forwards to the fake, made new each call so the two never hold each other). `RecordingBuildPart` records `[order, store, from_save]` with the order taken from a journal shared across parts, and calls `on_rebuild` when set. `FakePartyStats` now `extends FakeParty` (its own `party_down` signal and finals table removed: the base declares the signal and `FakeParty.set_stat` keeps the finals; it still counts `stat_reads`, `go_down` and reads `health_source`); `QuietPartyStats` extends it unchanged but for its doc.
- Hits and Movement: `_init(... stats: PartyStats ...)` and `_stats: PartyStats`, a type annotation and a doc line each. No file under `src/` declares a party stats parameter or field as `RefCounted` (grep). `MovementStatValues` now `extends PartyStats` (the story's default): `stat_value` and `base_of` as before; every other method answers 0, false, `WHOLE` or `NO_PARTY`, clears its `out`, and logs one fault a call. App's stage 9 compiles unchanged (`bash tests/run.sh app` 166 of 166).
- `WiringCatalogue.UNBUILT_TYPES` was already empty, so no entry was removed; `app_wiring_catalogue_test.gd` passes.
- Seen failing: before the retyping, `test_hits_and_movement_take_and_keep_their_stats_as_party_stats` (`line 594: expected "PartyStats", got "RefCounted"`, and 595 to 597), `test_the_hits_fakes_are_fake_parties` (lines 604, 605) and `test_movement_stat_values_stands_in_...` (line 611); before the bases existed, the suite did not load. Deliberate breaks, each restored from a copy:
  - `ChangeAnswer.clear()` set `failed_index = 0`: `test_change_answer_clear_sets_failed_index_to_minus_one` (`line 300: expected -1, got 0`) and `test_fake_party_apply_accepts_by_default`.
  - `FakeParty.apply` recorded the caller's list, not a copy: `test_fake_party_records_apply_with_the_callers_typed_list_and_answers_as_set` (`line 481: the record keeps the call as made, not the caller's reused list expected 2, got 0`).
  - `hero_down` and `hero_raised` swapped in `party_stats.gd`: `test_party_stats_declares_the_nine_signals_in_rule_19_order_...` and `test_fake_party_signals_are_the_bases_...`.
- Lead ruling needed:
  1. `MovementStatValues` stays in Movement's folder as the stand-in (`extends PartyStats`, neutral answers and one fault a call) until story 021, the story's default. A stand-in in `src/app/stand_ins/` instead would be App's change.
  2. The fake's adapter is `FakeParty.pools()` as this story names it; the concrete module's is `party_pools()` (ADR-0018 Decision 3). Callers hold a `PartyPools`, so the names never meet.
  3. `tests/unit/app/app_narrow_bases_test.gd` could add `FakeParty.new()` (`PartyStats`), `FakeParty.new().pools()` (`PartyPools`) and `RecordingBuildPart.new(&"w", _witness_journal)` (`PartyBuildPart`) to `_base_witnesses()`. Not done here (that file is App's); `party_bases_test.gd` checks the same three things for the three bases.

## Lead rulings (2026-12-14, after build)

1. `MovementStatValues` stays in Movement's folder as the `PartyStats` stand-in (neutral answers, one fault per call) until story 021. Confirmed.
2. The fake's adapter is `FakeParty.pools()` and the module's is `party_pools()`; callers hold a `PartyPools`. Accepted.
3. The three witnesses (`FakeParty`, its `pools()`, `RecordingBuildPart`) are added to `app_narrow_bases_test.gd` by the lead; 6 passed.

Status: Complete.
