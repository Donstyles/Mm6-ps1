# Story 021: A notice needs a safe choice and at most three, and the queue holds `notice_queue_max` in order

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 24: a notice has a safe choice and at most three choices; the kit queues notices up to `notice_queue_max` and shows them in the order raised; one more is refused and its asker told. The start-up data report notice and Settings' notice ride on this.

**GDD**: `design/gdd/interface-foundation.md` (rule 24; AC-33, AC-34)
**Requirement**: `TR-ui-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0011 Decision 6: `Notices.post(request) -> NoticeTicket` is a command from a step or a drain; from a handler, F6 or F7, one fault; the kit queues (`notice_queue_max`) and asks `request(&"notice", kit_asker)` for the head. ADR-0004 Decision 9: two askers of Notice.
**ADR Version**: ADR-0011 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic)
**Engine Notes**: None beyond the epic's.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: `Notices.post` is called from a step or an answer only. (ADR-0011 D6)

---

## Acceptance Criteria

*From Interface foundation AC-33 and AC-34 (ADR-0011 Validation 5, the cap and `post` from a handler):*

- [ ] **GIVEN** `Notices` with `RecordingModeRequests` and `notice_queue_max` 4, **WHEN** a notice is built with no safe choice or with four choices, **THEN** it is refused and reported; **WHEN** one notice is showing, four wait and another is posted, **THEN** it is refused and its ticket says so, and the five are shown in the order raised; **AND WHEN** `post` is called from a handler, **THEN** one fault is logged.

---

## Implementation Notes

- `notice_request.gd`, `notice_ticket.gd`, `notices.gd`.

---

## Out of Scope

- Story 022 to 024: answering, Game flow's notices, notices over a running world.

---

## Files

- `src/ui/kit/notice_request.gd`, `src/ui/kit/notice_ticket.gd`, `src/ui/kit/notices.gd`
- `tests/unit/ui/ui_notice_queue_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/ui/ui_notice_queue_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-010-a-screen-shows-the-frame-after-its-mode.md`
- Unlocks: `production/epics/interface-kit/story-022-notices-answered-and-focus-returns.md`
