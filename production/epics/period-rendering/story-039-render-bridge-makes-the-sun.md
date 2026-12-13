# Story 039: The render bridge makes the place's Sun, so no light is made outside src/render

> **Epic**: Period rendering
> **Status**: Ready
> **Layer**: Core (`src/render/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (written by the lead from world-structure story 007 ruling 1)

## Context

ADR-0008 Decision 4 has `LoadPlaceTask` put a `Sun` in each place, but `render_check.sh` bans `DirectionalLight3D.new` outside `src/render/` (story 026 ruling). World-structure story 007 gave `WorldStructure.setup` an optional `sun_maker: Callable`. This story gives the render side the maker that App hands in.

## Acceptance Criteria

- [ ] **GIVEN** the render bridge, **THEN** `make_sun() -> DirectionalLight3D` returns a new light set up as the period look wants (shadow settings, light mask and the energy the render knobs give), not yet in the tree.
- [ ] **GIVEN** a place loaded through `LoadPlaceTask` with `render_bridge.make_sun` as the maker, **THEN** the place's `Sun` is that light, and the render bridge's `place_loaded` handling finds it without a fault.
- [ ] **GIVEN** `render_check.sh`, **THEN** it still finds no light made outside `src/render/`.

## Files

- `src/render/render_bridge.gd`, `tests/integration/render/`. App's hand-over is boot or world-structure story 013's (a "Lead ruling needed:" line if it is needed sooner).

## Dependencies

- World-structure story 007 (Complete). Must land before world-structure story 013.
