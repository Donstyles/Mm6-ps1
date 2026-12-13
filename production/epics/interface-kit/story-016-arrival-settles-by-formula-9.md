# Story 016: A screen's arrival settles by formula 9, and no kit piece flashes more than three times a second

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Formula 9: a sheet's content arrives `settle_dist` above its place and settles over `arrive_time`; with motion off, or `arrive_time` 0, it is in place at once. Rule 42: nothing blinks or flashes more than three times a second; the working mark turns 8 times a second and keeps its brightness.

**GDD**: `design/gdd/interface-foundation.md` (formula 9; rule 42; AC-27, AC-58)
**Requirement**: `TR-ui-015`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0011 Decision 6 step 4: formula 9's `settle`, set in `Kit.present` on the content node with `offset_transform_enabled` and `offset_transform_position` (P3, P7); hit-tests use the laid-out rect; none with motion off. ADR-0004: motion on the interface clock.
**ADR Version**: ADR-0011 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: 4.7 `Control.offset_transform_*` (off by default, P7).

**Control Manifest Rules (Presentation, ADR-0011)**:
- Forbidden: `Tween`; never write `scale`, `rotation` or anchors. (ADR-0011 Alternatives, Guidelines)
- Required: tests live in `tests/unit/ui/`. (ADR-0011 D10)

---

## Acceptance Criteria

*From Interface foundation AC-27 and AC-58:*

- [ ] **GIVEN** `settle_dist` 6 and `arrive_time` 0.12 s, **WHEN** formula 9 is worked, **THEN** settle is 6.0 at 0 s, 2.67 at 0.04 s, 0.67 at 0.08 s, and 0 at 0.12 s and 0.5 s; frames drawn at 0 and 0.1 s only draw 6.0 and 0.17; with motion off or `arrive_time` 0 it is 0 at 0 s; **AND GIVEN** every piece kind in the kit, **THEN** none is defined to blink or flash more than three times in a second by rule 42's count, and the working mark passes.

---

## Implementation Notes

- `settle` in `ui_formulas.gd`; the flash check walks the kit's look rows and piece kinds' animation declarations.

---

## Out of Scope

- Story 017: motion seen on screen and on the interface clock.

---

## Files

- `src/ui/kit/ui_formulas.gd`, `src/ui/kit/kit.gd` (`present`, arrival)
- `tests/unit/ui/ui_arrival_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/ui/ui_arrival_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-010-a-screen-shows-the-frame-after-its-mode.md`
- Unlocks: `production/epics/interface-kit/story-017-motion-on-the-interface-clock-and-motion-off.md`
