# Story 017: Interface motion runs on the interface clock, and with motion off a screen is in place on its first frame

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: UI
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 43: message times and the working mark run on the interface clock, whatever the world does. Rule 42: with interface motion off a screen is in place on its first frame and the cues are still asked; with it on, every arrival frame shows the whole sheet and no world pixel inside the canvas.

**GDD**: `design/gdd/interface-foundation.md` (rules 42, 43; AC-56, AC-57)
**Requirement**: `TR-ui-015`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0011 Decision 6: `Kit.present` sets arrival offsets, message times and the working mark from `ClockView`'s interface step; `set_options(... motion_on)` only stores. ADR-0004 Decision 5: the interface clock runs in every mode and ignores world speed.
**ADR Version**: ADR-0011 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: A frame-by-frame capture needs movie mode or per-frame screenshots under Xvfb.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Forbidden: `Tween`. (ADR-0011 Alternatives)
- Required: screenshots kept in `production/qa/evidence/`. (ADR-0011 D10)

---

## Acceptance Criteria

*From Interface foundation AC-56 and AC-57:*

- [ ] **GIVEN** a panel open with the world Stopped, and again with the world slowed to a quarter, **THEN** a 39-character message is gone 3.84 s after it showed and the working mark turns one tick every 0.125 s (automated, `tests/integration/ui/ui_motion_clock_test.gd`); **AND GIVEN** interface motion off, **THEN** a screen is in place on its first frame, the brass hand beside a pressed piece stays where it was and rule 41's cues are still asked; **AND GIVEN** motion on, **THEN** in a per-frame capture of a sheet arriving, retained in `production/qa/evidence/interface-kit-story-017-motion/`, every frame shows the whole sheet, none shows its content below its place, and no world pixel shows inside the canvas.

---

## Implementation Notes

- Motion off comes from `ui.motion` through `set_options` (story 003's row).

---

## Out of Scope

- Formula 9's numbers: story 016.

---

## Files

- `src/ui/kit/kit.gd` (`present`)
- `tests/integration/ui/ui_motion_clock_test.gd`
- `production/qa/evidence/interface-kit-story-017-motion/`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: UI
**Required evidence**: the per-frame capture in `production/qa/evidence/interface-kit-story-017-motion/` and `tests/integration/ui/ui_motion_clock_test.gd` passing.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-016-arrival-settles-by-formula-9.md`, `production/epics/interface-kit/story-025-message-line-times-and-lines.md`
- Unlocks: None
