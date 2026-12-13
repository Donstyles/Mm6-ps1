# Story 014: A part is baked where it stands as its own scene and shape with its id, left out of the cell, in one of two styles

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Decision 8 and ADR-0010 Decision 6: `part(id, kind, shades, travels)` and `end_part()`; mover style casts the engine's shadow and is left out of the bake's rays, baked style shades the bake and casts none; its collision is a concave shape in its own space with `part_id` metadata, or a simpler shape that passes the 0.02 m check.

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

- [ ] **GIVEN** a part between `part` and `end_part`, **THEN** its triangles are in none of the cell's mesh, collision or navigation, and it has `parts/<file>.scn` and `.shape.res` with `<file>` the id with `/` as `__` (two ids giving one name fail).
- [ ] **GIVEN** a mover part and a baked part, **THEN** cast shadow is ON and OFF; a travelling part has 0 in `CUSTOM0.gba`, the instance-uniform shader variant and a `start_room` in the manifest.
- [ ] **GIVEN** the shape made a server static body, **THEN** rays from six sides hit it in the same call, `rid` gives the id, and after `body_set_state` a ray hits it at its new place; a simpler shape 0.05 m too small fails the bake.
- [ ] **GIVEN** a part face of a `cannot_stand` or `wade` kind, **THEN** the bake fails.

---

## Implementation Notes

- The loader's body creation is World structure's; the test builds the body as ADR-0001's snippet does.

---

## Out of Scope

- What moves it: stories 050 to 054.

---

## Files

- `tools/place/bake/part_bake.gd`
- `tests/integration/places/place_parts_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/place_parts_test.gd`, must exist and pass under `bash tests/run.sh`; a retained frame in `production/qa/evidence/` where a criterion says so (a parse check is not a run).

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-007-the-bake-process.md`
- Depends on: `production/epics/place-pipeline/story-011-cells-written-and-packed.md`
- Depends on: `production/epics/place-pipeline/story-012-collision-chunks-kinds-probes-bound.md`
- Unlocks: `story-015-snapping-manifest-and-report.md`, `story-017-gate-court-baked-and-walked.md`, `story-020-layers-folds-and-joins.md`, `story-046-gates-portcullis-drawbridge-geometry.md`, `story-050-lifts-doors-rotating-bridges.md`, `story-052-puzzle-declaration-in-the-place-script.md`

## Lead rulings (2026-12-14)

1. This story also finishes story 013c's ridden-top criterion: the rule-25 report names a carrying part whose top holds no 1.6 m disc. It also adds the gap reach of 4.5 m from a part. Story 013c then moves to Complete.

## Lead ruling (2026-12-14, from world-structure story 012)

Until this story, the bake writes parts with empty `shape_path` and `scene_path`, and `LoadPlaceTask.begin()` leaves such a part out with a warning. This story writes every part's files, makes the bake refuse a part with no paths, and removes that skip (with its test in `tests/integration/world/baked_place_load_test.gd` turned to expect the refusal at bake time).
