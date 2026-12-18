# Story 039: A place's worst view stays within 1,000 draw calls and 300,000 primitives, its held memory within 512 MB and its load within 5 s, and a place over them fails

> **Epic**: Place pipeline
> **Status**: Done
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-18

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

- [x] **GIVEN** a fixture over 1,000 draw calls or 300,000 primitives in some view, **THEN** the check fails naming the view's eye and the count; `gate_court` passes.
- [x] **GIVEN** far layers and landmarks in view, **THEN** they are counted and the figure is in the report.
- [x] **GIVEN** held memory over 512 MB or over 256 MB of textures (estimated), **THEN** the check fails naming the largest files.
- [x] **GIVEN** the harness load, **THEN** its time is reported and compared with 5 s as an advisory line.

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

**Status**: [x] Created and passing (4532 tests); table in `production/qa/evidence/place-pipeline-story-039-budgets/`

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-017-gate-court-baked-and-walked.md`
- Depends on: `production/epics/place-pipeline/story-031-vegetation-contract-and-budgets.md`
- Depends on: `production/epics/place-pipeline/story-038-far-forms-layers-and-landmarks.md`
- Unlocks: `story-058-hill-town-baked-and-walked.md`

## Lead rulings (2026-12-18, at start)

1. **One counter, not two.** `tests/picture/places/culling_same_picture.gd` (story 077) already draws every baked place from seeded eyes and judges the worst view's counts. The builder reads it first. The counting and the judging move to one shared script, `tools/place/check_budgets.gd` (class `PlaceBudgets`), which the culling check calls; nothing is measured twice and no second budget table appears. The budgets come from the existing ADR-0013 data file if one exists, else from a new `tools/place/data/place_budgets.json` (1,000 draw calls, 300,000 primitives, 512 MB held, 256 MB textures, 5 s load).
2. **The game's picture is what is counted.** The view is drawn the way the game draws it: cells through the culler, the sky and the far scene (`far.scn`: layers and landmark far forms) through the far picture. Criterion 2: the report line for a place gives the far scene's draw calls and primitives as their own figures, and a test shows the count rises when the far scene is present.
3. **Failing names the eye.** Over either count, the check fails naming the place, the eye's position and the count. Criterion 1's fixture is a small generated place or scene over 1,000 draw calls (many separate meshes) and one over 300,000 primitives; they are built in the test, never committed as baked output.
4. **Held memory is an estimate from files.** Held bytes: every file the manifest names (cells, collision, navigation, sky, far) by size on disk, plus each texture the cells' materials use at width times height times 4 times 4/3. Over 512 MB held or 256 MB of textures fails naming the three largest files. Pure function over a list of (path, bytes); unit tested without file I/O, with one integration test reading a real baked place.
5. **Load time is advisory.** The harness load of each place is timed and printed with "advisory: N s against 5 s". No test asserts on it.
6. **Report.** `culling_check.sh`'s output gains, per place: worst draw calls and primitives with the eye, far scene figures, held MB, texture MB, load seconds. The six places' figures go in the hand-back.
7. **Tests:** `tests/unit/places/place_budgets_test.gd` for the judging and the memory estimate; `tests/integration/places/place_budgets_test.gd` for the fixtures and a real place. `culling_check.sh` keeps its exit codes and its planted-miss mode.
8. **Evidence:** the check's printed table for the six places saved as `production/qa/evidence/place-pipeline-story-039-budgets/budgets-table.txt`. No frames; this story changes nothing the player sees.

## Lead rulings (2026-12-18, closing)

9. **Rulings 1 to 8 are met.** Worst views of the six places: 2 to 46 draw calls and 24,469 to 116,937 primitives against 1,000 and 300,000; held 1.9 to 9.4 MB against 512; textures at most 1.6 MB against 256. `terrain_proving`'s far scene adds 6 calls and 2,760 primitives.
10. **The headless tally is accepted.** The engine's counters read 0 without a display, so the headless suite counts with `PlaceBudgets.tally` and the picture run proves the same fixtures on the engine's counters. The judge is one; the two counts are held to the same fixtures.
11. **The mirrored far picture is accepted** for the culling pictures. The estimate counting the sky texture twice errs high and stands.
12. **Follow-ups:** the sun's shadow pass count (ADR-0013 Decision 5) once the check can draw with the bridge; a benchmark route of eyes per place in place of seeded eyes; load seconds on the reference machine.
13. **Done.** 4532 tests.
