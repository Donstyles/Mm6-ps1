# Story 003: `clip_move` stops a body's flat move at the first body it touches and slides it once along that body

> **Epic**: World queries, bodies and navigation
> **Status**: Ready
> **Layer**: Foundation (`src/core/world_query/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Bodies are solid to one another (Movement rule 14, Creature behaviour rule 1): a moving body's flat motion is clipped against every other body whose heights overlap, then slid once along the touched circle's tangent. A creature barring the party treats the party as larger by `bar_gap`; pressing through ignores named bodies (ADR-0010 Decision 8).

**GDD**: `docs/architecture/architecture.md` (§ 6.6). Platform module, no system GDD.
**Requirement**: none of this module's own. Serves `TR-movement-009`, `TR-behaviour-007`, `TR-behaviour-009`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: ADR-0010 Decision 8: `clip_move(id, feet, motion, ignore, grow_party_by, out: ClipResult)`: a flat circle sweep against every body whose heights overlap, then one slide along the touched circle's tangent; `out` holds the fraction, the slid motion and the body touched (null when none). `grow_party_by` = `bar_gap` for a barring creature against the party; `ignore` for pressing through.
**ADR Version**: ADR-0010 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (module rating); no engine call here.
**Engine Notes**: Plain arithmetic; `ClipResult` is caller-owned and reused.

**Control Manifest Rules (Core, World queries)**:
- Required: the party and creatures live in `MoverRegistry` as cylinders. (ADR-0010 D8)
- Guardrail: results into caller-owned `out` records; no allocation. (ADR-0010 D2)

---

## Acceptance Criteria

*From ADR-0010 Validation 9 (`clip_move`):*

- [ ] **GIVEN** a body r 0.4 at the origin moving 2 m along +x and a body r 0.35 at (1.5, 0, 0) of overlapping height, **WHEN** `clip_move` is asked, **THEN** `fraction` is 0.375 (within 0.001), `touched` is that body and `slid_motion` lies along the tangent at the touch; with the other body 2 m higher (heights not overlapping) or named in `ignore`, the move is whole and `touched` is null.
- [ ] **GIVEN** the same move toward the party's body with `grow_party_by` 0.3, **WHEN** a creature's move is clipped, **THEN** it stops 0.3 m further from the party than with 0; and a body is never clipped against itself.

---

## Implementation Notes

- `src/core/world_query/clip_result.gd`; the method in `mover_registry.gd`. Only bodies in the grid squares the swept circle crosses are tested.
- "The party" is the body whose `BearerId.kind` is PARTY; `grow_party_by` applies to no other.
- One slide only: the slid motion is the rest of the motion projected on the tangent, not tested again (the walker's own pieces retest it).

---

## Out of Scope

- Story 004: `bodies_along`. Movement's and Creature behaviour's use of it: their epics.

---

## Files

- `src/core/world_query/mover_registry.gd`, `src/core/world_query/clip_result.gd`
- `tests/unit/world_query/world_query_clip_move_test.gd`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/world_query/world_query_clip_move_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-002-mover-registry-holds-bodies-in-a-grid.md`
- Unlocks: `production/epics/world-queries-and-navigation/story-016-walker-walks-flat-ground-in-pieces.md`, `production/epics/world-queries-and-navigation/story-023-parts-push-creatures-out.md`
