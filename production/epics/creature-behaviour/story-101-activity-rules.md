# Story 101: `ActivityRules` decides, over plain arrays, which creatures are quiet, which are candidates, how they rank and which tier each takes, the same on every run

> **Epic**: Creature behaviour
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/creatures/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

The owner: "Probably needs system to run smoothly to not draw every enemy above or below you." ADR-0020 answers with three tiers and one ranking. Every rule is a pure static function in `activity_rules.gd` over plain arrays (ADR-0018's rule form), so the game, the bake's report of spots over the cap (place pipeline story 075) and the tests share it. The knobs are the sealed `ActivityKnobs`.

**GDD**: design/gdd/creature-behaviour.md (rules 3, 4, 10, 11, 13, 16, 17, 23, 38, 40). **GDD amendment owed**: ADR-0020's Status lists rules 3, 6, 7, 11, 40 and formula 1 for the game-designer to amend (Active creatures think; across a floor); the GDD does not yet carry them. ADR-0020 is Accepted and governs; the game-designer's reading agreed to every rule this story builds.
**Requirement**: TR-behaviour-020 (how many creatures may be awake in a place), TR-behaviour-003 (no chance; ties)
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decisions 5 (the quiet rule, the tiers) and 6 (the candidate test, the ranking, the tier cut), Decision 11 (`ActivityKnobs`); ADR-0018 (rules as pure functions)
**ADR Decision Summary**: ADR-0020 Decision 5: every placed creature is in exactly one tier: Active (everything; at most `creatures_active_max` 24 chosen, up to `creatures_active_ceiling` 32 by harm or a cry), Still (a registry body and a posed figure, no time, think, move, probe or path; at most `creatures_still_max` 24), Dormant (nothing; record kept). Only a quiet creature (Unaware, hand Free, on the ground, not in the path queue, no running-clock mark) may leave Active. ADR-0020 Decision 6: a candidate holds its sense distance (straight distance at most `sense_reach` plus `activity_margin`) and either its route (the party's piece within `route_reach_max` of path in its class's route graph) or its sight (its piece in the party's eye row, within the larger of `sense_reach` and the party's longest shot). Across a floor (`floor_gap` 2.5 m, the rule-6 line cut): footsteps never cross; a loud event crosses only by an open route within `hear_range` of path, at noise 1. The activity step runs first in `w2_creatures`, every `activity_interval` and on a piece, gate or wake change: a bounded reversed Dijkstra a class, candidates by a piece index, a fixed ranking (not quiet; route and sight, with sight candidates whose act reaches the party; route cost; distance; placement number), the tier cut with `demote_delay`. ADR-0020 Decision 11: `VisibilityKnobs` in `assets/data/world/world_visibility_knobs.json` and `ActivityKnobs` in `assets/data/creatures/creature_activity_knobs.json` (`activity_interval` 0.25, 0.1 to 1.0 and at least `max_world_step`; `activity_margin` 8.0; `route_reach_max` 150, 50 to 400; `demote_delay` 2.0; `floor_gap` 2.5); fixed in code: the ranking's order, the quiet rule, the bake's spiral, that parts never occlude, that sound is never culled.
**ADR Version**: ADR-0020 2026-12-14 (Accepted 2026-12-14); ADR-0010 amended 2026-12-14; ADR-0018 amended 2026-12-14; ADR-0013 amended 2026-12-14
**ADR status check**: Accepted, all (ADR-0020 accepted 2026-12-14 on the owner's explicit confirmation; ADR-0010, ADR-0013 and ADR-0018 amended the same day). Ready; the GDD amendment is owed (see GDD).

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Plain GDScript over packed arrays; no engine API past `RefCounted` and the world clock. Check any engine name against `docs/engine-reference/godot/`.

**Control Manifest Rules (Feature, Creatures and the roster (ADR-0018, ADR-0010); ADR-0020 Guidelines until the manifest carries them)**:
- Required: a creature that is not quiet is never demoted; a Still or Dormant creature never counts time, thinks, moves, probes or asks for a path. (ADR-0020 Guidelines)
- Required: no chance; ties fall by nearness, then placement number. (ADR-0010, creature-behaviour rule 4)
- Required: every knob is JSON under `assets/data/<slug>/`, read once at Boot against a schema into a sealed record. (ADR-0007)

---

## Acceptance Criteria

- [ ] **GIVEN** the quiet test, **THEN** a creature is quiet only when its mind is Unaware, its hand Free, it is on the ground, not in the path queue and carries no mark with a running clock; each of the five broken alone makes it not quiet.
- [ ] **GIVEN** the candidate test, **THEN** a creature is a candidate only when its straight distance is at most `sense_reach + activity_margin` and either its route cost is at most `route_reach_max` or its piece is in the party's eye row and its distance is within the larger of `sense_reach` and the party's longest `shot_range`.
- [ ] **GIVEN** a fixture of 40 candidates fed in any order, **THEN** the ranking (not quiet first; then route and sight, with sight candidates whose act reaches the party ranked with them; then route cost; then straight distance; then placement number) and the tiers are the same on every run (ADR-0020 Validation 7).
- [ ] **GIVEN** the tier cut, **THEN** the first `creatures_active_max` (24) are Active, the next `creatures_still_max` (24) Still and the rest Dormant; **AND** a Hunting, Returning, Fleeing, Telling, falling or marked creature keeps its tier however its rank falls; a quiet one ranked below its tier moves down after `demote_delay` (2.0 s) and not at 1.9 s (Validation 6).
- [ ] **GIVEN** `creature_activity_knobs.json`, **THEN** each knob is read into `ActivityKnobs` with its range (`activity_interval` 0.1 to 1.0 and at least `max_world_step`; `route_reach_max` 50 to 400), a bad value handled as ADR-0007 says; **AND** each kind's `sense_reach` is the largest of its sight range, `hear_reach`, nearness range and `cry_range`, worked out once at data read.

---

## Implementation Notes

- The ranking's order and the quiet rule are fixed in code (ADR-0020 Decision 11), not knobs.
- `floor_gap` sits in `ActivityKnobs` until the GDD amendment moves it to Creature behaviour's data.

---

## Out of Scope

- The step that applies the tiers: story 102.

---

## Files

- `src/gameplay/creatures/activity_rules.gd`
- `src/gameplay/creatures/activity_knobs.gd`
- `assets/data/creatures/creature_activity_knobs.json`
- `tests/unit/creatures/activity_rules_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/creatures/activity_rules_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: the data-and-text epic's `DataCatalog` and schema stories; the creature roster's profile rows (sight range, `hear_reach`, nearness range, `cry_range`)
- Unlocks: `story-102-creature-activity-step-and-tiers.md`; place pipeline story 075
