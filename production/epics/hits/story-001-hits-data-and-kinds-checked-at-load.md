# Story 001: Hits' knobs and kinds of harm are checked at load, and a kind added twice is refused

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: the data-and-text epic's `DataCatalog`, schema and `extra_rows_file` (`src/core/data/`, built); `FakePartyStats` (`tests/support/fakes/fake_party_stats.gd`, present)
- Unlocks: `production/epics/hits/story-002-a-strike-outside-its-limits-is-refused.md`, `production/epics/hits/story-004-quality-by-formulas-3-and-4.md`
