# Story 024: A notice over a running world shows only when it answers the player's own press of this frame or the last

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 2 (needs a running world)
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 24 (revised for Pillar 4): no system can stop the world with a notice on its own; over a running world a notice must name the player's press it answers, read on this frame or the last.

**GDD**: `design/gdd/interface-foundation.md` (rule 24; AC-61)
**Requirement**: `TR-ui-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0011 Decision 6: "Over a running world it names the press it answers (rule 24)"; a notice over a running world without a press is refused (Validation 5).
**ADR Version**: ADR-0011 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic)
**Engine Notes**: None beyond the epic's.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: `Notices.post` is called from a step or an answer only. (ADR-0011 D6)

---

## Acceptance Criteria

*From Interface foundation AC-61:*

- [ ] **GIVEN** Exploring and no press read on this frame or the last, **WHEN** a system posts a notice, **THEN** nothing is drawn, the world clock goes on and the ticket says dropped; **GIVEN** the same post naming a `use` press read this frame, or the frame before, **THEN** the notice shows on the next frame and the world clock stops; **GIVEN** a `use` press read two frames before, **THEN** nothing is drawn and the ticket says dropped.

---

## Implementation Notes

- `NoticeRequest` carries the press's stamp; the kit compares it with the presses it read.

---

## Out of Scope

- Story 021: the queue.

---

## Files

- `src/ui/kit/notices.gd`, `src/ui/kit/notice_request.gd`
- `tests/integration/ui/ui_notice_running_world_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/ui/ui_notice_running_world_test.gd`, passing under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-022-notices-answered-and-focus-returns.md`
- Unlocks: None
