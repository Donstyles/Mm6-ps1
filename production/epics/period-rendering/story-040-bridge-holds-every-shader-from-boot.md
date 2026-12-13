# Story 040: The render bridge holds every listed shader from boot, so no thread-loaded place leaks

> **Epic**: Period rendering
> **Status**: Complete
> **Layer**: Core (`src/render/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (written by the lead from world-structure story 012 ruling 2)

## Context

World-structure story 012 found that Godot 4.7.2 leaks one RefCounted per `#include` (4 for `spatial_env_baked`) at exit when a shader is first loaded on a loader thread, as a threaded place load does. A shader already held on the main thread does not leak.

## Acceptance Criteria

- [x] **GIVEN** the render bridge set up at boot, **THEN** it loads, on the main thread, every shader in `WarmUpSource.SHADERS` and holds them until teardown.
- [x] **GIVEN** the baked fixture court loaded through `ThreadedPlaceFiles` after the bridge is set up, with no test-side shader hold, **THEN** the run reports no ObjectDB leak at exit.
- [x] **GIVEN** teardown, **THEN** the bridge releases the shaders and the run reports no leak.

## Files

- `src/render/render_bridge.gd`, `tests/integration/render/`; then remove the shader hold from `tests/integration/world/baked_place_load_test.gd` (a lead ruling line if it is outside this story's files).

## Dependencies

- Story 038 (Complete), world-structure 012 (Complete).

## Build notes (2026-12-14)

**Files**: `src/render/render_bridge.gd` (`setup` calls the new `_hold_shaders()` after `_add_globals()`: each path of `WarmUpSource.SHADERS` loaded with `ResourceLoader.load` on the main thread into `_held_shaders`, a path that does not load as a `Shader` one fault and left out; new `held_shaders()` returns a copy; `teardown` clears it; class, `setup` and `teardown` comments say so); `tests/integration/render/render_bridge_shader_hold_test.gd` (new, 3 tests).

**Tests**: criterion 1 `test_setup_holds_every_listed_shader_in_list_order`; criterion 2 `test_baked_court_loaded_threaded_after_setup_reaches_exploring_with_no_shader_hold` (bakes the fixture court to `user://` in a second engine process, sets up the bridge from `RenderRig`, loads through `ThreadedPlaceFiles` with no test-side hold; the run's exit is the leak check); criterion 3 `test_teardown_releases_every_held_shader` (each held shader's weak reference is empty after `teardown`). Suite alone: 3 passed, exit 0. `integration/render`: 125 passed, exit 0. `baked_place_load_test.gd`: 4 passed, exit 0. Whole run: 2666 passed, 6 failed, all six in `movement_creatures_test.gd` (another builder's uncommitted movement work), no leak line. `spine_check.sh` and `render_check.sh` find nothing.

**Seen failing** (a `held_shaders()` stub answering `[]`, nothing held): 0 passed, 3 failed (`every listed shader, in the list's order expected [...14 paths], got []`; `the bridge still holds them expected 14, got 0`; `one shader a path was held expected 14, got 0`), and `WARNING: 2 ObjectDB instances were leaked at exit`, exit 3. Two, not story 012's four per run: the far picture loads its three shaders on the main thread in `setup`, so the includes they share with `spatial_env_baked` are already held.

**Deliberate breaks** (each restored, suite green after):
1. `_held_shaders.clear()` removed from `teardown`: `test_teardown_releases_every_held_shader` failed, `nothing held after teardown expected 0, got 14` and `spatial_env_baked.gdshader freed once the bridge let go (got Resource(...))` for each path.
2. `_hold_shaders` loops over `WarmUpSource.SHADERS.slice(1)` (the cells' shader left out): `test_setup_holds_every_listed_shader_in_list_order` failed (`spatial_env_baked.gdshader is in the resource cache`), and the threaded and teardown tests failed `expected 14, got 13`. No leak line in that run: the other held shaders already hold every include the cells' shader has, so the leak is per include, not per shader.

**World test's hold kept**: `tests/integration/world/baked_place_load_test.gd` sets up no render bridge (it builds only `PlaceHarness`), so its `_held_shader` workaround stays, per the brief.

Lead ruling needed: `tests/integration/world/baked_place_load_test.gd` (`CELL_SHADER`, `_held_shader`, and the two `_held_shader = ResourceLoader.load(CELL_SHADER)` lines in the criterion 2 and 3 tests): it sets up no render bridge, so its test-side shader hold stays. Keep it as the world suite's stand-in for the bridge, or have the world suite set up a `RenderRig` bridge before its threaded loads and drop the hold (a world-structure change outside this story's files). Its comment "The game holds its shaders from warm-up (Lead ruling needed, story 012)" is now stale: the game holds them from the bridge's `setup` (story 040).

## Lead rulings (2026-12-14, after build)

1. The world suite's own shader hold stays as its stand-in for the bridge (it sets up no render bridge); its comment now points here.
