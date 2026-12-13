# Story 059: A tiered burg is generated as a route graph with loops, shortcuts that open from the far side, and a landmark ahead and one behind at every tier

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: L
> **Milestone**: 4
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

`generate_burg(seed, params)`: 4 to 6 stacked tiers up a slope (layers, story 020), a main ascent, side routes that loop back, `far_side_gate` shortcuts from upper to lower tiers that are barred from below, lifts, drops, stairs and shafts as joins, an overlook anchor per tier with a landmark ahead (up) and one behind (down or far), terraced and tower-lined routes. Interconnectedness is the point: the route graph's cycles number at least tiers minus one.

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

- [ ] **GIVEN** a seed, **THEN** every tier is reachable from the arrival, the graph has at least (tiers - 1) independent cycles and every tier has at least two joins besides its main ascent.
- [ ] **GIVEN** each far-side shortcut, **THEN** from below it is barred and from above it opens to an earlier tier, and the puzzle solver of story 053 passes on the generated puzzles.
- [ ] **GIVEN** each tier's overlook, **THEN** a ray reaches one landmark ahead and one behind (story 038's check).
- [ ] **GIVEN** the output, **THEN** layers stay within 18 and the same seed gives identical marks.

---

## Implementation Notes

- Original layouts only: the shape is the team's, with no copied building, layout or landmark.

---

## Out of Scope

- None.

---

## Files

- `tools/place/generate/burg.gd, route_graph_gen.gd`
- `tests/unit/places/generate_burg_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/generate_burg_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-020-layers-folds-and-joins.md`
- Depends on: `production/epics/place-pipeline/story-038-far-forms-layers-and-landmarks.md`
- Depends on: `production/epics/place-pipeline/story-053-puzzle-solvable-and-never-stuck.md`
- Depends on: `production/epics/place-pipeline/story-056-layout-generator-contract.md`
- Depends on: `production/epics/place-pipeline/story-044-towers-keeps-ramparts.md`
- Unlocks: `story-060-high-burg-baked-and-walked.md`
