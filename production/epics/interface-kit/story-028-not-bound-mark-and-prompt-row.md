# Story 028: An unbound action shows the "not bound" mark, the prompt row keeps its places, and running text carries button pictures

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; pieces drawn in Presentation)
> **Type**: UI
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 28: an action with no binding on the active device shows the "not bound" mark and keeps its words. Rule 30: the prompt row keeps every prompt in place; a prompt that does not apply to the focused piece is drawn Unavailable. Rule 33: `{action:use}` in running text draws the button picture inline and follows the device.

**GDD**: `design/gdd/interface-foundation.md` (rules 28, 30, 33; AC-39, AC-41, AC-44); `design/ux/interaction-patterns.md` (Not Bound Mark; Prompt Row; Inline Button Picture)
**Requirement**: `TR-ui-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer
**ADR Decision Summary**: Decision 9: `{action:<id>}` becomes an inline `TextLine` object (P2 `add_object`) drawn at the rect the line returns, from the active device's family, or the "not bound" mark.
**ADR Version**: ADR-0011 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `TextLine.add_object` (P2).

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: screenshots kept in `production/qa/evidence/`. (ADR-0011 D10)

---

## Acceptance Criteria

*From Interface foundation AC-39, AC-41 and AC-44:*

- [ ] **GIVEN** the kit sheet, **WHEN** screenshots are taken and retained in `production/qa/evidence/interface-kit-story-028-prompts/`, **THEN** an action with no binding on the active device shows the "not bound" mark and keeps its words; with focus on a piece with a `secondary` act and then on one without, the second shot draws the `secondary` prompt Unavailable with every prompt where it was in the first; and running text with `{action:use}` draws `use`'s button picture in the line, changed in the shot taken after the device changes.

---

## Implementation Notes

- `kit_prompt_row.gd`; the inline object in `kit_label.gd` and `kit_text_block.gd`.

---

## Out of Scope

- Story 027: the device swap timing.

---

## Files

- `src/ui/kit/kit_prompt_row.gd`, `src/ui/kit/kit_label.gd`, `src/ui/kit/kit_text_block.gd`
- `production/qa/evidence/interface-kit-story-028-prompts/`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: UI
**Required evidence**: retained screenshots in `production/qa/evidence/interface-kit-story-028-prompts/`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-027-prompts-name-actions-and-follow-the-device.md`
- Unlocks: None
