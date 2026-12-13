# Story 032: Broadleaf trees and birches are tapered trunk meshes with root ridges and leaf-cluster cards on their branches, at three sizes

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

`tree_broadleaf(height, spread, density)` and `tree_birch(...)`: a tapered `tube_path` trunk and branches, roots that start inside the trunk about a metre up and lie half in the earth (art bible, look-test finding 16), leaf-cluster cards on branch tips, and for the birch a pale trunk with seeded dark marks. Small 4 to 7 m, medium 8 to 13 m, large 14 to 20 m.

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

- [ ] **GIVEN** the three sizes, **THEN** each is within its card and triangle budget and the trunk collides (both faces) while cards do not.
- [ ] **GIVEN** a root, **THEN** it starts inside the trunk 0.8 to 1.2 m up and ends at least half buried.
- [ ] **GIVEN** every card, **THEN** it is within 1 m of a branch (nothing floats); a birch's trunk colour is paler than a broadleaf's by the table.
- [ ] **GIVEN** a tree on a slope, **THEN** its base sits on the ground within 0.05 m (snapped by the same rule as marks).

---

## Implementation Notes

- Trees cast no shadow (cells never do); the bake's sun share darkens ground under a canopy.

---

## Out of Scope

- Look (064).

---

## Files

- `tools/place/kit/tree_broadleaf.gd, tree_birch.gd`
- `tests/unit/places/kit_trees_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/kit_trees_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-031-vegetation-contract-and-budgets.md`
- Unlocks: `story-048-ruin-and-weathering-variants.md`, `story-064-look-vegetation-and-props.md`
