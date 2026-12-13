# Story 016: The sun's shadow takes its look from `shadow_look`, and look C gives a mover's shadow a 20 to 25 cm edge that wobbles by no more than a pixel

> **Epic**: Period rendering and the render bridge
> **Status**: Ready
> **Layer**: Foundation (`src/render/`)
> **Type**: Visual/Feel
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

The owner chose wide, soft mover shadows ("Mushy wide shadows sounds better"). Under Compatibility the edge is set by the shadow map's texel and the soft filter, nothing else; the chosen setting is look C, and D or E can be had by changing one line of data (ADR-0002 Decision 11). This story builds the bridge's code that sets a place's sun from `shadow_look` (map size and filter through `RenderingServer`, the sun's own fixed settings) and measures Validation 5 on a stand-in. When the sun is pointed by a place's manifest is story 029 (Blocked); here the test hands the bridge a sun.

**GDD**: none (system 4 Period rendering has no GDD); `docs/architecture/adr-0002-rendering-path.md` stands in.
**Requirement**: none of this module's own.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0002: The rendering path
**ADR Decision Summary**: Decision 11: look C is a 2048 map, soft filter high (`SHADOW_QUALITY_SOFT_HIGH`), reach 40 m, one split, `shadow_normal_bias` 0, `light_angular_distance` 0; D is 1024 soft low, E 1024 soft high; an edge (10 to 90% of full depth) of 24.2 cm at 5 m and 24.6 cm at 15 m with the sun from the side. Key Interfaces: the map size and filter are set at run time from `shadow_look` through `RenderingServer.directional_shadow_atlas_set_size` and `directional_soft_shadow_filter_set_quality`; `shadow_blur` 1.0 (0.7 under Mobile and Forward+), `shadow_bias` the engine's own; the bridge sets the sun's shadow from `shadow_look` in its `present` after a `place_loaded`. Decision 4: exactly one `DirectionalLight3D` a place, shadow on, its own colour and brightness taking nothing into the picture. Validation 5: at 540 lines, a mover walking at its own speed across flat sunlit ground 5 m and 15 m from a still eye: edge 20 to 25 cm with look C, wobble at most 1 pixel about its path at 5 m (0.70 px on llvmpipe).
**ADR Version**: ADR-0002 2026-12-12
**ADR status check**: Accepted. Pointing the sun from the manifest (ADR-0001) is story 029. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (ADR-0002 Knowledge Risk)
**Engine Notes**: `directional_shadow_atlas_set_size` and `directional_soft_shadow_filter_set_quality` at run time: measured in 4.7.2 (same edge as by the project setting; shadow spike `s1`), not in the pinned reference. Under Compatibility `shadow_blur` and `shadow_bias` change nothing: do not tune them. Perspective camera only (an orthographic one striped the shadow).

**Control Manifest Rules (Foundation, Rendering (ADR-0002))**:
- Required: every place has exactly one `DirectionalLight3D`, shadow on; its shadow settings come from `shadow_look` (`c` to start), set at run time through `RenderingServer`. (ADR-0002 D4, D11)
- Forbidden: never two or more shadow splits; never count on `shadow_blur` or `shadow_bias` under Compatibility; never a second `DirectionalLight3D`. (ADR-0002 D11, Guidelines)

---

## Acceptance Criteria

*From ADR-0002 Decision 11, Key Interfaces (the shadow's settings) and Validation 5:*

- [ ] **GIVEN** render knobs with `shadow_look` `"c"`, **WHEN** the bridge sets up a handed `DirectionalLight3D`, **THEN** the directional shadow atlas is 2048, the soft filter is high, and the sun has its shadow on, one split (orthogonal mode), reach 40 m, `shadow_normal_bias` 0, `light_angular_distance` 0 and `shadow_blur` 1.0; with `"d"` the atlas is 1024 and the filter low, with `"e"` 1024 and high, and nothing else in code changes between them.
- [ ] **GIVEN** look C, a 960 by 540 picture and a mover walking at its own speed across flat sunlit grounded ground (`s` 1) 5 m and 15 m from a still eye, **WHEN** drawn frame by frame, **THEN** the shadow's edge (10 to 90% of full depth) is 20 to 25 cm wide at both distances and wobbles by no more than 1 pixel about its path at 5 m; stills at both distances are retained and signed off.

---

## Implementation Notes

- One private function of the bridge applies a look to a sun; story 029 calls it on `place_loaded`. This story's test calls it through the bridge with a sun the test makes (a seam ADR-0002 allows: the bridge is the one writer of the sun).
- The look's map size and filter come from `shadow_looks[shadow_look]` (story 003), never from a literal.
- The mover is a plain box or capsule caster (figures are Blocked, ADR-0014); the edge under a real creature is Validation 4, Blocked.

---

## Out of Scope

- Story 029: pointing the sun from the manifest (Blocked). The skirt that widens the rim (story 018). Validation 5 again on a real card (owner's machine; EPIC.md Blocked Parts).

---

## Files

- `src/render/render_bridge.gd`
- `tests/picture/render_shadow_look_picture.gd`, `tests/fixtures/render/`
- `production/qa/evidence/period-rendering-story-016-shadow-look-c/`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: retained stills at 5 m and 15 m in `production/qa/evidence/period-rendering-story-016-shadow-look-c/` with `art-director`'s sign-off in its `evidence.md`; `tests/picture/render_shadow_look_picture.gd` (the settings and the measured edge and wobble) passing under `bash tests/picture/run_picture.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-003-render-knobs-checked-at-load.md`, `story-015-grounded-surface-and-the-suns-call.md`
- Unlocks: `production/epics/period-rendering/story-029-place-loaded-points-the-sun.md`
