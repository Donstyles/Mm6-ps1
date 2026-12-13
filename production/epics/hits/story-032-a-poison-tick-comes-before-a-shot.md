# Story 032: A poison tick due in a frame is applied before that frame's shots, and a landing after every shot of the frame

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 27, the movement step, with Conditions (ruling R40): Conditions' ticks are direct strikes issued in W3, before `w4_shots`; landings are charged in `w4_landings`, after every shot of the frame; all of it before Heroes and party's count at the end of the frame.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rule 27; AC-54)
**Requirement**: `TR-hits-017`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks; ADR-0018: The play modules' contracts
**ADR Decision Summary**: ADR-0004 D2: W3 then `w4_shots`, `w4_landings`, `f5_end_frame`. ADR-0018 Decision 8 and architecture § 3.3: Hits and Conditions hold each other through `ConditionLayer` and `StrikeSink`, bound once at Boot (`bind_condition_layer`, `bind_strike_sink`); a unit test per side proves the calls cannot loop.
**ADR Version**: ADR-0004 2026-12-12; ADR-0018 2026-12-13
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none.

**Control Manifest Rules (Feature, Hits)**:
- Forbidden: never a command while `_striking`. (ADR-0006 D6)

---

## Acceptance Criteria

*From Hits AC-54 (rule 27, the movement step, with Conditions; ruling R40):*

- [ ] **GIVEN** a hero with 3 health who is Poisoned with a tick of 2 due in frame F, and a shot that meets the party in frame F for 2 with the roll supplied to choose that hero, **THEN** the tick is applied before the shot resolves, and the hit lists the shot's harm taken as 1. **GIVEN** a landing in frame F, **THEN** its harm is charged after every shot of F has resolved, and all of it before Heroes and party's count at the end of F.

---

## Implementation Notes

- Hits' side of the no-loop unit test (architecture § 3.3) lives here: `tests/unit/hits/hits_condition_layer_test.gd` with a fake `ConditionLayer` that tries to strike back while `_striking`, and Hits refuses it (`strike_in_progress`).

---

## Out of Scope

- Conditions' own rules.

---

## Files

- `src/gameplay/hits/hits.gd`
- `tests/unit/hits/hits_condition_layer_test.gd`, `tests/integration/hits/hits_tick_before_shot_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/hits/hits_tick_before_shot_test.gd` and `tests/unit/hits/hits_condition_layer_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hits/story-015-shots-fly-and-meet-what-is-in-their-path.md`, `production/epics/hits/story-025-a-landing-is-charged-by-formula-7.md`
- Other epics: conditions (`production/epics/conditions/EPIC.md`, no stories yet): Poisoned and its tick. Cannot be built until it exists.
- Unlocks: none
