# Story 001: The engine's JSON facts the loader rests on hold on 4.7.2

> **Epic**: Data catalogue and text
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (Platform `core/data`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Every rule of the loader (the whole-number rule, the error line, `JsonScan`, never `has` on a JSON number) exists because of how the engine's JSON parser behaves. ADR-0007 measured that behaviour with probes; this story turns the probes into a suite that is re-run on every engine upgrade, so a changed engine shows first here and not as a wrong value in play.

**GDD**: `docs/architecture/architecture.md` (§ 8, Data; Platform module, no system GDD)
**Requirement**: `TR-data-001`
*Registered 2026-12-13 by /create-stories (Platform module, no GDD system of its own); text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0007 Validation 1 to 6.*

**ADR Governing Implementation**: ADR-0007: Data, configuration and text
**ADR Decision Summary**: JSON numbers arrive as `float`, so whole numbers are judged by value and compared only after conversion (Decision 4); the parser is `JSON.new().parse` and the error line is `get_error_line() + 1` (Decision 3).
**ADR Version**: 2026-12-12
**ADR status check**: Accepted; depends on ADR-0004 and ADR-0005, both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW (for these APIs; the engine as a whole HIGH)
**Engine Notes**: `JSON.new().parse`, `get_error_line`, `Array.make_read_only` are older APIs, measured in ADR-0007's probes, not sourced from `docs/engine-reference/`. ADR-0007 Verification Required (2): re-run this suite on every engine upgrade.

**Control Manifest Rules (Foundation)**:
- Required: parse with `JSON.new().parse`, report line `get_error_line() + 1`. (ADR-0007 D3)
- Required: whole-number rule: range-check the float before `int()`. (ADR-0007 D4)
- Forbidden: `has`, `in`, `find` or a dictionary key on an unconverted JSON number. (ADR-0007 D4)

---

## Acceptance Criteria

*From ADR-0007 Validation 1 to 6:*

- [x] **GIVEN** the pinned engine, **WHEN** `tests/unit/data/data_engine_json_test.gd` runs, **THEN** JSON numbers (array elements too) arrive as `float`; a repeated key keeps the last value, a trailing comma is accepted and a comment refused; an error on line 5 gives `get_error_line()` 4; 2^53 + 1 reads as 2^53 and `int()` of 1e400 gives the most negative 64-bit number; `0.4`, `0.05` and `3.75` from JSON equal the literals and `[1, 2, 4].has(4.0)` is false; and the expected-failure cases in `tests/support/selfcheck.sh` show a write to a read-only `Array`, to a sealed record, and reopening a seal each refused with an engine error.

---

## Implementation Notes

- A test that pins engine behaviour, not our code: it calls the engine directly and asserts the measured value, so a change on upgrade fails loudly.
- Item 6's errors make `tests/run.sh` exit 3, so those three cases live in `tests/support/selfcheck.sh` as expected failures (the selfcheck already holds that pattern for script errors). The sealed-record case uses a minimal record written in the ADR's form (`ActDef` example in Key Interfaces) under `tests/support/fixtures/`.
- No file I/O: every JSON text is a literal in the test.

---

## Out of Scope

- Story 004 and later: the loader's own use of these facts.

---

## Files

- `tests/unit/data/data_engine_json_test.gd`
- `tests/support/selfcheck.sh` (three expected-failure cases)
- `tests/support/fixtures/sealed_record_fixture.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/data/data_engine_json_test.gd` and the selfcheck cases, passing under `bash tests/run.sh` and `bash tests/support/selfcheck.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/data-and-text/story-003-load-all-file-outcomes.md`

---

## Implementation Notes (as built, 2026-12-13)

- `tests/run.sh` did not exit 3 on a `push_error` or an engine "Array is in read-only state" error (they print an `ERROR:` line and leave tests passing), contrary to what ADR-0007 Validation 6 assumes. `tests/run.sh` now exits 3 on any line starting `ERROR:` ("the engine wrote an error"). Three selfcheck cases cover it, through `tests/support/fixtures/refused_writes_fixture.gd` and `sealed_record_fixture.gd` (the fixture suite is not `*_test.gd`, so a normal run skips it).
- The engine-facts suite passed on first run (it pins existing behaviour); the new failing step was the selfcheck case.
