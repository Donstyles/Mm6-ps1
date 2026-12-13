# Story 007: Sound is set up before it is added, runs on the engine output on the Dummy driver, and tears down leaving no bus

> **Epic**: Sound playback and mix
> **Status**: Complete
> **Layer**: Core (`src/audio/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 1 (stage 10 path)
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

At Boot stage 10 (c) App builds the voice pool, the engine output, the take loader and a `ListenerView` (the `StillListener` stand-in in Milestone 1), then `sound.setup(...)` and `add_child`. App's `wire_sound` connects four signals at stage 11; `teardown()` disconnects, clears, halts and frees players, then removes the buses. With no device (Dummy) every request is still answered (rule 22).

**GDD**: `design/gdd/sound-playback-and-mix.md` (rules 22, 23; AC-25's no-device clause)
**Requirement**: `TR-sound-019`, `TR-sound-014`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound; ADR-0005: State management and dependency injection; ADR-0006: Event architecture
**ADR Decision Summary**: ADR-0012 Decision 4 (`PROCESS_MODE_ALWAYS`; `attach(parent)` from Sound's `_ready`); Decision 15 (`wire_sound` four rows: `top_changed`, `focus_lost`, `focus_regained`, `area_left`; handlers only record; teardown order); Decision 16 (whole-game tests on `EngineVoiceOutput` headless on Dummy; levels match engine state). ADR-0005 Decision 9 stage 10 (c); probe P2 (`setup` before `add_child`).
**ADR Version**: ADR-0012 2026-12-12; ADR-0005 2026-12-12; ADR-0006 2026-12-12
**ADR status check**: all Accepted. `area_left` comes from World structure (not built); its wire row waits for that epic, the handler is built and tested with a direct call. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Dummy reports a "Default" device; `has_device()` reads the driver name. A tree pause would overwrite `stream_paused` (Q4), hence `PROCESS_MODE_ALWAYS`.

**Control Manifest Rules (Core, ADR-0012)**:
- Required: Sound runs `PROCESS_MODE_ALWAYS`; a voice's end is read by Sound, never from `finished`. (ADR-0012 D4, D8)
- Forbidden: never connect `finished`; tests never assert on the peak meter, `playing` or playback position. (ADR-0012 D8, D16)
- Guardrail: Sound 0.5 ms a frame, 44 voices. (ADR-0013 D4 row 12)

---

## Acceptance Criteria

*From ADR-0012 Validation 13 and Decisions 4, 15 and 16, with Sound AC-25's no-device clause:*

- [x] **GIVEN** a test App on the Dummy driver building Sound at stage 10 with the pool, `EngineVoiceOutput`, `ResTakeLoader` and a still listener, **WHEN** an interface test sound is asked for and frames run, **THEN** Sound was set up before `add_child`, its process mode is ALWAYS, each voice's pan, send, `volume_linear`, `pitch_scale` and `stream_paused` match `levels()`, the request was answered and no fault is logged though no device is present; **AND WHEN** App tears down, **THEN** Sound's four connections are gone, every player is freed and `bus_count` equals its value before Boot.

---

## Implementation Notes

- `wire_sound` is the 18th in ADR-0006's wiring order (`src/app/wiring.gd`, the events epic's file); the stage-10 lines are in Boot story 014.

---

## Out of Scope

- Stage 10's order among the other owners: Boot story 014.

---

## Files

- `src/audio/sound.gd`, `src/audio/engine_voice_output.gd`
- `tests/integration/sound/sound_engine_output_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/sound/sound_engine_output_test.gd`, passing under `bash tests/run.sh`.

**Status**: [x] Created and passing: tests/integration/sound/sound_engine_output_test.gd (4 tests)

---

## Dependencies

- Depends on: `production/epics/sound/story-002-shipped-sound-data-and-stand-in-takes.md`, `production/epics/sound/story-004-voice-bus-pool-built-in-code.md`, `production/epics/sound/story-006-a-sound-starts-in-the-frame-it-is-asked.md`; `production/epics/events-and-wiring/story-008-wires-match-the-catalogue-in-order.md`
- Unlocks: `production/epics/boot-and-composition-root/story-014-stage-10-sound-and-kit-show-the-title.md`

## Completion Notes (2026-12-13)

- Files: `src/audio/sound.gd` (`_on_focus_lost`, `_on_focus_regained`, `_on_area_left`, `teardown()` disconnecting through `get_incoming_connections()`, and read seams `has_focus_recorded`, `area_left_recorded`, `options_pending`, `base_mode_recorded`, `chance_source`), `src/app/wiring.gd` (`wire_sound`: `top_changed`, `focus_lost`, `focus_regained`), `src/app/wiring_catalogue.gd` (the Sound rows were already there; their three `NOT_YET_WIRED` pairs removed, `area_left` stays), `src/app/boot_stages.gd` (stage 10 (c), the seeded `sound.takes` stream passed, `sound.present` at `f6_present`), `src/app/app.gd` (`teardown_modules()`, buses removed in `_exit_tree` if not closed), `src/app/stand_ins/still_listener.gd`. Test: `tests/integration/sound/sound_engine_output_test.gd` (4 tests).
- Seen failing first: `SCRIPT ERROR: Invalid access to property or key 'sound' on a base object of type 'RefCounted (Services)'` and `Nonexistent function 'teardown_modules' in base 'Node (App)'` (4 each).
- Teardown order is App's reverse `built` (sound, then output, then pool): Sound disconnects and clears, `EngineVoiceOutput.teardown` frees the players, `VoiceBusPool.teardown` removes the buses. `bus_count` is back to its value before Boot.
- Handlers only record; the focus gain (rule 23) and the area clearing (rule 26) are later stories'.
- Lead rulings owed here (013) done: `top_changed` wired, `sound.takes` stream passed.
