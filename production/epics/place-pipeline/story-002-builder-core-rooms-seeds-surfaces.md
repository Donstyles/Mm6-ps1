# Story 002: `PlaceBuilder` records triangles under a room, a shader and a ground kind, draws chance only from `seed_for`, and fails a bad call by its name and count

> **Epic**: Place pipeline
> **Status**: Complete
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-13 (implemented by tools-programmer)

## Context

The production rewrite of the look test's `soup.gd` (ADR-0001 Decision 3 and 12). This story is the builder's skeleton: rooms, openings, ground kinds, parts' place in the call list, seeds and the check that every surface names one of ADR-0002's shaders. Shapes are story 003.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0002: The rendering path; ADR-0007: Data, configuration and text
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0002: Compatibility; grounded and plain shaders; baked light and haze colour in `CUSTOM0`; one sun; rooms on 18 light layers.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0002 2026-12-12; ADR-0007 2026-12-13
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [x] **GIVEN** place seed 7, **WHEN** `seed_for(&"east_wall")` is called in two builders and again after the global RNG is reseeded, **THEN** all three agree; another name or another place seed gives another number.
- [x] **GIVEN** a lit triangle built with no room, **WHEN** the builder's check runs, **THEN** it fails naming the method, its count in the script and the triangle's middle (`wall #12`); a plain triangle with no room takes the place's haze colour.
- [x] **GIVEN** a surface with a shader not in ADR-0002's table (or none), a ground kind not in `world_ground_kinds.json`, a second `open_air` room, or an `opening()` whose `n`, `u`, `v` are not unit and at right angles within 1e-4, **WHEN** the call is made, **THEN** each is refused with an error naming the call.
- [x] **GIVEN** `room("keep")` after `room("keep", boxes...)`, **THEN** the second call makes the declared room current and declares nothing.

---

## Implementation Notes

- The shader table is data in `tools/place/builder/shader_table.gd` (names and grounded or plain), kept in step with ADR-0002's table.
- Call counters are per method; they are what error messages and the report quote.

## Implementation notes (2026-12-13)

- **Lead ruling needed:** `assets/data/world/world_ground_kinds.json` does not exist yet (World queries story 013 builds it). Default: `PlaceBuilder` takes the list of kind ids in its constructor and refuses any other, `&""` included; the bake (story 007) passes the file's `id`s. No ground-kinds file is written here.
- **Lead ruling needed:** the shader table holds all twelve of ADR-0002's rows, and the builder also refuses the four drawn by the game, not baked (`spatial_char_mover`, `spatial_char_shadow`, `spatial_fx_card_add`, `spatial_fx_card_mix`), naming the call. Default: refused; a travelling part's haze variant is a `#define` of `spatial_env_baked`, not a row.
- Winding: `BuilderTriangle` keeps corners in the engine's front-face order (clockwise seen from the front), taken from the look test's working meshes; `docs/engine-reference/godot/` does not state it, so it is unverified against the reference and is first drawn in story 011.

---

## Out of Scope

- The shape calls (story 003); the room check against `room_at()` (story 009).

---

## Files

- `tools/place/builder/place_builder.gd, builder_triangle.gd, shader_table.gd`
- `tests/unit/places/place_builder_core_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/place_builder_core_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing, 2026-12-13: `tests/unit/places/place_builder_core_test.gd`, 17 tests.

- Code: `tools/place/builder/place_builder.gd` (`PlaceBuilder`), `builder_triangle.gd` (`BuilderTriangle`), `shader_table.gd` (`PlaceShaderTable`), `opening_rect.gd` (`OpeningRect`), `place_builder_knobs.gd` (`PlaceBuilderKnobs`); fixtures in `tests/support/factories/place_builder_fixtures.gd`.
- Seen failing first: `SCRIPT ERROR: Parse Error: Could not find type "PlaceBuilder" in the current scope.` (`run.sh` exit 3).
- Deliberate break: `AXIS_TOLERANCE` set to 1e-2. Caught: `line 210: [] expected 3, got 0` and `line 215: only the one within 1e-4 expected 1, got 4`. Restored.
- A refused call builds nothing and adds `"<method> #<count>: ..."` to `errors()`; `check()` adds `"quad #12: a lit triangle (spatial_env_baked) with no room, its middle at (x, y, z)"` once per call, and a part never ended.
- Checks on 2026-12-13: as story 001 (2006 passed; selfcheck passed; spine check exit 0).

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-001-place-data-classes-round-trip.md`
- Unlocks: `story-003-builder-shape-calls.md`, `story-006-weld-and-cut-at-cell-borders.md`, `story-007-the-bake-process.md`, `story-009-rooms-openings-and-light-layers.md`, `story-017-gate-court-baked-and-walked.md`, `story-020-layers-folds-and-joins.md`

## Lead rulings (2026-12-14)

1. The builder takes its list of ground-kind ids in its constructor and refuses any other id, `&""` included. The bake (story 007) passes in the `id`s from `world_ground_kinds.json` once world-queries story 013 writes that file. Until then, story 007 is blocked on world-queries story 013 for real ground kinds, and its tests pass a fixture list.
2. The builder refuses the four shaders that are drawn, not baked, and names the call that tried to use one. A travelling part's haze variant is a `#define` of `spatial_env_baked`, not a row of its own.
3. Triangle corners are stored clockwise as seen from the front. This is first checked on screen in story 011; that story must keep a still that shows front faces drawn.
