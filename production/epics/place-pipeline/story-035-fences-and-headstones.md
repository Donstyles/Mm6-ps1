# Story 035: Post-and-rail fences (whole or broken) follow a line on the ground, and headstones lean and sink into it, all seeded and parameterised

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

`fence(line, broken)` sets posts every 2.4 m with a seeded lean of at most 4 degrees and rails between; `broken` removes rails and posts by seed, leaving at least one gap a metre wide per 12 m; `headstone(style)` has three shapes, leaning at most 12 degrees and sunk 0.15 m.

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

- [ ] **GIVEN** a fence line over uneven ground, **THEN** every post stands on the ground within 0.02 m and rails join post tops within 0.05 m.
- [ ] **GIVEN** `broken` 0.5, **THEN** gaps of at least 1.0 m exist, none over 4 m, and a whole fence has none.
- [ ] **GIVEN** a headstone, **THEN** its lean is at most 12 degrees, its base 0.15 m below the ground and its triangles within budget; built twice with one seed they are identical.

---

## Implementation Notes

- Fence height is a scale-giver (story 036's table).

---

## Out of Scope

- None.

---

## Files

- `tools/place/kit/fence.gd, headstone.gd`
- `tests/unit/places/kit_fence_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/kit_fence_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-024-terrain-mesh-cliffs-ground-kinds.md`
- Depends on: `production/epics/place-pipeline/story-031-vegetation-contract-and-budgets.md`
- Unlocks: `story-036-carts-wells-crates-and-shrines.md`, `story-064-look-vegetation-and-props.md`
