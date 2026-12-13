# Story 023: A wall between source and listener lowers a placed sound, checked by one world ray at start and every `recheck_time`

> **Epic**: Sound playback and mix
> **Status**: Complete
> **Layer**: Core (`src/audio/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 12: walls lower a placed sound (closed doors solid, creatures not); a sound that carries through walls is not lowered; a blocked Tell still lowers nothing extra. One `MASK_WORLD` ray per start, then at most `wall_rays_max` rechecks a frame.

**GDD**: `design/gdd/sound-playback-and-mix.md` (rule 12; AC-16)
**Requirement**: `TR-sound-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound; ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: ADR-0012 Decision 10: every Placed start gets a ray in its step; rechecks at most `wall_rays_max` (8) a frame, each sound at most once per `recheck_time`, none for sleeping loops. ADR-0010: every world question goes through `WorldQuery`; tests use `FakeWorldQuery`.
**ADR Version**: ADR-0012 2026-12-12; ADR-0010 2026-12-13
**ADR status check**: both Accepted. ADR-0010's ADR-0001 and ADR-0003 dependencies cover baked places and saves, not the query base this story uses (acceptance decision 2026-12-13, answer 1). The live run of AC-16 in a real place waits for the world-queries epic and a place, which may rest on ADR-0001. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: None in this story (fake query).

**Control Manifest Rules (Core, ADR-0012)**:
- Required: walls use one `MASK_WORLD` ray each, `wall_rays_max` 8. (ADR-0012 D10)

---

## Acceptance Criteria

*From Sound AC-16's logic (ADR-0012 Validation 9):*

- [ ] **GIVEN** `FakeWorldQuery` with a settable wall and a placed loop 5 m away, **WHEN** the wall comes between them, **THEN** within `recheck_time` + `blocked_fade` the loop is 9 dB lower, and the cut is gone in the same time when the wall goes; a carries-through loop is not lowered; a blocked Tell leaves a Detail sound's `duck_db` at 0; every Placed start gets a ray in its step, 32 at once included; rechecks are at most `wall_rays_max` a frame and each sound at most once per `recheck_time`, none for sleeping loops.

---

## Implementation Notes

- Sound is handed `WorldQuery` at setup (the `NoWorldQuery` stand-in until the world-queries epic).

---

## Out of Scope

- AC-16 in a real place: re-run when the world-queries epic and a place exist.

---

## Files

- `src/audio/sound.gd`
- `tests/unit/sound/sound_walls_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/sound/sound_walls_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/sound/story-022-placement-and-lean.md`, `production/epics/sound/story-014-lowering-by-importance.md`
- Unlocks: `production/epics/sound/story-024-work-per-frame-is-bounded.md`


## Completion Notes (2026-12-13)

- Files: `src/audio/sound.gd` (`_try_wall`: one `MASK_WORLD` ray listener to source, any hit including NOT_LOADED blocks, none for `through_walls`; one ray at each Placed start and wake, taken at once; `_recheck_walls`: at most `wall_rays_max` a frame, oldest due first, each voice due `recheck_time` after its last ray, Playing voices only; `_step_blocked` moves the cut in a straight line over `blocked_fade`; formula 5's `ear_gain` now includes the current cut), `src/audio/sound_handle.gd`, `VoiceLevel.blocked` is filled; `tests/unit/sound/sound_walls_test.gd` (8 tests).
- Seen failing first: `line 125: blocked expected -9.0 within 0.05, got 0.0`, `line 191: one ray each in the starting step expected 32, got 0`, `line 183: blocked: duck_db 0 expected 0.0 within 0.05, got -4.0`.
- Passed at once, so broken on purpose and restored: the cut taken in one step: `line 143: no frame drops it more than a tenth: 0.514`.
- Open: AC-16 in a real place (world-queries epic and a place), as the story says. `Sound` takes a null query as no walls; App passes `NoWorldQuery` until that epic.
- For the lead: a sound that starts behind a wall starts already cut (no fade in); later changes fade over `blocked_fade`. A late recheck keeps its last answer.

### Lead rulings (2026-12-13, after the build)

1. A sound that starts behind a wall starts already cut, with no fade in. Later changes fade over `blocked_fade`. A late recheck keeps its last answer: accepted.
2. A null `WorldQuery` means no walls: accepted. App already passes `NoWorldQuery` (`src/app/boot_stages.gd` stage 10), so nothing is owed there.
