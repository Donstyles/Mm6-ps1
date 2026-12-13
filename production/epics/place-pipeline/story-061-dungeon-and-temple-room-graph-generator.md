# Story 061: Dungeon and temple room graphs are generated with loops, stacked floors and puzzle templates, within the 18 light layers

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: L
> **Milestone**: 4
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

`generate_dungeon(seed, params)` and `generate_temple(seed, params)`: rooms as boxes (hall, shrine, cell, crypt) joined by corridors and stairs, loops, floors stacked with story 020 joins; the temple is axial (nave, side chapels, a sanctum). Puzzle templates: a lever opening a gate, a plate holding a bridge, a counterweight lift. Room positions are chosen so story 009's layer colouring needs at most 18.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0010: Engine holds only static bodies; parts moved by `PartMover`; ground kinds by face; one nav map per size class.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0010 2026-12-13
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** a seed, **THEN** the graph is connected, has at least one loop per 8 rooms, room boxes overlap by no more than `room_overlap_warn` and the layers needed are at most 18.
- [ ] **GIVEN** each puzzle template placed, **THEN** story 053's check passes.
- [ ] **GIVEN** a temple, **THEN** its nave is symmetric about its axis within 0.1 m and the sanctum is the farthest room by path.
- [ ] **GIVEN** the same seed, **THEN** identical marks.

---

## Implementation Notes

- None.

---

## Out of Scope

- None.

---

## Files

- `tools/place/generate/dungeon.gd, temple.gd`
- `tests/unit/places/generate_dungeon_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/generate_dungeon_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-009-rooms-openings-and-light-layers.md`
- Depends on: `production/epics/place-pipeline/story-020-layers-folds-and-joins.md`
- Depends on: `production/epics/place-pipeline/story-053-puzzle-solvable-and-never-stuck.md`
- Depends on: `production/epics/place-pipeline/story-056-layout-generator-contract.md`
- Depends on: `production/epics/place-pipeline/story-044-towers-keeps-ramparts.md`
- Unlocks: `story-062-sunken-temple-baked-and-walked.md`
