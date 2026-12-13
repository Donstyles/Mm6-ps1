# Story 011: The schemas test builds every Schema and finds no schema fault

> **Epic**: Data catalogue and text
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (Platform `core/data`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Some mistakes are in the schema code, not the data: a mixed `one_of` list, an optional knobs field with no default, a cycle of knob limits, a `ref` to a non-key field. They must be caught by a test at commit time, never at a player's Boot (Decision 5 case e).

**GDD**: `docs/architecture/architecture.md` (§ 8.2)
**Requirement**: `TR-data-010`
*Registered 2026-12-13 by /create-stories; text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0007 Validation 9.*

**ADR Governing Implementation**: ADR-0007: Data, configuration and text
**ADR Decision Summary**: Every `Schema` builds with no arguments; a mixed `one_of`, an optional knobs field without a default, a cycle of knob limits and a `ref` to a field that is not an `ident` or `dotted_key` key are schema faults found by the schemas test (Decisions 4, 5).
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Finds `Schema` subclasses by scanning `src/` for scripts whose base is `Schema` (a test may list files).

**Control Manifest Rules (Foundation)**:
- Required: one `Schema` subclass per module folder. (ADR-0007 D2)

---

## Acceptance Criteria

*From ADR-0007 Validation 9:*

- [x] **GIVEN** every `Schema` subclass under `src/`, found by scanning, and four planted faulty test schemas (mixed `one_of`, optional knob without default, a two-knob limit cycle, a `ref` to a `number` field), **WHEN** `tests/unit/data/data_schemas_test.gd` runs, **THEN** each real schema builds with no arguments and has no fault, each planted schema is reported with its fault named, and a new `Schema` file added under `src/` is tested without editing the test.

---

## Implementation Notes

- Add `Schema.faults() -> PackedStringArray` (or equivalent) that the test reads; the catalog never runs it at Boot.
- Derive the set of schemas from the tree (skill-authoring rule 5); planted faults live in `tests/support/fixtures/`.

---

## Out of Scope

- Story 016: shipped data loading clean.

---

## Files

- `src/core/data/schema.gd` (`faults`)
- `tests/support/fixtures/faulty_schemas.gd`
- `tests/unit/data/data_schemas_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/data/data_schemas_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/data-and-text/story-009-knob-limits-from-other-knobs.md`, `production/epics/data-and-text/story-005-dotted-keys-and-references.md`
- Unlocks: `production/epics/data-and-text/story-016-shipped-data-and-text-load-clean.md`

---

## Implementation Notes (as built, 2026-12-13)

- `Schema.faults(others)` also reports a file id without the slug prefix and a lower limit above the upper. Real schemas are found from `ProjectSettings.get_global_class_list()` (classes under `res://src/` whose base chain reaches `Schema`), so the unit test does no file I/O.
