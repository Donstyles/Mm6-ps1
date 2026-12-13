# Story 010: The store reads out whole in a fixed order: a canonical dump where two stores holding the same things give the same text, character for character

> **Epic**: World state and object identity
> **Status**: Complete
> **Layer**: Foundation (`src/persistence/world_state/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 4
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (built; Complete)

## Context

Decision 12's guarantees are tested by comparing "the store's canonical dump" before and after a call: a failed read leaves it unchanged; a good read equals a read into a fresh store (ADR-0003 Validation Criterion 14; spike finding 14). GDD rule 39 asks the same for every test: the table of every kind and field, every record with every field, every set-aside entry, the makers' counts and the last report, in a fixed order; two stores that hold the same things read the same. The dump encodes each value by Decision 2's table, so a float is compared bit for bit and the save's body writer (system 27) can share the encoding.

**GDD**: `design/gdd/world-state-and-object-identity.md`, rule 39.
**Requirement**: none registered for this system yet (see story 001).

**ADR Governing Implementation**: ADR-0003: What a save can identify (Decision 2, "Written in the file as"; Decision 7, sorted keys; Decision 12, the canonical dump of finding 14; Validation Criterion 14)
**ADR Decision Summary**: Values are written by Decision 2's table (`float` as base64 of its 8 bytes, `Vector3` as three JSON numbers, `int` as a whole JSON number); keys are sorted; two writes of an unchanged store are byte-identical.
**ADR Version**: ADR-0003 2026-12-12 (amended 2026-12-13 and 2026-12-14, accepted 2026-12-14)
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic level)
**Engine Notes**: allowed members only (story 002): `JSON.stringify` (with `sort_keys`), `PackedByteArray.encode_double`, `Marshalls.raw_to_base64`. Check `JSON.stringify`'s `sort_keys` argument and its int output (`9007199254740991` written without a fraction, Last Verified 2026-12-13) against the 4.7.2 class reference.

**Control Manifest Rules (Foundation, Save store and save file)**:
- Required: `float` as base64 of its 8 bytes; JSON body with sorted keys. (ADR-0003 D2, D7)
- Forbidden: in `src/persistence/`, only the engine members of D9's table. (ADR-0003 D9)

---

## Acceptance Criteria

- [x] **GIVEN** two stores with the same registrations, filled with the same records through calls in two different orders, **THEN** `dump()` of each is the same string.
- [x] **GIVEN** a store holding `-0.0`, the smallest subnormal and `0.1` in `float` fields, **THEN** each appears in the dump as the base64 of its 8 bytes, and stores differing only in one bit of one float give different dumps; **AND** `9007199254740991` in an `int` field appears as `9007199254740991` with no fraction.
- [x] **GIVEN** a store, **THEN** `dump()` called twice gives the same string and changes nothing; the dump lists, in this order, the field table (kind, field, class, type, range, required), the records by id with their kind, place and fields by class, the removal marks, the makers' counts, the loaded-cell counts and the report lines.

---

## Implementation Notes

- Lead ruling needed: ADR-0003 names "a canonical dump" (finding 14) but gives no call. Default: `WorldState.dump() -> String`, `JSON.stringify` of a dictionary built with Decision 2's encodings and `sort_keys` true; a test seam and the read tests' oracle, never written to a file by the store.
- The set-aside joins the dump when system 27's read story adds the set-aside table.

---

## Out of Scope

- The save file's body (system 27), which may reuse the value encoding.

---

## Files

- `src/persistence/world_state/world_state.gd` (`dump`)
- `tests/unit/persistence/world_state_dump_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: the producer applied the QA lens; string equality of two dumps is the observable. The qa-lead agent was not run, per the coordinator's brief.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/persistence/world_state_dump_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] `tests/unit/persistence/world_state_dump_test.gd` created, 9 of 9 pass.

---

## Build notes (2026-12-14)

- Built: `WorldState.dump() -> String`, a JSON array of `[name, content]` sections in the stated order: `fields`, `required`, `records`, `removed`, `made_counts`, `loaded_cells` (each place's cells sorted), `report`. `JSON.stringify(sections, "", true, true)`: sorted keys, and `full_precision` so a `Vector3` part is written to the last bit of its widened double. Values by `_encoded`: `float` as base64 of `encode_double`, `Vector3` as `[x, y, z]`, `StringName` as text.
- Engine, probed on 4.7.2 (the engine reference does not cover these): `JSON.stringify(data, indent = "", sort_keys = true, full_precision = false)`; nested keys sorted; `9007199254740991` written whole. GDScript folds the literals `-0.0` and `0.0` into one constant and reads `4.9e-324` as 0, so the tests build those doubles from bytes with `decode_double`.
- `required` is its own section, after `fields`: a required mark is per (id, field), not per kind and field.
- Seen failing before the build: 9 script errors `Nonexistent function 'dump'`, exit 3 (the runner printed 9 passed). Breaks, each restored: keys unsorted failed `test_two_stores_filled_in_different_orders_give_the_same_dump`; a float as a decimal failed `test_each_float_appears_as_the_base64_of_its_eight_bytes` and `test_stores_differing_in_one_bit_of_one_float_give_different_dumps`; cells unsorted failed `test_each_section_holds_what_the_store_holds`; two sections swapped failed `test_dump_lists_its_seven_sections_in_the_stated_order`.
- Lead ruling needed: whether system 27's body writer also uses `full_precision` true for `Vector3` parts. Default: yes; the dump does now.

## Lead rulings (2026-12-14, after build)

1. System 27's body writer also uses `full_precision` true for `Vector3` parts, as the dump does.
2. `required` as its own section after `fields`: accepted.

## Dependencies

- Depends on: `story-009-clear-and-loaded-with-load-result.md`
- Unlocks: system 27's read and write stories (Validation Criterion 14)
