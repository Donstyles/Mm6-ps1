# Story 015: Marks are set on the ground by a stated rule, the manifest is written, and the report lists moved marks, notes, ids, retired ids and the map

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Decision 3's snapping (ray down from 0.25 m above, 3 m reach, first up-facing surface, report over 0.25 m), Decision 7's manifest and report, the placement checks (more than `creatures_awake_max` fails; `leash_range` over one cell warns) and the map picture from straight above with a lettered grid.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0013: Performance budgets and the reference machine
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0013: Counts block now (1,000 draw calls, 300,000 primitives, 512 MB held place, 5 s load); times are proposals until the benchmark runs.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0013 2026-12-13
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** a placement 1.5 m above a floor with `snap` on, **THEN** it is set on the floor and the report names it; with `snap` off it stays; a mark sunk 0.1 m into a deck is set on the deck's top; nothing within 3 m fails naming the mark; the layout's bytes are unchanged.
- [ ] **GIVEN** a baked fixture, **THEN** `manifest.res` holds snapped placements, `fall_out_height`, `ids_present`, `id_list`, source hashes and every field of ADR-0001's table, and the report lists moved marks, notes, ids, retired ids, triangles before and after cuts, per-cell size and time.
- [ ] **GIVEN** 25 creature placements, **THEN** the bake fails; a `leash_range` over one `cell_size` warns.
- [ ] **GIVEN** the map, **THEN** it is a PNG with a lettered grid, the marks drawn at their pixel positions (tested), and the place's benchmark route drawn or a warning that none exists.

---

## Implementation Notes

- The bake never writes a layout.

---

## Out of Scope

- Barring and rank 4 or 5 sight checks need the roster's data: Creature roster's stories.

---

## Files

- `tools/place/bake/snap.gd, manifest_writer.gd, map_picture.gd`
- `tests/integration/places/place_manifest_report_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/place_manifest_report_test.gd`, must exist and pass under `bash tests/run.sh`; a retained frame in `production/qa/evidence/` where a criterion says so (a parse check is not a run).

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-007-the-bake-process.md`
- Depends on: `production/epics/place-pipeline/story-012-collision-chunks-kinds-probes-bound.md`
- Depends on: `production/epics/place-pipeline/story-013-navigation-per-size-class.md`
- Depends on: `production/epics/place-pipeline/story-014-parts-moving-and-baked.md`
- Depends on: `production/epics/place-pipeline/story-005-ids-list-and-part-id-check.md`
- Unlocks: `story-016-bake-commands-button-and-preview.md`, `story-017-gate-court-baked-and-walked.md`, `story-019-apply-marks-and-marking-mode.md`, `story-031-vegetation-contract-and-budgets.md`, `story-037-painted-sky-and-per-place-haze.md`, `story-038-far-forms-layers-and-landmarks.md`, `story-051-plates-levers-counterweights.md`
