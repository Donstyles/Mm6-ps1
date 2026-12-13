# Story 018: One scripted fight gives the same hits and harm at 30, 60 and 144 steps a second

> **Epic**: Hits, damage and defence
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rule 27: with supplied rolls and positions given by world time, the result of a fight does not depend on the step rate. This is the epic's guard against the engine's HIGH knowledge risk (EPIC Risks).

**GDD**: `design/gdd/hits-damage-and-defence.md` (rule 27; AC-43)
**Requirement**: `TR-hits-022`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks; ADR-0005: State and dependency injection; ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: ADR-0004: the same phases every frame, the world step read once. ADR-0005 Decision 7: supplied chance. ADR-0010 Decision 10: a shot's step is one ray and one `bodies_along` per frame. ADR-0018 Decision 5: draw order per hit is fixed (hero pick, quality, harm), so supplied rolls reproduce a fight.
**ADR Version**: ADR-0004 2026-12-12; ADR-0005 2026-12-12; ADR-0010 2026-12-13
**ADR status check**: Accepted, all. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `ManualClockSource` at 1/30, 1/60 and 1/144 s.

**Control Manifest Rules (Test Rules)**:
- Tests are deterministic: no machine time, no unseeded chance. (ADR-0004 D10; ADR-0005 D7)

---

## Acceptance Criteria

*From Hits AC-43 (rule 27):*

- [x] **GIVEN** one scripted fight with supplied rolls and scripted movement (positions given by time on the world clock, not by step), **WHEN** it is run with the world clock stepping 30, 60 and 144 times a second, **THEN** the three lists of hits and harm are identical.

---

## Implementation Notes

- The fight mixes reaches, a burst, shots and a stagger, so every timed rule is exercised. Strikes are issued at world times that fall on a step at all three rates, or the script states which step each lands in.
- Compare `HitAccount` lists field by field, not their text.

---

## Out of Scope

- Story 034: the cost of the busiest frame.

---

## Files

- `tests/integration/hits/hits_step_rate_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/hits/hits_step_rate_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/hits/story-010-chance-and-the-account-of-a-blow.md`, `production/epics/hits/story-015-shots-fly-and-meet-what-is-in-their-path.md`, `production/epics/hits/story-017-a-stopped-world-holds-shots-and-stagger-rest.md`
- Unlocks: none

---

## Completion Notes (2026-12-13)

**Built**
- `tests/integration/hits/hits_step_rate_test.gd`: no game code; story 017's world-clock stagger rest and stories 012/015's shots worked from their start give the result. For each of 30, 60 and 144 steps a second, a fresh `HitsTestPlace`, `HitsRig` and real `FrameLoop` over a `ManualClockSource` runs one scripted fight for 3.5 world seconds. Bodies are set at the start of `w1_heroes` from the frame's world time (the wolf walks south at 2 m/s and stops at 1.5 m; the pup walks east at 0.2 m/s). Every strike is issued in the frame whose step ends at its scripted time, a multiple of 1/6 s:
  - 0.5 s: a reach whiff.
  - 1.0 s: a reach hit that staggers, plus a shot at the walking pup.
  - 2.0 s: a burst that finds the wolf resting.
  - 2.5 s: the wolf's shot at the party (hero pick drawn).
  - 3.0 s: a burst that staggers.
  The rolls are supplied, 11 draws in hit order.
- Two tests. The first checks that the 60 Hz fight goes as scripted: answers `[false, true x5]`, receivers wolf, pup, wolf, hero, wolf, and staggered `[true, true, false, true, true]`. The second compares every script field of every kept `HitAccount` (bearers by `describe()`) at 60 and 144 Hz against 30 Hz, field by field, plus the answers' `touched` list and no fault.

**Seen failing:** both tests passed at first run, because the behaviour came with stories 015 and 017. They were proven by the breaks below; break 1 is the code as it stood before story 017.

**Deliberate breaks, each caught, then restored** (byte-compared afterwards):
1. No stagger rest (story 016's `NEVER_STAGGERED`, the pre-017 code): `test_ac43_the_fight_at_60_steps_a_second_goes_as_scripted` line 217: `expected [true, true, false, true, true], got [true, true, true, true, true]`.
2. Stagger time counted in frames (`frame_index() / 60.0`): the three-rate test, line 238: `60 Hz, hit 4, field staggered expected false, got true`, `144 Hz, hit 2, field staggered expected false, got true`, `144 Hz, hit 4 ...`.
3. A shot moved a fixed 1/60 s each frame: line 238: `60 Hz, hit 1, field receiver expected "creature 1", got "creature 2"` and more. At 30 Hz the pup's shot lands after the 2.0 s burst, so the hit order and draws change.
4. A shot's age kept short on long steps: the same lines as break 3.

**Runs** (all exit 0): see story 017's list; `tests/integration/hits` 36 passed, these 2 included.

**Lead ruling needed:**
1. **Where the script moves bodies:** at the start of `w1_heroes`, before any strike in the frame, not in Creature behaviour's `w2_creatures` / `w4_bodies`. With movement in `w2`, a hero's reach in `w1` would see the previous frame's place, one step back, which differs by rate. Real creature movement will have the same one-step lag for hero strikes, so in play "the same fight at any rate" holds to within one step of movement. This test scripts positions as the AC says (by world time, not step).
2. **What "the lists of hits and harm" are:** the kept `HitAccount`s (rule 25), every field, plus each answer's `touched`. `BlowAccount`, whiff places and the frame a shot lands in are not compared; the landing frame is allowed to differ by rate (story 015 ruling 2).
3. **No direct strike in the fight:** direct strikes have no timed rule. The fight covers reach, burst, two shots (one on a moving target, one on the party with a hero pick) and the stagger rest, as the Implementation Notes list.
4. **The 30 Hz step limit:** 1/30 s is within Game flow's `max_world_step`. The test does not check that knob; if it were set below 1/30 s, Game flow would split a frame and the 30 Hz run would be another rate.

## Lead rulings (2026-12-14)

1. **Bodies move at the start of `w1_heroes`:** accepted. In play the result holds to within one step of movement, which is what the AC promises.
2. **"Hits and harm"** is the kept `HitAccount`s plus each answer's `touched`. Accepted.
3. **No direct strike** in the fight: accepted, a direct strike has no timed rule.
4. **The 30 Hz run's step** must be allowed by Game flow's `max_world_step`. The test asserts nothing about the knob today; if the knob ever drops below 1/30 s, this test is the one that must change with it.
