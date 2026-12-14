# Story 013b: The game closes clean after a place has loaded: no leaked objects, no resources in use, no removed-global warnings

> **Epic**: World structure and area loading
> **Status**: Ready
> **Layer**: Core (`src/world/`, with `src/app/` and render-bridge lines as the cause demands)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Story 013's windowed run (`tests/integration/app/world_structure_shot.tscn`) loads `gate_court` and closes through `close_if_asked`. At quit it printed `8 ObjectDB instances were leaked at exit` and `6 resources still in use at exit`, naming `log_sink.gd`, `log.gd`, `field_writer.gd`, `load_result.gd`, `world_state.gd` and `world_tuning.gd`, and many `Shader uses global parameter 'haze_*' ... removed` warnings raised from `light_pool.gd:424` inside the render bridge's teardown. Boot story 020's shot (Title, no place loaded) exits clean, and the headless in-process tests show neither. Story 013's builder suspected the `LoadPlaceTask` that `GameFlow._launch_tasks` keeps for "Try again".

**ADR Governing Implementation**: ADR-0005 (composition root, teardown order), ADR-0004 (frame loop), ADR-0002 (rendering path, global shader parameters), ADR-0001 (places).
**Engine**: Godot 4.7.2 | **Risk**: MEDIUM

## Acceptance Criteria

- [ ] **GIVEN** the windowed run of story 013's shot to its first Exploring frame and then closed through `close_if_asked`, **THEN** the output holds no `ObjectDB instances were leaked`, no `resources still in use at exit`, no `RID allocations of type` and no `ERROR:` line.
- [ ] **GIVEN** the same run, **THEN** no `Shader uses global parameter ... removed` line is printed: every material that reads a global parameter is freed, or stops being drawn, before the parameter is removed.
- [ ] **GIVEN** a headless whole-game test that loads `gate_court`, reaches Exploring and runs App's teardown in a child process, **THEN** that process prints none of the lines above, so the leak is caught without a window.
- [ ] **GIVEN** the cause found, **THEN** it is named in Builder notes with the probe that showed it (for example `--verbose`, or bisecting the warm-up, the camera and the kept launch tasks), and a known-leak-trap entry is added to `tests/README.md` if it is a pattern other code could repeat.

## Implementation Notes

- Start from the child-process probe pattern in `tests/integration/app/app_closing_probe.gd` (boot story 020).
- Suspects in order: the launch tasks `GameFlow` keeps for "Try again"; a `LoadResult` or `FieldWriter` held by a signal binding; the bridge removing globals before the place's materials are freed (teardown order between World structure and the render bridge).
- A change to `src/app/` teardown order is the lead's; the builder of this story is allowed it.

## Files

- `tests/integration/app/` (a child-process probe for the loaded-place close)
- whichever of `src/world/`, `src/app/`, `src/render*/` holds the cause

## Test Evidence

**Story Type**: Integration
**Required evidence**: the probe test passing; `run-log.txt` of a windowed run with clean exit in `production/qa/evidence/world-structure-story-013b-clean-exit/`.

## Dependencies

- Depends on: `story-013-app-builds-world-structure-and-loads-gate-court.md`
- Unlocks: none
