# Story 016: A check over a baked place lists every passage, riser, slope, platform, gap, arrival point and unnamed walkable face that breaks rule 25, and the list for the gate court is empty

> **Epic**: Party movement and the party view
> **Status**: Ready (starts when place-pipeline stories 013, 015 and 017 are Complete)
> **Layer**: Core (`src/gameplay/movement/` owns the measure; the check runs in `tools/place/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Rule 25 and AC-27: what the body asks of every place. The epic marked TR-movement-017 Blocked on ADR-0001; ADR-0001 was accepted on 2026-12-14, so the block is lifted. No other epic owns this check (searched 2026-12-14). It reads the bake's output (collision chunks with ground kinds, story 012; navigation per size class, story 013; the manifest's arrival points and parts, stories 014 and 015) and Movement's own knobs (story 001: `body_radius`, `step_height`, `max_slope`), and writes its findings into the bake's report. The figures it checks against come from Movement's data, never typed into the tool.

**GDD**: `design/gdd/party-movement-and-camera.md`, rule 25; AC-27.
**Requirement**: `TR-movement-017`, `TR-movement-022` (the lowest point and cannot-stand places in the area's data)
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made (bake steps, manifest, report; Decision 14 kinds; Decision 15 rule-25 navigation mesh); ADR-0010 (Decision 7 ground kinds); ADR-0020 (pieces; `floor_gap` 2.5 m)
**ADR Decision Summary**: A place is two committed sources baked into cells with chunked collision, ground kinds by face, navigation per size class, parts and a manifest with `fall_out_height` and arrival points; the bake fails or reports what it finds; baked output is never edited by hand.
**ADR Version**: ADR-0001 2026-12-12, accepted 2026-12-14; ADR-0010 2026-12-13; ADR-0020 2026-12-14
**ADR status check**: Accepted, all. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly and physics on the main thread (place-pipeline story 007); use the bake's own space for rays.

**Control Manifest Rules (Foundation, places; Core, Layered places)**:
- Required: baked output is build output in `assets/baked/`, never edited by hand. (ADR-0001 D1, D10)
- Forbidden: a bake-only file under `assets/data/`. (ADR-0001 amendment 2026-12-14 (b))

---

## Acceptance Criteria

- [ ] **GIVEN** a fixture place with one each of: a passage marked for the party 0.9 m wide, a doorway 1.9 m high, a riser of 0.45 m, a walked slope of 42 deg, a ridden platform 1.4 m wide, an unmarked gap of 3.0 m (and one of 4.0 m whose near side is a mover's edge), an arrival point on a moving part, and a walkable face with no ground kind, **WHEN** the check runs, **THEN** it lists each one once, naming the cell, the position and the rule broken; the same fixture with each fixed lists nothing. (AC-27)
- [ ] **GIVEN** a riser of exactly 0.40 m, a slope of exactly 40 deg, a platform of exactly 1.6 m and a gap of exactly 3.5 m, **THEN** none is listed; **GIVEN** `step_height` changed in Movement's data to 0.3, **THEN** the 0.40 m riser is listed (figures read from data).
- [ ] **GIVEN** the gate court baked (place-pipeline story 017), **WHEN** the check runs, **THEN** the list is empty, the manifest has a `fall_out_height` below every walkable face, and every walkable face has a kind. (AC-27's first run, on the first built place; the GDD named the combat room, which does not exist yet)

---

## Implementation Notes

- "Marked for the party" passages and ridden platforms come from the layout's marks (place-pipeline story 019, marks and marking mode). If no such mark exists when this story starts, check every opening between rooms and every part the manifest lists as carrying, and log a lead ruling needed.
- The check reports; whether it fails the bake is a level-design call. Default: it fails the bake, as AC-27 says "the list is empty".

---

## Files

- `tools/place/checks/world_measure_check.gd` (a bake step, added to the report)
- `tests/integration/places/place_world_measure_test.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Edge cases at each exact limit; a gap whose far side is more than `step_height` higher (not listed); deep water counted as a cannot-stand place, not a gap.

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/place_world_measure_test.gd`, passing under `bash tests/run.sh`.
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/party-movement-and-view/story-001-movement-knobs-checked-at-load.md`
- Other epics: `production/epics/place-pipeline/story-013-navigation-per-size-class.md` (In Progress), `story-015-snapping-manifest-and-report.md`, `story-017-gate-court-baked-and-walked.md`, `story-019-apply-marks-and-marking-mode.md`.
- Unlocks: story 017.
