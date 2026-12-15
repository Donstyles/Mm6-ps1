# Story 053: The bake searches every declared puzzle's states and fails one that cannot be solved or can leave the party stuck, naming the state

> **Epic**: Place pipeline
> **Status**: Done
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: L
> **Milestone**: 4
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-15

## Context

A breadth-first search over (puzzle state, zone) where zones come from story 020's route graph with parts at the poses the state gives, so a lever behind its own gate, a trigger that can only be reached after the thing it opens, or a one-way drop into a pit are all found. Default and Lead ruling: zones are layers, rooms and `zone()`s the script declared (story 026), checked against navigation connectivity at rest.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0010: Engine holds only static bodies; parts moved by `PartMover`; ground kinds by face; one nav map per size class.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0010 2026-12-13
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [x] **GIVEN** a solvable fixture (lever opens a gate, plate holds a bridge), **THEN** the bake passes and the report gives a shortest solution as a list of steps.
- [x] **GIVEN** a lever placed behind the gate it opens, **THEN** the bake fails naming the puzzle and the unreachable element.
- [x] **GIVEN** a one-way drop that lands the party where no route returns, **THEN** the bake fails with a witness: the puzzle state, the zone and the shortest path in.
- [x] **GIVEN** more than `puzzle_states_max` (1,000,000) states, **THEN** the bake fails naming the puzzle; the same sources give the same report.

---

## Implementation Notes

- 'Never left stuck' means: from every reachable state the goal, or the starting state, is reachable.

---

## Out of Scope

- None.

---

## Files

- `tools/place/bake/puzzle_check.gd`
- `tests/unit/places/place_puzzle_check_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/place_puzzle_check_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: `tests/unit/places/place_puzzle_check_test.gd` (10 tests); full suite 4352 passed.

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-020-layers-folds-and-joins.md`
- Depends on: `production/epics/place-pipeline/story-026-zones-and-readable-boundaries.md`
- Depends on: `production/epics/place-pipeline/story-052-puzzle-declaration-in-the-place-script.md`
- Unlocks: `story-054-puzzle-state-drives-parts.md`, `story-059-vertical-burg-route-generator.md`, `story-061-dungeon-and-temple-room-graph-generator.md`

## Lead rulings (2026-12-15, at start)

1. **Zones are the party's route-graph pieces**, not layers or rooms: the manifest's `route_classes` graph for `rule_25` (story 069) already joins pieces, gated by the part whose swept volume crosses the way. This replaces the Context's default; it is finer and already checked against navigation.
2. **When a gate is open.** `PlacePart` gains `open_poses: Array[StringName]`, set by the kit piece: door `open`, lift every pose (it is ridden), rotating bridge the pose its deck spans the way in (the piece knows which). A gated edge is open when its part is a puzzle element whose current pose is in `open_poses`, or when its part is in no puzzle (doors outside a puzzle are opened by the party).
3. **One-way drops.** The place's `drop` joins (story 020) are one-way edges from the upper end's piece to the lower end's, for this search only; `route_classes` stays as it is.
4. **The state** is (each variable's value, each element part's pose, the party's piece). It starts at every variable's first value, every part at `rest`, and the party at the piece of the place's `start` mark (or the puzzle's first trigger's piece in a test with no start: test only).
5. **The moves**, tried in a fixed order so the search is deterministic: walk to a neighbouring piece through an open edge (cost 0); take a drop (cost 1); use a trigger whose piece is the party's piece (cost 1). A trigger's piece is the piece holding its `use_spot` (a lever) or its frame (a plate). A lever `toggle` swaps `off` and `on`; a `latch` goes `off` to `on` only. A `hold` plate is `down` while the party is in its piece and goes back to `rest` when the party leaves, firing its `rest` rules. Firing applies every matching rule in call order; a `move` sets the part's pose; a counterweight follows its partner.
6. **The search** is a 0-1 breadth-first search in `tools/place/bake/puzzle_check.gd`, pure: the route graph, gate part ids, trigger pieces, drop edges, `PuzzleInfo`s and the parts' poses and `open_poses` in; problems and report lines out. Tests build small `RouteGraph`s with `RouteGraph.make`, no bake needed.
7. **What fails, naming the puzzle:** the goal not reachable; an element trigger never usable in any reachable state ("unreachable element", naming it); a reachable state from which neither the goal nor the start state is reachable ("stuck", with a witness: the variables and poses, the party's piece, and the shortest list of steps that leads there); more than `puzzle_states_max` states (1,000,000, in a knobs JSON) visited.
8. **The report** gives the shortest solution as a list of steps, each a trigger use or a drop with its piece; walks between them are implied.
9. **Bake step `puzzle_solve`** goes right after `route_classes` in `ORDER` and `steps()`; it logs "none declared" for a place without puzzles. Prove in-process as 051 and 052 did.

## Lead rulings (2026-12-15, at close)

10. **Files:** story 052 already holds `tools/place/checks/puzzle_check.gd`, so the search is `tools/place/bake/puzzle_solve.gd` (`PlacePuzzleSolve`) and its step `puzzle_solve_step.gd`; the test keeps the story's name.
11. **Kept design choices:** a rule's conditions are read against the variables as they stood when the trigger arrived, then rules apply in call order; a part of another puzzle counts at rest; a plate lets go on every walk or drop out of its piece and fires its `rest` rules; one use fires at most `EVENTS_MAX` (64) arrivals; a state numbering past 2^62 fails; a place with puzzles and no `start` mark in a piece fails each puzzle.
12. **Figures:** solvable fixture 6 states, 3 steps (lever on in piece 0, plate down in piece 1, latch on in piece 2); plate without the latch 5 states, stuck in piece 2; lever behind its gate 1 state, "unreachable element"; pit 5 states, witness `bell=still; lever/bell=rest; party in piece 2` by "1. drop from piece 1 to piece 2".
13. **`place_pieces_test` pin** widened from three steps after `pieces` to four, `[route_classes, puzzle_solve, route_reach, visibility]`: the same check over the new order, no looser.
14. **Follow-up:** `open_poses` is per part, not per way. A rotating bridge in a puzzle opens only at `TURNED`, so the way its deck spans at rest counts as shut while it rests. Story 054 or the first real puzzle place gives gated edges their own open poses.
