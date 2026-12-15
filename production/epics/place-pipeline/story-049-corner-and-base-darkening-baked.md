# Story 049: Light in the vertices is darker in inner corners and where things meet the ground, and open ground is unchanged

> **Epic**: Place pipeline
> **Status**: Done 2026-12-15
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-15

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

- [x] **GIVEN** an inner corner of two walls, **THEN** its vertices are darker than mid-wall by at least `cavity_min` (data) and a wall's foot is darker than 1 m up.
- [x] **GIVEN** open flat ground, **THEN** no vertex changes by more than 1/255, `s` is unchanged and `shadow_keep` is the same as without the term.
- [x] **GIVEN** the same sources twice, **THEN** identical; the report gives the term's time.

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

**Status**: [x] Created: place_cavity_test.gd (6 tests); full run 4,199 passed, 0 failed

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-008-light-and-sun-share-in-vertices.md`
- Depends on: `production/epics/place-pipeline/story-041-kit-contract-and-ashlar-walls.md`
- Unlocks: `story-062-sunken-temple-baked-and-walked.md`, `story-066-look-masonry-stairs-arches.md`

## Lead note (2026-12-14, from story 079)

- If this story darkens light after the bake's `shadow_tones` step, it must keep each corner's `sun_keep` (ADR-0001 Decision 6, revised 2026-12-14) consistent with the darkened light.

## Lead rulings (2026-12-15, at start)

1. **The term is built here and switched on per place.** `cavity_strength` is a knob in the light knobs data, which a place's script may override. Gate court's signed stills (story 018) must not move in this story, so gate court and proving_stack keep strength 0 until story 066. Story 066 turns it on, re-keeps the stills with a written reason, and has the art director sign the masonry in light.
2. The term's tests use their own fixtures at a strength above 0: an inner corner, a wall's foot, and open flat ground.
3. The bake report gives the term's time. The 60 s place budget (story 090 ruling 23) still holds for gate court.

## Lead rulings (2026-12-15, at close)

4. **How the term works.**
   - A fixed golden-angle spiral of `cavity_rays` (32) directions is cast from each sample on its normal's side, cosine-weighted.
   - A hit at distance t counts 1 - t/`cavity_reach`, and the light is multiplied by 1 - strength × closed.
   - Rays start lifted along the vertex's open side and are cast against the light's own triangle mesh.
   - At strength 0 the step casts nothing.
   - A place script overrides the strength with `builder.set_cavity_strength(x)`.
5. **`cavity_min` is measured at strength 1**, as the extra share of light an inner corner loses compared with mid-wall. At strength 1 the fixture's corners keep 0.50 to 0.56 of their light, mid-wall keeps all of it, and a wall's foot keeps 0.53.
6. **The term darkens the sun part as well as the sky.** Story 066 decides by eye whether a sunlit corner should darken; keeping it to the sky is a two-line change.
7. **Cost.** At strength 0.6 the step takes 4.5 s on gate court, bringing its steps to 37.5 s (62.6 percent of the 60 s place budget). Story 066 takes this into account.
8. The four cavity knobs are optional in the light knobs reader and default to off, so hand-written knob rows in older tests stay valid.
