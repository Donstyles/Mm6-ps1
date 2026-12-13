# Story 074: A place's textures, as the engine holds them, stay within 192 MiB, and no figure sheet, sky or interface picture is ever imported compressed

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`) and `tools/ci/`
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Since 2026-12-14 the art bible's tiles are 512 px at 128 texels a metre; ADR-0020 Decision 10 replaces ADR-0013's "256 MB ... 2,000 textures of 128 px" with `place_textures_max` 192 MiB a held place. The bake adds the place's textures as imported, mipmaps included, and fails past it naming the largest. Compression is the lever past the budget, in the art director's order; whether a step passes is period rendering story 036's picture check.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` and `docs/architecture/adr-0020-layered-places-visibility-and-activity.md` stand in, with the owner's goals of 2026-12-14 quoted in `EPIC.md` ("Probably needs system to run smoothly to not draw every enemy above or below you").
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decision 10 (and Validation 11); ADR-0013 (amended 2026-12-14)
**ADR Decision Summary**: ADR-0020 Decision 10: `place_textures_max` 192 MiB as the engine holds them, mipmaps included, counting world tiles, atlases, prop sheets, sky and the figure sheets of every placed kind; lossless under it; past it, block compression in the art director's order (BPTC far-mass tiles; BPTC ground, rock, masonry, bark and dressed features; BPTC foliage atlases; DXT1 far-mass tiles with no cut-out); never compressed: figure sheets, the sky, interface pictures and lettering, DXT1 on any near tile, cut-out or figure; each step passes the picture test only with every mean within 1 percent a channel and no block edge at the near read.
**ADR Version**: ADR-0020 2026-12-14 (Accepted 2026-12-14); ADR-0013 amended 2026-12-14
**ADR status check**: Accepted, all (ADR-0020 accepted 2026-12-14 by the technical director on the owner's explicit confirmation; ADR-0001 accepted 2026-12-14). Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: `Image.compress` gave `FORMAT_DXT1` (one eighth) and `FORMAT_BPTC_RGBA` (one quarter) in 4.7.2 (ADR-0020 V5); `rendering/textures/vram_compression/import_s3tc_bptc` reads false in a new project.

**Control Manifest Rules (Foundation, places; ADR-0020 Guidelines until the manifest carries them)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Required: every count of Decision 8 is checked by the bake or by a unit test; none is waived for one place. (ADR-0020 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** a place's world tiles, foliage atlases, prop sheets, sky and the figure sheets of every creature kind it places, **WHEN** baked, **THEN** the report gives their total as the engine holds them (mipmaps included) within 1 percent of the sum of `RENDERING_INFO_TEXTURE_MEM_USED` deltas for the same files loaded.
- [ ] **GIVEN** a place over 192 MiB, **THEN** the bake fails naming the five largest textures.
- [ ] **GIVEN** the CI import-settings check, **WHEN** a figure sheet, the sky, an interface picture or lettering is planted with `compress/mode` other than lossless, or DXT1 on a near tile, a cut-out or a figure, **THEN** the check fails naming the file; **AND** a BPTC import in a project with `import_s3tc_bptc` off fails naming the setting.

---

## Implementation Notes

- **Lead ruling needed:** story 039's third criterion still reads "over 256 MB of textures"; ADR-0020 replaces that figure with 192 MiB. Default: 039 reads this story's total.

---

## Out of Scope

- Which compression step passes the picture test: period rendering story 036.

---

## Files

- `tools/place/bake/texture_budget.gd`
- `tools/ci/texture_import_check.gd`
- `tests/unit/places/place_texture_budget_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/place_texture_budget_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-015-snapping-manifest-and-report.md`
- Depends on: `production/epics/place-pipeline/story-029-ground-blends-and-photo-textures.md`
- Depends on: `production/epics/period-rendering/story-028-world-texture-import-settings.md`
- Unlocks: period rendering story 036; `story-039-long-sight-budgets-measured.md` (its texture figure)

## Lead ruling (2026-12-14, from period-rendering story 036c)

The place bake prints `CompressionSteps.step_4_refusal(place_id, haze_at_100)` in its report when it is not empty, with the place id and the haze figure, so a level designer sees why the place's memory did not drop. Feed `CompressionSteps.place_refused_steps` to `plan()`'s `refused` argument. A test asserts the line for a clear-air place.
