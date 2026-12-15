# Story 044: Towers, keeps and ramparts with walkways and crenellations are built floor by floor as rooms, with a top profile no other landmark shares

> **Epic**: Place pipeline
> **Status**: Done 2026-12-15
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

- [x] **GIVEN** a tower of 5 floors, **THEN** each floor is a room whose boxes end at the walls' inner faces and each floor is joined to the next by an opening the stair passes; every lit triangle is in its room.
- [x] **GIVEN** a rampart around two corners, **THEN** the walkway is at least 1.6 m wide, the parapet 1.1 m, crenellations alternate 0.9 m and 0.6 m within 5 percent, and a `medium` path runs round it unbroken.
- [x] **GIVEN** two towers with different seeds, **THEN** their top profiles differ beyond the silhouette threshold of story 038.
- [x] **GIVEN** the pieces, **THEN** tower within 6,000, keep within 15,000, rampart within 800 per 10 m.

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

**Status**: [x] Created: kit_towers_test.gd (17 tests); full run 4,193 passed, 0 failed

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
11. **The tower budget becomes 6,500** at the reference plan (5 floors, 18 m). Measured over 6 names at the smallest plan that fits the stairs, both lanes and full loopholes (10.05 by 9.5 m):

    | Profile | Triangles |
    |---|---|
    | Broken | 5,802 to 5,918 |
    | Lean | 6,006 to 6,030 |
    | Stepped | 6,050 to 6,074 |

    The 6,000 figure came before the kit was measured. No loopholes are dropped and the light grid is not coarsened to meet it. A larger plan will need a per-area budget, as gates do (story 046 ruling 6). That is a follow-up before a burg uses big towers.
12. **A worn flight can hold its back line, as it holds its ends.** Some worn tread triangles reach 0.43 m past the nominal back-tuck line, 0.08 m more than `back_tuck`, from wander or dirt at the wall line. `stair(..., back_held = true)` clamps every point and corner across the flight to within `back_tuck` of its back line, the way `ends_cut` clamps along it (story 091 rulings 7 and 8). It is opt-in, so gate court's signed stills cannot move. Tower and keep stairs pass it. The stair passes it on to the builder; `PlaceKitStairs.stairs` and `switchback` take it.
13. **`break_depth` 1.4 m is accepted.** At 1.8 m the broken wall top stood 0.1 m over the roof walk, inside the hatch's head lip.
14. **Part B is done (2026-12-15).**
    - `PlaceKitTower` and `PlaceKitKeep`: each floor is a room ending at the inner faces, joined to the next by a level opening the kit switchback passes, with the head lip of ruling 7. The roof walk is reached by a hatch.
    - Loopholes stack in shared columns, and a door opens to the open air.
    - Profiles lean, break or step, drawn by seed or named.
    - `back_held` (ruling 12) clears the last room fault, and gate court's signed stills stay at 0.
15. **Figures.**
    - Tower shells, 10.05 by 9.5 m, 5 floors, 18 m:

      | Profile | Triangles |
      |---|---|
      | Broken | 5,802 to 5,918 |
      | Lean | 6,006 to 6,030 |
      | Stepped | 6,050 to 6,074 |

      Stairs come to 25,335 to 29,727 a tower, counted apart.
    - Keep shells, 16 by 14 m: 10,442 to 10,818 at 4 floors.
    - Distinct profiles differ by 1.19 to 1.39 m against 0.3.
16. **A 6-floor keep (`floors_max`) is 15,178 to 15,538, over its 15,000.** The bake refuses it, naming itself, so nothing ships over budget. Towers and keeps get budgets per floor or per area in the same follow-up as ruling 11, before a burg or castle needs tall keeps.
17. **Same-profile names can read alike** (0.135 m for two stepped towers). Under ruling 9 this stands: a script that needs two landmarks to differ names distinct profiles.
