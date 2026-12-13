# Story 067: Towers, keeps, ramparts, houses, stone and rope bridges and lattice gates read as the owner's references, and the art-director signs their stills

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Visual/Feel
> **Estimate**: M
> **Milestone**: 4
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

A tower and keep against the sky; a rampart walk with crenellations; houses at three sizes in a street; a long high stone bridge and a rope bridge; a lattice gate seen from the near and the far side; a drawbridge.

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

- [ ] **GIVEN** the stills, **THEN** `art-director` signs: each landmark has its own top profile, gates are lattices at least half open with the ring visible from both sides, and bridges read at scale from far and near.

---

## Implementation Notes

- Pieces not yet standing in a real place are added to one as dressing by marks the owner can move; the look test uses a figure-sized caster whose dark side takes the shadow tone, never black.

---

## Out of Scope

- None.

---

## Files

- `tests/picture/places_buildings_picture.gd`
- `production/qa/evidence/place-pipeline-story-067-look-buildings/`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: retained stills in `production/qa/evidence/place-pipeline-story-067-look-buildings/` with `art-director`'s sign-off in its `evidence.md`; the picture test passing under `bash tests/picture/run_picture.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-058-hill-town-baked-and-walked.md`
- Depends on: `production/epics/place-pipeline/story-060-high-burg-baked-and-walked.md`
- Depends on: `production/epics/place-pipeline/story-062-sunken-temple-baked-and-walked.md`
- Depends on: `production/epics/place-pipeline/story-044-towers-keeps-ramparts.md`
- Depends on: `production/epics/place-pipeline/story-045-bridges-on-piers-and-rope-bridges.md`
- Depends on: `production/epics/place-pipeline/story-046-gates-portcullis-drawbridge-geometry.md`
- Depends on: `production/epics/place-pipeline/story-047-roofs-and-houses-three-sizes.md`
- Unlocks: none (a later epic's stories use it)
