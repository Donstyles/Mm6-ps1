# Story 037: A place gets a painted overcast sky and a coloured haze (blue night, brown fog, lilac valley) from presets chosen by a knob

> **Epic**: Place pipeline
> **Status**: Done
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-18

## Context

The references' strong coloured haze and heavy skies. `HazeFigures` already live in the manifest (reach, curve, most, tone span, near and far colours, ADR-0001 table and ADR-0002 Decision 9) and the render bridge already writes them as globals on `place_loaded` (period-rendering story 029). This story adds `assets/data/world/haze_presets.json` (`night_blue`, `brown_fog`, `lilac_valley`, `clear_green`), a knob `haze_preset` on the layout root that fills the manifest's figures, and a sky: a dome on `spatial_env_sky` with a per-place painted texture and `horizon_soft`. No shader changes.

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

- [x] **GIVEN** `haze_preset` `brown_fog`, **THEN** the manifest's `HazeFigures` equal the preset and the place's haze colour is its `near_colour`.
- [x] **GIVEN** a place whose sky horizon colour differs from `far_colour` by more than 12 in 255 in a channel, **THEN** the bake warns (the haze must meet the sky).
- [x] **GIVEN** the sky dome, **THEN** it is plain-shader, casts and takes nothing, sits outside every room, and is not hidden by distance.
- [x] **GIVEN** the three presets on one fixture, **THEN** stills are retained and differ in far colour as the table says (judged in story 065).

---

## Implementation Notes

- Lead ruling needed (overlap with period-rendering): haze figures, the sky shader and the clear colour are that epic's decisions; this story only picks values per place. If period-rendering wants presets in its own data file, this story's file moves there. Sky textures: technical-artist (as in story 029).

---

## Out of Scope

- Weather, a clock: none (the concept fixes time of day per region).

---

## Files

- `tools/place/data/place_haze_presets.json` (moved by ruling 1)
- `tools/place/kit/sky.gd`
- `tests/integration/places/place_sky_haze_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/place_sky_haze_test.gd`, must exist and pass under `bash tests/run.sh`; a retained frame in `production/qa/evidence/` where a criterion says so (a parse check is not a run).

**Status**: [x] Created and passing (4487 tests, 2026-12-18)

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-010-haze-colour-and-opening-cuts.md`
- Depends on: `production/epics/place-pipeline/story-015-snapping-manifest-and-report.md`
- Unlocks: `story-038-far-forms-layers-and-landmarks.md`, `story-065-look-sky-distance-composition.md`

## Lead rulings (2026-12-18, at start)

1. **Presets file.** The presets live at `tools/place/data/place_haze_presets.json`, not under `assets/data/world/` (the Boot data catalog scans that folder; only the bake reads presets, the game reads the manifest's figures). This replaces the path in the story's text and Files list. Presets: `night_blue`, `brown_fog`, `lilac_valley`, `clear_green`, and `overcast_grey` (today's look, so existing places need not change). Each holds every field of `HazeFigures` plus the sky's horizon and zenith colours and the sky texture's name. Period-rendering owns the meaning of the figures and the shader; this file only picks values.
2. **The knob.** `haze_preset` is a metadata knob on the layout root. A layout without it bakes exactly as today: no existing place's manifest, haze or signed still may change. An unknown preset fails the bake naming it and listing the known ones.
3. **Sky.** `tools/place/kit/sky.gd` builds a dome on `spatial_env_sky`, read first to see exactly what it takes (texture, `horizon_soft`, how it stays outside haze and distance). No shader change; if the shader cannot do what criterion 3 asks, hand back with what is missing. The dome is plain-shader, casts and takes nothing, has no collision, belongs to no room, and is not hidden by distance or by culling of cells (say how the manifest and the game's loader carry it: a place-level mesh beside the cells, loaded once, is the expected shape; look at how story 038's far forms are meant to be carried and at `src/render/far_picture.gd`, and do not build a second mechanism if one exists).
4. **Sky textures** are drawn by `tools/art/sky_tiles.py`: one painted overcast sky per preset, small (256 by 128), heavy soft cloud bands, colour from the preset's horizon and zenith, muted. Original images, nothing fetched.
5. **The haze must meet the sky.** The bake warns when the sky's horizon colour differs from the haze `far_colour` by more than `sky_haze_gap_max` (12 in 255) in any channel; the knob is in `place_bake_knobs.json`. The shipped presets do not warn.
6. **Proving ground.** `terrain_proving` (the largest open place, with long sights) gains `haze_preset = "brown_fog"` and a sky. It has no signed still. The three coloured presets are shot on it for criterion 4 by baking it three times to scratch folders with the preset overridden by a `bake_place.gd` option `--haze-preset` (added by this story); the committed layout keeps `brown_fog`.
7. **Tests:** `tests/integration/places/place_sky_haze_test.gd` covers criteria 1 to 3 on the baked place and fixtures; a unit test covers the preset reader's refusals. Each seen failing.
8. **Evidence:** four retained 960x540 frames you have read yourself, one long view of `terrain_proving` under each of `night_blue`, `brown_fog`, `lilac_valley` and `clear_green`, from the same eye, with the far ridge and the sky in frame, plus a line in the hand-back giving each frame's mean far-ground colour and sky-horizon colour.
9. The wood, prop, zone and gate places are not touched. Report each place's bake seconds.

## Lead rulings (2026-12-18, after the first hand-back)

The bake side is accepted and committed: presets, the knob, the dome scene beside the cells, `sky_path` in the manifest, the gap warning, the tests and the four frames (the lead read `brown_fog`). The story stays open for one thing.

10. **The game must show the sky.** When a place loads, the game loads `manifest.sky_path` once and draws it by the existing far-picture path, with no second mechanism: the dome's `sky_tex` goes to `FarPicture.set_sky_texture`, its `horizon_soft` to the far dome's material (add the small setter), and the place's own dome mesh is not added if the far picture's dome already draws that texture (one dome, not two). A place with no `sky_path` shows what it shows today. Leaving a place clears it. This touches `src/world` (the loader) and `src/render` (the bridge or far picture); follow their existing seams and signals (`place_loaded`), `.connect(` only in `src/app`.
11. **Test:** an integration test loads a baked fixture place with a sky through the game's own loading path and holds that the far picture carries the preset's texture and softness, then that a place without one restores the default; seen failing. A retained frame from the game's own view (not the shot rig) of `terrain_proving` under `brown_fog` goes in the evidence folder if the game can be started on that place headless under xvfb with what exists; if it cannot, say what is missing.
12. **`assets/art/world/README.md`** is corrected to say the sky pictures live in `assets/art/world/sky/`.
13. **Follow-ups (not this story):** a preset sets haze and sky, not light, so `night_blue` shows daylight ground under a night sky; a light tint per preset belongs with the light bake and look story 065. Near haze under 30 m for the short-reach presets is for period-rendering to judge. `terrain_proving` is too small for its ridge to sink into the haze. Stale frames of `terrain_proving` in stories 027 and 029.

## Lead rulings (2026-12-18, at close)

14. **Accepted.** Rulings 10 to 12 are met. The game loads the sky with the place and draws it through the far picture; the lead read the game-view frame (the game's own App on `terrain_proving`, brown overcast meeting the haze at the pass, no seam).
15. **Accepted choices:** the bridge polls the view each `present` so leaving needs no wiring; `show_world_sky(false)` frees the mesh because `render_check.sh` forbids hiding in `far_picture.gd`; a `sky_path` that names no file or a scene that is not a sky fails the load.
16. **Follow-ups:** `PlaceCatalog.load_all` does not check the sky file exists; no unit test of `PlaceSky.read` alone; the sky is applied even when `_apply_place` faults; a bridge with no far picture draws no sky.
