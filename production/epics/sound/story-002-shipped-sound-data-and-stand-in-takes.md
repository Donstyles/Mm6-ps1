# Story 002: The shipped sound data loads clean, with stand-in takes for the kit's cues and the options samples

> **Epic**: Sound playback and mix
> **Status**: Ready
> **Layer**: Core (data under `assets/`)
> **Type**: Config/Data
> **Estimate**: M
> **Milestone**: 1 (stage 10 path)
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

No sound file is in the repository (`assets/audio/` does not exist). A definition left with no take is not added, so without takes the title could not answer a press. Under the owner's standing leave the producer takes the recommended option: short stand-in takes made by a script in `tools/sound/` (clicks and tones, mono, at `period_rate`), each definition's `note` marking it a stand-in, for the sound designer to replace by ear.

**GDD**: `design/gdd/sound-playback-and-mix.md` (Tuning Knobs; rule 25; Visual/Audio Requirements)
**Requirement**: `TR-sound-001`, `TR-sound-016`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound; ADR-0007: Data, configuration and text
**ADR Decision Summary**: ADR-0012 Decision 13: the five files under `assets/data/sound/` with every Design knob at the GDD's starting value; `no_world_modes` (`boot`, `loading`, `title`); takes 1 to 8 paths under `res://assets/audio/`; WAV as `AudioStreamWAV`, `force/mono` on Party, Slot and Placed takes, `force/max_rate` at `period_rate`, loop points in the file or `edit/loop_mode` 2.
**ADR Version**: ADR-0012 2026-12-12; ADR-0007 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Importer options as guards (Q13); `ResourceLoader.exists` before loading prints no engine error.

**Control Manifest Rules (Core, ADR-0012)**:
- Required: data lives in `assets/data/sound/`. (ADR-0012 D13)
- Forbidden: `default_bus_layout.tres`. (ADR-0012 D2)

---

## Acceptance Criteria

*From ADR-0012 Decision 13 and the GDD's Tuning Knobs:*

- [ ] **GIVEN** the shipped `sound_knobs.json`, `sound_profiles.json`, `sound_rooms.json`, `sound_options.json` and `sound_defs.json` and stand-in takes under `assets/audio/` for the options screen's five samples, **WHEN** the real game boots headless with `commands.smoke`, **THEN** every sound file loads with no report, every knob equals the GDD's starting value, `no_world_modes` holds `boot`, `loading` and `title`, every take exists and loads as an `AudioStream`, every stand-in definition says so in its `note`, and the smoke check passes.

---

## Implementation Notes

- `tools/sound/make_stand_in_takes.gd` writes the WAVs deterministically (no chance); the kit's ten cue takes are made by the same script and used by `assets/data/ui/ui_sounds.json` (interface-kit story 015).

---

## Out of Scope

- Story 017: the automated period-limit check over every shipped take.

---

## Files

- `assets/data/sound/sound_knobs.json`, `sound_profiles.json`, `sound_rooms.json`, `sound_options.json`, `sound_defs.json`
- `assets/audio/stand_in/` (WAVs and `.import`), `tools/sound/make_stand_in_takes.gd`
- `production/qa/smoke-[date].md`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Config/Data
**Required evidence**: smoke check pass (`production/qa/smoke-*.md`).

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sound/story-001-sound-data-is-checked-at-load.md`
- Unlocks: `production/epics/sound/story-007-sound-built-at-stage-ten-wired-and-torn-down.md`, `production/epics/interface-kit/story-015-the-kits-cues-one-press-one-cue.md`
