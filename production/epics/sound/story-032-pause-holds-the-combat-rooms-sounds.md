# Story 032: In the combat room, the pause menu silences the world's groups within 0.1 s and they go on from where they were

> **Epic**: Sound playback and mix
> **Status**: Ready
> **Layer**: Core (`src/audio/`), across systems
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 6 in the running game: with a creature's loop, a hero's voice, a background loop and music sounding, the pause menu held open 10 s silences Ambience, Effects and Voices from 0.1 s after the stop, leaves music, and each sound's place after closing is within `hold_fade` of where it stopped. The GDD asks for this test again for every system that makes sound as it is built.

**GDD**: `design/gdd/sound-playback-and-mix.md` (rule 6; AC-09)
**Requirement**: `TR-sound-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0012 Decision 6 (holds); Decision 16 (integration on Dummy, engine state read back, logged levels and places). ADR-0004: Pause is Stopped.
**ADR Version**: ADR-0012 2026-12-12; ADR-0004 2026-12-12
**ADR status check**: both Accepted. The combat room's creatures and heroes are Milestone 3 epics; Figures (ADR-0014) are not needed for sound. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Read `volume_linear` and reckoned places, never meters (Q8).

**Control Manifest Rules (Core, ADR-0012)**:
- Forbidden: tests assert on the peak meter, `playing` or playback position. (ADR-0012 D16)

---

## Acceptance Criteria

*From Sound AC-09:*

- [ ] **GIVEN** the combat room with a creature's loop, a hero's voice, a background loop and music sounding, **WHEN** the pause menu is held open 10 s and closed, **THEN** the logged levels show Ambience, Effects and Voices silent from 0.1 s after the stop until it closes, Music not silent, and each sound's logged place after closing within `hold_fade` of its place at the stop.

---

## Implementation Notes

- Re-run per sound-making system as it is built (GDD note).

---

## Out of Scope

- Story 010: holds by unit test.

---

## Files

- `tests/integration/sound/sound_combat_room_pause_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/sound/sound_combat_room_pause_test.gd`, passing under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sound/story-010-holds-and-resumes-on-three-clocks.md`, `production/epics/sound/story-007-sound-built-at-stage-ten-wired-and-torn-down.md`; the creature-behaviour and combat-presentation epics (no stories yet)
- Unlocks: None
---

## Not started: the combat room does not exist yet (2026-12-13)

Searched `tests/`, `src/` and `production/epics/` for a combat room. What exists is only the combat room's six **mode rows** (`FlowFactory.combat_room()` in `tests/support/factories/flow_factory.gd`, frame-loop story 010) and the play modes' unit tests. There is no combat room place, scene or test rig: no creatures, no heroes, no automated run.

**Missing, and who owns it**:
- The creatures and their loops: **creature-behaviour** epic (`production/epics/creature-behaviour/EPIC.md`, no stories yet), with **creature-roster** for the creatures' records.
- A hero's voice in play: **heroes-and-party** and **hero-actions** epics (no hero stories that ask for a voice yet; sound story 027 covers the hurt sound's request).
- The combat room itself as a Milestone 3 place, with its background loop and music: **no epic names it as its deliverable**. frame-loop-and-modes says its modes are "played in Milestone 3's combat room"; the place would sit on **world-structure-and-loading**'s `PlaceRoot` (a hand-built test place, ADR-0008 Decision 12), with the fight shown by **combat-presentation** (no stories yet). A lead or producer must name the owner.
- The pause menu opened over it in the running game: **frame-loop-and-modes** (the Pause row exists, story 010).

Status left at Ready. On Sound's side the code exists: holds on three clocks (`tests/unit/sound/sound_holds_test.gd`), the performer clock (story 031), `RecordingVoiceOutput`'s `has_device` flag, and logged levels and places through `levels()` (Decision 16). The sound EPIC still lists stories 007, 010 and 016 (this story's dependencies) as Ready, not Complete. When the room exists, this story needs only its test file, `tests/integration/sound/sound_combat_room_pause_test.gd`, driven by that room's run.

### Lead note (2026-12-13)

Blocked until the combat room exists (place, creatures, heroes, seeded automated run, logged end state). The producer names its owning epic at the next sprint plan. This is a production item, not an owner choice.
