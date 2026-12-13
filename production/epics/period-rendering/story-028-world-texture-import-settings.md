# Story 028: World textures are imported on purpose: the first imported tile and cut-out draw as the look test's script-loaded ones did, and a far crown keeps its outline

> **Epic**: Period rendering and the render bridge
> **Status**: Ready
> **Layer**: Foundation (`assets/`, `src/render/shaders/`)
> **Type**: Visual/Feel
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

The look test loaded its tiles by script; a production texture is an imported file, and its import is set on purpose and checked on the first one (ADR-0002 Implementation Guidelines, Textures; Verification Required 10 and 13). The setting names come from the art bible's reading of the engine's class list and are not verified, so this story verifies them on the first tile and the first cut-out by comparing with the script-loaded originals.

**GDD**: none (system 4 Period rendering has no GDD); `docs/architecture/adr-0002-rendering-path.md` stands in. Art bible, amendment of 2026-12-10 (world textures with linear filtering and mipmaps).
**Requirement**: none of this module's own.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0002: The rendering path
**ADR Decision Summary**: Guidelines, Textures: world textures have mipmaps generated (`mipmaps/generate` on), are kept without loss and not block-compressed until a measurement says otherwise, with `detect_3d/compress_to` off and `process/fix_alpha_border` on for cut-outs; filtering is chosen in the shader (`filter_linear_mipmap` for world tiles), never left to a default; a texture meant for a dark place is judged in the engine under Compatibility. Validation 11: the first imported tile and the first imported cut-out are drawn beside the look test's script-loaded ones: a mean difference under 1 in 255; a far foliage crown keeps its outline, judged by `art-director`. Verification Required 10: what `rendering/textures/default_filters/use_nearest_mipmap_filter` (default false) does, unverified.
**ADR Version**: ADR-0002 2026-12-12
**ADR status check**: Accepted. Ready, with lead decision 9 (which tile is the first imported one).

**Engine**: Godot 4.7.2 | **Risk**: HIGH (ADR-0002 Knowledge Risk; import option names unverified)
**Engine Notes**: the import option names are NOT SOURCEABLE from `docs/engine-reference/**` (the record says so); the builder reads them from the 4.7.2 importer's own `.import` file output and records what each did.

**Control Manifest Rules (Foundation, Rendering (ADR-0002))**:
- Required: world textures are imported files with mipmaps generated, lossless, `detect_3d/compress_to` off, `fix_alpha_border` on for cut-outs; filtering is chosen in the shader (`filter_linear_mipmap` for world tiles). (ADR-0002 Guidelines)

---

## Acceptance Criteria

*From ADR-0002 Validation 11 and Verification Required 10 and 13:*

- [ ] **GIVEN** the first world tile and the first cut-out imported with the settings above, **WHEN** each is drawn on a grounded stand-in beside the same image loaded by script as the look test did, **THEN** the mean difference is under 1 in 255 at the near view, the `.import` files show each setting as intended, and what `use_nearest_mipmap_filter` false changed (or did not) is written into the evidence; **AND** a far foliage crown drawn with `spatial_env_cutout` at 30 m and 60 m keeps its outline on the smaller mip levels, judged and signed by `art-director`.

---

## Implementation Notes

- Lead decision 9: no production tile exists yet. Proposed: import the look test's own tile and foliage images as the first world textures, marked as stand-ins in their folder's README, so Validation 11 compares like with like; the art pipeline replaces them later.
- Set the defaults once (an import preset or `.import` defaults in the folder) so every later world texture takes them; interface pictures keep the art bible's own rule and are not touched.
- The figure sheets' filter is unsettled (waits on the creature look test) and is not set here.

---

## Out of Scope

- Interface textures (interface-kit epic). Figure sheets (ADR-0014, Blocked). Block compression (not until a measurement allows it).

---

## Files

- `assets/art/world/` (the first tile and cut-out, their `.import` files, a stand-in README)
- `tests/picture/render_texture_import_picture.gd`
- `production/qa/evidence/period-rendering-story-028-texture-import/`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: retained side-by-side stills (tile, cut-out, far crown at 30 m and 60 m) in `production/qa/evidence/period-rendering-story-028-texture-import/` with `art-director`'s sign-off in its `evidence.md`; `tests/picture/render_texture_import_picture.gd` (the mean difference) passing under `bash tests/picture/run_picture.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-020-blend-cutout-and-sprite-surfaces.md` (the cut-out shader)
- Unlocks: every later world texture import.
