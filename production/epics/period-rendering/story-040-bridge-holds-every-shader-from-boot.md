# Story 040: The render bridge holds every listed shader from boot, so no thread-loaded place leaks

> **Epic**: Period rendering
> **Status**: Ready
> **Layer**: Core (`src/render/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (written by the lead from world-structure story 012 ruling 2)

## Context

World-structure story 012 found that Godot 4.7.2 leaks one RefCounted per `#include` (4 for `spatial_env_baked`) at exit when a shader is first loaded on a loader thread, as a threaded place load does. A shader already held on the main thread does not leak.

## Acceptance Criteria

- [ ] **GIVEN** the render bridge set up at boot, **THEN** it loads, on the main thread, every shader in `WarmUpSource.SHADERS` and holds them until teardown.
- [ ] **GIVEN** the baked fixture court loaded through `ThreadedPlaceFiles` after the bridge is set up, with no test-side shader hold, **THEN** the run reports no ObjectDB leak at exit.
- [ ] **GIVEN** teardown, **THEN** the bridge releases the shaders and the run reports no leak.

## Files

- `src/render/render_bridge.gd`, `tests/integration/render/`; then remove the shader hold from `tests/integration/world/baked_place_load_test.gd` (a lead ruling line if it is outside this story's files).

## Dependencies

- Story 038 (Complete), world-structure 012 (Complete).
