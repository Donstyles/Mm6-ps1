# Story 053: The bake searches every declared puzzle's states and fails one that cannot be solved or can leave the party stuck, naming the state

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: L
> **Milestone**: 4
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** a solvable fixture (lever opens a gate, plate holds a bridge), **THEN** the bake passes and the report gives a shortest solution as a list of steps.
- [ ] **GIVEN** a lever placed behind the gate it opens, **THEN** the bake fails naming the puzzle and the unreachable element.
- [ ] **GIVEN** a one-way drop that lands the party where no route returns, **THEN** the bake fails with a witness: the puzzle state, the zone and the shortest path in.
- [ ] **GIVEN** more than `puzzle_states_max` (1,000,000) states, **THEN** the bake fails naming the puzzle; the same sources give the same report.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-020-layers-folds-and-joins.md`
- Depends on: `production/epics/place-pipeline/story-026-zones-and-readable-boundaries.md`
- Depends on: `production/epics/place-pipeline/story-052-puzzle-declaration-in-the-place-script.md`
- Unlocks: `story-054-puzzle-state-drives-parts.md`, `story-059-vertical-burg-route-generator.md`, `story-061-dungeon-and-temple-room-graph-generator.md`
