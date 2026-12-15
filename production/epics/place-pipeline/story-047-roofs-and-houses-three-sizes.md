# Story 047: Houses come in three sizes with boards-on-rafters roofs, a door on the street side, and a room only when marked enterable

> **Epic**: Place pipeline
> **Status**: Done 2026-12-15
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-15

## Context

`house(size, frontage_dir, enterable)`: small about 4 by 5 m, medium 6 by 8, large 9 by 12; roofs of stone slab or thatch as real boards on rafters with at least 0.3 m eaves; a door at scale-giver size; chimneys. A non-enterable house has no interior (its outside faces are open-air); an enterable one is a room that costs a light layer.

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

- [x] **GIVEN** the three sizes, **THEN** triangle counts are within 1,200, 2,500 and 4,500 and footprints match their sizes within 0.5 m.
- [x] **GIVEN** a roof, **THEN** boards have thickness of at least 0.05 m (no one-face sheet) and eaves overhang at least 0.3 m.
- [x] **GIVEN** an enterable house, **THEN** it declares a room ending at its inner faces and an opening at the door, with every lit triangle in a room; a non-enterable house adds no room.
- [x] **GIVEN** two houses of one size with different names, **THEN** they differ in seeded detail and share a footprint.

---

## Implementation Notes

- Lead ruling needed: which houses are enterable is a design call; default none, and a town's `enterable_max` is bounded by the layer limit of story 009.

---

## Out of Scope

- None.

---

## Files

- `tools/place/kit/house.gd, roof.gd`
- `tests/unit/places/kit_houses_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/kit_houses_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created: kit_houses_test.gd (16 tests); full run 4,175 passed, 0 failed

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-009-rooms-openings-and-light-layers.md`
- Depends on: `production/epics/place-pipeline/story-041-kit-contract-and-ashlar-walls.md`
- Depends on: `production/epics/place-pipeline/story-042-arches-arcades-columns.md`
- Depends on: `production/epics/place-pipeline/story-036-carts-wells-crates-and-shrines.md`
- Unlocks: `story-048-ruin-and-weathering-variants.md`, `story-057-town-layout-generator.md`, `story-067-look-buildings-bridges-gates.md`

## Lead rulings (2026-12-15, at start)

1. Pieces follow `PlaceKitPiece` (story 041 ruling 4), built through builder calls, with sizes and spreads from data. The dependency on story 036 is soft, as in story 041 ruling 1: the door's scale-giver size is a data figure here.
2. **Several openings in a wall.** Story 042 ruling 7b gives a wall more than one opening here (a door and windows), with piers between them.
3. **The wall for a house is chosen to fit the budget.** Coursed ashlar at 30 to 37 triangles a square metre of face will not fit a small house's 1,200. Read the art bible's houses and masonry sections. If it allows a cheaper house wall (rendered, timber-framed, or large-block courses), build that as a wall form. Do not thin the ashlar's rules to fit. If nothing in the art bible fits, report the measured counts and stop for a ruling.

## Lead rulings (2026-12-15, at close)

4. **House walls are `PlaceKitRubbleWall`**: coursed rubble with the rubble in its tile, and dressed stones in the mesh (quoins, jambs, lintels and sills). This follows art bible section 6, "coursed rubble walls with larger dressed stones at corners and openings". An opening wider than a door is refused, so wide openings keep the round arch. The ashlar wall is unchanged.
5. **Rooms.** An enterable house is one room box, from the ground to a ceiling slab, on the place's axes; an off-axis enterable house is refused. The roof space is open air. The door leaf stands open and fixed, because moving doors are story 050's. A house that is not entered has blind recesses and no room.
6. **Slab roofs are long boards in the mesh, with the slabs in the tile.** Splitting courses into slabs does not fit the small house's 1,200 triangles.
7. **Follow-ups:**
   - (a) Thatch uses `timber.png` as a stand-in. The art director rules on it in story 067.
   - (b) The share of enterable houses in a town under the 18-layer cap is story 057's.
8. **Figures** (20 names, both coverings, entered or not):

   | Size | Triangles | Budget |
   |---|---|---|
   | Small | 954 to 1,046 | 1,200 |
   | Medium | 1,766 to 1,948 | 2,500 |
   | Large | 2,794 to 3,234 | 4,500 |

   Footprints are within 0.1 m. Boards are 0.07 m (slab) and 0.20 m (thatch) thick, and the eaves overhang at least 0.50 m.
