# Story 022: Only the mode on top can be left, and only by its owner's token

> **Epic**: Frame loop, clocks and modes
> **Status**: Ready
> **Layer**: Foundation (system 6 Game flow, `src/flow/`)
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

"Back" always leads out of a screen only because nobody else can close it. Ownership is a token App hands each asking module once at Boot; Game flow compares tokens, never labels, so a module cannot pose as another by naming it.

**GDD**: `design/gdd/game-flow.md` (rule 10; AC-11)
**Requirement**: `TR-flow-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks; ADR-0005: State management and dependency injection
**ADR Decision Summary**: ADR-0004 Decision 9: the asker that entered a mode owns it; Game flow compares tokens with `is_same`, never by label (P10); only the owner leaves, swaps or moves the phase of its mode; refusals "not on top", "not its owner". ADR-0005 Decision 4: a capability is an object you were handed.
**ADR Version**: ADR-0004 2026-12-12; ADR-0005 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `is_same` on RefCounted tokens (P10).

**Control Manifest Rules (Foundation)**:
- Required: `ModeAsker` tokens are compared with `is_same`. (ADR-0004 D9)
- Required: a capability is an object App hands you; never pass it on or make one. (ADR-0005 D4)

---

## Acceptance Criteria

*From GDD AC-11 and ADR-0004 Validation 5 (the label case):*

- [ ] **GIVEN** Exploring, a test Conversation and a test Service stacked in that order with different owners, **WHEN** Conversation's owner asks to leave Conversation, **THEN** it is refused "not on top"; **WHEN** any other asker, including a new `ModeAsker` made with Service owner's label, asks to leave Service, **THEN** it is refused "not its owner"; and the stack is unchanged next frame.

---

## Implementation Notes

*Derived from ADR-0004 Decision 9:*

- The same owner check guards `swap` and `next_phase` (stories 024, 025).

---

## Out of Scope

- `ModeChoices` for modes Game flow owns: story 031.

---

## Files

- `src/flow/game_flow.gd`
- `tests/unit/flow/flow_owner_only_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/flow/flow_owner_only_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-020-overlays-return-to-the-mode-beneath.md`
- Unlocks: `production/epics/frame-loop-and-modes/story-024-swap-is-one-change-a-frame.md`
