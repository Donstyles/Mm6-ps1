# Story 015: The ban check finds every planted data and text breach and passes a clean tree

> **Epic**: Data catalogue and text
> **Status**: Complete
> **Layer**: Foundation (Platform `core/data`, `core/text`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

ADR-0007's Implementation Guidelines ask for CI greps: no `JSON.parse_string`, `JSON.to_native`, `tr(` or `TranslationServer` under `src/` (outside `src/persistence/`), no `_sealed` outside record files, no `load()` of a `.json`. Boot story 007 built `tools/ci/spine_check.sh` and left these to this epic (its Out of Scope).

**GDD**: `docs/architecture/architecture.md` (§ 8)
**Requirement**: `TR-data-012`
*Registered 2026-12-13 by /create-stories; text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0007's Implementation Guidelines (CI greps).*

**ADR Governing Implementation**: ADR-0007: Data, configuration and text
**ADR Decision Summary**: CI greps: no `JSON.parse_string`, `JSON.to_native`, `tr(` or `TranslationServer` under `src/` (outside `src/persistence/`); no `_sealed` outside record files (Implementation Guidelines; Decision 7).
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: A text check (grep); see `spine_check.sh`'s header for what text checks cannot see.

**Control Manifest Rules (Foundation)**:
- Forbidden: `JSON.parse_string`, `JSON.to_native`, `tr(`, `TranslationServer`, CSV or PO, or `load()` of a `.json` under `src/`. (ADR-0007 D3, D9)
- Forbidden: `_sealed` outside the record's own file. (ADR-0007 D7)

---

## Acceptance Criteria

*From ADR-0007 Implementation Guidelines (CI greps):*

- [x] **GIVEN** `tools/ci/spine_check.sh` with new labelled checks and a fixture tree in `tests/fixtures/spine/` planting one line of each breach (`JSON.parse_string(`, `JSON.to_native(`, `tr(`, `TranslationServer`, `load("...json")`, and `_sealed` written from a file that is not a record), **WHEN** the check runs on the fixture tree and on the real `src/`, **THEN** it prints every planted line under its label and exits 1 on the fixture, and exits 0 on the real tree; a `tr(` inside a longer name (`attr(`) is not matched.

---

## Implementation Notes

- Extend `tools/ci/spine_check.sh` (boot story 007's file) with `check` lines; do not rewrite its existing checks.
- "Record file": a file whose script declares `var _sealed`; the check flags `_sealed` in any other `.gd` under `src/`.
- `src/persistence/` is excluded from the `JSON.to_native` check only (ADR-0003's, Blocked).
- Extend boot story 007's test (`tests/integration/spine/`) with the new fixture cases rather than a second runner.

---

## Out of Scope

- Input's and Settings' greps: their epics (input story 030, settings story 017).

---

## Files

- `tools/ci/spine_check.sh`
- `tests/fixtures/spine/` (planted data and text lines)
- `tests/integration/spine/spine_check_data_text_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/spine/spine_check_data_text_test.gd`, must exist and pass under `bash tests/run.sh`; watched failing on the planted tree.

**Status**: [x] `tests/integration/spine/spine_check_data_text_test.gd` (4 tests, passing)

---

## Dependencies

- Depends on: `production/epics/boot-and-composition-root/story-007-ban-check-finds-planted-lines.md` (built)
- Unlocks: None

---

## Completion Notes

Seen failing before the new checks (script stashed): `FAIL ...test_planted_data_and_text_tree_reports_every_planted_line_and_exits_one` and `...lines_each_appear_under_a_label` (2 passed, 2 failed). Then run by hand on `tests/fixtures/spine/data_text_planted`: each of D01 to D06 printed under its label, exit 1; `attr(`, `my_str(`, `_sealed_array`, a record file's own `_sealed` and `JSON.to_native` under `src/persistence/` were left alone; real tree exit 0. Five labelled checks added to `tools/ci/spine_check.sh`. The test is a new file beside the story 007 test (the story's Files list names it), sharing no runner code. A comment in `text.gd` that named the engine's translation server was reworded because the text check matches comments.
