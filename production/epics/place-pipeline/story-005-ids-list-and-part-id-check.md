# Story 005: `ids.txt` is checked for Decision 9's eight faults, a new placement id is made by rule, and a `part(` call with a built id fails CI

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Ids are written once and kept by a list (ADR-0001 Decision 9). Saves depend on them (ADR-0003, Proposed: nothing here waits on it, the ids are this record's).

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

- [ ] **GIVEN** a fixture for each fault (a mark that must carry an id has none; two marks or parts share an id; an id not in the list; a retired id in use; a kind that differs; a live id with neither mark nor part; an id not starting with `<place>/`; an id containing `#`), **WHEN** the check runs, **THEN** each fixture fails naming the mark or id, and the clean fixture passes.
- [ ] **GIVEN** place `gate_court`, kind `shrine`, note "Old Well, North!" and `ids.txt` holding `gate_court/shrine/old_well_north` live, **WHEN** `new_placement_id` is called, **THEN** it gives `gate_court/shrine/old_well_north_2`; an empty note gives `.../thing`; a place name with `/`, `#` or equal to `game` is refused.
- [ ] **GIVEN** `part("gorge/lift/east", ...)` and `part(layout.mark_id(&"east_lift") + "/cage", ...)`, **THEN** the scan passes; a variable, a `%` format and a `str()` call in that position fail, naming file and line.

---

## Implementation Notes

- The scan reads text of `tools/places/**/*.gd`; a shell wrapper `tools/ci/part_id_check.sh` calls it, as the other CI checks do.

---

## Out of Scope

- The format step that rewrites ids on a rename (ADR-0003).

---

## Files

- `tools/place/ids/ids_list.gd, part_id_scan.gd`
- `tools/ci/part_id_check.sh`
- `tests/unit/places/place_ids_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/place_ids_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-001-place-data-classes-round-trip.md`
- Unlocks: `story-007-the-bake-process.md`, `story-015-snapping-manifest-and-report.md`, `story-017-gate-court-baked-and-walked.md`, `story-019-apply-marks-and-marking-mode.md`, `story-056-layout-generator-contract.md`
