# Story 009: The live context follows Game flow's top at the next input step, and a held action is cancelled and waits on a change

> **Epic**: Input and bindings
> **Status**: Complete (all clauses closed; run /story-done)
> **Layer**: Foundation (`src/input/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

The same right trigger is `attack` in Exploring and `shown_hero_next` in Menu. When the context changes, anything held is cancelled and must be let go before it counts again (rule 17), so a held trigger cannot leak an action into a menu. Only `move`, `look` and `scroll` read held inputs at once.

**GDD**: `design/gdd/input-and-bindings.md` (rules 3, 17; AC-03, AC-20, AC-46)
**Requirement**: `TR-input-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: `_on_top_changed(top: TopState)` only records `top.context`; `read_input` applies it at the next input step; on a change every Down action gives CANCELLED first and its inputs go Waiting until released (`navigate` included); a CANCELLED press is no release (ADR-0009 Decisions 6, 7; ADR-0004 Decision 5).
**ADR Version**: ADR-0009 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: None.

**Control Manifest Rules (Input, ADR-0009)**:
- Required: contexts and overlays follow D6; rule 17 cancels. (ADR-0009 D6)
- Required: a CANCELLED press is no release. (ADR-0009 D7)

---

## Acceptance Criteria

*From ADR-0009 Validation 4 and Input AC-03, AC-20, AC-46:*

- [ ] **GIVEN** defaults and the right trigger held in Exploring, **WHEN** the top changes to a Menu mode, **THEN** in that next input step `attack` reports CANCELLED once, first, and `shown_hero_next` does not fire until the trigger is let go and pulled again (then once); a fresh full pull in Menu fires `shown_hero_next` once and no `attack`; W held into Menu fires no `navigate`; W held back into Exploring moves at once; and after the controller's first `confirm` slot is set to the right face button, `confirm` fires on it in Conversation too, with `back` on the bottom face button in Menu, Conversation and Text entry.

---

## Implementation Notes

- `TopState` and `top_changed` are ADR-0004's (frame-loop-and-modes epic); a test builds a `TopState` by hand.
- `context_changed(context)` is emitted from `read_input` when the live context changes.
- The AC-46 clause needs story 023's `set_slot`; if 023 is not built, keep that clause's test pending and name it in `/story-done`.

---

## Out of Scope

- Story 010: Blocked and Watching. Story 018: the pointer following the context.

---

## Files

- `src/input/input_system.gd`
- `tests/unit/input/input_contexts_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/input/input_contexts_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] `tests/unit/input/input_contexts_test.gd`, 10 tests pass.

---

## Dependencies

- Depends on: `production/epics/input/story-005-read-input-delivers-every-event-in-order.md`; `TopState` and `ModeRequests.top_changed` (frame-loop-and-modes epic)
- Unlocks: `production/epics/input/story-010-blocked-and-watching-discard-presses.md`, `production/epics/input/story-018-pointer-follows-game-flow-modes.md`

---

## Completion Notes

- Seen failing: `SCRIPT ERROR: Invalid call. Nonexistent function '_on_top_changed' in base 'RefCounted (InputSystem)'.` and `line 87: expected ["use:2"], got []`.
- Built: `_on_top_changed(top)` records the context; `read_input` applies it first (CANCELLED for each Down action, then every held input Waiting, release of a Waiting input is no event), emits `context_changed` before focus signals. Every down input is now noted, bound or not, so a key held into the new context stays quiet.
- OPEN, so the story is not Complete: (1) the right-trigger clause: analog pulls come with story 012, the test uses key E (`use` in Exploring, `tab_next` in Menu) as the same-input stand-in; (2) W held into Menu fires no `navigate`, and W held back into Exploring moves at once: need `navigate` (016) and `move` (013); `move` must read held state apart from the Waiting set; (3) AC-46 needs story 023's `set_slot`. Overlay end on a base change is for stories 024 and 026.

### Update (stories 012 and 013, 2026-12-13)

- Clause (1), the right trigger: CLOSED. Added `test_a_trigger_held_into_menu_cancels_attack_once_and_fires_the_menu_action_only_after_a_new_pull` and `test_a_fresh_full_pull_in_menu_fires_the_menu_action_once_and_no_attack`. Seen failing before story 012's code: `line 170: expected ["attack:0"], got []`, `line 172: CANCELLED once, first expected ["attack:2"], got []`, `line 188: expected ["shown_hero_next:0"], got []`.
- Clause (2): HALF closed. `test_w_held_across_menu_and_back_moves_at_once_because_move_reads_held_state_apart_from_waiting` (seen failing: `expected Vector2(0, -1), got Vector2(0, 0)`) covers "held back into Exploring moves at once". "W held into Menu fires no `navigate`" still needs story 016.
- Clause (3), AC-46: still open, needs story 023's `set_slot`.
- Status stays In Progress: open are the `navigate` half of (2) and (3).

### Update (story 016, 2026-12-13)

- Clause (2), "W held into Menu fires no navigate": CLOSED by `test_w_held_into_menu_fires_no_navigate_until_it_is_let_go_and_pressed_again` (seen failing with the Waiting filter broken: `line 197: W is Waiting: no navigate expected [], got ["navigate:0"]`). Clause (1) closed earlier.
- Open: clause (3), AC-46, needs story 023's `set_slot`. Status stays In Progress.

### Update (story 023, 2026-12-13)

- Clause (3), AC-46: CLOSED by `test_ac46_pad_confirm_given_the_right_face_button_moves_back_in_every_shared_context` in `tests/unit/input/input_rebinding_test.gd`: after the pad's first `confirm` slot is set to the right face button, `confirm` fires on it in Menu, Conversation and Text entry, `back` fires on the bottom face button in all three, and `use` keeps it in Exploring. Seen failing before story 023's code: `SCRIPT ERROR: Invalid call. Nonexistent function 'set_slot' in base 'RefCounted (InputSystem)'.`
- Every clause is now closed.
