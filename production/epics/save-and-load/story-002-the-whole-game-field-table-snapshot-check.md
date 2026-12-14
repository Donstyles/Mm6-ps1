# Story 002: The whole game's field table is checked against the committed snapshot in Save and load's own suite, with kinds `chance`, `world` and `hero` and the required fields

> **Epic**: Save and load
> **Status**: Done
> **Layer**: Core (`tests/`; no game code)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 4 (pulled forward with the slice, as story 001 was)
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: Not started (set by /dev-story)

## Context

ADR-0003 Decision 10: "Every format has a committed snapshot of its field table. The field table includes each `int` field's range and the list of required fields ... CI fails on any difference between the live table and the current format's snapshot. An addition is written into that snapshot in the same commit, with no new format; any other difference needs a new format, a step and a new snapshot." Implementation Guidelines: a change to the field table must update the current format's snapshot in the same commit.

Heroes-and-party story 019 wrote the first part of it, because no save-and-load story existed: `tests/fixtures/save/field_table_snapshot.json` (format 1, kind `hero` only, classes and types as words), checked by `test_the_hero_kind_over_the_shipped_data_matches_the_committed_snapshot` in `tests/integration/party/party_saved_records_test.gd`. Its builder decision 6 asked that system 27 adopt the file as the whole game's snapshot, move the check into its own suite, and add `chance` and `world`. Lead ruling 2 (2026-12-14, after build): "`tests/fixtures/save/field_table_snapshot.json` is adopted as the start of the whole-game field-table snapshot. The save-and-load epic's next story moves the check into its own suite and adds the `chance` and `world` kinds." This is that story.

The kinds registered today, each by its owner:
- `chance`: App at Boot stage 7, first of all (`BootStages._build_store`): `master_seed`, KEPT, `TYPE_INT`, range `[0, ChanceStreams.MASTER_SEED_MAX]` (9007199254740991), and `require("game/chance", "master_seed")` (ADR-0003 Decision 12; world-state story 011).
- `world`: World structure's `register_fields(store)` at stage 10 (e): `place`, KEPT, `TYPE_STRING_NAME`, no range (`WorldStructure.WORLD_KIND`, `PLACE_FIELD`; world-structure story 014 and story 013's lead ruling).
- `hero`: Heroes and party's `register_fields(store)`: 14 fields, all KEPT, ranges from `PartyTuning` (story 019). App's line for it is heroes-and-party story 022 (Ready, not built).

**GDD**: none for system 27 yet (Not Started; Milestone 4). ADR-0003 stands in, as for story 001.
**Requirement**: none of this module's own. Serves TR-party-015 and the save format's Decision 10 check.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0003: What a save can identify (Decision 10, the snapshot and its CI check; Decision 12, `game/chance` and the required field; Implementation Guidelines)
**ADR Decision Summary**: The field table (kind, field, class, type, an `int` field's range) and the list of required fields are one committed snapshot per format; CI fails on any difference; an addition is written into the snapshot in the same commit with no new format; a range change counts as a type change.
**ADR Version**: ADR-0003 2026-12-12 (amended 2026-12-13 and 2026-12-14, accepted 2026-12-14)
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW (this story); HIGH (epic level)
**Engine Notes**: The snapshot is read with `FileAccess.get_file_as_string` and `JSON.parse_string`, which gives every number as a float. 9007199254740991 (2^53 - 1) is exact in a double, so `int()` of it is exact; the test turns each range end whole before comparing (story 019's `_snapshot_heroes` does this for `hero`).

**Control Manifest Rules (Core, Save store and save file)**:
- Required: a change to the field table updates the current format's snapshot in the same commit. (ADR-0003 Guidelines)
- Required: tests are deterministic and read their data from fixture files. (Testing standards)

---

## Acceptance Criteria

*From ADR-0003 Decision 10 and heroes-and-party story 019's lead ruling 2:*

- [ ] **AC-1 The snapshot holds the whole game.** **GIVEN** `tests/fixtures/save/field_table_snapshot.json`, **THEN** it is still format 1 and holds three kinds: `chance` (`master_seed`: class `kept`, type `int`, range `[0, 9007199254740991]`), `world` (`place`: `kept`, `StringName`, range `[]`) and `hero` (its 14 fields unchanged from story 019), plus `"required": [["game/chance", "master_seed"]]`; its `note` says Save and load's suite checks it.
- [ ] **AC-2 The live table matches it.** **GIVEN** one `WorldState` registered the way Boot registers it over the shipped data (`DataCatalog.load_all` of `res://assets/data`): App's stage 7 store lines first, then World structure's `register_fields`, then Heroes and party's `register_fields`, **WHEN** `field_table()` and `required_fields()` are put in the snapshot's words, **THEN** they equal the snapshot exactly: every kind, every field, every class, type and range, and the required list. The test is `tests/integration/persistence/save_field_table_snapshot_test.gd`, run by `bash tests/run.sh persistence`.
- [ ] **AC-3 Any difference fails, additions too.** **GIVEN** each of these in-memory changes to the live table, **THEN** AC-2's comparison fails and its message names the kind and field: a range changed (`master_seed` to `[0, 9007199254740990]`); a type changed (`place` registered as `String`); a class changed (a hero field registered REST); a field removed; a kind removed (`world` not registered); a field added and not in the snapshot; `require` not called for `master_seed`. Each is a case built on a store made in the test (no edit to the committed fixture or to game code).
- [ ] **AC-4 The check lives in one place.** **GIVEN** the change landed, **THEN** `tests/integration/party/party_saved_records_test.gd` no longer holds `test_the_hero_kind_over_the_shipped_data_matches_the_committed_snapshot` or its snapshot helpers (`SNAPSHOT_PATH`, `_snapshot_heroes`, and `_in_words` if nothing else uses it); its other tests still pass; and no other suite reads `field_table_snapshot.json`.

---

## Implementation Notes

- **Producer decision: written now, ahead of system 27's GDD.** The epic holds everything past story 001 until system 27's GDD is approved, and it lists the field-table snapshot among what waits. This story is written anyway because a lead ruling (H&P 019, ruling 2) asks for it, it is a test and a fixture only, and it makes no player-facing choice: ADR-0003 Decision 10 already says what the snapshot holds and when CI fails. Migration steps, the `SaveFile` format number in the file header and a new format's snapshot stay with 27's stories.
- **Producer decision: the check registers through each owner, not through a booted App.** App does not register `hero` until heroes-and-party story 022 lands. So the test builds the store the way the stages do, through the owners' own registration calls, so it does not wait on 022. When 022 lands, its whole-game Boot test can compare `services.world_state.field_table()` with the same snapshot. Reaching App's stage 7 lines (`_build_store` is private) goes through `BootStages.stage_7(services)` on a `Services` with only the logger set, as `app_stage_seven_store_test.gd` does, or through a public seam the lead adds. The builder chooses one and records it.
- **Producer decision: the required list goes in the same file**, as a top-level `required` key, with no new format. ADR-0003 Decision 10 puts the required fields in the field table's snapshot. No save has shipped, so nothing exists that the extra key could break.
- The snapshot's words for classes and types are story 019's (`kept`, `rest`, `unload`; `int`, `String`, `StringName`, ...). Move `CLASS_WORDS` and `TYPE_WORDS` with the check. If the party suite still needs them, it keeps its own copy.
- World structure's `register_fields` needs a set-up World structure. If setting one up in a test is heavy, register `world` through the same `store.register(WorldStructure.WORLD_KIND, WorldStructure.PLACE_FIELD, StateClass.KEPT, TYPE_STRING_NAME)` that `register_fields` makes, and add one case asserting that `register_fields` makes exactly that registration. The constants are public.

---

## Out of Scope

- A new save format, a format step, a committed old-format save and its migration test (system 27, Decision 10's step rules).
- App registering `hero` at Boot (heroes-and-party story 022).
- The `SaveFile` header's format number (system 27).
- Kinds not registered yet (`door`, creature and condition kinds): each owner's registration story adds its kind to the snapshot in the same commit.

---

## Files

- `tests/fixtures/save/field_table_snapshot.json` (kinds `chance` and `world` added; `required`; `note`)
- `tests/integration/persistence/save_field_table_snapshot_test.gd` (new)
- `tests/integration/party/party_saved_records_test.gd` (the snapshot test and its helpers removed)

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: the producer applied the QA lens; every criterion is a dictionary comparison or a failing case, observable headless. The qa-lead agent was not run, per the coordinator's brief.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/integration/persistence/save_field_table_snapshot_test.gd`, must exist and pass under `bash tests/run.sh persistence`; `bash tests/run.sh party` still passing.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-001-collect-step-and-bind-places.md` (Complete)
- Depends on (other epics): `production/epics/heroes-and-party/story-019-saved-hero-records.md` (Complete: the fixture and the `hero` kind); `production/epics/world-state/story-011-app-builds-the-store-at-stage-7.md` (App's `chance` registration at stage 7); `production/epics/world-structure-and-loading/story-013-app-builds-world-structure-and-loads-gate-court.md` (Complete: `register_fields` for `world`)
- Unlocks: heroes-and-party story 022's whole-game comparison against the same snapshot; every later registration story's "snapshot updated in the same commit"

## Lead rulings (2026-12-14, after build)

1. Accepted: stage 7 is reached through `BootStages.new().stage_7(services)` on a `Services` holding only `logger`; `world` registers through the real `WorldStructure.new().register_fields(store)`; `hero` through `register_fields` over `DataCatalog.load_all("res://assets/data")`.
2. Accepted: the check compares what the table holds (kinds, fields, classes, types, ranges, required pairs), not registration order. ADR-0003 Decision 10 is about content, and Boot's order may move with heroes-and-party story 022.
3. Recorded engine note: sorting an Array of StringName in 4.7.2 is not alphabetical; the suite sorts Strings.
4. Story 002 is Done: 11 tests, each AC-3 case seen failing for its own reason.
