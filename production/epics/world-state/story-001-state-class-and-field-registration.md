# Story 001: `StateClass` and the field table: `WorldState.register` makes an owner's `FieldWriter`, `FieldWriter.register` adds its further fields and kinds, and `require` marks a required game-wide field

> **Epic**: World state and object identity
> **Status**: Complete
> **Layer**: Foundation (`src/persistence/world_state/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 4 (pulled forward for world-structure story 014)
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-13 (built test-first; 17 of 17 tests pass)

## Context

The store is one instance, handed to every holder, never a global (ADR-0003 Decision 1, Decision 12; ADR-0005 Decision 6). Every saved field is declared by its owner with a class and one of six types before it can be set, saved or read (Decision 2, Decision 3). `register` is the only way to get a writer: the first call for a kind makes the caller's `FieldWriter`; a kind already registered is refused with null and a fault, so an owner adds its further fields and kinds through its own writer (Key Interfaces). A required field is marked with `require(id, field)` so the field table and its later snapshot see it (Decision 10, Decision 12).

This story builds the table only: no value is set here (story 003), and the writer's write calls are stubs that later stories fill.

**GDD**: `design/gdd/world-state-and-object-identity.md`, rules 15 and 16 (approved 2026-12-13).
**Requirement**: none registered for this system yet (the GDD was approved after the review; `/architecture-review` owes its TR ids). Serves TR-movement-016, TR-party-001, TR-party-015, TR-conditions-015 through later stories.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0003: What a save can identify (Decision 2, Decision 3, Decision 12 "the master seed", Key Interfaces `WorldState.register`, `FieldWriter.register`, `require`, `enum StateClass`); ADR-0005: State and dependency injection (Decision 4, `FieldWriter` row; Decision 6, Registration)
**ADR Decision Summary**: ADR-0003: every saved field is registered by its owner with one of three classes (KEPT, REST, UNLOAD) and one of six types (`bool`, `int`, `float`, `String`, `StringName`, `Vector3`); an `int` field may carry a narrower range; `register` returns a per-owner writer and refuses a kind already registered. ADR-0005: the writer is a capability, kept by the registering module, never passed on.
**ADR Version**: ADR-0003 2026-12-12 (amended 2026-12-13 and 2026-12-14, accepted 2026-12-14); ADR-0005 2026-12-12 (amended 2026-12-13)
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic level); this story uses no engine member beyond `Variant.Type` and plain containers
**Engine Notes**: none. The store is plain data on a `RefCounted`.

**Control Manifest Rules (Foundation, Save store and save file)**:
- Required: every saved field is registered with a class (KEPT, REST, UNLOAD) and one of six types. (ADR-0003 D2, D3)
- Required: each owner writes only through the `FieldWriter` that `register` returned. (ADR-0003 Key Interfaces)
- Required: a RefCounted takes its dependencies through typed `_init` parameters; `Log` is injected. (ADR-0005 D2, D8)
- Forbidden: never `static var`; a gameplay value is never a `const`. (ADR-0005 D1)

---

## Acceptance Criteria

- [x] **GIVEN** a new `WorldState`, **WHEN** `register(&"door", "open", StateClass.KEPT, TYPE_BOOL)` is called, **THEN** it returns a `FieldWriter` (not null), logs no fault, and the field table lists `door.open` as KEPT, `TYPE_BOOL`, no range.
- [x] **GIVEN** `door` registered, **WHEN** `register(&"door", "locked", StateClass.KEPT, TYPE_BOOL)` is called on the store, **THEN** it returns null, logs exactly one fault naming `door`, and the table is unchanged; **AND** the first writer's `register(&"door", "locked", StateClass.KEPT, TYPE_BOOL)` returns true and adds the field, and its `register(&"lever", "pulled", StateClass.REST, TYPE_BOOL)` adds a second kind owned by the same writer.
- [x] **GIVEN** a new store, **THEN** `register` refuses (null, one fault, table unchanged) each of: a type outside the six (`TYPE_ARRAY`, `TYPE_DICTIONARY`, `TYPE_OBJECT`, `TYPE_VECTOR2`); a range on a non-`int` field; a range whose ends are not two `int`s with low <= high; a range end below -2^53 or above 2^53; an empty kind or an empty field name. `FieldWriter.register` refuses the same cases with false, and refuses a field already registered for that kind.
- [x] **GIVEN** `chance` registered first with `master_seed`, KEPT, `TYPE_INT`, range `[0, 9007199254740991]`, **WHEN** `require(&"game/chance", "master_seed")` is called, **THEN** the field table marks that (id, field) required; **AND** `require` of a field not registered for any kind, or of an id that is not game-wide (`gorge/door/1`), logs one fault and marks nothing.
- [x] **GIVEN** the script of `StateClass`, **THEN** it is an enum `{ KEPT, REST, UNLOAD }` and nothing else; **AND** no script in `src/persistence/world_state/` declares a `static var`.

---

## Implementation Notes

- Files and names follow ADR-0003's Key Interfaces; "the names are the shape of the work, not code to copy": the spike's `persistence/` files are prototype code and are rewritten (`.claude/rules/prototype-code.md`).
- `register(kind: StringName, field: String, state_class: StateClass, type: Variant.Type, int_range := []) -> FieldWriter`; `FieldWriter.register(` the same arguments `) -> bool`.
- The table keeps, per field: kind, name, class, type, range (or none), and the owning writer. It is read by later stories (the dump, story 010; the save's snapshot check, system 27).
- The writer made here holds `Callable`s of the store's own methods, never the store in a `var` (ADR-0005 Decision 3 rule 4, P4); the store keeps the identity set of the writers it made (story 005 uses it).
- Lead ruling needed: ADR-0003 gives no constructor for `WorldState`. Default: `WorldState extends RefCounted`, `_init(logger: Log)`, nothing else; no `teardown()` (it holds no engine resource and no cycle, so App does not append it to `built`).
- Lead ruling needed: GDD rule 15 gives each field a declared default; ADR-0003's `register` takes none and `get_field(id, field, default)` takes the default from the caller. Default: follow ADR-0003 (the caller's default); the GDD's declared default waits for a revision of ADR-0003 by the technical director.
- Lead ruling needed: GDD rule 36 lets a system declare kinds "when the game starts, and at no other time"; ADR-0003 does not close registration. Default: registration stays open in this story; nothing refuses a late `register`.
- Lead ruling needed: `require(id, field)` on a game-wide id whose kind is not yet known (ADR-0003 says only "a required game-wide field"). Default: `require` checks that `field` is registered for some kind and that `id` starts with `game/`; which kind the record has is checked when the save is read (system 27's read story).

- Lead ruling needed: the writer cannot hold `Callable`s of the store's methods, as the note above asks, because invoking one needs `.call(`, which Decision 9 bars in `src/persistence/` whatever its arguments (story 002), and a `var` back to the store is a cycle with the store's set of writers. Default: `FieldWriter` holds `weakref(store)` and calls the store's `_register_through(writer, ...)`; a writer whose store is gone logs one fault and refuses. Built so (2026-12-13).
- Lead ruling needed: `StateClass` is a script whose only content is the unnamed `enum { KEPT, REST, UNLOAD }` (so `StateClass.KEPT` reads as in ADR-0003), which makes `StateClass` an object type, not the enum's type. Default: `register`'s `state_class` parameter is typed `int` (a `StateClass` value), and a value outside the three is refused with one fault. Built so (2026-12-13).
- Built (2026-12-13): `WorldState.field_table() -> Dictionary` (a deep copy, kind -> field -> `{state_class, type, range}`), `required_fields() -> Array` (sorted `[id, field]` pairs) and `is_owned_by(kind, writer) -> bool` are the table's reads; none hands out a writer. `require` of a field already marked is no fault. The writer's write calls are not stubbed here; each comes with its story.

---

## Out of Scope

- Setting, checking and reading values (stories 003, 004); writer ownership checks (005); the save's field-table snapshot and its CI check (system 27).
- GDD knobs `fields_per_kind_max`, `id_length_max`, `saved_text_max` (see EPIC Producer decision 4).

---

## Files

- `src/persistence/world_state/state_class.gd` (`StateClass`)
- `src/persistence/world_state/world_state.gd` (`WorldState`: `_init`, `register`, `require`, the field table)
- `src/persistence/world_state/field_writer.gd` (`FieldWriter`: `register`)
- `tests/unit/persistence/world_state_registration_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: the producer applied the QA lens; every criterion is a call on a fresh store with an observable return, table entry or fault count. The qa-lead agent was not run, per the coordinator's brief.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/persistence/world_state_registration_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: 17 tests, 17 passed (`bash tests/run.sh world_state_registration`)

---

## Lead rulings (2026-12-14, after build)

1. `FieldWriter` holds `weakref(store)` and calls the store's `_register_through`, as built; stored `Callable`s would need `.call(`, which Decision 9 bars here. A writer whose store is gone logs one fault and refuses. Joins the owed ADR-0003 revision (with `is_removed`).
2. `register`'s `state_class` is typed `int` (a `StateClass` value), as built; a value outside the three is refused with one fault.
3. The added reads (`field_table`, `required_fields`, `is_owned_by`, `record`, `report`) are accepted; each returns a copy. They join the ADR-0003 revision's Key Interfaces.

## Dependencies

- Depends on: boot `story-001-log-records-levels-and-counts-faults.md` (`Log`, `RecordingLogSink`)
- Unlocks: every other story of this epic; boot `story-006b-store-and-place-bases-and-fakes.md` (`SaveWriter.write_to(store: WorldState)` names the class)
