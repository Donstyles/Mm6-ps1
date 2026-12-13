# Story 068: The bake numbers every piece, one room's share of one cell, writes `pieces` and `piece_lookup`, and `PieceTable.piece_at` gives a point's piece, or -1, without allocating

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`, `src/world/piece_table.gd`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Every later ADR-0020 story speaks in pieces: the table's rows, the route graph's nodes, the loader's RIDs and the creature index. A piece is the triangles of room `r` in cell `(x, z)`, which ADR-0001 Decision 6 step 9 already gathers into that cell's meshes for `r`. `PieceTable` is the read-only view World structure makes once at Boot stage 7 with the ledger and refills per place (ADR-0008 amendment 2026-12-14).

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` and `docs/architecture/adr-0020-layered-places-visibility-and-activity.md` stand in, with the owner's goals of 2026-12-14 quoted in `EPIC.md` ("Probably needs system to run smoothly to not draw every enemy above or below you").
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decision 1 (Key Interfaces: `PieceTable`, the manifest's `pieces` and `piece_lookup`); ADR-0002 Decision 12 (`room_at`)
**ADR Decision Summary**: ADR-0020 Decision 1: a piece is one room's share of one cell, numbered in cell order then room order from 0; `piece_at(point)` is the cell and `room_at` mapped by a per-cell table, -1 in no box; at most `place_pieces_max` (4,096) a place, the bake fails past it.
**ADR Version**: ADR-0020 2026-12-14 (Accepted 2026-12-14)
**ADR status check**: Accepted, all (ADR-0020 accepted 2026-12-14 by the technical director on the owner's explicit confirmation; ADR-0001 accepted 2026-12-14). Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; every engine name ADR-0020 uses was found in the 4.7.2 class reference (its Engine Compatibility); check any other name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places; ADR-0020 Guidelines until the manifest carries them)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Required: the bake writes the pieces, the table, the route graph and the far forms on every bake, and reuses the table only when Decision 2's hash is unchanged. (ADR-0020 Guidelines)
- Required: every count of Decision 8 is checked by the bake or by a unit test; none is waived for one place. (ADR-0020 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** a fixture of 2 cells by 2 rooms with triangles of both rooms in both cells, **WHEN** it is baked, **THEN** pieces are numbered 0 to 3 in cell (manifest) order, then room order within the cell, and `pieces` holds two ints a piece (cell index, room index).
- [ ] **GIVEN** a room with boxes but no triangles in a cell, **THEN** it gets a piece there when walkable ground or an eye sample lies in that cell's share of its boxes, and none when neither does.
- [ ] **GIVEN** 1,000 seeded points over the fixture, **THEN** `piece_at` agrees with the cell and `room_at` of each; a point in no room box, outside every cell, or with no place held gives -1; and 10,000 calls allocate nothing (object and memory counts unchanged).
- [ ] **GIVEN** a script that makes 4,097 pieces, **THEN** the bake fails with a nonzero exit naming the count and `place_pieces_max`; at 4,096 it passes.
- [ ] **GIVEN** a `PieceTable` refilled with a second place, **THEN** it is the same object, `piece_count()` and `far_form_count()` give the second place's figures, and every query on the first place's pieces past the new count gives -1 or false.

---

## Implementation Notes

- `piece_lookup` holds per cell the first piece index; rooms map by offset (ADR-0020 Key Interfaces).
- Making the `PieceTable` at Boot stage 7 is boot-and-composition-root's line; this story gives the class and its fake.

---

## Out of Scope

- The visibility table (021), the route graph (069).

---

## Files

- `tools/place/bake/pieces.gd`
- `src/world/piece_table.gd`
- `src/world/place_data/place_manifest.gd (fields `pieces`, `piece_lookup`)`
- `tests/support/fake_piece_table.gd`
- `tests/unit/places/place_pieces_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/place_pieces_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-001-place-data-classes-round-trip.md`
- Depends on: `production/epics/place-pipeline/story-009-rooms-openings-and-light-layers.md`
- Depends on: `production/epics/place-pipeline/story-011-cells-written-and-packed.md`
- Depends on: `production/epics/place-pipeline/story-013-navigation-per-size-class.md`
- Unlocks: `story-021-room-visibility-table.md`, `story-069-route-graph-per-size-class.md`, `story-076-loader-records-piece-rids.md`; creature behaviour story 102
