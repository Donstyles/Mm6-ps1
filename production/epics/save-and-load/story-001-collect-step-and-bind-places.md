# Story 001: `SaveAndLoad`, the slice ahead of system 27: `collect()` runs each `SaveWriter.write_to(store)` once in the fixed order and nothing else, `bind_places` takes World structure's `PlaceTasks` once, and App builds it at stage 10 (a)

> **Epic**: Save and load
> **Status**: Ready
> **Layer**: Core (`src/persistence/save/`; App lines in `src/app/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 4 (this slice pulled forward for world-structure story 014)
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** `SaveAndLoad` built with a real `WorldState` and three `RecordingSaveWriter`s `game_flow`, `movement`, `heroes` sharing one journal, **WHEN** `collect()` is called, **THEN** the journal is `[&"game_flow", &"movement", &"heroes"]`, each writer was handed that same store, nothing else is called, no signal is emitted and no fault logged; a second `collect()` appends the same three again (ADR-0005 Validation 9).
- [ ] **GIVEN** `SaveAndLoad` built with an empty writers array, **THEN** `collect()` does nothing and logs nothing; **AND** `SaveAndLoad` is a `CollectStep`, so World structure's `setup(..., collect_step, ...)` takes it.
- [ ] **GIVEN** a `RecordingPlaceTasks`, **WHEN** `bind_places` is called, **THEN** it is kept and `places_bound()` is true; **WHEN** `bind_places` is called again with another, **THEN** one fault is logged and the first is still the one kept; `bind_places(null)` logs one fault and binds nothing (ADR-0005 Validation 10, its second-bind half).
- [ ] **GIVEN** `teardown()`, **THEN** the writers and the bound `PlaceTasks` are dropped (a `WeakRef` to each fake is empty once the test drops its own reference), and a second `teardown()` does nothing.
- [ ] **GIVEN** App booted headless through the real stages, **THEN** `Services.save_and_load` is a `SaveAndLoad` built at stage 10 (a) with `Services.world_state` and the writers that exist, in the fixed order (none at this milestone), and it is in `Services.built`; the whole-game Boot test passes.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: boot `story-006b-store-and-place-bases-and-fakes.md` (`CollectStep`, `SaveWriter`, `PlaceTasks` and their fakes); world-state `story-001-state-class-and-field-registration.md`, `story-002-persistence-barred-call-check.md`, `story-011-app-builds-the-store-at-stage-7.md` (`Services.world_state`)
- Unlocks: world-structure `story-014-store-collect-and-place-tasks.md` (its collect and criterion 4)
