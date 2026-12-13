# Story 021: The bake computes, once, which rooms and open-air sectors can be seen from which, conservatively, and writes the table into the manifest

> **Epic**: Place pipeline
> **Status**: Blocked
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

The owner wants nothing drawn that is above or below the eye and not shown by an opening. ADR-0001's rooms are scripted boxes with one open-air room, so a large outdoor area is one room and gives no culling. Default: the table is over **visibility cells**, each room plus the open air cut into sectors of `visibility_sector` (bake data, 32 m to start), portals being the openings and the open sector borders; the manifest gains `visibility: PackedByteArray` (bitset rows) and `visibility_cells`.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0002: The rendering path
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0002: Compatibility; grounded and plain shaders; baked light and haze colour in `CUSTOM0`; one sun; rooms on 18 light layers.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0002 2026-12-12
**ADR status check**: Blocked: rests on the technical director's answer on rooms, visibility and activity: ADR-0001 holds rooms and openings only, and ADR-0002 Decision 12's world camera draws every room layer. An amendment or new record is being written; this story is re-read against it. Not a Proposed ADR yet: the record does not exist.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** a stacked fixture (a floor, a floor below joined by one stairwell opening), **THEN** the lower floor is not in the upper floor's row except through the stairwell's portal, and is when the eye stands at the stairwell.
- [ ] **GIVEN** 10,000 seeded sight lines from eye points in each cell, **THEN** every line that reaches a point in another cell with no blocking triangle has that cell in the start cell's row (zero misses: the table may over-show, never hide a seen thing).
- [ ] **GIVEN** the same sources baked twice, **THEN** the table is identical, and the report gives its size and the mean number of cells visible from a cell.

---

## Implementation Notes

- Lead ruling needed: granularity, and that the table sits in the manifest (EPIC).

---

## Out of Scope

- Drawing (022); creature think rules (Creature behaviour's).

---

## Files

- `tools/place/bake/visibility.gd`
- `src/world/place_data/place_manifest.gd (field)`
- `tests/unit/places/place_visibility_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/place_visibility_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-009-rooms-openings-and-light-layers.md`
- Depends on: `production/epics/place-pipeline/story-013-navigation-per-size-class.md`
- Depends on: `production/epics/place-pipeline/story-020-layers-folds-and-joins.md`
- Unlocks: `story-022-drawing-follows-the-table.md`
