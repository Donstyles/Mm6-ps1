# Story 020: A hold's fade has no steps, and opening the pause menu over sounds makes no click

> **Epic**: Sound playback and mix
> **Status**: Ready (waiting on the owner's machine and a listener; see story 018 lead rulings)
> **Layer**: Core (`src/audio/`)
> **Type**: Visual/Feel
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 6's hold must be smooth: a fade over `hold_fade` without zipper steps, and no click when the pause menu opens and shuts, when a sound is displaced, or when one short sound is asked quickly.

**GDD**: `design/gdd/sound-playback-and-mix.md` (rule 6; Game Feel)
**Requirement**: `TR-sound-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound
**ADR Decision Summary**: Decision 6 (hold gain in a straight line over `hold_fade`, then `stream_paused`; the engine's 10.6 ms ramp). Validation 16 (no step above 0.002 at a constant 0.5) and 19 (clicks, by ear).
**ADR Version**: ADR-0012 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Capture rig under Xvfb; a real machine for the ear.

**Control Manifest Rules (Core, ADR-0012)**:
- Forbidden: a Tween on audio. (ADR-0012 Alternatives)

---

## Acceptance Criteria

*From ADR-0012 Validation 16 and 19:*

- [ ] **GIVEN** a constant 0.5 tone, **WHEN** a hold fades it and the capture is read, **THEN** no step is above 0.002; **AND WHEN** the pause menu is opened and shut ten times over a loop and a wind-up, a sound is displaced, and one short sound is asked 20 times quickly, on the owner's Windows machine, **THEN** a listener's signed note records no click, retained with the capture in `production/qa/evidence/sound-story-020-holds/`.

---

## Implementation Notes

- Needs the pause panel (frame-loop epic) for the by-ear half.

---

## Out of Scope

- Story 010: hold logic.

---

## Files

- `production/qa/evidence/sound-story-020-holds/`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: the capture and signed note in `production/qa/evidence/sound-story-020-holds/`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sound/story-010-holds-and-resumes-on-three-clocks.md`, `production/epics/sound/story-007-sound-built-at-stage-ten-wired-and-torn-down.md`
- Unlocks: None
