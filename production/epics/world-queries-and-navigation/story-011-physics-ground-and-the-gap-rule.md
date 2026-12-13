# Story 011: `ground_at` finds ground on the middle line, and a gap narrower than the body counts as ground by the gap rule

> **Epic**: World queries, bodies and navigation
> **Status**: Complete
> **Layer**: Foundation (`src/core/world_query/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

A body stands on what is under its middle (Movement rule 9). When the middle line misses, two pairs of rays at plus and minus `gap_radius`, one along the move and one across, decide whether a narrow gap is still ground (ADR-0010 Decision 5).

**GDD**: `docs/architecture/architecture.md` (§ 6.6). Platform module, no system GDD.
**Requirement**: none of this module's own. Serves `TR-movement-005`, `TR-behaviour-014`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: ADR-0010 Decision 2: `ground_at` casts 1 ray down the middle line, layers 1 and 2 only (an edge wall is never ground); on a miss with `gap_radius > 0`, up to 4 more. Decision 5: when both rays of a pair hit, that is ground: the higher hit, its normal, `by_gap` true. A gap under `radius / sqrt(2)` (0.28 m for r 0.4) is always ground; one of `radius` or wider never is (P4: 0.3 m ground, 0.5 m not). Key Interfaces: `ground_at(at, top, bottom, gap_radius, along, out: GroundHit)`.
**ADR Version**: ADR-0010 2026-12-13
**ADR status check**: Accepted. Test geometry only. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Rays as story 009, with mask 1 | 2 regardless of the caller's mask.

**Control Manifest Rules (Core, World queries)**:
- Required: layers 1 cell chunks, 2 parts, 3 body-only walls. (ADR-0010 D1)

---

## Acceptance Criteria

*From ADR-0010 Validation 1 and Decision 5 (P4's gap figures):*

- [x] **GIVEN** two floor slabs with a straight gap between them, **WHEN** `ground_at` is asked with the middle line 0.01 m past the near slab's edge, `gap_radius` 0.4 and `along` pointing across the gap, **THEN** a 0.25 m gap answers found, `by_gap` true, at the higher slab's height; a 0.5 m gap answers not found (walked onto from its edge, P4); the middle ray and gap rays together are at most 5 engine queries.
- [x] **GIVEN** a layer 3 body-only wall whose top is under the middle line and no floor, **WHEN** `ground_at` is asked, **THEN** it answers not found; and **GIVEN** a part's top under the middle line, **THEN** found with kind `PART` and its `part_id`.

---

## Implementation Notes

- `along` is flattened and normalised; the across pair is its perpendicular in plan. With `gap_radius` 0 the call is the middle ray alone.
- `ground_kind` stays &"" until story 013.

---

## Out of Scope

- Story 012: NOT_LOADED. Story 013: ground kinds. The walker's use: stories 016 onward.

---

## Files

- `src/core/world_query/physics_world_query.gd`
- `tests/integration/world_query/world_query_ground_test.gd`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/world_query/world_query_ground_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: 18 of 18 under `bash tests/run.sh tests/integration/world_query` (45 of 45 in the folder).

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-010-physics-sweep-and-overlap.md`
- Unlocks: `production/epics/world-queries-and-navigation/story-012-not-loaded-is-a-wall.md`

---

## Completion Notes

**Completed**: 2026-12-13

- Built in `src/core/world_query/physics_world_query.gd`: `ground_at` (replacing story 009's fault stub). One engine ray down the middle line from `(at.x, top, at.z)` to `(at.x, bottom, at.z)` in `MASK_WORLD` (layers 1 and 2; the call has no mask, so a body-only wall is never ground). On a miss with `gap_radius > 0`: `along` flattened to plan and normalised, the along pair at plus and minus `gap_radius` first, then the across pair (its perpendicular in plan). A pair is ground when both rays hit: the higher hit (the ahead ray on a tie), its normal, point, body, face index, kind by RID through `MoverRegistry.part_of`, `by_gap` true. A pair stops at its first miss, so a call is 1 to 5 engine rays (counted in `ray_queries`). `top <= bottom` asks nothing and answers not found. Every field of `out` is cleared first (point at `at`); `ground_kind` stays &"" (story 013). New constant `GAP_ALONG_STILL` (-Z): the along direction when `along` has no flat part. The kept `PhysicsRayQueryParameters3D` is refilled; nothing is allocated per call beyond the engine's answer `Dictionary`.
- Probes run (Jolt 4.7.2 headless, `JoltPhysicsDirectSpaceState3D`, script in the session scratchpad): (1) a down ray starting exactly on a trimesh floor: with `hit_from_inside` on, a hit at the start with a ZERO normal; with it off (back faces on or off), the hit with its normal UP. (2) A down ray starting inside a convex box: hit at the start, zero normal, `face_index` -1 with from-inside on; a miss with it off. (3) `ScratchSpace.box_faces` boxes wind their fronts inward: with back faces off a down ray onto a box's top passes it and answers its bottom face from inside; with back faces on it answers the top, normal up. (4) The back of a one-sided ceiling seen from above is hit with back faces on, normal toward the ray (up). (5) A ray exactly on a slab's edge line hits it. So ground rays are cast back faces on, from inside off.
- Seen failing first (test before code, against the stub): `15 failed` of 17, among them `line 109: a 0.25 m gap is ground`, `line 110: found by the gap rule`, `line 111: at the higher slab's height expected 0.05 within 0.001, got 0.0`, `line 118: the middle ray and one pair expected 3, got 0`, `line 248: kind PART expected 1, got 0`, `line 249: its part id expected &"crate", got &""`, `line 225: a built `ground_at` logs nothing expected 0, got 2`. With the code, 17 of 17; an 18th test (a middle line starting exactly on the floor finds it facing up) was added after probe (1) to pin the from-inside choice.
- Broken on purpose and restored (each caught): one ray of a pair taken as ground gave `line 145: one ray of a pair on ground is not ground`; always the ahead ray gave `line 126: at the higher slab's height expected 0.1 within 0.001, got 0.0`; the lower hit gave `line 111: ... expected 0.05 within 0.001, got 0.0`; `MASK_BODY` gave `line 242: layer 3 is never ground` and `line 249: the gap rays keep to layers 1 and 2`; `along` not normalised gave `line 165: gap_radius along the flattened direction expected 30.41 within 0.001, got 30.01`; `along` not flattened gave `line 162` and `line 173`; no across pair gave `line 153: the across pair spans the gap`; `by_gap` false gave `line 110: found by the gap rule`; from-inside on gave `line 219: its normal up, not zero expected 1.0 within 0.001, got 0.0`; the gap rule run with `gap_radius` 0 gave `line 182: one engine ray expected 1, got 3`; no clearing of `out` gave `line 278: the part id is cleared expected &"", got &"crate"`.
- Query counts asserted (ADR-0013 D10): ground on the middle line 1; the 0.25 m gap along +x 3; the 0.5 m gap 3 (walked onto from its edge) and 4 (walked back toward the near slab); along the gap 4; every gap case at most 5.
- Readings (Lead ruling needed):
  1. The ground rays take no start rule (Decision 2 counts `ground_at` at 1 ray plus up to 4; the start rule's re-cast would break that count). They hit back faces but not from inside, so a middle line starting exactly on a floor finds it, normal up (probe 1), and one starting inside a convex part passes it (a placement fault; `overlap` is the test of inside).
  2. The along pair is cast before the across pair, and each pair stops at its first miss; when the along pair is ground the across pair is not cast. Decision 5 does not say which pair wins when both would hold.
  3. `along` with no flat part (zero, or straight up or down) reads as -Z (`GAP_ALONG_STILL`, facing 0), so a standing body still has the gap rule.
  4. A ray starting inside a part's closed trimesh box answers that box's bottom from inside (probe 3): ground at the box's base, kind PART. A walker never asks from inside a part (overlap catches it first); noted, not tested.
  5. A miss leaves `out.point` at `at`, `height` 0 and the rest cleared, as `NoWorldQuery` does.
- Deviations: none from the ACs.
- Owed: `NOT_LOADED` on `ground_at` (story 012); `ground_kind` (story 013); `FakeWorldQuery.ground_at` still has no gap rule (it ignores `gap_radius`): the walker's unit stories (018: gap widths, Validation 10) will need it to follow Decision 5 as built here.
- Side effect noted: `godot --import` also wrote `tests/unit/hits/hits_clock_ban_test.gd.uid` for another builder's new, untracked test; left in place.

## Lead rulings (2026-12-13)

All five "Lead ruling needed" points are accepted as built: no start rule on ground rays (budget 1 + 4), along pair before across and along wins, -Z when `along` has no flat part, a start inside a closed part box answers its bottom (to test when parts stand in places), `point` left at `at` on a miss. Owed as written: 012, 013, and `FakeWorldQuery.ground_at` following the gap rule before walker story 018.
