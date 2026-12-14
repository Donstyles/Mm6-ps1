# Story 001: The party's data: callings, the first party, the knobs and the party's own stat rows are files checked at Boot, and a bad spread, a short first party or a broken knob pair is refused

> **Epic**: Heroes and party
> **Status**: Complete (2026-12-14; lead ruling on hero names applied, see Completion Notes)
> **Layer**: Core (`src/party/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2 (the stat rows and knobs Movement's walk needs); the callings and first party serve Milestone 3
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Every number Heroes and party uses is data (coding standards; ADR-0018 Decision 1, "a rule takes the module's sealed tuning record and rows as arguments, never a constant"). ADR-0007's TR-party-002 row fixes the shape: `party_callings.json` and `party_first_party.json` are tables; a spread not summing to `start_attr_total` refuses the calling (a row check); `attr_natural_max` above `attr_final_max` is a knob check that refuses the file; a first-party hero's `calling` is a `ref`; a first party left under four heroes refuses its file, so Boot stops. The party's own nine stats (seven attributes and the two limits) are rows of `party_stats.json` in the same row shape every module's `<slug>_stats.json` uses (story 004 registers them).

**GDD**: `design/gdd/heroes-and-party.md`, rules 3, 4, 12, 22; Formulas 2 to 5 (their data-file variables); Tuning Knobs; Edge Cases "The party and its records" (the first party short of four); AC-03, AC-06 (load half), AC-13 (load half), AC-25 (data half), AC-32.
**Requirement**: `TR-party-002`, `TR-party-008` (the party's own rows)
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0007: Data, configuration and text (TR-party-002 and TR-party-008 rows; Decisions 1, 2, 5, 7); ADR-0018: The play modules' contracts (Decision 3, the catalogue's five base kinds; Key Interfaces' record names `CallingDef`, `FirstHeroDef`, `PartyTuning`)
**ADR Decision Summary**: ADR-0007: every knob is JSON under `assets/data/<slug>/`, read once at Boot by `DataCatalog` against a `Schema` in code, sealed into typed records; a bad value is refused by row or by file, never defaulted from a literal. ADR-0018: the records' names are fixed (`CallingDef`, `FirstHeroDef`, `PartyTuning`); their fields are the GDD tables'.
**ADR Version**: ADR-0007 2026-12-12; ADR-0018 2026-12-13
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic level); this story touches only the data reader
**Engine Notes**: typed `Dictionary[K, V]` (4.4) where a record keeps a lookup; no other post-cutoff API. Records are sealed by `from_row` (ADR-0007 D7).

**Control Manifest Rules (Foundation, Data and text)**:
- Required: every tuning value lives at `res://assets/data/<slug>/<slug>_<name>.json`, carrying a whole `schema`; one `Schema` subclass per module folder; a refused required file stops Boot. (ADR-0007 D1, D2)
- Required: whole-number rule: range-check the float before `int()`. (ADR-0007 D4)
- Forbidden: a public field named `name` on a sealed record (it shadows `Object`); a literal tuning value in code. (ADR-0007 D5, D7)

---

## Acceptance Criteria

- [x] **GIVEN** the shipped `party_callings.json`, **WHEN** it is read through `PartySchema`, **THEN** six sealed `CallingDef`s exist (Warden, Hewer, Outrider, Wayfarer, Tender, Scrivener) with the base health, health per Grit, casting attribute (`&""`, `wits` or `spirit`), base mana, mana per point and the seven-attribute spread of rule 3's two tables, and every spread adds up to 84; **GIVEN** a copy in which one spread adds up to 85, **THEN** that calling is refused and exactly one report names it. (AC-03)
- [x] **GIVEN** the shipped `party_knobs.json`, **THEN** a sealed `PartyTuning` holds every Tuning Knobs value (`attr_baseline` 10, `attr_step` 4, `attr_natural_max` 50, `attr_final_max` 99, `attr_min` 1, `start_attr_total` 84, `pool_limit_cap` 999, `hurt_pct` 50, `grave_pct` 25, `flat_limit_low` -999, `flat_limit_high` 999, `pct_limit_low` -100, `pct_limit_high` 500, `max_modifiers_per_bearer` 128, `hero_name_max` 14); **GIVEN** `attr_step` 0, **OR** `grave_pct` 50 with `hurt_pct` 50, **OR** `attr_natural_max` 70 with `attr_final_max` 60, **THEN** the file is refused and the report names the knob or both knobs of the pair. (AC-06, AC-13, AC-32 load halves)
- [x] **GIVEN** the shipped `party_first_party.json`, **THEN** four `FirstHeroDef`s in slot order 1 to 4 name Aldith (Warden), Corm (Hewer), Wenna (Outrider) and Tobin (Scrivener), each with a portrait set and a voice set; **GIVEN** a copy with a row naming an unknown calling and only three good rows left, **THEN** the bad row is refused, the file is refused because fewer than four heroes remain, and the catalog reports a refused required file (Boot stops, Game flow rule 18). (AC-25 data half; Edge Cases)
- [x] **GIVEN** the shipped `party_stats.json`, **THEN** it holds nine rows, all with bearer `hero`, owner `party`: seven attributes (`brawn`, `aim`, `quickness`, `grit`, `wits`, `spirit`, `fortune`; base `natural`, tier 0, step whole, lowest 1, highest `attr_final_max`) and `max_health` (base `calling`, tier 1, lowest 1, highest `pool_limit_cap`) and `max_mana` (base `calling`, tier 1, lowest 0, highest `pool_limit_cap`); **GIVEN** a row with a `tier` of 4, a `step` other than `whole` or `hundredths`, or a `base` outside `natural`, `constant`, `per_edge`, `calling`, `creature`, **THEN** the row is refused with one report.
- [x] **GIVEN** a calling with casting attribute none, **WHEN** its base mana or mana per point is not 0, **THEN** the calling is refused (formula 4: such a calling's base is 0); **GIVEN** any calling number outside its Tuning Knobs safe range (base health 10 to 80, health per Grit 1 to 6, base mana 0 to 40, mana per point 0 to 5), **THEN** the calling is refused naming the field.

---

## Implementation Notes

*Derived from ADR-0007 (TR-party-002, TR-party-008 rows) and ADR-0018 Decision 3:*

- Follow `MovementSchema` and `HitsSchema` (`src/gameplay/movement/movement_schema.gd`, `src/gameplay/hits/hits_schema.gd`): one `PartySchema` in `src/party/`, four files, `check_across` for the knob pairs.
- The stat-row form (`name`, `bearer`, `base`, `base_value`, `per_edge`, `attribute`, `lowest`, `highest`, `step`, `tier`, `owner`) is shared by every module's stats file; story 004 makes the shared row check and `StatDef`. This story writes `party_stats.json` in that form and checks only its own rows' shape; a `calling` base is allowed only in H&P's own file.
- Attribute ids are snake_case words (`brawn` ... `fortune`); the shown names are text keys (`party.attr.brawn.name`) in `assets/text/en/party.json`, with notes (ADR-0007 D9). Calling names likewise (`party.calling.warden.name`). Hero names in the first party are the player's words, not text keys (ADR-0018 `HeroRecord.name_text`), so they are plain strings in the file.
- `hero_name_max` is checked on the first party's names here (1 to 14 characters; a longer or empty name refuses the row, which then refuses the file as short of four).
- `attr_min` is the GDD's fixed lowest attribute (1). Tuning Knobs lists it under "Not knobs"; it is kept in the file as data (coding standards: no gameplay `const`) with a fixed range of 1 to 1.

---

## Out of Scope

- Registering the rows in the catalogue and the tier rule (story 004); the formulas (story 002); building a party (story 005).
- Registering `PartySchema` at Boot (story 021).

---

## Files

- `src/party/party_schema.gd`, `src/party/calling_def.gd` (`CallingDef`), `src/party/first_hero_def.gd` (`FirstHeroDef`), `src/party/party_tuning.gd` (`PartyTuning`)
- `assets/data/party/party_knobs.json`, `party_callings.json`, `party_first_party.json`, `party_stats.json`; `assets/text/en/party.json`
- `tests/unit/party/party_data_test.gd`; `tests/integration/data/party_shipped_data_test.gd` (the shipped files; only `tests/integration/data/` reads `res://assets/`)
- `tests/support/factories/party_data.gd` (rows for the unit tests, over `MemoryDataSource`)

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14; no qa-lead agent was spawned in this run). Each criterion is one or more unit tests over `MemoryDataSource` rows plus one shipped-data test. Edge cases the tests must include: each knob at both ends of its safe range passes; a missing knob is refused, not defaulted; a spread of 83 refused as 85 is; a first party of exactly four good rows passes and of five is refused (slots 1 to 4 only).

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/party/party_data_test.gd` and `tests/integration/data/party_shipped_data_test.gd`, must exist and pass under `bash tests/run.sh`.
**Status**: [x] `tests/unit/party/party_data_test.gd` (38 tests) and `tests/integration/data/party_shipped_data_test.gd` (4 tests), passing; the ruling's loader kind in `tests/unit/data/data_text_kind_test.gd` (9 tests). Seen failing before the schema existed (parse error, exit 3); four deliberate breaks each failed named tests, then restored (spread check removed; first-party count check removed; knob-pair check removed; `hero_name_max` knob limit removed from `name_text`).

---

## Dependencies

- Depends on: None in this epic (data-and-text epic: `DataCatalog`, `Schema`, `MemoryDataSource` are built)
- Unlocks: `production/epics/heroes-and-party/story-004-the-stat-catalogue.md`, `story-005-the-first-party-built-from-new.md`, `story-021-app-builds-heroes-and-party.md`

---

## Completion Notes (2026-12-14, gameplay-programmer)

- `PartySchema` (`src/party/party_schema.gd`, slug `party`), four required files; records `PartyTuning`, `CallingDef` (spread as a read-only `Dictionary[StringName, int]`, `name_key` from the id), `FirstHeroDef`; `src/party/schema.md` rendered from `PartySchema` alone.
- **Lead ruling 2026-12-14 (applied):** the data loader gained a plain `text` field kind (`src/core/data/`: `FieldSpec.Kind.TEXT`, `RowSpec.text(key, min_length, max_length)`, `DataCatalog._convert_text`, `SchemaDoc._range`; tests in `tests/unit/data/data_text_kind_test.gd`). `name_text` is `text(1, WHOLE_LIMIT)` with `hi_from_knob(party_knobs.hero_name_max)`; the shipped names are Aldith, Corm, Wenna and Tobin.
- **Lead-accepted:** the spread total reads `start_attr_total` from a note the knobs file's own row check leaves on the schema instance (a row check sees only its row; knobs files are checked before tables, ADR-0007 Decision 6). One instance per `load_all`.
- **Lead-accepted:** the first party short of four is a `check_across` (it must run after references, step 4), so its STOP entry's file is `party (across files)` with key path `party_first_party`. Boot stops as the GDD asks; the good rows still become records.
- **Lead-accepted:** safe ranges the GDD does not give: `flat_limit_low` -999 to -1 and `flat_limit_high` 1 to 999 ("wide by design"); `attr_min` and `pct_limit_low` fixed (1, -100).
- `party_stats.json` rows carry the movement row shape (no `per_edge`/`attribute`, which no H&P row needs) and have no record yet (`Callable()`); story 004 adds `StatDef` and the shared row check.
- App: `PartySchema.new()` appended to `BootStages.shipped_schemas()` on the coordinator's instruction (the shipped files were otherwise unclaimed at Boot). Story 021 still owns handing the records to `HeroesAndParty`.
