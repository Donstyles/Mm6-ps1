# Story 019: The saved hero records: `register_fields` declares `game/party/hero/<slot>` with rule 2's fields, and `save_writer()` writes each hero's record at the collect step, never a final value or a modifier

> **Epic**: Heroes and party
> **Status**: Ready (unblocked 2026-12-14: ADR-0003 Accepted)
> **Layer**: Core (`src/party/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Rule 20: the save holds the record of rule 2 for each hero and nothing else from this system; final values and modifiers are rebuilt. ADR-0003 Decision 1: a hero is the game-wide record `game/party/hero/<slot>`; Decision 2: every saved field is registered with a class and one of six types, through the owner's `FieldWriter`; Decision 11: final values and modifiers of heroes are never saved, nor a `BearerId`. ADR-0005 Decision 6: a saving module has `register_fields(store)` (called once by App at stage 9), keeps the `FieldWriter`, and writes continuous values only in its `SaveWriter.write_to(store)` at the collect step; H&P is last in the collect order (Game flow, Movement, Conditions, Heroes and party). World structure's `register_fields` (`src/world/world_structure.gd`) and `SaveWriter`'s usage block (`src/persistence/save/save_writer.gd`) are the house's pattern.

**GDD**: `design/gdd/heroes-and-party.md`, rules 2, 20; AC-23 (the save half).
**Requirement**: `TR-party-001` (save half), `TR-party-015` (the save holds the rule-2 record only)
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0003: What a save can identify (Decisions 1, 2, 3, 11, 12; Key Interfaces `register`, `FieldWriter`); ADR-0005 (Decision 6); ADR-0018 (Decision 9; Key Interfaces `register_fields`, `save_writer`)
**ADR Decision Summary**: Heroes are records `game/party/hero/<slot>`; each field registered with a class and type; written only through H&P's writer at the collect step; final values and modifiers never saved.
**ADR Version**: ADR-0003 2026-12-12 (accepted 2026-12-14); ADR-0005 2026-12-12; ADR-0018 2026-12-13
**ADR status check**: Accepted, all (ADR-0003 since 2026-12-14; manifest 2026-12-14.2 lifted every "Blocked until ADR-0003"). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none beyond `WorldState`'s own (built). An `int` field may carry a narrower range (ADR-0003 D2, D12).

**Control Manifest Rules (Foundation, Save store and save file; Core, Play module contracts)**:
- Required: each saving module registers in `register_fields(store)`, keeps the `FieldWriter` it returns, and writes continuous values only in its `SaveWriter.write_to` at the collect step. (ADR-0005 D6; ADR-0003 D12)
- Required: saved H&P fields follow ADR-0003: a hero is `game/party/hero/<slot>`, final values never saved. (ADR-0018 D9)
- Forbidden: never an id built from a `BearerId`; no system writes another system's fields. (ADR-0003 D1, D11, Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** a new `WorldState`, **WHEN** `register_fields(store)` is called, **THEN** kind `hero` is registered with fields `slot` (int, KEPT, range [1, 4]), `name_text` (String, KEPT), `calling` (StringName, KEPT), `portrait_set` and `voice_set` (StringName, KEPT), the seven naturals (int, KEPT, range [`attr_min`, `attr_natural_max`] as registered at Boot), `health` and `mana` (int, KEPT, range [0, `pool_limit_cap`]); a second call is one fault and keeps the first writer.
- [ ] **GIVEN** a Live party with modifiers on every hero, **WHEN** `save_writer().write_to(store)` runs, **THEN** the store holds four records `game/party/hero/1` to `game/party/hero/4` with each hero's rule-2 fields and current pools, and no field of any kind registered by H&P holds a final value, a modifier, a band or a `BearerId`. (AC-23 save half)
- [ ] **GIVEN** No party or Building, **WHEN** the writer runs, **THEN** it writes nothing and logs nothing (a save is not made then; Save and load's rule), and the store is unchanged.
- [ ] **GIVEN** the field-table snapshot check (ADR-0003 D10), **WHEN** H&P's fields are added, **THEN** the current format's snapshot gains them in the same commit and the check passes.
- [ ] **GIVEN** `save_and_load`'s collect with a `RecordingSaveWriter` before H&P's writer, **THEN** H&P's `write_to` runs last of the writers (ADR-0005 D6 order).

---

## Implementation Notes

- Slots in the id are 1 to 4 (the GDD's slots; ADR-0003's example `game/party/hero/<slot>`), while code slots are 0 to 3: the id is `"game/party/hero/%d" % (slot + 1)`. Lead ruling needed (default as written).
- Lead ruling needed: whether the party itself needs a record (`game/party`) at all; ADR-0003 names it, H&P saves nothing on it. Default: no `game/party` record; only the four hero records.
- The ranges registered come from `PartyTuning` at Boot (data); a range change is a type change in the snapshot (ADR-0003 D10), so a later knob change needs a format step: flagged in the EPIC.
- The writer is an adapter holding a Callable of H&P's private `_write_heroes(store)` (the `SaveWriter` usage block).

---

## Out of Scope

- Reading the records back and building from them (story 020); App's `register_fields` line and the writer into `SaveAndLoad` (story 022).

---

## Files

- `src/party/heroes_and_party.gd` (`register_fields`, `save_writer`, `_write_heroes`), `src/party/party_save_writer.gd`
- the current field-table snapshot under `src/persistence/` or `tests/` (wherever save-and-load keeps it)
- `tests/integration/party/party_saved_records_test.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Integration test with a real `WorldState` and `RecordingLogSink`. Edge cases: a hero at health 0 is written as 0; a name of 14 characters with non-ASCII letters round-trips as a `String`.

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/party/party_saved_records_test.gd` passing, and the snapshot check passing under `bash tests/run.sh`.
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/heroes-and-party/story-005-the-first-party-built-from-new.md`, `story-011-pools-change-and-spend.md`; world-state epic stories 001 to 005 (Complete)
- Unlocks: `story-020-the-party-built-from-a-save.md`, `story-022-the-build-in-new-game-load-and-try-again.md`

## Lead note (2026-12-14, from story 017)

- The store handed to build parts is `_store`, null until `register_fields` sets it; `party_build_parts_test.gd`'s first test asserts null and changes here.
