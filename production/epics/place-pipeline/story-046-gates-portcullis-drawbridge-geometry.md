# Story 046: Gates are open diagonal lattices with a ring, portcullises and drawbridges are parts at rest, and each declares the opening it closes

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Art bible, shortcut hardware: an open diagonal lattice and a ring in dark iron, at least half open so the far side shows, never a slab, the ring at hand height and the bar visible from the wrong side. `gate_frame(wall, span)`, `gate_lattice(part_id)`, `portcullis(part_id)`, `drawbridge(part_id)`: each built as a part (mover style) at rest, with `opening(room_a, room_b, rect, door = part_id)` drawn from the frame.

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

- [ ] **GIVEN** a lattice, **THEN** its open fraction seen face on is at least 0.5, no slab triangle covers more than 10 percent of the opening, and the ring is at 1.1 m and visible from both sides.
- [ ] **GIVEN** a closed gate part, **THEN** it collides on both faces, is left out of navigation and its `OpeningInfo.door` is the part's id.
- [ ] **GIVEN** the three, **THEN** ids pass the CI id check, each is within budget and the drawbridge's hinge line lies on its frame's sill.

---

## Implementation Notes

- How the parts move: story 050.

---

## Out of Scope

- None.

---

## Files

- `tools/place/kit/gate.gd, portcullis.gd, drawbridge.gd`
- `tests/unit/places/kit_gates_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/kit_gates_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-014-parts-moving-and-baked.md`
- Depends on: `production/epics/place-pipeline/story-042-arches-arcades-columns.md`
- Unlocks: `story-050-lifts-doors-rotating-bridges.md`, `story-067-look-buildings-bridges-gates.md`
