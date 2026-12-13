# Story 048: Any piece can be kept, yielding or swallowed, changing its outline first, and a ruin never closes a route its kept form had

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Art bible growth states, shape changes before texture. `state` on every kit piece: kept (square corners, straight props and patches), yielding (growth cards climb the lower third, corners capped and rounded, joints opened, unbroken skyline), swallowed (broken skyline, a tree through a roof, roots lifting paving, plant outweighing masonry).

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0002: The rendering path
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0002: Compatibility; grounded and plain shaders; baked light and haze colour in `CUSTOM0`; one sun; rooms on 18 light layers.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0002 2026-12-12
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** one wall in three states and one seed, **THEN** the swallowed top profile's height variance is above a set bound, the kept and yielding ones below it, and the yielding skyline never drops more than 0.1 m.
- [ ] **GIVEN** yielding, **THEN** every growth card is below a third of the piece's height.
- [ ] **GIVEN** the kept and swallowed forms of a house with a door, **THEN** navigation connectivity through the opening is at least as good in the ruin, and its `opening()` is unchanged.
- [ ] **GIVEN** fallen masonry, **THEN** it collides and each state stays within the piece's budget.

---

## Implementation Notes

- None.

---

## Out of Scope

- None.

---

## Files

- `tools/place/kit/weathering.gd`
- `tests/unit/places/kit_weathering_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/kit_weathering_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-032-broadleaf-and-birch-trees.md`
- Depends on: `production/epics/place-pipeline/story-041-kit-contract-and-ashlar-walls.md`
- Depends on: `production/epics/place-pipeline/story-042-arches-arcades-columns.md`
- Depends on: `production/epics/place-pipeline/story-043-stairs-switchbacks-terraces-retaining-walls.md`
- Depends on: `production/epics/place-pipeline/story-044-towers-keeps-ramparts.md`
- Depends on: `production/epics/place-pipeline/story-047-roofs-and-houses-three-sizes.md`
- Unlocks: `story-066-look-masonry-stairs-arches.md`
