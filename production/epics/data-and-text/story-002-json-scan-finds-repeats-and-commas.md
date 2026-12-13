# Story 002: JsonScan finds each repeated key and trailing comma with its line

> **Epic**: Data catalogue and text
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (Platform `core/data`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

The engine's parser lets a repeated key through (the last wins) and accepts a trailing comma. ADR-0007 refuses a data file with a repeated key and warns on a trailing comma, and Settings uses the same scanner on the player's files (ADR-0015 Decision 3). `JsonScan` is our own small scanner (about 60 lines) that finds both, with the line, on the raw text.

**GDD**: `docs/architecture/architecture.md` (§ 8.2)
**Requirement**: `TR-data-002`
*Registered 2026-12-13 by /create-stories; text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0007 Decision 3 and the scanner half of Validation 8.*

**ADR Governing Implementation**: ADR-0007: Data, configuration and text
**ADR Decision Summary**: After `JSON.new().parse`, `JsonScan.problems(text)` reports a repeated key (refuses the file) and a trailing comma (a warning), each with its line from 1 (Decision 3); Settings reuses it (Decision 11).
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Pure GDScript string walking; no engine API beyond `String`.

**Control Manifest Rules (Foundation)**:
- Required: scan for repeated keys with `JsonScan`. (ADR-0007 D3)
- Forbidden: `JSON.parse_string`. (ADR-0007 D3)

---

## Acceptance Criteria

*From ADR-0007 Decision 3 and Key Interfaces (`JsonScan`):*

- [x] **GIVEN** JSON texts with a key repeated in one object (at the top level and nested), a trailing comma before `}` and before `]`, the same key in two different objects, and a key-like word inside a string value, **WHEN** `JsonScan.problems(text)` runs, **THEN** it returns one `{"line", "what": &"repeated_key", "key"}` per repeat and one `&"trailing_comma"` per trailing comma, each with its line counted from 1, and nothing for the same key in two objects or for text inside strings (escaped quotes included).

---

## Implementation Notes

- `class_name JsonScan extends RefCounted`, one `static func problems(text: String) -> Array[Dictionary]`, file `src/core/data/json_scan.gd`.
- Run only on text the parser accepted (callers parse first); it need not recover from bad JSON.
- Track a key set per open object on a stack; strings honour `\"` and `\\` escapes.
- Used by `src/core/data/` and `src/settings/`; it never logs, it returns.

---

## Out of Scope

- Story 003: what the catalog does with each problem (STOP for a repeat, WARNING for a comma).
- Settings story 003: the options file treats a repeat as a WARNING instead.

---

## Files

- `src/core/data/json_scan.gd`
- `tests/unit/data/data_json_scan_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/data/data_json_scan_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/data-and-text/story-003-load-all-file-outcomes.md`, `production/epics/settings-and-options/story-003-options-file-shape-and-version.md`

---

## Implementation Notes (as built, 2026-12-13)

- `JsonScan.problems` reports a trailing comma with the comma's own line, a repeat with the line of the repeated use; a key is only a key when it is the first string after `{` or `,` in an object.
