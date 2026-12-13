# Story 004: `bodies_along` lists the bodies a padded line meets, nearest first, ties by bearer order, the shooter left out

> **Epic**: World queries, bodies and navigation
> **Status**: Complete
> **Layer**: Foundation (`src/core/world_query/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Shots, aim and the roster's read ask which bodies a line passes through, because bodies are not in the engine and never block rays (ADR-0010 Decisions 8, 10). A shot's radius widens the line against bodies only.

**GDD**: `docs/architecture/architecture.md` (§ 6.6). Platform module, no system GDD.
**Requirement**: none of this module's own. Serves `TR-hits-004`, `TR-actions-007`, `TR-roster-011`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: ADR-0010 Decision 8: `bodies_along(from, to, pad, exclude, out_ids, out_fractions)`: every body whose cylinder grown by `pad` the segment meets, but `exclude` (the shooter), sorted by fraction, ties by bearer order. Decision 10: a shot steps with one `ray` plus one `bodies_along` with `pad` = its radius.
**ADR Version**: ADR-0010 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (module rating); no engine call here.
**Engine Notes**: `out_ids: Array[BearerId]` and `out_fractions: PackedFloat32Array` are cleared, then filled.

**Control Manifest Rules (Core, World queries)**:
- Required: bodies never block rays. (ADR-0010 D8)
- Guardrail: no allocation in the query hot path. (ADR-0010 D2)

---

## Acceptance Criteria

*From ADR-0010 Validation 9 (`bodies_along` order, ties and exclude):*

- [x] **GIVEN** three bodies on a 10 m line at 7 m, 3 m and 5 m, the shooter at 0 m, **WHEN** `bodies_along` is asked excluding the shooter, **THEN** it answers the bodies at 3, 5 and 7 m in that order with their entry fractions, and not the shooter; two bodies entered at the same fraction come in bearer order.
- [x] **GIVEN** a body whose cylinder passes 0.1 m beside the line, **WHEN** asked with `pad` 0 and with `pad` 0.15, **THEN** it is missed, then met; a body whose height band the segment passes over is missed.

---

## Implementation Notes

- Walk only the grid squares the segment's padded box crosses. The entry fraction is where the segment enters the grown cylinder (top, bottom or side); a segment starting inside counts at fraction 0.

---

## Out of Scope

- Hits' shot step (Hits story 015); Hero actions' aim; the roster's read.

---

## Files

- `src/core/world_query/mover_registry.gd`
- `tests/unit/world_query/world_query_bodies_along_test.gd`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/world_query/world_query_bodies_along_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: `tests/unit/world_query/world_query_bodies_along_test.gd`, 8 of 8 (`bash tests/run.sh tests/unit/world_query`: 52 of 52; `tests/unit`: 1111 of 1111)

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-002-mover-registry-holds-bodies-in-a-grid.md`
- Unlocks: `production/epics/hits/story-012-shots-in-flight-keep-their-strike.md`, `production/epics/hits/story-015-shots-fly-and-meet-what-is-in-their-path.md`

---

## Completion Notes

**Completed**: 2026-12-13

- Built: `MoverRegistry.bodies_along(from, to, pad, exclude, out_ids, out_fractions)` with the Key Interfaces signature. Only the grid squares of the segment's box grown by `pad` are walked (the shared `_gather` from story 003). Each body's cylinder is grown by `pad`: radius plus `pad`, feet lowered and top raised by `pad`. The entry fraction is the larger of the flat circle's and the height band's entries, clamped to [0, 1] (so top, bottom or side; 0 when starting inside), and a body is met when that is no later than the earlier exit. Both outs are cleared, then filled in order by insertion on the stored 32-bit fraction, so two equal stored fractions tie exactly and go by `BearerId.before`. `exclude` is matched by `equals()`; null leaves no body out.
- No tuning value is used; `pad` is the caller's shot radius.
- Seen failing first (test before code): `SCRIPT ERROR: Invalid call. Nonexistent function 'bodies_along' in base 'RefCounted (MoverRegistry)'.` (8 times). With the code, 8 of 8 passed at once.
- Broken on purpose and restored: no exclude gave `line 140: 0.1 m beside the line, pad 0: expected [], got [hero 1]`; no ordering gave `3, 5 and 7 m in order, the shooter left out: expected [creature 2, creature 3, creature 1], got [creature 2, creature 1, creature 3]`; no tie-break gave `set [9, 4]: expected [creature 4, creature 9], got [creature 9, creature 4]`; the gather box not grown by `pad` gave `met through the padded box's squares: expected [creature 2], got []`; the height band not grown gave `entry at the top grown by the pad [0] expected 0.35 within 0.00001, got 0.40000000596046`; heights ignored gave `0.2 m over its top: expected [], got [creature 2]`.
- Readings (Lead ruling needed):
  1. "Grown by `pad`" grows the cylinder's height band too (feet and top move out by `pad`), not only its radius; a flat cylinder, not a rounded sweep.
  2. A segment touching the grown cylinder exactly counts as met; a negative `pad` is read as 0; a null `exclude` leaves no body out.
  3. `out_fractions` is a `PackedFloat32Array` as the interface says, so fractions are stored at 32 bits; order and ties use the stored values.
- Deviations: none. Owed: nothing for this story.

## Lead rulings (2026-12-13)

Every "Lead ruling needed" above is accepted as built. Point 1 (pad grows height as well as radius) matches a shot being a ball of radius `pad` met against the cylinder.
