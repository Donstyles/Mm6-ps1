# Story 019: With 32 loud sounds at once, the mix never passes `output_ceiling`, and the limiter does not pump

> **Epic**: Sound playback and mix
> **Status**: Ready (waiting on the owner's machine and a listener; see story 018 lead rulings)
> **Layer**: Core (`src/audio/`)
> **Type**: Visual/Feel
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 24: a limiter on the whole mix at `output_ceiling`. Meters do not move under the test runner (Q8), so this is heard levels: the capture rig in movie mode under Xvfb, and a person listening for pumping or distortion.

**GDD**: `design/gdd/sound-playback-and-mix.md` (rule 24; AC-26)
**Requirement**: `TR-sound-015`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound
**ADR Decision Summary**: Decision 12: `AudioEffectHardLimiter` on `<p>out` with `ceiling_db = output_ceiling` (-1 dB), `pre_gain_db` 0, `release = limiter_release`. Validation 15 (capture rig) and 21 (by ear).
**ADR Version**: ADR-0012 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Movie mode capture under Xvfb (architecture § 11.3).

**Control Manifest Rules (Core, ADR-0012)**:
- Forbidden: tests assert on the peak meter. (ADR-0012 D16): the capture is a recording, not a test.

---

## Acceptance Criteria

*From Sound AC-26 (ADR-0012 Validation 15 and 21):*

- [ ] **GIVEN** 32 test sounds at +6 dB (28 Tell, 4 Critical), Flat, every option at step 10, **WHEN** they play together for 5 s and the mix is captured, **THEN** the recording's peak never passes `output_ceiling`, and the recording with a listener's signed note saying whether it pumps or distorts is retained in `production/qa/evidence/sound-story-019-limiter/`.

---

## Implementation Notes

- A harness scene under `tools/sound/` makes the 32 sounds.

---

## Out of Scope

- Story 004: the limiter's settings read back.

---

## Files

- `tools/sound/limiter_scene.tscn`
- `production/qa/evidence/sound-story-019-limiter/`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: the recording and signed note in `production/qa/evidence/sound-story-019-limiter/`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sound/story-007-sound-built-at-stage-ten-wired-and-torn-down.md`, `production/epics/sound/story-014-lowering-by-importance.md`
- Unlocks: None
