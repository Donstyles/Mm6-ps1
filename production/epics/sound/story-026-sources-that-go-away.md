# Story 026: A removed source's loop fades out, a replaced world ends every world and stage sound at once, and nothing is saved

> **Epic**: Sound playback and mix
> **Status**: Ready
> **Layer**: Core (`src/audio/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 26: a source removed in play stops its loops over `unload_fade` while a single plays out at the last position; `area_left` ends every world and stage voice at once, forgets sleeping ones and clears the per-name and per-source tables; nothing of Sound is saved.

**GDD**: `design/gdd/sound-playback-and-mix.md` (rule 26; AC-28)
**Requirement**: `TR-sound-017`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound; ADR-0008: Scene management and area loading
**ADR Decision Summary**: ADR-0012 Decision 14 (on `area_left` Sound records; its next step ends world and stage voices at once, forgets sleeping ones, clears `min_gap`, `max_instances` and one-loop-per-`source_key` tables; a removed source is stopped with `stop(handle, true)` over `unload_fade`). ADR-0008 Decision 8: `area_left` emitted by World structure in F0, for played places only.
**ADR Version**: ADR-0012 2026-12-12; ADR-0008 2026-12-12
**ADR status check**: both Accepted. World structure's `area_left` is not built; the handler is called directly in the test. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM (epic)
**Engine Notes**: None.

**Control Manifest Rules (Core, ADR-0012)**:
- Required: a handler only records. (ADR-0006 D5)

---

## Acceptance Criteria

*From Sound AC-28 (ADR-0012 Validation 10):*

- [ ] **GIVEN** a source with a loop and a single Playing, **WHEN** the source is removed (`stop(handle, true)` on the loop), **THEN** the loop has Ended within `unload_fade` and the single plays to its end at the last position; **GIVEN** three Held sounds, **WHEN** `_on_area_left` is recorded, **THEN** all three have Ended in the next step and none was heard, interface voices play on, a second loop for an old `source_key` gets a new handle, and `min_gap` and `max_instances` are reset; and Sound holds no field a save could read.

---

## Implementation Notes

- No save hook exists; the "nothing saved" clause is a check that Sound exposes no save method.

---

## Out of Scope

- Wiring `area_left` (row 18): with World structure's epic.

---

## Files

- `src/audio/sound.gd`
- `tests/unit/sound/sound_sources_gone_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/sound/sound_sources_gone_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sound/story-010-holds-and-resumes-on-three-clocks.md`, `production/epics/sound/story-013-limits-per-name-and-one-line-per-speaker.md`
- Unlocks: None
