# Story 037: A place gets a painted overcast sky and a coloured haze (blue night, brown fog, lilac valley) from presets chosen by a knob

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** `haze_preset` `brown_fog`, **THEN** the manifest's `HazeFigures` equal the preset and the place's haze colour is its `near_colour`.
- [ ] **GIVEN** a place whose sky horizon colour differs from `far_colour` by more than 12 in 255 in a channel, **THEN** the bake warns (the haze must meet the sky).
- [ ] **GIVEN** the sky dome, **THEN** it is plain-shader, casts and takes nothing, sits outside every room, and is not hidden by distance.
- [ ] **GIVEN** the three presets on one fixture, **THEN** stills are retained and differ in far colour as the table says (judged in story 065).

---

## Implementation Notes

- Lead ruling needed (overlap with period-rendering): haze figures, the sky shader and the clear colour are that epic's decisions; this story only picks values per place. If period-rendering wants presets in its own data file, this story's file moves there. Sky textures: technical-artist (as in story 029).

---

## Out of Scope

- Weather, a clock: none (the concept fixes time of day per region).

---

## Files

- `assets/data/world/haze_presets.json`
- `tools/place/kit/sky.gd`
- `tests/integration/places/place_sky_haze_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/place_sky_haze_test.gd`, must exist and pass under `bash tests/run.sh`; a retained frame in `production/qa/evidence/` where a criterion says so (a parse check is not a run).

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-010-haze-colour-and-opening-cuts.md`
- Depends on: `production/epics/place-pipeline/story-015-snapping-manifest-and-report.md`
- Unlocks: `story-038-far-forms-layers-and-landmarks.md`, `story-065-look-sky-distance-composition.md`
