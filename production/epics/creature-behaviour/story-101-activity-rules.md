# Story 101: `ActivityRules` decides, over plain arrays, which creatures are quiet, which are candidates, how they rank and which tier each takes, the same on every run

> **Epic**: Creature behaviour
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/creatures/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-13 (built by the ai-programmer; tests pass)

## Context

The owner: "Probably needs system to run smoothly to not draw every enemy above or below you." ADR-0020 answers with three tiers and one ranking. Every rule is a pure static function in `activity_rules.gd` over plain arrays (ADR-0018's rule form), so the game, the bake's report of spots over the cap (place pipeline story 075) and the tests share it. The knobs are the sealed `ActivityKnobs`.

**GDD**: design/gdd/creature-behaviour.md (rules 3, 4, 10, 11, 13, 16, 17, 23, 38, 40). **GDD amended 2026-12-14** (commit ad6edbc): rules 3, 6, 7, 11, 40, formula 1, `floor_gap` and AC-90 to AC-96 now carry ADR-0020 (Active creatures think; across a floor). ADR-0020 is Accepted and governs.
**Requirement**: TR-behaviour-020 (how many creatures may be awake in a place), TR-behaviour-003 (no chance; ties)
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decisions 5 (the quiet rule, the tiers) and 6 (the candidate test, the ranking, the tier cut), Decision 11 (`ActivityKnobs`); ADR-0018 (rules as pure functions)
**ADR Decision Summary**: ADR-0020 Decision 5: every placed creature is in exactly one tier: Active (everything; at most `creatures_active_max` 24 chosen, up to `creatures_active_ceiling` 32 by harm or a cry), Still (a registry body and a posed figure, no time, think, move, probe or path; at most `creatures_still_max` 24), Dormant (nothing; record kept). Only a quiet creature (Unaware, hand Free, on the ground, not in the path queue, no running-clock mark) may leave Active. ADR-0020 Decision 6: a candidate holds its sense distance (straight distance at most `sense_reach` plus `activity_margin`) and either its route (the party's piece within `route_reach_max` of path in its class's route graph) or its sight (its piece in the party's eye row, within the larger of `sense_reach` and the party's longest shot). Across a floor (`floor_gap` 2.5 m, the rule-6 line cut): footsteps never cross; a loud event crosses only by an open route within `hear_range` of path, at noise 1. The activity step runs first in `w2_creatures`, every `activity_interval` and on a piece, gate or wake change: a bounded reversed Dijkstra a class, candidates by a piece index, a fixed ranking (not quiet; route and sight, with sight candidates whose act reaches the party; route cost; distance; placement number), the tier cut with `demote_delay`. ADR-0020 Decision 11: `VisibilityKnobs` in `assets/data/world/world_visibility_knobs.json` and `ActivityKnobs` in `assets/data/creatures/creature_activity_knobs.json` (`activity_interval` 0.25, 0.1 to 1.0 and at least `max_world_step`; `activity_margin` 8.0; `route_reach_max` 150, 50 to 400; `demote_delay` 2.0; `floor_gap` 2.5); fixed in code: the ranking's order, the quiet rule, the bake's spiral, that parts never occlude, that sound is never culled.
**ADR Version**: ADR-0020 2026-12-14 (Accepted 2026-12-14); ADR-0010 amended 2026-12-14; ADR-0018 amended 2026-12-14; ADR-0013 amended 2026-12-14
**ADR status check**: Accepted, all (ADR-0020 accepted 2026-12-14 on the owner's explicit confirmation; ADR-0010, ADR-0013 and ADR-0018 amended the same day). Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Plain GDScript over packed arrays; no engine API past `RefCounted` and the world clock. Check any engine name against `docs/engine-reference/godot/`.

**Control Manifest Rules (Feature, Creatures and the roster (ADR-0018, ADR-0010); ADR-0020 Guidelines until the manifest carries them)**:
- Required: a creature that is not quiet is never demoted; a Still or Dormant creature never counts time, thinks, moves, probes or asks for a path. (ADR-0020 Guidelines)
- Required: no chance; ties fall by nearness, then placement number. (ADR-0010, creature-behaviour rule 4)
- Required: every knob is JSON under `assets/data/<slug>/`, read once at Boot against a schema into a sealed record. (ADR-0007)

---

## Acceptance Criteria

- [x] **GIVEN** the quiet test, **THEN** a creature is quiet only when its mind is Unaware, its hand Free, it is on the ground, not in the path queue and carries no mark with a running clock; each of the five broken alone makes it not quiet.
- [x] **GIVEN** the candidate test, **THEN** a creature is a candidate only when its straight distance is at most `sense_reach + activity_margin` and either its route cost is at most `route_reach_max` or its piece is in the party's eye row and its distance is within the larger of `sense_reach` and the party's longest `shot_range`.
- [x] **GIVEN** a fixture of 40 candidates fed in any order, **THEN** the ranking (not quiet first; then route and sight, with sight candidates whose act reaches the party ranked with them; then route cost; then straight distance; then placement number) and the tiers are the same on every run (ADR-0020 Validation 7).
- [x] **GIVEN** the tier cut, **THEN** the first `creatures_active_max` (24) are Active, the next `creatures_still_max` (24) Still and the rest Dormant; **AND** a Hunting, Returning, Fleeing, Telling, falling or marked creature keeps its tier however its rank falls; a quiet one ranked below its tier moves down after `demote_delay` (2.0 s) and not at 1.9 s (Validation 6).
- [x] **GIVEN** `creatures_activity_knobs.json`, **THEN** each knob is read into `ActivityKnobs` with its range (`activity_interval` 0.1 to 1.0 and at least `max_world_step`; `route_reach_max` 50 to 400), a bad value handled as ADR-0007 says; **AND** each kind's `sense_reach` is the largest of its sight range, `hear_reach`, nearness range and `cry_range`, worked out once at data read.

---

## Implementation Notes

- The ranking's order and the quiet rule are fixed in code (ADR-0020 Decision 11), not knobs.
- `floor_gap` sits in `ActivityKnobs`; the amended GDD lists it as a data-file knob, and `ActivityKnobs` is that file.

---

## Out of Scope

- The step that applies the tiers: story 102.

---

## Files

- `src/gameplay/creatures/activity_rules.gd` (`ActivityRules`: `Tier`, `is_quiet`, `sense_reach`, `in_sense_distance`, `has_route`, `has_sight`, `is_candidate`, `in_first_band`, `rank`, `cut_tiers`)
- `src/gameplay/creatures/activity_rows.gd` (`ActivityRows`: the plain packed arrays the rank and the cut read and write; added, see the rulings)
- `src/gameplay/creatures/activity_knobs.gd` (`ActivityKnobs`, sealed)
- `src/gameplay/creatures/creatures_schema.gd` (`CreaturesSchema`, slug `creatures`) and its generated `src/gameplay/creatures/schema.md`
- `assets/data/creatures/creatures_activity_knobs.json` (named `creatures_`, not `creature_`: see the rulings)
- `tests/unit/creatures/activity_rules_test.gd`, `tests/unit/creatures/activity_knobs_test.gd`

## Build notes and rulings (2026-12-13)

- The file id must begin with the schema's slug and `_`, and the catalogue finds a file at `assets/data/<slug>/<file_id>.json` (`FileSpec.path_under`, `Schema.faults`). The folder `assets/data/creatures/` makes the slug `creatures`, so the file is `creatures_activity_knobs.json`; `creature_activity_knobs.json` cannot load from that folder.
- Lead ruling needed: the knobs file is `assets/data/creatures/creatures_activity_knobs.json` (file id `creatures_activity_knobs`, schema slug `creatures`), not ADR-0020 Decision 11's `creature_activity_knobs.json`, because ADR-0007 requires the id to begin with the folder's slug. ADR-0020 Decision 11 and this story's Context want the one-letter correction; the other choice is ADR-0007's `behaviour` slug (its example `behaviour_acts.json`), which moves the file to `assets/data/behaviour/behaviour_activity_knobs.json`.
- Lead ruling needed: register the schema at Boot. In `src/app/boot_stages.gd`, `shipped_schemas()` (lines 55 to 57), add `CreaturesSchema.new()` to the list, so that the return reads:
  `return [CoreSchema.new(), FlowSchema.new(), SettingsSchema.new(), InputSchema.new(),`
  `		KitLookSchema.new(), SoundSchema.new(), HitsSchema.new(), CollisionSchema.new(),`
  `		RenderSchema.new(), CreaturesSchema.new()]`
  Until then three shipped-data tests fail only because no schema claims the new file: `tests/integration/app/app_prefilled_services_test.gd::test_prefilled_log_sink_is_kept_and_the_logger_writes_to_it`, `tests/unit/flow/flow_shipped_modes_test.gd::test_the_files_load_with_no_entry`, `tests/unit/sound/sound_shipped_data_test.gd::test_every_sound_file_loads_with_no_report` (each reports "creatures_activity_knobs.json: no schema claims it").
- Lead ruling needed: `activity_margin` has no range in any record; chosen 0 to 32 m, clamped. `demote_delay` has none; chosen 0.5 to 10 s, clamped. `floor_gap` takes the GDD's 1.7 to 3.0 m, clamped. `activity_interval` 0.1 to 1.0 s with Game flow's `max_world_step` as a second lower limit (`lo_from_knob(&"flow_tuning", &"max_world_step")`), so an interval under the step is held to it and reported, as GDD rule 3 does for `think_interval`.
- Lead ruling needed: `sense_reach` is `ActivityRules.sense_reach(sight_range, hear_reach, near_range, cry_range)`, the largest of the four. No creature profile record exists yet, so "worked out once at data read" falls to the profile rows' story, which must call this function when it builds each kind's record. This story's AC 5 second half is met by the function and its test, not yet by a profile field.
- Lead ruling needed: `ActivityRows` (new, `activity_rows.gd`) holds the rank's and the cut's inputs as parallel packed arrays, because the rank needs seven arrays and ADR-0018's Risks say a rule past about six parameters takes one store row. The rules write only its `target`, `tier` and `below_time`.
- Lead ruling needed: the ranking key "not quiet first" is applied to every creature, candidate or not, so a creature that is not quiet holds its slot even out of reach (ADR-0020 Decision 6 step 3, "they keep their slots"); within each band, candidates come before non-candidates. A quiet creature that is no candidate is Dormant and takes no slot.
- Lead ruling needed: the `demote_delay` clock counts only while the creature is quiet and ranked below its tier (reset to `NOT_BELOW` otherwise), reading Validation 6's "quiet for `demote_delay`, it moves down". So a creature that becomes quiet after a fight waits the full 2 s from that moment, not from when it was first ranked below. The first cut that finds it below starts the clock at 0; later cuts add their `dt` (world time since the last cut, passed by the step).
- Lead ruling needed: promotion is at once but only into a free slot: a creature ranked into Active while a quiet one waits out its `demote_delay` stays where it is (or takes a free Still slot) until the slot frees, so `creatures_active_max` is never passed by the cut itself. A Still or Dormant creature that is not quiet (harmed, woken) rises only by rank into a free slot here; Decision 7's `creatures_active_ceiling` wake past the cap is story 102's `ask_wake`, not this cut. A demotion may leave Still above `still_max` while Still creatures wait out their own delay.
- Lead ruling needed: `ActivityRules.Tier { ACTIVE, STILL, DORMANT }` is declared here; ADR-0020's Key Interfaces put `enum Tier` in `creature_activity.gd`. Story 102 should use `ActivityRules.Tier` rather than declare a second enum.
- Not built here: across a floor (`floor_gap`'s test, AC-93) is story 105's; `floor_gap` is only read into the record.

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/creatures/activity_rules_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing.

- `bash tests/run.sh tests/unit/creatures`: 19 passed, 0 failed, 2 suites (`activity_rules_test.gd` 14 tests, `activity_knobs_test.gd` 5 tests).
- Seen failing (2026-12-13, before any source file existed): `0 passed, 0 failed, 2 suites do not load, 0 suites, 0 tests run` / `TEST RUN FAILED: the engine reported a script error`, exit 3 (`ActivityRules`, `ActivityRows`, `ActivityKnobs`, `CreaturesSchema` not declared).
- Deliberate break (2026-12-13): in `ActivityRules.cut_tiers` the demotion test `if rows.target[i] > rows.tier[i] and rows.quiet[i] == 1:` was cut to `if rows.target[i] > rows.tier[i]:` (a creature that is not quiet could be demoted). First try: 19 passed, the break NOT caught, because the not-quiet creature in the fixture always ranked first and was never below its tier. The fixture was changed so a better-ranked Hunting candidate holds the only slot. Second try: `FAIL tests/unit/creatures/activity_rules_test.gd::test_every_kind_of_not_quiet_keeps_its_tier_however_it_ranks`, `18 passed, 1 failed`. Restored from a copy; 19 passed.
- `bash tools/ci/spine_check.sh .`: exit 0.
- Full suite (`bash tests/run.sh`): 2239 passed, 3 failed, 1 suite does not load. The 3 failures are the unregistered-file report above (they pass once `CreaturesSchema` is in `shipped_schemas()`); the suite that does not load is `tests/integration/places/place_nav_test.gd` (`PlaceNavBake` not declared), another builder's work in progress. `bash tests/support/selfcheck.sh` fails on that same `place_nav_test.gd` load only.

---

## Dependencies

- Depends on: the data-and-text epic's `DataCatalog` and schema stories; the creature roster's profile rows (sight range, `hear_reach`, nearness range, `cry_range`)
- Unlocks: `story-102-creature-activity-step-and-tiers.md`; place pipeline story 075

## Lead rulings (2026-12-14)

1. The knobs file is `assets/data/creatures/creatures_activity_knobs.json` (slug `creatures`), because a data file's name starts with its folder's name. ADR-0020 Decision 11 now names it so.
2. `CreaturesSchema` is registered in `BootStages.shipped_schemas()` by the lead.
3. The knob ranges chosen (`activity_margin` 0 to 32, `demote_delay` 0.5 to 10, `floor_gap` 1.7 to 3.0, `activity_interval` 0.1 to 1.0 and at least `max_world_step`) are accepted.
4. `sense_reach` is `ActivityRules.sense_reach(...)`, the largest of the four. The creature roster's profile story calls it once at data read.
5. `ActivityRows` is accepted as ADR-0018's store row.
6. "Not quiet first" over every creature, candidates before non-candidates within each band, and a quiet non-candidate taking no slot are accepted.
7. The `demote_delay` clock counts only while the creature is quiet and below its tier. Accepted.
8. Promotion takes only a free slot. The wake past the cap up to the ceiling is story 102's `ask_wake`. Accepted.
9. `ActivityRules.Tier` is the one tier enum. Story 102 uses it and declares no second one.
