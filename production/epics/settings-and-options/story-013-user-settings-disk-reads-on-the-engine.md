# Story 013: UserSettingsDisk reads a file, reports a missing one and a missing folder on the real engine

> **Epic**: Settings and the options file
> **Status**: Complete
> **Layer**: Foundation (system 28, `src/settings/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

App builds the real `UserSettingsDisk` at stage 4 (boot story 010's ruling: devices handed to one module are built real, and Boot tests run under a throwaway `user://`). Settings' unit tests use `MemorySettingsDisk`; this test proves the real one's read half on the engine.

**GDD**: `docs/architecture/adr-0015-settings-and-the-options-file.md`
**Requirement**: `TR-settings-013`
*Registered 2026-12-13 by /create-stories; text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0015 Validation 14, read half.*

**ADR Governing Implementation**: ADR-0015: Settings and the options file
**ADR Decision Summary**: `UserSettingsDisk(root)` is the only code touching the files; it may name `FileAccess.open`, `get_open_error`, `get_file_as_string`, `file_exists`; `read_text` returns `OK`, `ERR_FILE_NOT_FOUND` or `ERR_FILE_CANT_OPEN` with the text in `out[0]`; log lines name files only as `user://<name>` (Guideline 1; Key Interfaces).
**ADR Version**: 2026-12-13
**ADR status check**: Accepted. Validation 14's write, rename and remove cases rest on Decision 6, **Blocked until ADR-0003 is accepted**; `write_text`, `rename` and `remove` stay unimplemented (a fault if called) until then. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: `FileAccess` read calls, LOW (architecture § 4.2 row 28). `OS.get_user_data_dir()` follows `XDG_DATA_HOME` on Linux (probed 4.7.2, boot story 010).

**Control Manifest Rules (Foundation)**:
- Forbidden: only `src/settings/` touches files, through `SettingsDisk`. (ADR-0015 G1)
- Forbidden: `OS.get_user_data_dir`, `globalize_path` or an absolute path in logs. (ADR-0015 G1)
- Test rule: `tests/run.sh` gives each run a throwaway `user://`. (boot rulings)

---

## Acceptance Criteria

*From ADR-0015 Validation 14 (read half):*

- [ ] **GIVEN** `bash tests/run.sh` (throwaway `user://`) and `UserSettingsDisk` with root `user://test_settings/`, **WHEN** the test writes a file there with the engine directly and then calls `exists` and `read_text`, and calls both for a missing file and for a missing folder, **THEN** the written file reads back `OK` with the same text, a missing file gives `exists` false and `ERR_FILE_NOT_FOUND`, a missing folder gives the same with no crash, no log line holds an absolute path, and the test asserts `OS.get_user_data_dir()` begins with `TEST_USER_ROOT`.

---

## Implementation Notes

- `src/settings/user_settings_disk.gd`. The test's own setup may use `FileAccess` directly (tests are outside `src/`).

---

## Out of Scope

- Writes, renames and removes on the engine: Blocked (ADR-0003).

---

## Files

- `src/settings/user_settings_disk.gd`
- `tests/integration/settings/settings_user_disk_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/settings/settings_user_disk_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/settings-and-options/story-004-no-files-gives-every-default.md`; the throwaway `user://` of `production/epics/boot-and-composition-root/story-010-boot-stages-2-to-6-in-order.md` (`tests/run.sh`; if this story lands first, it adds that `run.sh` change itself, as boot story 010 describes it)
- Unlocks: `production/epics/boot-and-composition-root/story-010-boot-stages-2-to-6-in-order.md`


## Implementation Notes (2026-12-13, settings builder)

**Seen failing first**: `Parse Error: Could not find type "UserSettingsDisk" in the current scope.` After the code, 3 pass under the throwaway `user://`. Write, rename and remove log a fault and return `ERR_UNAVAILABLE` (ADR-0003).
