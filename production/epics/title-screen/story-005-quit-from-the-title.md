# Story 005: Quit on the title ends the game through Game flow's closing

> **Epic**: Title screen
> **Status**: Ready
> **Layer**: Presentation (`src/ui/screens/title/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

The epic says "Quit works." ADR-0004 Decision 8: beginning to close is step 1a (the window's close) or `quit_game()` from a screen's "Quit": Game flow emits `closing_began`, abandons Loading's begun tasks, and calls `AppExit.exit_after_frame()`; App's last `f7_between` step tears down and quits. The pause panel and Game flow's notices reach it through `ModeChoices`; the title's owner is system 35, so it has no handed capability that reaches `quit_game()`.

**Ruling** (technical director, 2026-12-13; ADR-0004 and ADR-0005 amendments of that date): Game flow gets a third narrow base, `GameQuit` (`src/flow/game_quit.gd`, one method `quit_game()`), answered by an adapter that `GameFlow.game_quit()` returns, made once in `_init` and holding only `quit_game`'s Callable (ADR-0005 Decision 3 rule 4). App hands it to `TitleOwner` at stage 10 (f) with the define; the owner gives it to its screen root through the root's `setup(parts, ...ports)`. Title keeps no `choices` (story 001 stands) and the owner is still not handed `ModeChoices` (story 002 stands). This was the producer's recommendation; the other routes and why they were not chosen are in ADR-0004's amendment.

**GDD**: `design/gdd/game-flow.md` (rule 19, closing never refused); epic scope
**Requirement**: `TR-title-005`
*Registered 2026-12-13 by this run; text in `docs/architecture/tr-registry.yaml`.*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks; ADR-0005: State management and dependency injection; ADR-0011: The interface layer
**ADR Decision Summary**: ADR-0004 Decision 8: `quit_game()` from F2 emits `closing_began`, abandons begun tasks, records the exit; F3 to F7 run; App tears down and quits after the frame. ADR-0004 amendment 2026-12-13 (A): a system 35 screen's "Quit" reaches it through `GameQuit`, called only from the screen's act in the kit's f2_input step. ADR-0005 Decision 4 and its amendment: a capability is an object App hands you; `GameQuit` goes to Title's owner at stage 10 (f).
**ADR Version**: ADR-0004 2026-12-12, amended 2026-12-13; ADR-0005 2026-12-12, amended 2026-12-13; ADR-0011 2026-12-13
**ADR status check**: all Accepted; the route is ADR-0004's amendment of 2026-12-13 (A). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: ADR-0004 P5: `get_tree().quit()` inside `_process` lets that `_process` finish. A test that must see a real quit runs App in a child engine process (boot rulings).

**Control Manifest Rules (Foundation, ADR-0005)**:
- Required: a capability is an object App hands you; never pass it on, store it elsewhere or make one. (ADR-0005 D4)
- Required: a test that must see a real `quit()` runs App in a child engine process; no quit seam is added to App. (boot rulings)
- Required: `GameQuit` goes only to a system 35 screen owner whose screen has a "Quit" entry, at stage 10 (f), and is called only from that screen's act in the kit's f2_input step. (ADR-0004 amendment 2026-12-13)
- Required: a screen owner may give what it was handed to its own screen root through the root's `setup`; the root passes it no further. (ADR-0005 amendment 2026-12-13)
- Required: an adapter holds Callables, never its owner; fakes live in `tests/support/fakes/`. (ADR-0005 D3)

---

## Acceptance Criteria

*From ADR-0004 Decision 8 applied to the title's Quit:*

- [ ] **GIVEN** the real game on the title in a child engine process, **WHEN** focus is moved to "quit" and `confirm` is pressed (scripted), **THEN** the confirm cue is asked for once, `closing_began` is emitted in that frame, the process exits after that frame with exit code 0, teardown ran once, and no fault is logged.

---

## Implementation Notes

- The screen's act for "quit" (`_act`, called by the kit from its `f2_input` step) calls `GameQuit.quit_game()`, never from a handler.
- `src/flow/game_quit.gd`: the `@abstract` base exactly as ADR-0004's amendment gives it. In `GameFlow`: a private inner adapter class holding `Callable(self, "quit_game")`, made once in `_init`, returned by `game_quit()`; it checks `is_valid()` and logs one fault if Game flow is gone (as story 031's `ModeChoicesAdapter` and App's `AppExitAdapter` do).
- `tests/support/fakes/recording_game_quit.gd`: `RecordingGameQuit`, counting calls, for the owner's own tests.
- ADR-0004 amendment Validation 8a is a unit test of the adapter: `game_quit()` returns the same object twice; its `quit_game()` emits `closing_began` once and calls `exit_after_frame` once; with Game flow gone, one fault and nothing else.
- Stage 10 (f): App hands `services.game_flow.game_quit()` to `TitleOwner` with its `ModeAsker` and the define. The owner is not handed `ModeChoices`.
- Sequencing: this story adds an accessor and an inner class to `src/flow/game_flow.gd`; start it only once no other builder has that file open.

---

## Out of Scope

- The window's close button (step 1a): frame-loop story 014.

---

## Files

- `src/flow/game_quit.gd` (new base), `src/flow/game_flow.gd` (`game_quit()` and its adapter)
- `src/ui/screens/title/title_owner.gd`, `src/ui/screens/title/title_screen.gd` (the act), `src/app/boot_stages.gd` (stage 10 (f) handout)
- `tests/support/fakes/recording_game_quit.gd`
- `tests/integration/title/title_quit_test.gd`, `tests/unit/flow/flow_game_quit_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/title/title_quit_test.gd` and `tests/unit/flow/flow_game_quit_test.gd`, passing under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/title-screen/story-002-title-screen-built-once-and-bound-to-title.md`; `production/epics/title-screen/story-003-title-entries-unavailable-with-reasons.md`; `production/epics/boot-and-composition-root/story-014-stage-10-sound-and-kit-show-the-title.md` (the stage 10 line this story extends); `production/epics/frame-loop-and-modes/story-014-closing-begins-in-any-mode.md`; `production/epics/boot-and-composition-root/story-012-closing-tears-down-in-the-last-frame.md`
- Unlocks: None
