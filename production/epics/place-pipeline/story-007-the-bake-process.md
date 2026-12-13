# Story 007: `bake_place.gd` runs the bake's steps in Decision 6's order under Jolt, fails with a nonzero exit on any error, and gives the same data twice

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

The process the owner and CI start: `godot --headless --path . -s res://tools/bake_place.gd -- --place <name>`. This story builds the entry, the ordered `BakeStep` list later stories plug into, the report writer's frame, the engine checks (Jolt set explicitly, physics on the main thread, `--fixed-fps 60`, bodies added from the first `_process`, one known ray before baking) and the determinism check. It bakes a small test fixture place under `tests/fixtures/places/`.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0010: Collision, bodies and navigation; ADR-0013: Performance budgets and the reference machine
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0010: Engine holds only static bodies; parts moved by `PartMover`; ground kinds by face; one nav map per size class.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0010 2026-12-13; ADR-0013 2026-12-13
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** the fixture place, **WHEN** the command is run, **THEN** it exits 0, the report names the physics engine (`Jolt Physics`), lists each step with its time, and records the SHA-256 of layout, script and `ids.txt` in that order.
- [ ] **GIVEN** a step that reports an error, a missing mark, or a known ray that misses, **THEN** the process prints the report and exits nonzero, naming the cause.
- [ ] **GIVEN** the same sources baked twice, **THEN** the mesh data, layers and manifest fields (not times or paths) are equal (compared as data, not as files).
- [ ] **GIVEN** the step list, **THEN** it is in Decision 6's order and a step added later is a `BakeStep` with a name and a `run(context)` that cannot see a later step's output.

---

## Implementation Notes

- Ray work against a `TriangleMesh` needs no physics server; the checks above are for the rays that do (snapping, probes, floors).

---

## Out of Scope

- `bake_all.gd`, the button (story 016).

---

## Files

- `tools/bake_place.gd, tools/place/bake/bake_context.gd, bake_step.gd, bake_report.gd`
- `tests/integration/places/bake_process_test.gd, tests/fixtures/places/`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/bake_process_test.gd, tests/fixtures/places/`, must exist and pass under `bash tests/run.sh`; a retained frame in `production/qa/evidence/` where a criterion says so (a parse check is not a run).

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-002-builder-core-rooms-seeds-surfaces.md`
- Depends on: `production/epics/place-pipeline/story-004-layout-nodes-and-reader.md`
- Depends on: `production/epics/place-pipeline/story-005-ids-list-and-part-id-check.md`
- Depends on: `production/epics/place-pipeline/story-006-weld-and-cut-at-cell-borders.md`
- Unlocks: `story-008-light-and-sun-share-in-vertices.md`, `story-012-collision-chunks-kinds-probes-bound.md`, `story-014-parts-moving-and-baked.md`, `story-015-snapping-manifest-and-report.md`, `story-016-bake-commands-button-and-preview.md`, `story-017-gate-court-baked-and-walked.md`
