# Story 025: The one Room bus takes the listener's room values, moves over `room_change_time`, and drops its tail while Stopped

> **Epic**: Sound playback and mix
> **Status**: Complete
> **Layer**: Core (`src/audio/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 14: one room sound per place, three values (`wet_db`, `decay_s`, `damping`), moved in a straight line over `room_change_time`; Interface and music feed nothing; while Stopped the echo's output is silent within `hold_fade`. Rooms from the baked manifest (`LoadedPlace.room_sound_view`) are Blocked until ADR-0001; the epic builds the rules now with a stand-in view.

**GDD**: `design/gdd/sound-playback-and-mix.md` (rule 14; AC-17)
**Requirement**: `TR-sound-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound
**ADR Decision Summary**: Decision 11 (one Room bus; values from `sound_rooms.json`); Decision 9 (send Room when the group takes room sound and the room is not Open air, else Dry; interface-clock Voices go Dry while Stopped; Room bus gain = Stopped hold x focus); Decision 14 (`ListenerView.room_sound_id()`; tests use a settable fake).
**ADR Version**: ADR-0012 2026-12-12
**ADR status check**: Accepted. `LoadedPlace.room_sound_view` rests on ADR-0001 (Proposed) and is not built here; the stand-in view is the settable fake. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: A new reverb instance on Stopped (Validation 13); never bypass or toggle Room bus effects.

**Control Manifest Rules (Core, ADR-0012)**:
- Forbidden: never bypass or toggle effects on the Room bus. (ADR-0012 Guidelines)

---

## Acceptance Criteria

*From Sound AC-17 (ADR-0012 Validation 13, room values):*

- [ ] **GIVEN** the Dummy driver, a test prefix, a settable `FakeListenerView` naming Stone hall, a placed Effects test sound, an Interface test sound and a music cue, **THEN** the reverb reads -12 dB, 2.0 s and 0.3, the Effects sound sends to Room and the other two to Dry; **WHEN** the view names Open air, **THEN** `wet_db` falls in a straight line to -60 dB within `room_change_time` and then no sound sends to Room; **WHEN** the level goes Stopped in Stone hall, **THEN** the Room bus gain is 0 within `hold_fade` and an interface-clock voice line asked then sends to Dry.

---

## Implementation Notes

- Evidence is logged values; whether Stone hall sounds like a stone hall is story 028.

---

## Out of Scope

- Rooms from a baked place: Blocked until ADR-0001 is accepted.

---

## Files

- `src/audio/sound.gd`, `src/audio/engine_voice_output.gd`
- `tests/integration/sound/sound_room_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/sound/sound_room_test.gd`, passing under `bash tests/run.sh`.

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/sound/story-007-sound-built-at-stage-ten-wired-and-torn-down.md`, `production/epics/sound/story-010-holds-and-resumes-on-three-clocks.md`
- Unlocks: `production/epics/sound/story-028-rooms-and-lean-by-ear.md`


## Completion Notes (2026-12-13)

- Files: `src/audio/sound.gd` (`_step_room`: the room from `ListenerView.room_sound_id()`, an unknown id reported once and treated as Open air; `wet_db`, `decay_s`, `damping` move in a straight line over `room_change_time`, to or from Open air only `wet_db` moves to or from -60 dB (0 linear at the floor); mapping `wet = 10^(wet_db/20)`, `room_size = clamp(decay_s / decay_full_s)`, a room row's `reverb_*` overrides replace the worked values; `_step_room_hold`: Room bus gain = Stopped hold over `hold_fade` times focus gain, the reverb replaced once at 0; `_send_of`: Room for Ambience, Effects and Voices while the echo is above -60 dB, interface-clock Voices Dry while Stopped; `VoiceLevel.to_room` is filled; the old focus-only room gain push is folded in), `src/audio/sound_handle.gd`, `tests/integration/sound/sound_room_test.gd` (4 tests, real `EngineVoiceOutput` and `VoiceBusPool` on Dummy under prefix `snd_room_`).
- Seen failing first: `line 130: wet_db expected -12.0 within 0.1, got -inf`, `line 175: a line sends to Room when running`, `line 181: Room bus gain is 0 within hold_fade expected 0.0, got 1.0`.
- Open: none for the stand-in view. Rooms from a baked place stay Blocked on ADR-0001. Whether Stone hall sounds like one is story 028.
- For the lead: (1) the reverb's pre-delay is passed as 150 ms (the engine default, a constant in `sound.gd`) when a row sets none. (2) A by-ear `reverb_*` override applies only while the room is the one in force, so it drops away during a fade to Open air. (3) Owed to App (src/app): a real `ListenerView` adapter; none written here.

### Lead rulings (2026-12-13, after the build)

1. Room pre-delay of 150 ms (the engine default) and the -60 dB open-air floor stay constants in `sound.gd` for now: accepted. The floor is silence, not a tuning value. If by-ear tuning asks for pre-delay per room, it becomes a room-row field then.
2. A room row's by-ear `reverb_*` overrides apply only while that room is in force, so they drop away during a fade to Open air: accepted.
3. Owed to App: a real `ListenerView` adapter, when the party camera exists.
