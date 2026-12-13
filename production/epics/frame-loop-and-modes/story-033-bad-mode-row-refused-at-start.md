# Story 033: A mode row with no pause level or an unknown input context is refused at start and named in the report

> **Epic**: Frame loop, clocks and modes
> **Status**: Complete (named in the report; row not dropped, see notes)
> **Layer**: Foundation (system 6 Game flow, `src/flow/`)
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Adding a mode is data plus an owner (rule 12), so a bad row must be caught when data is read, not when a player first reaches it. The input-context check is a cross-file check against Input's contexts, which the data-and-text epic's catalogue runs at step 5.

**GDD**: `design/gdd/game-flow.md` (rules 2, 12; AC-02)
**Requirement**: `TR-flow-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time)*

**ADR Governing Implementation**: ADR-0007: Data, configuration and text; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0007 Decision 6: `load_all` checks tables row by row, then cross-file checks (step 5: "Game flow's modes against Input's contexts") through `Schema.check_across`; a refused row is not in the records and is named in the `ValidationReport`. ADR-0004 Decision 9: a request for an unknown mode is refused "unknown mode".
**ADR Version**: ADR-0007 2026-12-12; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: None.

**Control Manifest Rules (Foundation)**:
- Required: one `Schema` subclass per module folder. (ADR-0007 D2)
- Required: unit tests use `MemoryDataSource`, no file I/O. (ADR-0007 D12)

---

## Acceptance Criteria

*From GDD AC-02:*

- [ ] **GIVEN** `MemoryDataSource` mode data with one test row missing its pause level and another with input context "Flying" (not one of Input's), **WHEN** `load_all` runs with `FlowSchema` and Input's schema, **THEN** neither row is in Game flow's `Array[ModeRow]`, the report names each row and its fault, and a request to enter either is refused "unknown mode".

---

## Implementation Notes

*Derived from ADR-0007 Decision 6:*

- `FlowSchema.check_across` reads Input's context list through the `DataView` (never Input's code).
- Missing a required field is a row refusal per the row's `RowSpec`.

---

## Out of Scope

- Input's own schema: `production/epics/input/EPIC.md`.

---

## Files

- `src/flow/flow_schema.gd`
- `tests/unit/flow/flow_bad_mode_row_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/flow/flow_bad_mode_row_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] `tests/unit/flow/flow_bad_mode_row_test.gd` passes under `bash tests/run.sh`.

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-009-flow-schema-reads-knobs-and-modes.md`; across epics, the input contexts schema story of `production/epics/input/EPIC.md` and `check_across` in `production/epics/data-and-text/EPIC.md` (no stories yet)
- Unlocks: None

## Completion Notes

Seen-failing (before code): `FAIL ...flow_bad_mode_row_test.gd::test_a_mode_with_a_context_input_does_not_have_is_named_in_the_report  line 55: expected 1, got 0` and `test_a_phase_context_input_does_not_have_is_named_too  line 63: expected 1, got 0`. The missing-level test passed at once (the schema already refuses it); broken on purpose by making `level` optional: `line 45: expected 1, got 2`, restored.
Built: `FlowSchema._check_contexts` (a `check_across`), reading Input's contexts as the union of the `contexts` of `input_actions` rows through the `DataView`, plus `blocked`; skipped when Input has no rows.
OPEN QUESTIONS FOR A LEAD: (1) A cross-file check cannot drop a row: `DataCatalog._run_across` only reports (and its sink is STOP-level), so an unknown-context row is named in the report but stays in `Array[ModeRow]`, so "a request to enter it is refused unknown mode" is NOT yet met for that case. Meeting it needs catalog support (an across refusal that removes the row), which is in `src/core/data/`, not this story. (2) `blocked` is a mode context but no Input action lists it; I allow it by a constant in FlowSchema. Is Blocked an Input context that the data should name?

**Lead rulings, 2026-12-13:** the builder's choices are accepted. The gap stays open: a mode row
with an unknown input context is named in the report but not dropped, because
`DataCatalog._run_across` only reports. A data-and-text follow-up lets a `check_across` refuse
rows; until then this story's "refused as unknown mode" holds for missing levels only. The
`blocked` context is allowed by a constant in `FlowSchema` for now; Input's data may name it later.
