# Story 006: A sound asked for in frame N starts in frame N, and a pending start displaced in its frame never takes a voice

> **Epic**: Sound playback and mix
> **Status**: Complete
> **Layer**: Core (`src/audio/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1 (stage 10 path)
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rule 27: a sound asked for in a frame starts with that frame. Requests answered Playing join the frame's pending starts, started by Sound's own step in F6 in call order; a pending start displaced before then goes straight to Ended (a single) or Sleeping (a loop) and takes no voice.

**GDD**: `design/gdd/sound-playback-and-mix.md` (rule 27; AC-29)
**Requirement**: `TR-sound-018`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0012 Decision 5 (pending starts; rule 18 counts them at each call with unblocked loudness; displacement final in call order; `stop` on a pending start ends it with no call). ADR-0004 Decision 2: Sound's step in `f6_present` after HUD and Combat presentation.
**ADR Version**: ADR-0012 2026-12-12; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM (epic)
**Engine Notes**: None.

**Control Manifest Rules (Core, ADR-0012)**:
- Required: `SoundRequests.play`, `stop` and `place` are called only from the kit step and from F6 steps before Sound's. (ADR-0012 D5)

---

## Acceptance Criteria

*From Sound AC-29 and ADR-0012 Validation 8:*

- [ ] **GIVEN** a `RecordingVoiceOutput` and a hand-driven loop, **WHEN** a test sound is asked for in frame N, **THEN** the output records its start in frame N and it is Playing in frame N; **AND GIVEN** 12 requests in one frame with 3 voices free, **THEN** they rank against pending starts with unblocked loudness, a pending single displaced in its frame is Ended and a pending loop Sleeping, neither takes a voice or a `start` call, `stop` on a pending start ends it with no call, and a live voice displaced by a pending start that is itself displaced later stays displaced.

---

## Implementation Notes

- `Sound.step_sound(clocks)` (f6_present); the queue's lists are cleared each step.

---

## Out of Scope

- Story 021: latency to the speaker.

---

## Files

- `src/audio/sound.gd`, `src/audio/sound_request_queue.gd`
- `tests/unit/sound/sound_same_frame_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/sound/sound_same_frame_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/sound/story-005-asking-for-a-sound-by-name.md`
- Unlocks: `production/epics/sound/story-007-sound-built-at-stage-ten-wired-and-torn-down.md`, `production/epics/sound/story-009-the-voice-budget.md`

## Completion Notes (2026-12-13)

- `Sound.present(clocks)` is the step (ADR-0012 Key Interfaces' name; this story's note says `step_sound`): reckons each voice's place on the interface clock x pitch (a single Ends at its length), finishes fades (halt, then Ended or Sleeping), starts the pending starts in call order on the free voice ended longest ago, clears the list and emits the burst. Free voices are a fixed ring; no allocation in the step.
- Rule 18 at each call (`Sound._admit`): live voices not fading plus pending starts of the share; when full, the weakest (importance, then quieter, then older; among Critical the older) is displaced if the new one is more important or as important and louder; Critical never refused. A displaced pending single is Ended, a loop Sleeping, with no voice and no call; a displaced live voice fades over `steal_fade` and stays displaced. A loser single is Refused `no_voice`, a loop Sleeping. Shares are counted (max_voices less critical_reserve below Critical), interface and music; the fade spare and its overflow halt are basic (oldest fading halted when no voice is free) and are story 009's to finish.
- Test: `tests/unit/sound/sound_same_frame_test.gd` (3 tests). Seen failing first (no ranking yet): `line 105: a pending loop displaced in its frame sleeps expected 3, got 1` and `line 132: never above the counted share expected 14, got 23`.
- Not shown here: "unblocked" loudness against a blocked one, since walls (story 023) do not exist yet; pending loudness is formula 6 without sliders, blocked 0, duck 0.
