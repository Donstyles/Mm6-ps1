# Story 041: A base mode change drops the screen, its notice and its draft in one frame, and ends typing once

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: with the first screen that names a hero (no earlier than 2)
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 21: a base mode change closes the screen and its notice from outside on that frame; a field's draft is dropped and its kept words stay; the notice's owner is told it was dropped; no Text entry context stays live. A Notice over a field covers it: the draft is held as typed and typing waits for `confirm`.

**GDD**: `design/gdd/interface-foundation.md` (rules 21, 39; AC-29)
**Requirement**: `TR-ui-013`, `TR-ui-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0011 Decision 9: covered or closed while typing, in that frame's step 2 the kit calls `end_typing(DROP)` when closed or `end_typing(HOLD)` when covered, then `end_text_entry()` exactly once. Decision 6: a close from outside drops draft and notice (Validation 5).
**ADR Version**: ADR-0011 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: P7: after `end_text_entry()` a key reaches nothing.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: typed text uses the guarded `KitField`. (ADR-0011 D9)

---

## Acceptance Criteria

*From Interface foundation AC-29 (with ADR-0011 Validation 12's mid-typing cases):*

- [ ] **GIVEN** a screen with a field holding "Ann" and a draft "Annb", and a notice it raised, **WHEN** the base mode changes, **THEN** on that frame the screen and notice are gone, the field's kept words are "Ann", the notice's ticket says dropped, no Text entry context is live and `end_text_entry()` ran once; **AND GIVEN** a Notice raised over the field while typing, **THEN** the draft is held as typed, `end_text_entry()` ran once, and typing resumes only on a later `confirm`.

---

## Implementation Notes

- Step 2 of `step_interface` handles both cases.

---

## Out of Scope

- Story 040: keep and drop by the player.

---

## Files

- `src/ui/kit/kit.gd`, `src/ui/kit/kit_field.gd`
- `tests/integration/ui/ui_typing_closed_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/ui/ui_typing_closed_test.gd`, passing under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-040-the-field-keeps-or-drops-a-draft.md`, `production/epics/interface-kit/story-022-notices-answered-and-focus-returns.md`
- Unlocks: None
