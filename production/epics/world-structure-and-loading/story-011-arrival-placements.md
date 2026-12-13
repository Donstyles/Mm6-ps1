# Story 011: `WorldStructure.arrival(arrival_id, out)` gives the transform of the held place's arrival placement of that id, and false for an id the place does not have, so Movement's `place_at` can stand the party there

> **Epic**: World structure and area loading
> **Status**: Ready
> **Layer**: Core (`src/world/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** the test place held with placements `p/arrival/road` (arrival, at a known transform), `p/arrival/gate` (arrival) and `p/crate/1` (not an arrival), **THEN** `arrival("p/arrival/road", out)` is true with `out[0]` that transform; `arrival("p/crate/1", out)` and `arrival("p/none", out)` are false and leave `out` empty.
- [ ] **GIVEN** no place held, or a place whose load is not `DONE`, **THEN** `arrival` is false for every id and `held_place_name()` is `&""` (no place) or the loading place's name (not done); 1,000 calls of `arrival` allocate nothing beyond `out`.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-007-place-root-and-load-place-task.md`
- Unlocks: Movement's `place_at` (party-movement-and-view epic); `story-013-app-builds-world-structure-and-loads-gate-court.md`
