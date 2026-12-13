# Story 010: A screen is drawn whole the frame its mode applies, with focus and live input, and is gone the frame after `back`

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 1 (title path)
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 20: a screen asked for on frame N is not drawn on N; on N+1 its mode is on top, the whole screen is drawn, focus is on its first piece and a `confirm` on that frame acts. Rule 21: `back` at the last level closes it, gone the next frame. The title is shown this way when Game flow enters Title from Boot.

**GDD**: `design/gdd/interface-foundation.md` (rules 19 to 21; AC-26, AC-28)
**Requirement**: `TR-ui-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0004: Frame order, modes and clocks; ADR-0006: Event architecture
**ADR Decision Summary**: ADR-0011 Decision 6: `handle.open()` calls `request(mode_id, asker)`; `mode_changed` and `top_changed` are recorded in F0; that frame's `step_interface` adds the root under `Screens`, lays it out, opens its focus layer and delivers the frame's actions to it; closed roots are removed in the step and kept. ADR-0004: a change accepted in frame N applies in F0 of N+1. ADR-0006: the kit's handlers only record.
**ADR Version**: ADR-0011 2026-12-13; ADR-0004 2026-12-12; ADR-0006 2026-12-12
**ADR status check**: all Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Drive frames with `ManualClockSource` and `run_frames` (ADR-0004 D10).

**Control Manifest Rules (Presentation, ADR-0011)**:
- Forbidden: the kit and HUD emit no signal and hold no Deferrer; never `.connect(` in `src/ui/`. (ADR-0011 D6, Guidelines)
- Guardrail: opening a screen 33.3 ms or less. (ADR-0013 D6)

---

## Acceptance Criteria

*From Interface foundation AC-26 and AC-28 (ADR-0011 Validation 5, first part):*

- [ ] **GIVEN** the real Game flow with Exploring on top and a test sheet bound to a test mode, in a hand-driven `FrameLoop`, **WHEN** its owner asks for it on frame N, **THEN** nothing of it is drawn on N, and on N+1 its mode is on top, the whole sheet is under `Screens`, focus is on its first piece and a scripted `confirm` on N+1 acts; **AND WHEN** `back` is pressed at its last level on frame M, **THEN** on M+1 the sheet is not drawn, the world clock moves, and the root was instantiated once across two openings.

---

## Implementation Notes

- The kit records `_on_mode_changed` and `_on_top_changed` (wired by App at stage 11, Boot epic) and applies them at step 2 of `step_interface`.

---

## Out of Scope

- Story 016 and 017: the arrival motion. Story 029: swaps. Story 021 to 024: notices.

---

## Files

- `src/ui/kit/kit.gd`, `src/ui/kit/screens.gd`, `src/ui/kit/screen_handle.gd`
- `tests/integration/ui/ui_screen_shown_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/ui/ui_screen_shown_test.gd`, passing under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-006-kit-node-layers-and-steps-at-boot.md`, `production/epics/interface-kit/story-008-one-focus-moves-by-formula-4.md`, `production/epics/interface-kit/story-009-screen-definitions-are-checked.md`; `production/epics/frame-loop-and-modes/story-007-game-flow-applies-requests-next-frame.md`
- Unlocks: `production/epics/interface-kit/story-011-unavailable-keeps-place-focus-and-reason.md`, `production/epics/title-screen/story-002-title-screen-built-once-and-bound-to-title.md`
