# Story 011: Window mode and vsync reach the engine through DisplayHost once at Boot and once per change

> **Epic**: Settings and the options file
> **Status**: In Progress
> **Layer**: Foundation (system 28, `src/settings/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Settings' own two options are the engine's: window mode and vsync. They go through a `DisplayHost`, the one place allowed to reach the window, applied after the stage 4 read and on a change, never each frame (ADR-0015 Decision 9). Headless they are silent no-ops, so whole-game tests use the real host (boot story 010's ruling).

**GDD**: `docs/architecture/adr-0015-settings-and-the-options-file.md`
**Requirement**: `TR-settings-011`
*Registered 2026-12-13 by /create-stories; text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0015 Validation 12; Validation 19 (a real display) is its manual evidence.*

**ADR Governing Implementation**: ADR-0015: Settings and the options file
**ADR Decision Summary**: `settings.window_mode` (`windowed`, `fullscreen`) and `settings.vsync` (flag, default on) applied through `DisplayHost` after `load_files` and in `step_settings` on a change, never each frame; `EngineDisplayHost` maps them to `WINDOW_MODE_WINDOWED`, `WINDOW_MODE_FULLSCREEN` and `VSYNC_ENABLED`/`VSYNC_DISABLED` (Decision 9).
**ADR Version**: 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: `DisplayServer.window_set_mode` and `window_set_vsync_mode` probed headless only; `WINDOW_MODE_FULLSCREEN` as borderless is UNVERIFIED (ADR-0015 Engine Compatibility). Headless calls are no-ops (F9).

**Control Manifest Rules (Foundation)**:
- Required: `window_mode` and vsync go through `DisplayHost`. (ADR-0015 D9)
- Forbidden: `DisplayServer.window_set_*` outside `src/settings/`, `src/app/` and the options-screen factory. (ADR-0015 G6)

---

## Acceptance Criteria

*From ADR-0015 Validation 12:*

- [ ] **GIVEN** `Settings` with `RecordingDisplayHost`, **WHEN** `load_files` runs, 100 quiet frames of `step_settings` follow, then `settings.window_mode` is set to `fullscreen` and one more `step_settings` runs, **THEN** the host records exactly one window-mode call and one vsync call after `load_files`, none in the quiet frames, and exactly one window-mode call (`fullscreen`) and no vsync call after the change.

---

## Implementation Notes

- `src/settings/display_host.gd` (`@abstract`: `set_window_mode(mode: StringName)`, `set_vsync(on: bool)`), `src/settings/engine_display_host.gd`.
- **Manual evidence (Validation 19)**: on a real display, window mode both ways (the kit lays out again, the pointer follows) and vsync seen in frame times; a screenshot or log in `production/qa/evidence/settings-display-evidence.md`. The story stays open until run, as ADR-0015 says.

---

## Out of Scope

- The kit's relayout and Input's `window_fills_screen()`: their epics.

---

## Files

- `src/settings/display_host.gd`, `src/settings/engine_display_host.gd`, `src/settings/settings.gd`
- `tests/unit/settings/settings_display_host_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/settings/settings_display_host_test.gd`, must exist and pass; plus Validation 19's manual record in `production/qa/evidence/settings-display-evidence.md`.

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/settings-and-options/story-010-options-changed-only-from-the-step.md`
- Unlocks: `production/epics/boot-and-composition-root/story-010-boot-stages-2-to-6-in-order.md` (App builds `EngineDisplayHost`)


## Implementation Notes (2026-12-13, settings builder)

**Seen failing first**: `line 35: expected [[&"window_mode", &"fullscreen"]], got []` (no engine call on a change); `EngineDisplayHost` test: `Identifier "EngineDisplayHost" not declared`. After the code, all pass. `EngineDisplayHost` skips every call headless. Open: Validation 19, the manual real-display record in `production/qa/evidence/settings-display-evidence.md`.
