# Story 023: A wall between source and listener lowers a placed sound, checked by one world ray at start and every `recheck_time`

> **Epic**: Sound playback and mix
> **Status**: Ready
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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sound/story-022-placement-and-lean.md`, `production/epics/sound/story-014-lowering-by-importance.md`
- Unlocks: `production/epics/sound/story-024-work-per-frame-is-bounded.md`
