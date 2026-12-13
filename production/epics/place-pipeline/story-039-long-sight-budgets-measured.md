# Story 039: A place's worst view stays within 1,000 draw calls and 300,000 primitives, its held memory within 512 MB and its load within 5 s, and a place over them fails

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

ADR-0013 Decisions 5, 6 and 12: counts need no card. `tools/place/check_budgets.gd` draws the place from each eye of its benchmark route on the software renderer, reads the engine's draw call and primitive counters and the shadow pass count, and estimates held memory from file sizes and texture sizes. Load time is read from the loading task in World structure's harness (advisory until the benchmark runs).

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0013: Performance budgets and the reference machine; ADR-0001: How places are made
**ADR Decision Summary**: ADR-0013: Counts block now (1,000 draw calls, 300,000 primitives, 512 MB held place, 5 s load); times are proposals until the benchmark runs. ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list.
**ADR Version**: ADR-0013 2026-12-13; ADR-0001 2026-12-12; accepted 2026-12-14
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** a fixture over 1,000 draw calls or 300,000 primitives in some view, **THEN** the check fails naming the view's eye and the count; `gate_court` passes.
- [ ] **GIVEN** far layers and landmarks in view, **THEN** they are counted and the figure is in the report.
- [ ] **GIVEN** held memory over 512 MB or over 256 MB of textures (estimated), **THEN** the check fails naming the largest files.
- [ ] **GIVEN** the harness load, **THEN** its time is reported and compared with 5 s as an advisory line.

---

## Implementation Notes

- Per-system times stay proposals until the benchmark runs on the reference class (ADR-0013 Decision 3); counts block.

---

## Out of Scope

- None.

---

## Files

- `tools/place/check_budgets.gd`
- `tests/integration/places/place_budgets_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/place_budgets_test.gd`, must exist and pass under `bash tests/run.sh`; a retained frame in `production/qa/evidence/` where a criterion says so (a parse check is not a run).

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-017-gate-court-baked-and-walked.md`
- Depends on: `production/epics/place-pipeline/story-031-vegetation-contract-and-budgets.md`
- Depends on: `production/epics/place-pipeline/story-038-far-forms-layers-and-landmarks.md`
- Unlocks: `story-058-hill-town-baked-and-walked.md`
