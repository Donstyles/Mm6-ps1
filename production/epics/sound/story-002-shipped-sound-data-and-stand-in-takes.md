# Story 002: The shipped sound data loads clean, with stand-in takes for the kit's cues and the options samples

> **Epic**: Sound playback and mix
> **Status**: Complete
> **Layer**: Core (data under `assets/`)
> **Type**: Config/Data
> **Estimate**: M
> **Milestone**: 1 (stage 10 path)
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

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

## Builder Notes (2026-12-13): blocked, work parked

- Built and seen green through the data harness: the five files under `assets/data/sound/` (every knob at the GDD's starting value, `takes_seed` 1, `no_world_modes` boot, loading, title; rule 11's profiles; rule 14's rooms; the seven option rows; five sample definitions `options.sample_master`, `_music`, `_effects`, `_voices`, `_interface`, Detail, Flat, interface clock, `min_gap` 0.1, `note` `stand_in`), and `tests/unit/sound/sound_shipped_data_test.gd` (6 tests, reads the real files through every schema plus `SoundSchema`).
- Seen failing first (no data yet): `0 passed, 6 failed, 0 suites do not load, 1 suites, 6 tests run`; then 6 of 6 passing, every take found and loaded as an `AudioStream`.
- **Why blocked**: any JSON under `assets/data/` that no Boot schema claims is a load warning. With the files in place, `tests/integration/app/app_prefilled_services_test.gd` failed (five "no schema claims it" warnings in Boot's log) and so did `tests/unit/flow/flow_shipped_modes_test.gd` (expected 0 entries, got 5). Boot's schema list (`src/app/boot_stages.gd`) belongs to another builder now and the flow test is not mine to edit, so the five JSON files and the test are parked outside the repo at `/tmp/claude-0/s/486740622801/scratchpad/sound/parked/` (same tree as the repo) until the question is answered.
- **Question for the lead**: may this story land together with `SoundSchema` in Boot stage 2's schema list (one line in `boot_stages.gd`) and in `flow_shipped_modes_test.gd`'s list, or does the data wait for story 007? (`assets/data/ui/`, another builder's, has the same effect on the flow test today.)
- Landed now (harmless without the data): 15 stand-in takes in `assets/audio/stand_in/` (ten kit cues `ui_focus`, `ui_confirm`, `ui_back`, `ui_refusal`, `ui_page`, `ui_step`, `ui_typed`, `ui_arrived`, `ui_notice`, `ui_message`, and the five `sample_*`), mono 16-bit at 22,050 a second, 5 ms edges, each `.import` with `force/max_rate` on at 22,050 (`force/mono` left off: all are Flat). `SoundSchema` gains `note`, a nullable word whose one word is `stand_in` (an unknown key would warn at load).
- Deviation, by the coordinator's instruction: the generator is a Python script kept outside the repo (`/tmp/claude-0/s/486740622801/scratchpad/sound/make_stand_in_takes.py`), not `tools/sound/make_stand_in_takes.gd`; it is deterministic (two runs gave the same bytes).
- For the lead: the AC says five samples, the GDD's Visual/Audio table says three (Effects, Voices, Interface). Five were made (Master in Interface, Music in Music); drop two if three is meant. The smoke file waits for the data to land.

**Lead ruling, 2026-12-13:** story 002 lands together with `SoundSchema` added to Boot stage 2's
schema list and to `flow_shipped_modes_test.gd`'s list; it does not wait for story 007. The lead
makes that change once the kit builder releases `src/app/boot_stages.gd`. Five samples (Master in
the Interface group, Music in the Music group) are accepted over the GDD table's three; the GDD's
table is the one to bring in line later. The stand-in takes landed with this commit; the five data
files and `sound_shipped_data_test.gd` are parked outside the repo until then.

**Landed, 2026-12-13 (lead):** the five data files and `sound_shipped_data_test.gd` are back in
the repo; `SoundSchema` is in Boot stage 2's list and in the shipped-modes test's list. Seen
failing first: `app_prefilled_services_test.gd` line 34 (five "no schema claims it" warnings in
Boot's log) and `flow_shipped_modes_test.gd` "line 28: expected 0, got 5". After: 598 passed,
0 failed. Status: Complete.
