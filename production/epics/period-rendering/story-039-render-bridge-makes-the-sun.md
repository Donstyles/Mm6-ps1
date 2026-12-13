# Story 039: The render bridge makes the place's Sun, so no light is made outside src/render

> **Epic**: Period rendering
> **Status**: Complete
> **Layer**: Core (`src/render/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (written by the lead from world-structure story 007 ruling 1)

## Context

ADR-0008 Decision 4 has `LoadPlaceTask` put a `Sun` in each place, but `render_check.sh` bans `DirectionalLight3D.new` outside `src/render/` (story 026 ruling). World-structure story 007 gave `WorldStructure.setup` an optional `sun_maker: Callable`. This story gives the render side the maker that App hands in.

## Acceptance Criteria

- [x] **GIVEN** the render bridge, **THEN** `make_sun() -> DirectionalLight3D` returns a new light set up as the period look wants (shadow settings, light mask and the energy the render knobs give), not yet in the tree.
- [x] **GIVEN** a place loaded through `LoadPlaceTask` with `render_bridge.make_sun` as the maker, **THEN** the place's `Sun` is that light, and the render bridge's `place_loaded` handling finds it without a fault.
- [x] **GIVEN** `render_check.sh`, **THEN** it still finds no light made outside `src/render/`.

## Files

- `src/render/render_bridge.gd`, `tests/integration/render/`. App's hand-over is boot or world-structure story 013's (a "Lead ruling needed:" line if it is needed sooner).

## Test Evidence

**Status**: [x] Created. `tests/integration/render/render_bridge_make_sun_test.gd` 5 tests pass (a new light each call, not in the tree; the fixed shadow settings; cull mask of all 20 layers; energy `SUN_ENERGY` and white; nothing handed to the bridge before `place_loaded`). `tests/integration/render/render_bridge_sun_maker_place_test.gd` 2 tests pass (through the place harness with `render_sun_maker_harness.gd`, a `PlaceHarness` whose sun maker is handed in: the place's one `Sun` is the bridge's light, in the tree; `present` after `place_loaded` finds it over the real `LedgerRenderView` with no fault, points it the manifest's way and applies look d from the knobs). All 30 render suites, 286 tests, pass. `render_check.sh` and `spine_check.sh` exit 0. Not player-observable until App hands the maker (world-structure story 013), so no still.

## Build notes (builder, 2026-12-14)

- `RenderBridge.make_sun()`: a new `DirectionalLight3D` with the fixed shadow settings (now one static `_set_sun_fixed`, also used by `_apply_shadow_look`), `light_cull_mask` `SUN_CULL_MASK` (layers 1 to 20, ADR-0002 Decision 12) and `light_energy` `SUN_ENERGY` 1.0. It is not pointed and takes no shadow look: `place_loaded` finds it and the next `present` points it and applies `shadow_look` from the knobs, as for any sun.
- Seen failing: the first suite did not load (`Cannot find member "SUN_ENERGY" in base "RenderBridge"`; no `make_sun`).
- Breaks, each restored: no `light_cull_mask` line failed `test_make_sun_cull_mask_holds_every_layer`; `make_sun` returning null failed `test_place_loaded_with_make_sun_holds_that_light_as_its_sun` and `test_place_loaded_handling_finds_the_made_sun_without_a_fault`; no `_set_sun_fixed` in `make_sun` failed `test_make_sun_sets_the_suns_fixed_shadow_settings`.
- Leak trap found: one suite holding both the place harness and a static read of `RenderKnobs`, `ViewKnobs` or `ShadowLook` members (`_rig.knobs`, `_rig.view_knobs`, a `ShadowLook` typed local) left those scripts in use at exit when run alone (none per test; clean in the whole run). The place test is a suite of its own and reads them through `get`/`call`. Worth a line in `tests/README.md` "Known leak traps" (not edited: outside this story's files).
- Lead ruling needed: the story asks for "the energy the render knobs give", but no render knob holds a sun energy, and ADR-0002 Decision 4 says the sun takes no colour or brightness of its own (the sun branch of `env_ground_light.gdshaderinc` never reads `LIGHT_COLOR`). Built as the fixed `RenderBridge.SUN_ENERGY` 1.0 rather than a knob that would change nothing on screen; add a `sun_energy` knob (render_knobs.json, RenderSchema, ADR-0002 knob table) only if the lead wants one.
- Lead ruling needed: App's hand-over of `render_bridge.make_sun` to `WorldStructure.setup` (src/app, not edited) is world-structure story 013's; until then `tests/harness/place_harness.gd` still hands `DirectionalLight3D.new`.

## Dependencies

- World-structure story 007 (Complete). Must land before world-structure story 013.

## Lead rulings (2026-12-14, after build)

1. `SUN_ENERGY` stays a fixed 1.0, not a knob: ADR-0002 Decision 4 gives the sun no brightness of its own and the ground-light shader never reads it. The criterion's "energy the render knobs give" is corrected to this.
2. App hands `render_bridge.make_sun` to `WorldStructure.setup` in world-structure story 013.
