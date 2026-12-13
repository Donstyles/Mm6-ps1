# Story 010: Every vertex's haze colour is `HazeFade.colour_at()`, triangles near openings are cut for it, and no edge beside an opening is longer than `haze_fade_edge`

> **Epic**: Place pipeline
> **Status**: Complete
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-13

## Context

Decision 13 and ADR-0002 Decision 7: the fade formula in `src/render/haze_fade.gd` (one code for the bake and for `haze_colour_at()`, which period-rendering story 031 calls), the cuts along the fade planes, and a warning for openings whose rooms' colours differ by over 166 in 255. `HazeFormulas.fade_edge_bound` (period-rendering story 002, done) gives the edge bound.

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

- [x] **GIVEN** a baked fixture with a lit room and a lighter room joined by an opening, **THEN** every vertex's `CUSTOM0.gba` equals `HazeFade.colour_at()` there.
- [x] **GIVEN** the cuts, **THEN** no edge beside or above an opening within its fade is longer than `haze_fade_edge` (the render knob), and ADR-0002 Criterion 21 (d) passes on the bake's triangles.
- [x] **GIVEN** two rooms whose colours differ by 170 in a channel, **THEN** the bake warns naming the opening.
- [x] **GIVEN** a part with `travels = true`, **THEN** its vertices carry 0 in `CUSTOM0.gba`.

---

## Implementation Notes

- The cuts are not collision or navigation (Decision 6 step 5 rule).

---

## Out of Scope

- Per-place haze colour and reach: story 037.

---

## Files

- `src/render/haze_fade.gd`
- `tools/place/bake/haze_bake.gd`
- `tests/unit/places/place_haze_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/place_haze_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing, 2026-12-13: `tests/unit/places/place_haze_test.gd`, 10 tests.

- Seen failing first: `SCRIPT ERROR: Parse Error: Could not find type "PlaceHazeBake" in the current scope.` (`place_haze_test.gd`), before any code.
- Deliberate break: the halving beside the door turned off (`_halve_beside` ran no round). `test_criterion_21_d_the_fill_on_cut_triangles_matches_within_2_and_4_in_255` failed (floor 1.5 m beside, 3 m in: off by 0.0656 against 0.0078); restored (`cmp` with the backup), it passes.
- Criterion 1: every corner of a dark hall with a door onto the open air equals `HazeFade.colour_at()` at its vertex for its triangle's room. Criterion 2: with the shipped 4 m, 1 m and 0.25 m, no hall edge beside or above the door within the fade is over 0.25 m, the area is kept; straight behind the door the fill is exact (1e-5); Criterion 21 (d) at 4 m and 4 m with 0.7 m edges: floor 0.5, 1.5 and 3 m beside (each at 0.5, 1.5 and 3 m in) and the wall corner x = y = 1 m within 2 in 255, and past the bend of two doors' reaches within 4. Criterion 3: an opening 170 in 255 apart in red warns, naming `opening #1`, both rooms, 170, red and 166; one 160 apart does not. Criterion 4: a travelling cage in the fade carries 0 (alpha 0 too) and is not cut.
- In the bake: steps `haze_cuts` (6) and `haze_colour` (8) in `PlaceBake.steps()`; the cuts re-bake light and `s` at the new vertices; the report gives the fades, the vertices added and the longest edge beside or above an opening; `bake_mesh.res` gains each corner's haze colour (`hazes`), compared across two bakes by `bake_process_test.gd`. The fixture court's shed takes the place's colour, so it has no fade.
- Checks (2026-12-13): `bash tests/run.sh` 2161 passed, 4 failed: the four spine suites' real-tree tests, all on one doc line of `src/render/render_bridge.gd` (277) that another builder was editing at the time; rerun after that builder's change, `bash tests/run.sh tests/integration/spine` 25 passed. `tests/support/selfcheck.sh` passed; `tools/ci/spine_check.sh .` exit 0; `tools/ci/part_id_check.sh` 0 refused. `tests/unit/places` 116 passed; `tests/integration/places` 10 passed.

**Built**: `src/world/haze_fade.gd` (`HazeFade`: `colour_at`, `room_colour`, `weight`), `tools/place/bake/haze_bake.gd` (`PlaceHazeBake`: `fades`, `cut`, `longest_beside`, `colour`, `warnings`). Changed: `BakeMesh` (`corner_haze`, `haze_vertices`), `BakeMeshData` (`hazes`), `BakeContext` and `PlaceBake.read_render_figures` (`haze_blend`, `haze_blend_side`, `haze_fade_edge` from `render_knobs.json`, each above 0 or the bake fails), `PlaceSunSplit` (`close_longest` and `refine` made public for the haze halving; behaviour unchanged).

**Deviation**: `HazeFade` is in `src/world/haze_fade.gd`, not `src/render/haze_fade.gd` (EPIC ruling 2): the brief for this run kept `src/render/` closed while another builder works there. Moving it is a file move; the class name stays.

- Lead ruling needed: move `HazeFade` to `src/render/haze_fade.gd` (EPIC ruling 2) once `src/render/` is free, or keep it in `src/world/` beside `room_at.gd`. Default: moved by the next builder with `src/render/` open.
- Lead ruling needed: luminance for "lighter" is `Color.get_luminance()` (0.2126, 0.7152, 0.0722 on the stored values). ADR-0002 says only "by luminance". Default: as built; period-rendering story 031 calls the same code, so the two cannot disagree.
- Lead ruling needed: a triangle is cut when its corners' box in (d, u, v) meets the reach, and the halving picks triangles by their middle (after the plane cuts each lies in one zone). The edges of a non-reached neighbour sharing a cut edge are split once too, so no T-junction is left. Default: as built.
- Lead ruling needed: the warning compares the two rooms' colours rounded to 255ths and fires above 166 (`PlaceHazeBake.DIFFERENCE_WARN`, ADR-0002 asks row 13; `HazeFormulas.COLOUR_DIFFERENCE`). Default: as built.

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-008-light-and-sun-share-in-vertices.md`
- Depends on: `production/epics/place-pipeline/story-009-rooms-openings-and-light-layers.md`
- Unlocks: `story-011-cells-written-and-packed.md`, `story-017-gate-court-baked-and-walked.md`, `story-037-painted-sky-and-per-place-haze.md`, `story-038-far-forms-layers-and-landmarks.md`

## Lead rulings (2026-12-14)

1. `HazeFade` stays in `src/world/haze_fade.gd`, beside `room_at.gd`. Both the bake and the render bridge read it. This replaces EPIC ruling 2's path `src/render/haze_fade.gd`. Period-rendering story 031 calls this class and does not make another.
2. "Lighter" is measured by `Color.get_luminance()` on the stored values. Story 031 calls the same code, so the two cannot disagree.
3. The cut and halving rules are accepted as built, including the single split of a neighbour's shared edge so that no T-junction is left.
4. The difference warning fires above 166, on colours rounded to 255ths (`PlaceHazeBake.DIFFERENCE_WARN`). Accepted.
5. Story 011 copies `BakeMesh.corner_haze` into `CUSTOM0.gba`, and must test that on a fixture whose rooms take different haze colours.
