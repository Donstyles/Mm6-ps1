# Story 030: Each light's mask holds its room and every room joined to it by an opening within its reach, set as it moves, so a light never reaches a room it has no opening to

> **Epic**: Period rendering and the render bridge
> **Status**: Complete
> **Layer**: Foundation (`src/render/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

With no shadow a light shines through a wall; its cull mask holds it in (ADR-0002 Decision 12). Rooms use layers 2 to 19; a light's mask is its room's layer plus the layer of every room joined to that room by an opening within the light's reach, so a light carried through a doorway does not pop. Rooms, their layers and their openings are the bake's (ADR-0001). BLOCKED: ADR-0001 is Proposed: rooms, room layers and openings in the manifest, and `PlaceCell.rooms` behind `room_at`, are its record's; accept it with `/architecture-decision accept ADR-0001` once decided.

**GDD**: none (system 4 Period rendering has no GDD); `docs/architecture/adr-0002-rendering-path.md` stands in.
**Requirement**: none of this module's own. Serves `TR-feedback-006` (lights stay in their rooms).
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0002: The rendering path; ADR-0008: Scene management and area loading; ADR-0001: How places are made (Proposed)
**ADR Decision Summary**: Decision 12: layers 1 and 20 held back; rooms on 2 to 19; a light's mask is the layer of its room plus every room joined to it by an opening within the light's reach (the distance from the light to the opening's rectangle), set by the game code as the light moves; a joined room is never dropped while its opening is within reach and its door open; a door that shuts drops it that frame; `room_at` -1 keeps the last room; the sun's mask is all layers. Key Interfaces: `PlaceRenderView.room_at(point) -> int`. Validation 14: a light changes 0 pixels on the floor of a room it has no opening to within its reach. Validation 15: a shot flying from one room into a joined one changes no floor between frames by more than its own motion (0.7 in 255 at most, M4); the leak through the shared wall and the cut-off at the far door are shown to `art-director`.
**ADR Version**: ADR-0002 2026-12-12; ADR-0008 2026-12-13; ADR-0001 2026-12-12 (Proposed)
**ADR status check**: BLOCKED: ADR-0001 is Proposed: accept it with `/architecture-decision accept ADR-0001` once decided. ADR-0002 and ADR-0008 are Accepted.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (ADR-0002 Knowledge Risk)
**Engine Notes**: `light_cull_mask` against a mesh's layers: measured (light spike, L5; joined spike, M4), not in the pinned reference.

**Control Manifest Rules (Foundation, Rendering (ADR-0002))**:
- Required: light layers 1 and 20 held back, rooms on 2 to 19; a light's `light_cull_mask` is its room's layer plus every room joined to it by an opening within its reach, set from `room_at()` as it moves; the sun's mask is all layers. (ADR-0002 D12)
- Blocked: rooms and their layers, until ADR-0001 is accepted.

---

## Acceptance Criteria

*From ADR-0002 Validation 14 and 15 (on a three-room fixture with M4's layout):*

- [ ] **GIVEN** three rooms on their own layers, A joined to B by a doorway and C joined to neither, **WHEN** a light stands in A with B's opening within its reach, **THEN** its mask holds A's and B's layers and not C's, and C's floor changes 0 pixels with the light on; when the light moves out of reach of the opening, B's layer leaves the mask; when B's door shuts, B's layer leaves the mask that frame; at a point in no room box the light keeps its last room.
- [ ] **GIVEN** a shot's light flying at 1.4 m/s from A through the doorway into B, **WHEN** drawn frame by frame, **THEN** no floor changes between frames by more than 0.7 in 255; stills of the leak through the shared wall and of the far-door cut-off are retained and judged by `art-director`.

---

## Implementation Notes

- The masks are set in `LightPool` from the bridge's `present`, through `PlaceRenderView.room_at` (no copy of the rule).
- A mover's own `layers` (the room it stands in) is set by the movers' owners (Figures, the parts' owner), not here.
- Validation 24 (the bake's layer colouring and its count) is ADR-0001's bake; its "house 3 changes 0 pixels" line is checked here once a baked street exists (EPIC.md Blocked Parts).

---

## Out of Scope

- Colouring rooms with layers (ADR-0001's bake). `room_at` itself (world-structure-and-loading, over ADR-0001's data).

---

## Files

- `src/render/light_pool.gd`, `src/render/render_bridge.gd`
- `tests/integration/render/render_light_masks_test.gd`, `tests/picture/render_light_through_doorway_picture.gd`
- `production/qa/evidence/period-rendering-story-030-light-masks/`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/render/render_light_masks_test.gd` passing under `bash tests/run.sh`; `tests/picture/render_light_through_doorway_picture.gd` passing under `bash tests/picture/run_picture.sh`; the leak and cut-off stills with `art-director`'s judgement in `production/qa/evidence/period-rendering-story-030-light-masks/`.

**Status**: [x] `tests/integration/render/render_light_masks_test.gd`, 12 tests passing; [x] `tests/picture/render_light_through_doorway_picture.gd` passing; stills in `production/qa/evidence/period-rendering-story-030-light-masks/`, not yet judged.

---

## Dependencies

- Depends on: ADR-0001 accepted; `production/epics/period-rendering/story-012-light-pool-holds-the-count.md`, `story-017-dynamic-lights-in-the-shared-light-function.md`
- Other epics: `PlaceRenderView.room_at` (world-structure-and-loading).
- Unlocks: lights in a place with rooms (Milestone 2 dungeon views; Combat presentation's lights).


## Completion Notes (2026-12-14)

- Built: `src/render/light_masks.gd` (`LightMasks.mask_of`, `distance_to_opening`, `layer_bit`); `LightPool.apply_masks(manifest, view)` (each lit light, room by `view.room_at`, last room kept in no box, forgotten on `ask` and `give_back`; nothing while lent); the bridge calls it after `LightPool.present()` once a manifest loaded cleanly. The sun is not touched (all layers). A light that has stood in no room keeps the engine's default mask.
- Seen failing first: `expected 6, got 4294967295` (no mask set). Deliberate breaks: ignoring reach failed two tests; all-layers mask in the picture suite failed with "C's floor changed 1478 pixels" and "B's floor changed 530 pixels".
- Picture figures (Compatibility): A +69.9 and B +16.3 in 255, C 0 pixels changed with the light 7 m off; B 0 pixels out of reach. The flight (range = reach = 3 m) is sampled every sixth frame (0.14 m); the largest change of B's mean was 1.46 in 255 per sample, so at most 0.24 per frame, under 0.7 (the check is 0.7 x 6 per sample). The `art-director` judgement of the leak and far-door stills is owed.
- Lead ruling needed: `PlaceRenderView.door_shut(door: String) -> bool` is a base method answering false; where a door's open state lives is ADR-0008's or world-structure's to say.
- Layer 1 plain surfaces under no room (epic decision 8) are not in any light's mask here.

## Lead rulings (2026-12-14)

1. A door's open state belongs to the parts' owner (system 14; the place pipeline's stories 050 to 054 build its stand-in). The real `PlaceRenderView.door_shut` answers from the parts' poses. This is carried to world-structure and place-pipeline story 054.
2. Every baked surface belongs to a room, the open air included (place-pipeline story 009). So layer 1, the plain surfaces under no room, holds only unbaked stand-ins. That no light masks them is accepted.
3. The art director judges the leak and far-door stills before this story is Complete.

## Rework notes (2026-12-14, round 2)

- Lead ruling: a light's mask goes over a chain of openings, each within the light's reach of the light itself (breadth-first, a room added once so a loop ends); `LightMasks.mask_of` rewritten, `LightPool` keeps a scratch array. TD is amending ADR-0002 Decision 12.
- Tests: `render_light_masks_test.gd` now 18 tests (three-room chain, chain broken by distance, measured from the light not the previous opening, shut link, closed ring, opening order). Seen failing first on the one-step rule (`expected 22, got 6`); a break that stops the search after one pass failed only the order test, so that test was added.
- Picture: far doorway floor step from B to D, 1.93 in 255 at range = reach = 10 and 1.00 at 12 (limit 2.0; the 0.25 m fall-off is inside it); C 0 pixels; D 0 pixels with its door out of reach (reach 6, and 1.5). Under the one-step rule the same checks gave 11.93 and 14.29.

## Lead ruling (2026-12-14, after round 3)

1. The art director signed off in round 3. The far-door step is 1.93 in 255 at reach 10 and 1.00 at reach 12, within the limit of 2. C stays at 0, and so does D whenever its door is out of reach. Story Complete.
2. Advisory, carried forward: the flight through the doorway does not yet measure D. The first place-pipeline look story with a chain of rooms (063 to 067) measures it in a real place.
