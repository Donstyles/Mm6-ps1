# Story 013: Text.line gives the player's language, then English, then [key], and logs each miss once

> **Epic**: Data catalogue and text
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (Platform `core/text`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Every word the player sees comes from a keyed table (Interface rule 34), through `Text`, our own loader of `res://assets/text/<lang>/<group>.json`; the engine's `TranslationServer` is not used because a key missing everywhere comes back bare with no hook for the log (ADR-0007 Decision 9). App builds `Text` at Boot stage 3, even when stage 2 stopped Boot, since the failure screen's words come from `sys`.

**GDD**: `design/gdd/interface-foundation.md` (rules 31 to 34)
**Requirement**: `TR-ui-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0007: Data, configuration and text
**ADR Decision Summary**: Text tables are `{"schema", "language", "group", "entries"}`, each entry `words` or `forms` and a `note`; key form two to five `[a-z0-9_]` words, the first the group, at most 64 characters; a bad key, a repeat or no words is reported and left out; text never stops Boot; `line(key, args)` falls back to English then `"[" + key + "]"` and logs the first miss of a key once; a missing placeholder stays as written and logs once (Decision 9).
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: `String.format` leaves a missing placeholder as written (measured, `tr_probe.gd`). `TranslationServer` and `tr()` are not used.

**Control Manifest Rules (Foundation)**:
- Required: every shown word through `Text.line`, `count_line` or `number`, from `res://assets/text/<lang>/<group>.json`; every English entry has a note. (ADR-0007 D9)
- Forbidden: `tr(`, `TranslationServer`, CSV or PO. (ADR-0007 D9)

---

## Acceptance Criteria

*From ADR-0007 Validation 12 (TR-ui-011's fallback and log):*

- [x] **GIVEN** `Text` over a `MemoryDataSource` with an English `ui` table and a test language table missing one key, **WHEN** `load_language(&"xx", report)` runs and `line` is called, **THEN** a key in `xx` gives the `xx` words, a key only in English gives the English words, a key in neither gives `[key]`, two calls for the same missing key log exactly one `warn` (tag `text`), a `{name}` value is filled from `args`, a missing placeholder stays as written and logs once, a bad key or an entry with no `words`/`forms` is left out with a report entry, and a missing text file is a `WARNING` that never sets `stops_boot()`.

---

## Implementation Notes

*From ADR-0007 Decision 9 and Key Interfaces (`Text`):*

- `class_name Text extends RefCounted`, `signal language_changed()`, `_init(source: DataSource, logger: Log)`, `load_language`, `line`, `has_words`, `check_keys`; file `src/core/text/text.gd`.
- Ship `assets/text/en/sys.json` with the start-up failure screen's keys (`sys.boot.failed.title`, `.body`, `.try_again`, `.quit`) and the number marks (`sys.number.thousands_mark`, `sys.number.decimal_mark`), each with a `note`.
- Group files are read through the same `DataSource` as data, parsed with `JSON.new().parse` and scanned with `JsonScan` (a repeated key reported).
- `Text` is handed by `setup` to every Node that shows words (ADR-0007 A5); it is never global.

---

## Out of Scope

- Story 014: `count_line`, `number`, and refilling on a change of language.
- Boot story 015: the failure screen's code-English last resort.

---

## Files

- `src/core/text/text.gd`
- `assets/text/en/sys.json`
- `tests/unit/text/text_line_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/text/text_line_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/data-and-text/story-003-load-all-file-outcomes.md` (`DataSource`, `ValidationReport`, `MemoryDataSource`)
- Unlocks: `production/epics/data-and-text/story-014-counts-numbers-and-a-language-change.md`, `production/epics/boot-and-composition-root/story-010-boot-stages-2-to-6-in-order.md`

---

## Implementation Notes (as built, 2026-12-13)

- Beyond the story: `count_line` and `number` and the refill/`language_changed` code are NOT yet written (story 014). `load_language` already refills in place and emits `language_changed` on each call.
- Text files are found by listing `assets/text/<lang>/`; an empty language folder is one WARNING. A key shown from English only (missing in the player's language) logs one `warn` too; a missing `{name}` logs once per key and name. A repeated key, a bad key, an entry with neither `words` nor `forms` (with `other`) is `REFUSED` and left out. A text file whose language, group or version does not match is a WARNING and skipped.
- `{name}` values are written with `str()`.
