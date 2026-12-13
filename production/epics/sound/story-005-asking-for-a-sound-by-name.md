# Story 005: A sound is asked for by name through `SoundRequests`, and `play` answers at once with the GDD's outcomes in order

> **Epic**: Sound playback and mix
> **Status**: Complete
> **Layer**: Core (`src/audio/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1 (stage 10 path)
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rule 1: sounds are asked for by name; an unknown name plays nothing and is reported once. Rule 1a: a request may carry `pitch` and `from` where its definition takes them. Sound is one Node holding every rule; it touches no engine audio API and pushes to a `VoiceOutput`. This story makes the base every asker holds (the kit first), its recording fake, and the `ListenerView` base the stage-10 stand-in implements.

**GDD**: `design/gdd/sound-playback-and-mix.md` (rules 1, 1a, 2; AC-01, AC-18a)
**Requirement**: `TR-sound-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound; ADR-0005: State management and dependency injection
**ADR Decision Summary**: ADR-0012 Decision 4 (Sound decides; `RecordingVoiceOutput` in tests); Decision 5 (`play(sound_name, request) -> SoundHandle` answered at once; outcomes in the GDD's order with their log levels; a second loop of one name for one `source_key` returns the first's handle; `SoundRequest` reused with `reset()`); Key Interfaces (`sound_requests.gd`, `sound_request_queue.gd`, `sound_request.gd`, `sound_handle.gd`, `listener_view.gd`, `take_loader.gd` with `ResTakeLoader` and `ToneTakeLoader`). ADR-0005: narrow bases, fakes in `tests/support/fakes/`.
**ADR Version**: ADR-0012 2026-12-12; ADR-0005 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Unit tests run Sound with no tree, buses or driver.

**Control Manifest Rules (Core, ADR-0012)**:
- Required: `Sound` decides and touches no engine audio API; `VoiceOutput` is the device. (ADR-0012 D4)
- Required: takes come from `sound.takes`. (ADR-0012 D8)
- Required: every base a module holds has a fake in `tests/support/fakes/`. (ADR-0005 D3)

---

## Acceptance Criteria

*From Sound AC-01 and AC-18a (ADR-0012 Validation 2):*

- [ ] **GIVEN** Sound with a `RecordingVoiceOutput`, `ToneTakeLoader` and `FixedChance`, **WHEN** `test.a` is asked for, **THEN** it is Playing, and `test.missing` asked three times plays nothing with one report; a 1.0 s test sound that takes `pitch` and `from` plays at 0.6 for 1.67 s at `pitch` 0.6, at 0.6 x 2^(s/12) with a fixed spread, at 0.5 or 2.0 with one report for `pitch` 0.4 or 2.5, from 0.4 s with `from` 0.4, and is Refused with a report at `from` 1.0; a sound that does not take them plays at speed 1 from its start with one report for its name, and none the second time.

---

## Implementation Notes

- `RecordingSoundRequests` (for askers' tests) and `RecordingVoiceOutput` (Sound's own tests only) go in `tests/support/fakes/`; `FakeListenerView` too.

---

## Out of Scope

- Story 006: when a start reaches the device. Story 009: the budget.

---

## Files

- `src/audio/sound.gd`, `src/audio/sound_requests.gd`, `src/audio/sound_request_queue.gd`, `src/audio/sound_request.gd`, `src/audio/sound_handle.gd`, `src/audio/listener_view.gd`, `src/audio/take_loader.gd`
- `tests/support/fakes/recording_sound_requests.gd`, `recording_voice_output.gd`, `fake_listener_view.gd`, `tone_take_loader.gd`
- `tests/unit/sound/sound_play_outcomes_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/sound/sound_play_outcomes_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/sound/story-001-sound-data-is-checked-at-load.md`, `production/epics/sound/story-003-volume-and-gain-formulas.md`
- Unlocks: `production/epics/sound/story-006-a-sound-starts-in-the-frame-it-is-asked.md`, `production/epics/interface-kit/story-011-unavailable-keeps-place-focus-and-reason.md`

## Completion Notes (2026-12-13)

- Files: `src/audio/sound.gd`, `sound_requests.gd`, `sound_request_queue.gd`, `sound_request.gd`, `sound_handle.gd`, `sound_announcement.gd`, `listener_view.gd`, `take_loader.gd`, `res_take_loader.gd`; `voice_level.gd` gains `state: SoundHandle.State`. `src/core/world_query/world_query.gd` and `ray_hit.gd` (new narrow base, see below); `src/app/stand_ins/no_world_query.gd`. Fakes: `tests/support/fakes/recording_sound_requests.gd`, `recording_voice_output.gd`, `voice_call.gd`, `fake_listener_view.gd`, `fake_world_query.gd`, `tone_take_loader.gd`. Test: `tests/unit/sound/sound_play_outcomes_test.gd` (8 tests). `src/app/wiring_catalogue.gd`: `SoundAnnouncement` taken out of `UNBUILT_TYPES` (now built).
- Seen failing first: `SCRIPT ERROR: Parse Error: Could not find type "Sound" in the current scope.` (no Sound code yet).
- `WorldQuery` did not exist. Made at `src/core/world_query/` (the manifest's folder) as an `@abstract` narrow base with only what Sound needs: `HitKind`, `MASK_WORLD` and `ray(from, to, mask, out: RayHit) -> bool`; `RayHit` with `hit`, `kind`, `point`, `normal`, `fraction`. The world-queries epic adds the rest of ADR-0010's surface. `NoWorldQuery` (every ray: no hit) is in `src/app/stand_ins/` per boot story 014; nothing names it yet (boot_stages.gd is story 007's). `FakeWorldQuery` answers a scripted hit and counts rays.
- Outcomes built, in Decision 5's order: unknown name (warn once per name); bad slot or Placed with no position (fault); `from` at or past the take's end (warn once per name, `past_end`); `pitch`/`from` on a definition that does not take them (dropped, warn once per name); `pitch` outside 0.5 to 2.0 (held, warn each time); one loop per name per `source_key` returns the first handle. Clock stopped, beyond far, volume zero, min_gap and line_taken are later stories (010, 022, 008, 013).
- For the lead: (1) `SoundRequestQueue._init(answer, stop_one, place_one)` takes Sound's three deciders as Callables, not `sound: Sound` (ADR Key Interfaces). A `Sound`-typed field made the two scripts refer to each other, and with any other suite in the same run the engine reported 31 leaked script objects at exit. (2) Takes load once, from `_ready` or at the first request when Sound has no tree (unit tests); a missing take is dropped with one warn, and a definition with none left is rule 1's unknown name (Decision 13). (3) Spread draws are `(2u - 1) x spread` from `next_float`, take from `next_int` never repeating the last; story 012 owns the final form. (4) Rule 1a's 0.5 to 2.0 range is a `const` in Sound (a GDD rule, not a knob). (5) Slot and Placed lean are 0 until story 022 (formulas 2 and 4 are not in `SoundFormulas` yet); the sliders are 1 until story 008. (6) A test-side note: constructing fakes inline in the `setup(...)` call was part of the leak hunt; the tests keep them as members.

**Lead rulings, 2026-12-13:** the builder's choices are accepted. Choice 1 departs from ADR-0012's
Key Interfaces (`SoundRequestQueue._init(sound: Sound)` became `_init(answer, stop_one, place_one)`
Callables) because the two-way script reference leaked 31 objects at exit; a dated note in
ADR-0012 is owed from the technical director. The step keeps the ADR's name `present(clocks)`.
`WorldQuery` is a narrow base with only `ray`; the world-queries epic adds the rest of ADR-0010.
