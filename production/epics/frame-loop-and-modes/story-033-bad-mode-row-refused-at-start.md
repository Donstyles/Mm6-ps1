# Story 033: A mode row with no pause level or an unknown input context is refused at start and named in the report

> **Epic**: Frame loop, clocks and modes
> **Status**: Ready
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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-009-flow-schema-reads-knobs-and-modes.md`; across epics, the input contexts schema story of `production/epics/input/EPIC.md` and `check_across` in `production/epics/data-and-text/EPIC.md` (no stories yet)
- Unlocks: None
