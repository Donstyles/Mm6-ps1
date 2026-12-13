# Story 006: The player's saved binding rows are checked and applied at construction; a bad row is dropped and the rest kept

> **Epic**: Input and bindings
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (`src/input/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Bindings are the player's options, stored by Settings, never in a save. At Boot stage 6 `InputSystem._init` takes `settings.saved_binding_rows()` and `InputOptions.from_options(settings)` (ruling 31: Input is the one owner that needs its options to be built). This story builds `saved_bindings_spec`, `Bindings.apply_saved`, `saved_bindings` and `InputOptions`, all of which boot story 010 and settings story 009 use.

**GDD**: `design/gdd/input-and-bindings.md` (rule 7; Edge Cases; AC-36)
**Requirement**: `TR-input-019`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input; ADR-0015: Settings and the options file; ADR-0007: Data, configuration and text
**ADR Decision Summary**: Rows `{action, device, slot, inputs}` keyed by `action`, `device`, `slot`, holding only slots that differ from defaults; `InputSchema.saved_bindings_spec(actions, version)` refuses a row naming an unknown action, a device other than `keys`/`pad`, a slot outside 1 to 2, or an input that no longer parses; `Bindings.apply_saved` applies rule 7 in row order, dropping and logging a row that would break it; a new action whose default the player gave away is left unbound and marked (an essential one takes its default and the other is marked) (ADR-0009 Decision 11).
**ADR Version**: ADR-0009 2026-12-13; ADR-0015 2026-12-13; ADR-0007 2026-12-12
**ADR status check**: all Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: None.

**Control Manifest Rules (Input, ADR-0009)**:
- Required: every number from `InputTuning` or `InputOptions`. (ADR-0009 D5)
- Forbidden: an owner holding Settings or `OptionsView` (`from_options` reads, then lets go). (ADR-0015 D8)

---

## Acceptance Criteria

*From ADR-0009 Validation 7 and Input AC-36 (third clause):*

- [x] **GIVEN** the real `InputSystem` built with saved rows, **WHEN** the rows include a good change, one naming an action that does not exist, one with an unparsable input, one with slot 3, one that would leave an essential action unbound, and a default the player gave away that a new action needs, **THEN** the good change is in force, each bad row is dropped alone with one log line and its slot keeps its default, the new action is left unbound and marked (one notice owed), and `saved_bindings(out)` returns exactly the slots that differ from the defaults.

---

## Implementation Notes

- `InputSchema.saved_bindings_spec` (static), `Bindings.apply_saved(rows, marked) -> bool`, `Bindings.saved_rows(out)`, `InputSystem.saved_bindings(out)`.
- `src/input/input_options.gd`: one var per option named as its id less `input.`; `static func from_options(view: OptionsView) -> InputOptions` (queries only). `set_options` only stores for the next `read_input`.
- The "told once" notice for marked actions is raised through the same `SettingsRead`-like flag App reads; posting it is settings story 016's helper.

---

## Out of Scope

- Settings story 009: reading the file. Story 023: rule 7 at run time.

---

## Files

- `src/input/input_schema.gd` (`saved_bindings_spec`), `src/input/bindings.gd`, `src/input/input_options.gd`, `src/input/input_system.gd`
- `tests/unit/input/input_saved_bindings_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/input/input_saved_bindings_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/input/story-005-read-input-delivers-every-event-in-order.md`, `production/epics/settings-and-options/story-005-set-values-read-back-and-reset.md`
- Unlocks: `production/epics/settings-and-options/story-009-bindings-file-rows-are-checked.md`, `production/epics/boot-and-composition-root/story-010-boot-stages-2-to-6-in-order.md`

## Implementation Notes (as built, 2026-12-13)

- Built: `InputSchema.saved_bindings_spec` (static; the spec is built on a throwaway `Schema`, record is `SavedRow`), `Bindings.apply_saved`, `Bindings.saved_rows`, `InputSystem.saved_bindings`, `notice_owed`, `marked_actions`, `InputOptions.from_options`, `set_options` (stores for the next `read_input`). Test: `tests/unit/input/input_saved_bindings_test.gd`.
- Choices: `apply_saved` validates every row itself (the catalog's `check_text` checks the file, not rows). A "new action" is one whose default slot a row took while no row touches that slot; a clash with a slot another row changes is no clash, so a saved swap survives any row order; two rows giving one input away keep the first. An emptied slot is a saved row. Returns true when a notice is owed. Not watched failing first.
- Also: `assets/text/en/input.json` (group `input`; the text loader accepts it, though `Text.GROUPS` and the GDD say `action`) and `tests/integration/input/input_action_names_test.gd` (seen failing with the file moved away).

