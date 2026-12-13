# Story 003: The builder's shape calls make closed, outward-wound, seeded solids, and cards and sprites that collide with nothing

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

`quad`, `tri`, `box`, `block`, `wall`, `lump`, `tube_path`, `card`, `sprite` and `vrows`, typed and documented, each naming its shader. The art bible's rule: no long edge dead straight, no wall top dead level; ground rolls. Each call has `solid` (default true): a solid triangle collides (story 012), a card or sprite does not.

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

- [ ] **GIVEN** a `box`, a `block` and a `lump`, **WHEN** built, **THEN** every triangle's normal points away from the shape's centre and the call reports its triangle count.
- [ ] **GIVEN** a `wall` between two points with a seeded top function, **WHEN** built twice with one seed and once with another, **THEN** the first two are bit-identical, the third differs, and the top's height spread is at least `wall_top_wobble` (data) so no top is dead level.
- [ ] **GIVEN** a `sprite`, **THEN** its quad is wound with its front face to the eye (view-space normal (0, 0, 1)); a `card` standing on the ground and any call with `solid = false` yields triangles marked non-colliding.
- [ ] **GIVEN** a recording builder, **WHEN** every shape call is made, **THEN** no random number came from anything but `seed_for`.

---

## Implementation Notes

- Port the prototype's `warp` and `grain` as seeded functions of position, not of call order.

---

## Out of Scope

- Terrain, masonry and plants: their own kits.

---

## Files

- `tools/place/builder/place_shapes.gd (or methods of place_builder.gd)`
- `tests/unit/places/place_builder_shapes_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/place_builder_shapes_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-002-builder-core-rooms-seeds-surfaces.md`
- Unlocks: `story-017-gate-court-baked-and-walked.md`, `story-023-control-shapes-to-height-field.md`, `story-028-rock-masses-and-faceted-cliffs.md`, `story-031-vegetation-contract-and-budgets.md`, `story-041-kit-contract-and-ashlar-walls.md`
