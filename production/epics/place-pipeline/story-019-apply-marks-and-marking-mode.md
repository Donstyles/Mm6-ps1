# Story 019: The game's marking mode records marks with notes and pictures, and Apply marks writes them into the open layout with a new id each

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: UI
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Decision 4's second way in. Every non-release build has a marking mode: free flight, a line saying place, map square and nearest anchor, a key that marks the looked-at spot with a typed note and a picture, a key that puts a thing of a chosen kind there. Marks go to a file and the clipboard. **Apply marks** writes them into the open layout through the editor (no second writer); `tools/apply_marks.gd` does it from a terminal with the layout closed.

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

- [ ] **GIVEN** the marking mode in `gate_court`, **THEN** the line shows place, map square and nearest anchor, a marked spot is written to the marks file and the clipboard with its note and picture, and the screen is retained in `production/qa/evidence/place-pipeline-story-019-marking-mode/`.
- [ ] **GIVEN** a marks file with a placement note "Old well" of kind `shrine`, **WHEN** Apply marks runs, **THEN** the layout gains a mark with id `gate_court/shrine/old_well` (`_2` if taken, live or retired), `ids.txt` lists it `live` with its kind, the id is printed, and nothing else in the layout changes (diff of the two scenes).
- [ ] **GIVEN** a release feature tag, **THEN** the marking mode is absent.

---

## Implementation Notes

- Flight and the interface line use the Input and interface-kit epics' stories; this story names them when written.

---

## Out of Scope

- The gridded map (story 015).

---

## Files

- `src/world/marking/ (non-release)`
- `tools/apply_marks.gd`
- `tests/integration/places/apply_marks_test.gd`
- `production/qa/evidence/place-pipeline-story-019-marking-mode/`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: UI
**Required evidence**: a retained screenshot of each screen touched in `production/qa/evidence/`, and `tests/integration/places/apply_marks_test.gd` passing under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-004-layout-nodes-and-reader.md`
- Depends on: `production/epics/place-pipeline/story-005-ids-list-and-part-id-check.md`
- Depends on: `production/epics/place-pipeline/story-015-snapping-manifest-and-report.md`
- Depends on: `production/epics/place-pipeline/story-016-bake-commands-button-and-preview.md`
- Depends on: `production/epics/place-pipeline/story-017-gate-court-baked-and-walked.md`
- Unlocks: `story-056-layout-generator-contract.md`
