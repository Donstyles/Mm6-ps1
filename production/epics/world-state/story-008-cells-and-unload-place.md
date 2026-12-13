# Story 008: The store counts a place's loaded cells and clears its lost-on-unload state only when the last cell unloads: `cell_loaded`, `cell_unloaded`, `unload_place`

> **Epic**: World state and object identity
> **Status**: Complete
> **Layer**: Foundation (`src/persistence/world_state/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 4 (pulled forward for world-structure story 014)
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-13 (built test-first; 10 of 10 tests pass)

## Context

Lost-on-unload fields are never written to a save; they are cleared for the records whose `place` is the place that unloads. A thing with only fields of this class (a summoned creature) is removed with them. **The unit is the place, not the cell**: the store is told when each cell of a place loads and unloads, and clears a place's lost-on-unload state only when the last of its cells unloads; cells coming and going within a place clear nothing (ADR-0003 Decision 3; spike finding 6). `cell_loaded(place, cell)` of a cell already counted does nothing, with no fault and no second count; `cell_unloaded(place, cell)` of the last cell unloads the place (Key Interfaces; Validation Criterion 13).

World structure calls `cell_loaded` per cell at `LoadPlaceTask` `DONE`, and `cell_unloaded` per cell in `LeavePlaceTask` slice 2, after the collect; a silent free (teardown, or a retry's `begin()` of an unplayed place) tells the store nothing (ADR-0008 Decision 9; ADR-0003 "Not decided here"). That side is world-structure story 014.

**GDD**: `design/gdd/world-state-and-object-identity.md`, rules 16 and 24.
**Requirement**: none registered for this system yet (see story 001).

**ADR Governing Implementation**: ADR-0003: What a save can identify (Decision 3, "Lost on unload"; Key Interfaces `cell_loaded`, `cell_unloaded`, `unload_place`; "What this record assumes of systems 3, 26 and 27", rows 2 and 4; Validation Criterion 13, its cell half); ADR-0008: Scene management and area loading (Decision 9)
**ADR Decision Summary**: The store keeps a loaded-cell count per place; the last `cell_unloaded` of a place runs `unload_place`, which clears the UNLOAD fields of every record in that place and removes records whose kind has only UNLOAD fields.
**ADR Version**: ADR-0003 2026-12-12 (amended 2026-12-13 and 2026-12-14, accepted 2026-12-14); ADR-0008 2026-12-13 (amended 2026-12-14)
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic level); plain data
**Engine Notes**: none. A cell is named by World structure's `cell_id: String` (`WorldStructure.cell_loaded(place_name: StringName, cell_id: String)`).

**Control Manifest Rules (Core, Places and loading)**:
- Required: store calls, `set_place` and moving a record's place go through the `FieldWriter` that `register` returned. (ADR-0008 D4, D9; ADR-0003 Key Interfaces)

---

## Acceptance Criteria

- [x] **GIVEN** place `gorge` with cells `c0`, `c1`, `c2` loaded and a record `gorge/wolf/1` of kind `wolf` (`stood: Vector3` UNLOAD, `wounds: int` KEPT), **WHEN** `cell_unloaded(&"gorge", "c0")` then `"c1"`, **THEN** `stood` is still set; **WHEN** `"c2"` unloads, **THEN** `stood` reads the default and `wounds` keeps its value (Validation Criterion 13; spike finding 6).
- [x] **GIVEN** a made record `gorge/creature/shaman#summon#1` of kind `summon` (only UNLOAD fields) placed in `gorge` with `set_place`, and `game/party#drop#1` placed in `vale`, **WHEN** `gorge`'s last cell unloads, **THEN** the summon's record is gone (`ids_by_kind(&"summon")` is `[]`), the drop in `vale` is untouched, and every field of every record of another place reads the same as before.
- [x] **GIVEN** a one-cell place `p` and `cell_loaded(&"p", "c0")` called twice, **THEN** the second call logs no fault and counts nothing; one `cell_unloaded(&"p", "c0")` still unloads `p`.
- [x] **GIVEN** `cell_unloaded` of a cell that was never counted, **THEN** nothing is cleared and one fault is logged; **AND** `unload_place(&"gorge")` called directly clears `gorge`'s UNLOAD state and empties its cell count.

---

## Implementation Notes

- Lead ruling needed: "A thing with only fields of this class is removed with them" (Decision 3) can be read per kind or per record. Default: per kind: a record whose kind registers no KEPT or REST field is removed at `unload_place`; a record of a mixed kind stays, with its UNLOAD fields cleared, even if it held no other field. A removal mark (story 005) is never removed by an unload.
- Lead ruling needed: `cell_unloaded` of a cell not counted. ADR-0003 is silent; world structure never sends one (it calls the store only from `DONE`). Default: one fault, nothing cleared, as criterion 4.
- Records with place `&""` (made or game-wide, not yet placed) are never cleared by an unload (story 004's default).

- Built (2026-12-13): `WorldState.cell_loaded(place: StringName, cell: String)`, `cell_unloaded(place, cell)` and `unload_place(place)`, each returning `void` (Key Interfaces gives no return type; `WorldStructure.cell_loaded` returns none either). The counts are `WorldState._loaded_cells` (place to a set of cell ids), so a cell counted twice counts once with no fault. `cell_unloaded` of the last counted cell calls `unload_place`, which empties the place's cell set, clears the `unload` table of every record whose place is `place`, and erases (with no removal mark) every such record whose kind registers no KEPT or REST field, per the per-kind ruling; a mixed kind's record stays even when emptied. Removal marks hold no place and are never touched; records with place `&""` never match a place, since `&""` cannot name one. The makers' counts are untouched (a test checks it). Beyond the criteria: a place that cannot be named (`&""`, `game`, `/` or `#` in it, story 005's rule) or an empty cell logs one fault and changes nothing, in all three calls. These are not writes through a writer, so a fault here writes no report line (the report holds refused writes). `unload_place` of a place with no records or no counted cells is no fault.
- Lead ruling needed: `cell_loaded`, `cell_unloaded` and `unload_place` refuse a place that cannot be named (empty, `game`, holding `/` or `#`) and an empty cell with one fault and no change, and write no report line (they are not writes through a writer). Default: accepted as built; world-structure story 014 never sends such a call.

---

## Out of Scope

- The calls from `LoadPlaceTask` and `LeavePlaceTask` (world-structure story 014).
- Clearing by cell (ADR-0003's assumptions table: a revision of Decision 3 if ever needed).

---

## Files

- `src/persistence/world_state/world_state.gd` (`cell_loaded`, `cell_unloaded`, `unload_place`, the loaded-cell counts)
- `tests/unit/persistence/world_state_cells_and_unload_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: the producer applied the QA lens; the three-cell case is the spike's finding 6 restated as a test. The qa-lead agent was not run, per the coordinator's brief.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/persistence/world_state_cells_and_unload_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: 10 tests, 10 passed (`bash tests/run.sh world_state_cells_and_unload`)

---

## Dependencies

- Depends on: `story-004-ids-records-and-reads.md`, `story-005-a-writer-writes-only-its-own-kinds.md` (`set_place` for made records)
- Unlocks: world-structure `story-014-store-collect-and-place-tasks.md` (criteria 1 to 3)
