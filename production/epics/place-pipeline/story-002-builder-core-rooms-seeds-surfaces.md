# Story 002: `PlaceBuilder` records triangles under a room, a shader and a ground kind, draws chance only from `seed_for`, and fails a bad call by its name and count

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

The production rewrite of the look test's `soup.gd` (ADR-0001 Decision 3 and 12). This story is the builder's skeleton: rooms, openings, ground kinds, parts' place in the call list, seeds and the check that every surface names one of ADR-0002's shaders. Shapes are story 003.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0002: The rendering path; ADR-0007: Data, configuration and text
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0002: Compatibility; grounded and plain shaders; baked light and haze colour in `CUSTOM0`; one sun; rooms on 18 light layers.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0002 2026-12-12; ADR-0007 2026-12-13
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** place seed 7, **WHEN** `seed_for(&"east_wall")` is called in two builders and again after the global RNG is reseeded, **THEN** all three agree; another name or another place seed gives another number.
- [ ] **GIVEN** a lit triangle built with no room, **WHEN** the builder's check runs, **THEN** it fails naming the method, its count in the script and the triangle's middle (`wall #12`); a plain triangle with no room takes the place's haze colour.
- [ ] **GIVEN** a surface with a shader not in ADR-0002's table (or none), a ground kind not in `world_ground_kinds.json`, a second `open_air` room, or an `opening()` whose `n`, `u`, `v` are not unit and at right angles within 1e-4, **WHEN** the call is made, **THEN** each is refused with an error naming the call.
- [ ] **GIVEN** `room("keep")` after `room("keep", boxes...)`, **THEN** the second call makes the declared room current and declares nothing.

---

## Implementation Notes

- The shader table is data in `tools/place/builder/shader_table.gd` (names and grounded or plain), kept in step with ADR-0002's table.
- Call counters are per method; they are what error messages and the report quote.

---

## Out of Scope

- The shape calls (story 003); the room check against `room_at()` (story 009).

---

## Files

- `tools/place/builder/place_builder.gd, builder_triangle.gd, shader_table.gd`
- `tests/unit/places/place_builder_core_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/place_builder_core_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-001-place-data-classes-round-trip.md`
- Unlocks: `story-003-builder-shape-calls.md`, `story-006-weld-and-cut-at-cell-borders.md`, `story-007-the-bake-process.md`, `story-009-rooms-openings-and-light-layers.md`, `story-017-gate-court-baked-and-walked.md`, `story-020-layers-folds-and-joins.md`
