# Story 016: When stored options or bindings could not be read, one Notice says so over the first base mode

> **Epic**: Settings and the options file
> **Status**: In Progress
> **Layer**: Foundation (App's `settings_notice.gd`, `src/app/`)
> **Type**: UI
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Input AC-36: when neither the stored bindings file nor an older copy can be read, every binding is its default and one notice is raised; a readable older copy gives no notice (ruling 32). The same holds for options. App's `settings_notice.gd` is built like the data report Notice, but in every build.

**GDD**: `design/gdd/input-and-bindings.md` (AC-36); `docs/architecture/adr-0015-settings-and-the-options-file.md`
**Requirement**: `TR-settings-016`
*Registered 2026-12-13 by /create-stories; text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0015 Decision 4 and Validation 20 (AC-36's notice).*

**ADR Governing Implementation**: ADR-0015: Settings and the options file; ADR-0007: Data, configuration and text (Decision 8's pattern); ADR-0006: Event architecture; ADR-0011: The interface layer
**ADR Decision Summary**: App's `settings_notice.gd` posts one Notice over the first base mode (text keys `ui.settings.unreadable_options`, `ui.settings.unreadable_bindings`) when `SettingsRead`'s told flags are set; a damaged main with a good `.bak` is only logged; nothing stops Boot (ADR-0015 Decision 4).
**ADR Version**: ADR-0015 2026-12-13; ADR-0007 2026-12-12; ADR-0006 2026-12-12; ADR-0011 2026-12-13
**ADR status check**: all Accepted (ADR-0011 names ADR-0002 for its world picture only). Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: None beyond the kit's.

**Control Manifest Rules (Foundation)**:
- Required: handlers only record or defer a named method (ADR-0006 D5); words through `Text`. (ADR-0007 D9)

---

## Acceptance Criteria

*From ADR-0015 Validation 20 and Input AC-36:*

- [ ] **GIVEN** a damaged `user://bindings.json` and no `.bak` at start, **WHEN** the windowed game boots to Title, **THEN** exactly one Notice is shown over Title with the `ui.settings.unreadable_bindings` words and bindings are the defaults (a retained screenshot); and in a stepped test, a good `.bak` gives no Notice request, a damaged `settings.json` with no copy gives one request with the options text, and both damaged give one Notice naming both.

---

## Implementation Notes

- `src/app/settings_notice.gd`, connected at Boot stage 11 to `ModeRequests.top_changed`, same shape as `data_report_notice.gd` (data-and-text story 018): `_posted` flag, one deferred `_post_report`, `Notices.post` from the drain; never over Boot or Exploring.
- Text entries in `assets/text/en/ui.json` with notes.
- Screenshot: `production/qa/evidence/settings-unreadable-bindings-notice.png`.

---

## Out of Scope

- The kit's `Notices`: interface-kit epic.

---

## Files

- `src/app/settings_notice.gd`, `src/app/boot_stages.gd` (stage 11 line)
- `assets/text/en/ui.json` (two keys)
- `tests/integration/settings/settings_notice_test.gd`
- `production/qa/evidence/settings-unreadable-bindings-notice.png`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: UI
**Required evidence**: a retained screenshot of the Notice over Title in `production/qa/evidence/`; the stepped test `tests/integration/settings/settings_notice_test.gd` passing.

**Status**: see Completion Notes

---

## Dependencies

- Depends on: `production/epics/settings-and-options/story-006-damaged-file-falls-back.md`; `production/epics/boot-and-composition-root/story-014-stage-10-sound-and-kit-show-the-title.md`; across epics, `ModeRequests.top_changed` (frame-loop-and-modes), the `Deferrer` (events-and-wiring) and `Notices.post` (interface-kit, no stories yet)
- Unlocks: None

---

## Completion Notes (2026-12-13)

- Built: `src/app/settings_notice.gd` (`SettingsNotice`: told flags, `_posted`, one deferred `_post_report`, never over boot/loading/exploring or an overlay, post through an injected Callable), two keys in `assets/text/en/ui.json`, `tests/integration/settings/settings_notice_test.gd` (5 tests, pass).
- Seen failing first: `BROKEN settings_notice_test.gd: the suite does not load` (SettingsNotice undefined).
- Open: (1) `Notices.post` does not exist (interface kit), so `post` is a seam; (2) no `wire_settings_notice` in `wiring.gd`, no stage 11 line, and Boot drops `load_files()`'s `SettingsRead` (`boot_stages.gd` stage 4), so the notice is never built in the game; the wiring catalogue's NOT_YET_WIRED row stays; (3) the windowed screenshot over Title `production/qa/evidence/settings-unreadable-bindings-notice.png` (no Title screen yet).

### Lead rulings (2026-12-13)

- **Flow slot builder:** the one line in Boot stage 10 (`services.game_flow.set_pause_on_focus_loss` as the handout's flow slot) is held for the owner's yes; the builder's edit to `src/app/boot_stages.gd` was refused by the session's permission check. The matching `app_stage_ten_test.gd` expectations are kept aside, not committed, until then.
- **Flow files edited for the new row** (`flow_schema.gd`, `schema.md`, `flow_factory.gd`, `flow_schema_test.gd`): accepted; the row needs them.
- **Story 016 wiring:** waits for `Notices` (its own epic). Then `Notices.post(words)` replaces the injected Callable, Boot stage 4 keeps the `SettingsRead`, and stage 11 gains `wire_settings_notice`.
- **Story 014:** the `config/` prefix is right; the story text is the slip. The Windows and macOS folder record needs real machines and stays open.
