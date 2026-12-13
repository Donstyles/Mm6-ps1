# Story 027: A prompt names an action and shows the active device's button within `device_swap_time`, without moving anything

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rules 26 to 29: prompts name actions, never keys; the button picture comes from the active device's family (by position when a maker's family lacks a picture); the prompt keeps its widest width so nothing moves when the device changes; a rebinding shows at once.

**GDD**: `design/gdd/interface-foundation.md` (rules 26 to 29; AC-38, AC-40)
**Requirement**: `TR-ui-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0009: Input
**ADR Decision Summary**: ADR-0011 Decision 9: a button picture from the active device's family by `bound_inputs` and `printed_key`, or the "not bound" mark; `KitParts.input` is `InputActions` for queries only. ADR-0009: the active device by formula 7; bindings are data.
**ADR Version**: ADR-0011 2026-12-13; ADR-0009 2026-12-13
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic)
**Engine Notes**: None beyond the epic's.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: words come through Text. (ADR-0011 D9)

---

## Acceptance Criteria

*From Interface foundation AC-38 and AC-40:*

- [ ] **GIVEN** a prompt for `use` showing the key E with keyboard and mouse active, **WHEN** a controller button is pressed, **THEN** within 0.10 s the prompt shows the bottom face button of the family by position, is as wide as before, and no other piece has moved; **WHEN** `use` is bound to another button, **THEN** the prompt shows that button; **AND GIVEN** a maker's family lacking one picture and a controller of that make, **THEN** the family by position is shown for every input.

---

## Implementation Notes

- `kit_prompt.gd`, `button_pictures.gd`; picture families are `ui_look.json` rows (stand-ins until the art director's).

---

## Out of Scope

- Story 028: "not bound", the prompt row, inline pictures.

---

## Files

- `src/ui/kit/kit_prompt.gd`, `src/ui/kit/button_pictures.gd`, `assets/data/ui/ui_look.json` (picture rows)
- `tests/integration/ui/ui_prompt_device_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/ui/ui_prompt_device_test.gd`, passing under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-007-plates-labels-and-choices-in-five-states.md`; `production/epics/input/story-015-active-device-switches-by-formula-7.md`, `production/epics/input/story-022-keys-by-position-prompts-by-printed-letter.md`
- Unlocks: `production/epics/interface-kit/story-028-not-bound-mark-and-prompt-row.md`
