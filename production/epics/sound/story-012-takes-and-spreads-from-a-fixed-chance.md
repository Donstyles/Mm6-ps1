# Story 012: Takes never repeat twice running, spreads stay in range, and a fixed seed gives the same sequence

> **Epic**: Sound playback and mix
> **Status**: Ready
> **Layer**: Core (`src/audio/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sound/story-005-asking-for-a-sound-by-name.md`; `production/epics/boot-and-composition-root/story-004-chance-streams-cache-and-reseed.md`
- Unlocks: None
