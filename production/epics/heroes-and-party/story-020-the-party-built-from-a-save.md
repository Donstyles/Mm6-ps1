# Story 020: The party built from a save: `build_task(true)` reads the four hero records, corrects and reports a number out of range, refuses an unknown calling or a wrong hero count before any part runs, and a save and load gives back every record and final value

> **Epic**: Heroes and party
> **Status**: Ready (unblocked 2026-12-14: ADR-0003 Accepted)
> **Layer**: Core (`src/party/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 3
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Rule 20 and Edge Cases: a load builds the party in the same building step; a save naming a calling the data no longer has, or not holding exactly four heroes, cannot be built: the build is refused with that reason and the state returns to No party (27 decides what the player sees). A number outside its range (a natural of 0 or 60, health below 0) is brought into range, reported, and building goes on; pools above the rebuilt limit are held to it when building ends; a long name from a save is cut to the limit and an empty one becomes the calling's name, reported. ADR-0018 Decision 9: H&P checks every saved record in step 1, before any part runs; on a failure `run_slice` returns `FAILED` with `failure_text_key()` `party.build.unknown_calling`, no part runs, nothing is announced. ADR-0003 Decision 9: a saved string naming content is looked up in a fixed table; a missing name is its owner's rule, with one report line.

**GDD**: `design/gdd/heroes-and-party.md`, rule 20; Edge Cases "The party and its records"; AC-22, AC-23, AC-28 (the load half).
**Requirement**: `TR-party-015` (save half), `TR-party-001` (save half)
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts (Decision 9, "When the build fails"; Validation 11); ADR-0003: What a save can identify (Decisions 9, 11, 12); ADR-0005 (Decision 5: load row)
**ADR Decision Summary**: Records checked first; an unknown calling fails the task with a text key; finals rebuilt from records and parts; `party_ready` last.
**ADR Version**: ADR-0018 2026-12-13; ADR-0003 2026-12-12 (accepted 2026-12-14); ADR-0005 2026-12-12
**ADR status check**: Accepted, all. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `failure_text_key()` is `LoadingTask`'s (ADR-0004); the key `party.build.unknown_calling` and `party.build.hero_count` need text entries with notes (ADR-0007 D9).

**Control Manifest Rules (Foundation, Save store; Core, Play module contracts)**:
- Required: a saved string that names content is looked up in a fixed table; a name the data no longer has is its owner's rule, with one report line. (ADR-0003 D9)
- Required: final values never saved. (ADR-0018 D9; ADR-0003 D11)

---

## Acceptance Criteria

- [ ] **GIVEN** saved records in which a Warden with Grit 16 has health 200, and a build part adds +2 Grit, **WHEN** `build_task(true)` runs to `DONE`, **THEN** the limit is 116, health is 116, and `party_ready` is the first and only announcement. (AC-22)
- [ ] **GIVEN** records with an unknown calling, **OR** only three hero records, **WHEN** the task runs, **THEN** it ends `FAILED` with `party.build.unknown_calling` (or `party.build.hero_count`), the state is NO_PARTY, no bound part ran, and nothing was announced. (AC-22; Validation 11)
- [ ] **GIVEN** a natural value of 60, a natural of 0, a health of -5, an empty name and a 20-character name, **WHEN** the build runs, **THEN** they become 50, 1, 0, the calling's shown name and the first 14 characters, one report each, and the build goes on to Live. (AC-22; Edge Cases)
- [ ] **GIVEN** H&P with `WorldState`, `SaveAndLoad`'s collect and test build parts for gear, **WHEN** a party in mid-play (pools changed, a raise, modifiers from the gear part) is collected, the store is cleared, the records put back, and the party built from the store, **THEN** every record field and every final value is the same as before, and the store held no final value and no modifier. (AC-23)
- [ ] **GIVEN** a Live party, **WHEN** the party is dropped (`drop_party`) and a build from the store runs, **THEN** the states are LIVE, NO_PARTY, BUILDING, LIVE in that order, and while Building `change_health`, `restore_hero` and `restore_party` are refused. (AC-28 load half)

---

## Implementation Notes

- Step 1 reads the four records through `store.get_field` (H&P holds no store; the task is handed it at `build_task` time by App's load task list, story 022). Lead ruling needed: `build_task(from_save)` has no store parameter in Key Interfaces, but a build from a save must read one. Default: `HeroesAndParty` keeps the `WorldState` App hands in `register_fields(store)` for reads in the build only (ADR-0005 D6 says a module that saves only continuous values does not hold the store; H&P reads its records at build, so it is a reader like Game flow, which holds it "to read back its one field on `loaded`"). Alternative: `build_task(from_save, store)`.
- The calling's shown name for an empty name is the calling's text key resolved through `Text`? H&P holds no `Text`. Default: the empty name becomes the calling id's text key string is not shown text; store the calling's working name from `CallingDef.default_hero_name` (a data field added to `party_callings.json`, story 001 amended by this story). Lead ruling needed.
- Corrections are reports (`Log` records with the reason), not announcements.

---

## Out of Scope

- What the player sees on a failed load (system 27, save-and-load epic); App's load task list (story 022).

---

## Files

- `src/party/party_build_task.gd` (from-save step 1), `src/party/party_rules.gd` (`correct_saved_hero`), `src/party/heroes_and_party.gd`
- `assets/data/party/party_callings.json` (`default_hero_name`, if the default ruling stands), `assets/text/en/party.json` (two failure keys)
- `tests/integration/party/party_build_from_save_test.gd`, `tests/integration/party/party_save_round_trip_test.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Edge cases: a save with all four at health 0 gives `party_ready` then `party_down` at F5 (story 013's criterion, from a real store here); a record set aside by `SaveFile.read` counts as missing (three heroes: refused); five records cannot exist (slot range [1, 4] in the field table).

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: both integration tests passing under `bash tests/run.sh`.
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/heroes-and-party/story-017-build-parts-and-the-building-state.md`, `story-019-saved-hero-records.md`, `story-013-party-down-at-the-end-of-the-frame.md`
- Unlocks: `story-022-the-build-in-new-game-load-and-try-again.md`

## Lead note (2026-12-14, from story 010)

- The "nothing lowers a natural value" check is a text search with an allow-list, `ALLOWED_WRITERS` in `tests/unit/party/party_natural_test.gd`. The save build's writer must be added to that list.
- (from story 013) Repeat "a build ending with all four heroes at 0 marks the party down" through a real save; story 013 set the pools through the book as a stand-in.

## Lead rulings (2026-12-14, before build, from story 019)

1. Criterion 3's out-of-range values (a natural of 0 or 60, health -5) can never enter the store under 019's registered ranges (ADR-0003 D10, D12 set such a record aside). Build `PartyRules.correct_saved_hero` as a pure rule unit-tested on every case; reach the out-of-range values in the integration test through a `WorldState` test fake whose `get_field` hands back values the table would refuse. Record the spec conflict in Builder notes.
2. Crafted records (unknown calling, three heroes, Warden health 200) are written through the module's own writer as a stand-in until `SaveFile.read` exists, as story 013 used `_book`.
3. The round trip uses the real `SaveAndLoad.collect`, `store.record()`, `clear()`, the records put back through that writer, `drop_party`, then `build_task(true)` with a gear part.
4. `default_hero_name` (epic lead ruling 4) lands here as a calling field: `CallingDef`, `PartySchema`, `party_callings.json`, `PartyData.calling_rows`, the hand-built calling rows in three suites, `src/party/schema.md` (re-render from its own schema only), and the data tests.
5. `party.build.hero_count` gets a text row; the from-save natural writer joins `ALLOWED_WRITERS`; `build_task(true)` with `_store` null refuses with one fault.
