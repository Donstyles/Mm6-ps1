# Story 005: The first party built from new: `build_task(false)` takes No party to Building to Live, fills four hero records from `party_first_party.json`, works out every final value, fills the pools and announces only `party_ready`

> **Epic**: Heroes and party
> **Status**: Ready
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

- [ ] **GIVEN** a new `HeroesAndParty` (No party) with the shipped data's rows, **WHEN** `build_task(false)` is run slice by slice to `DONE`, **THEN** `party_state()` went NO_PARTY, BUILDING, LIVE in that order; `hero_of` for slots 0 to 3 gives Aldith (Warden), Corm (Hewer), Wenna (Outrider), Tobin (Scrivener) with their portrait and voice sets; health is 108, 92, 63, 36 and mana 0, 0, 0, 66; and `party_ready` is the first and only announcement. (AC-01, AC-25, AC-07, AC-08 starting halves)
- [ ] **GIVEN** one test first party per calling at its starting spread, **WHEN** it is built, **THEN** the health limits are 108, 92, 63, 64, 60, 36 and the mana limits 0, 0, 0, 19, 44, 66, and each pool equals its limit. (AC-07, AC-08)
- [ ] **GIVEN** a Live party, **WHEN** any query or command names slot -1 or slot 4 (the GDD's slots 0 and 5; slots are 0 to 3 in code, ADR-0006 Decision 2), **THEN** it is refused with the neutral answer and one fault; **WHEN** `build_task` is asked, **THEN** it is refused (null and one fault: the party must be dropped first). (AC-01, AC-22 last clause)
- [ ] **GIVEN** a new party whose second hero has a 15-character name, or an empty name, **WHEN** it is built, **THEN** the task ends `FAILED` with a failure text key naming the name rule, the report names slot 2, the state is NO_PARTY and nothing is announced. (AC-02 second half)
- [ ] **GIVEN** a Live party, **WHEN** 100 pool changes, 20 modifiers and 5 raises are applied to each hero (once stories 006, 010 and 011 exist; until then the records are read before and after `drop_party()`), **THEN** each hero's slot, name, calling, portrait set and voice set are what they were. (AC-02 first half)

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
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/heroes-and-party/story-001-party-data-checked-at-boot.md`, `story-002-party-formulas.md`, `story-003-bases-records-and-fakes.md`, `story-004-the-stat-catalogue.md`
- Unlocks: stories 006 to 020
