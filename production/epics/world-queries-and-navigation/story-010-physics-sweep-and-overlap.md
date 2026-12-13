# Story 010: `sweep` stops an upright cylinder short of what it meets, leaving out one part if asked, and only `overlap` says what a cylinder stands inside

> **Epic**: World queries, bodies and navigation
> **Status**: Ready
> **Layer**: Foundation (`src/core/world_query/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

The walker moves bodies by swept cylinders and asks overlap separately, because a cast that starts inside passes (world-query spike, P9). Riding a part sweeps excluding that part; pushing lists the parts a body overlaps in `part_id` order (ADR-0010 Decisions 2, 6).

**GDD**: `docs/architecture/architecture.md` (§ 6.6). Platform module, no system GDD.
**Requirement**: none of this module's own. Serves `TR-movement-005`, `TR-movement-007`, `TR-movement-011`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: ADR-0010 Decision 2: `sweep` is 1 cast plus 1 rest info (margin `rest_margin`) when it hits; `overlap` is 1 `intersect_shape`. Key Interfaces: `sweep(feet, motion, radius, height, mask, exclude_part, out: SweepHit)`, `fraction` safe (the cylinder stops short); `overlap(feet, radius, height, mask, out_parts)` with `out_parts` sorted by `part_id`. Guideline 2: one `PhysicsShapeQueryParameters3D` per shape size; `exclude` set and cleared in the same call. Guideline 3: a cast that starts overlapping passes; only `overlap` tests overlap.
**ADR Version**: ADR-0010 2026-12-13
**ADR status check**: Accepted. Test geometry only. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `cast_motion` and `get_rest_info` on Jolt with `use_enhanced_internal_edge_removal` on; a cylinder shape, never a capsule (ADR-0010 Avoided). `intersect_shape` gives no order: sort the part ids.

**Control Manifest Rules (Core, World queries)**:
- Required: only an overlap test asks about overlap. (ADR-0010 Guidelines)
- Forbidden: capsules. (ADR-0010 Alternatives)

---

## Acceptance Criteria

*From ADR-0010 Validation 1 (`sweep` and `overlap` on two cells and one part):*

- [ ] **GIVEN** a wall chunk 2 m along +x and a part box between, **WHEN** a cylinder r 0.4 h 1.8 is swept 3 m along +x with `MASK_BODY`, **THEN** it answers the part (kind `PART`, its `part_id`), with a safe fraction leaving the cylinder short of the box and a normal from the rest info; swept again excluding that part, it answers the wall (`STATIC`); a sweep starting inside the box passes it.
- [ ] **GIVEN** a cylinder standing across two part boxes entered as `"door_b"` and `"door_a"`, **WHEN** `overlap` is asked, **THEN** it answers true with `out_parts` `["door_a", "door_b"]`, using one engine query.

---

## Implementation Notes

- Cache one `CylinderShape3D` and its query parameters per (radius, height) pair, as Guideline 2 says; nothing is made per call after the first.
- The query counter from story 009 counts casts and rest infos separately.

---

## Out of Scope

- Story 011: `ground_at`. Walker use: stories 016 onward.

---

## Files

- `src/core/world_query/physics_world_query.gd`
- `tests/integration/world_query/world_query_sweep_overlap_test.gd`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/world_query/world_query_sweep_overlap_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-009-physics-ray-masks-kinds-and-start-rule.md`
- Unlocks: `production/epics/world-queries-and-navigation/story-011-physics-ground-and-the-gap-rule.md`
