# Story 029: Swapping one sheet for another is one change: the world never runs between them

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 22: a swap replaces one screen with another in one change, so the level in force stays Stopped every frame and the world clock does not move.

**GDD**: `design/gdd/interface-foundation.md` (rule 22; AC-30); `design/gdd/game-flow.md` (rule 8)
**Requirement**: `TR-ui-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0011 Decision 6 item 6: `handle.swap_to(other)` calls `ModeRequests.swap`. ADR-0004: `swap` is one change applied at the next F0.
**ADR Version**: ADR-0011 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic)
**Engine Notes**: None beyond the epic's.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Forbidden: the kit emits no signal and holds no Deferrer. (ADR-0011 D6)

---

## Acceptance Criteria

*From Interface foundation AC-30:*

- [ ] **GIVEN** the real Game flow with Exploring and test sheet A on top, **WHEN** a swap to test sheet B is asked, **THEN** on the next frame the stack is Exploring then B, the level in force was Stopped on every frame, and the world clock moved 0 s.

---

## Implementation Notes

- `ScreenHandle.swap_to`.

---

## Out of Scope

- Game flow's swap rules: `production/epics/frame-loop-and-modes/story-024-swap-is-one-change-a-frame.md`.

---

## Files

- `src/ui/kit/screen_handle.gd`
- `tests/integration/ui/ui_swap_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/ui/ui_swap_test.gd`, passing under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-010-a-screen-shows-the-frame-after-its-mode.md`; `production/epics/frame-loop-and-modes/story-024-swap-is-one-change-a-frame.md`
- Unlocks: None
