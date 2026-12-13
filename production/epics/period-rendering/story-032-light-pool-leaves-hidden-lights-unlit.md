# Story 032: `LightPool` leaves a play light unlit for the frame when its piece is hidden and its reach touches no drawn piece, and its handle stays valid

> **Epic**: Period rendering and the render bridge
> **Status**: Complete
> **Layer**: Foundation (`src/render/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-14

## Context

ADR-0020 Decision 3's light row. A light in a piece the eye cannot see may still light a wall the eye does see; so a light is left unlit only when its own piece is not drawn **and** no piece in the row has a box within its `omni_range`. The light keeps its slot and handle; the count rules of story 012 are unchanged. ADR-0002 Decision 12's masks still hold light inside the drawn rooms.

**GDD**: none (system 4 Period rendering has no GDD); `docs/architecture/adr-0002-rendering-path.md` (amended 2026-12-14, third) and `docs/architecture/adr-0020-layered-places-visibility-and-activity.md` stand in.
**Requirement**: none of this module's own.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decision 3 (`LightPool` row); ADR-0002 amendment 2026-12-14 (third)
**ADR Decision Summary**: ADR-0020 Decision 3: each frame in `f6_present` the render bridge's `PieceCuller` takes the eye piece from the shown eye (held on -1) and, on a change, applies the difference of the two rows with `RenderingServer.instance_set_visible` on the RIDs the loader collected; part pictures by their piece; `LightPool` leaves unlit a light whose piece is hidden and whose reach touches no drawn piece; the far picture stops updating when no far-form bit and no open-air piece is in the row; sound is never culled; no other code changes a cell mesh's visibility.
**ADR Version**: ADR-0020 2026-12-14 (Accepted 2026-12-14); ADR-0002 amended 2026-12-14
**ADR status check**: Accepted, all (ADR-0020 accepted 2026-12-14 by the technical director on the owner's explicit confirmation; ADR-0001 accepted 2026-12-14). Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Compatibility (OpenGL 3.3); pictures on Mesa llvmpipe under Xvfb. The far picture's draw order within one frame is unmeasured (ADR-0020 Verification Required 3); check every engine name against `docs/engine-reference/godot/`.

**Control Manifest Rules (Foundation, Rendering (ADR-0002); ADR-0020 Guidelines until the manifest carries them)**:
- Required: the render bridge alone writes the cameras, the sun, lights and shader globals, once a frame in `f6_present`. (ADR-0002, ADR-0017)
- Required: `PieceCuller`, `CreatureActivity` and the bake's table step allocate nothing per frame after their first use; rows are copied into packed arrays made once. (ADR-0020 Guidelines)

---

## Acceptance Criteria

- [x] **GIVEN** a light in a piece `PieceCuller.is_drawn` calls hidden, whose `omni_range` reaches no drawn piece's box, **WHEN** a frame is presented, **THEN** the light gives no light that frame and its handle is still valid.
- [x] **GIVEN** the same light with its reach touching one drawn piece's box, **THEN** it is lit.
- [x] **GIVEN** the eye moving so the light's piece is drawn again, **THEN** it is lit in that frame with its own strength, and the pool's alive count never passed `fx_lights_max` + 1.
- [x] **GIVEN** the party's own light, **THEN** it is never left unlit by this rule.

---

## Implementation Notes

- The test for "reach touches a drawn piece" is a box against sphere test over the row's pieces, done only in a frame the row or the light changed.

---

## Out of Scope

- Which light loses when the pool is full: story 012.

---

## Files

- `src/render/light_pool.gd`
- `tests/integration/render/render_light_pool_hidden_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/render/render_light_pool_hidden_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-012-light-pool-holds-the-count.md`
- Depends on: `production/epics/place-pipeline/story-022-drawing-follows-the-table.md`
- Unlocks: none

## Completion Notes (2026-12-14)

Built: `src/render/drawn_pieces.gd` (`DrawnPieces`, abstract, extends `FarRowSource`: `piece_at`, `is_drawn`, `row_serial`, `drawn_box_count`, `drawn_box`), the seam `PieceCuller` answers; `LightPool.hand_drawn_pieces()`, `LightPool.reach_touches()` (the box-against-sphere test) and the table rule in `LightPool.present()`. A look light whose piece (its last, when it stands in none) is not drawn and whose `omni_range` touches no drawn box is hidden for the frame and not counted lit; its place and handle stay held. The test runs again only when `row_serial()`, the light's place or its reach changed. The party's light (light 0) is never tested. With no source handed nothing is left unlit. A light that has stood in no piece is lit (never hidden by a table that cannot place it). Allocates nothing per frame. Masks (story 030) skip a hidden light as before.
Test double: `tests/support/fakes/fake_drawn_pieces.gd` (`FakeDrawnPieces`).
Tests: `tests/integration/render/render_light_pool_hidden_test.gd`, 8 tests, all pass. `tests/integration/render` 104 passed; `tests/unit/render` 132 passed.
Seen failing: "3 passed, 5 failed ... SCRIPT ERROR: Invalid call. Nonexistent function 'hand_drawn_pieces' in base 'RefCounted (LightPool)'" before the code.
Deliberate breaks: (1) the party exemption removed: `test_the_partys_own_light_is_never_left_unlit_by_this_rule` fails (7 passed, 1 failed). (2) the row serial ignored (`row_changed` never set): 3 tests fail (drawn again, last piece, box test only on change). Both restored; 8 passed.

Lead ruling needed: `PieceCuller` (place pipeline story 022) extends `DrawnPieces` (which extends `FarRowSource`), so one object answers the far switch and the pool. App wiring item 20 gains, beside `bridge.hand_far_row_source(culler)`, the line `bridge.light_pool().hand_drawn_pieces(culler)`.
Lead ruling needed: the bridge's `present` must run `PieceCuller.cull_step` before `_light_pool.present()`, so the pool reads this frame's row (story 022 places the call; until it exists the pool reads whatever row the source holds).
Lead ruling needed: a piece's boxes for the reach test are its room's boxes clipped to its cell (ADR-0020 Decision 2 step 3), taken without `room_box_slack`; the culler answers them as `drawn_box`. Chosen here; confirm or name the slack.

## Lead rulings (2026-12-14)

1. `PieceCuller` (place pipeline story 022) extends `DrawnPieces`, which extends `FarRowSource`. App wiring item 20 hands the culler to both `bridge.hand_far_row_source(culler)` and `bridge.light_pool().hand_drawn_pieces(culler)`.
2. The bridge's `present` runs `PieceCuller.cull_step` before `_light_pool.present()`.
3. A piece's boxes for the reach test are its room's boxes clipped to its cell, with no slack. Accepted.
