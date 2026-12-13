# Story 003: `FieldWriter.set_field` checks every value when it is set: the exact type, whole numbers within plus or minus 2^53 or the field's range, finite floats and vectors; a refusal names the field and changes nothing

> **Epic**: World state and object identity
> **Status**: Complete
> **Layer**: Foundation (`src/persistence/world_state/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 4 (pulled forward for world-structure story 014)
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-13 (built test-first; 9 of 9 tests pass)

## Context

A bad value never enters the store: the store checks every value when it is set and refuses, naming the field, anything that does not fit (ADR-0003 Decision 2). `set_field` never converts: an `int` for a `float` field, or a `String` for a `StringName`, is refused. Whole numbers are refused below -2^53 or above 2^53, by two comparisons and never by an absolute value, since `absi` of the most negative 64-bit int is negative in 4.7.2 and the first form let it through. A field with a registered range (the master seed's `[0, 2^53 - 1]`, Decision 12) is checked against it. NaN and both infinities are refused, for `float` fields and for every part of a `Vector3`.

`set_field(id, kind, field, value) -> bool` (false and a report line when refused, Key Interfaces). A set on an id with no record makes the record of that kind (a thing with no record starts fresh, Decision 6); the record's `place` is story 004's rule.

**GDD**: `design/gdd/world-state-and-object-identity.md`, rule 15 ("a value is checked when it is written").
**Requirement**: none registered for this system yet (see story 001).

**ADR Governing Implementation**: ADR-0003: What a save can identify (Decision 2, the six types and their checks; Decision 12, the `int` range; Key Interfaces `FieldWriter.set_field`; Validation Criterion 7, its `set_field` half, and Criterion 14, the master seed's ends)
**ADR Decision Summary**: Six types, each checked on set; no conversion; `int` within plus or minus 2^53 or its registered narrower range; `float` finite; `Vector3` three finite parts; a refused set returns false with a line naming the field.
**ADR Version**: ADR-0003 2026-12-12 (amended 2026-12-13 and 2026-12-14, accepted 2026-12-14)
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic level)
**Engine Notes**: `is_finite`, `is_nan`, `is_inf` on floats; `typeof` for the exact type. `TYPE_STRING` and `TYPE_STRING_NAME` are told apart by `typeof`, not by `is`. Check these against the 4.7.2 class reference before relying on them (VERSION.md).

**Control Manifest Rules (Foundation, Save store and save file)**:
- Required: `set_field` checks and never converts. (ADR-0003 D2)
- Required: `int` within plus or minus 2^53 or its registered range. (ADR-0003 D2, D12)

---

## Acceptance Criteria

- [x] **GIVEN** a kind `probe` registered with one field of each type (`b: bool`, `i: int`, `f: float`, `s: String`, `n: StringName`, `v: Vector3`), **WHEN** each is set to a fitting value on `gorge/probe/1`, **THEN** each `set_field` returns true, logs no fault, and the record holds the value with its type (`typeof` equal to the field's type).
- [x] **GIVEN** the same fields, **THEN** each of these returns false, leaves the record exactly as it was (no record made if there was none), adds one report line naming `probe` and the field, and logs one fault: `NAN`, `INF` and `-INF` for `f`; `Vector3(NAN, 0, 0)` and `Vector3(0, INF, 0)` for `v`; `9007199254740993` (2^53 + 1), `-9007199254740993`, `-9223372036854775808` (the most negative 64-bit int) and `9223372036854775807` for `i`; `1` for `f`, `1.0` for `i`, `"x"` for `n`, `&"x"` for `s`, `0` for `b`.
- [x] **GIVEN** `chance.master_seed` registered with range `[0, 9007199254740991]`, **THEN** `0` and `9007199254740991` are accepted and `-1` and `9007199254740992` (2^53) are refused, each by name; **AND** for an `int` field with no range, `9007199254740992` (2^53) and `-9007199254740992` are accepted.
- [x] **GIVEN** a field name not registered for the kind (`probe.missing`), or a kind not registered at all, **THEN** `set_field` returns false with one report line naming it and changes nothing.

---

## Implementation Notes

- The `int` test is `value < -(1 << 53) or value > (1 << 53)`, never `absi(value) > ...` (Decision 2).
- The report the refusal lines go into is the store's own report, emptied by `clear()` (story 009) and moved into by a read (system 27).
- Lead ruling needed: ADR-0003 says a refused set gives "a report line", and the control manifest's Test Rules say a fault logged in a test fails it. Default: a refused set is a misuse, so it writes one line in the store's report and logs one fault through `logger`; tests of refusals assert the fault count.
- Lead ruling needed: GDD rule 15 caps a text field at `saved_text_max` (256) characters; ADR-0003 has no cap. Default: no length check in this story; the GDD's knobs come with their own story (EPIC Producer decision 4).

- Built (2026-12-13): the reads `WorldState.record(id) -> Dictionary` (a deep copy, `{}` when there is none) and `WorldState.report() -> Array[String]` (a copy) let the tests see the record and the report before story 004's `get_field`. A record made by `set_field` has `place` `&""` until story 004 sets its rule. A refusal's line reads `set_field refused: <kind>.<field> on '<id>': <why>` and the same text is the fault. `set_field` through a writer this store did not make logs one fault and writes no report line (changed by story 005, so the call changes nothing in the store); the per-kind owner check stays with story 005. Every test value is a boundary value from the story; the most negative int is written `-9223372036854775807 - 1`.

---

## Out of Scope

- The writer refusing kinds not registered through it, and the stored-kind check (story 005).
- A non-finite value forced into the store stopping the save (Validation Criterion 7, its save half): system 27's write story.

---

## Files

- `src/persistence/world_state/world_state.gd` (the value checks, the record table, the report)
- `src/persistence/world_state/field_writer.gd` (`set_field`)
- `tests/unit/persistence/world_state_set_field_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: the producer applied the QA lens; the refused values are Validation Criterion 7's own list plus the type swaps, each a boundary value where the exact number is the point. The qa-lead agent was not run, per the coordinator's brief.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/persistence/world_state_set_field_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: 9 tests, 9 passed (`bash tests/run.sh world_state_set_field`)

---

## Dependencies

- Depends on: `story-001-state-class-and-field-registration.md`, `story-002-persistence-barred-call-check.md`
- Unlocks: `story-004-ids-records-and-reads.md`, `story-005-a-writer-writes-only-its-own-kinds.md`; world-structure `story-014-store-collect-and-place-tasks.md` (`game/world.place`)
