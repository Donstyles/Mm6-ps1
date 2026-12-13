# Story 011: App builds the one `WorldState` at Boot stage 7 and registers `chance` first, with `master_seed` required, keeping that writer for the new-game task

> **Epic**: World state and object identity
> **Status**: Ready
> **Layer**: Foundation (`src/app/` is the composition root)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 4 (pulled forward for world-structure story 014)
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: Not started (set by /dev-story)

## Context

The store is made once at Boot and handed to every system that keeps a field; no holder ever receives a new one (ADR-0003 Decision 12; ADR-0005 Decision 6). ADR-0005 Decision 9, stage 7: `world_state`; `save_file`; App registers `chance` (`master_seed`, kept, `TYPE_INT`, `[0, ChanceStreams.MASTER_SEED_MAX]`) and `require(&"game/chance", "master_seed")`, and keeps that writer for the new-game task only; then World structure's catalog, cell states, nav maps and ledger; then `game_flow.register_fields(world_state)`. `chance` is registered before any other registration (ADR-0003 Decision 12).

World-structure story 013 builds stage 7's World structure lines and says the store lines "rest on ADR-0003 and are not built here". This story adds them. `save_file` waits for system 27's `SaveFile` story; `game_flow.register_fields` is Game flow's story (play time).

**GDD**: `design/gdd/world-state-and-object-identity.md`, rule 14; `design/gdd/game-flow.md` (Boot).
**Requirement**: none registered for this system yet (see story 001). ADR-0005 Validation 13 (the whole-game test) is the boot epic's (story 018).

**ADR Governing Implementation**: ADR-0005: State and dependency injection (Decision 9, stage 7; Decision 4, the `chance` writer row; Guideline 13, adding a module; Validation 13); ADR-0003: What a save can identify (Decision 12, "The master seed"; Key Interfaces `register`, `require`)
**ADR Decision Summary**: ADR-0005: App builds every service into one `Services` record in fixed stages; a capability is handed only to its holder. ADR-0003: `chance` is registered first with its range and `require`; its writer goes to the new-game task only.
**ADR Version**: ADR-0005 2026-12-12 (amended 2026-12-13); ADR-0003 2026-12-12 (amended 2026-12-13 and 2026-12-14, accepted 2026-12-14)
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none beyond the boot epic's stages.

**Control Manifest Rules (Foundation, Composition root)**:
- Required: one `WorldState` is built at Boot and handed to every holder. (ADR-0005 D6; ADR-0003 D12)
- Required: the master seed is the kept `int` field `master_seed` of `game/chance`, in [0, 2^53 - 1], required: App registers `chance` first with `require`, and its writer goes to the new-game task only. (ADR-0005 D7, D9 stage 7; ADR-0003 D12)
- Required: adding a module: a `Services` field, its stage line, append to `built`, `wire_<module>`, and its writer where it has one. (ADR-0005 G13)
- Forbidden: a capability is never passed on or stored elsewhere. (ADR-0005 D4)

---

## Acceptance Criteria

- [ ] **GIVEN** App booted headless through the real stages, **THEN** `Services.world_state` is a `WorldState`, set at stage 7 (after stage 6's fields, before stage 9's), and the same object at the end of Boot; **AND** a test that pre-fills nothing in that field gets one built, while a pre-filled one is kept (each stage line builds a field only if it is null).
- [ ] **GIVEN** the booted store, **THEN** its field table's first entry is `chance.master_seed`, KEPT, `TYPE_INT`, range `[0, 9007199254740991]` (`ChanceStreams.MASTER_SEED_MAX`), and `(game/chance, master_seed)` is required; Boot logged no fault.
- [ ] **GIVEN** the booted App, **THEN** the `chance` writer is held by App alone (not in any `Services` field and not handed to any module), and App exposes it only to the new-game task's construction (until that task exists, through a test seam that returns it); **AND** the whole-game Boot test (boot story 018) passes with `world_state` set.

---

## Implementation Notes

- Order of work: if world-structure story 013 has landed, add these lines at the head of its `stage_7`; if not, this story writes `stage_7` with the store lines only and 013 appends its own.
- Lead ruling needed: where the `chance` writer waits until the new-game task exists (ADR-0005 Decision 4 hands it to "the new-game task only"). Default: a private App field beside `_part_mover` (which waits the same way for its owner), with a read-only test seam `chance_writer_for_test()`; never a `Services` field.
- Lead ruling needed: `Services.save_file` (ADR-0005 Key Interfaces) has no class until system 27's `SaveFile` story. Default: the field is not added here; that story adds it, so the whole-game test's "every object field set" stays true.
- Lead ruling needed: `WorldState` has no `teardown()` (story 001's default), so it is not appended to `built`. Default: as stated; story 005's `WeakRef` test already shows a dropped store and its writers leave nothing behind.

---

## Out of Scope

- `save_file` (system 27); `game_flow.register_fields` and its `loaded` wiring (Game flow); the new-game task writing the master seed; `save_and_load` at stage 10 (a) (save-and-load `story-001-collect-step-and-bind-places.md`).

---

## Files

- `src/app/boot_stages.gd` (`stage_7`: the store lines)
- `src/app/app.gd` (calls `stage_7`; keeps the `chance` writer)
- `src/app/services.gd` (`var world_state: WorldState`)
- `tests/integration/app/app_stage_seven_store_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: the producer applied the QA lens; each criterion reads the booted `Services` record or the store's table. The qa-lead agent was not run, per the coordinator's brief.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/app/app_stage_seven_store_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-001-state-class-and-field-registration.md`, `story-003-set-field-checks-every-value.md` (the range check the seed field carries); boot `story-010-boot-stages-2-to-6-in-order.md` (Complete)
- Sequenced with: world-structure `story-013-app-builds-world-structure-and-loads-gate-court.md` (both write `stage_7`)
- Unlocks: save-and-load `story-001-collect-step-and-bind-places.md`; world-structure `story-014-store-collect-and-place-tasks.md` (criterion 4)
