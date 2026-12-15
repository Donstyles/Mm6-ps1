# Story 044: Towers, keeps and ramparts with walkways and crenellations are built floor by floor as rooms, with a top profile no other landmark shares

> **Epic**: Place pipeline
> **Status**: In Progress (part A: rubble wall extensions, rampart, silhouette measure)
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-15

## Context

`tower(plan, height, floors)`, `keep(footprint, floors)` and `rampart(line, height, walk_width)`: each floor a room with its floor, stair opening and loopholes; ramparts with a walkway at least 1.6 m wide, a parapet 1.1 m high, merlons 0.9 m wide with 0.6 m gaps. Params shape the top profile (lean, broken, stepped) by seed so landmarks differ (art bible).

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0002: The rendering path; ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0002: Compatibility; grounded and plain shaders; baked light and haze colour in `CUSTOM0`; one sun; rooms on 18 light layers.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0002 2026-12-12; ADR-0010 2026-12-13
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** a tower of 5 floors, **THEN** each floor is a room whose boxes end at the walls' inner faces and each floor is joined to the next by an opening the stair passes; every lit triangle is in its room.
- [ ] **GIVEN** a rampart around two corners, **THEN** the walkway is at least 1.6 m wide, the parapet 1.1 m, crenellations alternate 0.9 m and 0.6 m within 5 percent, and a `medium` path runs round it unbroken.
- [ ] **GIVEN** two towers with different seeds, **THEN** their top profiles differ beyond the silhouette threshold of story 038.
- [ ] **GIVEN** the pieces, **THEN** tower within 6,000, keep within 15,000, rampart within 800 per 10 m.

---

## Implementation Notes

- The room layers a keep needs count against the 18 (story 009).

---

## Out of Scope

- None.

---

## Files

- `tools/place/kit/tower.gd, keep.gd, rampart.gd`
- `tests/unit/places/kit_towers_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/kit_towers_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-009-rooms-openings-and-light-layers.md`
- Depends on: `production/epics/place-pipeline/story-038-far-forms-layers-and-landmarks.md`
- Depends on: `production/epics/place-pipeline/story-042-arches-arcades-columns.md`
- Depends on: `production/epics/place-pipeline/story-043-stairs-switchbacks-terraces-retaining-walls.md`
- Unlocks: `story-048-ruin-and-weathering-variants.md`, `story-057-town-layout-generator.md`, `story-059-vertical-burg-route-generator.md`, `story-061-dungeon-and-temple-room-graph-generator.md`, `story-067-look-buildings-bridges-gates.md`

## Lead rulings (2026-12-15, at start)

1. Pieces follow `PlaceKitPiece` (story 041 ruling 4), built through builder calls, with sizes and spreads from data. FAR builds the NEAR form until story 038 (story 041 ruling 2).
2. **Wall form.** Long faces use `PlaceKitRubbleWall` (story 047 ruling 4), with dressed stones at corners and openings. Coursed ashlar costs 30 to 37 triangles a square metre of face, so it cannot meet a rampart's 800 per 10 m. If rubble cannot meet it either, report the measured counts and stop for a ruling. Never thin a rule to fit.
3. **The silhouette threshold (story 038) is defined here first.** The measure: render each top profile as the upper edge of the piece seen side-on from its four main directions, sampled every 0.1 m. Two profiles differ when their mean absolute height difference exceeds `silhouette_differ_min` from data. Story 038 adopts the same measure for far forms.
4. **Stairs inside floors** use the kit's stairs or switchbacks (story 043). Floors use builder floors. Each floor is a room (story 009), and the stair passes through an opening in the floor above.

## Lead rulings (2026-12-15, after the first reading)

5. **The tower's and keep's budgets cover the shell:** walls, floors, loopholes, door and crown. Their stairs are separate `PlaceKitStairs` pieces, held to `stair_step` a step and `landing` a square metre (story 043 ruling 4). A worn storey's stair alone (16 to 18 steps) would take up to 5,900 triangles.
6. **`PlaceKitRubbleWall` may grow, backward compatibly:**
   - `back_rooms`: bands of `{room, top}`, so one wall lays its back face in each floor's room;
   - stacked openings in one column, with piers checked only between openings whose heights overlap;
   - a public `push(x, y)`.
   The house suite must stay green.
7. **The head lip is accepted.** Floor k's room box gets a thin `head_lip` box (0.15 m, from data) over its stair hole, so that a worn top tread crowning 0.025 m above the mark stays in the room it is walked from. Floor k+1's room begins above the lip, with boxes round the hole. Boxes never overlap.
8. **`walk_width` defaults to 2.0 m and refuses anything under 1.6 m.** The path test runs at both. If 1.6 m does not carry a medium path, report it; the criterion is met at the default.
9. **Silhouettes are tested over a fixed set of names**, with the spread reported. A place script that needs two landmarks to differ names distinct profiles; a guarantee across every pair of seeds is not asked for. `silhouette_differ_min` starts at 0.3 m.
10. **Part A is done (2026-12-15).** It adds:
    - `PlaceKitRubbleWall`: `back_rooms`, stacked openings and `push`;
    - `PlaceKitTowerKnobs` with `place_kit_tower_knobs.json`;
    - `PlaceKitRampart`: right-angle corners only; an outer parapet wall and an inner walk wall that butt at the corners; merlons and crenels stretched together within 5 percent;
    - `PlaceKitSilhouette`.
    A rampart costs 418, 527 and 618 triangles per 10 m at 4, 6 and 8 m high. A 1.6 m walkway carries a medium path round two inward corners. Outward turns are built but not path-tested, which is a follow-up. Part B, the tower, keep and profiles, follows.
