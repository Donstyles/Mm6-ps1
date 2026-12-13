# Epic: Data catalogue and text

> **Layer**: Foundation (Platform `core/data` and `core/text`)
> **GDD**: docs/architecture/architecture.md (§ 8, Data. Platform module, no system GDD; its own requirements come from game-flow.md and interface-foundation.md)
> **Architecture Module**: `src/core/data/` (`DataCatalog`, `Schema`, `ValidationReport`, `DataSource`, `MemoryDataSource`), `src/core/text/` (`Text`), `assets/data/<slug>/`, `assets/text/<lang>/`
> **Milestone**: 1 (Technical setup)
> **Status**: Ready (parts Blocked: ADR-0002)
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: Not yet created: run `/create-stories data-and-text`

## Overview

This epic builds the one way data and words enter the game. Every tuning knob and definition is a JSON file under `res://assets/data/<slug>/`, read once at Boot by `DataCatalog` and checked against a `Schema` written in the owning module's code: kind, range, unit, owner, and what a bad value does (refuse the row, hold the number to its range, only report, or refuse the file). A refused required file stops the game before play. Play code never reads a dictionary: rows become typed records, sealed after Boot. Words come from our own JSON text tables behind `Text`, with Interface foundation rule 34's fallback and rule 33's values, plural forms and number marks; the engine's `TranslationServer` is not used (ADR-0007).

The coding standard that gameplay values are data-driven rests on this module. Unit tests inject `MemoryDataSource` and never touch a file.

Its own registered requirements are three: the `think_interval >= max_world_step` check when data is read (TR-flow-017), the data report notice in non-release builds (TR-flow-021), and every word from a keyed table (TR-ui-011). It serves the data requirements of every other epic, listed below.

Risks: Knowledge risk is LOW for the APIs used. JSON numbers arrive as floats, so whole numbers are judged by value (ADR-0007); a test pins it.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0007: Data, configuration and text | Every knob is JSON under `assets/data/<slug>/`, read once at Boot by `DataCatalog` against schemas in code; typed sealed records; words from our own text tables behind `Text` | LOW |
| ADR-0005: State and dependency injection | No autoloads or lookup; App builds every service in Boot stages into one `Services` record; narrow `@abstract` bases; capabilities are handed out; named chance streams; `teardown()` after the last frame | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-flow-017 | `think_interval >= max_world_step` checked when data is read | ADR-0007 ✅ |
| TR-flow-021 | Data report notice, non-release builds only, once over the first base mode after Boot | ADR-0006, ADR-0007, ADR-0011 ✅ |
| TR-ui-011 | Every word from a keyed table; keys by group; fallback then `[key]`; missing key logged once; the start-up failure screen the one exception (engine font, code English) | ADR-0007 ✅ |

**Requirements covered by Accepted ADRs**: 3 / 3

### Untraced Requirements

None.

### Requirements served (stories live in the owning epic)

These cite ADR-0007, which this module implements; each is listed once, in its own system's epic, and its story there depends on this epic's.

TR-flow-020, TR-behaviour-002, TR-behaviour-010, TR-behaviour-018, TR-roster-001, TR-roster-006, TR-roster-007, TR-roster-008, TR-roster-009, TR-roster-012, TR-party-002, TR-party-008, TR-actions-003, TR-actions-015, TR-hits-014, TR-hits-023, TR-conditions-001, TR-conditions-002, TR-conditions-004, TR-conditions-017, TR-feedback-019, TR-feedback-021

## Blocked Parts

Marked as `docs/architecture/control-manifest.md` (Manifest Version 2026-12-13) marks them. No story is written for these parts until the record is accepted.

- Render-data knobs: **Blocked until ADR-0002 is accepted** (ADR-0007, Enables row).

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every validation item of the governing records that this module owns is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
- No module reads a data dictionary outside `core/data`; unit tests use `MemoryDataSource`
