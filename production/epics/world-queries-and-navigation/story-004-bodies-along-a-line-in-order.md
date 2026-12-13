# Story 004: `bodies_along` lists the bodies a padded line meets, nearest first, ties by bearer order, the shooter left out

> **Epic**: World queries, bodies and navigation
> **Status**: Ready
> **Layer**: Foundation (`src/core/world_query/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** three bodies on a 10 m line at 7 m, 3 m and 5 m, the shooter at 0 m, **WHEN** `bodies_along` is asked excluding the shooter, **THEN** it answers the bodies at 3, 5 and 7 m in that order with their entry fractions, and not the shooter; two bodies entered at the same fraction come in bearer order.
- [ ] **GIVEN** a body whose cylinder passes 0.1 m beside the line, **WHEN** asked with `pad` 0 and with `pad` 0.15, **THEN** it is missed, then met; a body whose height band the segment passes over is missed.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-002-mover-registry-holds-bodies-in-a-grid.md`
- Unlocks: `production/epics/hits/story-012-shots-in-flight-keep-their-strike.md`, `production/epics/hits/story-015-shots-fly-and-meet-what-is-in-their-path.md`
