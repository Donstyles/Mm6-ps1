# Story 008: Sun and sky light and the share of sun are baked at every vertex over the whole place, edges are split where the share changes, and the two shadow tones are derived

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Decision 6 steps 4, 5 and 7 and ADR-0002's asks 1, 2, 6, 12: light is baked over the whole place before the cut into cells, `s` (the share of sun, 0 to 1) goes in `CUSTOM0.r`, edges across which `s` changes are split to `sun_share_edge` (0.5 m), and `shadow_keep` and `shade_light` come from open ground. The sun's direction comes from two layout knobs, `sun_yaw` and `sun_pitch`, and is written for every place.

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

- [ ] **GIVEN** a wall in one cell shading ground 20 m away in the next, **WHEN** baked, **THEN** that ground's vertices carry `s` 0 and open ground `s` 1 (rays reach the longest ray length, 90 m, across cells).
- [ ] **GIVEN** walkable ground where `s` changes, **THEN** no edge across the change is longer than `sun_share_edge`, and the report gives the longest.
- [ ] **GIVEN** a place baked as one piece and as two cells, **THEN** the light at every border vertex is equal on both sides (no step).
- [ ] **GIVEN** open ground with `s` 1, **THEN** `shadow_keep` is the largest per-channel ratio of the light without the sun part to the light with it, rounded up to 1/255, a mover's full shadow there is within 0.02 of the baked shadow and never darker; a spread over 0.02 warns; a place with no open ground takes the render-data default and the report says so.

---

## Implementation Notes

- Rays against a `TriangleMesh`: no physics server needed. Keyed seeds only, so two machines give one picture.

---

## Out of Scope

- Haze colour (story 010).

---

## Files

- `tools/place/bake/light_bake.gd, sun_split.gd, shadow_tones.gd`
- `tests/unit/places/place_light_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/place_light_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-006-weld-and-cut-at-cell-borders.md`
- Depends on: `production/epics/place-pipeline/story-007-the-bake-process.md`
- Unlocks: `story-009-rooms-openings-and-light-layers.md`, `story-010-haze-colour-and-opening-cuts.md`, `story-011-cells-written-and-packed.md`, `story-012-collision-chunks-kinds-probes-bound.md`, `story-017-gate-court-baked-and-walked.md`, `story-049-corner-and-base-darkening-baked.md`

## Lead rulings (2026-12-14, before building)

1. A place with no open ground takes `shadow_keep_default` 0.32 and `shade_light_default` 0.3, from `tools/place/data/`. These are bake figures (ruling 15).
2. Baked light is linear light, and the `shadow_keep` ratio is computed on linear light. Story 011 converts it to vertex colour, as light x 2 (period-rendering story 023, ruling 6).
3. Rays are cast against `TriangleMesh` (`create_from_faces`, `intersect_segment`). The builder probed it on 4.7.2, and it hits both faces. Record the probe in this story's Test Evidence. A unit test must catch it if it ever stops hitting back faces.
4. Draft tests are in `drafts/place_light_test.gd.txt`. Start from them.
