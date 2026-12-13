# Story 025: The `WarmUpTask` draws every listed material behind the Loading screen, a batch a slice, with the sun's shadow on and 0 to 8 lights, and is done one slice after the last batch

> **Epic**: Period rendering and the render bridge
> **Status**: Complete
> **Layer**: Foundation (`src/render/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

No material may be drawn first in a play frame (ADR-0002 Guidelines). So every loading list ends with the render bridge's `WarmUpTask`, after the creature task and Figures' `figures_task`, so it sees every figure (ADR-0008 Decision 4). Each slice makes the next batch of materials visible in `WorldViewport` behind the Loading screen, with the place's sun and its shadow on and with 0 and then 1 to 8 dynamic lights reaching them, and returns; the engine compiles while drawing that frame. This story builds the task against a handed list of materials; the real place's and figures' lists come from ADR-0001 and ADR-0014 (Blocked), and putting the task in each loading list is World structure's and Game flow's.

**GDD**: none (system 4 Period rendering has no GDD); `docs/architecture/adr-0002-rendering-path.md` stands in.
**Requirement**: none of this module's own.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0002: The rendering path; ADR-0004: Frame order, modes and clocks; ADR-0008: Scene management and area loading; ADR-0013: Performance budgets and the reference machine
**ADR Decision Summary**: ADR-0002 Key Interfaces (the warm-up): `RenderBridge.warm_up_task() -> LoadingTask`, a `WarmUpTask` with `task_id()` `&"render_warm_up"`; its `begin()` lists every material the place and its figures use (each cell and part material, both `HAZE_FROM_INSTANCE` variants where used, each figure kind's two materials, each card kind and each glow); each slice makes the next batch visible in `WorldViewport` with the place's sun and its shadow on and with 0 and then 1 to 8 dynamic lights reaching it, and returns; it is `DONE` one slice after the last batch was drawn, and frees what it made. ADR-0004: the `LoadingTask` contract (`begin`, `run_slice(clocks) -> Status` of `WORKING`, `PROGRESSED`, `DONE`, `FAILED`, `abandon`, `failure_text_key`, `task_id`); a slice never waits. ADR-0008 Decision 4: the task is last in every list. ADR-0013 Decision 6: a slice stays within 8 ms (advisory time; counts block).
**ADR Version**: ADR-0002 2026-12-12; ADR-0004 2026-12-12; ADR-0008 2026-12-13; ADR-0013 2026-12-13
**ADR status check**: Accepted, all. The real lists of a baked place (ADR-0001) and figure kinds (ADR-0014) are Proposed and handed in by the test here. Ready, with lead decision 7 (the batch size).

**Engine**: Godot 4.7.2 | **Risk**: HIGH (ADR-0002 Knowledge Risk)
**Engine Notes**: under Compatibility no pipeline variant was logged compiling in play (light spike, L8; three under Mobile). Whether the warm-up removes every hitch on a real driver is Verification Required 7, Blocked with the first build.

**Control Manifest Rules (Foundation, Rendering (ADR-0002); Core, Places and loading)**:
- Required: every place change runs the `WarmUpTask`; no material is first drawn in a play frame. (ADR-0002 Key Interfaces, Guidelines)
- Guardrail: longest F0 slice 8 ms (proposed, advisory). (ADR-0013 D6)

---

## Acceptance Criteria

*From ADR-0002 Key Interfaces (the warm-up) and the `LoadingTask` contract:*

- [x] **GIVEN** a `WarmUpTask` handed 20 test materials (grounded, plain, both card forms) and a batch size of B, **WHEN** it runs slice by slice under the frame loop's Loading, **THEN** each slice makes at most B new materials visible in `WorldViewport` with a sun whose shadow is on and with 0 and then 1 to 8 dynamic lights reaching them, every material is drawn at least once with 0 lights and once with 8, the task answers `DONE` exactly one slice after the last batch was drawn, and its `task_id()` is `&"render_warm_up"`.
- [x] **GIVEN** a task part way through, **WHEN** it is `DONE` or `abandon()` is called, **THEN** every node, mesh and light it made is freed (none left in the tree, a WeakRef check), and a second `begin()` runs it from its start.

---

## Implementation Notes

- `begin()` takes its list from a handed source (a narrow base the bridge holds); this story's test hands a list. The real source reads the held place (ADR-0001) and Figures' kinds (ADR-0014): Blocked; the warm-up of a real place is checked by Validation 7 with the first build (EPIC.md).
- Lead decision 7: the batch size B is not given by any record. Proposed: a render knob `warm_up_batch`, 8 to start, so a slice's work stays a bounded count (ADR-0013: counts block, times advise).
- The 0 to 8 lights are the task's own temporary `OmniLight3D`s, shadow off, made once and freed at the end (the only lights not made by the light code, by the record's own warm-up rule; lead to confirm against the Guidelines line "an `OmniLight3D` that the light code did not make", lead decision 13).

---

## Out of Scope

- Putting the task in every loading list (world-structure-and-loading epic; ADR-0008 Decision 4). The real material lists (Blocked). Validation 7's first-10-seconds frame check (Blocked with the first build).

---

## Files

- `src/render/warm_up_task.gd`, `src/render/render_bridge.gd` (`warm_up_task()`)
- `tests/integration/render/render_warm_up_task_test.gd`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/render/render_warm_up_task_test.gd`, must exist and pass under `bash tests/run.sh`; the "made visible" part (what was drawn) runs in the picture runner if the headless renderer draws nothing, and the completion notes say which part ran where.

**Status**: [x] Created: `tests/integration/render/render_warm_up_task_test.gd` passes (6 tests) under `bash tests/run.sh`. The headless run checks what the task made visible, in which slice, with which lights, and that it freed it all; the engine's compile while drawing is Validation 7 (Blocked with the first build).

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-005-render-bridge-adds-the-global-shader-values.md`, `story-006-world-display-and-world-viewport.md`
- Other epics: `LoadingTask` (frame-loop-and-modes, built). Putting it in every loading list: `production/epics/world-structure-and-loading/EPIC.md`.
- Unlocks: the warm-up line of every loading list (world-structure-and-loading).

## Lead note (2026-12-14)

ADR-0002's amendment of 2026-12-14 (`LightPool`'s interface) replaces this story's own `OmniLight3D`s: each slice calls `LightPool.lend(count, at, reach)` and the task calls `end_lend()` at DONE or abandon. `render_check.sh` keeps `OmniLight3D` to `light_pool.gd` alone (story 026 ruling 1).

## Completion Notes

Built 2026-12-13. Status **Complete**.

### What was built

`src/render/warm_up_source.gd` (`WarmUpSource`, the narrow base: `materials() -> Array[Material]`), `src/render/warm_up_task.gd` (`WarmUpTask extends LoadingTask`), and in `src/render/render_bridge.gd` `set_warm_up_source()` and `warm_up_task()`. Per the lead note, the lights are `LightPool.lend(count, at, reach)` and `end_lend()` at DONE or abandon; `warm_up_task.gd` makes no `OmniLight3D`. `warm_up_batch` was already a render knob (8 in the shipped file). A batch (a row of quads, `material_override` the listed material, shadows on, under node `WarmUp` in `WorldViewport` in front of its camera) stays up for 9 slices, one a light count 0 to 8; the slice after the last batch's 8 lights frees all and answers `DONE`.

### Test, seen failing first

`BROKEN tests/integration/render/render_warm_up_task_test.gd: the suite does not load` (no `WarmUpSource`), then 6 passes once built.

### Deliberate breaks, each caught and restored (byte for byte)

1. `end_lend()` removed from the free: `line 171: the lend is over expected 0, got 8` (done and abandon tests).
2. The batch ignored (every material in the first batch): the "at most a batch of new materials" and the abandon tests fail.

Lead ruling needed: a batch is held for 9 slices (a light count each), so a place of 100 materials at batch 8 is 13 x 9 + 1 = 118 frames of Loading (about 2 s at 60). The story says "0 and then 1 to 8 lights" but not whether each is a slice; say if 0 and 8 alone would do (2 a batch).
Lead ruling needed: the task trusts the bridge's sun (the test hands one with its shadow on); it does not set the sun's shadow itself, and makes each body cast shadows. Under Compatibility one shader build serves every light count, so the lights matter little there; they matter under Mobile.
Lead ruling needed: every body is a `QuadMesh`, whatever the material's real mesh (a grounded cell's attributes may differ); Validation 7 on the first build decides if the mesh format needs matching.

## Lead rulings (2026-12-14)

1. Each batch stays up for all nine light counts, 0 to 8. About 2 s of Loading for a place of 100 materials is accepted, because Loading is when this cost belongs. If Validation 7 on a real card shows that only some light counts make new variants, the slices are cut to those, as a new story.
2. The task relies on the bridge's sun shadow, which is always on while a place loads (ADR-0002). It does not set the shadow itself.
3. Warm-up bodies are `QuadMesh`. Validation 7 on the first build decides whether the real mesh format must be matched.
