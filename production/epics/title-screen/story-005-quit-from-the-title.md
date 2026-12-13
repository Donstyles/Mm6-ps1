# Story 005: Quit on the title ends the game through Game flow's closing

> **Epic**: Title screen
> **Status**: Blocked: BLOCKED: no accepted route from a system 35 screen to `GameFlow.quit_game()`. ADR-0004 Decision 9 accepts `ModeChoices.choose` only for modes Game flow owns, and `quit_game()` is on `GameFlow`, not on `ModeRequests` or `ModeChoices`. Needs a technical-director ruling recorded in ADR-0004's review record before implementing.
> **Layer**: Presentation (`src/ui/screens/title/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

The epic says "Quit works." ADR-0004 Decision 8: beginning to close is step 1a (the window's close) or `quit_game()` from a screen's "Quit": Game flow emits `closing_began`, abandons Loading's begun tasks, and calls `AppExit.exit_after_frame()`; App's last `f7_between` step tears down and quits. The pause panel and Game flow's notices reach it through `ModeChoices`; the title's owner is system 35, so it has no handed capability that reaches `quit_game()`.

**Recommended ruling** (producer, under the owner's standing leave; not decided here): App hands `TitleOwner` a narrow base with one method, built as an adapter holding only `GameFlow.quit_game`'s Callable (ADR-0005 Decision 3 rule 4), handed at stage 10 (f) with the define. The other way, a `choices` list on the Title row so `choose(&"title", &"quit")` is accepted, would make Game flow own a system 35 screen's act.

**GDD**: `design/gdd/game-flow.md` (rule 19, closing never refused); epic scope
**Requirement**: `TR-title-005`
*Registered 2026-12-13 by this run; text in `docs/architecture/tr-registry.yaml`.*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks; ADR-0005: State management and dependency injection; ADR-0011: The interface layer
**ADR Decision Summary**: ADR-0004 Decision 8: `quit_game()` from F2 emits `closing_began`, abandons begun tasks, records the exit; F3 to F7 run; App tears down and quits after the frame. ADR-0005 Decision 4: a capability is an object App hands you.
**ADR Version**: ADR-0004 2026-12-12; ADR-0005 2026-12-12; ADR-0011 2026-12-13
**ADR status check**: all Accepted; Blocked on the missing ruling above, not on a record's status.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: ADR-0004 P5: `get_tree().quit()` inside `_process` lets that `_process` finish. A test that must see a real quit runs App in a child engine process (boot rulings).

**Control Manifest Rules (Foundation, ADR-0005)**:
- Required: a capability is an object App hands you; never pass it on, store it elsewhere or make one. (ADR-0005 D4)
- Required: a test that must see a real `quit()` runs App in a child engine process; no quit seam is added to App. (boot rulings)

---

## Acceptance Criteria

*From ADR-0004 Decision 8 applied to the title's Quit:*

- [ ] **GIVEN** the real game on the title in a child engine process, **WHEN** focus is moved to "quit" and `confirm` is pressed (scripted), **THEN** the confirm cue is asked for once, `closing_began` is emitted in that frame, the process exits after that frame with exit code 0, teardown ran once, and no fault is logged.

---

## Implementation Notes

- Once ruled: the owner's act for "quit" calls the handed capability from the kit's `f2_input` step (the screen's act), never from a handler.

---

## Out of Scope

- The window's close button (step 1a): frame-loop story 014.

---

## Files

- `src/ui/screens/title/title_owner.gd`, `src/app/boot_stages.gd` (stage 10 (f) handout)
- `tests/integration/title/title_quit_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/title/title_quit_test.gd`, passing under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/title-screen/story-003-title-entries-unavailable-with-reasons.md`; `production/epics/frame-loop-and-modes/story-014-closing-begins-in-any-mode.md`; `production/epics/boot-and-composition-root/story-012-closing-tears-down-in-the-last-frame.md`
- Unlocks: None
