# Story 026: A removed source's loop fades out, a replaced world ends every world and stage sound at once, and nothing is saved

> **Epic**: Sound playback and mix
> **Status**: Complete
> **Layer**: Core (`src/audio/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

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

- [x] **GIVEN** a source with a loop and a single Playing, **WHEN** the source is removed (`stop(handle, true)` on the loop), **THEN** the loop has Ended within `unload_fade` and the single plays to its end at the last position; **GIVEN** three Held sounds, **WHEN** `_on_area_left` is recorded, **THEN** all three have Ended in the next step and none was heard, interface voices play on, a second loop for an old `source_key` gets a new handle, and `min_gap` and `max_instances` are reset; and Sound holds no field a save could read.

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

**Status**: [x] Created and passing under `bash tests/run.sh`

---

## Dependencies

- Depends on: `production/epics/sound/story-010-holds-and-resumes-on-three-clocks.md`, `production/epics/sound/story-013-limits-per-name-and-one-line-per-speaker.md`
- Unlocks: None

---

## Completion Notes

**Completed**: 2026-12-13
**Criteria**: 1/1 passing (`tests/unit/sound/sound_sources_gone_test.gd`, 4 tests).
**Built**: `Sound._on_area_left` still only records; the next `present` runs `_leave_place()` before any voice is advanced: every voice, pending start and sleeping loop on the world or stage clock Ends at once (voices halted from where they stand, so held ones are never heard), `_forget_loop` drops each from the one-loop-per-source table, and `_last_start` (rule 16's `min_gap` table) is cleared. `max_instances` counts live voices, so it starts from none. `area_left_recorded()` now reads true only until that step. `_clock_of(handle)` added (the definition's clock; story 031 widens it).
**Seen failing (test first)**: before `_leave_place`: `line 165: Ended in the next step expected 5, got 2`, `line 183: each held voice halted at once expected Array[int]([0, 1, 2, 3]), got Array[int]([])`, `line 192: min_gap was reset expected 1, got 0`, `line 207: the step has left the place`. The removed-source test and the no-save test passed at once (the fade over `unload_fade` existed since story 005); broken on purpose and seen failing: `_stop` faded over `steal_fade` gave `line 120: over unload_fade (0.500 s), not steal_fade: ended after 0.067 s`; a temporary `save_state()` on Sound gave `line 223: Sound exposes save_state, which a save could read`. Both restored.
**Interpretations for a lead**: (1) the one-loop-per-source table is cleared of the old place's loops only; an interface loop with a `source_key` keeps its entry, since it plays on (ADR-0012 D14 says "clears the table"). (2) Pending world and stage starts are ended too ("every world and stage sound", rule 26). (3) A halted voice's pause is released after its halt (the existing `_free_voice` path); the test asserts no release comes before the halt.

### Lead rulings (2026-12-13, after the build)

1. Only the ended voices' entries leave the one-loop-per-source table; an interface loop plays on and keeps its entry. Accepted; dated note in ADR-0012.
2. Pending world and stage starts end on `area_left` too ("every world and stage sound", rule 26): accepted.
3. A halted voice's pause is released after the halt, through `_free_voice`: accepted (inaudible, and tested to come after the halt).
