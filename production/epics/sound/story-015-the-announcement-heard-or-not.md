# Story 015: A Tell-or-above request that passes rules 1, 7, 11 and 16 is announced in its frame, heard or not

> **Epic**: Sound playback and mix
> **Status**: Complete
> **Layer**: Core (`src/audio/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 21: nothing by sound alone; every Tell-or-above request is announced with its name, importance, source and direction in the frame it is asked, whether or not it is heard (Master at 0, no device, window in the background), so captions and the HUD can show it. Rule 20: nothing waits on a sound.

**GDD**: `design/gdd/sound-playback-and-mix.md` (rules 20, 21; AC-23)
**Requirement**: `TR-sound-022`, `TR-sound-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound; ADR-0006: Event architecture
**ADR Decision Summary**: ADR-0012 Decision 5: `SoundRequests.sound_requested(announced: SoundAnnouncement)`, one burst in Sound's own step, in request order; no "ended" event. ADR-0006: listeners only record.
**ADR Version**: ADR-0012 2026-12-12; ADR-0006 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM (epic)
**Engine Notes**: None.

**Control Manifest Rules (Core, ADR-0012; Foundation, ADR-0006)**:
- Required: a handler only records. (ADR-0006 D5)

---

## Acceptance Criteria

*From Sound AC-23:*

- [x] **GIVEN** a Tell test sound and a recording listener on `sound_requested`, **WHEN** it is asked for with Master at 0, with no device, and with the window in the background, **THEN** each time one announcement is emitted in that frame's Sound step with its name, importance, source and direction; **WHEN** it is asked for beyond `far`, inside `min_gap`, or with its clock stopped, **THEN** none is emitted.

---

## Implementation Notes

- `src/audio/sound_announcement.gd`; `emit_burst()` is the only emit site.

---

## Out of Scope

- Captions (system 42) and the HUD's cue: their epics.

---

## Files

- `src/audio/sound_announcement.gd`, `src/audio/sound_request_queue.gd`
- `tests/unit/sound/sound_announcement_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/sound/sound_announcement_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/sound/story-008-groups-and-player-volumes.md`, `production/epics/sound/story-013-limits-per-name-and-one-line-per-speaker.md`
- Unlocks: None

## Completion Notes (2026-12-13)

- Files: `src/audio/sound.gd` (`_announce` after the `min_gap` check, so rules 1, 7, 11 and 16 have passed; also for a volume-zero refusal that is not inside `min_gap`; `_mark_heard` before `emit_burst`; `_beyond_far`), `src/audio/sound_formulas.gd` (`angle_deg`, `pan`). Test: `tests/unit/sound/sound_announcement_test.gd` (7 tests).
- Seen failing first: `line 122: expected 2, got 0`, `line 162: expected 1, got 0` and script errors on `_heard[0]`.
- Rule 11's beyond-`far` check did not exist yet: a Placed single at or beyond `far` is now REFUSED `beyond_far`, a loop sleeps and `_can_wake` keeps it asleep while beyond `far`. Story 022 still owns the rest of placement (Slot and Party lean, the sleeping loop's distance recheck at `recheck_time`).
- `heard` is true only when the sound took a voice and is Playing, its group and Master are above step 0, `has_device()` is true, and the window is not muted in the background.
- For the lead: rules 17 (`line_taken`) and 18 (`no_voice`) refusals are announced, as the story names only rules 1, 7, 11 and 16.
