# Story 036: Carts, wells, crates and shrine niches are built at the kingdom's fixed scale-giver sizes, never scaled to suit a view

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

The art bible fixes the door, stair, fence, cart and well at one size kingdom-wide and says they are set in the first grey-box scene. `assets/data/world/scale_givers.json` holds proposed figures (door 1.2 by 2.3 m, stair riser 0.18 m and tread 0.32 m, fence 1.1 m, cart 3.0 m long, well ring 1.4 m wide) for the level-design lead to confirm with `gate_court`. A well has a shaft with water at the bottom; a shrine is a niche at a placement mark, its figure kept by Figures (ADR-0014).

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** the scale-giver table, **THEN** every prop reads its dimensions from it and a script that passes a scale to a scale-giver is refused.
- [ ] **GIVEN** a well, **THEN** it has a shaft 3 m deep cut into the ground with water at its foot (deep water kind) and a ring that collides.
- [ ] **GIVEN** a stack of crates and a cart, **THEN** they collide on both faces, within budget; a shrine's niche is built at its mark with the id on the mark.

---

## Implementation Notes

- Lead ruling needed: the scale-giver figures above are proposals (level design confirms).

---

## Out of Scope

- The shrine's figure: Figures epic (blocked on ADR-0014).

---

## Files

- `assets/data/world/scale_givers.json`
- `tools/place/kit/cart.gd, well.gd, crate.gd, shrine.gd`
- `tests/unit/places/kit_props_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/kit_props_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-027-water-ponds-rivers-deep-water.md`
- Depends on: `production/epics/place-pipeline/story-035-fences-and-headstones.md`
- Unlocks: `story-041-kit-contract-and-ashlar-walls.md`, `story-047-roofs-and-houses-three-sizes.md`, `story-064-look-vegetation-and-props.md`
