# Story 005: Dotted keys follow the dotted-name rule, and a reference to a refused key is refused in its turn

> **Epic**: Data catalogue and text
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (Platform `core/data`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Option ids (`sound.master_volume`) and Sound's names (`creature.rat.windup`) are dotted keys; tables link to each other with `ref`. Both are checked at load so no unknown name ever reaches play (Decision 4). References are resolved repeatedly until nothing changes (Decision 6 step 4), so a chain of refusals settles.

**GDD**: `docs/architecture/architecture.md` (§ 8.2)
**Requirement**: `TR-data-005`
*Registered 2026-12-13 by /create-stories; text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0007 Validation 7, second part.*

**ADR Governing Implementation**: ADR-0007: Data, configuration and text
**ADR Decision Summary**: `dotted_key` is one or more segments, each a lower-case letter then lower-case letters, digits and `_`, joined by single dots, matched whole with `\A...\z`; it may key a table and be a `ref` target; a `ref` names an `ident` or `dotted_key` key existing after refusals (Decisions 4, 6).
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: `RegEx` with `\A` and `\z`; `$` accepts a final newline in this engine (measured 2026-12-13).

**Control Manifest Rules (Foundation)**:
- Required: identifier and dotted-name rules, anchored `\A...\z`. (ADR-0007 D4)

---

## Acceptance Criteria

*From ADR-0007 Validation 7 (dotted keys and references):*

- [x] **GIVEN** a table keyed by `dotted_key` and a second table with a `ref` to it, **WHEN** `load_all` runs, **THEN** `a.b_c.d1` is accepted and `A.b`, `a..b`, `.a`, `a.`, `a.1b` and `a.b` followed by a newline are each refused (one entry each), and a row of the second table whose `ref` names a refused key is refused in its turn, with references resolved until nothing more changes.

---

## Implementation Notes

- `RowSpec.dotted_key(key)` and `RowSpec.ref(key, table_id)`; a `ref` may name only an `ident` or `dotted_key` key (a schema fault otherwise, tested in story 011).
- References compare converted `StringName`s; a refused row in the target removes its key before the check, and the loop repeats while any row was refused in the last pass.
- `text_keys_from_id` is only for `ident`-keyed tables; a dotted key is never a word of a text key.

---

## Out of Scope

- Story 007: `key_slug_is_file_slug()` on a dotted key.

---

## Files

- `src/core/data/row_spec.gd`, `data_catalog.gd` (dotted-name rule, reference pass)
- `tests/unit/data/data_dotted_keys_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/data/data_dotted_keys_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/data-and-text/story-004-field-kinds-take-good-and-refuse-bad.md`
- Unlocks: `production/epics/data-and-text/story-007-tables-keys-limits-and-extra-rows.md`

---

## Implementation Notes (as built, 2026-12-13)

- Reference targets are the first key field of the named table; references are looked for in top-level fields, `object`, `list_of` and `rows_of` elements. Each pass removes every row with a missing target; passes repeat until none is removed.
