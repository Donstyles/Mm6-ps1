# Story 030: A waterfall is a scrolling sheet from lip to foot with a mist card at its foot, scrolled by `world_time` and never by `TIME`

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

From the gorge reference. `waterfall(line_top, drop, width)` builds a sheet on `spatial_env_fall` following the cliff face and a plain mist card at the foot on the pool. Scroll: the fall shader has no motion yet (its header says any animation comes from `world_time`); this story adds one scroll speed uniform read from the global `world_time` that the render bridge writes. `tools/ci/render_check.sh` bans `TIME`.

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

- [ ] **GIVEN** the changed `spatial_env_fall.gdshader`, **THEN** `bash tools/ci/render_check.sh` passes and the shader names `world_time`, not `TIME`.
- [ ] **GIVEN** a sheet, **THEN** its top is at the lip and its foot at the pool's surface within 0.1 m, it has no collision, and the pool under it is deep water (story 027).
- [ ] **GIVEN** the world clock running, **THEN** frames at `world_time` t and t + 0.5 differ over the sheet; with the world stopped they are identical.
- [ ] **GIVEN** the mist card, **THEN** it is wound to face the eye, `solid` false, and drawn with the plain blend shader.

---

## Implementation Notes

- Lead ruling needed: sky, haze and water shaders are period-rendering's. Default: that epic owns the shaders; this story's one-line scroll edit to `spatial_env_fall.gdshader` is made with its owner's sign-off and recorded in both epics.

---

## Out of Scope

- Splash particles, sound.

---

## Files

- `src/render/shaders/spatial_env_fall.gdshader`
- `tools/place/terrain/waterfall.gd`
- `tests/integration/places/terrain_waterfall_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/terrain_waterfall_test.gd`, must exist and pass under `bash tests/run.sh`; a retained frame in `production/qa/evidence/` where a criterion says so (a parse check is not a run).

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-027-water-ponds-rivers-deep-water.md`
- Unlocks: `story-060-high-burg-baked-and-walked.md`, `story-063-look-terrain-rock-ground-water.md`
