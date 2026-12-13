# Story 023: Game flow's notices are drawn and answered with `choose`, and a kit notice gives way to them without being lost

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Two askers own Notice instances. Game flow's (`stall`, `failure`, `quit_only`, `controller_lost`) are drawn from the recorded `TopState` and answered with `ModeChoices.choose(&"notice", choice)`; a Game flow notice displaces a kit notice, which stays at the queue's head and is asked again once the top is free; no notice takes an answer in the frame it is first shown.

**GDD**: `design/gdd/interface-foundation.md` (rule 24); `design/gdd/game-flow.md` (rules 17, 18)
**Requirement**: `TR-ui-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0011 Decision 6, "When they meet" and "A notice takes no answer in the frame it is first shown". ADR-0004 Decision 9: `ModeChoices` handed only to the interface layer; `choose` on a kit notice is refused.
**ADR Version**: ADR-0011 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic)
**Engine Notes**: None beyond the epic's.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: a kit notice is left with `leave(&"notice", kit_asker)`, never `ModeChoices`. (ADR-0011 D6)

---

## Acceptance Criteria

*From ADR-0011 Validation 5 (Game flow's notices) and the GDD's rule 24:*

- [ ] **GIVEN** the kit with `RecordingModeRequests` and a recording `ModeChoices`, **WHEN** a `TopState` with `notice_kind` `failure` is recorded, **THEN** the kit draws its words and one piece per choice and a picked choice goes to `choose(&"notice", choice)`; a `confirm` read in the frame it first shows does not reach `choose` and the same act a frame later does; a kit notice displaced by a Game flow notice stays at its queue's head and is asked again at the first step whose top is not a Notice; and a kit notice refused under a Game flow notice stays queued.

---

## Implementation Notes

*Technical director's note, 2026-12-13 (ADR-0004 Amendment 2026-12-13, B):* Game flow's failure and quit_only notices draw `TopState.message_key` as their text when it is set (fallback keys `sys.flow.load_failed`, `sys.flow.load_given_up`, `sys.flow.play_unsound`).

- Words per `notice_kind` are `sys.notice.<kind>.*` keys.

---

## Out of Scope

- Game flow's side: `production/epics/frame-loop-and-modes/story-032-game-flow-notices-and-the-kit.md`.

---

## Files

- `src/ui/kit/notices.gd`, `src/ui/kit/notice_screen.gd`
- `tests/integration/ui/ui_notice_game_flow_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/ui/ui_notice_game_flow_test.gd`, passing under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-022-notices-answered-and-focus-returns.md`; `production/epics/frame-loop-and-modes/story-031-mode-choices-table.md`, `production/epics/frame-loop-and-modes/story-032-game-flow-notices-and-the-kit.md`
- Unlocks: None
