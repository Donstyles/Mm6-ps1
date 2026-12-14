# Story 001: `SaveAndLoad`, the slice ahead of system 27: `collect()` runs each `SaveWriter.write_to(store)` once in the fixed order and nothing else, `bind_places` takes World structure's `PlaceTasks` once, and App builds it at stage 10 (a)

> **Epic**: Save and load
> **Status**: Complete (2026-12-14)
> **Layer**: Core (`src/persistence/save/`; App lines in `src/app/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 4 (this slice pulled forward for world-structure story 014)
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (built)

## Context

Continuous values (where the party stands, a hero's health) live in their owners and reach the store only at the collect step. The same collect runs before a place unloads, as the first call of the slice that frees the place, before `area_left`, so kept values of things in that place are in the store before the things are freed (ADR-0003 Decision 12; ADR-0005 Decision 6; ADR-0008 Decisions 4 and 8). `SaveAndLoad extends CollectStep`; App hands it the writers as an `Array[SaveWriter]` in the fixed order (Game flow, Movement, Hero actions, Conditions, Creature behaviour, Roster, Heroes and party), passing only the writers that exist; `collect()` calls each `write_to(store)` in that order and does nothing else. `bind_places(places: PlaceTasks)` is called once by App at stage 10 (e); a second call logs a fault and changes nothing (ADR-0005 Decision 2).

This is the slice only: what world-structure story 014 needs (World structure is set up with `collect_step = save_and_load`, and App hands `world.place_tasks()` to `save_and_load.bind_places`). Slots, the pending save, Saving mode, `SaveFile`, the read and load tasks, the new-game task and what the player is told are system 27's and wait for its GDD (Milestone 4).

**GDD**: none for system 27 yet (Not Started; the roadmap writes it at Milestone 4). ADR-0003 and ADR-0005 Decision 6 stand in for this slice.
**Requirement**: none of this module's own. Serves TR-flow-012 through world-structure story 014.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0005: State and dependency injection (Decision 6, Collect and "When collect runs"; Decision 2, `bind_*`; Decision 9, stage 10 (a) and (e); Key Interfaces `save_and_load.gd`; Validation 9 and 10); ADR-0003: What a save can identify (Decision 12, "The collect step"; Implementation Guidelines, `SaveFile.write` only after the collect); ADR-0008: Scene management and area loading (Decision 8, collect, `area_left`, free in one call)
**ADR Decision Summary**: ADR-0005: `collect()` calls each writer's `write_to(store)` once, in the fixed order, and nothing else; `bind_places` once, by App; a soft dependency may be null. ADR-0003: a creature's kept values are collected whatever its tier, from its owner's state (a rule for the writers, not for `collect()`).
**ADR Version**: ADR-0005 2026-12-12 (amended 2026-12-13); ADR-0003 2026-12-12 (amended 2026-12-13 and 2026-12-14, accepted 2026-12-14); ADR-0008 2026-12-13 (amended 2026-12-14)
**ADR status check**: Accepted, all. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic level); this slice names no engine member
**Engine Notes**: none. `src/persistence/save/` is under the Decision 9 check (world-state story 002).

**Control Manifest Rules (Foundation, Composition root; Save store and save file)**:
- Required: each saving module writes continuous values only in its `SaveWriter.write_to` at the collect step. (ADR-0005 D6; ADR-0003 D12)
- Required: `bind_*` calls are made once, by App. (ADR-0005 D2)
- Required: adding a module: a `Services` field, its stage line, append to `built`, `wire_<module>`. (ADR-0005 G13)
- Required: `teardown()` is safe to call twice and emits nothing. (ADR-0005 D10)
- Forbidden: in `src/persistence/`, only the engine members of D9's table. (ADR-0003 D9)

---

## Acceptance Criteria

- [x] **GIVEN** `SaveAndLoad` built with a real `WorldState` and three `RecordingSaveWriter`s `game_flow`, `movement`, `heroes` sharing one journal, **WHEN** `collect()` is called, **THEN** the journal is `[&"game_flow", &"movement", &"heroes"]`, each writer was handed that same store, nothing else is called, no signal is emitted and no fault logged; a second `collect()` appends the same three again (ADR-0005 Validation 9).
- [x] **GIVEN** `SaveAndLoad` built with an empty writers array, **THEN** `collect()` does nothing and logs nothing; **AND** `SaveAndLoad` is a `CollectStep`, so World structure's `setup(..., collect_step, ...)` takes it.
- [x] **GIVEN** a `RecordingPlaceTasks`, **WHEN** `bind_places` is called, **THEN** it is kept and `places_bound()` is true; **WHEN** `bind_places` is called again with another, **THEN** one fault is logged and the first is still the one kept; `bind_places(null)` logs one fault and binds nothing (ADR-0005 Validation 10, its second-bind half).
- [x] **GIVEN** `teardown()`, **THEN** the writers and the bound `PlaceTasks` are dropped (a `WeakRef` to each fake is empty once the test drops its own reference), and a second `teardown()` does nothing.
- [x] **GIVEN** App booted headless through the real stages, **THEN** `Services.save_and_load` is a `SaveAndLoad` built at stage 10 (a) with `Services.world_state` and the writers that exist, in the fixed order (none at this milestone), and it is in `Services.built`; the whole-game Boot test passes.

---

## Implementation Notes

- `collect()` takes no `SaveWriter` out of order and skips none; the empty slots of ADR-0005 Decision 6 are left out by App, not by `collect()`.
- `bind_places` only stores the partner in this slice. Nothing here calls `PlaceTasks`: the save's load and new-game task lists that use it are system 27's.
- Lead ruling needed: ADR-0005's `SaveAndLoad._init(store, save_file, writers, modes, asker, logger)` names `SaveFile`, which does not exist until system 27's stories. Default: this slice's `_init(store: WorldState, writers: Array[SaveWriter], logger: Log)`; system 27's first story widens it to ADR-0005's signature and changes App's one call. No stand-in `SaveFile` is made.
- Lead ruling needed: ADR-0005 Validation 10 also asks that a call needing the partner before `bind_places` logs one fault. No call in this slice needs `PlaceTasks`. Default: that half is tested by system 27's first story that calls the partner.
- Lead ruling needed: `places_bound() -> bool` is a read added for the test and for 27's later guards; ADR-0005 does not list it. Default: add it; the technical director adds it to ADR-0005's Key Interfaces at its next revision, or the test reads the fault count only.
- Lead ruling needed: the order list itself (Game flow, Movement, Hero actions, Conditions, Creature behaviour, Roster, Heroes and party) is App's to apply as each writer lands. Default: App's stage 10 (a) line builds the array from the `Services` fields in that order, skipping null ones and modules with no `save_writer()`, so each saving module's story adds its writer without editing this story's code.

---

## Out of Scope

- `SaveFile`, slots, the pending save, Saving mode and its `f7_between` collect, the read and load tasks, the new-game task (system 27, after its GDD).
- `bind_places` called at stage 10 (e), and World structure's `collect_step` (world-structure story 014).
- Each module's `save_writer()` adapter (their epics).

---

## Files

- `src/persistence/save/save_and_load.gd` (`SaveAndLoad`: `_init`, `collect`, `bind_places`, `places_bound`, `teardown`)
- `src/app/boot_stages.gd` (stage 10 (a): `save_and_load`; appended to `built`)
- `src/app/services.gd` (`var save_and_load: SaveAndLoad`)
- `tests/unit/persistence/save_and_load_collect_test.gd`
- `tests/integration/app/app_stage_ten_save_and_load_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: the producer applied the QA lens; journal order, fault counts, `WeakRef`s and the booted `Services` record are each observable. The qa-lead agent was not run, per the coordinator's brief.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/unit/persistence/save_and_load_collect_test.gd` and `tests/integration/app/app_stage_ten_save_and_load_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] `tests/unit/persistence/save_and_load_collect_test.gd` created, 15 of 15 pass. `tests/integration/app/app_stage_ten_save_and_load_test.gd` written but held out of the tree (it fails 0 of 5 until the app change lands, which would leave `bash tests/run.sh app` at exit 1); staged at `/tmp/claude-0/s/486740622801/scratchpad/staged/app_stage_ten_save_and_load_test.gd` for the lead to land with the change. In a scratch copy with the change: 5 of 5, `bash tests/run.sh app` 152 of 152, `bash tests/run.sh persistence` 129 of 129.

---

## Build notes (2026-12-14)

- Built at the ruled defaults: `SaveAndLoad._init(store: WorldState, writers: Array[SaveWriter], logger: Log)`, `collect`, `bind_places`, `places_bound`, `teardown`. The writers are copied, so App's array may change after. A null entry in `writers` is one fault at `_init` and is left out (there is nothing to call); ADR-0005 does not say, so this is a builder's choice for review.
- Seen failing first: the unit suite did not load (exit 3, no `SaveAndLoad`); the integration suite 0 of 5 in the real tree (exit 1, no script error).
- Unit breaks, each restored: `collect` in reverse failed `test_collect_calls_each_writer_once_in_the_order_given` (and three more); `teardown` keeping the partner failed `test_teardown_drops_the_writers_and_the_bound_place_tasks` and `test_a_second_teardown_does_nothing_and_logs_nothing`; a second bind replacing the first failed `test_a_second_bind_logs_one_fault_and_the_first_is_kept`; App's array kept instead of copied failed `test_the_writers_are_kept_in_the_order_app_gave_even_if_its_array_changes`.
- App breaks (scratch copy), each restored: Save and load built after the handout failed `test_save_and_load_is_in_built_once_and_before_stage_ten_sound`; no store guard failed `test_stage_ten_without_a_store_logs_one_fault_and_builds_no_save_and_load`.
- The integration suite reads `SaveAndLoad`'s `_store` and `_writers` through `get` (it has no read for either). A `get_ref()` checked in the test's own frame kept the fake alive; WeakRefs are read through a helper.
- Lead ruling needed: the app change, to be made by the lead. Default: as follows, verified in a scratch copy.
  - `src/app/services.gd`, after `var world_state: WorldState`: `## Save and load, the collect-and-bind slice (stage 10 (a); save-and-load story 001): the CollectStep World structure is set up with, over world_state and the saving modules' writers in the fixed order. Bound to World structure's PlaceTasks at stage 10 (e). Not pre-fillable.` then `var save_and_load: SaveAndLoad`.
  - `src/app/boot_stages.gd`, `stage_10`: first statement `_build_save_and_load(services)`, before the Settings/Input/Game flow guard; its doc comment names (a) first ("(a) Save and load over stage 7's store, then (c) ..."; "(a) needs only stage 7's store"). New private `_build_save_and_load(services)` before `_build_sound`: return if `services.save_and_load != null`; if `services.world_state == null`, `services.logger.fault(&"app", "stage 10: the store was not built, so Save and load is not")` and return; else `services.save_and_load = SaveAndLoad.new(services.world_state, _save_writers(services), services.logger)` and `_append_built(services, [services.save_and_load])`. New private `_save_writers(services) -> Array[SaveWriter]`: over `[services.game_flow]` (the fixed order's only field at this milestone; each saving module's story inserts its field in its place), append `owner.call(&"save_writer") as SaveWriter` for each non-null owner that `has_method(&"save_writer")`.
  - `tests/integration/app/app_boot_stage_one_test.gd`, `test_every_built_module_with_teardown_is_in_built_in_order`: append `services.save_and_load,` to `in_order` after `services.input` (stage 10 (a) now precedes the pool in `built`). Without it that test fails and its failing `assert_eq` printing exits 3.
  - Land `tests/integration/app/app_stage_ten_save_and_load_test.gd` from the staged copy.
- Not checkable yet: boot story 018's whole-game Boot test does not exist (Ready), as world-state 011 found; carried to 018.

## Lead rulings (2026-12-14, after build)

1. The app change is made by the lead as the builder gave it (`Services.save_and_load`, `BootStages._build_save_and_load` first in `stage_10`, `_save_writers` in the fixed order), with `services.save_and_load` added to `app_boot_stage_one_test`'s built order after `services.input`, and the staged integration test landed in `tests/integration/app/`. `bash tests/run.sh app`: 152 of 152.
2. A null entry in `writers` logs one fault and is left out: accepted.
3. The integration test reading `_store` and `_writers` through `get`: accepted for this slice; system 27's first story gives them reads if it needs them.
4. The whole-game Boot test half of the last criterion is carried to boot story 018, as world-state 011's was.
5. The WeakRef trap the builder met is added to `tests/README.md`'s known traps.

## Dependencies

- Depends on: boot `story-006b-store-and-place-bases-and-fakes.md` (`CollectStep`, `SaveWriter`, `PlaceTasks` and their fakes); world-state `story-001-state-class-and-field-registration.md`, `story-002-persistence-barred-call-check.md`, `story-011-app-builds-the-store-at-stage-7.md` (`Services.world_state`)
- Unlocks: world-structure `story-014-store-collect-and-place-tasks.md` (its collect and criterion 4)
