# Story 008: Sun and sky light and the share of sun are baked at every vertex over the whole place, edges are split where the share changes, and the two shadow tones are derived

> **Epic**: Place pipeline
> **Status**: Complete
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-13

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

- [x] **GIVEN** a wall in one cell shading ground 20 m away in the next, **WHEN** baked, **THEN** that ground's vertices carry `s` 0 and open ground `s` 1 (rays reach the longest ray length, 90 m, across cells).
- [x] **GIVEN** walkable ground where `s` changes, **THEN** no edge across the change is longer than `sun_share_edge`, and the report gives the longest.
- [x] **GIVEN** a place baked as one piece and as two cells, **THEN** the light at every border vertex is equal on both sides (no step).
- [x] **GIVEN** open ground with `s` 1, **THEN** `shadow_keep` is the largest per-channel ratio of the light without the sun part to the light with it, rounded up to 1/255, a mover's full shadow there is within 0.02 of the baked shadow and never darker; a spread over 0.02 warns; a place with no open ground takes the render-data default and the report says so.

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

**Status**: [x] Created and passing, 2026-12-13: `tests/unit/places/place_light_test.gd`, 14 tests (the draft's 13 and one for ruling 3).

- Seen failing first: `SCRIPT ERROR: Parse Error: Could not find type "PlaceLightKnobs" in the current scope.` (`place_light_test.gd`), before any code.
- Deliberate break: `shadow_keep` rounded to the nearest 1/255 in place of up. `test_open_ground_in_full_sun_gives_shadow_keep_rounded_up_never_darker_and_within_0_02` failed; restored, it passes.
- Ruling 3's probe: `TriangleMesh.create_from_faces` and `intersect_segment` on 4.7.2 hit one floor quad from above (front) and from below (back), and miss beside it. `test_a_triangle_mesh_ray_hits_a_face_from_the_front_and_from_the_back` fails if it ever stops hitting back faces.
- Criterion 1: the wall at x 40 to 44 (cell 0) gives `s` 0 to every floor vertex at x 64 to 70 (cell 1); with a 10 m ray the same ground is lit, so the ray length is the figure. Criterion 2: after the walkable split no walkable edge across a change is over 0.5 m, area kept, no T-junction; the report gives the longest. Criterion 3: every floor vertex on x = 64 has one light on both sides, and every floor corner matches the one-piece bake within 1e-5. Criterion 4: flat open ground gives the per-channel ratio rounded up, within 0.02 and never darker; the tall wall's spread warns; no open ground takes 0.32 and 0.3 with a report line each.
- In the bake: steps `light`, `sun_split_walkable`, `sun_split_other` and `shadow_tones`; the manifest gets `sun_direction`, `shadow_keep` and `shade_light`; `bake_mesh.res` gets each corner's `s` and light, compared by `bake_process_test.gd` across two bakes. The fixture court bakes in under 1 s (light 48 ms, walkable split 339 ms, 1364 vertices added).
- Checks: `bash tests/run.sh` 2120 passed; `tests/support/selfcheck.sh` passed; `tools/ci/spine_check.sh .` clean; `tools/ci/part_id_check.sh` 0 refused.

**Built beyond the file list**: `tools/place/bake/place_light_knobs.gd` (`PlaceLightKnobs`) and `tools/place/data/place_light_knobs.json` (ray length, ray counts, sky and sun colours, `sun_share_edge`, the tone figures, and story 009's `room_box_slack` and `room_nudge`); `BakeMesh.corner_share`, `corner_sky`, `corner_sun` and `corner_light()`. Light is per corner, not per vertex: a floor and a wall meeting at one vertex face different ways. A corner's light depends only on its vertex and smoothed normal (builder triangles within `smooth_degrees`, each counted once, by area), which is what makes the border and one-piece criteria hold. The ray patterns are fixed golden-angle spreads: no chance is drawn.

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

## Lead rulings needed (2026-12-13, from the build)

- Lead ruling needed: the spread warning (Decision 6, over 0.02) fires on any place where open ground sees less sky beside a wall; the fixture court reports 0.19. Default: kept as a warning, as written.
- Lead ruling needed: the sky and sun colours (linear 0.30, 0.33, 0.38 and 0.80, 0.76, 0.66, the draft's) are one set for every place in `place_light_knobs.json` until story 037 gives places their own. Default: one set.
- Lead ruling needed: a sky ray pointing below the horizon counts as blocked, and there is no bounced light, so a face looking down (a ceiling) gets no sky light. Default: kept; story 049's darkening and the look stories judge it.
- Lead ruling needed: the two split steps change the mesh after `cut` wrote each cell's triangle list, so those lists are stale until step 9. A split never leaves a cell's closed square. Default: story 011 rebuilds the lists with `PlaceCellCut.cells`.

## Lead rulings (2026-12-14, after building)

1. The spread warning (over 0.02) stays a warning. The fixture court's 0.19 is open ground seeing less sky beside a wall, which is expected. The look stories (063 to 067) decide whether the threshold or its rule changes, using real places.
2. One set of sky and sun colours for every place, in `place_light_knobs.json`, until story 037 gives each place its own preset.
3. No bounced light, and a ceiling gets no sky light. This is kept. Story 049's darkening and the look stories judge whether ceilings read too dark. If they do, a small bounce term is a new story.
4. The cells' triangle lists are stale after the two split steps. Story 011 rebuilds them with `PlaceCellCut.cells` before writing cells, and its tests must check that.
5. The bake reads the two render figures straight from their JSON file. That is accepted for a bake-only tool. ADR-0002's lower per-place `room_light_reach_max` is built when a place first needs it.
