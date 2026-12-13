# Story 003: The shipped input files load clean and give every action exactly its default inputs

> **Epic**: Input and bindings
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (`src/input/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

The GDD's rule 4 table lists the actions and their contexts; rule 5's table their default inputs. The shipped `input_actions.json` must say exactly that, and pass its schema with nothing refused or held.

**GDD**: `design/gdd/input-and-bindings.md` (rules 4, 5; AC-04)
**Requirement**: `TR-input-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input; ADR-0007: Data, configuration and text
**ADR Decision Summary**: Default bindings are data, two slots per action per device kind, reserved inputs outside the slots (Decision 10); the shipped input files pass their schema with no STOP, REFUSED or CLAMPED entry (Validation 18).
**ADR Version**: ADR-0009 2026-12-13; ADR-0007 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Reads `res://assets/data/input/` (allowed in `tests/integration/`).

**Control Manifest Rules (Input, ADR-0009)**:
- Required: data lives in `assets/data/input/`. (ADR-0009 D10)

---

## Acceptance Criteria

*From Input AC-04 and ADR-0009 Validation 18:*

- [x] **GIVEN** the shipped `assets/data/input/` files loaded with `InputSchema`, **WHEN** every action's bindings are listed per device, **THEN** the report has no `STOP`, `REFUSED` or `CLAMPED` entry, each action of the GDD's rule 4 table exists in its contexts, and each has exactly the inputs of the rule 5 table in its two slots per device (the expected table written in the test from the GDD, one row per action).

---

## Implementation Notes

- The test's expected table is a fixture in `tests/fixtures/input/default_bindings_expected.gd` transcribed from GDD rules 4 and 5, so a change to either side shows.

---

## Out of Scope

- Data-and-text story 016: the all-files clean load (this is input's own, with the table check).

---

## Files

- `assets/data/input/input_actions.json` (as needed)
- `tests/fixtures/input/default_bindings_expected.gd`
- `tests/integration/input/input_shipped_data_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/input/input_shipped_data_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/input/story-002-input-data-is-checked-at-load.md`
- Unlocks: None

---

## Implementation Notes (as built, 2026-12-13)

- Test: `tests/integration/input/input_shipped_data_test.gd`; fixture `tests/fixtures/input/default_bindings_expected.gd` transcribed from rules 4 and 5 (written in the same step as the data, so the test was not watched failing first). Face buttons by position: bottom `pad:a`, right `pad:b`, left `pad:x`, top `pad:y`; View `pad:back`; Menu `pad:start`; left Alt and Shift are `key:Alt@left`, `key:Shift@left`.
