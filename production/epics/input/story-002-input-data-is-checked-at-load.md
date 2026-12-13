# Story 002: Input's three data files are checked at load, and bad defaults refuse the actions file

> **Epic**: Input and bindings
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (`src/input/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Actions, default bindings, knobs and the player options' starting values are ADR-0007 data under `assets/data/input/` (Decision 10). A clash in the shipped defaults, an essential action left unbound or a reserved input in a slot is a fault in shipped data, so it refuses the file and Boot stops at the first start.

**GDD**: `design/gdd/input-and-bindings.md` (rules 4 to 7, 19; Tuning Knobs)
**Requirement**: `TR-input-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input; ADR-0007: Data, configuration and text; ADR-0015: Settings and the options file (`input_options.json` rows)
**ADR Decision Summary**: `InputSchema` declares `input_actions.json` (table, required: `id`, `shape`, `contexts`, `name_key`, `essential_keys`, `essential_pad`, `reserved_keys`, `reserved_pad`, `keys_1`, `keys_2`, `pad_1`, `pad_2`; a row check holds each slot to its shape; `check_across` refuses the file on a missing essential or code-named action, clashing defaults, an unbound essential or a reserved input in a slot), `input_knobs.json` (knobs, required, each clamped to the GDD's safe range, `trig_release` and `stick_release` held to their press value minus 0.05) and `input_options.json` (rows into `settings_options`) (ADR-0009 Decision 10).
**ADR Version**: ADR-0009 2026-12-13; ADR-0007 2026-12-12; ADR-0015 2026-12-13
**ADR status check**: all Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW (data only)
**Engine Notes**: None.

**Control Manifest Rules (Input, ADR-0009)**:
- Required: data lives in `assets/data/input/`. (ADR-0009 D10)
- Required: every number comes from `InputTuning` or `InputOptions`, except formula 6's 0.001. (ADR-0009 D5)

---

## Acceptance Criteria

*From ADR-0009 Decision 10 and Input AC-31 (second half):*

- [x] **GIVEN** `InputSchema` and test data on a `MemoryDataSource`, **WHEN** `load_all` runs, **THEN** good rows become sealed `ActionDef`s and the knobs a sealed `InputTuning`; stored `trig_press` 0.25 and `trig_release` 0.30 give `trig_release` 0.20 with one `CLAMPED`; a slot holding an input that does not fit the action's shape refuses the row; and the actions file is refused (a `STOP`) when two actions sharing a context have the same default input, an essential action has no default on a device, a reserved input sits in a slot, or an action named in code is missing.

---

## Implementation Notes

- `src/input/input_schema.gd`, `action_def.gd` (`enum Shape`), `input_tuning.gd`; the three files in `assets/data/input/` with every GDD Tuning Knob (Design) and option (Player) row.
- The list of actions named in code is a const in `input_schema.gd`, so the cross check and the code agree.
- `InputOptions` (`input_options.gd`) and `from_options` are story 006's.

---

## Out of Scope

- Story 003: the shipped defaults matching the GDD's tables.
- Story 006: `saved_bindings_spec` and `InputOptions`.

---

## Files

- `src/input/input_schema.gd`, `src/input/action_def.gd`, `src/input/input_tuning.gd`
- `assets/data/input/input_actions.json`, `input_knobs.json`, `input_options.json`
- `tests/support/factories/action_defs.gd`
- `tests/unit/input/input_data_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/input/input_data_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/input/story-001-input-codes-and-device-from-class.md`; `production/epics/data-and-text/story-011-every-schema-builds-clean.md`; `production/epics/settings-and-options/story-001-option-rows-are-checked.md`
- Unlocks: `production/epics/input/story-003-shipped-input-data-matches-the-tables.md`, `production/epics/input/story-005-read-input-delivers-every-event-in-order.md`

---

## Implementation Notes (as built, 2026-12-13)

- Built `InputSchema` (`CODE_ACTIONS` const, slot-shape row check `slot_fault`, `check_across` STOP on a missing code action, a default shared in a common context, an essential action with no default (reserved counts), a reserved input in a slot), `ActionDef`, `InputTuning`, and the three data files. Lists of input texts are `list_of` of a `one_of` over `InputCode.all_texts()` (no string field kind exists). `trig_release`/`stick_release` are held by a knobs row check (`hold` plus rewriting the value), since a knob limit cannot subtract 0.05.
- Slot shapes: button/held one button (keys, mouse button, wheel, pad button or pull); pair one stick (or mouse motion) or four buttons; directions one stick or four buttons; one_axis one stick or two buttons. A device mismatch refuses the row. `input_options.json` is declared as `extra_rows_file` into `settings_options` and carries the Player options of the GDD (ids of ADR-0015 Decision 10).
- `name_key` texts (`input.<id>.name`) are named in data but no text file holds them yet (the writer's; nothing checks them before Boot story 010). `InputOptions`/`saved_bindings_spec` are story 006.
