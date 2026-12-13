# Story 008: A bad value gets its declared outcome, and the loader never guesses cases a to c

> **Epic**: Data catalogue and text
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (Platform `core/data`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Each field says what a bad value does: refuse the row, hold the number to its range, only report, or refuse the file (Decision 5). The three cases the loader must not guess here: an optional file that is malformed is treated as absent; a wrong kind is never clamped or rounded; "no limit" has one spelling.

**GDD**: `docs/architecture/architecture.md` (§ 8.2)
**Requirement**: `TR-data-008`
*Registered 2026-12-13 by /create-stories; text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0007 Validation 10 a to c, with Decision 5's four outcomes.*

**ADR Governing Implementation**: ADR-0007: Data, configuration and text
**ADR Decision Summary**: `REFUSE_ROW`, `CLAMP` (right kind only), `REPORT` (kept; skipped when `ship_build` is true) and `REFUSE_FILE`; defaults when no `on_bad` is given: `REFUSE_FILE` in a knobs file, `REFUSE_ROW` in a table; case a: an optional malformed file is empty or takes its declared defaults with one `REFUSED`; case b: a wrong kind is never clamped; case c: no limit is `WHOLE_LIMIT` (Decision 5).
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: None.

**Control Manifest Rules (Foundation)**:
- Required: a bad value is REFUSE_ROW, CLAMP, REPORT or REFUSE_FILE; defaults are stated rules or other knobs, never a literal tuning value in code. (ADR-0007 D5)

---

## Acceptance Criteria

*From ADR-0007 Validation 10 a to c:*

- [x] **GIVEN** test schemas with `CLAMP`, `REPORT` and default fields, **WHEN** `load_all` runs, **THEN** (a) an optional table that is not JSON loads empty with one `REFUSED` and `stops_boot()` false; (b) a fraction in a required `whole` knob under `CLAMP` refuses that knobs file and a word in a `CLAMP` number of a table refuses only that row, neither clamped; (c) `WHOLE_LIMIT` as `hi` refuses 2^53; a right-kind number out of range under `CLAMP` is held to the nearer limit with one `CLAMPED`; and a `REPORT` value is kept with one `REPORTED` entry when `ship_build` is false and no entry when it is true.

---

## Implementation Notes

- An optional knobs file must declare a default per field (story 011 checks it); case a gives it those defaults.
- `FieldSpec.on_bad(Bad.CLAMP | Bad.REPORT)`, `optional(default)`, `optional_from_knob(file, knob)`.
- `ship_build` is `not OS.is_debug_build()`, passed by App (boot story 010), never read inside the catalog.

---

## Out of Scope

- Story 009: cases d and e (knob limits).
- Story 010: case f (`nullable()`).

---

## Files

- `src/core/data/data_catalog.gd`, `field_spec.gd`
- `tests/unit/data/data_bad_values_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/data/data_bad_values_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/data-and-text/story-004-field-kinds-take-good-and-refuse-bad.md`
- Unlocks: `production/epics/data-and-text/story-009-knob-limits-from-other-knobs.md`

---

## Implementation Notes (as built, 2026-12-13)

- A `REPORT` value out of range is kept as is; for a `whole` it is held to plus or minus `WHOLE_LIMIT` before `int()` so an enormous value cannot wrap. A `CLAMP` or `REPORT` on a wrong-kind value does nothing special: the default outcome applies (case b).
- In a knobs file a wrong value with a declared default keeps the default and gives one `REFUSED` entry; with none, `STOP` if required, else `REFUSED` and the file is read as its defaults.
