# Story 013: A hit carries the ground kind of the face it struck, and the fall-out height comes from the held place

> **Epic**: World queries, bodies and navigation
> **Status**: Ready (ADR-0001 accepted 2026-12-14)
> **Layer**: Foundation (`src/core/world_query/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Footfalls, wading and deep water all read the ground kind of the face a ray or ground probe struck, through World structure's `GroundKinds` view of the held place (ADR-0010 Decision 7). The height below which a body has fallen out of the place is the place manifest's (Decision 9). Both come from ADR-0001's baked tables (ground kinds by face range, `PlaceManifest.fall_out_height`).

BLOCKED: ADR-0001 is Proposed: accept it with `/architecture-decision accept ADR-0001` once decided.

**GDD**: `docs/architecture/architecture.md` (§ 6.6). Platform module, no system GDD.
**Requirement**: none of this module's own. Serves `TR-movement-008`, `TR-behaviour-014`, `TR-feedback-024`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation; ADR-0008: Scene management and area loading; ADR-0001: How places are made (Proposed)
**ADR Decision Summary**: ADR-0010 Decision 7: the kind is read from a hit through `GroundKinds.ground_kind(body, face_index)` with `enable_ray_cast_face_index` on; `world_ground_kinds.json` holds sealed `GroundKind` rows (`id`, `footfall`, `wade`, `cannot_stand`), at least one `wade` kind and `deep_water`. Decision 9: `fall_out_height()` answers from `GroundKinds` (-INF when no place is held). ADR-0008 Key Interfaces: `GroundKinds` is the ledger's read-only view, `loaded_place.ground_view()`. ADR-0001: face ranges per chunk and part, `PlaceManifest.fall_out_height`.
**ADR Version**: ADR-0010 2026-12-13; ADR-0008 2026-12-13; ADR-0001 2026-12-12 (Proposed)
**ADR status check**: ADR-0001 Proposed. Blocked.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `face_index` on ray hits needs `physics/jolt_physics_3d/queries/enable_ray_cast_face_index` on (P8).

**Control Manifest Rules (Core, World queries)**:
- Required: real-place stories and bake data: Blocked until ADR-0001 is accepted. (ADR-0010 Depends On)

---

## Acceptance Criteria

*From ADR-0010 Validation 1 (ground kind from a face range):*

- [ ] **GIVEN** a test place whose floor chunk's face range marks one strip `wade` and the rest `stone`, and a manifest fall-out height of -50, **WHEN** rays and `ground_at` strike each strip and a part with its own kind table, **THEN** `RayHit.ground_kind` and `GroundHit.ground_kind` read `wade`, `stone` and the part's kind, and `fall_out_height()` answers -50; with no place held it answers -INF.

---

## Implementation Notes

- Fill `ground_kind` in `ray` and `ground_at` from `kinds.ground_kind(body, face_index)`; `fall_out_height` delegates to `kinds`.
- The `world_ground_kinds.json` schema (ADR-0007 row: `ident`, a `ref` to the sound table's `dotted_key`, two `flag`s; unknown kinds refused) is built here if World structure has not built it.

---

## Out of Scope

- Deep water's edge walls end to end: the deep water story (owed, see `EPIC.md`).

---

## Files

- `src/core/world_query/physics_world_query.gd`
- `tests/integration/world_query/world_query_ground_kinds_test.gd`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/world_query/world_query_ground_kinds_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-012-not-loaded-is-a-wall.md`; ADR-0001 accepted
- Other epics: `GroundKinds` and the place harness (`production/epics/world-structure-and-loading/EPIC.md`, no stories yet).
- Unlocks: the deep water story (owed)
