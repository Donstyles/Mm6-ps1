# Story 037: A screen reader follows the kit's one focus, and every piece tells it its role, name and state

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 11: one focus over the engine's split focus. The kit lends the engine its focus only so a screen reader can follow it: while a reader is on, `Focus` mirrors each move with `grab_focus(true)`, and every piece fills its accessibility update from `describe()`.

**GDD**: `design/gdd/interface-foundation.md` (rule 11; UI Requirements)
**Requirement**: `TR-ui-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer
**ADR Decision Summary**: Decision 4 (the mirror): `Focus` is handed a `ReaderState`; while on, `piece.grab_focus(true)` after each move and in `sync_reader()` when the flag turns on or the engine focus is not ours. Decision 8: `describe()` and `access_fill` (role, name, checked, reason). Validation 7, 8 headless; Validation 15 by hand with Narrator or NVDA and Orca.
**ADR Version**: ADR-0011 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: 4.5 AccessKit: `FOCUS_ACCESSIBILITY`, `NOTIFICATION_ACCESSIBILITY_UPDATE`, `AccessibilityServer.update_set_*`, `SceneTree.is_accessibility_enabled()`; a real reader needs a real machine.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: `Focus` is the only caller of `grab_focus` (plus `KitField.edit()`). (ADR-0011 D4)

---

## Acceptance Criteria

*From ADR-0011 Validation 7 and 8 (Validation 15 recorded by hand):*

- [ ] **GIVEN** a `FakeReaderState` on and a test screen, **WHEN** focus moves, **THEN** after each `move_to` the engine focus owner is that piece; turning the flag on over an open screen mirrors at the next step; Tab, arrows and Enter through `InputReader` leave it unchanged; `access_fill` gives the right role, name, checked state and reason for every piece kind; and a note in `production/qa/evidence/interface-kit-story-037-reader/` records the title read aloud by Narrator or NVDA on Windows.

---

## Implementation Notes

- `reader_state.gd` (narrow base), `tests/support/fakes/fake_reader_state.gd`; App's adapter reads `get_tree().is_accessibility_enabled()`.

---

## Out of Scope

- Reader actions that press a piece: not registered (accessibility Limitation 4).

---

## Files

- `src/ui/kit/focus.gd`, `src/ui/kit/reader_state.gd`, `src/ui/kit/kit_piece.gd` (`access_fill`)
- `tests/support/fakes/fake_reader_state.gd`, `tests/integration/ui/ui_reader_mirror_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/ui/ui_reader_mirror_test.gd`, passing under `bash tests/run.sh`; the reader note.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-010-a-screen-shows-the-frame-after-its-mode.md`
- Unlocks: None
