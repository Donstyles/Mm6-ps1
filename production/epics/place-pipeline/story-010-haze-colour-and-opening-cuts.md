# Story 010: Every vertex's haze colour is `HazeFade.colour_at()`, triangles near openings are cut for it, and no edge beside an opening is longer than `haze_fade_edge`

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** a baked fixture with a lit room and a lighter room joined by an opening, **THEN** every vertex's `CUSTOM0.gba` equals `HazeFade.colour_at()` there.
- [ ] **GIVEN** the cuts, **THEN** no edge beside or above an opening within its fade is longer than `haze_fade_edge` (the render knob), and ADR-0002 Criterion 21 (d) passes on the bake's triangles.
- [ ] **GIVEN** two rooms whose colours differ by 170 in a channel, **THEN** the bake warns naming the opening.
- [ ] **GIVEN** a part with `travels = true`, **THEN** its vertices carry 0 in `CUSTOM0.gba`.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-008-light-and-sun-share-in-vertices.md`
- Depends on: `production/epics/place-pipeline/story-009-rooms-openings-and-light-layers.md`
- Unlocks: `story-011-cells-written-and-packed.md`, `story-017-gate-court-baked-and-walked.md`, `story-037-painted-sky-and-per-place-haze.md`, `story-038-far-forms-layers-and-landmarks.md`
