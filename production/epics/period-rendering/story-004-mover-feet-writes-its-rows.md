# Story 004: `MoverFeet` writes at most 16 patches and skirts into the 16 by 4 `mover_feet` texture in the record's row layout, unused texels at zero strength

> **Epic**: Period rendering and the render bridge
> **Status**: Complete
> **Layer**: Foundation (`src/render/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 3 (first used when figures cast; the shader stories 018 and 019 test through it)
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-13

## Context

The shade patch and the skirt (ADR-0002 Decision 7) are read by every grounded shader from one global sampler, `mover_feet`, a 16 by 4 float texture: rows 0 and 1 the patches, rows 2 and 3 the skirts. `MoverFeet` owns that image; the render bridge makes it in `setup` (story 005), and Figures calls `write` once a frame in its F6 step. Figures' call is ADR-0014's and stays Blocked; this story builds the class and its writes, so the shader stories can drive the texture exactly as Figures will.

**GDD**: none (system 4 Period rendering has no GDD); `docs/architecture/adr-0002-rendering-path.md` stands in.
**Requirement**: none of this module's own. Serves `TR-feedback-009` (a creature's shade under it) through Figures.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0002: The rendering path
**ADR Decision Summary**: Key Interfaces: `MoverFeet` (`src/render/mover_feet.gd`) owns the `mover_feet` image: `write(patches: Array[FeetPatch], skirts: Array[FeetSkirt])`, 16 entries at most, unused texels at zero strength, called once a frame. The texture: `Image.FORMAT_RGBAF`, 16 by 4, added once with `global_shader_parameter_add("mover_feet", GLOBAL_VAR_TYPE_SAMPLER2D, ...)`, updated each frame with `ImageTexture.update(image)`, read with `texelFetch`. Row 0: feet x, y, z and the patch's half size along the facing; row 1: facing x, z, the half size across, the strength; row 2: the skirt's centre x, y, z and strength; row 3: its axis x, z, half along, half across. Global `mover_count` (int, at most 16). Decision 6: only casting figures are written; no shot.
**ADR Version**: ADR-0002 2026-12-12
**ADR status check**: Accepted. Figures' call (ADR-0014, Proposed) is not built here. Ready, with lead decision 3 (where `FeetPatch` and `FeetSkirt` live).

**Engine**: Godot 4.7.2 | **Risk**: HIGH (ADR-0002 Knowledge Risk)
**Engine Notes**: The global sampler and `ImageTexture.update` were measured in the shadow spike (`arrays`, S5) and the real-card kit (B5: 16 by 4 written every frame). A global uniform array does not compile under Compatibility, which is why this is a texture.

**Control Manifest Rules (Foundation, Rendering (ADR-0002))**:
- Required: `MoverFeet` writes the 16 by 4 `mover_feet` texture once a frame from Figures; only casting figures are written; the patch loop stops at `mover_count` and reads nothing when `shade_patch` and `shadow_skirt` are off. (ADR-0002 Key Interfaces, Guidelines)

---

## Acceptance Criteria

*From ADR-0002 Key Interfaces (the shade patch and the skirt; `MoverFeet`):*

- [x] **GIVEN** two `FeetPatch` and one `FeetSkirt`, **WHEN** `write` is called, **THEN** the image's columns 0 and 1 hold them in the four rows exactly as the layout says, column 0's skirt rows hold the skirt, every other texel's strength is 0, `mover_count` is 2, and the same `ImageTexture` was updated (no new texture or image made per call).
- [x] **GIVEN** 17 patches, **WHEN** `write` is called, **THEN** the first 16 are written, `mover_count` is 16, and one fault is logged; **AND GIVEN** `shade_patch` and `shadow_skirt` both off in the render knobs, **THEN** `write` sets `mover_count` 0.

---

## Implementation Notes

- `FeetPatch` (`centre`, `facing: Vector2`, `half_along`, `half_across`, `strength`) and `FeetSkirt` (`centre`, `axis: Vector2`, `half_along`, `half_across`, `strength`) are the plain records ADR-0002's `write` signature names. Their fields follow from ADR-0002's own row layout, and match the listing in ADR-0014's Key Interfaces. Lead decision 3 (EPIC.md): they are made in `src/render/` (`feet_patch.gd`, `feet_skirt.gd`), because `src/presentation/figures/` is Blocked; ADR-0014 then points to them.
- `mover_count` is the larger of the two counts written. The global is added in story 005; this class sets its value.
- The 16 figures nearest the eye, the hysteresis and the fades are Figures' (ADR-0014 Decision 9), not this class's.

---

## Out of Scope

- Story 005: adding the globals. Stories 018 and 019: the shader reading the texture. Figures' once-a-frame call and its sizes per kind: ADR-0014, Blocked.

---

## Files

- `src/render/mover_feet.gd`, `src/render/feet_patch.gd`, `src/render/feet_skirt.gd`
- `tests/unit/render/render_mover_feet_test.gd`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/render/render_mover_feet_test.gd`, must exist and pass under `bash tests/run.sh`. If the headless dummy renderer does not keep the global's value, the `mover_count` assertion moves to the picture runner (story 013) and the completion notes say so; it never passes by being skipped.

**Status**: [x] Created and passing: `tests/unit/render/render_mover_feet_test.gd`, 6 tests

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-003-render-knobs-checked-at-load.md` (the two switches)
- Unlocks: stories 005, 018 and 019 of this epic; Figures' F6 step (`production/epics/figures/EPIC.md`, Blocked on ADR-0014).

---

## Completion Notes (2026-12-13)

Complete: both criteria met. Figures' once-a-frame call stays ADR-0014's (Blocked).

- **Built**: `src/render/feet_patch.gd` (`FeetPatch`: `centre`, `facing`, `half_along`, `half_across`, `strength`) and `src/render/feet_skirt.gd` (`FeetSkirt`: `centre`, `axis`, `half_along`, `half_across`, `strength`), plain records per lead ruling 3. `src/render/mover_feet.gd`: `MoverFeet.new(knobs, globals, logger)` (was no arguments); row constants; `image()` (tests and debug views); `write(patches, skirts)`: one fault a call when either array is over 16 (the rest dropped); both switches off sets `mover_count` 0 and returns without touching the texture; else `Image.fill` to 0, the first 16 patches into rows 0 and 1 (skipped while `shade_patch` is off), the first 16 skirts into rows 2 and 3 (skipped while `shadow_skirt` is off), `ImageTexture.update` on the one texture, `mover_count` the larger count written. No allocation on the good path. `ShaderGlobalWriter.set_int` added (the recording fake records it as `int_calls`, read with `int_values_of`). `RenderBridge.setup` now makes `MoverFeet.new(knobs, _globals, logger)`, so `write` sets `mover_count` through the bridge's one writer.
- **Test**: 6 tests: the criterion's two patches and one skirt (every texel of all 16 columns checked, `mover_count` [2], same image, same texture, same RID, `changed` once, nothing logged); a shorter write empties the columns the last one used; 17 patches write 16, `mover_count` 16, one fault and one line; both switches off: `mover_count` 0, image all 0, texture not updated; `shade_patch` off with the skirt on writes the skirt only, `mover_count` 1; the bridge's `MoverFeet` writes through the bridge's writer.
- **Where `mover_count` is checked**: through the recording writer (the headless renderer keeps no global values), not the picture runner; nothing waits on story 013.
- **Probes (4.7.2)**: `FORMAT_RGBAF` keeps negative and large values (-12.5, 300.25) exactly; headless, `ImageTexture.get_image()` after `update` answers zeros (the dummy keeps no texture data), so the test sees the update through `changed` (emitted once by `update`, RID unchanged); windowed Compatibility (llvmpipe) `get_image()` after `update` gives the written texel back. `set_image` also emits `changed` and keeps the RID, so identity is the guard against a new texture, not the signal alone.
- **Seen failing first**: `Parse Error: Could not find type "FeetSkirt" in the current scope`; then with an empty `write`: 0 passed, 6 failed (`line 93: row 0: feet and half along expected Color(1.5, -2.25, 30.5, 0.5), got Color(0, 0, 0, 0)`, `line 140: mover_count 16 expected Array[int]([16]), got Array[int]([])`, `line 141: one fault expected 1, got 0`, `line 153: mover_count 0 expected Array[int]([0]), got Array[int]([])`, `line 182: the bridge's MoverFeet sets mover_count ...`). Broken on purpose after green, each caught then restored: no `fill` (`line 75: texel (0, 2) is empty expected Color(0, 0, 0, 0), got Color(1.75, -2, 31, 0.5)`); skirt halves swapped (`line 96: ... got Color(0, 1, 0.5, 1.25)`); a new texture per call (`line 106: no new texture made by write`, `line 108: the texture was updated once expected 1, got 0`); `mover_count` the sum (`line 103: expected [2], got [3]`); the patch switch ignored (`line 167: no patch written while shade_patch is off`).
- **Deviations, Lead ruling needed**: (1) With one switch off, that half is not written and not counted (`mover_count` is the other half's count); the shader gates on `patch_on`/`skirt_on` anyway, so writing it would draw the same. (2) The over-16 fault is logged whatever the switches (it is the caller's misuse). (3) `MoverFeet`'s constructor now takes `(knobs, globals, logger)`; only `RenderBridge.setup` builds one. (4) After `teardown` the globals are gone; a `write` then would set a removed global (an engine error under Compatibility), so Figures must stop writing before App tears the bridge down.
- **Run result: N/A**: no shader reads `mover_feet` until stories 018 and 019.


## Lead rulings (2026-12-13)

1. **One switch off:** accepted. The half that is off is neither written nor counted; `mover_count` is the count of the half that is on. A shader reading an off half sees `patch_on` or `skirt_on` 0 first.
2. **More than 16 patches or skirts** is one fault per call, whatever the switches. Figures handing too many is a Figures bug, and it is reported even when the half would not be drawn.
3. **Teardown order:** Figures stops calling `write` before App tears the bridge down. App's closing order (ADR-0005) owns this: Figures' step leaves the loop before the bridge's teardown. Written into the App wiring owed for stage 10 and closing.
