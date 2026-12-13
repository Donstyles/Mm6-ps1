# Story 034: In each of the three slowed moments, a tell's crest lands on the release

> **Epic**: Sound playback and mix
> **Status**: Ready
> **Layer**: Core (`src/audio/`)
> **Type**: Visual/Feel
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

A wind-up that follows world speed must still land on the blow when the world slows. Whether it does is a matter for the ear, in each of the three slowed moments the game has.

**GDD**: `design/gdd/sound-playback-and-mix.md` (rule 8; Game Feel)
**Requirement**: `TR-sound-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound
**ADR Decision Summary**: Decision 7 (pitch follows world speed); Validation 22 (a tell in each of the three slowed moments: the crest lands on the release), by a person on a real machine.
**ADR Version**: ADR-0012 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Real machine; screen and sound captured together.

**Control Manifest Rules (Core, ADR-0012)**:
- Required: standstill is a pause; `pitch_scale` never 0. (ADR-0012 D7)

---

## Acceptance Criteria

*From ADR-0012 Validation 22:*

- [ ] **GIVEN** the combat room on the owner's Windows machine, **WHEN** a creature's tell plays in each of the three slowed moments and the screen and sound are captured together, **THEN** a listener's signed note and the captures in `production/qa/evidence/sound-story-034-slowed-tells/` record that the crest lands on the release in each.

---

## Implementation Notes

- The three slowed moments are Game flow's slow requests (frame-loop story 017).

---

## Out of Scope

- Story 030: the logic.

---

## Files

- `production/qa/evidence/sound-story-034-slowed-tells/`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: the captures and signed note in `production/qa/evidence/sound-story-034-slowed-tells/`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sound/story-030-world-speed-and-standstill.md`
- Unlocks: None
