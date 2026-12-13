# Story 031: A performer's sound plays on through a Staged mode while other world sounds are held

> **Epic**: Sound playback and mix
> **Status**: Ready
> **Layer**: Core (`src/audio/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 6: a request marked `performer` uses the stage clock until the level is Running again, so a performer's sound plays through a staged entrance while the rest of the world's sounds are held; Pause over it holds both. Provisional until system 39 is designed.

**GDD**: `design/gdd/sound-playback-and-mix.md` (rule 6; Edge Cases; AC-08)
**Requirement**: `TR-sound-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0012 Decision 6: a request with `performer` true uses the stage clock until the first frame `level_in_force()` is RUNNING, then the world clock. ADR-0004: the stage clock is held only while the level is STOPPED.
**ADR Version**: ADR-0012 2026-12-12; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM (epic)
**Engine Notes**: None.

**Control Manifest Rules (Core, ADR-0012)**:
- Required: every rule kept on our clocks. (ADR-0012 D4, D6)

---

## Acceptance Criteria

*From Sound AC-08:*

- [ ] **GIVEN** a Running world test mode with one Playing sound marked `performer` and one not, **WHEN** a Staged test mode is entered, **THEN** the performer's sound is Playing and the other Held; **WHEN** Pause is entered over it, **THEN** both are Held; **WHEN** Pause and then the Staged mode are left, **THEN** both are Playing.

---

## Implementation Notes

- Driven by a `ClockWriter` setting the level; no Game flow needed.

---

## Out of Scope

- System 39's entrances.

---

## Files

- `src/audio/sound.gd`
- `tests/unit/sound/sound_performer_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/sound/sound_performer_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sound/story-010-holds-and-resumes-on-three-clocks.md`
- Unlocks: None

### Lead rulings (2026-12-13, before start)

1. **The performer clock is decided each frame** in `_clock_of(handle)`: a world-clock definition's voice with `performer` true is on the stage clock while `level_in_force()` is not RUNNING, and on the world clock while it is. This replaces the literal "until the first RUNNING frame" reading, which would fail AC-08 (dated note in ADR-0012).
2. `performer` has no effect on interface-clock or stage-clock definitions.
3. Switch every clock decision to `_clock_of`: `_answer`'s rule 7 check, `_advance` and `_can_wake`.
