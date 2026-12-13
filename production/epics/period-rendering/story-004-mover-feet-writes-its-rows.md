# Story 004: `MoverFeet` writes at most 16 patches and skirts into the 16 by 4 `mover_feet` texture in the record's row layout, unused texels at zero strength

> **Epic**: Period rendering and the render bridge
> **Status**: Ready
> **Layer**: Foundation (`src/render/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 3 (first used when figures cast; the shader stories 018 and 019 test through it)
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** two `FeetPatch` and one `FeetSkirt`, **WHEN** `write` is called, **THEN** the image's columns 0 and 1 hold them in the four rows exactly as the layout says, column 0's skirt rows hold the skirt, every other texel's strength is 0, `mover_count` is 2, and the same `ImageTexture` was updated (no new texture or image made per call).
- [ ] **GIVEN** 17 patches, **WHEN** `write` is called, **THEN** the first 16 are written, `mover_count` is 16, and one fault is logged; **AND GIVEN** `shade_patch` and `shadow_skirt` both off in the render knobs, **THEN** `write` sets `mover_count` 0.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-003-render-knobs-checked-at-load.md` (the two switches)
- Unlocks: stories 005, 018 and 019 of this epic; Figures' F6 step (`production/epics/figures/EPIC.md`, Blocked on ADR-0014).
