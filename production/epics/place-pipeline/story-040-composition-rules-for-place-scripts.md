# Story 040: A place script can require that a path leads the eye to a landmark and that each layer of distance is paler, and the bake checks both

> **Epic**: Place pipeline
> **Status**: Done
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-18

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

- [x] **GIVEN** a road whose tangent is within `lead_angle` (35 degrees) of the landmark's bearing at 70 percent or more of its samples and from which the landmark is visible there, **THEN** `lead_path` passes; a road turning away fails or warns naming the stretch.
- [x] **GIVEN** layers where one is darker than a nearer one, **THEN** `paler_layers` names it.
- [x] **GIVEN** a tree on the line from an overlook to a landmark's top, **THEN** `clear_overlook` names the tree.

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

**Status**: [x] Created and passing (4543 tests)

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-034-bushes-grass-reeds-flowers-lily-pads.md`
- Depends on: `production/epics/place-pipeline/story-038-far-forms-layers-and-landmarks.md`
- Unlocks: `story-058-hill-town-baked-and-walked.md`, `story-065-look-sky-distance-composition.md`

## Lead rulings (2026-12-18, at start)

1. **Three calls on the builder, each with a `require_` twin.** `lead_path(road_name, landmark_name)`, `paler_layers(names)`, `clear_overlook(anchor_name, landmark_name)` warn in the bake report; `require_lead_path`, `require_paler_layers`, `require_clear_overlook` fail the bake. One class, `PlaceKitComposition` in `tools/place/kit/composition.gd`, holds the checks as pure functions over points, layers and triangles; the builder only records what the script asked and the build step runs them after the pieces are laid.
2. **Build on story 038, do not copy it.** `PlaceKitLandmark` already has the overlook ray and `PlaceKitFarLayer` the layer luminance. `clear_overlook` uses the same ray; story 038's automatic overlook check stays as it is. `paler_layers` reads `mean_luminance` and names every layer that is not paler than the nearer one (no minimum step; the step rule is story 038's).
3. **`lead_path`.** Samples the road's centre line every `lead_sample_metres` (4) at `lead_eye_height` (1.6) over the ground. A sample counts when the tangent toward the road's far end is within `lead_angle` (35 degrees) of the landmark's bearing in plan and the ray from the eye to the landmark's top is clear. Passing needs `lead_share` (0.7) of samples. The road is walked toward the landmark: of its two directions, the one whose end is nearer the landmark. A failure names the longest run of samples that do not count, by its start and end distance along the road in metres.
4. **What blocks a ray.** The place's laid triangles, including far-detail cards of trees and bushes by their boxes, so foliage blocks. The blocker is named by its piece name (the tree's name for criterion 3). A far form or far layer never blocks.
5. **Knobs** in `tools/place/data/place_composition_knobs.json`: `lead_angle`, `lead_sample_metres`, `lead_eye_height`, `lead_share`.
6. **Proving ground.** `terrain_proving` is at its bake cap and gets nothing new but calls: `lead_path` for its road toward the ruin (report the share it scores; it may warn), `paler_layers` on its four layers, `clear_overlook` from `crest_overlook` to the ruin. All three in the warning form, so the place bakes whatever they say. The report lines go in the hand-back.
7. **Tests:** `tests/unit/places/kit_composition_test.gd` on fixtures: a straight road at a landmark passes, a road turning away is named by its stretch, a hill between hides it, a darker far layer is named, a tree on the line is named by its piece name, each `require_` form fails where the plain form warns. One integration test asserts `terrain_proving`'s report carries the three lines.
8. **Evidence:** none to shoot; the checks change no picture. Type is Logic.

## Lead rulings (2026-12-18, closing)

9. **Rulings 1 to 8 are met.** `terrain_proving` reports: its track leads the eye to the ruin at 19 of 29 samples (0.66 against 0.70, a warning; the ridge hides the ruin from 12 m to 44 m along it), its four layers each paler than the nearer, and the ruin in clear sight from `crest_overlook`.
10. **Accepted readings:** one blocking box per card or sprite call; terrain named by its call label; an asking that names something the place lacks fails the bake in both forms; `road_line(name, points)` for roads the terrain did not lay.
11. **Follow-ups:** `paler_layers` for a layer with no `from` measures from the laid triangles' box, not the cells'; a unit test that `terrain` records its roads; terrain pieces carrying a name so a blocker reads better than `terrain #1`.
12. **Done.** 4543 tests.
