# Story 004: The stat catalogue: `StatDef` rows keyed by name and bearer kind, `register_stats` per module file, the tier rule, `close_catalogue`, and `stat_value` for the party bearer from its base

> **Epic**: Heroes and party
> **Status**: Ready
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

- [ ] **GIVEN** a new `HeroesAndParty` with H&P's nine rows registered, **WHEN** a test stat of tier 2 on heroes whose base is `per_edge` of `aim` is registered during start-up, **THEN** it is accepted and, once a party is Live (story 005), its final value can be read for each hero. (AC-14)
- [ ] **GIVEN** the same, **WHEN** a hero stat of tier 2 whose base reads another tier-2 stat, a second hero stat named `brawn`, or any stat after `close_catalogue()` is registered, **THEN** each is refused, the catalogue is unchanged, and exactly one report names the stat and the reason (`tier_breach`, `repeat`, `catalogue_closed`). (AC-14)
- [ ] **GIVEN** a test stat `t` registered for heroes and then a stat `t` registered for creatures, **THEN** both are accepted and each is read on its own kind of bearer with its own base, limits and tier. (AC-14)
- [ ] **GIVEN** `stat_value` asked for a stat that does not exist on that bearer kind, **THEN** it answers 0.0 and logs exactly one fault naming the stat (the GDD's "it is told so": the fault is the telling, the 0.0 is ADR-0018's neutral value); **AND** `list_stat` (story 009) for the same answers false. (AC-14)
- [ ] **GIVEN** Movement's `movement_stats.json` read as `StatDef` and registered, **WHEN** `stat_value(BearerId.party(), &"party_walk_speed")` is asked in any party state with no modifier, **THEN** it answers 5.0 (formula 1 over the constant base, held to 1.5 to 9.0, in hundredths); **AND** `MovementStatValues.base_of(&"party_walk_speed")` still answers 5.0 from the same rows.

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
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/heroes-and-party/story-001-party-data-checked-at-boot.md`, `story-002-party-formulas.md`, `story-003-bases-records-and-fakes.md`
- Unlocks: `story-005-the-first-party-built-from-new.md`, `story-006-modifiers-added-replaced-and-refused.md`, `story-015-creature-bearers.md`, `story-021-app-builds-heroes-and-party.md`
