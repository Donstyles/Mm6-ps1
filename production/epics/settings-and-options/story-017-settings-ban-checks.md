# Story 017: The ban check finds every planted settings breach and passes a clean tree

> **Epic**: Settings and the options file
> **Status**: Complete
> **Layer**: Foundation (system 28)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

`tools/ci/spine_check.sh` already checks that `OptionsEditor`, `Settings` and `DisplayServer.window_set_` stay in their folders (boot story 007). ADR-0015's other text rules are added here: only `src/settings/` touches the two files; no absolute user paths; `src/persistence/` and `src/settings/` never name each other's classes; no `ConfigFile`, `ProjectSettings.save_custom` or `DirAccess.copy`.

**GDD**: `docs/architecture/adr-0015-settings-and-the-options-file.md`
**Requirement**: `TR-settings-017`
*Registered 2026-12-13 by /create-stories; text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0015 Guidelines 1, 5 and the Alternatives' bans.*

**ADR Governing Implementation**: ADR-0015: Settings and the options file
**ADR Decision Summary**: Only `src/settings/` touches the two files; never `OS.get_user_data_dir`, `ProjectSettings.globalize_path` or an absolute path in logs; `src/persistence/` never names `Settings`, `OptionsView` or these files, `src/settings/` never names `WorldState` or `SaveFile` (CI grep); never `ConfigFile`, `ProjectSettings.set_setting`/`save_custom`, `DirAccess.copy` (Guidelines 1, 5; Alternatives).
**ADR Version**: 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: A text check; see `spine_check.sh`'s header for its limits.

**Control Manifest Rules (Foundation)**:
- Forbidden: only `src/settings/` touches files; never `OS.get_user_data_dir`, `globalize_path` or an absolute path in logs. (ADR-0015 G1)
- Forbidden: `src/persistence/` never names Settings or OptionsView; `src/settings/` never names WorldState or SaveFile. (ADR-0015 G5)
- Forbidden: `ConfigFile`, `ProjectSettings.set_setting`/`save_custom`, `DirAccess.copy`. (ADR-0015 Alternatives)

---

## Acceptance Criteria

*From ADR-0015 Guidelines 1 and 5 and its Alternatives:*

- [ ] **GIVEN** new labelled checks in `tools/ci/spine_check.sh` and a fixture tree planting one line of each breach (`"user://settings.json"` outside `src/settings/`, `OS.get_user_data_dir(`, `globalize_path(`, `ConfigFile`, `save_custom(`, `DirAccess.copy`, `Settings` in a `src/persistence/` file, `WorldState` in a `src/settings/` file), **WHEN** the check runs on the fixture tree and on the real `src/`, **THEN** it prints every planted line under its label and exits 1 on the fixture, and exits 0 on the real tree.

---

## Implementation Notes

- Extend the existing script; do not change its existing checks. `ProjectSettings.set_setting(` is already under "global state".

---

## Out of Scope

- The existing `Settings names outside their folders` check (boot story 007).

---

## Files

- `tools/ci/spine_check.sh`
- `tests/fixtures/spine/` (planted settings lines)
- `tests/integration/spine/spine_check_settings_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/spine/spine_check_settings_test.gd`, must exist and pass; watched failing on the planted tree.

**Status**: see Completion Notes

---

## Dependencies

- Depends on: `production/epics/boot-and-composition-root/story-007-ban-check-finds-planted-lines.md` (built)
- Unlocks: None

---

## Completion Notes (2026-12-13)

- Built: five labelled checks in `tools/ci/spine_check.sh` (option files outside settings, absolute user path, ConfigFile or file copy, persistence names Settings, settings names persistence); fixture `tests/fixtures/spine/settings_planted/`; `tests/integration/spine/spine_check_settings_test.gd` (4 tests).
- Seen failing first: `planted line S01 not reported` ... `S06`, `S08 not reported`, exit code asserted 1 held, plus the five label tests failing; S07 was already caught by the existing Settings-names check.
- Real tree exits 0.
