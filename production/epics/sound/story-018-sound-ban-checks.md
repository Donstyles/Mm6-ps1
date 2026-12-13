# Story 018: Sound's ban checks find each forbidden engine audio use planted outside the two allowed files

> **Epic**: Sound playback and mix
> **Status**: Ready
> **Layer**: Core (`src/audio/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Only `EngineVoiceOutput` and `VoiceBusPool` name `AudioServer`, `AudioStreamPlayer` or an `AudioEffect`; nothing connects `finished`; no `default_bus_layout.tres`, `set_bus_layout`, `AudioStreamPlayer3D`, `AudioStreamPolyphonic`, `AudioStreamGenerator`, `AudioEffectLimiter` or Tween on audio.

**GDD**: `design/gdd/sound-playback-and-mix.md` (rule 22)
**Requirement**: `TR-sound-019`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound
**ADR Decision Summary**: Guideline G1 and the Alternatives' forbidden list, as the control manifest's Sound section carries them.
**ADR Version**: ADR-0012 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM (epic)
**Engine Notes**: None.

**Control Manifest Rules (Core, ADR-0012)**:
- Forbidden: as listed in Context. (ADR-0012 G1, D2, D8, Alternatives)

---

## Acceptance Criteria

*From ADR-0012 G1 and the manifest's Sound forbidden list:*

- [ ] **GIVEN** the ban check run over `src/` and over a fixture tree with one planted line for each ban, **THEN** the real tree passes and each planted line is reported once with its file and line.

---

## Implementation Notes

- Reuse the Boot epic's ban-check runner (story 007 there).

---

## Out of Scope

- The kit's bans: interface-kit story 036.

---

## Files

- `tests/fixtures/sound_bans/`, `tests/unit/sound/sound_ban_check_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/sound/sound_ban_check_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/boot-and-composition-root/story-007-ban-check-finds-planted-lines.md`, `production/epics/sound/story-004-voice-bus-pool-built-in-code.md`
- Unlocks: None
