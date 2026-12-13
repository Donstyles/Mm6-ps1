# Story 012: Collision is written in chunks of at most 2,500 triangles, both faces collide, each face has its ground kind, and each cell carries a probe that proves it

> **Epic**: Place pipeline
> **Status**: Complete
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-13

## Context

Decision 14, except deep water (story 027) and parts (story 014). Chunks halve at the median of the triangles' middles; `backface_collision` on; ground kinds ordered per chunk with a face-end table (the list is `world_ground_kinds.json`, world-queries story 013); `face_light` 12 bytes a face; a probe per cell; the outer bound check. The bake's own rays run under Jolt (story 007).

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0010: Collision, bodies and navigation; ADR-0008: Scene management and area loading
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0010: Engine holds only static bodies; parts moved by `PartMover`; ground kinds by face; one nav map per size class.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0010 2026-12-13; ADR-0008 2026-12-13
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [x] **GIVEN** `collision_chunk_max` 100 and a cell of 1,000 collision triangles, **THEN** chunks hold at most 100 and each triangle once; a fixture chunk over the cap fails the bake.
- [x] **GIVEN** every shape written, loaded back, **THEN** `backface_collision` is on; a ray and a 0.4 by 1.8 m cylinder cast from behind a floor, a one-face wall and a deck with no underside are stopped with the normal toward the caster.
- [x] **GIVEN** the face-index setting on, **THEN** a ray at each kind's floor gives that kind through the face table; an unknown kind fails the bake; every `face_light` corner equals its picture vertex.
- [x] **GIVEN** a cell with collision, **THEN** its probe hits its own body within 0.01 m, fails with the body left out, and passes with a part moved across its path; a cell with collision and no candidate triangle fails.
- [x] **GIVEN** walkable ground within 1 m of the outermost square's edge with no collision rising 2 m outward, **THEN** the bake fails naming it.

---

## Implementation Notes

- `creatures_awake_max` and the leash warning are story 015's placement checks.

---

## Out of Scope

- Deep water walls (027); navigation (013).

---

## Files

- `tools/place/bake/collision_bake.gd, probes.gd`
- `tests/integration/places/place_collision_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/place_collision_test.gd`, must exist and pass under `bash tests/run.sh`; a retained frame in `production/qa/evidence/` where a criterion says so (a parse check is not a run).

**Status**: [x] Created and passing, 2026-12-13: `tests/integration/places/place_collision_test.gd`, 13 tests.

- Code: `tools/place/bake/collision_bake.gd` (`PlaceCollisionBake`: which triangles collide, the halving, `check_chunks`, kinds ordered by the kinds file with the face-end table, `face_light`, bodies, the outer bound); `tools/place/bake/probes.gd` (`PlaceProbes`: `choose`, `check`); `PlaceBakeSteps.StepCollision`, in `PlaceBake.ORDER` between `sun_split_walkable` and `haze_cuts` (Decision 6 step 5: collision from nothing later); `StepCells` puts each cell's chunks and probe on its record; `PlaceBake.write_cells` writes `<cell>/collision_<n>.res`; `BakeContext.space` set by `tools/bake_place.gd`; `collision_chunk_max` 2,500 and `place_collision_triangles_max` 1,000,000 in `tools/place/data/place_bake_knobs.json`.
- Criteria: (1) 1,000 floor triangles, cap 100: 16 chunks of 62 or 63, each triangle once; `check_chunks` names a chunk over the cap, a triangle in no chunk and one held twice; a place over `place_collision_triangles_max` fails. (2) Every shape saved and loaded back has `backface_collision` on; a ray and the 0.4 by 1.8 m cylinder from behind a floor, a one-face wall and a deck are stopped with the normal toward the caster (dot at least 0.99). (3) A ray at each kind's floor reads it through `kind_of_face(face_index)`; `'lava'` fails naming `quad #1`; in the fixture court bake every `face_light` corner matches a picture vertex at its position in the cell scene (colour and `CUSTOM0.r`, within 1 in 255). (4) The probe passes on its body, says "missed" with the body freed, passes with a part box across its path excluded (and is caught by the box when not excluded); a cell of one 0.06 m quad fails naming `1_0`; every court cell's probe passes on its loaded chunks. (5) Ground 0.5 m from the west edge fails naming `west`, `x = 0` and `quad #1`; a one-face wall rising at x = 0.25, or a neighbouring cell, passes.
- Seen failing first: `SCRIPT ERROR: Parse Error: Could not find type "PlaceCollisionBake" in the current scope.` (`run.sh` exit 3).
- Deliberate break: chunk shapes written with `backface_collision = false`. Caught: `line 130: user://place_collision/collision_0.res has backface_collision on`, `line 139: a ray from behind the floor is stopped`, `line 144: a cylinder cast at the floor from behind stops`, and `line 307` for all seven court chunks (2 failed). Restored.
- Not a frame: no criterion asks for one.
- Checks on 2026-12-13: full `bash tests/run.sh` 2209 passed, 5 failed, all 5 in the other builder's open `src/render/` work (`render_bridge_globals_test`: haze globals; the four spine tests: `src/render/render_bridge.gd:472` sets `doppler_tracking`); every place test passes (154). `selfcheck.sh` passed; `spine_check.sh` fails on the same `render_bridge.gd:472` line only; `part_id_check.sh` exit 0.

## Lead rulings needed (2026-12-13, from the build)

- Lead ruling needed: `face_light` rgb is the light in the vertex colour's form (light halved, clamped to 1, story 008 ruling 2) and a is `s`, each in 255ths; ADR-0014 Decision 2 says only "rgb the baked light", which RGBA8 cannot hold above 1. Default: as built, so a figure reads the same values as the picture.
- Lead ruling needed: `collision` is a new name in `PlaceBake.ORDER`, after `sun_split_walkable` and before `haze_cuts`, which Decision 6 does not number. Default: as built; the technical director numbers it with story 007's three checks.
- Lead ruling needed: the probe's backward ray starts 0.001 m off the face (`PlaceProbes.BACK_LIFT`), not on it, so it does not meet the face it leaves. Default: as built.
- Lead ruling needed: the outer bound reads "outermost squares' edge" as every cell side with no neighbouring cell; walkable is normal y above 0.5 (step 5's rule); each outward ray reaches the edge plus 0.05 m; parts are left out. A wall's top within 1 m of the bound is walkable ground and fails unless something rises 2 m outward of it. Default: as built; a place script keeps wall tops 1 m inside the bound or builds the bound higher.
- Lead ruling needed: until story 014 gives parts their own shapes, every part's solid triangles at rest form one body on layer 2 in the probe's space, and parts are never chunked. Default: story 014 replaces it with one body a part.
- Lead ruling needed: `collision_chunk_max` and `place_collision_triangles_max` live in `tools/place/data/place_bake_knobs.json` (ruling 15, bake-only), though ADR-0020 Decision 11 calls Decision 8's counts ADR-0013's data. Default: as built.

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-006-weld-and-cut-at-cell-borders.md`
- Depends on: `production/epics/place-pipeline/story-007-the-bake-process.md`
- Depends on: `production/epics/place-pipeline/story-008-light-and-sun-share-in-vertices.md`
- Depends on: `production/epics/place-pipeline/story-011-cells-written-and-packed.md`
- Unlocks: `story-013-navigation-per-size-class.md`, `story-014-parts-moving-and-baked.md`, `story-015-snapping-manifest-and-report.md`, `story-017-gate-court-baked-and-walked.md`, `story-024-terrain-mesh-cliffs-ground-kinds.md`, `story-027-water-ponds-rivers-deep-water.md`, `story-045-bridges-on-piers-and-rope-bridges.md`

## Lead rulings (2026-12-14)

1. `face_light` stores light in the vertex colour's form (halved and clamped to 1) in rgb, and `s` in a. Accepted, because RGBA8 cannot hold light above 1. ADR-0014's wording ("rgb the baked light") is corrected when that record is revised.
2. `collision` joins `PlaceBake.ORDER` between `sun_split_walkable` and `haze_cuts`. Accepted. The technical director numbers it in the next ADR-0001 revision, with story 007's three.
3. The probe's backward ray starts 0.001 m off the face (`BACK_LIFT`). Accepted.
4. The outer bound is accepted as built: any cell side with no neighbouring cell; walkable means normal y above 0.5; outward rays reach the edge plus 0.05 m; parts are left out; and a wall top within 1 m of the bound counts as walkable and fails.
5. Until story 014, every part's solid triangles at rest form one layer-2 body in the probe's space. Accepted.
6. `collision_chunk_max` and `place_collision_triangles_max` stay in `tools/place/data/place_bake_knobs.json`, because only the bake reads them (ruling 15). ADR-0013's table names the figures, and this file holds their values.
