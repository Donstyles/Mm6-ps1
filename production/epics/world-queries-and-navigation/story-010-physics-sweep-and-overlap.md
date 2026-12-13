# Story 010: `sweep` stops an upright cylinder short of what it meets, leaving out one part if asked, and only `overlap` says what a cylinder stands inside

> **Epic**: World queries, bodies and navigation
> **Status**: Complete
> **Layer**: Foundation (`src/core/world_query/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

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

- [x] **GIVEN** a wall chunk 2 m along +x and a part box between, **WHEN** a cylinder r 0.4 h 1.8 is swept 3 m along +x with `MASK_BODY`, **THEN** it answers the part (kind `PART`, its `part_id`), with a safe fraction leaving the cylinder short of the box and a normal from the rest info; swept again excluding that part, it answers the wall (`STATIC`); a sweep starting inside the box passes it.
- [x] **GIVEN** a cylinder standing across two part boxes entered as `"door_b"` and `"door_a"`, **WHEN** `overlap` is asked, **THEN** it answers true with `out_parts` `["door_a", "door_b"]`, using one engine query.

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

**Status**: [x] Created and passing: `tests/integration/world_query/world_query_sweep_overlap_test.gd`, 12 of 12 (`bash tests/run.sh tests/integration/world_query`: 27 of 27; `tests/unit`: 1180 of 1180)

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-009-physics-ray-masks-kinds-and-start-rule.md`
- Unlocks: `production/epics/world-queries-and-navigation/story-011-physics-ground-and-the-gap-rule.md`

## Completion Notes

**Completed**: 2026-12-13

- Built in `src/core/world_query/physics_world_query.gd`: `sweep` (1 `cast_motion`, plus 1 `get_rest_info` with margin `rest_margin` on a hit; `fraction` is the cast's safe fraction; kind, part, point and normal from the rest info) and `overlap` (1 `intersect_shape`; `out_parts` cleared, each part once, inserted in String order of `part_id`, as `MoverRegistry` keeps parts). One `CylinderShape3D`, its `PhysicsShapeQueryParameters3D` and a one-RID exclude list are kept per (radius, height) and made on first use only; `exclude` is set and cleared in the same call (Guideline 2). The cylinder stands on `feet` (centre at `feet + height / 2`). Counts: `cast_queries` and `rest_queries` apart, `overlap_queries`. `cylinder_sizes()` reads how many sizes are kept (a test seam). `MoverRegistry.body_of_part(part_id) -> RID` added so `exclude_part` can be turned into the body to leave out.
- Probes run (Jolt 4.7.2 headless): (1) `cast_motion`'s safe fraction left the cylinder 0.4 to 1.6 mm short of a trimesh face (box face at 0.6: lead 0.59839; wall at 2.0: 1.99961), so it is used as is, with no skin taken off. (2) A cast starting inside a part passes it. (3) The rest info answers the nearest contact within its margin: a floor under feet within `rest_margin` answers before the part ahead, and a part the cylinder still overlaps at the stop answers before the wall that stopped it. (4) `intersect_shape` answers once per triangle contact (one part three times) and in no stable order (the same two parts came in both orders as bodies were added): ids are de-duplicated and sorted. (5) A cylinder standing exactly on a floor overlaps it (4 contacts); 1 mm up it does not.
- Seen failing first (test before code; `sweep` and `overlap` were story 009's no-hit placeholders): `line 80: the part is met`, `line 88: one rest info expected 1, got 0`, `line 167: part_id order, each once expected Array[StringName]([&"door_a", &"door_b"]), got Array[StringName]([])`, `line 178: inside the wall chunk`, and `SCRIPT ERROR: Invalid call. Nonexistent function 'cylinder_sizes'` (7 of 10 failing).
- Broken on purpose and restored: no exclude gave `line 102: excluding the part: the wall expected 0, got 1`; exclude not cleared gave `line 107: the exclusion was cleared in its own call expected &"gate", got &""`; no sort gave `line 196: ... expected [&"door_c", &"door_d"], got [&"door_d", &"door_c"]`; no de-duplication gave `got [&"door_c", &"door_c", &"door_c", &"door_d"]`; no rest info gave `line 81: kind PART expected 1, got 0`; the unsafe fraction gave `line 83: the cylinder stops short of the box (lead 0.600684)`; the cylinder centred on its feet gave `line 137: stopped at the wall, not at the part below expected at least 1.99, got 0.598...`; a new cylinder each call gave `line 211: one size seen: one cylinder expected 1, got 0`. The no-sort, no-de-duplication and centre mutants first survived, so a second pair of parts (bodies made in `part_id` order, met low) and the over-the-part sweep's stop were added.
- The test has no floor: per probe (3) a floor within `rest_margin` of the feet would answer the rest info. The start-inside sweep starts with the cylinder in the part and ends clear of it, so the rest info names the wall.
- Readings (Lead ruling needed):
  1. `MoverRegistry.body_of_part` is not in Key Interfaces; it is the one way to turn `exclude_part` into a RID.
  2. The rest info's choice (probe 3) is the engine's: a walker sweep that stands within `rest_margin` of a floor, or ends still overlapping a part it started in, reads that floor's or part's kind and normal. Decision 3 sweeps lifted, which keeps the first away; stories 016 and 017 should test both.
  3. `OVERLAP_RESULTS_MAX` is 32 (the engine's default), fixed in code as a buffer size: a cylinder touching more than 32 triangles could miss a part id. A rest info that answers nothing after a hit leaves the hit STATIC with a zero normal.
- Deviations: none from the ACs. Owed: `NOT_LOADED` on sweeps (story 012).

## Lead rulings (2026-12-13)

Every "Lead ruling needed" above is accepted as built and recorded in ADR-0010's third amendment of 2026-12-13 (start rule read by a back-faces-off re-cast; `body_of_part`; `cells` and `kinds` retyped when built). The `project.godot` physics lines are accepted; boot story 017 finds them in place.
