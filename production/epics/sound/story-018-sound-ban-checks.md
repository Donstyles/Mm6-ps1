# Story 018: Sound's ban checks find each forbidden engine audio use planted outside the two allowed files

> **Epic**: Sound playback and mix
> **Status**: Complete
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

- [x] **GIVEN** the ban check run over `src/` and over a fixture tree with one planted line for each ban, **THEN** the real tree passes and each planted line is reported once with its file and line.

---

## Implementation Notes

- Reuse the Boot epic's ban-check runner (story 007 there).

---

## Out of Scope

- The kit's bans: interface-kit story 036.

---

## Files

- `tools/ci/sound_check.sh`, `tools/ci/spine_check.sh` (one call), `tests/fixtures/sound_bans/{planted,clean,layout_planted}`, `tests/unit/sound/sound_ban_check_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/sound/sound_ban_check_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/boot-and-composition-root/story-007-ban-check-finds-planted-lines.md`, `production/epics/sound/story-004-voice-bus-pool-built-in-code.md`
- Unlocks: None

---

## Completion Notes (2026-12-13)

- `tools/ci/sound_check.sh [root]` holds the Sound bans in the spine check's format (label, then `file:line:text`; exit 1 on any). `spine_check.sh` runs it on the same root, so the existing CI step covers it. Patterns do not overlap, so a planted line is reported once. Bans: engine audio classes (`AudioServer`, `AudioStreamPlayer`, `AudioStreamPlayer2D`, any `AudioEffect*` except `AudioEffectLimiter`) outside `engine_voice_output.gd` and `voice_bus_pool.gd`; `AudioStreamPlayer3D`, `AudioStreamPolyphonic`, `AudioStreamGenerator`, `AudioEffectLimiter`, `set_bus_layout`, `set_bus_bypass_effects`, `pitch_scale = 0`, a connected `finished` everywhere (the two homes included); `set_bus_effect_enabled` outside the two homes; `Tween` or `create_tween` in `src/audio/`; a `default_bus_layout*.tres` file; `buses/default_bus_layout` set in `project.godot`.
- Not checkable by text (review's): a bus index held across calls, a connect to another player signal, an effect toggled on the Room bus inside the two homes, a Tween on audio outside `src/audio/` (spine's `create_tween` ban covers it outside `core/frame` and `app`).
- Seen failing first (script absent): `line 71: bash: /home/user/Mm6-ps1/tools/ci/sound_check.sh: No such file or directory`, 8 of 8 failing.
- Passed at once after a pattern fix: tests passed with the script in place; broke the Tween rule on purpose and saw `line 31: planted line # S15 reported 0 times expected 1, got 0`, then restored.
- Fixes found while testing: the real-tree run found the fixture's layout file (fixtures are now excluded from the layout-file search); the project setting line is `buses/default_bus_layout` under `[audio]`.
- The unit test runs the script with `OS.execute` (the Boot story 007 way), a deliberate exception to "unit tests touch no I/O" since the check is a shell script.

### Lead rulings (2026-12-13)

1. **Separate `sound_check.sh` called from `spine_check.sh`:** accepted as reusing the Boot runner; each planted line is reported once.
2. **`OS.execute` in the unit test:** accepted, the same exception as Boot story 007's ban-check tests.
3. **Stories 019, 020 and 021:** stay Ready, marked waiting on the owner's machine and a listener (real captures, a signed listening note, 240 fps film). A harness scene may be built ahead of time.
