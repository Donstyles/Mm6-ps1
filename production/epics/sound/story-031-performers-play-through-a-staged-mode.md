# Story 031: A performer's sound plays on through a Staged mode while other world sounds are held

> **Epic**: Sound playback and mix
> **Status**: Complete
> **Layer**: Core (`src/audio/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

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

- [x] **GIVEN** a Running world test mode with one Playing sound marked `performer` and one not, **WHEN** a Staged test mode is entered, **THEN** the performer's sound is Playing and the other Held; **WHEN** Pause is entered over it, **THEN** both are Held; **WHEN** Pause and then the Staged mode are left, **THEN** both are Playing.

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

**Status**: [x] Created and passing under `bash tests/run.sh`

---

## Dependencies

- Depends on: `production/epics/sound/story-010-holds-and-resumes-on-three-clocks.md`
- Unlocks: None

### Lead rulings (2026-12-13, before start)

1. **The performer clock is decided each frame** in `_clock_of(handle)`: a world-clock definition's voice with `performer` true is on the stage clock while `level_in_force()` is not RUNNING, and on the world clock while it is. This replaces the literal "until the first RUNNING frame" reading, which would fail AC-08 (dated note in ADR-0012).
2. `performer` has no effect on interface-clock or stage-clock definitions.
3. Switch every clock decision to `_clock_of`: `_answer`'s rule 7 check, `_advance` and `_can_wake`.

---

## Completion Notes

**Completed**: 2026-12-13
**Criteria**: 1/1 passing (`tests/unit/sound/sound_performer_test.gd`, 5 tests).
**Built**: `SoundHandle._performer` keeps the request's `performer`. `Sound._clock_of(handle)` decides the clock each frame (Lead ruling 1): a world-clock definition's voice with `_performer` true is on the stage clock while `level_in_force()` is not RUNNING, and on the world clock while it is; interface and stage definitions keep their own clock (ruling 2). `_advance`'s hold and `_can_wake` now ask `_clock_of` (ruling 3). `_answer`'s rule 7 check runs before the handle is made, so it asks `_clock_for(def, request.performer)`, the one rule `_clock_of` itself calls: the same decision, not a second copy. `_speed_of` and `_leave_place` already went through `_clock_of`, so a performer on the stage clock goes at speed 1 while Staged.
**Not changed (for a lead to confirm)**: rule 16's `min_gap` is kept per definition on the definition's clock (`_last_start[def.id]`), not per voice, so it does not follow `performer`; `_send_of`'s interface-voices check reads the definition's clock, which `performer` never changes.
**Seen failing (test first)**: `line 129: Staged: the performer's sound is Playing expected 1, got 2`, `line 137: Pause left: the performer's sound plays again expected 1, got 2`, `line 152: the performer's place went on with the stage clock expected 3.0 within 0.0168, got 1.0167`, `line 167: on the stage clock while Staged (rule 7 by _clock_of) expected 1, got 0`, `line 187: the entrance ended: plays on expected 1, got 0`. The stage and interface guard test passed against the old code (it asserts what already held); broken on purpose (`performer` moved every non-interface definition) and seen failing: `line 203: a stage definition stays on the stage clock while Running with the world held expected 1, got 2`. Restored.


### Lead rulings (2026-12-13, after the build)

1. `_answer`'s rule 7 check calling `_clock_for(def, request.performer)`, the helper `_clock_of` uses: accepted, one rule in one place.
2. Rule 16's `min_gap` stays once per definition on the definition's own clock; it does not follow `performer`: accepted.
3. During the resume delay (level RUNNING, world not yet running) a performer voice is on the world clock and held, then goes on with the world: intended.
