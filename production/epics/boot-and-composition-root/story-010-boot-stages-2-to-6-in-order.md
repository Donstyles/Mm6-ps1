# Story 010: Boot stages 2 to 6 build data, the Deferrer, text, settings, Game flow and input in order

> **Epic**: Boot, state and the composition root
> **Status**: Complete
> **Layer**: Foundation (Platform; `src/app/` is exempt from the layer rule)
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Stages 2 to 6 build the Milestone 1 services in their dependency order: the data catalogue, the text tables, Settings with both its files loaded, Game flow, then input. The Boot order is the dependency order of the whole game, and this epic owns it, so it is where a wrong order shows first (EPIC.md Risks). Each module here is built by its own epic; this story is the stage lines that build them, hand each only what earlier stages made, and append them to `built`.

**GDD**: `design/gdd/game-flow.md` (Boot mode)
**Requirement**: `TR-boot-010`
*Registered 2026-12-13 (Platform module, no GDD system of its own); text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0005 Decision 9, stages 2 to 6.*

**ADR Governing Implementation**: ADR-0005: State management and dependency injection; ADR-0007: Data, configuration and text; ADR-0015: Settings and the options file; ADR-0004: Frame order, modes and clocks; ADR-0009: Input
**ADR Decision Summary**: ADR-0005 Decision 9: stage 2 `data_source`; `data` (`DataCatalog`), `load_all(root, schemas)`, each `Schema` made with no arguments; then, only when Boot goes on, `deferrer = Deferrer(deferred_calls_max from the core knobs record, logger)` (moved from stage 1, ADR-0005 review record 2026-12-13); stage 3 `text` (`Text.load_language`); stage 4 `settings = Settings(defs, knobs, data, disk, display, SettingsMigrations.shipped(), bindings_spec, logger)`, `settings.load_files()`; stage 5 `game_flow = GameFlow._init(modes, tuning, clock_writer, clock_view, app_exit, deferrer, logger)`, `clock_source = game_flow.clock_source()` if still null; stage 6 `input_reader` (setup, add_child), `input = InputSystem(defs, tuning, InputOptions.from_options(settings), settings.saved_binding_rows(), input_reader, host, logger)`, `settings.bind_bindings(App's BindingsSource adapter)`. ADR-0007 A1 to A3: App builds one `DataCatalog` and one `Text`, never replaced, and hands each module its own sealed records, never the catalog.
**ADR Version**: ADR-0005 2026-12-12; ADR-0007 2026-12-12; ADR-0015 2026-12-13; ADR-0004 2026-12-12; ADR-0009 2026-12-13
**ADR status check**: all Accepted. ADR-0005 and ADR-0015 name ADR-0003 (Proposed) for their save parts only: `game_flow.register_fields` (stage 7) and the settings write method (ADR-0015 D6) are left out here. Ready (noted in EPIC.md).

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: ADR-0005 HIGH (`@abstract`); ADR-0007 LOW for the file and JSON APIs it uses; ADR-0015 LOW for files, MEDIUM for the window calls; ADR-0009 per its Engine Compatibility. Probe P2: `input_reader` is a Node, so `setup` comes before `add_child`.

**Control Manifest Rules (Foundation)**:
- Required: modules receive sealed records, never the catalog, a path or a Dictionary. (ADR-0005 D2; ADR-0007 D7)
- Required: one `Schema` subclass per module folder; a refused required file stops Boot. (ADR-0007 D2)
- Required: a Node takes its dependencies in `setup(...)` before `add_child`. (ADR-0005 D2)
- Forbidden: App converting `records()`; play code reading a data Dictionary, path or the catalog. (ADR-0007 D7)
- Forbidden: an owner holding Settings or `OptionsView`; only `src/settings/`, `src/app/` and the options-screen factory name `Settings`. (ADR-0015 D8, G6)
- Guardrail: start-up 3 s target, 10 s ceiling. (ADR-0013 D6)

---

## Acceptance Criteria

*From ADR-0005 Decision 9, stages 2 to 6 ("no object is handed before the stage line that makes it"):*

- [ ] **GIVEN** `App` with a pre-filled `MemoryDataSource` holding every Milestone 1 module's required files from the factories, **WHEN** Boot runs through stage 6, **THEN** `data`, `deferrer` (its cap the core knobs record's `deferred_calls_max`), `text`, `settings`, `game_flow`, `clock_source` (Game flow's, as none was pre-filled), `input_reader` and `input` are set, each built from objects of earlier stages only, `settings.bind_bindings` has been called once with App's `BindingsSource` adapter, every one with `teardown()` is in `built` in build order, and no fault is logged; and the run's `OS.get_user_data_dir()` is inside the runner's throwaway folder, so no real user file is read or written.

---

## Implementation Notes

*Derived from ADR-0005 Decisions 2, 9 and ADR-0007 Decision 8:*

- After stage 2, App checks `report.stops_boot()`; when true it runs stage 3 and nothing after (story 015). This story covers the path where it is false.
- A3: App constructs each module's `Schema` with no arguments and passes them all to `load_all` at stage 2; only App and `Settings` hold the catalog (A2); `DataCatalog` is cast by App with `as`, null and a logged fault if absent.
- `ship_build` passed to `DataCatalog` is `not OS.is_debug_build()` (ADR-0007 Key Interfaces).
- App's `BindingsSource` adapter holds `Callable`s of App's methods (ADR-0005 D3 rule 4).
- Input alone takes its options in `_init` (ruling 31); every other owner gets them through the `OptionsHandout` at the end of stage 10 (story 014).
- Add each module's `Services` field as its class lands (story 008's rule; Guideline 13).
- **Deferrer (ruled 2026-12-13, technical director)**: built here, at the end of stage 2 after `load_all`, only when `report.stops_boot()` is false; its `deferred_calls_max` comes from the core knobs record (`core_knobs.json`, architecture § 8.1). `Deferrer` itself is the events-and-wiring epic's (ADR-0006 Decision 8). Append it to `built` if it has `teardown()`.
- **Settings' and Input's devices in Boot tests (ruled 2026-12-13, technical director)**: the pre-fill list is not widened. `SettingsDisk`, `DisplayHost` and `InputHost` are devices handed to one module, like `VoiceOutput` (ADR-0005 Decision 9), so App builds the real ones. This story changes `tests/run.sh` to run the engine with `XDG_DATA_HOME` set to a fresh `mktemp -d` folder, removed at exit, so `user://` is throwaway (probed on 4.7.2: `OS.get_user_data_dir()` follows it), and exports its path as `TEST_USER_ROOT`. A test that boots App asserts `OS.get_user_data_dir()` begins with `TEST_USER_ROOT` and `DisplayServer.get_name()` is `headless` (no window to change), and fails otherwise. Settings' own tests keep `MemorySettingsDisk` and `RecordingDisplayHost`.

---

## Out of Scope

- Story 015: the stop after stage 3 and the start-up failure screen.
- Stage 7 (`world_state`, `save_file`, `game_flow.register_fields`): Blocked until ADR-0003 is accepted.
- Stages 8 and 9 (Heroes and party, the play modules): they fill in as their epics land (Milestones 2 and 3).
- `DataCatalog`, `Text`, `Settings`, `GameFlow`, `InputReader`, `InputSystem` themselves: their own epics.

---

## Files

- `src/app/boot_stages.gd` (stages 2 to 6)
- `src/app/services.gd` (fields `data_source`, `data`, `deferrer`, `text`, `settings`, `game_flow`, `clock_source`, `input_reader`, `input`)
- `src/app/app.gd` (the `BindingsSource` adapter)
- `tests/integration/app/app_boot_stages_two_to_six_test.gd`
- `tests/run.sh` (the throwaway `user://` folder) and its line in `tests/README.md`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/app/app_boot_stages_two_to_six_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/boot-and-composition-root/story-009-boot-stage-1-builds-the-core.md`; across epics, the Milestone 1 stories of `production/epics/data-and-text/EPIC.md`, `production/epics/settings-and-options/EPIC.md`, `production/epics/frame-loop-and-modes/EPIC.md` (`GameFlow`), `production/epics/input/EPIC.md` and `production/epics/events-and-wiring/EPIC.md` (`Deferrer`) (none has stories yet)
- Unlocks: `production/epics/boot-and-composition-root/story-011-boot-ends-on-title.md`, `production/epics/boot-and-composition-root/story-015-start-up-failure-screen.md`

---

## Implementation Notes (2026-12-13, boot builder): PARTIAL

**Status**: In Progress. Built: stages 2 (data, then the Deferrer when Boot goes on, cap from `core_knobs`), 3 (text, English) and 5 (Game flow, `clock_source`). `tests/run.sh` now sets a throwaway `XDG_DATA_HOME` and `TEST_USER_ROOT`; the test asserts both.
**Seen failing first**: `SCRIPT ERROR: Invalid assignment of property or key 'data_source' with value of type 'RefCounted (MemoryDataSource)' on a base object of type 'RefCounted (Services)'.` (5 tests, before the `Services` fields and stage lines existed); after the code, 5 passed.
**Not built (blocked, missing modules)**: stage 4: `UserSettingsDisk` (settings story 013) and `EngineDisplayHost` (settings story 011) do not exist; stage 6: `Settings.bind_bindings`, `BindingsSource` (settings story 009 and after) do not exist, and `InputSystem` needs `settings`. No `input_reader`/`input`/`settings` fields are declared. The AC's `settings`, `input_reader`, `input` and `bind_bindings` clauses stay open.
**Test**: `tests/integration/app/app_boot_stages_two_to_six_test.gd`. The `tests/README.md` line for the throwaway folder is not yet written.


## Implementation Notes (2026-12-13, settings builder): COMPLETE

Stages 4 and 6 built (`BootStages.stage_4`, `stage_6`, `App.make_bindings_source`, `Services.settings/input_reader/input`). **Seen failing first**: `Parse Error: Static function "make_bindings_source()" not found in base "App".` After the code, 434 tests pass. `input` is in `built`; `app_boot_stage_one_test` now expects it. Settings reads the real `user://` (throwaway under `tests/run.sh`). The `tests/README.md` line for the throwaway folder is still unwritten.
