# Story 014: The game's user folder has the fixed custom name folded_kingdom

> **Epic**: Settings and the options file
> **Status**: In Progress
> **Layer**: Foundation (system 28; `project.godot`)
> **Type**: Config/Data
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

The options and save files must not move when the game's display name changes. ADR-0015's first story sets `application/config/use_custom_user_dir` with `custom_user_dir_name` `folded_kingdom` (F10). The name is fixed before the first public build: changing it later strands the player's files.

**GDD**: `docs/architecture/adr-0015-settings-and-the-options-file.md`
**Requirement**: `TR-settings-014`
*Registered 2026-12-13 by /create-stories; text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0015 Decision 1 and Validation 18 (Linux part).*

**ADR Governing Implementation**: ADR-0015: Settings and the options file
**ADR Decision Summary**: `use_custom_user_dir` true with `custom_user_dir_name` `folded_kingdom`; saves (`user://saves/`) share the folder (Decision 1).
**ADR Version**: 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: The folder on Windows (`%APPDATA%\folded_kingdom`) and macOS (`~/Library/Application Support/folded_kingdom`) is UNVERIFIED, from memory (ADR-0015 Engine Compatibility); Validation 18 checks it on real machines.

**Control Manifest Rules (Foundation)**:
- Required: `use_custom_user_dir` with `folded_kingdom`. (ADR-0015 D1)

---

## Acceptance Criteria

*From ADR-0015 Decision 1 and Validation 18:*

- [ ] **GIVEN** `project.godot` with `application/config/use_custom_user_dir=true` and `application/config/custom_user_dir_name="folded_kingdom"`, **WHEN** the test suite runs on Linux under the throwaway `XDG_DATA_HOME`, **THEN** a test finds `OS.get_user_data_dir()` equal to `TEST_USER_ROOT + "/folded_kingdom"`, and the smoke check passes; on Windows and macOS the folder is recorded by hand in `production/qa/evidence/settings-user-folder-evidence.md`.

---

## Implementation Notes

- One line pair in `project.godot`; the test lives in `tests/integration/settings/` (tests may call `OS.get_user_data_dir()`; `src/` may not).
- The Windows and macOS record (Validation 18) keeps this story open until run, as ADR-0015 says for manual items.

---

## Out of Scope

- Saves' folder: ADR-0003, Blocked.

---

## Files

- `project.godot`
- `tests/integration/settings/settings_user_folder_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Config/Data
**Required evidence**: smoke check pass (`production/qa/smoke-*.md`); `tests/integration/settings/settings_user_folder_test.gd` passing; the Windows and macOS record in `production/qa/evidence/settings-user-folder-evidence.md`.

**Status**: see Completion Notes

---

## Dependencies

- Depends on: `production/epics/settings-and-options/story-013-user-settings-disk-reads-on-the-engine.md`
- Unlocks: None

---

## Completion Notes (2026-12-13)

- Built: `project.godot` `config/use_custom_user_dir=true`, `config/custom_user_dir_name="folded_kingdom"`; `tests/integration/settings/settings_user_folder_test.gd` (2 tests, pass).
- Seen failing first: `FAIL settings_user_folder_test.gd::test_the_user_folder_is_the_throwaway_root_plus_folded_kingdom: expected "/tmp/tmp.taZTdtP588/folded_kingdom", got "/tmp/tmp.taZTdtP588/godot/app_userdata/The Folded Kingdom"`.
- Open: the Windows and macOS folder record in `production/qa/evidence/settings-user-folder-evidence.md` (by hand, real machines); the smoke check file `production/qa/smoke-*.md` for this story is not written.
- Note: the keys in `project.godot` are `config/use_custom_user_dir` and `config/custom_user_dir_name` (the story text omits the `config/` prefix inside `[application]`).
