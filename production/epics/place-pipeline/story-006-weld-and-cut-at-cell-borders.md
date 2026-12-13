# Story 006: Corners from separate calls weld to one vertex, T-junctions split, and every triangle across a cell border is cut once, the same on both sides

> **Epic**: Place pipeline
> **Status**: Complete
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-13

## Context

Decision 6 steps 2 and 3: one vertex table, a tolerance relative to the largest coordinate (the larger of 1e-5 m and 4 float32 steps), edges split once per edge with the new vertex taken from the ends in table order, squares half-open on x and z.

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

- [x] **GIVEN** two corners 3e-5 m apart at x = 1000 m, **WHEN** welded, **THEN** they are one vertex; a vertex that close to another triangle's edge splits that edge and the report counts it.
- [x] **GIVEN** one 100 m triangle across four squares, **WHEN** cut, **THEN** every piece lies inside one square and no border edge has a vertex on one side that the other lacks.
- [x] **GIVEN** a wall triangle lying in the plane x = 64 m, **THEN** it goes by its middle to one cell only.
- [x] **GIVEN** the same triangles in a shuffled input order, **THEN** the vertex table, after sorting by position, and the cut positions are identical.

---

## Implementation Notes

- `cell_size` 64 m to start, an exact binary fraction, read from bake data (ADR-0007 form).

---

## Out of Scope

- Splits for light and haze (stories 008, 010).

---

## Files

- `tools/place/bake/weld.gd, cell_cut.gd`
- `tests/unit/places/place_weld_cut_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/place_weld_cut_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing, 2026-12-13: `tests/unit/places/place_weld_cut_test.gd`, 12 tests.

- Code: `tools/place/bake/weld.gd` (`PlaceWeld`), `cell_cut.gd` (`PlaceCellCut`), and, beyond the story's file list, `bake_mesh.gd` (`BakeMesh`: the vertex table, three ids a triangle, each triangle's builder-triangle source, and the report's counts `welded`, `t_splits`, `collapsed`, `cut_vertices`) and `place_bake_knobs.gd` (`PlaceBakeKnobs`) reading `tools/place/data/place_bake_knobs.json` (`cell_size` 64, refused unless above 0 and a whole number of 1/1024 m).
- Seen failing first: `SCRIPT ERROR: Parse Error: Could not find type "BakeMesh" in the current scope.` (`run.sh` exit 3).
- Deliberate break 1: `cell_of` with `ceil(...) - 1` (closed on the low side). Caught: `line 125: the half-open square [64, 128) holds it expected [Vector2i(1, 0)], got [Vector2i(0, 0)]`. Restored.
- Deliberate break 2: the T-junction test at a tenth of the tolerance. Caught: `line 57: one edge split at one vertex expected 1, got 0` and `line 59: no vertex is left on another triangle's edge expected 0, got 1`. Restored.
- Deliberate break 3: corners welded in input order, not position order. Caught by the shuffled-order test: `line 156: the vertex table, sorted expected [... Vector3(100.00003, 2, 140) ...], got [... Vector3(100, 2, 140) ...]`. Restored.
- Weld in position order, each corner joining the lowest-id vertex within the tolerance; the vertex table is the same for any input order. A T-split makes no vertex. Cuts go plane by plane (x, lowest first, then z), crossing edges cut in id order at a point worked in 64-bit floats from the ends in id order and set exactly on the plane, so a shared border edge is one vertex for both sides. Pieces keep their source's facing, and the area is kept. Texture coordinates of cut pieces are left to the stories that write cells (011): `sources` names each piece's builder triangle.
- Checks on 2026-12-13: `bash tests/run.sh` 2056 passed, 0 failed (282 suites); `bash tests/support/selfcheck.sh` passed; `bash tools/ci/spine_check.sh .` exit 0.

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-002-builder-core-rooms-seeds-surfaces.md`
- Unlocks: `story-007-the-bake-process.md`, `story-008-light-and-sun-share-in-vertices.md`, `story-009-rooms-openings-and-light-layers.md`, `story-012-collision-chunks-kinds-probes-bound.md`, `story-017-gate-court-baked-and-walked.md`

## Lead rulings (2026-12-14)

1. `BakeMesh` and `PlaceBakeKnobs` are accepted beyond the file list. Bake figures read from `tools/place/data/place_bake_knobs.json` follow ruling 15.
2. Texture coordinates for cut pieces are story 011's. Each cut piece names its source triangle, so story 011 can derive them.
