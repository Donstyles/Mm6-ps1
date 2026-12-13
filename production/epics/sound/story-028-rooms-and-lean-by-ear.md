# Story 028: By ear, a turning lean has no zipper noise and each room sounds like itself

> **Epic**: Sound playback and mix
> **Status**: Ready
> **Layer**: Core (`src/audio/`)
> **Type**: Visual/Feel
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Every lean figure so far is a headless measurement and nothing has been heard (epic Risks). A person listens on the owner's Windows machine: a placed loop while turning, each room, mute in background and Mono.

**GDD**: `design/gdd/sound-playback-and-mix.md` (rules 13, 14, 23; Game Feel; Open Questions on rooms)
**Requirement**: `TR-sound-007`, `TR-sound-009`, `TR-sound-014`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound
**ADR Decision Summary**: Validation 18 (lean steps: a placed loop 5 m aside, turning at full speed 30 s, headphones then speakers; zipper noise means Risk 1's fallback), 20 (rooms: each test sound in Stone hall, Wood, Cave, Small room, Open air; overrides in `sound_rooms.json` until right), 25 (mute in background and Mono by ear).
**ADR Version**: ADR-0012 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (how a lean sounds)
**Engine Notes**: Real machine only.

**Control Manifest Rules (Core, ADR-0012)**:
- Required: data lives in `assets/data/sound/`. (ADR-0012 D13)

---

## Acceptance Criteria

*From ADR-0012 Validation 18, 20 and 25:*

- [ ] **GIVEN** the owner's Windows machine, **WHEN** a placed tone then noise loop 5 m to the side is turned around at full speed for 30 s on headphones and on speakers, each test sound is played in the five rooms, and mute in background and Mono are tried, **THEN** a listener's signed note in `production/qa/evidence/sound-story-028-by-ear/` records no zipper noise (or names Risk 1's fallback), each room's overrides as set in `sound_rooms.json`, and that mute and Mono behave as rule 23 says.

---

## Implementation Notes

- Room overrides are data changes; record each in the note.

---

## Out of Scope

- Story 025: room values by test.

---

## Files

- `assets/data/sound/sound_rooms.json` (overrides)
- `production/qa/evidence/sound-story-028-by-ear/`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: the signed note and any recordings in `production/qa/evidence/sound-story-028-by-ear/`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sound/story-022-placement-and-lean.md`, `production/epics/sound/story-025-room-sound-with-a-stand-in-view.md`, `production/epics/sound/story-016-mono-mute-in-background-and-no-device.md`
- Unlocks: None
