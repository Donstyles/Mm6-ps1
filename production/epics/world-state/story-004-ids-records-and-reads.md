# Story 004: Ids and records: the store takes only the three id forms, gives each record its kind and place, and answers `get_field`, `ids_by_kind` and `ids_in_place` in a fixed order

> **Epic**: World state and object identity
> **Status**: Complete
> **Layer**: Foundation (`src/persistence/world_state/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 4 (pulled forward for world-structure story 014)
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-13 (built test-first; 14 of 14 tests pass)

## Context

An id is a string, and state is keyed by it. Three forms, told apart by the id alone (ADR-0003 Decision 1): **placed** `<place>/<rest>` (the first segment names the place), **made while playing** `<maker id>#<what>#<n>` (only these contain `#`), **game-wide** `game/<rest>`. No place may be named `game`. A record is `{kind, place, kept, rest, unload}`: the kind, the place it is in now (for a placed thing its id's place; for the others, set by the owning system with `set_place`), and one table of fields per class. The store holds the records of places that are not loaded as well as of the one that is.

The reads are any holder's (Key Interfaces): `get_field(id, field, default)`, `ids_by_kind(kind) -> Array[String]`, `ids_in_place(place) -> Array[String]`. Asking changes nothing (GDD rule 35); a test reads everything in a fixed order (GDD rule 39).

**GDD**: `design/gdd/world-state-and-object-identity.md`, rules 3, 14, 35 and 39.
**Requirement**: none registered for this system yet (see story 001).

**ADR Governing Implementation**: ADR-0003: What a save can identify (Decision 1, the three forms and the record; Implementation Guidelines, ids and made-ness; Key Interfaces `get_field`, `ids_by_kind`, `ids_in_place`)
**ADR Decision Summary**: Ids are written strings in one of three forms; made-ness is told by `#`, never by kind; no system derives an id from a node's name, path, order, position or `unique_id`; one store holds every record from id to `{kind, place, kept, rest, unload}`.
**ADR Version**: ADR-0003 2026-12-12 (amended 2026-12-13 and 2026-12-14, accepted 2026-12-14)
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic level); plain data
**Engine Notes**: `String.split`, `String.contains`, `Array.sort` (strings sort by code point). Check `sort` on `Array[String]` against the 4.7.2 class reference (VERSION.md).

**Control Manifest Rules (Foundation, Save store and save file)**:
- Required: state is keyed by id: placed `<place>/<rest>`, made `<maker>#<what>#<n>` through `make()`, game-wide `game/<rest>`; made-ness is told by `#`, never by kind. (ADR-0003 D1, D5)
- Forbidden: never an id built from a node's name, path, tree order, position, `unique_id`, `BearerId`, RID or placement number. (ADR-0003 D1, D11)

---

## Acceptance Criteria

- [x] **GIVEN** a registered kind, **THEN** `set_field` accepts the ids `gorge/shrine/head_of_the_fall`, `game/party`, `game/party/hero/2` and `game/party#drop#3`, and refuses (false, one report line naming the id, one fault, nothing changed) each of: `""`, `gorge`, `/gorge/a`, `gorge/a/`, `gorge//a`, `game`, `game#drop#1` (its maker part is no id), `gorge/a#drop`, `gorge/a#drop#0`, `gorge/a#drop#x`, `gorge/a#Drop#1` (see the id-form ruling below).
- [x] **GIVEN** `gorge/door/1` set through kind `door`, **THEN** its record's kind is `door` and its place is `&"gorge"`; **GIVEN** `game/party` and `game/party#drop#3` set first with no `set_place`, **THEN** each record's place is `&""`.
- [x] **GIVEN** records `gorge/door/2`, `gorge/door/1`, `vale/door/1` of kind `door` and `gorge/lever/1` of kind `lever`, **THEN** `ids_by_kind(&"door")` is `["gorge/door/1", "gorge/door/2", "vale/door/1"]`, `ids_in_place(&"gorge")` is `["gorge/door/1", "gorge/door/2", "gorge/lever/1"]`, both sorted ascending, and a kind or place with no record gives `[]`; each call returns a new array the caller may change without changing the store.
- [x] **GIVEN** `gorge/door/1.open` set to true, **THEN** `get_field("gorge/door/1", "open", false)` is true, `get_field("gorge/door/2", "open", false)` (no record) is false, and `get_field` of an id with a record but the field never set gives the caller's default; **AND** `get_field` of a field not registered for the record's kind gives the default and logs one fault; no read changes the store (its dump, story 010, is the same before and after).

---

## Implementation Notes

- Read the first criterion's malformed list together with the ruling below; the builder fixes the final list in the test once the ruling is made, and the story's criterion is that each listed id is refused.
- The place of a placed record never changes by `set_place` (ADR-0003 Decision 1: "for a placed thing, its id's place"); see story 005.
- Lead ruling needed: ADR-0003 names the three forms but not the characters allowed, nor whether the store checks the form at all (ADR-0001's bake checks placed ids). Default: the store checks the form on every write: segments split by `/` are non-empty; a placed id has at least two segments and a first segment that is not `game`; a made id is `<valid id>#<what>#<n>` with `what` from `a-z`, `0-9`, `_` and `n` a whole number from 1 written without leading zeros, and may nest (`gorge/creature/shaman#summon#2#summon#1`); a game-wide id is `game/<rest>` with no `#` unless it is a maker part of a made id. Characters inside a placed segment are ADR-0001's, not checked here.
- Lead ruling needed: the place of a made or game-wide record before its owner calls `set_place`. Default: `&""`, which no place ever is, so `ids_in_place` never lists it by accident and `unload_place` never clears it until its owner places it.
- Lead ruling needed: GDD rule 35 also asks "whether an id names a thing that is in the world now" (from the manifests). ADR-0003 has no such read on the store. Default: not here; it belongs with the load's reconciliation (system 27), which reads the manifests.

- Built (2026-12-13): the id form is checked by the private `WorldState._is_valid_id` exactly as the ruling reads (split on the last `#` for `n`, the one before for `what`, the rest checked again as an id, so made ids nest). A refused id gives `set_field refused: <kind>.<field> on '<id>': the id is not a placed, made or game-wide id`. A new record's place is its id's first segment for a placed id and `&""` for an id holding `#` or starting `game/`. `ids_in_place(&"")` is `[]`, so an unplaced record is never listed. `get_field` reads the class table the field is registered in; a field not registered for the record's kind is a fault with no report line, since a read changes nothing. The test's malformed list is criterion 1's plus `game/`, `gorge/a#drop#01`, `gorge/a##1`, `#drop#1`, `gorge/a#drop#1#`, `gorge/a#dr-op#1`, `gorge/a#drop#-1` and `gorge#drop#1`. Until story 010's dump, "no read changes the store" compares a snapshot of every public read (field table, ids by kind, records, report, required fields). `n` has no digit limit: a hand-written made id with an `n` past 2^53 is accepted by `set_field` (no story asks for a cap; `id_length_max` is deferred, EPIC Producer decision 4).

---

## Out of Scope

- `set_place`, `remove`, `clear_field` and the stored-kind check (story 005); `make` (story 006).
- The GDD knob `id_length_max` (EPIC Producer decision 4).

---

## Files

- `src/persistence/world_state/world_state.gd` (id forms, record table, `get_field`, `ids_by_kind`, `ids_in_place`)
- `tests/unit/persistence/world_state_ids_and_reads_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: the producer applied the QA lens; each criterion is a fixed set of ids and one observable answer. The qa-lead agent was not run, per the coordinator's brief.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/persistence/world_state_ids_and_reads_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: 14 tests, 14 passed (`bash tests/run.sh world_state_ids_and_reads`)

---

## Dependencies

- Depends on: `story-003-set-field-checks-every-value.md`
- Unlocks: `story-005-a-writer-writes-only-its-own-kinds.md`, `story-006-make-hands-out-ids-never-used-again.md`, `story-008-cells-and-unload-place.md`; world-structure `story-014-store-collect-and-place-tasks.md` (`load_place_task(&"")` reads `game/world.place`)
