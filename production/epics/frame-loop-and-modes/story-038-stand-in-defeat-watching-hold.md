# Story 038: Party down enters the stand-in Defeat, which holds Watching for party_down_hold of stage clock

> **Epic**: Frame loop, clocks and modes
> **Status**: Ready
> **Layer**: Foundation (system 6 Game flow, `src/flow/`, as Defeat's stand-in owner)
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Until system 15 exists, Game flow owns the combat room's Defeat (rule 11b): "party down" at the end of frame N puts Defeat on top in N+1 in Watching; after `party_down_hold` of stage clock it moves to Menu. The count is on the stage clock, so a Stopped overlay above it holds the count. This is built and unit-tested now and played in Milestone 3 (EPIC.md).

**GDD**: `design/gdd/game-flow.md` (rules 11b, 2a; AC-40, Game flow's part)
**Requirement**: `TR-flow-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks; ADR-0006: Event architecture; ADR-0018: The play modules' contracts
**ADR Decision Summary**: ADR-0004 Decision 9: Defeat's Watching count is `count_stage` in `f4_stage` on `stage_step()`, so a Stopped mode over Defeat holds it (AC-40). ADR-0006 catalogue: `PartyStats.party_down()` in `f5_end_frame`, Game flow D; its answer requests Defeat. ADR-0018: `PartyStats` is the narrow base of Heroes and party.
**ADR Version**: ADR-0004 2026-12-12; ADR-0006 2026-12-12; ADR-0018 2026-12-13
**ADR status check**: all Accepted. ADR-0018 names ADR-0003 and ADR-0014 (Proposed) for its save and figure parts only; `PartyStats`' signal is not among them. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: None.

**Control Manifest Rules (Foundation)**:
- Forbidden: a handler asking for a mode itself. (ADR-0004 G8)
- Required: every base a play module holds has a fake in `tests/support/fakes/`. (ADR-0018 G11)

---

## Acceptance Criteria

*From GDD AC-40 (Game flow's part, with a fake `PartyStats`):*

- [ ] **GIVEN** Exploring, `party_down_hold` 1.5 and a fake `PartyStats`, **WHEN** `party_down` is emitted in `f5_end_frame` of frame N, **THEN** in N+1 Defeat is on top in Watching, the level is Staged, the reason is "asked by its owner" and the world step is 0 from N+1 on; at 1.4 s of stage clock it is still Watching and at 1.5 s "phase changed" to Menu is announced once; **AND GIVEN** a Stopped test overlay entered over Defeat 0.5 s into Watching and left 2 s later, **THEN** Menu begins 1.0 s of stage clock after the overlay was left.

---

## Implementation Notes

*Derived from ADR-0004 Decision 9:*

- `_on_party_down()` defers `_ask_defeat`; Game flow asks with its own token, so it owns Defeat and moves its phase with `next_phase`.
- Wire and row for `party_down` (`wire_game_flow`), once `PartyStats` exists.

---

## Out of Scope

- "Try again" from Defeat (story 031) and the party built by the first task (AC-40's last part, AC-42): heroes-and-party epic, Milestone 3. The plates (AC-43): HUD epic.

---

## Files

- `src/flow/game_flow.gd`
- `src/app/wiring.gd`, `src/app/wiring_catalogue.gd`
- `tests/support/fakes/fake_party_stats.gd` (if the heroes-and-party epic has not made it)
- `tests/unit/flow/flow_stand_in_defeat_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/flow/flow_stand_in_defeat_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-025-defeat-phases-and-plates.md`; across epics, `PartyStats` from `production/epics/heroes-and-party/EPIC.md` (no stories yet)
- Unlocks: None
