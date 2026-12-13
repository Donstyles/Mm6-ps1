# Story 003: `clip_move` stops a body's flat move at the first body it touches and slides it once along that body

> **Epic**: World queries, bodies and navigation
> **Status**: Complete
> **Layer**: Foundation (`src/core/world_query/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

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

- [x] **GIVEN** a body r 0.4 at the origin moving 2 m along +x and a body r 0.35 at (1.5, 0, 0) of overlapping height, **WHEN** `clip_move` is asked, **THEN** `fraction` is 0.375 (within 0.001), `touched` is that body and `slid_motion` lies along the tangent at the touch; with the other body 2 m higher (heights not overlapping) or named in `ignore`, the move is whole and `touched` is null.
- [x] **GIVEN** the same move toward the party's body with `grow_party_by` 0.3, **WHEN** a creature's move is clipped, **THEN** it stops 0.3 m further from the party than with 0; and a body is never clipped against itself.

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

**Status**: [x] Created and passing: `tests/unit/world_query/world_query_clip_move_test.gd`, 12 of 12 (`bash tests/run.sh tests/unit/world_query`: 52 of 52; `tests/unit`: 1111 of 1111)

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-002-mover-registry-holds-bodies-in-a-grid.md`
- Unlocks: `production/epics/world-queries-and-navigation/story-016-walker-walks-flat-ground-in-pieces.md`, `production/epics/world-queries-and-navigation/story-023-parts-push-creatures-out.md`

---

## Completion Notes

**Completed**: 2026-12-13

- Built: `src/core/world_query/clip_result.gd` (`ClipResult extends RefCounted`: `fraction`, `slid_motion`, `touched`, plus `set_whole()`), and `MoverRegistry.clip_move(id, feet, motion, ignore, grow_party_by, out)` with the Key Interfaces signature. The mover's radius and height are its registered ones; `feet` is where it stands now. Only bodies in the grid squares the swept circle's box crosses (grown by the mover's radius plus `grow_party_by`) are tested, gathered once each into a reused list (`_gather`, no allocation once warm). Each is skipped when it is the mover, is named in `ignore`, or its height band does not overlap (touching is not overlapping). The circle entry is solved exactly; the smallest fraction wins, ties by `BearerId.before`. `slid_motion` is the rest of the motion with its part along the touch normal removed (height part kept), not tested again.
- No tuning value is used: the call needs no skin, because a body already touching another is stopped at fraction 0 only when moving into it and is not held when moving away, which also absorbs rounding at an exact touch. `grow_party_by` is the caller's `bar_gap`.
- Seen failing first (test before code): `SCRIPT ERROR: Parse Error: Could not find type "ClipResult" in the current scope.`; after the empty record: `SCRIPT ERROR: Invalid call. Nonexistent function 'clip_move' in base 'RefCounted (MoverRegistry)'.` (12 times). First run with code: 11 of 12; the self test's fixture left the first half's body in the party's path (a test fault, fixed by removing it).
- Broken on purpose and restored: no self skip gave `line 177: the move is whole expected 1.0 within 0.001, got 0.0`; the party grow on every body gave `line 109: a hero's body is not grown expected 0.375 within 0.001, got 0.225`; heights ignored gave `line 177: the move is whole expected 1.0 within 0.001, got 0.375`; no slide projection gave `line 50: head on, the slid motion lies along the tangent ... got -1.25`; tie by `<=` gave `line 148: set [4, 5]: touched: expected creature 4, got creature 5` and by `<` `set [5, 4]: ... got creature 5`. The tie mutants first survived (the grid's order happened to agree), so the tie test now sets the two bodies in both orders.
- Readings (Lead ruling needed):
  1. An `id` with no body answers the whole move (fraction 1, nothing touched); the walker is expected never to ask for one.
  2. `motion`'s height part is not swept (heights are compared at `feet`); it is kept in `slid_motion`'s projection.
  3. Nothing touched: `slid_motion` is zero (the body moves `motion * fraction + slid_motion` in every case).
  4. Height bands that only touch (one body's top at the other's feet) do not overlap; a negative `grow_party_by` is read as 0.
  5. A move that starts overlapping a body and goes into it answers fraction 0 and slides along the tangent at the current place; one moving out of it is free.
- Deviations: none. Owed: nothing for this story.

## Lead rulings (2026-12-13)

Every "Lead ruling needed" above is accepted as built. One addition for 003 point 2: the vertical part of `motion` is left to the ground view (story 006) and Movement; if a falling body must be stopped by another body, the Movement story that needs it reopens this.
