# Story 016: `bake_all.gd` bakes every place one process each and kills a stuck one, and the layout root's button bakes and reloads a preview that is never saved

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Decision 4's first way in. `bake_all.gd` starts a process per place with `OS.create_process` and stops it with `OS.kill` past its limit (a failed headless script keeps running); the **Bake this place** `@export_tool_button` runs the same process and reloads the preview. Nothing the owner runs needs bash.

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

- [ ] **GIVEN** two fixture places, one that sleeps past the limit, **WHEN** `bake_all.gd` runs, **THEN** the good place is baked, the stuck process is killed, and the run exits nonzero naming it.
- [ ] **GIVEN** a `PlaceLayoutRoot` in a tree, **WHEN** its bake callable runs, **THEN** a bake process is started, and when it ends the baked cells are instanced under the root with no `owner`; packing the layout holds none.
- [ ] **GIVEN** the owner's loop (open layout, see preview, move a landmark, Bake this place, see it in the next run), **THEN** it is run on the owner's machine and written in `production/qa/evidence/place-pipeline-story-016-owners-loop/owner-loop.md`.

---

## Implementation Notes

- The editor cannot be driven by the agents: the owner's loop line stays open until the owner has run it; the story's automated half passes without it.

---

## Out of Scope

- Apply marks (019).

---

## Files

- `tools/bake_all.gd`
- `tools/place/layout/place_layout_root.gd`
- `tests/integration/places/place_bake_commands_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/place_bake_commands_test.gd`, must exist and pass under `bash tests/run.sh`; a retained frame in `production/qa/evidence/` where a criterion says so (a parse check is not a run).

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-004-layout-nodes-and-reader.md`
- Depends on: `production/epics/place-pipeline/story-007-the-bake-process.md`
- Depends on: `production/epics/place-pipeline/story-015-snapping-manifest-and-report.md`
- Unlocks: `story-017-gate-court-baked-and-walked.md`, `story-019-apply-marks-and-marking-mode.md`
