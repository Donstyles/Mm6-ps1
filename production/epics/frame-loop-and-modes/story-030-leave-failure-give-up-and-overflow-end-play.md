# Story 030: A failed leave task, giving up on one, or a Deferrer overflow ends play: Title, or quit only

> **Epic**: Frame loop, clocks and modes
> **Status**: Complete
> **Layer**: Foundation (system 6 Game flow, `src/flow/`)
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Some failures leave play unsound: an unload that failed half-way, or a drain that dropped answers. They cannot be retried. With a Title the player goes there (a base change discards the world); with none, a Notice offers quit only (rule 17, "an internal fault handled as a failed leave"). This story builds `_on_overflowed`, which events story 012 wires.

**GDD**: `design/gdd/game-flow.md` (rules 17, 18)
**Requirement**: `TR-flow-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time. Also serves TR-flow-012.)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks; ADR-0006: Event architecture
**ADR Decision Summary**: ADR-0004 Decision 4: a failure in `leave_tasks` cannot be retried: with a Title, Title with the message; with no Title, a `quit_only` Notice; giving up on the stall notice while a leave task is current is a leave-task failure; `GameFlow._on_overflowed()` only records, and the next F0 treats it exactly as a failed leave task. "Try again" after `FAILED` calls no `abandon`. ADR-0006 Decision 8 rule 5.
**ADR Version**: ADR-0004 2026-12-12; ADR-0006 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: None.

**Control Manifest Rules (Foundation)**:
- Required: a handler only records or defers. (ADR-0006 D5)
- Required: leave tasks are never retried. (ADR-0004 D4)

---

## Acceptance Criteria

*From ADR-0004 Validation 8:*

- [ ] **GIVEN** no Title row, **WHEN** a leave task returns FAILED, or `give_up` is chosen on the stall notice while a leave task is current, or `_on_overflowed(&"x", 3)` is called during a frame, **THEN** in each case the `quit_only` Notice (choice `quit`) is on top in the next frame, no leave task begins again, and `_on_overflowed` itself changed nothing in its own frame; **AND GIVEN** a Title row, each case puts Title on top in the next frame; and in story 029's try-again path no `abandon` is called after the one on `FAILED`.

---

## Implementation Notes

*Technical director's note, 2026-12-13 (ADR-0004 Amendment 2026-12-13, B):* a leave failure and the Deferrer overflow each set `TopState.message_key` on the change they cause: the failing task's key, or the fallback `sys.flow.load_given_up` for give up and `sys.flow.play_unsound` for the overflow. Story 029 adds the field and the first two keys; this story adds `sys.flow.play_unsound` to `assets/text/en/sys.json`.

*Derived from ADR-0004 Decision 4:*

- `_on_overflowed(_last_method: StringName, _dropped: int)` takes the signal's arguments so the wire check's arity rule passes (ADR-0006 Decision 10 rule 2); ADR-0004's Key Interfaces give this signature since the technical director's ruling of 2026-12-13.

---

## Out of Scope

- The wire from `Deferrer.overflowed`: `production/epics/events-and-wiring/story-012-overflow-ends-play-through-the-wire.md`.

---

## Files

- `src/flow/game_flow.gd`
- `tests/unit/flow/flow_leave_failure_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/flow/flow_leave_failure_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] `tests/unit/flow/flow_leave_failure_test.gd` passes under `bash tests/run.sh`.

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-029-failed-task-title-or-try-again.md`
- Unlocks: `production/epics/events-and-wiring/story-012-overflow-ends-play-through-the-wire.md`, `production/epics/frame-loop-and-modes/story-031-mode-choices-table.md`

## Completion Notes

Seen-failing (before code): `SCRIPT ERROR: Invalid call. Nonexistent function '_on_overflowed' in base 'RefCounted (GameFlow)'` and `FAIL ...test_a_failed_leave_task_with_no_title_offers_quit_only_and_never_begins_again  line 40: expected &"notice", got &"exploring"`. Built: `_on_overflowed` (records only), `_end_play`, `sys.flow.play_unsound`. Choices for a lead: (1) an overflow or failure with a Title row forces Title with no `entered_from` check (overflow can strike from Exploring) and overwrites a pending change without telling its asker; (2) Game flow's notices replace a notice on top at once (a kit asker is told `displaced`); (3) overflow raised in F2 of frame N is accepted in F0 of N+1 and on top in N+2 (the ADR's "next F0").

**Lead rulings and fix, 2026-12-13:** choices 2 to 5 of the builder's report are accepted
(choice 3: the overflow is on top one frame later than a literal reading of the AC, following
ADR-0004's "next F0 treats it as a failed leave task"). Choice 1 is fixed: a forced Title or Game
flow notice over an accepted change now tells that change's asker `displaced` once
(`_tell_forced_out`). Two tests in `flow_leave_failure_test.gd`, seen failing first: "line 147:
expected Array[String](["rig:notice:displaced"]), got Array[String]([])" and the same at line 160.
