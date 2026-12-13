# Story 026: The render ban check finds every forbidden line planted in a shader or script, `TIME` among them, and passes a clean tree

> **Epic**: Period rendering and the render bridge
> **Status**: Complete
> **Layer**: Foundation (`tools/ci/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-13 (built by the shader specialist)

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

**Status**: [x] Created and passing: `tests/integration/render/render_ban_check_test.gd`

---

## Dependencies

- Depends on: `production/epics/boot-and-composition-root/story-007-ban-check-finds-planted-lines.md` (the ban check it joins)
- Unlocks: none; it guards every later render story.

---

## Completion Notes

Built: `tools/ci/render_check.sh` (called from `tools/ci/spine_check.sh`), `tests/integration/render/render_ban_check_test.gd` (8 tests; the tree is copied to a scratch folder under the throwaway `user://`, 19 forbidden lines are planted one at a time, 9 allowed homes are planted and must pass).

**Seen failing (before `render_check.sh` existed):** `1 passed, 7 failed`; e.g. `bash: /home/user/Mm6-ps1/tools/ci/render_check.sh: No such file or directory ... expected 1, got 127` for every planted line, `test_the_real_tree_passes ... expected 0, got 127`, `test_spine_check_runs_the_render_check ... spine_check.sh runs it`. Then `8 passed, 0 failed`.

**Deliberate breaks, each caught, then restored (diffed clean):** TIME rule without `\b` (caught by `test_lifetime_does_not_trip_the_time_rule` and the allowed-homes test); `warm_up_task.gd` allowed to make an OmniLight3D (caught by the planted-lines test); renderer test allowed everywhere (caught by the allowed-homes test: `screen.gdshaderinc` planted line no longer proves anything, and the planted renderer lines escape); `vertex_lighting` rule deleted (caught); EMISSION check given no files (caught); spine check pointed at a wrong file name (caught by `test_spine_check_fails_on_a_planted_line_through_the_render_check`, which plants a Camera3D line only the render check knows).

Rules: TIME, source_color (non canvas_item shaders), renderer test outside `screen.gdshaderinc`, `vertex_lighting`, EMISSION in a grounded shader, StandardMaterial3D, SpotLight3D, `DirectionalLight3D.new(` outside `src/render/`, OmniLight3D (`.new(` or a scene node) outside `light_pool.gd`, environment fog/glow/ambient/tonemap assignments, Camera3D or `get_camera_3d` outside `src/render/`, `Camera3D.new(` outside `render_bridge.gd`, `ViewKick`/`PictureView` outside `src/render/`, `src/presentation/combat/`, `src/app/`. Output is `[rule]` then `file:line:text`.

Lead ruling needed: (1) The story AC allows `OmniLight3D.new()` in `warm_up_task.gd`; lead ruling 13 says the warm-up borrows lights from `LightPool`, so the allowance is NOT made (only `light_pool.gd`). Story 025 must borrow, or this line changes. (2) "Grounded shader" has no marker in the records: I take a world shader that defines `void light(` or whose file name holds `grounded`. (3) Who may make the sun: `DirectionalLight3D.new(` is allowed anywhere under `src/render/`; a second sun in a scene is not seen (review). (4) The `WorldEnvironment` rule is any assignment of fog, glow, ambient or tone mapping properties in script or a resource under `src/` or `assets/`; any such line fails, even one that sets a default. (5) Shaders of `shader_type canvas_item` are exempt from the `source_color` rule (the interface's). (6) The check reads `src/` and `assets/` only, so `prototypes/` (which holds `TIME`) is not scanned. (7) No `src/app/` change needed.

## Lead rulings (2026-12-14)

1. **OmniLight3D in `warm_up_task.gd` stays banned.** EPIC lead ruling 13 stands: the warm-up borrows its lights from `LightPool`. Story 025 borrows; the story text's allowance is superseded by this ruling.
2. **"Grounded shader"** is a world shader that defines `void light(` or whose file name contains `grounded`. Accepted.
3. **The sun:** `DirectionalLight3D.new` anywhere under `src/render/` is accepted. One sun per scene is the bridge's own rule, proved by story 029, not by a text scan.
4. **Environment rule:** any assignment of fog, glow, ambient or tonemap properties fails, even one that writes a default. Accepted: the bridge alone sets the environment from the manifest.
5. **Scope:** `src/` and `assets/`. `prototypes/` are throwaway and are not shipped. Accepted.
