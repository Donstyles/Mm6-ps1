# Story 022: A notice opens on its safe choice, `back` gives the safe answer, and focus returns to where it was

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 24: focus starts on the safe choice; `back` answers with it; an any-input notice is answered by any press, which moves nothing beneath. Rule 14: focus returns to the piece it had when a notice is answered; a screen that asks to be remembered reopens on its page within a session, and on its first after a restart.

**GDD**: `design/gdd/interface-foundation.md` (rules 14, 24; AC-20, AC-32, AC-35)
**Requirement**: `TR-ui-009`, `TR-ui-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0011 Decision 6: on the player's answer the kit sets the ticket and calls `leave(&"notice", kit_asker)`, never `ModeChoices`; a screen under a notice is Covered (drawn, focus at Rest, no input). Decision 4: when the layer above closes, focus returns to the piece it had. ADR-0004: Loading's context is Blocked; Notice's is Menu.
**ADR Version**: ADR-0011 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic)
**Engine Notes**: None beyond the epic's.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: the owner reads its ticket in a later step. (ADR-0011 D6)
- Forbidden: the kit emits no signal. (ADR-0011 D6)

---

## Acceptance Criteria

*From Interface foundation AC-32, AC-35 and AC-20:*

- [ ] **GIVEN** Loading (context Blocked) and a notice with "keep waiting" (safe) and "go back", **THEN** focus is on "keep waiting"; `back` tells its owner "keep waiting" and the Notice mode is left; `navigate` and `confirm` on "go back" tell it "go back"; **AND GIVEN** an any-input notice over a test sheet, **WHEN** the key bound to `navigate` down is pressed, **THEN** the notice is answered and focus on the sheet has not moved; **AND GIVEN** a screen with focus on its third piece, **WHEN** a notice is raised and answered, **THEN** focus is on the third piece again; a remembered screen closed on its second page reopens on it in the same session and on its first after a restart.

---

## Implementation Notes

- The Notice screen is one kit scene drawing both kinds (`src/ui/kit/notice_screen.tscn`).

---

## Out of Scope

- Story 023: Game flow's notices meeting the kit's.

---

## Files

- `src/ui/kit/notices.gd`, `src/ui/kit/notice_screen.tscn`, `src/ui/kit/notice_screen.gd`, `src/ui/kit/focus.gd`
- `tests/integration/ui/ui_notice_answer_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/ui/ui_notice_answer_test.gd`, passing under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-021-notices-are-checked-and-queued.md`
- Unlocks: `production/epics/interface-kit/story-023-game-flow-notices-and-kit-notices-meet.md`, `production/epics/data-and-text/story-018-data-report-notice-over-first-base-mode.md`

### Carried in from story 026 (2026-12-13)

- Test that a notice over a sheet keeps the message line held.
- The Pressed hand's tip touches its words on the kit sheet (`interface-kit-story-017-hand/arrival-09.png`): give the hand look row room.
