# Story 049: Light in the vertices is darker in inner corners and where things meet the ground, and open ground is unchanged

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

The concept's soft baked light 'darkest in recesses and where things meet the ground'. A cavity term from short rays (at most 1.5 m, `cavity_reach`) from each vertex multiplied into the baked light with `cavity_strength` (a knob), in `tools/place/bake/cavity.gd`, after story 008's light and before the splits for `s`.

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

- [ ] **GIVEN** an inner corner of two walls, **THEN** its vertices are darker than mid-wall by at least `cavity_min` (data) and a wall's foot is darker than 1 m up.
- [ ] **GIVEN** open flat ground, **THEN** no vertex changes by more than 1/255, `s` is unchanged and `shadow_keep` is the same as without the term.
- [ ] **GIVEN** the same sources twice, **THEN** identical; the report gives the term's time.

---

## Implementation Notes

- None.

---

## Out of Scope

- None.

---

## Files

- `tools/place/bake/cavity.gd`
- `tests/unit/places/place_cavity_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/place_cavity_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-008-light-and-sun-share-in-vertices.md`
- Depends on: `production/epics/place-pipeline/story-041-kit-contract-and-ashlar-walls.md`
- Unlocks: `story-062-sunken-temple-baked-and-walked.md`, `story-066-look-masonry-stairs-arches.md`

## Lead note (2026-12-14, from story 079)

- If this story darkens light after the bake's `shadow_tones` step, it must keep each corner's `sun_keep` (ADR-0001 Decision 6, revised 2026-12-14) consistent with the darkened light.
