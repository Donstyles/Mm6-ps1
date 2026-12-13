# Story 009: Each `present` writes `world_time`, `stage_time` and `interface_time` from the game's clocks, wrapped, so an animated shader stops with its clock

> **Epic**: Period rendering and the render bridge
> **Status**: Complete
> **Layer**: Foundation (`src/render/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-13

## Context

No shader reads the engine's `TIME` (ADR-0002 Key Interfaces, Time in shaders). The bridge sets three global uniforms each frame from the game's clocks (ADR-0004), each wrapped modulo a period that is a whole multiple of every cycle a shader reads from it, so a 32-bit float stays exact in a long session and a held world holds its shaders still.

**GDD**: none (system 4 Period rendering has no GDD); `docs/architecture/adr-0002-rendering-path.md` stands in.
**Requirement**: none of this module's own.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0002: The rendering path; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0002 Key Interfaces: global uniforms `world_time`, `stage_time` and `interface_time`, set each frame by the render bridge from the game's clocks (architecture § 6.9), each wrapped modulo a period chosen for its use, so a shader that needs a cycle of P seconds reads its clock wrapped at a whole multiple of P. `present(clocks: ClockView)` sets the clocks' globals before the camera. ADR-0004 Decision 5: time comes only from `ClockView`.
**ADR Version**: ADR-0002 2026-12-12; ADR-0004 2026-12-12
**ADR status check**: Accepted, both. Ready, with lead decision 2 (the wrap period).

**Engine**: Godot 4.7.2 | **Risk**: HIGH (module rating); one `global_shader_parameter_set` per clock a frame.
**Engine Notes**: none beyond story 005's.

**Control Manifest Rules (Foundation, Rendering (ADR-0002))**:
- Required: an animated shader takes its time from `world_time`, `stage_time` or `interface_time`, wrapped modulo a whole multiple of its cycle. (ADR-0002 Key Interfaces, Guidelines)
- Forbidden: never `TIME` in a shader. (ADR-0002 Key Interfaces, Guidelines)
- Cross-cutting: time comes only from `ClockView`. (ADR-0004 D5)

---

## Acceptance Criteria

*From ADR-0002 Key Interfaces (Time in shaders) and Validation 22's held-world half, at the bridge's side:*

- [x] **GIVEN** a `ManualClockSource` whose world, stage and interface clocks stand at 10.0, 7.25 and P + 3.5 s (P the wrap period), **WHEN** `present` runs, **THEN** the three globals are 10.0, 7.25 and 3.5 (the last wrapped); **AND GIVEN** the world held for 30 frames (world step 0) while the interface clock runs, **THEN** `world_time` is the same value in every one of those frames and `interface_time` advances.

---

## Implementation Notes

- The wrap period P is not given by any record: lead decision 2. Proposed: one period for all three, 3600 s, a whole multiple of every cycle of 1, 2, 3, 4, 5, 6, 8, 10, 12, 15, 20, 30 and 60 s; a float holds 3600 to about 0.0002 s. Whatever is decided is one named constant with its reason, or a render knob if the lead says so.
- The bridge reads the clocks only from the `ClockView` `present` receives (never stored from `setup`).
- The pixel half of Validation 22 (the first animated world surface drawn the same in two frames 0.5 s apart while held) waits for a surface that animates (lead decision 10); the grep half is story 026.

---

## Out of Scope

- Any animated shader (none is decided yet: lead decision 10). The CI grep for `TIME` (story 026).

---

## Files

- `src/render/render_bridge.gd`
- `tests/unit/render/render_clock_globals_test.gd`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/render/render_clock_globals_test.gd`, must exist and pass under `bash tests/run.sh` (the values are read back through the bridge's recording seam or `global_shader_parameter_get`; if the dummy renderer keeps no globals, the test reads what the bridge handed to a recording writer, and the completion notes say so).

**Status**: [x] Created and passing: `tests/unit/render/render_clock_globals_test.gd` (5 tests), read through a recording writer (the headless renderer keeps no global values).

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-005-render-bridge-adds-the-global-shader-values.md`
- Unlocks: any animated world shader (none yet).

---

## Completion Notes (2026-12-13)

Complete: the criterion is met through the bridge's recording seam. Built ahead of story 005, which this story depends on (see Deviations).

- **Built**: `src/render/render_bridge.gd`, `RenderBridge extends Node`, holding only this story's part: constants `WORLD_TIME`, `STAGE_TIME`, `INTERFACE_TIME` and `SHADER_CLOCK_PERIOD` (3600.0, lead ruling 2, a named constant with its reason, not a knob); `_init(globals: ShaderGlobalWriter = null)`; `present(clocks: ClockView)`, which writes the three clocks each wrapped with `fposmod` at the period, read only from the `ClockView` it is handed; `static wrapped_clock(seconds)`. `src/render/shader_global_writer.gd`, `ShaderGlobalWriter`: `set_float(name, value)` calls `RenderingServer.global_shader_parameter_set`. Test double `tests/support/fakes/recording_shader_global_writer.gd`.
- **Test**: `tests/unit/render/render_clock_globals_test.gd`, 5 tests: the criterion's 10.0, 7.25 and P + 3.5 giving 10.0, 7.25 and 3.5; 30 held frames driven through `FrameLoop.run_frames` with `present` in `f6_present`, one equal `world_time` a frame and a rising `interface_time`; each `present` reading the view it is handed (two views); 3P + 10 wrapping to 10 and P to 0; the period 3600 and a whole multiple of every cycle the ruling lists.
- **Seen failing first**: the suite did not parse (`Identifier "RenderBridge" not declared`); then with `present` writing nothing: `line 45: expected Array[float]([10.0]), got Array[float]([])`, `line 47: expected Array[float]([3.5]), got Array[float]([])`, `line 65: one world_time a frame expected 30, got 0` (1 passed, 4 failed). Broken on purpose after green: no wrap gave `line 47: expected ... ([3.5]), got ... ([3603.5])` and `line 97: ... got ([10810.0])`; interface time written from the world clock gave `line 70: interface_time did not advance at frame 1` to 29 and `line 87`. Restored; 5 pass.
- **Probes (4.7.2)**: headless, `global_shader_parameter_get` answers null for an added global (the dummy keeps names, not values), hence the recording writer. Windowed under Compatibility, `global_shader_parameter_get` prints "should never be used outside the editor" and answers null, and setting a global that was never added prints `Condition "!global_shader_uniforms.variables.has(p_name)" is true`. With the three globals added first, a real `RenderBridge.new().present(view)` ran windowed under `gl_compatibility` with no engine error.
- **Deviations, Lead ruling needed**: (1) Story 005 is not built, so this story made the `RenderBridge` class itself with only `present`'s clock part; story 005 adds `setup` (ADR-0002's signature), the globals it adds and `teardown`. (2) The writer seam is a constructor argument (`RenderBridge.new(globals)`, null meaning the engine's own), since ADR-0002's `setup` signature has no place for it; story 005 may keep it or move it. (3) Until story 005 adds the three globals, the bridge must not be put in `f6_present` (Compatibility errors on a global never added). No App wiring was made here.
- **Run result: N/A**: no shader reads these clocks yet (lead ruling 10, no plain shader animates); the pixel half of Validation 22 waits for the first animated surface.

## Lead rulings (2026-12-13)

Built ahead of story 005: accepted. `RenderBridge.new(globals)` with null meaning the engine's writer is accepted; story 005 may keep or move it. App does not register `present` in `f6_present` until story 005 adds the three globals.
