# Story 001: Hits' knobs and kinds of harm are checked at load, and a kind added twice is refused

> **Epic**: Hits, damage and defence
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rule 18: every strike's harm is of one kind, and the kinds are a list another system adds to at start-up, each bringing a ward stat for heroes and for creatures. Hits' own row is `bodily`, which armour meets. Every knob in Tuning Knobs is data, read once at Boot. This story is the schema and the shipped files; nothing strikes yet.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rules 18, 24; Tuning Knobs; AC-29)
**Requirement**: `TR-hits-023`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts; ADR-0007: Data, configuration and text
**ADR Decision Summary**: ADR-0018 Decision 7: `assets/data/hits/hits_kinds.json`, rows `HarmKind` (`id` ident, `armour_meets` flag), `REFUSE_ROW` on a bad row; `name_key` filled from the id and checked as `harm.<id>.name`; ruling 27 (`key_slug_is_file_slug`) not turned on for this table; a second owner adds rows by `extra_rows_file(..., &"hits_kinds")` and its two `ward_<id>` rows in its own `<slug>_stats.json`; a kind whose two ward rows are missing is refused by a cross-file check. ADR-0007: every knob is JSON under `assets/data/hits/`, read once by `DataCatalog` against a schema in code, into a sealed `HitsTuning` record.
**ADR Version**: ADR-0018 2026-12-13; ADR-0007 2026-12-12
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Typed `Dictionary[StringName, HarmKind]` (4.4) and `@abstract` (4.5) are past the model's knowledge (ADR-0018 Engine Compatibility P1). The data reading itself is LOW (ADR-0007).

**Control Manifest Rules (Feature, Hits)**:
- Required: kinds of harm are rows of `hits_kinds.json`; a new kind is an `extra_rows_file` row plus its two `ward_<id>` stats rows. (ADR-0018 D7, G8)
- Required: records crossing an edge are global `class_name` RefCounteds with typed vars. (ADR-0018 D2)

---

## Acceptance Criteria

*From Hits AC-29 (rule 18):*

- [ ] **GIVEN** a system that adds the kind `fire` at start-up (an `extra_rows_file` row plus `ward_fire` stats rows for `hero` and `creature`), **THEN** heroes and creatures each have a stat `ward_fire` whose final value is 0. **GIVEN** a second system adding `fire`, **THEN** it is refused and reported.

---

## Implementation Notes

- `src/gameplay/hits/hits_schema.gd`: the `hits_kinds` table (Decision 7), `hits_tuning` (every knob of Tuning Knobs, with the GDD's safe ranges as limits and `glance_line` < `telling_line` as a row check) and `hits_stats.json` (rule 24's six stats for `hero` and `creature`, tier 2, whole, with the bounds of rule 24's table).
- `src/gameplay/hits/harm_kind.gd`, `src/gameplay/hits/hits_tuning.gd`: sealed records.
- A duplicate id across owners is one shared id space (ADR-0007 Decision 2): the second row is refused and one fault logged.
- "Final value 0" is read through the stats rows' base `constant` 0 handed to `FakePartyStats`; the real catalogue is checked by story 020.
- `harm_cap` (999) is a constant equal to Heroes and party's `pool_limit_cap`, not a knob.

---

## Out of Scope

- Story 002: `strike_fault` refusing an unknown kind at strike time. Story 020: the stats registered with Heroes and party at stage 9.

---

## Files

- `src/gameplay/hits/hits_schema.gd`, `src/gameplay/hits/harm_kind.gd`, `src/gameplay/hits/hits_tuning.gd`
- `assets/data/hits/hits_kinds.json`, `assets/data/hits/hits_tuning.json`, `assets/data/hits/hits_stats.json`
- `tests/unit/hits/hits_data_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/hits/hits_data_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created, 8 tests passing (`bash tests/run.sh tests/unit/hits`, exit 0)

---

## Dependencies

- Depends on: the data-and-text epic's `DataCatalog`, schema and `extra_rows_file` (`src/core/data/`, built); `FakePartyStats` (`tests/support/fakes/fake_party_stats.gd`, present)
- Unlocks: `production/epics/hits/story-002-a-strike-outside-its-limits-is-refused.md`, `production/epics/hits/story-004-quality-by-formulas-3-and-4.md`

## Completion Notes (2026-12-13, In Progress)

- Seen failing first: `SCRIPT ERROR: Parse Error: Could not find type "HarmKind" in the current scope.` (test and factory written before any Hits code). The two duplicate-kind tests then passed at once, so the code was broken on purpose (`hits_kinds` keyed by `id` and `armour_meets`): `line 89: fire is held once expected [&"bodily", &"fire"], got [&"bodily", &"fire", &"fire"]` and `line 105: expected [&"bodily"], got [&"bodily", &"bodily"]`; restored, 8 of 8 pass.
- Built: `hits_kinds` (Decision 7: `id` ident, `armour_meets` flag, `name_key` filled from the id and checked as `harm.<id>.name`, ruling 27 not on), `hits_tuning` (all 24 knobs of Tuning Knobs, CLAMP to the GDD's safe ranges; `glance_line` held below `telling_line` by a knobs row check), sealed `HarmKind` and `HitsTuning`, `HitsTuning.HARM_CAP` = 999 (a constant, not a knob), shipped `hits_kinds.json` and `hits_tuning.json`, `src/gameplay/hits/schema.md` generated.
- Proven: a second owner's `extra_rows_file(..., &"hits_kinds")` row joins after Hits' own; a second owner naming `fire` again, or naming `bodily`, is refused with one REFUSED entry naming that owner's file (AC-29's second half).
- Files: `src/gameplay/hits/harm_kind.gd`, `hits_tuning.gd`, `hits_schema.gd`, `schema.md`; `assets/data/hits/hits_kinds.json`, `hits_tuning.json`; `tests/support/factories/hits_data.gd`; `tests/unit/hits/hits_data_test.gd`; with `.uid` files.
- Not done, needs a lead: (1) AC-29's first half (`ward_fire` final value 0 for heroes and creatures) and `hits_stats.json` need Heroes and party's `StatDef` record and stat row spec (ADR-0018 D3, `register_stats(rows: Array[StatDef])`), unbuilt; Hits should not invent them. (2) ADR-0018 D7's "a kind whose two ward rows are missing is refused (REFUSE_ROW)" cannot be built on the catalog as it is: a cross-file check sees `DataView`, which cannot list tables (each owner's `<slug>_stats` is its own table), and an across-file `refuse_row` only reports, it cannot drop a row. A `src/core/data/` change or an ADR amendment is needed. (3) Two red tests until a lead lands two lines outside this story's folders: `src/app/boot_stages.gd:60` adds `HitsSchema.new()` to `schemas` (else `app_prefilled_services_test` sees "no schema claims it" for both hits files), and `assets/text/en/harm.json` gives `harm.bodily.name` English words and a note (else `shipped_data_test.test_every_key_named_by_data_has_english_words` fails). (4) The starting kit table (rule 24) is left to story 020.


### Lead rulings (2026-12-13, after the build)

1. App loads `HitsSchema` (`src/app/boot_stages.gd` stage 2) and `assets/text/en/harm.json` gives `harm.bodily.name` its English words: both added by the lead, so `tests/integration/app` and `tests/integration/data` pass.
2. **AC-29's first half moves to story 020** (six stats and the starting kit), which already depends on heroes-and-party: the `ward_<kind>` stats and `hits_stats.json` need H&P's `StatDef` and `register_stats` (ADR-0018 Decision 3). Hits does not declare a provisional stats spec.
3. **The missing-ward-rows refusal (ADR-0018 Decision 7) moves to story 020** too, and needs a cross-table check in `src/core/data/` that can see every owner's `<slug>_stats` table and drop the kind; that loader change is owed to the data-and-text epic before 020.
4. With those moved, every clause left in this story is met. Status: Complete.
