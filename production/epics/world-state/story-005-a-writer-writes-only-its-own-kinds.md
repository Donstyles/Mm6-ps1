# Story 005: A writer writes only its own kinds: `set_field`, `clear_field`, `remove` and `set_place` refuse a kind not registered through the writer, a kind other than the stored one, and a writer the store did not make

> **Epic**: World state and object identity
> **Status**: Complete
> **Layer**: Foundation (`src/persistence/world_state/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 4 (pulled forward for world-structure story 014)
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-13 (built test-first; 18 of 18 tests pass)

## Context

`FieldWriter` is the store's write capability, made only by `register` (ADR-0005 Decision 4). Each call refuses, with a report line, a kind not registered through it, so an owner writes only its own fields. The writer checks the record's **stored** kind: `set_field`, `remove` or `set_place` naming a kind other than an existing record's is refused. On an id with no record, `set_place` makes the record of that kind and `remove` makes its removal mark of that kind, so a placed item picked up before any write stays gone; `clear_field` then does nothing, with no refusal and no line. The store keeps the identity set of the writers it made and refuses a call through any other (GDScript cannot stop `FieldWriter.new()`), and `clear()` keeps that set (ADR-0003 Key Interfaces; Review record CL-1, 3c, 3d).

World structure moves `game/world`'s field `place` with `set_field`; every other traveller's owner moves its record's `place` with `set_place` in answer to `place_change_began` (ADR-0008 Decision 9). Story 014 of world structure tests that pair against this one.

**GDD**: `design/gdd/world-state-and-object-identity.md`, rules 18 and 36.
**Requirement**: none registered for this system yet (see story 001).

**ADR Governing Implementation**: ADR-0003: What a save can identify (Key Interfaces `FieldWriter`: `set_field`, `clear_field`, `remove`, `set_place`, the stored-kind check, the writers' identity set; Implementation Guidelines "A system must never write another system's fields"; Validation Criterion 14, its writer half); ADR-0005: State and dependency injection (Decision 4; Decision 3 rule 4; Validation 8, the `FieldWriter` half)
**ADR Decision Summary**: ADR-0003: a writer writes only kinds registered through it; a wrong or foreign kind, a kind other than the stored one, and a writer the store did not make are refused with a line; on no record, `remove` and `set_place` make a record of the named kind, `clear_field` does nothing. ADR-0005: the writer is a capability; an adapter holds `Callable`s, never its owner.
**ADR Version**: ADR-0003 2026-12-12 (amended 2026-12-13 and 2026-12-14, accepted 2026-12-14); ADR-0005 2026-12-12 (amended 2026-12-13)
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic level)
**Engine Notes**: `WeakRef` (`weakref()`) for the clean-end check, as boot story 013.

**Control Manifest Rules (Foundation)**:
- Required: each owner writes only through the `FieldWriter` that `register` returned. (ADR-0003 Key Interfaces)
- Required: a capability is an object App hands you; never pass it on, store it elsewhere or make one. (ADR-0005 D4)
- Forbidden: no system writes another system's fields. (ADR-0003 Guidelines)

---

## Acceptance Criteria

- [x] **GIVEN** writer A registered `door` and writer B registered `lever`, **THEN** A's `set_field("gorge/lever/1", &"lever", "pulled", true)`, `clear_field`, `remove("gorge/lever/1", &"lever")`, `set_place(..., &"lever", ...)` and `rest([&"lever"])` are each refused with one report line naming `lever` and change nothing; `ids_by_kind(&"lever")` is the same before and after (ADR-0005 Validation 8).
- [x] **GIVEN** `game/party#drop#3` stored with kind `item` (A registered `item` and `crate`), **THEN** A's `set_field`, `remove` and `set_place` naming `crate` for that id are refused with one line naming both kinds, and the record is unchanged.
- [x] **GIVEN** no record for `gorge/chest/1`, **WHEN** A calls `remove("gorge/chest/1", &"chest")`, **THEN** the store holds a removal mark of kind `chest` for that id: `ids_by_kind(&"chest")` lists it, `is_removed("gorge/chest/1")` is true, and a later `set_field` on it is refused with a line; **AND** `set_place("game/party#drop#1", &"item", &"vale")` on no record makes that record in place `vale`; **AND** `clear_field("gorge/chest/2", "open")` on no record returns with no line, no fault and no record made.
- [x] **GIVEN** a placed record `gorge/door/1`, **THEN** `set_place("gorge/door/1", &"door", &"vale")` is refused with a line (a placed thing's place is its id's); **GIVEN** a made record, `set_place` moves it, and `ids_in_place` of the old place no longer lists it while the new one does.
- [x] **GIVEN** a `FieldWriter.new()` made by a test, and a writer made by a second store, **THEN** every write through either changes neither store and logs one fault per call; **AND** after the test drops the store and its writers, a `WeakRef` to each is empty (no reference cycle between store and writer).

---

## Implementation Notes

- The writer holds `Callable`s of the store's methods and passes itself; the store checks it against its identity set (ADR-0005 Decision 3 rule 4: a stored method `Callable` keeps nothing alive; a `var` back would be a cycle).
- Lead ruling needed: ADR-0003 gives `remove(id, kind)` and a "removal mark" but no read for it, while GDD rule 35 asks "whether the thing's record was removed for good" and every owner that builds a placed thing must skip a removed one. Default: add `WorldState.is_removed(id: String) -> bool`, a read for any holder; the technical director lists it in ADR-0003's Key Interfaces at its next revision.
- Lead ruling needed: GDD rule 36 keeps a removal by id alone (any later kind stays removed); ADR-0003 keeps it by (id, kind) and the GDD lists the change as an Open Question. Default: ADR-0003's (id, kind), since the ADR binds code; the GDD's change waits for the technical director.
- Lead ruling needed: `set_place` on a placed id. ADR-0003 says a placed thing's place is its id's; GDD rule 12 says a placed thing never leaves its home area as itself. Default: refused with a line, as in criterion 4.

- Built (2026-12-13): a removal mark is kept apart from the records (`WorldState._removed`, id to kind), so `record(id)` is `{}` for a removed thing, `get_field` gives the default, `ids_by_kind` lists the mark, `ids_in_place` never does (a removed thing is never built) and an id is a record or a mark, never both. `remove` of an existing record drops its fields and keeps the mark; removing a marked id again with its kind is a no-op returning true. `set_field` and `set_place` on a removed id are refused with a line. `clear_field`, `remove`, `set_place` and `rest` return `bool` (ADR-0003 gives no return type): false when refused. `clear_field` on a record whose field is not registered for its kind is refused with a line. `set_place` also refuses a place no place can be named (`&""`, `game`, holding `/` or `#`) and a malformed id; `remove` refuses a malformed id. `rest` here only refuses (a list naming any foreign kind is refused whole, one line naming every foreign kind); an accepted `rest` clears nothing until story 007. A call through a writer this store did not make now logs one fault and writes no report line (story 003 had written a line too), so it changes nothing in the store; the second-store case is tested by calling the store's `_..._through` entries with the other store's writer, since a writer's own calls go only to the store that made it. Refusal lines read `<call> refused: <kind or kind.field> on '<id>': <why>`; a stored-kind refusal's why is `the record's kind is '<stored>', not '<named>'`. The clean-end test compares each `WeakRef` to null without printing it: a deliberate store-writer cycle made the old `assert_null` print the cyclic object without end (a 5 GB log).

---

## Out of Scope

- `make` (story 006), `rest` clearing (story 007); here `rest` only refuses a foreign kind.
- The per-module writer tests of ADR-0005 Validation 8 for each saving module (their own epics).

---

## Files

- `src/persistence/world_state/field_writer.gd` (`clear_field`, `remove`, `set_place`, the kind checks)
- `src/persistence/world_state/world_state.gd` (writers' identity set, removal marks, `is_removed`)
- `tests/unit/persistence/world_state_writer_ownership_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: the producer applied the QA lens; each criterion is Validation Criterion 14's writer list or ADR-0005 Validation 8, each with one observable refusal or record. The qa-lead agent was not run, per the coordinator's brief.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/persistence/world_state_writer_ownership_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: 18 tests, 18 passed (`bash tests/run.sh world_state_writer_ownership`)

---

## Lead rulings (2026-12-14, after build)

1. `clear_field`, `remove`, `set_place` and `rest` return `bool` (done or refused): accepted; joins the ADR-0003 revision's Key Interfaces with the reads from story 004 and `is_removed`.
2. `set_place` refusing a place that cannot be named (`&""`, `game`, `/` or `#` in it): accepted.
3. Removal marks show in `ids_by_kind`, never in `ids_in_place`: accepted, so a removed thing is never built.
4. Story 003's build note corrected by the lead to say a foreign writer's `set_field` logs one fault and changes nothing.
5. For story 006: the makers' counts are keyed by maker id alone (ADR-0003 Decision 5); Key Interfaces is corrected to agree in the ADR-0003 revision.
6. The cycle-printing assert found by the cycle break is now a known trap in `tests/README.md`.

## Dependencies

- Depends on: `story-004-ids-records-and-reads.md`
- Unlocks: `story-006-make-hands-out-ids-never-used-again.md`, `story-007-rest-clears-reset-on-rest-fields.md`; world-structure `story-014-store-collect-and-place-tasks.md` (criterion 3: an owner moves its record with `set_place`)
