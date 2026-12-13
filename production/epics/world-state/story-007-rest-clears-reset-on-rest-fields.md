# Story 007: `rest(kinds)` clears the reset-on-rest fields of the writer's own kinds and nothing else

> **Epic**: World state and object identity
> **Status**: Complete
> **Layer**: Foundation (`src/persistence/world_state/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 4
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-13 (built test-first; 7 of 7 tests pass)

## Context

Reset-on-rest fields are written to every save and cleared by `rest(kinds)`, which the owner of those kinds calls when it decides a rest resets them (ADR-0003 Decision 3). Rest shrines (15) only announces a rest; Creature population (47) decides what it resets. Clearing puts a field back to its default (GDD rule 16), that is, the field is no longer in the record and `get_field` gives the caller's default. Kept-for-good and lost-on-unload fields, other kinds, and the makers' counts are untouched.

**GDD**: `design/gdd/world-state-and-object-identity.md`, rules 16 and 25.
**Requirement**: none registered for this system yet (see story 001).

**ADR Governing Implementation**: ADR-0003: What a save can identify (Decision 3, "Reset on rest"; Key Interfaces `FieldWriter.rest(kinds: Array[StringName])`)
**ADR Decision Summary**: `rest(kinds)` clears the REST fields of the named kinds, only kinds registered through the writer; the counts are never reset.
**ADR Version**: ADR-0003 2026-12-12 (amended 2026-12-13 and 2026-12-14, accepted 2026-12-14)
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic level); plain data
**Engine Notes**: none.

**Control Manifest Rules (Foundation, Save store and save file)**:
- Required: every saved field is registered with a class (KEPT, REST, UNLOAD). (ADR-0003 D2, D3)

---

## Acceptance Criteria

- [x] **GIVEN** kind `creature` with `dead: bool` (REST), `slain_for_good: bool` (KEPT) and `stood: Vector3` (UNLOAD), and two records with all three set, **WHEN** its writer calls `rest([&"creature"])`, **THEN** `dead` reads the caller's default on both, `slain_for_good` and `stood` keep their values, and both records still exist with their kind and place.
- [x] **GIVEN** the same and a kind `shrine` with a REST field owned by the same writer, **THEN** `rest([&"creature"])` leaves `shrine`'s REST fields as they were; **AND** the makers' counts table is the same before and after.
- [x] **GIVEN** `rest([&"creature", &"lever"])` where `lever` is another writer's, **THEN** the whole call is refused with one report line naming `lever` and nothing is cleared; **AND** `rest([])` changes nothing and logs nothing.

---

## Implementation Notes

- Lead ruling needed: ADR-0003 does not say whether a `rest` naming one foreign kind among its own clears the own kinds. Default: the whole call is refused, so a mistaken list is seen at once rather than half applied (ADR-0003 Decision 6's "applied whole" spirit).
- Lead ruling needed: a record whose fields are all cleared by `rest`. Default: it stays, with its kind and place and no fields (it still says the thing exists); only `unload_place` removes records (story 008).
- Clearing "by region or time" (Decision 3) is 47's choice of which kinds and when; this call clears by kind only, as Key Interfaces gives it.

- Built (2026-12-13): `WorldState._rest_through` checks every named kind against the writer first (story 005's refusal, unchanged: one line naming every foreign kind, one fault, false), and only then empties the `rest` table of every record whose kind is named. Removal marks are not records and are untouched; a record left with no field stays with its kind and place; the makers' counts are not read or written. `rest([])` returns true and logs nothing. The scan is over all records per call (a rest is an event, not per frame). Returns `bool` as ruled for story 005.

---

## Out of Scope

- A record restored from the set-aside coming back with its REST fields cleared (Decision 3; system 27's read story).
- Who calls `rest` and when (systems 15 and 47).

---

## Files

- `src/persistence/world_state/field_writer.gd` (`rest`)
- `src/persistence/world_state/world_state.gd` (clearing by class)
- `tests/unit/persistence/world_state_rest_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: the producer applied the QA lens; three fixed records, one call, field-by-field reads. The qa-lead agent was not run, per the coordinator's brief.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/persistence/world_state_rest_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: 7 tests, 7 passed (`bash tests/run.sh world_state_rest`)

---

## Dependencies

- Depends on: `story-005-a-writer-writes-only-its-own-kinds.md`, `story-006-make-hands-out-ids-never-used-again.md` (the counts table it leaves untouched)
- Unlocks: Rest shrines (15) and Creature population (47), when designed
