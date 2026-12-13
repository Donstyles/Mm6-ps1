# Story 052: A place script declares a puzzle's elements, states, rules and goal, and the manifest carries it

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 4
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: Not started (set by /dev-story)

## Context

`builder.puzzle(id)` with `.element(id)`, `.state(var, values)`, `.rule(when, then)` and `.goal(conditions)`; saved as `PlaceManifest.puzzles: Array[PuzzleInfo]` (the puzzle's own id, element ids, finite states, rules over trigger events and pose effects). The puzzle's `id` is a placed id `<place_name>/puzzle/<name>`, listed in `ids.txt` with kind `puzzle` and counted present, because its variables are kept state (ADR-0001 amendment 2026-12-14 (c); ADR-0003 Decision 4, ask 11).

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made (amendments 2026-12-14 (b) and (c)); ADR-0003: What a save can identify (Decision 4)
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; amendment (c) 2026-12-14. ADR-0003 accepted 2026-12-14
**ADR status check**: Accepted, all (ADR-0001 and ADR-0003 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Required: a puzzle declaration takes a listed placed id of kind `puzzle`, in a form the part id check accepts; `tools/ci/part_id_check.sh` checks `puzzle(` as it checks `part(`. (ADR-0001 amendment 2026-12-14 (c); ADR-0003 D4)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** a puzzle naming an element id that is not a mark or part of the place, a rule effect with no such pose, or a state value outside its list, **THEN** the bake fails naming the puzzle and the id.
- [ ] **GIVEN** a valid puzzle, **THEN** it round-trips through the manifest unchanged and its encoding is the same on every bake.
- [ ] **GIVEN** every `PuzzleInfo`, **THEN** element ids are written in the forms the id check accepts.
- [ ] **GIVEN** `builder.puzzle(id)`, **THEN** `id` is a placed id `<place_name>/puzzle/<name>` of kind `puzzle`, listed `live` in `ids.txt`, counted present by the bake with its kind and carried as `PuzzleInfo.id`; a puzzle id missing from the list, retired, listed with another kind, shared with a mark or part, outside its place or containing `#` fails the bake naming it (ADR-0001 Decision 9).
- [ ] **GIVEN** a place script whose `puzzle(` first argument is a variable, a `%` format or a `str()` call, **THEN** `tools/ci/part_id_check.sh` refuses it as file:line, as it refuses such a `part(`; a literal or `layout.mark_id(&"...") + "/..."` passes.

---

## Implementation Notes

- The puzzle's runtime state is not saved here (story 055).

---

## Out of Scope

- None.

---

## Files

- `tools/place/builder/puzzle.gd`
- `src/world/place_data/puzzle_info.gd`
- `tools/place/ids/part_id_scan.gd` (the `puzzle(` check)
- `tests/unit/places/place_puzzle_decl_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/place_puzzle_decl_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-001-place-data-classes-round-trip.md`
- Depends on: `production/epics/place-pipeline/story-014-parts-moving-and-baked.md`
- Depends on: `production/epics/place-pipeline/story-051-plates-levers-counterweights.md`
- Unlocks: `story-053-puzzle-solvable-and-never-stuck.md`, `story-054-puzzle-state-drives-parts.md`
