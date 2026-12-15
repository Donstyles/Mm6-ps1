# Story 026: An area's parts are zones with declared boundaries, every boundary has a treatment, and a zone leaks only through its thresholds

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Large outdoor areas with clear parts: `zone(name, mark_polygon)` and `boundary(zone_a, zone_b, treatment)` with treatments `cliff_lip`, `wall`, `tree_line`, `water` and `threshold` (a gap of at least 3 m, the round arch or the gap in the trees, art bible: the threshold shapes). The bake checks them on the navigation meshes.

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

- [ ] **GIVEN** a border segment with no treatment, **THEN** the bake fails naming zone and segment.
- [ ] **GIVEN** a flood fill on the `small` class from a zone's centre with every threshold counted shut, **THEN** it does not leave the zone; opened, it reaches exactly the zones the thresholds join.
- [ ] **GIVEN** a threshold narrower than 3 m, **THEN** the bake fails naming it; the report lists every zone, its area and its thresholds.

---

## Implementation Notes

- The look of each treatment comes from the kit pieces (walls, cliffs, trees); this story is the check.

---

## Out of Scope

- None.

---

## Files

- `tools/place/terrain/zones.gd`
- `tests/unit/places/terrain_zones_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/terrain_zones_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-013-navigation-per-size-class.md`
- Depends on: `production/epics/place-pipeline/story-024-terrain-mesh-cliffs-ground-kinds.md`
- Unlocks: `story-053-puzzle-solvable-and-never-stuck.md`, `story-057-town-layout-generator.md`

## Lead rulings (2026-12-15, at start)

1. **Zones and boundaries are builder calls on layout marks.** `builder.zone(name, polygon)` takes a polygon from the layout (a closed line); `builder.boundary(zone_a, zone_b, treatment, line)` takes a layout line lying along the two zones' shared border (within a knob's tolerance) and gives that stretch its treatment. Every stretch of every border two zones share must be covered by exactly one boundary; a zone's edge on nothing (the area's own edge) needs none, since the rim (story 024) or the cell's walls close it.
2. **Treatments are checked, not drawn.** `cliff_lip`, `wall`, `tree_line` and `water` must stop the `small` class: the check is the flood fill, not the treatment's name. A `threshold`'s width is its line's length, at least `threshold_width` (3 m, a knob).
3. **The check is a bake step after navigation.** It floods the `small` navigation mesh from the point nearest each zone's centre, with every navigation polygon a threshold crosses counted shut, and fails naming the zone if any reached polygon's middle lies outside the zone beyond the tolerance. Opened, the flood must reach exactly the zones the thresholds join. The step's logic takes the navigation graph as an argument, so the unit tests run on a small fake graph without a bake.
4. **The report** lists every zone with its area in square metres and its thresholds (name, width, the zone across).
5. **A baked proof.** At least one test-only place declares zones and bakes through the real steps: prefer adding zones to `terrain_proving` (its scarp can be a `cliff_lip`) if its ground fits, else a small new test-only fixture built from kit walls and an arched gap. Keep the extra bake time small.
6. Knobs (border tolerance, `threshold_width`) live in `tools/place/data/`, in a new or the nearest existing knob file.
7. **The baked proof is a new test-only fixture, `zone_proving`.** `terrain_proving` does not fit: its scarp's ends are open, so a zone behind it leaks around them, and its ridge crest straddles any border along it. The fixture is one cell: a flat floor, kit outer walls, and a cross wall with a round arch at least 3 m wide. Zones west and east; boundaries `wall`, `threshold`, `wall` along the cross wall.
