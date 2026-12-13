# Story 003: The render knobs are one sealed record read at Boot from `render_knobs.json`, and a missing or out-of-range value is handled as ADR-0007 says

> **Epic**: Period rendering and the render bridge
> **Status**: Ready
> **Layer**: Foundation (`src/render/`, `assets/data/render/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Every number the render bridge and the shaders tune lives in `assets/data/render/render_knobs.json`, read once at Boot stage 2 into the sealed `RenderKnobs` (ADR-0002 Key Interfaces, Data; ADR-0007). Lead ruling (b), 2026-12-13: the render knobs belong to this epic, since ADR-0002 is their source; the data-and-text epic only checks them at load, through the schema list. Every later story reads its figures from this record, never from a literal. A change of look (`shadow_look`) takes effect at the next start, since the record is sealed after Boot.

**GDD**: none (system 4 Period rendering has no GDD); `docs/architecture/adr-0002-rendering-path.md` stands in. First values are 4 Period rendering's when its document is written; until then the record's start values stand.
**Requirement**: none of this module's own. Serves `TR-feedback-006` (`light_stand_off`) and `TR-ui-001` (`world_lines`).
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0002: The rendering path; ADR-0007: Data, configuration and text
**ADR Decision Summary**: ADR-0002 Key Interfaces, Data: the knob table (`world_lines` 540, `msaa` 4, `shadow_look` `"c"`, `shade_patch` true, `shadow_skirt` true, `patch_reach_h` 0.5, `haze_blend` 4, `haze_blend_side` 1.0, `light_stand_off` 0.45, `haze_fade_edge` 0.26, `instance_uniform_max` 200, `room_light_reach_max` null, `instance_slot_shares` figures 24, parts 16, cards 96, `room_overlap_warn` 0.5) and `shadow_looks` beside `shadow_look` (`c`: 2048, soft high; `d`: 1024, soft low; `e`: 1024, soft high; `map_size` a whole-number `one_of` 1024, 2048, 4096). The ranges are proposals for the schema. ADR-0007: `RenderSchema` lines (`world_lines` whole 360 to 1080 CLAMP; `msaa` one_of 1, 2, 4; `haze_blend` 1 to 8 CLAMP; `haze_blend_side` 0.5 to 8 with its upper limit from `haze_blend`, CLAMP; `instance_uniform_max` whole 0 to 255 CLAMP; `room_light_reach_max` nullable, CLAMP; `check_across(_check_haze_edge)`); a missing or wrong `msaa`, `shadow_look`, `shadow_looks`, `shade_patch` or `shadow_skirt` refuses the file, so Boot stops naming it; `RenderKnobs` has `room_light_reach_max` and `room_light_reach_max_set` (case f).
**ADR Version**: ADR-0002 2026-12-12; ADR-0007 2026-12-12
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW (pure data)
**Engine Notes**: none; no engine call.

**Control Manifest Rules (Foundation, Data and text; Rendering (ADR-0002))**:
- Required: every knob is JSON under `assets/data/<slug>/`, read once at Boot by the data catalogue against a schema in code. (ADR-0007)
- Forbidden: never type `shadow_keep` into a knob; it comes from the manifest. (ADR-0002 Guidelines)
- Guardrail: `world_lines` 540 is the art bible's look; its range is for a look test, never a performance step. (ADR-0002 Migration Plan)

---

## Acceptance Criteria

*From ADR-0002 Validation 23 (the render data) and ADR-0007's `RenderSchema` lines:*

- [ ] **GIVEN** the shipped `render_knobs.json`, **WHEN** the catalogue loads it with `RenderSchema`, **THEN** the report holds no entry for it and `RenderKnobs` reads every start value of ADR-0002's knob table and the three `shadow_looks`, with `room_light_reach_max_set` false and its getter logging an error when read.
- [ ] **GIVEN** files with `world_lines` 2000, `haze_blend_side` 6 beside `haze_blend` 4, or `instance_uniform_max` 300, **WHEN** each is loaded, **THEN** the value is clamped as its schema line says and the `ValidationReport` lists it; **AND GIVEN** a file missing `msaa` (or `shadow_look`, `shadow_looks`, `shade_patch`, `shadow_skirt`), or with `msaa` 3, or a `shadow_look` that names no entry of `shadow_looks`, **THEN** the file is refused and the report names it; **AND GIVEN** `haze_fade_edge` 0.5 beside `haze_blend_side` 1.0 (bound 0.26), or `instance_slot_shares` whose sum is above `instance_uniform_max`, **THEN** the cross check reports it.

---

## Implementation Notes

- `src/render/render_knobs.gd` (sealed record) and `src/render/render_schema.gd`, after an existing module schema (`src/core/data/core_schema.gd`, `src/core/world_query/collision_schema.gd` once built). The schema lines ADR-0007 prints are used as written.
- Ranges the records do not give (`patch_reach_h` 0.1 to 1.0, `light_stand_off` 0.25 to 0.6, `haze_fade_edge` 0.1 to 0.7, `room_overlap_warn` 0 and up, each share 0 and up) are ADR-0002's proposed ranges; comment each with its source.
- Outcome of the two cross checks (refuse the file or clamp) is not stated by either record. Follow the existing `check_across` practice in `src/core/data/` and note the choice in the completion notes for the lead.
- The App line (`RenderSchema.new()` in `BootStages.shipped_schemas()`) is the one line through which data-and-text checks this file at load (ruling (b)). Add it when story 011 or the boot epic's stage 10 (b) story needs the record; until then drive the schema through `MemoryDataSource`. Write the module's `schema.md` with `tools/data/write_schema_docs.gd` (data-and-text story 017).
- `fx_lights_max`, `shadow_min`, `fx_fade_out`, the light figures and `soft_card_life` are read by this module but owned by Combat presentation's knobs file; they are not in this file. `sun_share_edge` is a bake figure (ADR-0001), not here.

---

## Out of Scope

- Story 002: `fade_edge_bound` itself. Who reads each knob: the later stories. The figure kinds' patch and skirt sizes (ADR-0014's data, Blocked).

---

## Files

- `assets/data/render/render_knobs.json`
- `src/render/render_knobs.gd`, `src/render/render_schema.gd`, `src/render/schema.md`
- `tests/unit/render/render_knobs_test.gd`
- `tests/support/factories/render_data.gd` (a `RenderKnobs` factory for later stories)

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/render/render_knobs_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-002-haze-fade-edge-bound.md`
- Other epics: the data catalogue's field kinds, outcomes, knob-to-knob limits and nullable fields (`production/epics/data-and-text/story-004-field-kinds-take-good-and-refuse-bad.md`, `story-008-bad-values-get-their-outcome.md`, `story-009-knob-limits-from-other-knobs.md`, `story-010-nullable-fields-carry-a-set-flag.md`).
- Unlocks: stories 005, 006, 010, 011, 012, 016 and 025 of this epic.
