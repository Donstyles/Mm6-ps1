# Story 036: A compression step passes only when each compressed texture's mean stays within 1 percent a channel of its lossless self and no block edge shows at the near read

> **Epic**: Period rendering and the render bridge
> **Status**: Ready
> **Layer**: Foundation (`src/render/`) and the picture test
> **Type**: Visual/Feel
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Past a place's 192 MiB (place pipeline story 074), textures are compressed in the art director's order, least seen texel first. Import settings are per file, so a texture compressed for one place is compressed everywhere it is used, and the test shows every place that uses it. A step refused sends the place back to fewer textures.

**GDD**: none (system 4 Period rendering has no GDD); `docs/architecture/adr-0002-rendering-path.md` (amended 2026-12-14, third) and `docs/architecture/adr-0020-layered-places-visibility-and-activity.md` stand in.
**Requirement**: none of this module's own.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decision 10; ADR-0002 amendment 2026-12-14 (third, Textures)
**ADR Decision Summary**: ADR-0020 Decision 10: `place_textures_max` 192 MiB as the engine holds them, mipmaps included, counting world tiles, atlases, prop sheets, sky and the figure sheets of every placed kind; lossless under it; past it, block compression in the art director's order (BPTC far-mass tiles; BPTC ground, rock, masonry, bark and dressed features; BPTC foliage atlases; DXT1 far-mass tiles with no cut-out); never compressed: figure sheets, the sky, interface pictures and lettering, DXT1 on any near tile, cut-out or figure; each step passes the picture test only with every mean within 1 percent a channel and no block edge at the near read.
**ADR Version**: ADR-0020 2026-12-14 (Accepted 2026-12-14); ADR-0002 amended 2026-12-14
**ADR status check**: Accepted, all (ADR-0020 accepted 2026-12-14 by the technical director on the owner's explicit confirmation; ADR-0001 accepted 2026-12-14). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: BPTC and DXT1 ran on llvmpipe only (ADR-0020 V5); sampling on the class's drivers is Verification Required 2, owed to the measuring epic.

**Control Manifest Rules (Foundation, Rendering (ADR-0002); ADR-0020 Guidelines until the manifest carries them)**:
- Required: `rendering/textures/vram_compression/import_s3tc_bptc` on for any place that takes a step. (ADR-0002 amendment 2026-12-14, third)

---

## Acceptance Criteria

- [ ] **GIVEN** a step applied to a texture, **THEN** its mean stays within 1 percent a channel of the lossless one, or the step is refused naming the texture.
- [ ] **GIVEN** the near read of each compressed ground, rock, masonry or bark tile, **THEN** no block edge shows (the picture test's near view within its threshold of the lossless picture).
- [ ] **GIVEN** a foliage atlas at step 3, **THEN** its cut-out edge at the near read matches the lossless edge within the picture test's threshold.
- [ ] **GIVEN** a step applied, **THEN** the test draws every place that uses the texture, and retained screenshots of lossless against compressed at the near read are in `production/qa/evidence/` with the art director's sign-off.

---

## Implementation Notes

- Steps are applied in order (1 to 4) and only past the budget; under it nothing is compressed.

---

## Out of Scope

- The budget and the never-compress check: place pipeline story 074.

---

## Files

- `tests/picture/render/compression_steps_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.)

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: `tests/picture/render/compression_steps_test.gd`, must exist and pass under the picture runner; retained screenshots and the art director's sign-off in `production/qa/evidence/`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-013-the-picture-test.md`
- Depends on: `production/epics/period-rendering/story-028-world-texture-import-settings.md`
- Depends on: `production/epics/place-pipeline/story-074-texture-budget-and-never-compress.md`
- Unlocks: none
