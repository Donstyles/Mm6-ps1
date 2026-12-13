# Story 040: A place script can require that a path leads the eye to a landmark and that each layer of distance is paler, and the bake checks both

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Shared by the owner's references: the path leads the eye to a far tower, shrine or building in the mist; each layer further back is paler. `lead_path(line, landmark)` samples eye points along the line (every 4 m, eye height 1.6 m); `paler_layers(names)` reads story 038's layer luminance; `clear_overlook(anchor, landmark)` requires nothing between the eye and the landmark's top. Guidance warns, and a `require_` form fails.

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

- [ ] **GIVEN** a road whose tangent is within `lead_angle` (35 degrees) of the landmark's bearing at 70 percent or more of its samples and from which the landmark is visible there, **THEN** `lead_path` passes; a road turning away fails or warns naming the stretch.
- [ ] **GIVEN** layers where one is darker than a nearer one, **THEN** `paler_layers` names it.
- [ ] **GIVEN** a tree on the line from an overlook to a landmark's top, **THEN** `clear_overlook` names the tree.

---

## Implementation Notes

- Rays go against the baked collision plus cards' boxes, so foliage counts as blocking.

---

## Out of Scope

- None.

---

## Files

- `tools/place/kit/composition.gd`
- `tests/unit/places/kit_composition_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/kit_composition_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-034-bushes-grass-reeds-flowers-lily-pads.md`
- Depends on: `production/epics/place-pipeline/story-038-far-forms-layers-and-landmarks.md`
- Unlocks: `story-058-hill-town-baked-and-walked.md`, `story-065-look-sky-distance-composition.md`
