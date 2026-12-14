# Story 005: The first party built from new: `build_task(false)` takes No party to Building to Live, fills four hero records from `party_first_party.json`, works out every final value, fills the pools and announces only `party_ready`

> **Epic**: Heroes and party
> **Status**: Complete
> **Layer**: Core (`src/party/`)
> **Type**: Logic
> **Estimate**: L
> **Milestone**: 3 (The fight)
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Rules 1, 2, 20 and 22: a party is made in a building step; from the moment it exists it has exactly four heroes in slots 1 to 4 in the data's order, never replaced; a hero is the record of rule 2 and nothing more (slot, name, calling, portrait set, voice set, seven natural attributes, health, mana). While building nothing is announced about the heroes or the party; when building ends every final value is worked out, each pool is held to its limit once, a pool never set is filled, and `party_ready` is announced. ADR-0018 Decision 9: the building step is one task, `PartyBuildTask` (task id `&"build_party"`), made by `HeroesAndParty.build_task(from_save)`, a `LoadingTask` (ADR-0004) run a bounded slice a frame; step 1 is H&P's (No party, then Building, records), step 2 runs the bound `PartyBuildPart`s (story 017), step 3 is H&P's (finals, pools, Live, `party_ready`).

**GDD**: `design/gdd/heroes-and-party.md`, rules 1, 2, 7, 20, 22; States and Transitions (the party); Edge Cases "The party and its records" (a slot other than 1 to 4; a new party's bad name; building begun while Live); AC-01, AC-02 (name half), AC-07 and AC-08 (the starting limits), AC-25, AC-22 (last clause).
**Requirement**: `TR-party-001` (new-game half), `TR-party-015` (new-game half)
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts (Decision 9, the building step; Key Interfaces `build_task`, `hero_of`, `party_state`); ADR-0005: State and dependency injection (Decision 5: new game, load and "Try again" each end in a building step whose last announcement is `party_ready`); ADR-0004: Frame order, modes and clocks (`LoadingTask`, a bounded slice a frame)
**ADR Decision Summary**: One task builds the party in a fixed order; H&P is refilled in place, never replaced; `party_ready` is the last thing the building announces.
**ADR Version**: ADR-0018 2026-12-13; ADR-0005 2026-12-12; ADR-0004 2026-12-12
**ADR status check**: Accepted, all. Ready. The save half (`from_save` true) is story 020.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `LoadingTask` is ADR-0004's base, built (`src/core/frame/` or `src/flow/`: read its file for `begin`, `run_slice`, `failure_text_key`); every override returns explicitly (4.7).

**Control Manifest Rules (Core, Heroes and party; Foundation, Composition root)**:
- Required: one owner per piece of state; injected objects are refilled in place, never replaced. (ADR-0005 D5)
- Required: an owner makes its state final, sets `_announcing`, emits the burst, and refuses every command while announcing. (ADR-0006 D6)
- Forbidden: a gameplay value as a `const`. (ADR-0005 D1)

---

## Acceptance Criteria

- [x] **GIVEN** a new `HeroesAndParty` (No party) with the shipped data's rows, **WHEN** `build_task(false)` is run slice by slice to `DONE`, **THEN** `party_state()` went NO_PARTY, BUILDING, LIVE in that order; `hero_of` for slots 0 to 3 gives Aldith (Warden), Corm (Hewer), Wenna (Outrider), Tobin (Scrivener) with their portrait and voice sets; health is 108, 92, 63, 36 and mana 0, 0, 0, 66; and `party_ready` is the first and only announcement. (AC-01, AC-25, AC-07, AC-08 starting halves)
- [x] **GIVEN** one test first party per calling at its starting spread, **WHEN** it is built, **THEN** the health limits are 108, 92, 63, 64, 60, 36 and the mana limits 0, 0, 0, 19, 44, 66, and each pool equals its limit. (AC-07, AC-08)
- [x] **GIVEN** a Live party, **WHEN** any query or command names slot -1 or slot 4 (the GDD's slots 0 and 5; slots are 0 to 3 in code, ADR-0006 Decision 2), **THEN** it is refused with the neutral answer and one fault; **WHEN** `build_task` is asked, **THEN** it is refused (null and one fault: the party must be dropped first). (AC-01, AC-22 last clause)
- [x] **GIVEN** a new party whose second hero has a 15-character name, or an empty name, **WHEN** it is built, **THEN** the task ends `FAILED` with a failure text key naming the name rule, the report names slot 2, the state is NO_PARTY and nothing is announced. (AC-02 second half)
- [x] **GIVEN** a Live party, **WHEN** 100 pool changes, 20 modifiers and 5 raises are applied to each hero (once stories 006, 010 and 011 exist; until then the records are read before and after `drop_party()`), **THEN** each hero's slot, name, calling, portrait set and voice set are what they were. (AC-02 first half)

---

## Implementation Notes

*Derived from ADR-0018 Decision 9 and ADR-0005 Decision 5:*

- `PartyBuildTask` (`src/party/party_build_task.gd`, `extends LoadingTask`): slice 1 = step 1 (records); then one slice per bound part (story 017); last slice = step 3. With no parts bound, three slices or fewer.
- `drop_party()`: Live to No party (the title, or before "Try again" and a load rebuild; States table "Left for: No party"). It keeps creature bearers (rule 12a) and drops the heroes, the party's modifiers and the hero modifiers. Announces nothing. Who calls it: the task itself at its step 1 when the state is Live is refused (above), so the leave path calls it. Lead ruling needed: which task calls `drop_party` on "Try again" and on a load during play. Default: a small `PartyDropTask` (`&"drop_party"`) made by `HeroesAndParty.drop_task()`, placed by App before `build_party` in the "Try again" and load task lists (story 022).
- Records live in the store (`HeroesTable` in `src/party/heroes_table.gd`, or fields of `ModifierBook`: one store per module, ADR-0018 D1). Natural values are held per slot; finals are the book's (story 004).
- Pools: during Building no pool is cut and no pool change is accepted (story 017 has the refusals); at step 3 an unset pool is filled to its limit.
- `party_ready` is emitted in step 3's burst; the task's slice runs in F0 (ADR-0004), so `party_ready` is an F0 announcement (catalogue row `f0_modes`).

---

## Out of Scope

- Build parts and their order, and the Building-state refusals (story 017); a build from a save (story 020); placing the task in App's task lists (story 022).

---

## Files

- `src/party/heroes_and_party.gd` (`build_task`, `drop_task`, `hero_of`, `party_state`, `health_of`, `mana_of`), `src/party/party_build_task.gd`, `src/party/party_drop_task.gd`, `src/party/heroes_table.gd`, `src/party/party_rules.gd` (first entries: `check_new_hero`)
- `tests/support/factories/party_rig.gd` (`PartyRig`: a `HeroesAndParty` over factory data, a `RecordingLogSink`, a real `Deferrer`, a signal recorder, `build_live()`)
- `tests/unit/party/party_build_new_test.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Every criterion is a unit test through `PartyRig`. Edge cases: two heroes with the same name and four of one calling are accepted (Edge Cases); `run_slice` after `DONE` changes nothing; a name of exactly 14 characters passes.

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/party/party_build_new_test.gd`, must exist and pass under `bash tests/run.sh`.
**Status**: [x] `tests/unit/party/party_build_new_test.gd`, 32 tests, passing (`bash tests/run.sh party_build_new`, exit 0). `bash tests/run.sh party` 168 of 168, `movement` 251 of 251, `hits` 359 of 359, `app` 166 of 166, each exit 0; `tools/ci/spine_check.sh .` and `tools/ci/render_check.sh .` exit 0. Seen failing before the code existed: the suite did not load (exit 3, `PartyRig` not declared). Three deliberate breaks, each restored from a copy:
  - `PartyRules.check_new_hero` read `length() >= hero_name_max`: `test_a_name_of_exactly_14_characters_passes` (`line 409: expected 2, got 3`; the fault `build refused: the hero in slot 2 (Cormwellington): name_too_long`).
  - `PartyBuildTask.run_slice` returned `DONE` from step 3 without ending the task: `test_run_slice_after_done_changes_nothing` (`line 354: ... got ["end_building: not Building (state 2)"]`).
  - `_end_building` held an unset mana pool at 0 instead of filling it: `test_the_first_party_starts_with_health_108_92_63_36_and_mana_0_0_0_66` (`line 124: expected [0, 0, 0, 66], got [0, 0, 0, 0]`), `test_each_calling_at_its_starting_spread_has_its_limits_and_full_pools` and `test_drop_then_build_goes_live_no_party_building_live_with_full_pools`.

---

## Completion Notes (2026-12-14, gameplay-programmer)

- Built: `src/party/heroes_table.gd` (`HeroesTable`: per slot, rule 2's record and the two pools with whether each was set; held by the book as `ModifierBook.heroes()`, so the module keeps one store), `src/party/party_build_task.gd` (`PartyBuildTask`, `&"build_party"`: slice 1 step 1 `PROGRESSED`, slice 2 step 3 `DONE`; two slices with no parts bound; after `DONE` a slice changes nothing; `begin()` after `FAILED` starts again; `abandon()` in Building goes back to No party, silent), `src/party/party_drop_task.gd` (`PartyDropTask`, `&"drop_party"`: one slice, drops a Live party, `DONE` in No party with no fault, never fails), `PartyRules.check_new_hero` (`bad_slot`, `name_empty`, `name_too_long`, `unknown_calling`, in that order). `HeroesAndParty` gains `build_task`, `drop_task`, `drop_party`, and real `hero_of`, `natural_of`, `health_of`, `mana_of`, `edge_of`, `band_of`, `is_down`; `stat_value` now works `calling` bases (formulas 3 and 4, held to `pool_limit_cap`) and `per_edge` bases (formula 2 on the attribute's final value).
- Step 1 checks the whole first party before writing anything (four heroes; each slot 1 to 4 once; each hero by `check_new_hero`); the first refusal is one fault naming the slot as the data numbers it (`the hero in slot 2 (...): name_too_long`) and the task fails with its key; the state stays No party. Step 3 works out each hero's limits, holds a set pool to its limit once, fills an unset pool, goes Live and emits `party_ready` inside `_announcing`.
- Finals are worked out from the store when read (no cache yet), so "every final value is worked out" at step 3 holds by construction; caching and recompute-once come with stories 008 and 023.
- Test support: `tests/support/factories/party_rig.gd` (`PartyRig`), `PartyData.hero_row`, `first_heroes` (unchecked, so a build can be handed a 15-character name the loader would refuse) and `party_of`.
- Leak found and avoided: with the tasks typed on `HeroesAndParty` (a script cycle module <-> task), `party_shipped_data_test.gd` followed by this suite left 21 data and record scripts in use at exit (`bash tests/run.sh party` exit 3; each suite alone clean). The tasks now hold Callables to the module's private steps, and the pair is clean. tests/README.md "Known leak traps" should gain this (not edited here; outside this story's files).
- Lead ruling needed:
  1. Text rows for the build's failure keys, in `assets/text/en/party.json` (outside this story's files): `party.build.bad_name` ("A hero's name is empty or too long."), `party.build.unknown_calling` ("A hero's calling is not in the game's data."), `party.build.bad_party` ("The party does not have four heroes in four places."), `party.build.party_exists` ("A party already exists."). Until they exist, a failed build has no words of its own (what Text shows for a missing key was not checked here).
  2. Two failure keys beyond the story's name key and ADR-0018's `unknown_calling`: `party.build.bad_party` (not four heroes, a slot outside 1 to 4, or a slot held twice) and `party.build.party_exists` (a task made in No party but run after another build went Live). Default taken: both kept.
  3. `PartyBuildTask` and `PartyDropTask` take Callables to the module's private steps (`_begin_building`, `_end_building`, `_abandon_building`, `_drop_if_live`) instead of a typed `HeroesAndParty`, for the leak above. Default taken: the steps stay private, so no task-only method is public.
  4. `build_task(true)` is refused (null and one fault) until story 020.
  5. `edge_of`, `band_of` and `is_down` answer for a Live hero now (formulas 2 and 5, health 0) rather than faulting "no party"; stories 010 and 012 keep their own tests. `apply` with a party refuses with `not_built` (was `no_party` in every state) until story 006.
  6. `drop_party()` is refused (false, one fault) in No party, while Building and while announcing; `PartyDropTask`'s step drops only a Live party and is silent otherwise.
  7. No `src/app/` change is needed by this story; placing `drop_party` before `build_party` in the lists is story 022's.

---

## Dependencies

- Depends on: `production/epics/heroes-and-party/story-001-party-data-checked-at-boot.md`, `story-002-party-formulas.md`, `story-003-bases-records-and-fakes.md`, `story-004-the-stat-catalogue.md`
- Unlocks: stories 006 to 020

## Lead rulings (2026-12-14, after build)

1. The four text rows land in `assets/text/en/party.json` with the builder's suggested words.
2. `party.build.bad_party` and `party.build.party_exists` are kept beside the story's name key and ADR-0018's `unknown_calling`. The H&P GDD's next revision lists them.
3. The tasks take Callables to the module's private steps, not a typed `HeroesAndParty`, because of the script-cycle leak. The leak is recorded in `tests/README.md` "Known leak traps".
4. `build_task(true)` stays refused until story 020.
5. `edge_of`, `band_of` and `is_down` answer for a Live hero; `apply` refuses with `not_built` until story 006. Accepted.
6. `drop_party()` is refused in No party, while Building and while announcing; the drop task does nothing outside Live. Accepted.
7. No App change. Ordering `drop_party` before `build_party` in "Try again" and load stays with story 022.

Status: Complete.
