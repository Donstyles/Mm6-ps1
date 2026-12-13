# Story 012: Takes never repeat twice running, spreads stay in range, and a fixed seed gives the same sequence

> **Epic**: Sound playback and mix
> **Status**: Complete
> **Layer**: Core (`src/audio/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rule 15: a definition with several takes never plays the same take twice running; pitch and level spread uniformly within the definition's spreads; all from a chance source a test can fix.

**GDD**: `design/gdd/sound-playback-and-mix.md` (rule 15; AC-18)
**Requirement**: `TR-sound-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound; ADR-0005: State management and dependency injection
**ADR Decision Summary**: ADR-0012 Decision 8: takes and spread from the `sound.takes` presentation stream, fixed by `FixedChance`. ADR-0005 Decision 7: named chance streams; tests seed them.
**ADR Version**: ADR-0012 2026-12-12; ADR-0005 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM (epic)
**Engine Notes**: None.

**Control Manifest Rules (Core, ADR-0012)**:
- Required: takes come from `sound.takes`. (ADR-0012 D8)
- Required: tests are deterministic: no unseeded chance. (ADR-0005 D7)

---

## Acceptance Criteria

*From Sound AC-18:*

- [ ] **GIVEN** a definition with three takes and the chance fixed to one seed, **WHEN** it is asked for 100 times, **THEN** no take plays twice running, every pitch and level is within the definition's spreads, and a second run with the same seed gives the same sequence.

---

## Implementation Notes

- Read the chosen take and spread from `levels()` rows.

---

## Out of Scope

- Story 005: `pitch` and `from` on a request.

---

## Files

- `src/audio/sound.gd`
- `tests/unit/sound/sound_takes_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/sound/sound_takes_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing under `bash tests/run.sh`

---

## Dependencies

- Depends on: `production/epics/sound/story-005-asking-for-a-sound-by-name.md`; `production/epics/boot-and-composition-root/story-004-chance-streams-cache-and-reseed.md`
- Unlocks: None

## Completion Notes (2026-12-13)

- Files: `src/audio/sound.gd` (`_pick_take` no longer records the last take; `_commit_take` records it only when the answer is Playing or Sleeping, so a Refused ask cannot make the next heard take repeat the last heard one; `levels()` fills `take` and `take_db`); `src/audio/sound_handle.gd` (`_take`); `src/audio/voice_level.gd` (`take`, `take_db`). Test: `tests/unit/sound/sound_takes_test.gd` (3 tests: 100 asks on the seeded `sound.takes` presentation stream from `takes_seed`, the same sequence twice, and a refused ask between two heard ones).
- Seen failing first: `SCRIPT ERROR: Invalid access to property or key 'take' on a base object of type 'RefCounted (VoiceLevel)'.`
- Broken on purpose and restored: last take recorded at the pick again: `line 150: the take heard after a refused ask is not the last one heard expected anything but 0.0`.
- For the lead: spreads are still drawn before the later refusals (min_gap, line_taken, rule 18), so a dropped ask consumes draws; the sequence stays deterministic per seed. App's wiring hands Sound `chance_streams.presentation_stream(&"sound.takes", knobs.takes_seed)` (Boot story; not checked here).
