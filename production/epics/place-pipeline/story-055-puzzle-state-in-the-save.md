# Story 055: A puzzle's state is saved and restored, and a re-baked place keeps the party's solved shortcuts

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 4
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Puzzle variables and part poses are world-state records keyed by the placement and part ids (ADR-0001 Decision 9). A load restores poses before the arrival; a re-bake that keeps ids keeps the state.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0003: What a save can identify; ADR-0001: How places are made
**ADR Decision Summary**: ADR-0003: Ids written in layouts and kept by lists; what a save records and how it survives a re-bake. ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list.
**ADR Version**: ADR-0003 2026-12-14 (Accepted); ADR-0001 2026-12-12; accepted 2026-12-14
**ADR status check**: Accepted, all (ADR-0003 accepted 2026-12-14 under the owner's standing approval; ask 11, a puzzle's id, met by ADR-0001 amendment (c)). Ready after story 052.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** a solved gate and a thrown lever, **WHEN** saved and loaded, **THEN** the gate is open and the lever thrown before the first frame.
- [ ] **GIVEN** a re-bake after a mark moved, **THEN** the same ids and the same state; a retired element's state is set aside, not applied.

---

## Implementation Notes

- None.

---

## Out of Scope

- None.

---

## Files

- `src/gameplay/mechanisms/puzzle_records.gd`
- `tests/integration/places/puzzle_save_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/puzzle_save_test.gd`, must exist and pass under `bash tests/run.sh`; a retained frame in `production/qa/evidence/` where a criterion says so (a parse check is not a run).

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-054-puzzle-state-drives-parts.md`
- Unlocks: none (a later epic's stories use it)
