# Story 028: World textures are imported on purpose: the first imported tile and cut-out draw as the look test's script-loaded ones did, and a far crown keeps its outline

> **Epic**: Period rendering and the render bridge
> **Status**: Complete
> **Layer**: Foundation (`assets/`, `src/render/shaders/`)
> **Type**: Visual/Feel
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.1
> **Last Updated**: 2026-12-13 (built; art-director sign-off owed)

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

**Status**: [x] Created: `tests/picture/render_texture_import_picture.gd` passes (35 checks) under `bash tests/picture/run_picture.sh`; side-by-side stills (tile, cut-out, crown at 30 m and 60 m), the figures, and the `use_nearest_mipmap_filter` comparison are in `production/qa/evidence/period-rendering-story-028-texture-import/`. The `art-director` signed off in `evidence.md` (2026-12-14) and ruled the cut-out shader moves to `filter_linear_mipmap` (story 037).

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-020-blend-cutout-and-sprite-surfaces.md` (the cut-out shader)
- Unlocks: every later world texture import.

## Completion Notes

Built 2026-12-13. Status **In Review**: every measured part passes; the far crown's outline is `art-director`'s to judge and sign in `evidence.md`, which the criterion requires. No art-director could be reached from this run.

### What was built

- `project.godot` `[importer_defaults]` `texture`: `compress/mode` 0, `mipmaps/generate` true, `detect_3d/compress_to` 0, `process/fix_alpha_border` true. Godot has no import default for a single folder, so this is the "defaults set once".
- `assets/art/world/tiles/paving.png` and `assets/art/world/foliage/leafcard.png`: the look test's own images, byte for byte (lead decision 9 as proposed). Their `.import` files were written by the 4.7.2 importer from the default, not by hand. `assets/art/world/README.md` marks them as stand-ins and gives sources, licences and the settings table.
- `tests/picture/render_texture_import_picture.gd`: (1) the project default and every `.import` under `assets/art/world/` carry the world settings (a cut-out under `foliage/` also the alpha border); each file loads with mipmaps, not block-compressed, and no wider than 512 px; (2) and (3) the imported tile and cut-out against the script-loaded ones; (4) the far crown at 30 m and 60 m, as it is and with mip levels.
- The setting names were checked against the importer's own output: a scratch project with no default wrote `mipmaps/generate=false` and `detect_3d/compress_to=1`, so those two are the ones that had to be set.

### Test, seen failing first

`bash tests/picture/run_picture.sh render_texture_import`, before any asset or default: `PICTURE FAIL res://assets/art/world/tiles/paving.png has no .import file: a world texture is an imported file` (and the project default unset, the cut-out's file missing): `6 of 7 checks failed`.

### Deliberate break, caught and restored

`process/fix_alpha_border=false` in `leafcard.png.import`: `PICTURE FAIL res://assets/art/world/foliage/leafcard.png.import: process/fix_alpha_border is false, wanted true`, `1 of 26 checks failed`. The file was restored from a copy, and the suite passed again with 35 checks.

### Figures (Compatibility on llvmpipe)

- Tile, near view, imported against script-loaded: mean 0.0000, worst 0 (line: under 1).
- Cut-out, near view: mean 0.0012, worst 21 (the alpha border at the cut edge only).
- `use_nearest_mipmap_filter` false (the default) against true, the near tile view, from a scratch copy of the project: mean 0.5222, worst 29. On the floor where two mip levels meet, false blends them and true takes one. It does not touch the cut-out, which reads no mip level.
- Far crown, pixels covered as it is (`filter_linear`) and with mip levels: 30 m 1105 and 1141; 60 m 279 and 281. The crown does not thin. The mipmapped crown is smoother and flatter inside; the crown as it is shows speckle.

Lead ruling needed: the project-wide import default reaches every texture imported anywhere in the project, not only `assets/art/world/`. Interface pictures, figure sheets and the sky must each carry their own `.import` when they arrive (ADR-0020 Decision 10's "named so no import default reaches them"). `detect_3d/compress_to` 0 only protects them; `mipmaps/generate` true would add a third to their memory unless they set it off. `project.godot` was not in this story's Files list.
Lead ruling needed (for `art-director`): imported cut-outs carry mip levels (the world default), but `spatial_env_cutout.gdshader` reads `filter_linear`, so those levels are unused memory until the judgement says whether the cut-out moves to `filter_linear_mipmap`. The shader was not changed.

## Lead rulings (2026-12-14)

1. The texture import default in `project.godot` is accepted, even though `project.godot` was not in this story's file list. Godot has no import default for a single folder.
2. Because the default applies to every texture, interface pictures, figure sheets and the sky must each carry their own `.import`, with mipmaps off and no compression. Place-pipeline story 074 (texture budget and never-compress) adds a check that fails when one of them has no `.import` of its own, or has mipmaps on.
3. The art director judges the far crown, and with it whether `spatial_env_cutout.gdshader` moves to `filter_linear_mipmap`. Until then the shader is unchanged, and the cut-outs' mip levels are memory that goes unused.
4. (After sign-off.) The art director signed off and ruled that `spatial_env_cutout.gdshader` moves to `filter_linear_mipmap`: the art bible requires mipmaps on every world texture, and the current crown speckles. That move is the new story 037. Story Complete.
