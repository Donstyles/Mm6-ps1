# Story 004: A layout scene's marks, lines and knobs are read by name, a missing one fails by name, and reading never changes the file

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

`PlaceMark`, `PlaceLine`, `PlaceKnob` and the `@tool` `PlaceLayoutRoot` in `assets/places/<place>/layout.tscn`, and `PlaceLayout`, the bake's only way in (ADR-0001 Decision 2 and Key Interfaces). The preview and buttons are story 016; this story is the data and the reader.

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

- [ ] **GIVEN** a layout with an anchor, a line, a placement, a note and two knobs, **WHEN** `PlaceLayout` loads it, **THEN** `anchor`, `line` (world-space points), `knob`, `mark_id`, `placements()` and `notes()` return them with kind, settings and note text.
- [ ] **GIVEN** a script asking for an anchor that is not there, an id from a mark with none, or a knob outside its min and max, **THEN** each fails naming the mark or knob.
- [ ] **GIVEN** the layout file, **WHEN** it is read, **THEN** its SHA-256 is the same before and after; a note kept in `editor_description` survives a pack of the scene.
- [ ] **GIVEN** a root with `show_preview` and baked cells present, **WHEN** the scene is packed, **THEN** the pack holds no preview node (preview nodes have no `owner`).

---

## Implementation Notes

- `snap` defaults on for placements, off for anchors and notes, set at creation.

---

## Out of Scope

- The preview's instancing and the buttons (story 016); Apply marks (story 019).

---

## Files

- `tools/place/layout/place_mark.gd, place_line.gd, place_knob.gd, place_layout_root.gd, place_layout.gd`
- `tests/unit/places/layout_test.gd, tests/fixtures/places/`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/unit/places/layout_test.gd, tests/fixtures/places/`, must exist and pass under `bash tests/run.sh`; a retained frame in `production/qa/evidence/` where a criterion says so (a parse check is not a run).

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-001-place-data-classes-round-trip.md`
- Unlocks: `story-007-the-bake-process.md`, `story-016-bake-commands-button-and-preview.md`, `story-017-gate-court-baked-and-walked.md`, `story-019-apply-marks-and-marking-mode.md`, `story-023-control-shapes-to-height-field.md`, `story-056-layout-generator-contract.md`
