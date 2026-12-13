# Story 014: `to_screen()` hands a display value to the screen as it is, and `env_haze` sinks a plain surface into the place's air from the global haze figures

> **Epic**: Period rendering and the render bridge
> **Status**: Ready
> **Layer**: Foundation (`src/render/shaders/`)
> **Type**: Visual/Feel
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Every shader drawn into the world picture works in display values and ends `ALBEDO = to_screen(...)` from one include, `screen.gdshaderinc`, the only place a shader may test the renderer (ADR-0002 Decisions 2 and 3). The same include gives `engine_light()`, the renderer's own conversion, for any share that scales a dynamic light. The haze is the shaders' own, `env_haze.gdshaderinc`, reading the six global haze figures (Decision 9). This story writes the two includes to production standard (the look test's shaders are read, never copied) and proves them on a plain surface.

**GDD**: none (system 4 Period rendering has no GDD); `docs/architecture/adr-0002-rendering-path.md` stands in.
**Requirement**: none of this module's own. Serves `design/gdd/creature-roster-and-threat-reading.md`'s `read_range` (everything sinks into the same air) through ADR-0002 Decision 9.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0002: The rendering path
**ADR Decision Summary**: Decision 2: `vec3 to_screen(vec3 display_rgb)` returns the colour as it is under Compatibility and turns it into the measure of light under Mobile and Forward+, chosen by `#if CURRENT_RENDERER == RENDERER_COMPATIBILITY` in that one file; `engine_light()` is Compatibility's cubic `c * (c * (c * 0.305306011 + 0.682171111) + 0.012522878)` under it and the sRGB curve under the others; no colour carries `source_color`. Compatibility's dark end: unshaded 0.10 shows 22 in 255, 0.05 shows 7, 0.025 shows 0, within 1 from 0.2 up; no banding. Decision 3: nothing may fail to compile under Mobile or Forward+. Decision 9 and Key Interfaces: `env_haze.gdshaderinc` reads `haze_reach`, `haze_curve`, `haze_most`, `haze_tone_span`, `haze_near_rgb`, `haze_far_rgb` and gives the hazed colour and `h`; with the look test's figures (125, 1.15, 0.93) the haze reaches its most at about 293 m and never takes the whole.
**ADR Version**: ADR-0002 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (ADR-0002 Knowledge Risk)
**Engine Notes**: `CURRENT_RENDERER`, `RENDERER_COMPATIBILITY`, `RENDERER_MOBILE`, `RENDERER_FORWARD_PLUS` in the shader preprocessor: NOT SOURCEABLE from `docs/engine-reference/**`; measured in 4.7.2 (shadow spike, finding 4). `global uniform` declared and added from script before the shader loads: measured.

**Control Manifest Rules (Foundation, Rendering (ADR-0002))**:
- Required: every shader drawn into the world picture ends `ALBEDO = to_screen(...)` from `src/render/shaders/screen.gdshaderinc`; a share that scales a dynamic light's added light uses `engine_light()`. (ADR-0002 D2)
- Required: every shader file starts with a comment naming what it draws, its texture reads and which surfaces use it. (ADR-0002 Guidelines)
- Forbidden: never `source_color` on a colour, and never `ALBEDO` without `to_screen()`; never test the renderer anywhere but in `screen.gdshaderinc`, and there only with `#if`. (ADR-0002 D2, D3)

---

## Acceptance Criteria

*From ADR-0002 Decision 2 (the dark end, as Validation 17 restates it for a real card) and Decision 9 (the haze), on llvmpipe:*

- [ ] **GIVEN** unshaded test quads whose shader ends `ALBEDO = to_screen(c)`, **WHEN** drawn under Compatibility, **THEN** c from 0.2 to 1.0 shows c x 255 within 1, 0.10 shows 22 and 0.05 shows 7 within 2, and 0 to 0.25 shows no banding (65 distinct levels, as `probe5` measured); **AND** the same shader and both includes compile and draw under Mobile and Forward+ with no error.
- [ ] **GIVEN** the haze globals at the look test's figures and a plain hazed quad of colour 0.5 grey at 8, 20, 38, 120 and 300 m, **WHEN** drawn, **THEN** each matches the look test's `env_haze` at that distance within 2 in 255, `h` at 300 m is 0.93 within 0.01, and no distance gives the haze colour whole; a retained still of the five quads is signed off by `art-director` as the look test's air.

---

## Implementation Notes

- `to_light()` (the sun's split, story 015) also lives in `screen.gdshaderinc`, beside `engine_light()`; the guideline that tells them apart is quoted in the file's comment.
- The look test's `env_haze` is read from `prototypes/look-test-room/` for its formula and the numbers to match; the production include is written fresh with the global names Key Interfaces gives.
- The haze colour by room (`CUSTOM0.gba` per vertex, or `instance uniform haze_colour` under `#define HAZE_FROM_INSTANCE`) is the include's input; this story feeds it the place colour directly. Both branches compile here; their use is in stories 015 and 022.

---

## Out of Scope

- Story 015: grounded surfaces and `light()`. Story 021: the sky and other plain shaders. Validation 17 on a real card (owner's machine, Blocked with the first build; EPIC.md).

---

## Files

- `src/render/shaders/screen.gdshaderinc`, `src/render/shaders/env_haze.gdshaderinc`
- `tests/picture/render_screen_and_haze_picture.gd`, `tests/fixtures/render/` (the quads)
- `production/qa/evidence/period-rendering-story-014-screen-and-haze/`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: retained screenshots in `production/qa/evidence/period-rendering-story-014-screen-and-haze/` with `art-director`'s sign-off in its `evidence.md`; the measured checks in `tests/picture/render_screen_and_haze_picture.gd` passing under `bash tests/picture/run_picture.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-005-render-bridge-adds-the-global-shader-values.md`, `story-013-the-picture-test.md`
- Unlocks: every later shader story (015 to 024).
