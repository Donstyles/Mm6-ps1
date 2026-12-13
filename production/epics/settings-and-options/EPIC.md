# Epic: Settings and the options file

> **Layer**: Foundation (system 28 (Foundation in code, architecture § 3.3))
> **GDD**: docs/architecture/adr-0015-settings-and-the-options-file.md (system 28 has no GDD yet (Not Started in the systems index); ADR-0015 stands in, as architecture § 3.2 records)
> **Architecture Module**: `src/settings/` (Settings, `OptionsReader`, `SettingsDisk`, `DisplayHost`, `migrations/`), App's `OptionsHandout`
> **Milestone**: 1 (Technical setup) for reading and handing out options; writing the files waits on ADR-0003
> **Status**: Ready (parts Blocked: ADR-0003)
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: Not yet created: run `/create-stories settings-and-options`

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

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every validation item of the governing records that this module owns is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
- Reading a missing, damaged or newer file gives defaults and never stops Boot, proved by tests
