# Story 019: The game draws its own pointer, pixel for pixel with the mouse, and hides it when a controller is active

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 45: in the Menu context with keyboard and mouse active the game's pointer is drawn and the desktop's is not; it follows the mouse exactly; over a text field it is the text bar; with a controller active it is not drawn. On the title this is the pointer the player sees.

**GDD**: `design/gdd/interface-foundation.md` (rule 45; AC-60)
**Requirement**: `TR-ui-017`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0009: Input
**ADR Decision Summary**: ADR-0011 Decision 5: `KitPointer` is a `Node2D` at the pointer's pixel, set in the kit's step, nib at its origin, `pointer_size` units high, shown only while `PointerState.mode` is Free; the text bar over a field being typed in. ADR-0009 hides the desktop pointer (`MOUSE_MODE_HIDDEN` in a window, `CONFINED_HIDDEN` fullscreen).
**ADR Version**: ADR-0011 2026-12-13; ADR-0009 2026-12-13
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: The spike measured a `Node2D` exact where a snapped `Control` was 1 px off.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: the pointer is `KitPointer`, a Node2D. (ADR-0011 D5)
- Forbidden: no stick moves the pointer (Input rule 10). (ADR-0009)

---

## Acceptance Criteria

*From Interface foundation AC-60:*

- [ ] **GIVEN** the Menu context with keyboard and mouse active, **THEN** `KitPointer` is visible and the mouse mode hides the desktop pointer; **WHEN** the mouse moves by one screen pixel, **THEN** the pointer moves by one screen pixel; **WHEN** it is over a text field, **THEN** it draws the text bar; **WHEN** a controller becomes active, **THEN** it is not drawn.

---

## Implementation Notes

- `src/ui/kit/kit_pointer.gd`; its picture is a `ui_look.json` row (`pointer_size`), stand-in until the art director's.

---

## Out of Scope

- Story 018: what the pointer does.

---

## Files

- `src/ui/kit/kit_pointer.gd`, `assets/data/ui/ui_look.json` (pointer row)
- `tests/integration/ui/ui_pointer_drawn_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/ui/ui_pointer_drawn_test.gd`, passing under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-018-pointer-hover-and-click-on-release.md`; `production/epics/input/story-018-pointer-follows-game-flow-modes.md`
- Unlocks: None
