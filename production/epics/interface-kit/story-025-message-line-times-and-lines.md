# Story 025: A message shows for formula 6's time, at most `message_lines_max` at once, and a repeat restarts its time

> **Epic**: Interface foundation and the kit
> **Status**: Complete
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Formula 6 gives how long a message shows from its length. Rule 25: at most `message_lines_max` lines; a fourth waits until the first goes; asking for a message already showing shows one line and restarts its time.

**GDD**: `design/gdd/interface-foundation.md` (formula 6; rule 25; AC-36, AC-37)
**Requirement**: `TR-ui-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer
**ADR Decision Summary**: Decision 6: the message line is a model, `MessageLine`: `post(key, args)` from a step or an answer, timed by formula 6 in `Kit.present`, dropped on a base change, held under a sheet; the HUD draws it. `UiFormulas.message_time`.
**ADR Version**: ADR-0011 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic); pure GDScript here
**Engine Notes**: None.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: tests live in `tests/unit/ui/`. (ADR-0011 D10)

---

## Acceptance Criteria

*From Interface foundation AC-36 and AC-37:*

- [x] **GIVEN** the starting values, **THEN** a message of 39 characters shows for 3.84 s, one of 5 for 2.0 s and one of 120 for 8.0 s; **AND GIVEN** `message_lines_max` 3, **WHEN** four different messages are posted in one frame, **THEN** three show and the fourth shows when the first has gone; **WHEN** a message now showing is posted again, **THEN** one line shows and its time starts again.

---

## Implementation Notes

- `src/ui/kit/message_line.gd`; `message_time` in `ui_formulas.gd`.

---

## Out of Scope

- Story 026: holding and dropping. The HUD's drawing: HUD epic.

---

## Files

- `src/ui/kit/message_line.gd`, `src/ui/kit/ui_formulas.gd`
- `tests/unit/ui/ui_message_line_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/ui/ui_message_line_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] `tests/unit/ui/ui_message_line_test.gd`, 7 tests, passing

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-006-kit-node-layers-and-steps-at-boot.md`
- Unlocks: `production/epics/interface-kit/story-026-messages-held-under-a-sheet-dropped-on-a-base-change.md`

## Completion Notes (2026-12-13)

**Test first.** `tests/unit/ui/ui_message_line_test.gd` written before the code. Seen failing:

- First run: `SCRIPT ERROR: Parse Error: Could not find type "MessageLine" in the current scope.` and `Static function "message_time()" not found in base "UiFormulas".`
- Mutation, formula 6 without the clamp: `line 52: 5 characters, raised to message_min expected 2.0 within 0.0001, got 1.8`, `line 53: 120 characters, cut to message_max expected 8.0 within 0.0001, got 8.7`; restored.
- Mutation, no line limit: `line 90: three show, in the order asked expected [done, door, long], got [done, door, long, lock]`, `line 91: the fourth waits expected 1, got 0`; restored.
- Mutation, a repeat does not restart: `line 113: not gone at its first time expected [door], got []`; restored.
- Mutation, a repeat shows twice: `line 110: one line expected [door], got [door, door]`; restored.

**Built.** `UiFormulas.message_time(chars, base, per_char, min, max)` (formula 6). `MessageLine` (`src/ui/kit/message_line.gd`): `post(key, args)`, `present(now) -> int` (restarts repeats, removes spent ones with `UiFormulas.TIME_EPS`, shows waiting ones on free lines from `message_lines_max`; returns how many it showed), `showing(out)` (keys, per ADR-0011), `showing_words(out)` (words as shown, for the HUD), `waiting_count()`. A message's characters are counted from `Text.line(key, args)` when it shows. `Kit.messages()`; `Kit.present` times it from the interface clock (story 017's clause, passing at Stopped and at a quarter). Test words in memory: `tests/support/factories/message_texts.gd` (`MessageTexts`, no file read).

**Tests.** 7 in this file; tests/unit/ui 92 passed.

**Not built.** Rule 41's message cue (`ui_message`): `present` returns the count shown, but the kit asks no cue from it yet (AC-55's story). Story 026: holding and dropping. The HUD's drawing. No screenshot: nothing draws the message line in this story.

**Open, for a lead.** Rule 25 says a message identical to one *now showing* restarts its time. A duplicate posted while the first still *waits* (two posts in one frame with all lines full) is queued again and will show twice. Should a waiting duplicate fold into the waiting one?

### Lead rulings (2026-12-13, after the build)

1. A duplicate posted while the same message is still waiting folds into the waiting one (it never shows twice). Owed, carried to story 026.
2. The message cue (`ui_message`) is AC-55's story; the HUD draws the line.
