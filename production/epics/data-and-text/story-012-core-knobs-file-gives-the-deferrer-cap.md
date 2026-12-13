# Story 012: The core knobs file loads and gives the Deferrer its cap

> **Epic**: Data catalogue and text
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (Platform `core/data`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

ADR-0007's Migration Plan makes `core_knobs.json` the first shipped data file. It holds `deferred_calls_max` (1000), which boot story 010 reads at the end of stage 2 to build the `Deferrer` (technical director's ruling, 2026-12-13; architecture § 8.1). This is the first real `Schema` and record, and the model every module's first data story copies.

**GDD**: `docs/architecture/architecture.md` (§ 8.1, "The deferrer's cap")
**Requirement**: `TR-data-011`
*Registered 2026-12-13 by /create-stories; text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0007 Migration Plan's first file and ADR-0006 Decision 8's data cap.*

**ADR Governing Implementation**: ADR-0007: Data, configuration and text; ADR-0006: Event architecture (the cap's meaning); ADR-0005: State and dependency injection (A1 to A3)
**ADR Decision Summary**: A knobs file `{"schema": 1, "knobs": {...}}` declared by its module's `Schema`, built by App with no arguments, becomes one sealed record App casts with `as` (ADR-0007 Decisions 1, 2, 7); the Deferrer's `deferred_calls_max` is data, 1000 (ADR-0006 Decision 8).
**ADR Version**: ADR-0007 2026-12-12; ADR-0006 2026-12-12; ADR-0005 2026-12-12
**ADR status check**: all Accepted (ADR-0005 names ADR-0003 for its save parts only, not used here). Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: None.

**Control Manifest Rules (Foundation)**:
- Required: every tuning value at `res://assets/data/<slug>/<slug>_<name>.json` with a whole `schema`. (ADR-0007 D1)
- Required: modules receive sealed records, never the catalog. (ADR-0005 D2; ADR-0007 D7)
- Test rule: tests use factories in `tests/support/factories/`. (ADR-0007 D12)

---

## Acceptance Criteria

*From ADR-0007 Migration Plan and Decision 7; ADR-0006 Decision 8:*

- [x] **GIVEN** `CoreSchema` (slug `core`) declaring the required knobs file `core_knobs` with `deferred_calls_max` a `whole` from 1 to 100000, **WHEN** `load_all` runs on a `MemoryDataSource` holding `DataFixtures.minimal_files(&"core")`, **THEN** `knobs(&"core_knobs") as CoreKnobs` is a sealed record with `deferred_calls_max` 1000 and no report entry; with the file missing `stops_boot()` is true; with the value `0` the file is refused (no `on_bad`, so `REFUSE_FILE`); and `CoreKnobsFactory.defaults()` returns the same values for other modules' tests.

---

## Implementation Notes

- Files: `src/core/data/core_schema.gd` (`class_name CoreSchema extends Schema`), `src/core/data/core_knobs.gd` (record), `assets/data/core/core_knobs.json` (`{"schema": 1, "knobs": {"deferred_calls_max": 1000}}`).
- The range 1 to 100000 is a proposal for a cap with no GDD range; it refuses the file rather than holding, because a wrong cap is a shipped-data fault. Named here as Decision 5's default (Implementation Guideline: "An outcome the GDD leaves silent takes Decision 5's default, named in the story").
- `CoreKnobsFactory` in `tests/support/factories/core_knobs_factory.gd` (named by ADR-0005's example `CoreKnobsFactory.defaults().deferred_calls_max`).
- Ownership: the events-and-wiring epic owns `Deferrer`; this story owns the data file and record only.

---

## Out of Scope

- Boot story 010: building the `Deferrer` from it.
- Story 016: the shipped file passing in the integration test.

---

## Files

- `src/core/data/core_schema.gd`, `src/core/data/core_knobs.gd`
- `assets/data/core/core_knobs.json`
- `tests/support/factories/core_knobs_factory.gd`, `tests/support/factories/data_fixtures.gd` (core entry)
- `tests/unit/data/data_core_knobs_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/data/data_core_knobs_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/data-and-text/story-006-records-are-typed-and-sealed.md`, `production/epics/data-and-text/story-008-bad-values-get-their-outcome.md`
- Unlocks: `production/epics/boot-and-composition-root/story-010-boot-stages-2-to-6-in-order.md`

---

## Implementation Notes (as built, 2026-12-13)

- Range 1 to 100000 and `REFUSE_FILE` as proposed. `CoreKnobsFactory.defaults()` holds the literal 1000 (test support), the shipped file the same.
