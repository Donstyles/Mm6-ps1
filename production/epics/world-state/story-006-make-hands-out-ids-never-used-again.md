# Story 006: `make()` hands out `<maker id>#<what>#<n>` from the store's own count of all the maker has made, raised past any id already in the store, so no id is ever handed out twice

> **Epic**: World state and object identity
> **Status**: Complete
> **Layer**: Foundation (`src/persistence/world_state/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 4
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-13 (built test-first; 13 of 13 tests pass)

## Context

A thing made while playing takes the id `<maker id>#<what>#<n>`: `game/party#drop#3`, `gorge/creature/shaman#summon#2`, and a summon's own summon `gorge/creature/shaman#summon#2#summon#1`. `n` is one more than the maker's count of **all** it has made. The counts are held in the store's own table (maker id to count), kept for good: never reset by a rest, never set aside with the maker. `n` is also raised past any id already in the store, so a maker whose own record was set aside or lost never hands out an id in use, and an id freed by `remove()` is never handed out again (ADR-0003 Decision 5, Decision 3's last line). A list of entries is a set of records each made with `make()`, with a kept `int` field `order` (a hero's conditions, `game/party/hero/<slot>#condition#<n>`; Decision 2).

`make(maker_id, maker_kind, what, kind) -> String` checks only `kind`, the made record's kind; `maker_kind` only keys the count (Key Interfaces; Review record 3b).

**GDD**: `design/gdd/world-state-and-object-identity.md`, rule 10 and Formula 3 ("The number of a made thing").
**Requirement**: none registered for this system yet (see story 001). Serves TR-conditions-015 (conditions saved as made records with their order).

**ADR Governing Implementation**: ADR-0003: What a save can identify (Decision 5; Decision 2, lists as made records; Decision 3, the counts kept for good; Key Interfaces `make`; Implementation Guidelines on makers' counts; Validation Criterion 4, its in-store half)
**ADR Decision Summary**: Made ids come from the maker's count in the store's own table, one more than all it has made and past any id in the store; counts are never reset or set aside; an id removed is never handed out again; made-ness is told by `#`.
**ADR Version**: ADR-0003 2026-12-12 (amended 2026-12-13 and 2026-12-14, accepted 2026-12-14)
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic level); plain data
**Engine Notes**: none.

**Control Manifest Rules (Foundation, Save store and save file)**:
- Required: made ids through `make()`; a list is records made with `make()` and an `order` field. (ADR-0003 D1, D2, D5)
- Required: makers' counts are kept in the store's own table, never reset or set aside; `make()` never returns an id in the store or the set-aside. (ADR-0003 Guidelines)

---

## Acceptance Criteria

- [x] **GIVEN** a writer that registered `item`, **WHEN** it calls `make("game/party", &"party", "drop", &"item")` three times, **THEN** it gets `game/party#drop#1`, `#drop#2`, `#drop#3`; **AND** `make("game/party", &"party", "gift", &"item")` next gives `game/party#gift#4` (one count per maker, over all it makes).
- [x] **GIVEN** `game/party#drop#2` removed with `remove`, **THEN** the next `make` from `game/party` is never `#drop#2`; **GIVEN** a store whose count for `gorge/creature/shaman` is 0 but which holds `gorge/creature/shaman#summon#7` (as a later read may leave it), **THEN** the next `make` from that maker gives `#summon#8`.
- [x] **GIVEN** `make("gorge/creature/shaman#summon#2", &"creature", "summon", &"creature")`, **THEN** it gives `gorge/creature/shaman#summon#2#summon#1`, a count apart from its maker's maker.
- [x] **GIVEN** a writer that did not register `item`, or a `what` that is empty or holds `#` or `/`, or a maker id that is not a valid id (story 004), **THEN** `make` returns `""`, writes one report line, logs one fault, and changes no count.
- [x] **GIVEN** 200 `make` calls from four makers with `remove` and `rest([&"item"])` between, **THEN** no id is returned twice, every returned id is in the store until removed, and the counts table is unchanged by every `rest` (Validation Criterion 4, the in-store part).

---

## Implementation Notes

- `make` creates the made record at once (see the ruling), so "an id already in the store" covers it from that moment.
- Lead ruling needed: ADR-0003 does not say whether `make` creates the record or only returns the id. Default: `make` creates an empty record of `kind` with place `&""` (story 004's default), so a second `make` can never see the id as free and the owner's next call is `set_place` or `set_field`.
- Lead ruling needed: "raised past any id already in the store" needs a scan of ids beginning `<maker id>#`. Default: the scan runs on each `make`, over direct children only (`<maker>#<what>#<n>` with no further `#`); an index is added only if a measure shows `make` costly, since makes happen at a deed, not per frame.
- Lead ruling needed: "and the set-aside" (Implementation Guidelines). The set-aside table is filled only by a read (system 27). Default: this story's scan covers the records; the read story that adds the set-aside table extends the scan to it, with Validation Criterion 4's set-aside case as its test.

- Built (2026-12-13): `FieldWriter.make(maker_id, maker_kind, what, kind) -> String` calls the store's `_make_through`. The counts are `WorldState._made_counts` (maker id to count), keyed by maker id alone per the lead's ruling for this story; `maker_kind` is taken and changes nothing. `n` is one more than the larger of the maker's count and the highest `n` among the maker's direct children (`<maker>#<what>#<n>` with no further `#`) held as a record **or a removal mark**, since a mark is in the store too and its id must never be handed out again; the count is then set to `n`. The made record is created at once (kind, place `&""`, no field). `what` is refused unless it is one or more of `a-z`, `0-9`, `_` (story 004's id-form characters, so `#` and `/` are refused, and so is anything that would give an id `_is_valid_id` rejects). The refusal order is maker id, `what`, then `kind`; a refusal returns `""`, writes one line `make refused: <kind> on '<maker id>': <why>`, logs one fault and changes no count or record. A writer the store did not make logs one fault and no line, as in story 005. Added read `WorldState.made_counts() -> Dictionary` (a copy), which the tests and story 007 use to see the counts unchanged.
- Lead ruling needed: accept the added read `WorldState.made_counts() -> Dictionary` (a copy of maker id to count; a maker that made nothing is absent). Default: accepted, joining the ADR-0003 revision's Key Interfaces with the reads of stories 001, 004 and 005; the save writer of system 27 will need it to write the counts.
- Observation (no change made): the scan, as ruled, reads direct children only. A grandchild `M#summon#9#summon#1` held without its parent `M#summon#9` (the parent removed by an unload, story 008, while the count was lost by a bad read) does not raise `M`'s `n`, so `M` could hand out `M#summon#9` again, whose own first make would then be raised past the grandchild. Reading the first `<what>#<n>` after `M#` of every descendant would close this at no extra cost; left to the lead.

---

## Out of Scope

- Validation Criterion 4 across 50 saves and loads, and the set-aside cases (system 27's read story).

---

## Files

- `src/persistence/world_state/world_state.gd` (the makers' counts table, the scan)
- `src/persistence/world_state/field_writer.gd` (`make`)
- `tests/unit/persistence/world_state_make_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: the producer applied the QA lens; ids are exact strings and the 200-make run is deterministic, a fixed script of calls. The qa-lead agent was not run, per the coordinator's brief.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/persistence/world_state_make_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: 13 tests, 13 passed (`bash tests/run.sh world_state_make`)

---

## Lead rulings (2026-12-14, after build)

1. `WorldState.made_counts() -> Dictionary` (a copy) is accepted and joins ADR-0003's Key Interfaces at its next revision; system 27's save writer reads it.
2. Story 008's cell calls refuse a place that cannot be named and an empty cell with one fault, no change and no report line: accepted.
3. The scan reads the first `<what>#<n>` after the maker's id in every id below it, not only direct children, so an id held under a lost parent (`M#summon#9#summon#1` with `M#summon#9` gone) still raises `M`'s count past 9. Lead edit after the build: `_highest_made` and test `test_make_is_raised_past_a_grandchild_whose_parent_is_gone` (seen failing before the edit: 13 of 14).

## Dependencies

- Depends on: `story-005-a-writer-writes-only-its-own-kinds.md` (`remove`, the kind checks)
- Unlocks: `story-007-rest-clears-reset-on-rest-fields.md` (its counts-untouched check); Conditions' saved list (conditions epic); dropped items (later)
