# Story 010: The shipped mode table holds the combat room's six modes with rule 11's values

> **Epic**: Frame loop, clocks and modes
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (system 6 Game flow; data)
> **Type**: Config/Data
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Boot story 011 needs Boot and Loading rows in the shipped data, and later milestones need Exploring, Pause, the stand-in Defeat and Notice. Ruling R60 fixes the combat room at exactly six modes. The Title row is not here: it is added by its owner, system 35 (`production/epics/title-screen/EPIC.md`), as rule 12 says ("adding a mode is data plus an owner").

**GDD**: `design/gdd/game-flow.md` (rule 11 table, 11a, 11b; AC-12)
**Requirement**: `TR-flow-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time)*

**ADR Governing Implementation**: ADR-0007: Data, configuration and text; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0007: a module's data is JSON under `res://assets/data/<slug>/`, checked by its schema at Boot. ADR-0004 Appendix: `ModeRow` fields; Decision 9: Pause's and Defeat's `choices` are their rows' (`resume`, `quit`; `try_again`, `quit`).
**ADR Version**: ADR-0007 2026-12-12; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic rating; this story uses no post-cutoff API)
**Engine Notes**: None: data only.

**Control Manifest Rules (Foundation)**:
- Required: gameplay values in data, never code. (Coding standards; ADR-0005 D1)
- Required: a refused required file stops Boot. (ADR-0007 D2)

---

## Acceptance Criteria

*From GDD AC-12:*

- [x] **GIVEN** the shipped `assets/data/flow/` files loaded through `FlowSchema` with no fault, **WHEN** the mode rows are listed, **THEN** there are exactly six, Boot, Loading, Exploring, Pause, Defeat and Notice, each with exactly rule 11's kind, pause level, input context, may-be-entered-from list, pause-menu flag and priority; Defeat has the phases Watching then Menu with contexts Watching then Menu, plates true then false, and priority 90; Notice has priority 95; and the knobs file holds the Tuning Knobs table's current values.

---

## Implementation Notes

*Derived from the GDD's rule 11 table and ADR-0004 Appendix:*

- Write the two JSON files with the versions `FlowSchema` declares; `entered_from` uses `&"launch"`, `&"any_with_pause_menu"` and `&"any_but_boot"` where rule 11 says "Launch only", "Any mode that allows the pause menu" and "Every mode except Boot".
- Boot's and Loading's entered-from lists name Title though the Title row is added by system 35; a reference to a mode not present is handled as `FlowSchema` declares (check with the data-and-text epic's reference rules; a refusal here would stop Boot).
- The test is a smoke check plus the listing assertion; record it in `production/qa/smoke-[date].md` as a Config/Data story requires.

---

## Out of Scope

- The Title row: `production/epics/title-screen/EPIC.md`. The test-only rows: `tests/support/factories/flow_factory.gd` (story 006).

---

## Files

- `assets/data/flow/flow_tuning.json`
- `assets/data/flow/flow_modes.json`
- `tests/unit/flow/flow_shipped_modes_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Config/Data
**Required evidence**: smoke check pass (`production/qa/smoke-*.md`), with `tests/unit/flow/flow_shipped_modes_test.gd` passing under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-009-flow-schema-reads-knobs-and-modes.md`
- Unlocks: `production/epics/boot-and-composition-root/story-010-boot-stages-2-to-6-in-order.md`, `production/epics/frame-loop-and-modes/story-013-launch-leaves-boot-for-title-or-loading.md`

---

## Implementation Notes (as built, 2026-12-13)

- `assets/data/flow/flow_tuning.json` (the GDD's six values) and `flow_modes.json` (the six combat-room rows in rule 11's order: boot, loading, exploring, pause, defeat, notice). Defeat omits `context` (its phases carry the contexts); Pause and Defeat carry their `choices`. Boot's and Loading's lists name Title and Crossing, which load clean (entries are not cross-checked until story 033).
- `flow_shipped_modes_test.gd` loads the real files with every module's schema (core, settings, input, flow) so no file is unclaimed; it checks the six ids, rule 11's values against `FlowFactory`, Defeat's phases and the knobs.
- Smoke record: `production/qa/smoke-2026-12-13-flow-data.md`.
- Test-first: failed before the files existed (no records).
