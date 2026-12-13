# Story 031: Each choice on a mode Game flow owns does what Decision 9's table says, and anything else is refused

> **Epic**: Frame loop, clocks and modes
> **Status**: Complete
> **Layer**: Foundation (system 6 Game flow, `src/flow/`)
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Screens over Pause, the stand-in Defeat and Game flow's notices cannot hold Game flow's private token, so they answer through `ModeChoices`, a second narrow base App hands only to the interface layer. This story completes the adapter.

**GDD**: `design/gdd/game-flow.md` (rules 11b, 16, 17, 18, 19)
**Requirement**: `TR-flow-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks; ADR-0005: State management and dependency injection
**ADR Decision Summary**: ADR-0004 Decision 9: `choose(mode_id, choice)` is accepted only when `mode_id` is on top, Game flow owns it, and the choice is one it offers; else refused with one fault; applied at the next F0. Table: `pause` resume, quit; `defeat` try_again (Loading with the launch tasks), quit; `notice` stall keep_waiting, give_up; failure try_again, quit; quit_only quit; controller_lost dismiss. ADR-0005 Decision 3: the adapter holds only method Callables.
**ADR Version**: ADR-0004 2026-12-12; ADR-0005 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: None.

**Control Manifest Rules (Foundation)**:
- Required: `ModeChoices` go only to the interface layer. (ADR-0004 D9)
- Required: an adapter holds Callables, never its owner. (ADR-0005 D3)

---

## Acceptance Criteria

*From ADR-0004 Validation 5a:*

- [ ] **GIVEN** Game flow's `mode_choices()` adapter, **WHEN** each row of Decision 9's choice table is chosen on its mode on top, **THEN** each does what the table says from the next frame (Pause `resume` puts the mode beneath on top; `quit` begins closing; Defeat `try_again` puts Loading alone with the launch tasks; each notice choice as stories 028 to 030 and 036); **AND WHEN** `choose` names a mode not on top, a mode Game flow does not own (a kit Notice), or a choice not offered, **THEN** each is refused with one fault and nothing is applied.

---

## Implementation Notes

*Derived from ADR-0004 Decision 9:*

- `ModeChoicesAdapter` as a private inner class of `GameFlow` holding Callables (as App's `AppExitAdapter` does, `src/app/app.gd`), returned by `mode_choices()`.
- Defeat's launch tasks are those `start` was given (rule 11b, an attempt starts as the first did).

---

## Out of Scope

- The screens that call it: title-screen, interface-kit and HUD epics.

---

## Files

- `src/flow/game_flow.gd`
- `tests/unit/flow/flow_mode_choices_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/flow/flow_mode_choices_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] `tests/unit/flow/flow_mode_choices_test.gd` passes under `bash tests/run.sh`.

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-030-leave-failure-give-up-and-overflow-end-play.md`, `production/epics/frame-loop-and-modes/story-025-defeat-phases-and-plates.md`
- Unlocks: `production/epics/frame-loop-and-modes/story-032-game-flow-notices-and-the-kit.md`

## Completion Notes

Seen-failing (before code): `FAIL ...flow_mode_choices_test.gd::test_pause_resume_puts_the_mode_beneath_on_top_next_frame  line 40: expected 0, got 1` and `line 43: expected &"exploring", got &"pause"`; also `test_pause_quit_begins_closing line 53: expected 0, got 1`, `test_defeat_quit_begins_closing line 92: expected true`, `test_a_choice_the_mode_does_not_offer_is_refused_with_one_fault line 128: expected &"not offered", got &"not its owner"`. Tests that passed at once (watching phase, kit notice, not on top, no choices): the Defeat-watching test was broken on purpose (phase gate removed): `line 103: expected 1, got 0`, restored. The kit-notice test cannot bite by itself, since a kit notice has no choices either way.
Built in `GameFlow._choose` with `_offered_choices` and `_try_again_from_defeat`; the adapter was `_Choices` already (story 030). Choices for a lead: (1) Pause and Defeat count as Game flow's by their row having `choices`, whoever asked for them (there is no Game flow token to check on a mode a test or Combat asked for); a Notice is Game flow's only by its token. (2) Defeat offers its choices only in its last (Menu) phase; in Watching `choose` is refused with one fault. (3) Try again reuses the same `LoadingTask` objects `start` was given; tasks must be re-runnable (`begin` restarts them). Reason announced is "asked by the player". Test rig `FlowRig` gained `build(with_title, extra_modes)`, `launch_tasks`, `launch_then`, and its Loading row may be entered from pause and defeat.

**Lead rulings, 2026-12-13:** the builder's choices 1 to 3 are accepted (Pause and Defeat are
Game flow's by their row's `choices`; Defeat offers choices only in Menu; "try again" reruns the
launch tasks, which must be re-runnable). Owed one-line GDD change (owner's yes): the edge case
"a stall check asks for a second Notice while one is open: refused" holds only for Game flow's
own notice (ADR-0004 Decision 9).
