# Story 011: `ground_at` finds ground on the middle line, and a gap narrower than the body counts as ground by the gap rule

> **Epic**: World queries, bodies and navigation
> **Status**: Ready
> **Layer**: Foundation (`src/core/world_query/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** two floor slabs with a straight gap between them, **WHEN** `ground_at` is asked with the middle line 0.01 m past the near slab's edge, `gap_radius` 0.4 and `along` pointing across the gap, **THEN** a 0.25 m gap answers found, `by_gap` true, at the higher slab's height; a 0.5 m gap answers not found (walked onto from its edge, P4); the middle ray and gap rays together are at most 5 engine queries.
- [ ] **GIVEN** a layer 3 body-only wall whose top is under the middle line and no floor, **WHEN** `ground_at` is asked, **THEN** it answers not found; and **GIVEN** a part's top under the middle line, **THEN** found with kind `PART` and its `part_id`.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-010-physics-sweep-and-overlap.md`
- Unlocks: `production/epics/world-queries-and-navigation/story-012-not-loaded-is-a-wall.md`
