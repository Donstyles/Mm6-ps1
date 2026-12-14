# Story 004: The stat catalogue: `StatDef` rows keyed by name and bearer kind, `register_stats` per module file, the tier rule, `close_catalogue`, and `stat_value` for the party bearer from its base

> **Epic**: Heroes and party
> **Status**: Complete (2026-12-14; lead rulings needed listed in Completion Notes)
> **Layer**: Core (`src/party/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2 (`party_walk_speed` is a tier-3 party stat Movement reads)
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Rule 12: one catalogue lists every stat with a name, a bearer kind (hero, party, creature), how its base is found, lowest and highest, a step (whole or hundredths), a tier and its owner. An entry is known by name and bearer kind together; a second entry with the same pair is refused; a base may read only final values of lower tiers; after start-up the catalogue is closed. ADR-0018 Decision 3: each module's `<slug>_stats.json` rows become `StatDef` records; App hands each module's rows to `HeroesAndParty.register_stats(rows)` at stage 9 and calls `close_catalogue()` after the last; a base is one of five kinds (`natural`, `constant`, `per_edge`, `calling`, `creature`), so H&P computes every final value without calling a stat's owner.

Movement's `movement_stats.json` already holds `party_walk_speed` (party, tier 3, base `constant` 5.0, 1.5 to 9.0, hundredths) sealed as `MovementStatRow` (party-movement story 001). ADR-0018 says those rows become `StatDef`.

**GDD**: `design/gdd/heroes-and-party.md`, rule 12; Edge Cases "Announcements and the catalogue" (a repeated stat refused; an unknown stat told so, never given 0 as an answer); AC-14.
**Requirement**: `TR-party-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts (Decision 3, "The catalogue"; Key Interfaces `register_stats`, `close_catalogue`, `stat_value`); ADR-0007: Data, configuration and text (TR-party-008 row: each stats file `keyed_by([&"name", &"bearer"])`, `bearer` and `step` words, `tier` whole 0 to 3)
**ADR Decision Summary**: Registering, cross-module repeats, the tier rule and closing are H&P's at stage 9; the row check is each file's schema's. A query naming an unknown bearer or stat returns the neutral value and logs one fault.
**ADR Version**: ADR-0018 2026-12-13; ADR-0007 2026-12-12
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic level)
**Engine Notes**: typed `Dictionary[StringName, StatDef]` per bearer kind (4.4). No engine API.

**Control Manifest Rules (Core, Heroes and party)**:
- Required: `register_stats` once per module's stats file at stage 9, then `close_catalogue()`. (ADR-0018 Key Interfaces; ADR-0005 D9)
- Required: records are typed and sealed by `from_row`. (ADR-0007 D7)
- Forbidden: play code never reads a data Dictionary. (ADR-0007 D7)

---

## Acceptance Criteria

- [x] **GIVEN** a new `HeroesAndParty` with H&P's nine rows registered, **WHEN** a test stat of tier 2 on heroes whose base is `per_edge` of `aim` is registered during start-up, **THEN** it is accepted and, once a party is Live (story 005), its final value can be read for each hero. (AC-14)
- [x] **GIVEN** the same, **WHEN** a hero stat of tier 2 whose base reads another tier-2 stat, a second hero stat named `brawn`, or any stat after `close_catalogue()` is registered, **THEN** each is refused, the catalogue is unchanged, and exactly one report names the stat and the reason (`tier_breach`, `repeat`, `catalogue_closed`). (AC-14)
- [x] **GIVEN** a test stat `t` registered for heroes and then a stat `t` registered for creatures, **THEN** both are accepted and each is read on its own kind of bearer with its own base, limits and tier. (AC-14)
- [x] **GIVEN** `stat_value` asked for a stat that does not exist on that bearer kind, **THEN** it answers 0.0 and logs exactly one fault naming the stat (the GDD's "it is told so": the fault is the telling, the 0.0 is ADR-0018's neutral value); **AND** `list_stat` (story 009) for the same answers false. (AC-14)
- [x] **GIVEN** Movement's `movement_stats.json` read as `StatDef` and registered, **WHEN** `stat_value(BearerId.party(), &"party_walk_speed")` is asked in any party state with no modifier, **THEN** it answers 5.0 (formula 1 over the constant base, held to 1.5 to 9.0, in hundredths); **AND** `MovementStatValues.base_of(&"party_walk_speed")` still answers 5.0 from the same rows.

---

## Implementation Notes

*Derived from ADR-0018 Decision 3 and ADR-0007's TR-party-008 row:*

- `StatDef` (`src/party/stat_def.gd`): `stat_name` (read from the row's `name`; no field named `name`, ADR-0007 D7), `bearer` (`hero`, `party`, `creature`), `base` (one of five words), `base_value`, `per_edge`, `attribute`, `lowest`, `highest`, `step` (`whole` or `hundredths`), `tier` (0 to 3), `owner`. A `StatRows` helper in `src/party/stat_rows.gd` checks one row's shape for any module's schema (static, pure), so every `<slug>_stats.json` is checked the same way.
- The tier rule: tier 0 = attributes (base `natural`); tier 1 = the limits (base `calling`); tier 2 = every other hero or creature stat; tier 3 = party stats. A `per_edge` base reads the `attribute` it names (tier 0), so it is allowed at tier 1 to 3; a base that reads a stat of the same or a higher tier is refused. A creature stat's base is `creature` (given by `add_creature_bearer`) or `constant`.
- Lead ruling needed: `stat_value` for the party bearer before any party exists. Rule 12 says "while a party exists its bearers are the four heroes, the party itself, and every creature bearer". Movement steps in every mode and reads `party_walk_speed` every step. Default: the party bearer always exists (its stats are answered from base and its own modifiers in every state, with no fault); hero bearers answer 0.0 with one fault in No party. Party modifiers follow the hero rule (refused in No party, story 006).
- Movement's file: `MovementSchema` seals `movement_stats.json` through `StatRows` into `StatDef`; `MovementStatRow` is deleted and `MovementStatValues` reads `StatDef` (its `stat_value` role ends in story 021). This touches `src/gameplay/movement/`, by producer decision 5 of this epic.
- Hundredths: a `hundredths` stat is held in the book as an `int` of hundredths (formula 1); `stat_value` returns `steps / 100.0`.

---

## Out of Scope

- Modifiers (stories 006 to 008); hero records (story 005); creature bearers (story 015); the stage-9 calls in App (story 021).

---

## Files

- `src/party/heroes_and_party.gd` (`HeroesAndParty`: `_init`, `register_stats`, `close_catalogue`, `stat_value` from bases), `src/party/stat_def.gd`, `src/party/stat_rows.gd`, `src/party/modifier_book.gd` (the store: bearers and their stat bases; modifiers come in story 006)
- `src/gameplay/movement/movement_schema.gd`, `movement_stat_values.gd` (read `StatDef`); delete `movement_stat_row.gd`
- `tests/unit/party/party_catalogue_test.gd`; `tests/unit/movement/movement_knobs_test.gd`, `movement_stat_values_test.gd` (updated to `StatDef`)

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Unit tests over `RecordingLogSink` reports. Edge cases: the same name on all three bearer kinds is three entries; a party stat at tier 2 refused (party stats are tier 3); a hundredths stat at exactly half a hundredth (5.005) rounds up at sealing, once; `close_catalogue()` twice is one fault and no change.

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/party/party_catalogue_test.gd` passing, and the movement suites passing under `bash tests/run.sh`.
**Status**: [x] `tests/unit/party/party_catalogue_test.gd`, 25 tests, passing (`bash tests/run.sh party_catalogue`, exit 0). Also: `tests/unit/party/party_data_test.gd` 43 (5 new shape tests, the base-kind test given an attribute and an in-range constant); `tests/integration/data/party_shipped_data_test.gd` 5 (1 new: the shipped party and movement rows registered, `party_walk_speed` 5.0); `tests/unit/movement/movement_knobs_test.gd` reads `StatDef` and adds the `calling`-refused test; `movement_stat_values_test.gd` seals `StatDef`. `bash tests/run.sh party` 136 of 136, `movement` 251 of 251, `data` 257 of 257, `app` 166 of 166, `shipped` 42 of 42; `tools/ci/spine_check.sh .` and `tools/ci/render_check.sh .` exit 0. Seen failing before the classes existed (`party_catalogue_test.gd` did not load, exit 3). Three deliberate breaks, each restored from a copy:
  - `PartyRules.stat_refusal` read `read.tier > def.tier` for `>=`: `test_a_tier_2_hero_stat_whose_base_reads_a_tier_2_stat_is_refused_as_a_tier_breach` (`line 39: the report names tier_breach: stat t_bad for hero bearers refused: unknown_attribute`).
  - `StatDef.to_steps` without the half-step slack: `test_to_steps_rounds_a_true_half_up_for_every_written_hundredth` (`line 392: [0.285, 29] expected 29, got 28`; `[1.005, 101] expected 101, got 100`).
  - `register_stats` ignoring `_closed`: `test_any_stat_after_close_catalogue_is_refused_as_catalogue_closed` (`line 36: [] expected 1, got 0`) and `test_each_stat_of_a_list_after_closing_is_refused_with_its_own_report`.

---

## Dependencies

- Depends on: `production/epics/heroes-and-party/story-001-party-data-checked-at-boot.md`, `story-002-party-formulas.md`, `story-003-bases-records-and-fakes.md`
- Unlocks: `story-005-the-first-party-built-from-new.md`, `story-006-modifiers-added-replaced-and-refused.md`, `story-015-creature-bearers.md`, `story-021-app-builds-heroes-and-party.md`

---

## Completion Notes (2026-12-14, gameplay-programmer)

- Built: `src/party/stat_def.gd` (`StatDef`, sealed; `stat_name`, `bearer`, `base`, `base_value`, `per_edge`, `attribute`, `lowest`, `highest`, `step`, `tier`, `owner`, and the step counts `base_steps`, `per_edge_steps`, `lowest_steps`, `highest_steps` worked once at sealing; `to_steps`, `value_of`, `step_size`), `src/party/stat_rows.gd` (`StatRows.spec(file_id, owner, bases)`: the one row shape, keyed by name and bearer, with four row checks: limits crossed, a `constant` base outside its limits, a `per_edge` base with no attribute, a fraction in a `whole` stat), `src/party/party_rules.gd` (`PartyRules.stat_refusal`, the tier rule, pure), `src/party/modifier_book.gd` (the store: bearers and their non-catalogue bases in steps), `src/party/heroes_and_party.gd` (`HeroesAndParty extends PartyStats`: `_init`, `register_stats`, `close_catalogue`, `stat_value`, `list_stat` without entries, and concrete `catalogue_entry`, `catalogue_size`, `is_catalogue_closed`).
- `PartySchema` seals `party_stats.json` into `StatDef` through `StatRows` (all five bases); `MovementSchema` seals `movement_stats.json` the same way with `StatRows.SHARED_BASES` (no `calling`) and keeps its walk-speed range check; `MovementStatRow` deleted; `MovementStatValues` reads `StatDef` (its `stat_value` now in steps, so 5.005 reads 5.01). `party_stats.json` and `movement_stats.json` are unchanged: `per_edge` and `attribute` are optional fields (absent: 0 and none). `src/party/schema.md` and `src/gameplay/movement/schema.md` re-rendered from their own schemas.
- Halves that wait on later stories: AC-1's hero read waits on a Live party (story 005); AC-3 is tested by each kind's own catalogue entry and by reading the party's `t`; reading a creature's `t` waits on creature bearers (story 015). AC-5 is tested in No party, the only state before story 005.
- In No party: hero queries answer the neutral value with one fault each; `apply` is refused whole with `no_party` (index 0); `add_creature_bearer` and `remove_creature_bearer` answer false with one fault until story 015; `party_state()` is `NO_PARTY`; `is_announcing()` false.
- Lead ruling needed:
  1. The tier rule follows rule 12's table strictly: hero `natural` 0, `calling` 1, `per_edge` and `constant` 2; creature `creature` and `constant` 2; party `constant` 3. The story's "per_edge allowed at tier 1 to 3" is kept only as the read rule: a hero `per_edge` at tier 1 is refused `tier_breach` (tier 1 is the two limits), and `per_edge` on the party or a creature is refused `bad_base` (neither has attributes; whose edge a party stat would read is not designed).
  2. Two refusal words beyond the three the AC names: `bad_base` (a base its bearer kind cannot have) and `unknown_attribute` (a `per_edge` naming no registered attribute of its kind, or a lower-tier stat that is not an attribute). A `per_edge` base reads only an attribute registered earlier, so H&P's own rows must be registered first (story 021's order).
  3. `stat_value` and `list_stat` log one fault per call for an unknown bearer or stat (ADR-0018 D3's wording), where `MovementStatValues` logged once per name. Movement reads `party_walk_speed` every step, so a missing row would fault every step; the row is required data, so this is only reachable with Boot already stopped.
  4. `StatDef.to_steps` rounds a half step up with a fixed float slack (`_HALF_STEP_SLACK`, 0.000001 of a step): `roundi(1.005 * 100)` is 100 in 4.7.2, so a plain round loses a written half. Arithmetic, not a tuning value.
  5. `PartyRules` (`party_rules.gd`, named in ADR-0018 Key Interfaces) is made here to hold the tier rule as a pure static; the story's file list did not name it.

## Lead rulings (2026-12-14, after build)

1. The tier table is enforced as the GDD's rule 12 writes it (hero `natural` 0, `calling` 1, `per_edge` and `constant` 2; creature 2; party `constant` 3). Where this story's text said `per_edge` is "allowed at tier 1 to 3", the GDD wins; that line is read as which tiers a base may read.
2. `bad_base` and `unknown_attribute` join the refusal words. H&P's own rows register first (story 021's order). Accepted.
3. One fault per call for an unknown bearer or stat (ADR-0018 D3). Accepted: it is reachable only with Boot already stopped.
4. The 0.000001-step slack in `StatDef.to_steps` is a float-error allowance, not a tuning value. Accepted; its doc comment says so.
5. `party_rules.gd` (named in ADR-0018 Key Interfaces) is accepted as part of this story.

Status: Complete.
