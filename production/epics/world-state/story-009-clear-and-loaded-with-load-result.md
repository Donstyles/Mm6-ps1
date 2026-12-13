# Story 009: `clear()` empties the one store in place, keeps its field table and writers, and emits `loaded` once with an empty `LoadResult`

> **Epic**: World state and object identity
> **Status**: Complete (2026-12-14)
> **Layer**: Foundation (`src/persistence/world_state/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 4
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (built; In Review)

## Context

The store is made once at Boot and no holder ever receives a new one. A new game clears it in place: `clear()` empties records, set-aside, makers' counts, loaded-cell counts and report, keeps the field table and the set of writers, and emits `loaded` with an empty report, so every holder reads its defaults on a new game as it reads its state after a load. "Try again" is as new game (ADR-0003 Decision 12; ADR-0005 Decision 5). `loaded(report: LoadResult)` is a row of ADR-0006's catalogue (`WiringCatalogue`, holder Game flow, D), and `LoadResult` is listed in `WiringCatalogue.UNBUILT_TYPES` until it exists.

`LoadResult` holds the result (`loaded`, `empty`, `newer` with its format, `refused`), which copy it came from, the format it was migrated from, and the report (Key Interfaces). `SaveFile.read` fills it later (system 27); here it exists so the signal is typed, and `clear()` sends an empty one.

**GDD**: `design/gdd/world-state-and-object-identity.md`, rules 28 and 37.
**Requirement**: none registered for this system yet (see story 001). Serves TR-flow-012 through the new-game task (later).

**ADR Governing Implementation**: ADR-0003: What a save can identify (Decision 12, "A new game clears the store in place"; Key Interfaces `clear()`, `loaded(report: LoadResult)`, `LoadResult`; Validation Criterion 14, its `clear()` half); ADR-0005: State and dependency injection (Decision 5, the `WorldState` row); ADR-0006: Event architecture (the `loaded` row)
**ADR Decision Summary**: One store refilled in place; `clear()` keeps the table and writers, empties the rest, and emits `loaded` once with an empty report; a failed read emits nothing and the scratch store never emits.
**ADR Version**: ADR-0003 2026-12-12 (amended 2026-12-13 and 2026-12-14, accepted 2026-12-14); ADR-0005 2026-12-12 (amended 2026-12-13)
**ADR status check**: Accepted, all. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic level)
**Engine Notes**: a typed signal whose argument is a global `class_name` (ADR-0005 Decision 3 rule 5).

**Control Manifest Rules (Foundation)**:
- Required: one `WorldState` from Boot to quit: `clear()` empties it in place. (ADR-0003 D12)
- Required: every type that travels in a signal is a global `class_name`. (ADR-0005 D3 rule 5)

---

## Acceptance Criteria

- [x] **GIVEN** a store with fields registered, records set, a made count, a counted cell and a report line, and a reference to it taken first, **WHEN** `clear()` is called, **THEN** the same object has no records, no counts, no counted cells and an empty report, its field table is unchanged, and a writer made before `clear()` still writes (`set_field` true).
- [x] **GIVEN** a listener on `loaded`, **THEN** one `clear()` emits `loaded` exactly once, with a `LoadResult` whose report is empty; two `clear()` calls emit twice; no other call of this epic emits `loaded`.
- [x] **GIVEN** `LoadResult.new()`, **THEN** it is a global `class_name` extending `RefCounted` with the result (`LOADED`, `EMPTY`, `NEWER`, `REFUSED`), the copy it came from, the format migrated from, the newer format, and an `Array[String]` of report lines; **AND** `WiringCatalogue.UNBUILT_TYPES` no longer lists `&"LoadResult"`, and the wiring catalogue test passes.

---

## Implementation Notes

- `src/app/wiring_catalogue.gd` is the lead's file: the one-line removal from `UNBUILT_TYPES` is made by this story with the lead's leave, as world-structure story 013 does for `BLOCKED`. Connecting `loaded` to Game flow is Game flow's story (play time), not this one.
- Lead ruling needed: ADR-0003 places `LoadResult` with `SaveFile.read` but the store's signal carries it. Default: `src/persistence/world_state/load_result.gd`, since the store needs it first; system 27's stories add what `read` fills.
- Lead ruling needed: which result an empty `LoadResult` from `clear()` carries. ADR-0003 says only "an empty report". Default: `EMPTY` (no save was read), copy `""`, formats 0, no lines.

---

## Out of Scope

- The new-game task writing the master seed after `clear()` (game-flow and save-and-load, later).
- A good read emitting `loaded` once after the swap (system 27's read story).

---

## Files

- `src/persistence/world_state/load_result.gd` (`LoadResult`)
- `src/persistence/world_state/world_state.gd` (`clear`, `signal loaded`)
- `src/app/wiring_catalogue.gd` (remove `&"LoadResult"` from `UNBUILT_TYPES`; lead's file)
- `tests/unit/persistence/world_state_clear_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: the producer applied the QA lens; identity of the object, signal counts and table equality are each observable. The qa-lead agent was not run, per the coordinator's brief.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/persistence/world_state_clear_test.gd`, must exist and pass under `bash tests/run.sh`; `tests/integration/app/app_wiring_catalogue_test.gd` still passes.

**Status**: [x] `tests/unit/persistence/world_state_clear_test.gd` created, 11 of 11 pass. `app_wiring_catalogue_test.gd` fails one test (`listed unbuilt type is still unbuilt: LoadResult`) until the lead removes `&"LoadResult"` from `UNBUILT_TYPES`; with that one line, 6 of 6 pass (verified in a scratch copy).

---

## Build notes (2026-12-14)

- Built: `src/persistence/world_state/load_result.gd` (`LoadResult`, `enum Result { LOADED, EMPTY, NEWER, REFUSED }`, `result`, `copy`, `migrated_from`, `newer_format`, `report: Array[String]`); `WorldState.signal loaded(report: LoadResult)` and `clear()`. `clear()` also empties the removal marks (they are part of the records, story 005), and keeps the required fields with the field table.
- Seen failing before the build: the suite did not load (`LoadResult` not declared), exit 3. Breaks, each restored: no `emit` failed `test_one_clear_emits_loaded_once_with_an_empty_load_result` (and 2 more); removal marks kept failed `test_clear_empties_records_marks_counts_cells_and_report_of_the_same_object`; the table emptied failed `test_clear_keeps_the_field_table_and_the_required_fields`; a non-empty report failed `test_one_clear_emits_loaded_once_with_an_empty_load_result`.
- Lead ruling needed: `src/app/wiring_catalogue.gd` line 40, `const UNBUILT_TYPES: Array[StringName] = [&"LoadResult"]` becomes `const UNBUILT_TYPES: Array[StringName] = []` (the builder may not edit `src/app/`). Default: the lead makes the edit; the story is then Complete.

## Lead rulings (2026-12-14, after build)

1. `src/app/wiring_catalogue.gd`'s `UNBUILT_TYPES` is emptied (`LoadResult` exists now): lead edit. `app_wiring_catalogue_test` passes.
2. `clear()` empties removal marks with the records and keeps the required fields with the field table: accepted.

## Dependencies

- Depends on: `story-006-make-hands-out-ids-never-used-again.md` (counts), `story-008-cells-and-unload-place.md` (cell counts)
- Unlocks: `story-010-canonical-dump.md`; Game flow's play time on `loaded`; the new-game task
