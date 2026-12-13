# Story 027: When the hero in slot 3 is hurt, that hero's hurt sound is asked as a Slot sound and leans to 0.15

> **Epic**: Sound playback and mix
> **Status**: Ready
> **Layer**: Core (`src/audio/`), across systems
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Across systems with 7 Heroes and party: a hero's sounds come from that hero's slot. The asker is a presentation step in F6 (Combat presentation or the HUD), never a play system.

**GDD**: `design/gdd/sound-playback-and-mix.md` (rule 10; AC-33)
**Requirement**: `TR-sound-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound; ADR-0018: The play modules' contracts
**ADR Decision Summary**: ADR-0012 Decision 5: callers are the kit step and F6 presentation steps before Sound's; never a play system. ADR-0018: Heroes and party announces a hero's harm; presentation records and asks in F6.
**ADR Version**: ADR-0012 2026-12-12; ADR-0018 2026-12-13
**ADR status check**: both Accepted. Heroes and party's saved record rests on ADR-0003 and is not touched. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM (epic)
**Engine Notes**: None.

**Control Manifest Rules (Core, ADR-0012)**:
- Required: `SoundRequests.play` is called only from the kit step and from F6 steps before Sound's. (ADR-0012 D5)

---

## Acceptance Criteria

*From Sound AC-33:*

- [ ] **GIVEN** the starting party and the presentation step that asks for heroes' sounds, **WHEN** the hero in slot 3 loses health, **THEN** that hero's "hurt" sound is asked for as a Slot sound with slot 3 in that frame's F6, and its pan is 0.15.

---

## Implementation Notes

- Which presentation step asks is Combat presentation's (rule 46's rows); this test uses that step once it exists.

---

## Out of Scope

- Heroes and party itself; Combat presentation's sound list.

---

## Files

- `tests/integration/sound/sound_hero_slot_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/sound/sound_hero_slot_test.gd`, passing under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sound/story-022-placement-and-lean.md`; the Heroes and party and Combat presentation epics (no stories yet)
- Unlocks: None
