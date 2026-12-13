# Story 016: A blow on a receiver immune to its kind lands, is reported immune with harm 0, and neither staggers nor pushes, open or not

> **Epic**: Hits, damage and defence
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rule 18: a receiver immune to a kind is still hit: the blow lands and is reported, with harm 0, and "take harm" is not called; it is neither staggered nor pushed, and it is not a whiff. Rule 16: being open does not undo immunity.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rules 16, 18; AC-28, AC-52)
**Requirement**: `TR-hits-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts; ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: ADR-0018 Decision 4: `is_immune_to_harm(bearer, kind_id)`; creatures answer from the kind's `immune_to`. ADR-0010 Decision 11: a push is `PushSink.push(bearer, direction, speed)`, so "not pushed" is no call.
**ADR Version**: ADR-0018 2026-12-13; ADR-0010 2026-12-13
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: as story 013.

**Control Manifest Rules (Feature, Hits)**:
- Required: harm reaches a bearer only through the `HarmReceivers` router. (ADR-0018 D4)

---

## Acceptance Criteria

*From Hits AC-28 (rule 18) and AC-52 (rules 16 and 18):*

- [x] **GIVEN** a stand-in creature immune to `bodily`, **WHEN** a hero's blow with jolt 100 and push 8 m/s lands on it, **THEN** the hit is reported as landed and immune with harm 0, "take harm" is not called, the creature is neither staggered nor pushed, and no whiff is announced.
- [x] **GIVEN** a stand-in creature that is open and immune to `bodily`, **WHEN** a blow that rolls quality, with jolt 100 and push 8 m/s, lands on it, **THEN** the hit is reported as landed and immune with harm 0, "take harm" is not called, and it is neither staggered nor pushed.

---

## Implementation Notes

- AC-52 is a Logic criterion in the GDD; it is run in `tests/unit/hits/hits_immune_test.gd` with fakes. AC-28 runs in the test place. `tests/support/fakes/recording_push_sink.gd` records pushes for both.

---

## Out of Scope

- Story 023: pushes that do happen.

---

## Files

- `src/gameplay/hits/hits.gd`, `src/gameplay/hits/push_sink.gd`
- `tests/support/fakes/recording_push_sink.gd`
- `tests/unit/hits/hits_immune_test.gd`, `tests/integration/hits/hits_immune_in_place_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/hits/hits_immune_in_place_test.gd` and `tests/unit/hits/hits_immune_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: `tests/integration/hits/hits_immune_in_place_test.gd` (2 tests), `tests/unit/hits/hits_immune_test.gd` (4 tests)

---

## Dependencies

- Depends on: `production/epics/hits/story-008-an-open-creature-takes-a-telling-blow.md`, `production/epics/hits/story-009-a-blow-staggers-by-formula-6.md`, `production/epics/hits/story-013-reach-in-the-world-height-sight-untouchable.md`
- Note: `PushSink` is declared by ADR-0010 Key Interfaces for Movement and Creature behaviour; if neither epic has made the base yet, this story adds it under `src/gameplay/hits/` as Hits is its only caller, and says so in its completion notes.
- Unlocks: none

## Completion Notes (2026-12-13, Complete)

- Seen failing first: `tests/unit/hits/hits_immune_test.gd` was written and run before any code. Both immune cases failed: `line 63: reported immune`, `line 64: expected 0, got 15`, `line 66: no quality for a blow that does nothing expected 0, got 3`, `line 67: not staggered`, `line 69: take harm is not called expected 0, got 1`, `line 70: no staggered announced expected 0, got 1`, `line 75: no quality roll and no harm roll expected 0, got 1`, `line 76: its health is untouched expected 100, got 85`, `line 80: it does not jolt (rule 18) expected 0, got 150`. `tests/integration/hits/hits_immune_in_place_test.gd` (AC-28) was written after the code, so it was seen failing by switching the immunity question off: `line 89: reported immune`, `line 90: expected 0, got 10`, `line 94: take harm is not called expected 0, got 1`, `line 95: not staggered expected 0, got 1`.
- The push parts ("not pushed": no `PushSink.push` call, `pushed` false) cannot fail yet: Hits makes no push until story 023. They stand as guards for when it does.
- Broken on purpose after green, each caught, then restored:
  - immunity not asked: as above, both files;
  - the stagger guard for a hit for nothing removed: integration `line 92`, `line 95: not staggered expected 0, got 1`; unit `line 67`, `line 70`, `line 81`.
- Built (`hits.gd`): `_work_out` asks `HarmReceivers.is_immune_to_harm(receiver, kind_id)` first for every receiver. An immune one gets `HitResult.immune`, quality NONE and harm 0, and nothing more is asked or drawn (no open, no lean, no quality roll, no harm roll). `_apply` calls no "take harm" for harm 0 (as before) and never staggers a hit of quality NONE (immune, or rule 27's touched for 0). `jolt_worked` stays 0 in the account. It is announced in `strike_resolved` and answered `touched = true`, so it is not a whiff.
- `PushSink` (`src/gameplay/hits/push_sink.gd`) and `RecordingPushSink` already existed; neither changed.
- No new knob and no new `src/` class. Nothing in `src/app/` changed.
- Lead ruling needed:
  1. **Immunity is asked before open.** An immune creature's open mark is not read and `HitAccount.was_open` stays false: with no quality rolled, open changes nothing (rule 16 does not undo immunity). The account could record the mark instead, at one `OpenSource` question per immune hit.
  2. **Heroes are asked too.** The router answers for heroes ("immune to no kind"), so a blow on a hero costs one more receiver call; there is no special case for heroes.

## Lead rulings (2026-12-14)

1. **Immunity is asked before open.** An immune receiver takes nothing, so whether it was open cannot matter; `was_open` stays false in its account. Accepted.
2. **Heroes are asked too.** One receiver call per hit on a hero is far inside the frame's budget, and it keeps one path for every receiver. Accepted.
3. **The "not pushed" checks** stand as guards until story 023 makes pushes.
