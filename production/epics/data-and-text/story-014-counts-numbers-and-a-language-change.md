# Story 014: count_line picks the plural form, number marks thousands, and a language change refills in place

> **Epic**: Data catalogue and text
> **Status**: Complete
> **Layer**: Foundation (Platform `core/text`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Interface rule 33 asks for plural forms and number marks. `TranslationServer.format_number` does not group thousands (measured), so `Text.number` uses the `sys` table's marks. The MVP ships English only; `count_line` holds the language's rule in code.

**GDD**: `design/gdd/interface-foundation.md` (rule 33)
**Requirement**: `TR-text-001`
*Registered 2026-12-13 by /create-stories; text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0007 Validation 13.*

**ADR Governing Implementation**: ADR-0007: Data, configuration and text
**ADR Decision Summary**: `count_line(key, count, args)` picks the form by the language's rule (English: `one` for 1, else `other`); no rule or no form falls to `other`, then English; `number(value, decimals)` uses `sys.number.thousands_mark` and `.decimal_mark`; a change of language refills in place and emits `language_changed` (Decision 9).
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: None.

**Control Manifest Rules (Foundation)**:
- Required: every shown word through `Text.line`, `count_line` or `number`. (ADR-0007 D9)

---

## Acceptance Criteria

*From ADR-0007 Validation 13:*

- [x] **GIVEN** `Text` with English loaded and an entry with `one` and `other` forms, **WHEN** `count_line` is called for 1, 0, 2 and 5, `number(1234567.5, 1)` is called, and `load_language` is called again for another language, **THEN** 1 gives the `one` form and 0, 2 and 5 the `other` form with `{count}` filled; the number reads `1,234,567.5`; the second `load_language` keeps the same `Text` object, its lines change to the new language, and `language_changed` is emitted exactly once.

---

## Implementation Notes

- `count_line(key: StringName, count: int, args: Dictionary = {}) -> String`; `number(value: float, decimals: int) -> String`.
- `{count}` is set from `count` through `number(count, 0)`.
- No gender or context argument (Decision 10 leaves it to ADR-0016).

---

## Out of Scope

- Languages other than English (ADR-0016, not written).

---

## Files

- `src/core/text/text.gd`
- `tests/unit/text/text_counts_and_numbers_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/text/text_counts_and_numbers_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] `tests/unit/text/text_counts_and_numbers_test.gd` (9 tests, passing)

---

## Dependencies

- Depends on: `production/epics/data-and-text/story-013-text-line-falls-back-and-logs-once.md`
- Unlocks: None

---

## Completion Notes

Seen failing before the code: `SCRIPT ERROR: Invalid call. Nonexistent function 'number' in base 'RefCounted (Text)'.` (run exit failed). Added `Text.count_line` and `Text.number` (marks read from `sys.number.*` in the player's language, then English, then "," and "."). Choices: a language other than English has no plural rule in code and uses `other`; `count_line` on a missing key gives `[key]` and logs once.
