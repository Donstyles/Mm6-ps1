# Story 009: Game flow's schema reads its knobs and mode table from data

> **Epic**: Frame loop, clocks and modes
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (system 6 Game flow, `src/flow/`)
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Every Game flow knob and the mode table live in data (Tuning Knobs: "All of these live in data"). Boot story 010 builds Game flow from records `load_all` made at stage 2, so Game flow's `Schema` subclass must exist before that story. This is the epic's link to the data-and-text epic, which builds `Schema`, `RowSpec`, `DataCatalog` and `MemoryDataSource`.

**GDD**: `design/gdd/game-flow.md` (Tuning Knobs; rule 12; AC-31)
**Requirement**: `TR-flow-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time)*

**ADR Governing Implementation**: ADR-0007: Data, configuration and text; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0007 Decisions 2 and 7: one `Schema` subclass per module folder, declared in the module's code with `knobs_file` and `table_file` and a record maker each; App constructs it with no arguments and passes it to `load_all`; modules receive sealed records, never the catalog. ADR-0004 Appendix: `FlowTuning` and `ModeRow` are Game flow's records, loaded by ADR-0007.
**ADR Version**: ADR-0007 2026-12-12; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: ADR-0007 LOW for the JSON and file APIs; the tests use `MemoryDataSource`, no file I/O.

**Control Manifest Rules (Foundation)**:
- Required: one `Schema` subclass per module folder; a refused required file stops Boot. (ADR-0007 D2)
- Required: modules receive sealed records, never the catalog, a path or a Dictionary. (ADR-0005 D2; ADR-0007 D7)
- Forbidden: a gameplay value as a `const`. (ADR-0005 D1)
- Required: unit tests use `MemoryDataSource` and factories, no file I/O. (ADR-0007 D12)

---

## Acceptance Criteria

*From GDD AC-31:*

- [x] **GIVEN** `FlowSchema` and a `MemoryDataSource` holding Game flow's knobs file with `max_world_step` 0.05 and its mode table, **WHEN** `DataCatalog.load_all` runs and Game flow is built from the resulting `FlowTuning` and `Array[ModeRow]` with no change to code, **THEN** a 0.75 s frame at Running gives a world step of 0.05, every knob in the GDD's Tuning Knobs table but `pause_on_focus_loss` (a player option, story 035) is read with its safe range, and a value outside its range is handled as the schema declares and named in the report.

---

## Implementation Notes

*Derived from ADR-0007 Decisions 2, 5, 7 and the GDD's Tuning Knobs:*

- `src/flow/flow_schema.gd`: `class_name FlowSchema extends Schema`, `_init()` calls `super(&"flow")`; a knobs file (`flow_tuning`: `max_world_step` 0.05 to 0.20 s, `slow_max_duration` 0.1 to 3.0 s, `resume_delay` 0 to 1.0 s, `max_stack_depth` 4 to 10, `loading_stall_time` 10 to 120 s, `party_down_hold` 0.5 to 4.0 s) and a table file (`flow_modes`: the seven fields of rule 12, plus `phases`, `phase_contexts`, `phase_plates`, `choices`, `kind`, `priority`, `pause_menu`, and the 11a reasons beside it as the GDD says).
- Choose each knob's `Bad` handling from ADR-0007 Decision 5's cases; a reading the ADR leaves open goes to the technical director, not into code by guess.
- Data files under `assets/data/flow/` are story 010's; this story's tests use factory JSON in `MemoryDataSource`.
- `max_play_step` is not a knob (GDD: "Not a knob"); it stays `MAX_FRAME_TIME`.
- Cross-file checks (modes against Input's contexts, rule 12) are story 033.

---

## Out of Scope

- Story 010: the shipped data files and the combat room's rows. Story 033: refusing a bad mode row (AC-02).
- `Schema`, `DataCatalog`, `MemoryDataSource`: the data-and-text epic.

---

## Files

- `src/flow/flow_schema.gd`
- `tests/unit/flow/flow_schema_test.gd`
- `tests/support/factories/flow_factory.gd` (JSON fixtures for the two files)

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/flow/flow_schema_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-008-game-flow-writes-the-world-step.md`; across epics, the `Schema`, `DataCatalog` and `MemoryDataSource` stories of `production/epics/data-and-text/EPIC.md` (no stories yet)
- Unlocks: `production/epics/frame-loop-and-modes/story-010-milestone-one-mode-rows.md`, `production/epics/boot-and-composition-root/story-010-boot-stages-2-to-6-in-order.md`

---

## Implementation Notes (as built, 2026-12-13)

- `src/flow/flow_schema.gd`: `flow_tuning` (knobs, required) and `flow_modes` (table keyed by `mode_id`, required). Choice where the ADR left a case to the schema: every knob uses CLAMP (a right-kind value outside the GDD's safe range is held to the nearest limit and reported, one `CLAMPED` entry naming the key); a wrong kind (a fraction in `max_stack_depth`) refuses the file, as Decision 5 case b says. Flag for review if the technical director prefers REFUSE_FILE.
- Table: `context` is optional (empty when absent) and a row check refuses a mode with no phases and no context, phase contexts not one per phase, or plates that are neither none nor one per phase. `entered_from` entries are not checked against other rows (story 033). The 11a reasons stay consts in `GameFlow`, not a third data file: the story's Files list names two files only.
- `FlowFactory` gained `tuning_json`, `row_json`, `modes_json` and `files`.
- Test-first: the suite did not load before `FlowSchema` existed; two tests then failed on a factory row (Defeat's empty context) and were fixed in the factory.
