# Story 028: Rock is built as large chunky faceted masses and cliff faces, seeded, flat-shaded, with a walkable ledge where a trail runs

> **Epic**: Place pipeline
> **Status**: Done
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-15

## Context

From the owner's references (a rocky trail among big faceted rocks): `rock_mass(name, size, facets)` makes a cluster of planar facets 1 to 12 m, `cliff_face(line, height)` a stack of broken facets; normals are smoothed only across edges under 52 degrees (art bible), so facets read. Budgets in the data: 400 triangles a rock, 1,200 per 10 m of cliff (proposed).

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

- [x] **GIVEN** a seed, **THEN** the rock is bit-identical on rebuild and differs under another; every facet is planar within 1e-3.
- [x] **GIVEN** a rock mass, **THEN** it has at least 8 facets whose edges turn more than 20 degrees, and its triangle count is within the budget or the bake fails naming it.
- [x] **GIVEN** a trail line along a cliff, **THEN** a ledge at least 1.0 m wide with risers under 0.4 m is made and the `small` path runs along it; the facets collide on both faces.

---

## Implementation Notes

- Rock kind `rock` for footfalls and nothing else here.

---

## Out of Scope

- The photo-style texture (029).

---

## Files

- `tools/place/terrain/rock.gd`
- `tests/unit/places/terrain_rock_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/terrain_rock_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created: terrain_rock_test.gd (11 tests), terrain_rock_bake_test.gd (the ledge path on the baked small nav, rays from inside a rock), a rock test in kit_open_edges_test.gd; full run 4,291 passed, 0 failed; bake_all 4 of 4; picture and culling checks passed

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-003-builder-shape-calls.md`
- Depends on: `production/epics/place-pipeline/story-024-terrain-mesh-cliffs-ground-kinds.md`
- Unlocks: `story-063-look-terrain-rock-ground-water.md`

## Lead rulings (2026-12-15, at start)

1. **Rock is laid through the builder**, as kit pieces are (story 041), from `tools/place/terrain/rock.gd`: `rock_mass(name, at, size, facets)` and `cliff_face(name, line, height, trail)`, seeded by `seed_for(name)`. Every face's kind is `rock`.
2. **A rock is closed convex pieces.** A mass is one to a few convex solids, each the intersection of seeded half-spaces (so every facet is a plane by construction; `Geometry3D.compute_convex_mesh_points` or the builder's own clip, whichever the engine reference confirms for 4.7). Pieces may sink into each other; each stays closed, so the open-edge check holds. If the light step lists a buried-corner face where pieces meet (story 026's lesson), fix the pieces, never the check.
3. **Flat-shaded by the existing smoothing rule**: normals smoothed only across edges under 52 degrees (art bible), through whatever the builder already uses for `smooth_degrees`; no new normal code if that serves.
4. **A cliff face is a stack of broken facets along its line**, its foot sunk into the ground. With a `trail` line, the stack steps back to leave a ledge at least 1.0 m wide along it, each riser under 0.4 m, and the `small` class's path runs along the ledge.
5. **Budgets in `place_kit_budgets.json`**: `rock_mass` 400 triangles, `cliff_face` 1,200 per 10 m of line. Over is a bake problem naming the piece.
6. **"Collide on both faces"**: a rock's faces stop a body from inside as well as outside (so a body pushed into a rock is pushed out, not trapped behind a one-sided face). Use the collision bake's existing back-face setting if it serves; say which.
7. **Prove it baked.** Rock masses and a cliff face with its trail go in `terrain_proving` (the owner's reference is a rocky trail), within its cell and collision budgets and with 0 breaks of rule 25; if the place's bake time or budgets will not take them, a new test-only `rock_proving`.

## Lead rulings (2026-12-15, at close)

8. **Built as ruled:** pieces are boxes clipped by seeded half-spaces in the builder's own clip (the engine reference does not cover `Geometry3D.compute_convex_mesh_points`, and it returns points, not faces); every facet is a fan round its middle, so a seen middle carries its own light; ledge blocks' two pieces share plumb end planes; smoothing and back faces are the existing `smooth_degrees` 50 and `backface_collision`.
9. **Measured** on terrain_proving: masses of 42 to 216 triangles (9 to 42 facets), the 24 m cliff at 422.5 triangles per 10 m, 16 treads with the worst step 0.190 m; the place bakes in 34.0 s (56.6% of 60 s) with 0 breaks of rule 25, no crack and no light fault.
10. **Follow-ups.** (a) The light check's buried test reads a point inside a sunk piece just above the ground as not buried (rays downward meet the ground's front face first); `cliff_overlap` 0.15 clears every case found but proves nothing for other seeds. A story for the check's buried test near the ground. (b) The crack half of the kit rock test was never seen failing on its own. (c) terrain_proving now takes 34 s; split it or move rock to its own fixture before it nears 60.
