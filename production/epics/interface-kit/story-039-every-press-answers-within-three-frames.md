# Story 039: Every press shows its answer within three frames, and a screen opened by a key within six

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Game Feel, Input Responsiveness: counted from the frame an input is read, the hand moves within 3 frames of `navigate`, Pressed and its cue within 3 of `confirm`, a click acts within 3 of its release, a sheet is gone within 3 of `back`, words are set again within 6 of a size or language change, and a screen opened by an `open_` press is drawn within 6.

**GDD**: `design/gdd/interface-foundation.md` (Game Feel; rule 44; AC-68)
**Requirement**: `TR-ui-016`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0011 Decision 6: the kit's step in `f2_input` after `read_input` answers in the frame read; a screen's mode applies at N+1. ADR-0004: one frame order.
**ADR Version**: ADR-0011 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic)
**Engine Notes**: Frames counted with a hand-driven loop; no machine time.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: blocking suites assert work done, never time taken. (ADR-0013 D10)

---

## Acceptance Criteria

*From Interface foundation AC-68:*

- [ ] **GIVEN** a test sheet open in a hand-driven loop, counting frames from the frame an input is read, **THEN** the brass hand is on the new piece within 3 frames of `navigate`, the Pressed look and its cue within 3 of `confirm`, a click acts within 3 of its release, the sheet is gone within 3 of `back` at its last level, and the words are set again within 6 of a change of text size or language; **AND GIVEN** exploring, **THEN** a screen opened by an `open_` press is drawn within 6 frames.

---

## Implementation Notes

- Read the frame of each change from `describe()` and the recording fakes.

---

## Out of Scope

- Wall-clock latency: not tested here.

---

## Files

- `tests/integration/ui/ui_responsiveness_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/ui/ui_responsiveness_test.gd`, passing under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-015-the-kits-cues-one-press-one-cue.md`, `production/epics/interface-kit/story-018-pointer-hover-and-click-on-release.md`
- Unlocks: None
