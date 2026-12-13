# Story 009: The stored bindings rows are checked by Input's spec; a row naming a missing action is dropped and the rest handed on

> **Epic**: Settings and the options file
> **Status**: Complete
> **Layer**: Foundation (system 28, `src/settings/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Settings stores the player's bindings but names no Input class: App builds `InputSchema.saved_bindings_spec(actions, version)` at stage 4 and hands it in. Settings reads `user://bindings.json` strictly with `DataCatalog.check_text`, and at stage 6 hands the checked rows to `InputSystem._init` and takes App's `BindingsSource` adapter through `bind_bindings`. Boot story 010 calls both.

**GDD**: `docs/architecture/adr-0015-settings-and-the-options-file.md`; `design/gdd/input-and-bindings.md` (Edge Cases, AC-36)
**Requirement**: `TR-settings-009`
*Registered 2026-12-13 by /create-stories; text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0015 Validation 8. (TR-input-019's applying half is input story 006.)*

**ADR Governing Implementation**: ADR-0015: Settings and the options file; ADR-0007: Data, configuration and text (`check_text`); ADR-0009: Input (Decision 11, the row form)
**ADR Decision Summary**: `bindings.json` is read with `DataCatalog.check_text` and the spec App hands in; a row naming an action, or an input whose text form no longer parses, is dropped and the rest kept; `saved_binding_rows()` gives the checked rows; `bind_bindings(source)` once at stage 6, a second call a fault (ADR-0015 Decision 3, Key Interfaces; ADR-0009 Decision 11).
**ADR Version**: ADR-0015 2026-12-13; ADR-0007 2026-12-12; ADR-0009 2026-12-13
**ADR status check**: all Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: None.

**Control Manifest Rules (Foundation)**:
- Forbidden: `src/settings/` never names an Input class; Settings takes the spec as a `FileSpec`. (ADR-0015 D3)
- Required: `bind_*` once; a second call is a fault. (ADR-0005)

---

## Acceptance Criteria

*From ADR-0015 Validation 8:*

- [ ] **GIVEN** a `bindings.json` in `MemorySettingsDisk` with three rows, one naming an action the spec does not list and one with an input text that no longer parses, and the spec from `InputSchema.saved_bindings_spec`, **WHEN** `load_files` runs, **THEN** `saved_binding_rows()` returns only the good row, each dropped row is one `REFUSED` entry naming the file and row, the file is not treated as damaged (nothing told), and `bind_bindings` takes a `RecordingBindingsSource` once and logs one fault on a second call.

---

## Implementation Notes

- `src/settings/bindings_source.gd` (`@abstract`, `saved_bindings(out: Array[Dictionary])`), `RecordingBindingsSource` in `tests/support/fakes/`.
- A test may build its own `FileSpec` for unit isolation, but one case uses the real `InputSchema.saved_bindings_spec` (input story 006), so the two agree.

---

## Out of Scope

- Input story 006: applying the rows (rule 7 on hand-edited clashes, new actions marked).
- Writing bindings: Blocked (ADR-0003).

---

## Files

- `src/settings/settings.gd`, `src/settings/bindings_source.gd`
- `tests/support/fakes/recording_bindings_source.gd`
- `tests/unit/settings/settings_bindings_file_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/settings/settings_bindings_file_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/settings-and-options/story-004-no-files-gives-every-default.md`, `production/epics/input/story-006-saved-binding-rows-are-applied.md`
- Unlocks: `production/epics/boot-and-composition-root/story-010-boot-stages-2-to-6-in-order.md`, `production/epics/settings-and-options/story-008-older-files-migrate.md`


## Implementation Notes (2026-12-13, settings builder)

**Seen failing first**: `line 43: [] expected 1, got 0` (saved_binding_rows empty) and `line 61: expected 0, got 3` (bindings_from DEFAULTS, not MAIN); `bind_bindings` was `Nonexistent function`. After the code, all 5 pass.
**Built**: `BindingsSource`, `RecordingBindingsSource`, `Settings.bind_bindings`, the bindings read in `load_files` (read half only). **Deviation**: `DataCatalog.check_text` checked only file-level rules, so a bad row could not be dropped; it now also runs the table's row checks (refused rows are `REFUSED` entries, `"rows"` holds the converted good rows; catalogue text keys untouched). The catalogue still logs each refusal. A refused or unreadable file sets `told_bindings` (full damaged/newer/older handling is stories 006-008).
