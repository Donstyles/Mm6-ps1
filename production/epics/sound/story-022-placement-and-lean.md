# Story 022: Slot, Party and Placed sounds lean and fade by formulas 2 to 4, and loops sleep beyond `far`

> **Epic**: Sound playback and mix
> **Status**: Complete
> **Layer**: Core (`src/audio/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rules 10, 11 and 13: a hero's slot leans by formula 2; a placed source fades with distance by formula 3 and leans by formula 4, computed by our code from the listener's transform; a single beyond `far` is refused, a loop sleeps and wakes when the listener comes back in range.

**GDD**: `design/gdd/sound-playback-and-mix.md` (rules 10, 11, 13; formulas 2 to 4; AC-13, AC-14, AC-15)
**Requirement**: `TR-sound-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound
**ADR Decision Summary**: Decision 9 (lean: Slot formula 2, Placed formula 4 from above, Flat and Party 0; `party_size` fixed at `setup`); Decision 14 (`ListenerView` gives the listener transform each frame; tests use a settable fake). Decision 5: a bad slot is a fault; beyond `far` single refused, loop sleeps.
**ADR Version**: ADR-0012 2026-12-12
**ADR status check**: Accepted. App's real listener adapter reads the party view (ADR-0017, Accepted) and arrives with Movement; this story uses `FakeListenerView`. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: How a lean sounds is unheard so far (Risk 1); story 028 listens.

**Control Manifest Rules (Core, ADR-0012)**:
- Forbidden: `AudioStreamPlayer3D`. (ADR-0012 Alternatives)

---

## Acceptance Criteria

*From Sound AC-13, AC-14 and AC-15 (ADR-0012 Validation 1):*

- [ ] **GIVEN** `FakeListenerView` and a `RecordingVoiceOutput`, **THEN** with `party_pan_width` 0.6 a Slot sound's pan at slots 1 to 4 is -0.45, -0.15, 0.15, 0.45, at width 0 all 0, slot 0 or 5 Refused and reported, a Party sound's pan 0 and `distance_gain` 1; with `pan_width` 0.8 a source at 0, 30, 90, 180 and -90 degrees has pan 0, 0.4, 0.8, 0, -0.8, one 10 m ahead after a 90 degree left turn 0.8, one at the listener 0 with gain 1; on the Medium profile at `falloff_power` 2 `distance_gain` at 1, 2, 9, 16, 30 m is 1, 1, 0.5625, 0.25, 0; a single at 31 m is Refused; a loop at 31 m Sleeps and is Playing within `recheck_time` + `wake_fade` of the listener reaching 20 m.

---

## Implementation Notes

- Formulas 2 to 4 in `sound_formulas.gd`; `place(handle, position)` for moving sources.

---

## Out of Scope

- Story 023: walls. Story 025: rooms.

---

## Files

- `src/audio/sound_formulas.gd`, `src/audio/sound.gd`
- `tests/unit/sound/sound_placement_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/sound/sound_placement_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/sound/story-009-the-voice-budget.md`
- Unlocks: `production/epics/sound/story-023-walls-lower-a-placed-sound.md`, `production/epics/sound/story-027-a-heros-hurt-sound-is-a-slot-sound.md`


## Completion Notes (2026-12-13)

- Files: `src/audio/sound_formulas.gd` (`slot_pan`, formula 2), `src/audio/sound.gd` (`_lean_of` gives Slot by formula 2, Party and Flat 0, Placed formula 4, Mono 0; a Placed voice's distance gain is refreshed each frame from the listener, so a moved source or listener fades; a Placed loop now beyond `far` sleeps and frees its voice; `_can_wake` tries distance first), `tests/unit/sound/sound_placement_test.gd` (11 tests).
- Seen failing first: `line 102: slot 1 expected -0.45 within 0.0001, got 0.0` (and slots 2 to 4), `line 200: moved to 16 m expected 0.25 within 0.0001, got 1.0`, `line 236: voice freed expected 0, got 1`.
- Passed at once, so broken on purpose and restored: `_beyond_far` returning false: `line 210: asked far away expected 3, got 1` and the drift test failed. (Breaking only `_can_wake`'s distance test did not fail: the per-frame sleep of a far loop catches it, so the two guards cover each other.)
- Open: none. How a lean sounds is story 028's.
- For the lead: (1) a Placed loop beyond `far` while playing sleeps at once (checked per frame with the distance already worked out); the GDD names only the start and the recheck of sleepers. (2) `_loudness` of a Placed voice is now refreshed each frame, so rule 18's ranking sees the current distance.

### Lead rulings (2026-12-13, after the build)

1. A Placed loop beyond `far` while playing sleeps at once, checked each frame: accepted. It is the same rule as at start, kept true while the sound plays. A GDD one-liner for the owner adds it to the sleep rule.
2. A Placed voice's loudness is refreshed each frame, so rule 18's ranking sees the current distance: accepted.
