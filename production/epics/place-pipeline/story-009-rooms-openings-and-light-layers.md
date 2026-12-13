# Story 009: Every lit triangle's room is checked against `room_at()`, rooms get light layers by ADR-0002's sharing rule, and more than 18 fails the bake

> **Epic**: Place pipeline
> **Status**: Complete
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-13

## Context

Decision 12: rooms and openings declared by the script, the open air resolved last, `room_overlap_warn`, `room_box_slack`, layers 2 to 19 coloured in declared order by the too-near rule with `room_light_reach_max` (12 m, ADR-0002 amendment 2026-12-14), and per-cell room extents with the 8 m column index. This story also owns `room_at(point)` over `CellRooms` (the game's code, which the bake calls); if period-rendering story 030 already made one it is reused.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0002: The rendering path
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0002: Compatibility; grounded and plain shaders; baked light and haze colour in `CUSTOM0`; one sun; rooms on 18 light layers.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0002 2026-12-12
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [x] **GIVEN** a floor built under room A that lies inside room B's box, **THEN** the bake fails naming the call and both rooms; a wall built once from each side passes; a floor whose middle is in A but runs 2 m past A's boxes is reported naming call and vertex.
- [x] **GIVEN** the region fixture (20 houses of 10 by 10 by 4 m on a 20 m grid, one 1 by 2 m door each onto one open-air room), R = 10 m, **THEN** each house is too near its eight neighbours and the bake reports 5 layers; with R = 50 m it fails needing 21.
- [x] **GIVEN** the same sources, **THEN** the same layers (declared order).
- [x] **GIVEN** a cell inside one room, **THEN** its `CellRooms.single_room` is that room; a shared cell holds clipped boxes and a column index that `room_at` reads.

---

## Implementation Notes

- A town's houses each take a room: the generators (stories 057, 059 and 061) keep the count under 18 by their own check.

---

## Out of Scope

- Haze colour (story 010); light masks at run time (period-rendering 030).

---

## Files

- `tools/place/bake/rooms.gd, room_layers.gd`
- `src/world/room_at.gd`
- `tests/unit/places/place_rooms_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/place_rooms_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing, 2026-12-13: `tests/unit/places/place_rooms_test.gd`, 12 tests (the draft's).

- Seen failing first: `SCRIPT ERROR: Parse Error: Identifier "PlaceRooms" not declared in the current scope.` (`place_rooms_test.gd`), before any code.
- Deliberate break: `PlaceRooms.cell_rooms` kept the open air in declared order in place of last. `test_a_shared_cell_holds_clipped_boxes_and_a_column_index_that_room_at_reads` failed (the hall answered as the open air); restored, it passes.
- Criterion 1: a floor built under 'hall' inside 'vault' fails with one line naming `quad #1` and both rooms; a wall built once from each side passes; a floor running 2 m past the hall is reported naming `quad #2`, the moved vertex and `room_box_slack`. Also: no room is reported, not failed; overlaps over `room_overlap_warn` leave out the open air. Criterion 2: the 20-house region at R 10 m takes 5 layers, each house too near exactly its 8-neighbours, no too-near pair sharing; at R 50 m it fails needing 21. Criterion 3: the same sources give the same layers, the first declared room layer 2. Criterion 4: a cell inside one room holds only `single_room`; a shared cell holds clipped boxes (open air last), 8 by 8 columns of 8 m and `column_starts` of 65, read by `RoomAt.in_cell`. A slanted doorway is measured from its rectangle. A null `room_light_reach_max` refuses a place of more than one room by name.
- In the bake: step `rooms` after `cut` fails on a wrong room and on more than 18 layers, warns on no room, a vertex past its slack and an overlap, notes the layer count and the too-near pairs, gives each `RoomInfo` its `layer` (written in the manifest; `bake_process_test.gd` now asserts every room's layer is 2 to 19), and writes `cell_rooms` (each cell's `CellRooms`) for story 011. The fixture court: 2 layers, 'court' and 'shed' too near.
- Checks: as story 008 (one run): `bash tests/run.sh` 2120 passed; selfcheck passed; spine check clean; part id check 0 refused.

**Built**: `src/world/room_at.gd` (`RoomAt.in_cell`, `COLUMN` 8 m; period-rendering story 030 had made none), `tools/place/bake/rooms.gd` (`PlaceRooms`: `check`, `overlaps`, `cell_rooms`), `tools/place/bake/room_layers.gd` (`PlaceRoomLayers`: `too_near_pairs`, `colour`, `opening_box_distance`). The bake reads `room_light_reach_max` (12 m) and `room_overlap_warn` from `assets/data/render/render_knobs.json` (`PlaceBake.read_render_figures`).

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-002-builder-core-rooms-seeds-surfaces.md`
- Depends on: `production/epics/place-pipeline/story-006-weld-and-cut-at-cell-borders.md`
- Depends on: `production/epics/place-pipeline/story-008-light-and-sun-share-in-vertices.md`
- Unlocks: `story-010-haze-colour-and-opening-cuts.md`, `story-011-cells-written-and-packed.md`, `story-017-gate-court-baked-and-walked.md`, `story-021-room-visibility-table.md`, `story-044-towers-keeps-ramparts.md`, `story-047-roofs-and-houses-three-sizes.md`, `story-057-town-layout-generator.md`, `story-061-dungeon-and-temple-room-graph-generator.md`

## Lead rulings (2026-12-14, before building)

1. The layer-sharing rule follows ADR-0002, which owns it: R + S. ADR-0001 Decision 12, which states it with R alone, is corrected in the technical director's next ADR-0001 revision.
2. Draft tests are in `drafts/place_rooms_test.gd.txt`. Start from them.

## Lead rulings needed (2026-12-13, from the build)

- Lead ruling needed: `room_box_slack` and `room_nudge` are in `tools/place/data/place_light_knobs.json` with the light figures (the draft tests' choice), not in `place_bake_knobs.json`. Default: kept there.
- Lead ruling needed: a cell is `single_room` only when one room alone touches its square and one of that room's boxes covers the square in x and z; heights are not looked at, so `room_at` answers that room above and below its box. Default: as built.
- Lead ruling needed: the bake reads the two render figures straight from the JSON file, not through the game's `RenderKnobs` and its Schema, and ADR-0002's remedy of a lower per-place `room_light_reach_max` is not built. Default: built when a place first needs it.

## Lead rulings (2026-12-14, after building)

1. `room_box_slack` and `room_nudge` stay in `place_light_knobs.json`.
2. A cell is `single_room` only when one room alone touches its square in x and z. Stacked rooms in a folded place therefore always make a cell shared, and `room_at` reads their boxes with height. This is correct for layered places. Story 068 (pieces) must test a cell with two stacked rooms.
