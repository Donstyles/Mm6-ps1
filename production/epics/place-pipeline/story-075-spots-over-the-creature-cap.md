# Story 075: The bake reports every walkable spot from which more creature placements are candidates than the 24 Active slots, with the count and a mark on the map picture

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 4
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

A Still creature in plain view does not notice the party: the cap's honest cost. The game-designer asked that the level designer meet it on paper, not in play. For every eye sample the bake counts the placements that are candidates at once by Decision 6's three conditions, every gate open and each placement at home, using creature behaviour's pure `ActivityRules` so the bake and the game agree. A warning, never a failure.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` and `docs/architecture/adr-0020-layered-places-visibility-and-activity.md` stand in, with the owner's goals of 2026-12-14 quoted in `EPIC.md` ("Probably needs system to run smoothly to not draw every enemy above or below you").
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decision 6 ("Spots over the cap, reported")
**ADR Decision Summary**: ADR-0020 Decision 6: a candidate holds its sense distance (straight distance at most `sense_reach` plus `activity_margin`) and either its route (the party's piece within `route_reach_max` of path in its class's route graph) or its sight (its piece in the party's eye row, within the larger of `sense_reach` and the party's longest shot). Across a floor (`floor_gap` 2.5 m, the rule-6 line cut): footsteps never cross; a loud event crosses only by an open route within `hear_range` of path, at noise 1. The activity step runs first in `w2_creatures`, every `activity_interval` and on a piece, gate or wake change: a bounded reversed Dijkstra a class, candidates by a piece index, a fixed ranking (not quiet; route and sight, with sight candidates whose act reaches the party; route cost; distance; placement number), the tier cut with `demote_delay`.
**ADR Version**: ADR-0020 2026-12-14 (Accepted 2026-12-14)
**ADR status check**: Accepted, all (ADR-0020 accepted 2026-12-14 by the technical director on the owner's explicit confirmation; ADR-0001 accepted 2026-12-14). Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; every engine name ADR-0020 uses was found in the 4.7.2 class reference (its Engine Compatibility); check any other name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places; ADR-0020 Guidelines until the manifest carries them)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** a fixture where 30 placements are candidates from one eye sample, **WHEN** baked, **THEN** the report lists that spot with the count 30 and the map picture marks it; the bake still passes.
- [ ] **GIVEN** a spot with exactly 24 candidates, **THEN** no line is written.
- [ ] **GIVEN** a gated edge closed at rest, **THEN** the count treats it as open.

---

## Implementation Notes

- Each kind's `sense_reach` comes from the roster's profile data at the bake, as `ActivityRules` reads it at Boot.

---

## Out of Scope

- Changing the cap: ADR-0013's data; the level designer's answer to Open question 3.

---

## Files

- `tools/place/bake/cap_spots.gd`
- `tests/unit/places/place_cap_spots_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/place_cap_spots_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-015-snapping-manifest-and-report.md`
- Depends on: `production/epics/place-pipeline/story-021-room-visibility-table.md`
- Depends on: `production/epics/place-pipeline/story-069-route-graph-per-size-class.md`
- Depends on: `production/epics/creature-behaviour/story-101-activity-rules.md`
- Unlocks: none
