# Epic: Settings and the options file

> **Layer**: Foundation (system 28 (Foundation in code, architecture § 3.3))
> **GDD**: docs/architecture/adr-0015-settings-and-the-options-file.md (system 28 has no GDD yet (Not Started in the systems index); ADR-0015 stands in, as architecture § 3.2 records)
> **Architecture Module**: `src/settings/` (Settings, `OptionsReader`, `SettingsDisk`, `DisplayHost`, `migrations/`), App's `OptionsHandout`
> **Milestone**: 1 (Technical setup) for reading and handing out options; writing the files waits on ADR-0003
> **Status**: Ready (parts Blocked: ADR-0003)
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: 17 stories (see Stories below)

## Overview

This epic builds Settings: option values in `user://settings.json` and key bindings in `user://bindings.json`, each with a whole `schema` as its version and a chain of migration steps (ADR-0015). Every option is a row of its owner's `<slug>_options.json`, which gives its kind, range and default. Settings reads the options file with its own lenient `OptionsReader` (unknown name dropped, number clamped, wrong kind left unset) and the bindings file with ADR-0007's `check_text` and Input's spec. A missing, damaged or newer file never stops the game. Owners never hold Settings: App's `OptionsHandout` hears `options_changed(owner)` and hands each owner its typed options through `set_options`. Window mode and vsync reach the engine through a `DisplayHost`.

It is read at Boot stage 4, before Input and the kit, which is why it sits in Foundation (architecture § 3.3).

No registered requirement belongs to Settings alone: system 28 has no GDD. Its behaviour is fixed by ADR-0015 and by the requirements of the systems whose options it keeps (input, HUD, feedback, sound, movement), listed below.

Risks: Knowledge risk is MEDIUM for the window calls (probed headless only). Until ADR-0003 is accepted nothing is written, so an option changed on the title is lost at quit; that is the honest state, not a bug to work round.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0015: Settings and the options file | Options and bindings in two `user://` files, each versioned with migrations; owners' option rows as data; a lenient reader; App's `OptionsHandout` hands typed options to each owner | MEDIUM |
| ADR-0007: Data, configuration and text | Every knob is JSON under `assets/data/<slug>/`, read once at Boot by `DataCatalog` against schemas in code; typed sealed records; words from our own text tables behind `Text` | LOW |
| ADR-0004: Frame order, modes and clocks | One `FrameLoop._process` runs the same phases every frame; Game flow alone writes the world, stage and interface clocks in F1; a mode change accepted in frame N applies in F0 of N+1; Loading runs tasks a bounded slice a frame | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| none | No registered requirement belongs to this module alone; see Requirements served below | not applicable |

**Requirements covered by Accepted ADRs**: 0 / 0

### Untraced Requirements

None.

### Requirements served (stories live in the owning epic)

These cite ADR-0015, which this module implements; each is listed once, in its own system's epic, and its story there depends on this epic's.

TR-hud-021, TR-movement-014, TR-feedback-019

## Blocked Parts

Marked as `docs/architecture/control-manifest.md` (Manifest Version 2026-12-13) marks them. No story is written for these parts until the record is accepted.

- The write method (`.tmp`, read back, `.bak`, rename) and ADR-0003 D9's barred list: **Blocked until ADR-0003 is accepted** (ADR-0015 D6). Until then options can be changed in a run but are not written to disk.

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | [An option is a row of its owner's options table, checked by Settings' row spec](story-001-option-rows-are-checked.md) | Logic | In Review | ADR-0015, ADR-0007 |
| 002 | [OptionsReader drops, clamps or unsets each stored option value by its row](story-002-options-reader-checks-each-value.md) | Logic | In Review | ADR-0015 |
| 003 | [A file's version is decided first, and a wrong shape makes it damaged](story-003-options-file-shape-and-version.md) | Logic | In Review | ADR-0015, ADR-0007 |
| 004 | [With no files, Settings loads every option unset at its default, tells nothing and writes nothing](story-004-no-files-gives-every-default.md) | Logic | In Review | ADR-0015, ADR-0005 |
| 005 | [Stored and set option values read back, option_is_set tells chosen from default, and a reset unsets](story-005-set-values-read-back-and-reset.md) | Logic | In Review | ADR-0015 |
| 006 | [A damaged or unreadable main file falls back to a good .bak silently, else to defaults and one notice](story-006-damaged-file-falls-back.md) | Logic | Complete | ADR-0015 |
| 007 | [A file from a newer build is not read: a good .bak is used, else defaults and one notice](story-007-newer-file-is-not-read.md) | Logic | Complete | ADR-0015 |
| 008 | [Every older file version migrates step by step and reads clean; a failing step gives defaults and one fault](story-008-older-files-migrate.md) | Logic | Complete | ADR-0015, ADR-0009 |
| 009 | [The stored bindings rows are checked by Input's spec; a row naming a missing action is dropped and the rest handed on](story-009-bindings-file-rows-are-checked.md) | Logic | Complete | ADR-0015, ADR-0007, ADR-0009 |
| 010 | [options_changed is emitted only by step_settings, once per changed owner, never in a quiet frame](story-010-options-changed-only-from-the-step.md) | Logic | Complete | ADR-0015, ADR-0004, ADR-0006 |
| 011 | [Window mode and vsync reach the engine through DisplayHost once at Boot and once per change](story-011-engine-options-through-display-host.md) | Logic | In Progress | ADR-0015 |
| 012 | [The OptionsHandout hands every owner its options once at the end of Boot, and each change only to its owner](story-012-options-handout-hands-each-owner.md) | Logic | Complete | ADR-0015, ADR-0005 |
| 013 | [UserSettingsDisk reads a file, reports a missing one and a missing folder on the real engine](story-013-user-settings-disk-reads-on-the-engine.md) | Integration | Complete | ADR-0015 |
| 014 | [The game's user folder has the fixed custom name folded_kingdom](story-014-user-folder-has-the-fixed-name.md) | Config/Data | In Progress | ADR-0015 |
| 015 | [Every shipped options file passes the row spec and the slug rule, and each from_options reads only ids that exist](story-015-shipped-options-files-pass.md) | Integration | Complete | ADR-0015 |
| 016 | [When stored options or bindings could not be read, one Notice says so over the first base mode](story-016-unreadable-files-notice.md) | UI | In Progress | ADR-0015, ADR-0007, ADR-0006, ADR-0011 |
| 017 | [The ban check finds every planted settings breach and passes a clean tree](story-017-settings-ban-checks.md) | Integration | Complete | ADR-0015 |

Build order: 001 to 005, then input stories 001 to 006, then 009, 011 and 013 before boot story 010; the rest after. Choices made under the owner's standing leave ("You decide. Strong foundation.") by `/create-stories` on 2026-12-13:

- **Granularity.** `story_granularity: fine`: one criterion a story, each an ADR-0015 Validation item (system 28 has no GDD).
- **Requirement IDs.** TR-settings-001 to TR-settings-017, registered 2026-12-13 by this run (append only); the epic had no registered requirement of its own.
- **Blocked, no story written.** The write method and its timing (Decisions 6 and 7: `store_step`, `write_delay`, `.tmp`/`.bak` renames, `closing_began`), and so Validation 6's write half, 9, 10, 14's write half, 16 and 17: all wait on ADR-0003. Until then an option changed in a run is lost at quit.
- **Proposals.** `settings.window_mode` defaults to `windowed`.
- **Elsewhere.** Validation 15's before-frame-1 and wiring clauses are boot stories 014 and 018 and the events-and-wiring epic.
- **QL-STORY-READY: NOT ASSESSED.** The qa-lead agent could not be reached (the run was a subagent with no Agent tool); each story's QA Test Cases point to `/qa-plan`.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every validation item of the governing records that this module owns is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
- Reading a missing, damaged or newer file gives defaults and never stops Boot, proved by tests
