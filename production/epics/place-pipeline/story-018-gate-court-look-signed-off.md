# Story 018: `gate_court` reads as baked light and haze in vertices on the project's shaders, and the art-director signs its stills

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Visual/Feel
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Stills of the first real place at five eye positions (arrival, the gate from inside, the court from the stair's top, the walkway, a doorway with haze fading), 960 by 540, as the period-rendering stories keep them. The sun stands at least 20 degrees off the main path (period-rendering story 016 ruling 2).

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

- [ ] **GIVEN** the five stills, **THEN** each is retained and `art-director` signs `evidence.md`: baked shade is darkest in recesses and where things meet the ground, no hard-edged designed shadow, joints and tops are not dead straight, the doorway fades into its neighbour's haze without a step.
- [ ] **GIVEN** a figure-sized caster on the court, **THEN** its shadow falls on the baked ground and its dark side takes the shadow tone, never black.

---

## Implementation Notes

- A failed sign-off names the kit story to fix; this story stays In Review.

---

## Out of Scope

- None.

---

## Files

- `tests/picture/places_gate_court_picture.gd`
- `production/qa/evidence/place-pipeline-story-018-gate-court-look/`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: retained stills in `production/qa/evidence/place-pipeline-story-018-gate-court-look/` with `art-director`'s sign-off in its `evidence.md`; the picture test passing under `bash tests/picture/run_picture.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-017-gate-court-baked-and-walked.md`
- Unlocks: none (a later epic's stories use it)
