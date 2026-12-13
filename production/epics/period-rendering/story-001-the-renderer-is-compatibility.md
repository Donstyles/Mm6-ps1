# Story 001: The renderer is Compatibility: both renderer keys, the feature tag and `project.yaml` change in one commit, and the running engine reports `gl_compatibility`

> **Epic**: Period rendering and the render bridge
> **Status**: Complete
> **Layer**: Foundation (project settings; ADR-0002 and the manifest's "Rendering (ADR-0002)")
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 2 (critical path: every later picture, and ADR-0013's benchmark, needs it)
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-13

## Context

This is ADR-0002's acceptance story (Migration Plan, "The renderer setting"). `project.godot` still says `renderer/rendering_method="forward_plus"` with `config/features` naming "Forward Plus", and `project.yaml` says `rendering: "Forward+"`. Neither file may change before this story, and both change in the same commit. ADR-0002's Last Verified leaves one check to this story: probe `prototypes/adr-probes/adr-0002/probe-0002b/` read only the defaults (`rendering_method` `forward_plus`, `.mobile` `mobile`, `.web` `gl_compatibility`), so "that the two keys set to `gl_compatibility` give that method is the acceptance story's to check".

Every earlier screenshot in `production/qa/evidence/` was taken with the renderer forced to `gl_compatibility` on the command line; after this story the project setting itself picks it.

**GDD**: none (system 4 Period rendering has no GDD, Not Started); `docs/architecture/adr-0002-rendering-path.md` stands in.
**Requirement**: none of this module's own. Serves every requirement the epic lists under "Requirements served"; it is the precondition for all of them.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0002: The rendering path; ADR-0013: Performance budgets and the reference machine
**ADR Decision Summary**: ADR-0002 Decision 1: the renderer is Compatibility (`gl_compatibility`) on the PC. Migration Plan: under `[rendering]` set `renderer/rendering_method="gl_compatibility"` and `renderer/rendering_method.mobile="gl_compatibility"` (4.7.2's default for the second is `mobile`; set so no export picks another), and `config/features` to name "GL Compatibility"; `project.yaml` to `rendering: "Compatibility"` in the same commit. Key Interfaces: `max_lights_per_object` stays 8 and `max_renderable_lights` 32, the defaults, so neither is written. ADR-0013 Decision 9: the benchmark flags any method but `gl_compatibility`; this story is its precondition.
**ADR Version**: ADR-0002 2026-12-12; ADR-0013 2026-12-13
**ADR status check**: Accepted, both (ADR-0002 on 2026-12-13). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (ADR-0002 Knowledge Risk)
**Engine Notes**: `RenderingServer.get_current_rendering_method()` and `get_current_rendering_driver_name()` are what the real-card kit (`prototypes/real-card-kit-spike/main.gd`) and probe 0002b used. Run headless, probe 0002b printed the configured method (`forward_plus`), so the headless test can read the method; the driver (`opengl3`) is only seen with a display, hence the windowed run.

**Control Manifest Rules (Foundation, Rendering (ADR-0002))**:
- Required: the renderer is Compatibility; this story sets both renderer keys to `gl_compatibility`, `config/features` to "GL Compatibility", and `project.yaml` to `rendering: "Compatibility"` in the same commit. (ADR-0002 D1, Migration Plan)
- Global, Performance Budgets: the benchmark run waits for this story. (ADR-0013 D9)

---

## Acceptance Criteria

*From ADR-0002 Migration Plan and Last Verified (the check left to this story):*

- [x] **GIVEN** `project.godot` with `renderer/rendering_method="gl_compatibility"` and `renderer/rendering_method.mobile="gl_compatibility"` under `[rendering]`, `config/features=PackedStringArray("4.7", "GL Compatibility")`, and `project.yaml` with `rendering: "Compatibility"`, **WHEN** the engine starts under `bash tests/run.sh`, **THEN** `ProjectSettings` gives `gl_compatibility` for both keys, the feature list names "GL Compatibility" and not "Forward Plus", `RenderingServer.get_current_rendering_method()` is `gl_compatibility`, and the `rendering:` line of `project.yaml` reads `"Compatibility"`.
- [x] **GIVEN** the same files, **WHEN** the game is launched windowed under xvfb with no `--rendering-method` or `--rendering-driver` argument, **THEN** it reports method `gl_compatibility` and driver `opengl3`, the title shows, and the whole `bash tests/run.sh` passes as it did before the change.

---

## Implementation Notes

- Change only the three `project.godot` lines and the one `project.yaml` line. `renderer/rendering_method.web` already defaults to `gl_compatibility` and is not written. Do not write `max_lights_per_object` or `max_renderable_lights` (defaults 8 and 32 are the decision).
- Write `config/features` by hand in the form the editor writes it; opening the editor afterwards must not rewrite it.
- The windowed check prints the method and driver from a test scene or a one-line debug print, and its output line goes into the evidence note. The title screenshot is the same view as `production/qa/evidence/title-story-002-title-screen-shown/`, now under the project's own setting.
- Not this story's files: the control manifest's Engine line ("still say Forward+ until ADR-0002's acceptance story sets them") and the measuring epic's "benchmark waits" line are updated by the coordinator when this story closes.
- Commit (when the owner asks) as `chore: set the renderer to Compatibility (ADR-0002 acceptance)`, body `Story: period-rendering-001`.

---

## Out of Scope

- Any shader, light or viewport work (stories 005 onward). The benchmark itself (measuring-and-budgets epic). ADR-0002 Validation 2's run under Mobile (story 027).

---

## Files

- `project.godot`, `project.yaml`
- `tests/integration/render/render_renderer_is_compatibility_test.gd`
- `production/qa/evidence/period-rendering-story-001-compatibility/` (title screenshot and the method and driver line)

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/render/render_renderer_is_compatibility_test.gd`, must exist and pass under `bash tests/run.sh` (seen failing first, before the files change). Because the change is player-observable, also a retained title screenshot under the project setting with its method and driver line, in `production/qa/evidence/period-rendering-story-001-compatibility/`.

**Status**: [x] Created and passing: `tests/integration/render/render_renderer_is_compatibility_test.gd` (5 tests); title screenshot, method and driver line and stamp in `production/qa/evidence/period-rendering-story-001-compatibility/`.

---

## Dependencies

- Depends on: none.
- Unlocks: every other story of this epic; the benchmark run in `production/epics/measuring-and-budgets/EPIC.md` (its `gl_compatibility` precondition).

---

## Completion Notes (2026-12-13)

Complete: both criteria met.

- **Built**: `project.godot`: `config/features=PackedStringArray("4.7", "GL Compatibility")`, and under `[rendering]` `renderer/rendering_method="gl_compatibility"` and `renderer/rendering_method.mobile="gl_compatibility"` (the form the editor writes). `project.yaml`: `rendering: "Compatibility"`. Nothing else in either file was changed; `max_lights_per_object` and `max_renderable_lights` are not written (the test checks both stay 8 and 32 and are absent from the file). The `[navigation]` and Jolt lines in `project.godot` are world queries story 009's, not this story's.
- **Test**: `tests/integration/render/render_renderer_is_compatibility_test.gd`, 5 tests: both keys, the feature list (has "GL Compatibility", lacks "Forward Plus"), `RenderingServer.get_current_rendering_method()`, the one `rendering:` line of `project.yaml`, and the two light limits at their unwritten defaults.
- **Seen failing first** (before the files changed): `line 24: rendering/renderer/rendering_method expected "gl_compatibility", got "forward_plus"`; `line 25: ... .mobile expected "gl_compatibility", got "mobile"`; `line 30: features ["4.7", "Forward Plus"] lack GL Compatibility`; `line 35: expected "gl_compatibility", got "forward_plus"`; `line 45: expected "Compatibility", got "Forward+"` (1 passed, 4 failed). Broken on purpose after green (the `.mobile` line removed, `project.yaml` set back to `Forward+`): 2 failed, the same lines 25 and 45; restored.
- **Probes (4.7.2, this container)**: before the change, windowed under xvfb with no override the engine ran `Vulkan 1.4.318 - Forward+` on llvmpipe (method `forward_plus`, driver `vulkan`). After it, with no `--rendering-method` or `--rendering-driver`: `OpenGL API 4.5 (Core Profile) Mesa 25.2.8 - Compatibility - Using Device: Mesa - llvmpipe` and `PROBE method=gl_compatibility driver=opengl3`. Headless reports the configured method and driver name (`gl_compatibility`, `opengl3` after; `forward_plus`, `vulkan` before).
- **Run result: OBSERVED**: the title screen under the project's own setting: the sheet plate with "The Folded Kingdom", the hand on "New game" (struck through, unavailable), "Load" struck through, "Quit", and the reason line "Comes with the first place" on the brown table. `production/qa/evidence/period-rendering-story-001-compatibility/01-title-under-project-setting-1152x648.png` (Movie Maker frame 89 of 90, 1152x648, the project's unset viewport size). Against `title-story-002-title-screen-shown/01-real-game-title-1152x648.png` it differs only in the box (327, 488) to (497, 502), the reason line interface-kit story 011 added after that shot; against the same launch under Forward+ it is within 1 in 255. The method and driver lines are in `method-and-driver.txt` beside it; `stamp.txt` hashes the three files.
- **Visual captures**: every script under `tests/visual/` and the title were run in two scratch copies of the project, Forward+ (no override) and Compatibility (this change). All exited 0 with the same log lines (the container's missing sound card, and App's known fault when `--quit-after` ends the title run). Pixel differences between the two renderers are at most 2 in 255 everywhere (anti-aliased text edges); 36 of the 139 images are identical. No capture behaves differently, so no before and after pair is kept.
- **Suite**: `bash tests/run.sh` 1541 passed, 0 failed, 222 suites (1488 and 217 before this run's three stories); `tests/support/selfcheck.sh` and `tools/ci/spine_check.sh .` pass. One mid-run full suite showed 4 spine failures from `src/core/world_query/physics_world_query.gd:24` (another builder's in-progress doc comment holding `print(`); fixed by them, green on re-run.
- **Owed (coordinator)**: the control manifest's Engine line and the measuring epic's "benchmark waits" line (Implementation Notes). The commit, when the owner asks: `chore: set the renderer to Compatibility (ADR-0002 acceptance)`, body `Story: period-rendering-001`.
- **Side observation, not this story's**: the committed evidence in `interface-kit-story-007-five-states`, `-010-screen-shown` and `-012-sheet-frame` differs from today's render under either renderer (up to 181 in 255 over large areas), so those shots predate later kit look changes.

## Lead rulings (2026-12-13)

Accepted as built; the screenshot was looked at by the lead (title under Compatibility, same as Forward+ within 1 in 255). The stale evidence of interface-kit stories 007, 010 and 012 (older than later look changes) is owed a retake, not caused by this change.
