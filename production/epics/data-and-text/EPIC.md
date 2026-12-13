# Epic: Data catalogue and text

> **Layer**: Foundation (Platform `core/data` and `core/text`)
> **GDD**: docs/architecture/architecture.md (§ 8, Data. Platform module, no system GDD; its own requirements come from game-flow.md and interface-foundation.md)
> **Architecture Module**: `src/core/data/` (`DataCatalog`, `Schema`, `ValidationReport`, `DataSource`, `MemoryDataSource`), `src/core/text/` (`Text`), `assets/data/<slug>/`, `assets/text/<lang>/`
> **Milestone**: 1 (Technical setup)
> **Status**: Ready
> **Unblocked 2026-12-13**: ADR-0002 Accepted
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: 18 stories (see Stories below)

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

No part of this epic is Blocked now (`docs/architecture/control-manifest.md`, Manifest Version 2026-12-13.2, Blocked Until Accepted).

- Render-data knobs (`render_knobs.json`, `RenderSchema`, `RenderKnobs`): **Unblocked 2026-12-13: ADR-0002 Accepted** (ADR-0007, Enables row; ADR-0002 Key Interfaces). A story can now be written; the period-rendering epic also lists them as unblocked, so which epic writes it is open.

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | [The engine's JSON facts the loader rests on hold on 4.7.2](story-001-engine-json-facts-hold.md) | Logic | In Review | ADR-0007 |
| 002 | [JsonScan finds each repeated key and trailing comma with its line](story-002-json-scan-finds-repeats-and-commas.md) | Logic | In Review | ADR-0007 |
| 003 | [load_all gives one STOP or WARNING per file-level problem, in the report's form](story-003-load-all-file-outcomes.md) | Logic | In Review | ADR-0007 |
| 004 | [Each field kind takes its good values and refuses its bad ones, whole numbers by value](story-004-field-kinds-take-good-and-refuse-bad.md) | Logic | In Review | ADR-0007 |
| 005 | [Dotted keys follow the dotted-name rule, and a reference to a refused key is refused in its turn](story-005-dotted-keys-and-references.md) | Logic | In Review | ADR-0007 |
| 006 | [records() gives typed read-only arrays of sealed records, and a sealed record refuses a write](story-006-records-are-typed-and-sealed.md) | Logic | In Review | ADR-0007 |
| 007 | [A table refuses a repeated key and rows past its limit, and takes a second owner's rows under its own checks](story-007-tables-keys-limits-and-extra-rows.md) | Logic | In Review | ADR-0007 |
| 008 | [A bad value gets its declared outcome, and the loader never guesses cases a to c](story-008-bad-values-get-their-outcome.md) | Logic | In Review | ADR-0007 |
| 009 | [A limit read from another knob is applied after that knob is held, across knobs files](story-009-knob-limits-from-other-knobs.md) | Logic | In Review | ADR-0007 |
| 010 | [A nullable field keeps its type and carries a sealed set flag](story-010-nullable-fields-carry-a-set-flag.md) | Logic | In Review | ADR-0007 |
| 011 | [The schemas test builds every Schema and finds no schema fault](story-011-every-schema-builds-clean.md) | Logic | In Review | ADR-0007 |
| 012 | [The core knobs file loads and gives the Deferrer its cap](story-012-core-knobs-file-gives-the-deferrer-cap.md) | Logic | In Review | ADR-0007, ADR-0006, ADR-0005 |
| 013 | [Text.line gives the player's language, then English, then [key], and logs each miss once](story-013-text-line-falls-back-and-logs-once.md) | Logic | In Review | ADR-0007 |
| 014 | [count_line picks the plural form, number marks thousands, and a language change refills in place](story-014-counts-numbers-and-a-language-change.md) | Logic | Complete | ADR-0007 |
| 015 | [The ban check finds every planted data and text breach and passes a clean tree](story-015-data-and-text-ban-checks.md) | Integration | Complete | ADR-0007 |
| 016 | [Every shipped data and text file loads clean, every data-named key has English words and every English entry a note](story-016-shipped-data-and-text-load-clean.md) | Integration | Complete | ADR-0007 |
| 017 | [Each module's schema.md is written from its Schema, and a test fails when one differs](story-017-schema-docs-match-the-schemas.md) | Integration | Complete | ADR-0007 |
| 018 | [In a development build the data report Notice is asked for once, over the first base mode after Boot](story-018-data-report-notice-over-first-base-mode.md) | Integration | Ready | ADR-0007, ADR-0006, ADR-0011, ADR-0004 |

Build order is the numbering; boot story 010 needs 001 to 013. Choices made under the owner's standing leave ("You decide. Strong foundation.") by `/create-stories` on 2026-12-13:

- **Granularity.** `story_granularity: fine`: one criterion a story, each an ADR-0007 Validation item (or a group of its cases that one piece of code serves).
- **Requirement IDs.** TR-flow-017 (story 009, proved with test schemas; the real `think_interval` line is Creature behaviour's), TR-flow-021 (018), TR-ui-011 (013); the other fifteen carry TR-data-001 to TR-data-014 and TR-text-001, registered 2026-12-13 by this run (append only).
- **Added to scope.** `core_knobs.json`, `CoreSchema`, `CoreKnobs` and `CoreKnobsFactory` (story 012): ADR-0007's Migration Plan names it the first file, and boot story 010 reads the Deferrer's cap from it. The cap's range (1 to 100000) is a proposal.
- **Elsewhere.** Validation 15's stop half is boot stories 015 and 016; Validation 16 (export) is boot story 019.
- **No Blocked stories are written.** Render-data knobs waited on ADR-0002, accepted 2026-12-13; their story is not written yet.
- **QL-STORY-READY: NOT ASSESSED.** The qa-lead agent could not be reached (the run was a subagent with no Agent tool); each story's QA Test Cases point to `/qa-plan`.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every validation item of the governing records that this module owns is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
- No module reads a data dictionary outside `core/data`; unit tests use `MemoryDataSource`
