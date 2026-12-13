# Story 003: The builder's shape calls make closed, outward-wound, seeded solids, and cards and sprites that collide with nothing

> **Epic**: Place pipeline
> **Status**: Complete
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-13 (implemented by tools-programmer)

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

- [x] **GIVEN** a `box`, a `block` and a `lump`, **WHEN** built, **THEN** every triangle's normal points away from the shape's centre and the call reports its triangle count.
- [x] **GIVEN** a `wall` between two points with a seeded top function, **WHEN** built twice with one seed and once with another, **THEN** the first two are bit-identical, the third differs, and the top's height spread is at least `wall_top_wobble` (data) so no top is dead level.
- [x] **GIVEN** a `sprite`, **THEN** its quad is wound with its front face to the eye (view-space normal (0, 0, 1)); a `card` standing on the ground and any call with `solid = false` yields triangles marked non-colliding.
- [x] **GIVEN** a recording builder, **WHEN** every shape call is made, **THEN** no random number came from anything but `seed_for`.

---

## Implementation Notes

- Port the prototype's `warp` and `grain` as seeded functions of position, not of call order.

## Implementation notes (2026-12-13)

- **Lead ruling needed:** the builder's knobs live in `tools/place/data/place_builder_knobs.json`, not `assets/data/`. Every file under `assets/data/` must be claimed by a `Schema` registered in `src/app/boot_stages.gd` (an unclaimed one is a Boot warning, and the shipped-data tests expect none), and these are bake figures the game never reads. Default: bake data beside the tool, checked by `PlaceBuilderKnobs.from_dict`. Stories 024, 031 and 041 plan `assets/data/world/place_kit_budgets.json` and meet the same question.
- **Lead ruling needed:** `wall_top_wobble` is 0.15 m, a proposed figure (the art bible says only "no wall top is dead level"); the art-director confirms it in story 066. The other knobs are the look test's figures.
- `wall` takes a name for its seed (`seed_for(wall_name)`); its top's spread is stretched to exactly `wall_top_wobble`, and `warp` moves its corners sideways only, so the top heights stay as drawn.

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

**Status**: [x] Created and passing, 2026-12-13: `tests/unit/places/place_builder_shapes_test.gd`, 14 tests.

- Code: the shape calls are methods of `tools/place/builder/place_builder.gd` (`quad`, `tri`, `vrows`, `box`, `block`, `lump`, `tube_path`, `wall`, `card`, `sprite`, and the seeded `warp` and `grain`); knobs in `tools/place/data/place_builder_knobs.json`, read by `PlaceBuilderKnobs.read_file`.
- Seen failing first: `SCRIPT ERROR: Invalid call. Nonexistent function 'box' in base 'RefCounted (PlaceBuilder)'.` (and `block`, `lump`, `card`, `sprite`; `run.sh` exit 3), and `place_builder_knobs: no file at res://tools/place/data/place_builder_knobs.json`.
- Deliberate break 1: the wall top not stretched to `wall_top_wobble`. Caught: `line 129: seed 7: the top is not dead level expected at least 0.14999, got 0.10917592048645`. Restored.
- Deliberate break 2: a box's bottom wound toward `UP`. Caught: `line 293: box: triangles facing the centre expected 0, got 48`. Restored.
- Deliberate break 3: a global `randf()` inside `warp`. Caught by the bit-identical wall test, the box's closed-edge test and `test_every_shape_draws_chance_only_from_seed_for`. Restored (file compared byte for byte).
- Closed and outward is checked three ways: every triangle faces away from the centre, every edge is met by one run the other way, and the signed volume is positive.
- No chance outside `seed_for`: the same shapes built under two global seeds are bit-identical, the wall asks `seed_for` for its name and the shared noise for theirs, and the builder's files hold nothing the spine check's chance pattern finds (the spine check itself reads only `src/`).
- Checks on 2026-12-13: as story 001 (2006 passed; selfcheck passed; spine check exit 0).

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-002-builder-core-rooms-seeds-surfaces.md`
- Unlocks: `story-017-gate-court-baked-and-walked.md`, `story-023-control-shapes-to-height-field.md`, `story-028-rock-masses-and-faceted-cliffs.md`, `story-031-vegetation-contract-and-budgets.md`, `story-041-kit-contract-and-ashlar-walls.md`

## Lead rulings (2026-12-14)

1. Bake figures that the game never reads live beside the tool, in `tools/place/data/`, not in `assets/data/`. The same goes for stories 024, 031 and 041: `place_kit_budgets.json` is `tools/place/data/place_kit_budgets.json`.
2. `wall_top_wobble` is 0.15 m as proposed. The art director confirms or changes it in story 066.
