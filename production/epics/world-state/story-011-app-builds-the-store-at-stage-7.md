# Story 011: App builds the one `WorldState` at Boot stage 7 and registers `chance` first, with `master_seed` required, keeping that writer for the new-game task

> **Epic**: World state and object identity
> **Status**: Complete (2026-12-14)
> **Layer**: Foundation (`src/app/` is the composition root)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 4 (pulled forward for world-structure story 014)
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (built; In Review)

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

- [x] **GIVEN** App booted headless through the real stages, **THEN** `Services.world_state` is a `WorldState`, set at stage 7 (after stage 6's fields, before stage 9's), and the same object at the end of Boot; **AND** a test that pre-fills nothing in that field gets one built, while a pre-filled one is kept (each stage line builds a field only if it is null).
- [x] **GIVEN** the booted store, **THEN** its field table's first entry is `chance.master_seed`, KEPT, `TYPE_INT`, range `[0, 9007199254740991]` (`ChanceStreams.MASTER_SEED_MAX`), and `(game/chance, master_seed)` is required; Boot logged no fault.
- [x] **GIVEN** the booted App, **THEN** the `chance` writer is held by App alone (not in any `Services` field and not handed to any module), and App exposes it only to the new-game task's construction (until that task exists, through a test seam that returns it); **AND** the whole-game Boot test (boot story 018) passes with `world_state` set.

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

**Status**: [x] `tests/integration/app/app_stage_seven_store_test.gd` created. In the real tree 0 of 8 pass (the app change is the lead's); with the change below in a scratch copy, 8 of 8 pass and `bash tests/run.sh integration/app` passes 98 of 98 (15 suites, the clean-end probe and the wiring catalogue included).

---

## Build notes (2026-12-14)

- The test reaches `Services.world_state`, `BootStages.stage_7` and `App.chance_writer_for_test` through `get`, `has_method` and `call`, so it loads and fails by assertion (not a parse error for every full run) until the app change lands. Stage order is read from `App._ready`'s text.
- World-structure story 013 had not landed: `stage_7` holds the store lines only; 013 appends its lines after them.
- Seen failing before the change: 0 of 8, exit 1, no script error. With the change (scratch copy), breaks, each restored: a registration before `chance` failed `test_the_booted_store_registers_chance_master_seed_first_ranged_and_required`; no seed range failed that test and `test_the_seed_field_takes_its_ends_and_refuses_beyond_them`; no `require` failed the first; stage 7 called after stage 9 failed `test_app_calls_stage_seven_after_stage_six_and_before_stage_nine`.
- Not checkable yet: boot story 018's whole-game test does not exist (that story is Ready).
- Lead ruling needed: the app change, to be made by the lead (the builder may not edit `src/app/`). Default: as follows, verified in a scratch copy.
  - `src/app/services.gd`, after `var input: InputSystem`: `## The one world-state store (stage 7; ADR-0003 Decision 12), handed to every holder of a saved field and never replaced: a new game clear()s it in place. Pre-fillable. Its chance writer is App's alone and has no field here (ADR-0005 Decision 4).` then `var world_state: WorldState`.
  - `src/app/boot_stages.gd`, a new `func stage_7(services: Services) -> FieldWriter` before `stage_9`, with a doc comment: `if services.world_state != null: return null`; `services.world_state = WorldState.new(services.logger)`; `var chance: FieldWriter = services.world_state.register(&"chance", "master_seed", StateClass.KEPT, TYPE_INT, [0, ChanceStreams.MASTER_SEED_MAX])`; `services.world_state.require("game/chance", "master_seed")`; `return chance`. Not appended to `built` (no `teardown()`).
  - `src/app/app.gd`: after `var _part_mover: PartMover = null`, `var _chance_writer: FieldWriter = null` with a comment (App's alone, for the new-game task only); in `_ready`, after `stages.stage_6(...)`, `_chance_writer = stages.stage_7(_services)`, and the comment "Stages 7 and 8 are not built" becomes "Stage 8 is not built"; a seam `func chance_writer_for_test() -> FieldWriter: return _chance_writer` with a doc comment (read-only, never handed to a module; null when the store was prefilled).
  - Also stale after the change: `BootStages.stage_9`'s doc comment ("Stages 7 and 8 are not built yet ... so this runs after stage 6").

## Lead rulings (2026-12-14, after build)

1. The app change is made by the lead exactly as the builder gave it: `Services.world_state`, `BootStages.stage_7(services) -> FieldWriter` (store, `chance` registered first with `master_seed` KEPT `TYPE_INT` in [0, `ChanceStreams.MASTER_SEED_MAX`], required), `App._chance_writer` with the `chance_writer_for_test()` seam, and `stage_9`'s stale comment fixed. `bash tests/run.sh integration/app`: 98 of 98, 8 of 8 in `app_stage_seven_store_test`.
2. Criterion 3's "whole-game Boot test (boot story 018) passes" is carried to boot story 018, which does not exist yet; this story closes on the other criteria.

## Dependencies

- Depends on: `story-001-state-class-and-field-registration.md`, `story-003-set-field-checks-every-value.md` (the range check the seed field carries); boot `story-010-boot-stages-2-to-6-in-order.md` (Complete)
- Sequenced with: world-structure `story-013-app-builds-world-structure-and-loads-gate-court.md` (both write `stage_7`)
- Unlocks: save-and-load `story-001-collect-step-and-bind-places.md`; world-structure `story-014-store-collect-and-place-tasks.md` (criterion 4)
