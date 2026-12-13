# Story 026: The render ban check finds every forbidden line planted in a shader or script, `TIME` among them, and passes a clean tree

> **Epic**: Period rendering and the render bridge
> **Status**: Ready
> **Layer**: Foundation (`tools/ci/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Several of ADR-0002's and ADR-0017's rules are a word that must not appear where it does not belong: `TIME` in a shader, `source_color`, a renderer test outside `screen.gdshaderinc`, the camera outside the render bridge. The CI ban check (`tools/ci/spine_check.sh` and the module checks beside it) fails the build on such greps. This story adds the render module's check, watched failing on a planted line for each rule.

**GDD**: none (system 4 Period rendering has no GDD); `docs/architecture/adr-0002-rendering-path.md` stands in.
**Requirement**: none of this module's own.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0002: The rendering path; ADR-0017: The party view; ADR-0005: State and dependency injection
**ADR Decision Summary**: ADR-0002 Validation 22 (first half): a grep of the project's `*.gdshader` and `*.gdshaderinc` files for the word `TIME` finds nothing (a word match). Guidelines: never `source_color` on a colour in a world-picture shader; never `render_mode vertex_lighting`; never test the renderer outside `screen.gdshaderinc`; never a `StandardMaterial3D` in the world picture; never a `SpotLight3D`, a second `DirectionalLight3D`, an `OmniLight3D` the light code did not make, or a `WorldEnvironment` setting fog, glow, ambient light or tone mapping; never the bake or haze through `EMISSION`. ADR-0017 Guidelines 1 and 2: `Camera3D` and `get_camera_3d` appear in `src/` only under `src/render/`, `Camera3D.new()` only in `render_bridge.gd`; `ViewKick` and `PictureView` only under `src/render/`, `src/presentation/combat/` and `src/app/`. ADR-0005 G1: the CI ban check fails the build.
**ADR Version**: ADR-0002 2026-12-12; ADR-0017 2026-12-13; ADR-0005 2026-12-12
**ADR status check**: Accepted, all. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW (text checks)
**Engine Notes**: none.

**Control Manifest Rules (Global, Cross-Cutting Constraints)**:
- Required: the CI ban check `tools/ci/spine_check.sh` fails the build on the greps the records list. (ADR-0005 G1; ADR-0004 G4)
- Forbidden (Rendering): the lines above. (ADR-0002 Guidelines; ADR-0017 Guidelines)

---

## Acceptance Criteria

*From ADR-0002 Validation 22 (the grep) and the greps of ADR-0002's and ADR-0017's Guidelines:*

- [ ] **GIVEN** a scratch copy of the tree with one forbidden line planted at a time (`TIME` in a `.gdshader`, `source_color` in a world shader, `CURRENT_RENDERER` in a shader other than `screen.gdshaderinc`, `vertex_lighting`, `EMISSION` in a grounded shader, `StandardMaterial3D` or `SpotLight3D` under `src/`, `OmniLight3D.new()` outside `light_pool.gd` and `warm_up_task.gd`, `Camera3D.new()` outside `render_bridge.gd`, `ViewKick` in `src/gameplay/`), **WHEN** the check runs, **THEN** it fails naming the file, the line and the rule each time; **AND** on the clean tree it passes, and a word such as `LIFETIME` does not trip the `TIME` rule.

---

## Implementation Notes

- `tools/ci/render_check.sh`, called from `tools/ci/spine_check.sh` as `sound_check.sh` and `input_check.sh` are; its test copies the tree to a scratch folder and plants each line there, never in the repository.
- Word matches (`\bTIME\b`) so the check cannot be satisfied or tripped by accident.
- The `OmniLight3D` allowance for `warm_up_task.gd` follows lead decision 13; if the lead rules otherwise, the warm-up asks `LightPool` for its lights and the allowance goes.

---

## Out of Scope

- Validation 22's second half (an animated surface still while the world is held): waits on lead decision 10.

---

## Files

- `tools/ci/render_check.sh`, `tools/ci/spine_check.sh`
- `tests/integration/render/render_ban_check_test.gd`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/render/render_ban_check_test.gd`, must exist and pass under `bash tests/run.sh`, with every planted line seen failing.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/boot-and-composition-root/story-007-ban-check-finds-planted-lines.md` (the ban check it joins)
- Unlocks: none; it guards every later render story.
