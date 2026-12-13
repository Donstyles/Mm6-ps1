# Story 062: `sunken_temple`, a real temple dungeon with a lift, levers and a plate, is generated, built, baked and solved on foot

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 4
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

A real place (working name): a temple under a hill, two floors, a counterweight lift, a lever gate and a plate bridge, dark with baked torch light and glow cards (no engine light in a cell), haze colour per room.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0008: Scene management and area loading; ADR-0013: Performance budgets and the reference machine
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0008: A whole place loads behind Loading; chunks, probes and manifests read once at Boot; every RID in one ledger.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0008 2026-12-13; ADR-0013 2026-12-13
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** the layout and script, **THEN** the bake passes with at most 18 layers, the puzzle solver reports a solution and the budget check passes.
- [ ] **GIVEN** the baked place, **THEN** the solver's solution replayed through the runtime (story 054) reaches the sanctum and a `large` creature path exists between two halls.
- [ ] **GIVEN** the stacked floors, **THEN** the draw counts from the upper floor and from the lower floor are recorded for story 022.
- [ ] **GIVEN** frames of the nave and a torch-lit room, **THEN** they are retained in `production/qa/evidence/place-pipeline-story-062-sunken-temple/`.

---

## Implementation Notes

- None.

---

## Out of Scope

- None.

---

## Files

- `assets/places/sunken_temple/layout.tscn, ids.txt`
- `tools/places/sunken_temple/place.gd`
- `tests/integration/places/sunken_temple_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/sunken_temple_test.gd`, must exist and pass under `bash tests/run.sh`; a retained frame in `production/qa/evidence/` where a criterion says so (a parse check is not a run).

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-049-corner-and-base-darkening-baked.md`
- Depends on: `production/epics/place-pipeline/story-054-puzzle-state-drives-parts.md`
- Depends on: `production/epics/place-pipeline/story-061-dungeon-and-temple-room-graph-generator.md`
- Unlocks: `story-066-look-masonry-stairs-arches.md`, `story-067-look-buildings-bridges-gates.md`
