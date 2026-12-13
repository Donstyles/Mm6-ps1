# Story 011: `WorldStructure.arrival(arrival_id, out)` gives the transform of the held place's arrival placement of that id, and false for an id the place does not have, so Movement's `place_at` can stand the party there

> **Epic**: World structure and area loading
> **Status**: Complete
> **Layer**: Core (`src/world/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-13

## Context

Decision 4: Movement's `place_at` task resolves its arrival at its own `begin()` by `WorldStructure.arrival(arrival_id, out)`, which finds the `Placement` with `arrival = true` and that id in the held place's `manifest.placements` (ADR-0001); an id the place does not have is `FAILED` with `sys.loading.arrival_unknown` (Movement's ask), never the origin. This is what lets the party stand in the loaded place; `place_at` itself is Movement's (party-movement-and-view epic, no stories yet).

**GDD**: none (system 3 has no GDD until Milestone 2); `docs/architecture/adr-0008-scene-management-and-area-loading.md` stands in (architecture § 3.2).
**Requirement**: none of this module's own. Serves TR-movement-013 (the party placed at the arrival).
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0008: Scene management and area loading (Decision 4, Key Interfaces `arrival`, `held_place_name`); ADR-0001: How places are made (`Placement.arrival`)
**ADR Decision Summary**: ADR-0008: arrivals are marked placements of the manifest; `arrival` reads the held place only; `place_at` runs after `LoadPlaceTask` so its cell is already queryable. ADR-0001: the bake writes snapped placements with `arrival: bool`.
**ADR Version**: ADR-0008 2026-12-13 (amended 2026-12-14); ADR-0001 2026-12-12, accepted 2026-12-14
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic level); this story calls no engine server
**Engine Notes**: none beyond `Transform3D`.

**Control Manifest Rules (Core, Places and loading)**:
- Required: a whole place loads behind Loading. (ADR-0008 D2)

---

## Acceptance Criteria

- [x] **GIVEN** the test place held with placements `p/arrival/road` (arrival, at a known transform), `p/arrival/gate` (arrival) and `p/crate/1` (not an arrival), **THEN** `arrival("p/arrival/road", out)` is true with `out[0]` that transform; `arrival("p/crate/1", out)` and `arrival("p/none", out)` are false and leave `out` empty.
- [x] **GIVEN** no place held, or a place whose load is not `DONE`, **THEN** `arrival` is false for every id and `held_place_name()` is `&""` (no place) or the loading place's name (not done); 1,000 calls of `arrival` allocate nothing beyond `out`.

---

## Implementation Notes

- `sys.loading.arrival_unknown` is added to the `sys` text group here so Movement's `place_at` can fail with it; the failure itself is Movement's.
- Lead ruling needed: ADR-0008 does not say whether `arrival` answers before `DONE`. Default: false until `DONE`, since `place_at` runs after the load task.

---

## Out of Scope

- `place_at` and standing the party (party-movement-and-view epic).

---

## Files

- `src/world/world_structure.gd` (`arrival`, `held_place_name`)
- the `sys` text file (`sys.loading.arrival_unknown`)
- `tests/unit/world/world_arrival_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: the producer applied the QA lens; both criteria are pure reads with fixed fixtures. The qa-lead agent was not run, per the coordinator's brief.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/world/world_arrival_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] `tests/unit/world/world_arrival_test.gd`, 6 tests, all pass (`bash tests/run.sh world_arrival`: 6 passed; `bash tests/run.sh /world/`: 101 passed, 15 suites). `tools/ci/spine_check.sh` and `render_check.sh` find nothing in the story's files.

- Seen failing before the build: the suite ran with no `arrival` method; every call a script error ("Nonexistent function 'arrival' in base 'Node3D (WorldStructure)'"), TEST RUN FAILED.
- Break 1 (the `DONE` check removed): `test_load_not_done_arrival_is_false_and_held_name_is_the_loading_place` FAILED. Restored.
- Break 2 (the `arrival` flag check removed): `test_held_place_non_arrival_and_unknown_ids_are_false_and_leave_out_empty` and `test_a_thousand_calls_of_arrival_allocate_nothing_beyond_out` FAILED. Restored.
- Break 3 (`out` not cleared): `test_a_thousand_calls_of_arrival_allocate_nothing_beyond_out` FAILED. Restored; 6 passed.

---

## Build notes (2026-12-13)

- `WorldStructure.arrival(arrival_id, out)` (`src/world/world_structure.gd`): clears `out`; true with the placement's transform appended only when a place is held, its load is `DONE`, and its manifest has a `PlacementInfo` of that id with `arrival` true. False otherwise, `out` left empty. Reads the manifest only (no cell need be loaded, ADR-0001). `held_place_name()` was already built (story 007): `&""` with none held, the loading place's name from `LoadPlaceTask.begin()` on.
- `WorldStructure.KEY_ARRIVAL_UNKNOWN` (`&"sys.loading.arrival_unknown"`) added for Movement's `place_at` to fail with.
- The open ruling of the Implementation Notes was settled by EPIC Lead ruling 2 (2026-12-14): false until `DONE`. Built so.
- The test replaces the test place's one placement with the story's three before the harness is built; `TestPlaceMaker` is unchanged. The suite needs the harness (a real load), though it sits under `tests/unit/world/` as the story names.
- The allocation test keeps `out` holding one transform before measuring (a found call clears and appends again), so it measures nothing beyond `out`: 0 objects, 0 bytes over 4,000 calls.
- Lead ruling needed: `assets/text/en/sys.json` (outside this story's files) needs one entry, inserted after line 12 (`"sys.loading.cell_probe_failed": ...`) and before line 13 (`"sys.number.thousands_mark"`):

```json
  "sys.loading.arrival_unknown": {"words": "The way into this place could not be found.", "note": "Shown when a loading failed because the party's arrival point is not in the place it went to."},
```

  With it, `WorldStructure.KEY_ARRIVAL_UNKNOWN` can join the key list in `tests/unit/world/loading_text_keys_test.gd` (story 009's, line 9: the `for key` array). Neither is done here; the failure that uses the key is Movement's, and the story's criteria do not cover the words, so the story closes on its tests.

---

## Dependencies

- Depends on: `story-007-place-root-and-load-place-task.md`
- Unlocks: Movement's `place_at` (party-movement-and-view epic); `story-013-app-builds-world-structure-and-loads-gate-court.md`

## Lead rulings (2026-12-14, after build)

1. `sys.loading.arrival_unknown` is added to `assets/text/en/sys.json` by the lead, and `loading_text_keys_test.gd` now checks its words.
2. The test stays under `tests/unit/world/` as the story names it, though it drives a real load.
