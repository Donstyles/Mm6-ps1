# Story 017: While the world is Stopped shots do not move, strikes are refused, and the time does not count toward `stagger_rest`

> **Epic**: Hits, damage and defence
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rules 8, 21 and 27 with Game flow: shots fly on the world clock, so a Stopped level holds them where they are; a strike issued while Stopped is refused and reported; `stagger_rest` (1.5 s) is measured on the world clock, so Stopped time does not count.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rules 8, 21, 27; AC-14, AC-32)
**Requirement**: `TR-hits-017`, `TR-hits-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks; ADR-0018: The play modules' contracts
**ADR Decision Summary**: ADR-0004: one `FrameLoop._process`; Game flow alone writes the world clock in F1; a level in force of Stopped gives a world step of 0; a mode change accepted in frame N applies in F0 of N+1. ADR-0018 Decision 5: `strike_fault` refuses a strike while the world is not Running.
**ADR Version**: ADR-0004 2026-12-12; ADR-0018 2026-12-13
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: drive with `ManualClockSource`, `FrameLoop.setup(driven_by_engine = false)` and `run_frames` (Test Rules).

**Control Manifest Rules (Foundation, frame loop)**:
- Required: drive the loop with `ManualClockSource` in tests. (ADR-0004 D10)

---

## Acceptance Criteria

*From Hits AC-14 (rules 8 and 27, with Game flow) and AC-32 (rule 21, with Game flow):*

- [x] **GIVEN** a shot in flight, **WHEN** the level in force is Stopped for 2 s and then Running, **THEN** the shot has not moved during the 2 s and goes on afterwards. **WHEN** a strike is issued while Stopped, **THEN** it is refused and reported.
- [x] **GIVEN** a receiver staggered at time 0, **WHEN** a second blow that would stagger lands at 1.4 s, **THEN** it does its harm and does not stagger; at 1.6 s it does. **WHEN** the world is Stopped for 5 s in between, **THEN** those 5 s do not count.

---

## Implementation Notes

- Hits reads "is Running" through the `ClockView` it was handed (ADR-0005); no other time source (story 011).
- The last stagger time per receiver is kept in `hits_store.gd` as world-clock seconds.

---

## Out of Scope

- Story 018: step rates. Story 031: the rest after a wasted stagger.

---

## Files

- `src/gameplay/hits/hits.gd`, `src/gameplay/hits/hits_store.gd`
- `tests/integration/hits/hits_stopped_world_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/hits/hits_stopped_world_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/hits/story-009-a-blow-staggers-by-formula-6.md`, `production/epics/hits/story-012-shots-in-flight-keep-their-strike.md`; the frame-loop-and-modes epic's world clock and levels (`production/epics/frame-loop-and-modes/EPIC.md`, stories written)
- Unlocks: `production/epics/hits/story-018-the-same-fight-at-three-step-rates.md`, `production/epics/hits/story-031-a-wasted-stagger-still-rests.md`

---

## Completion Notes (2026-12-13)

**Built**
- `src/gameplay/hits/hits.gd`: `strike()` passes `_clocks.world_running()` to `HitsRules.strike_fault`, so a strike (a shot included) handed while the world is not Running is refused with `world_not_running`: one fault logged, nothing touched, nothing drawn, no announcement, no answer (the same as every other refusal). `_apply` reads the receiver's last stagger time from the store and writes the world time when a hit staggers; formula 6 compares on `ClockView.world_time()`, which does not move while the world step is 0.
- `src/gameplay/hits/hits_store.gd`: `last_staggered: Dictionary[Vector3i, float]`, world seconds per receiver keyed by kind, slot and creature number; emptied by `clear()`.
- Shots: `step_shots` already moved nothing at a world step of 0 (story 012/015); this story proves it in a running `FrameLoop`.
- `tests/support/factories/hits_rig.gd`: the rig now starts one Running frame in (`next_frame()` in `_init`). Without it every existing Hits test that struck on a fresh `ClockView` (whose `world_running` is false) was refused; all 174 unit and 34 earlier integration tests pass unchanged with it.
- `tests/integration/hits/hits_stopped_world_test.gd`: 8 tests over a real `FrameLoop` (`setup(..., false)`, `run_frames`) and `ManualClockSource`, Hits over `HitsTestPlace`.

**Seen failing first** (`bash tests/run.sh hits_stopped_world`, before the code change; 4 passed, 4 failed):
- `test_ac14_a_shot_loosed_while_stopped_is_refused_and_never_flies`: line 214 `reported: []`; line 215 `never taken into flight, never answered expected 0, got 1`; line 216 `expected 100, got 95`
- `test_ac14_a_strike_issued_while_stopped_is_refused_and_reported`: line 197 `reported: []`; line 198 `one fault expected 1, got 0`; line 199 `nothing touched expected 100, got 90`; line 200 `a refused strike is not answered expected 0, got 1`; line 201 `nothing announced expected 0, got 1`; line 202 `nothing drawn expected 0, got 2`
- `test_ac32_a_second_blow_before_stagger_rest_harms_and_does_not_stagger`: line 241 `1.4 s after: resting, not staggered expected 1, got 2`; line 244 `the hit says not staggered`
- `test_ac32_five_stopped_seconds_between_do_not_count`: line 266 `1.4 world seconds (6.4 on the interface clock): resting expected 1, got 2`; line 270 `expected 2, got 3`
- The four that passed at first run (the shot held while Stopped, a strike after the world runs again, a blow after the rest, the rest per receiver) were proven by the breaks below.

**Deliberate breaks, each caught, then restored** (the file compared byte for byte with its copy afterwards):
1. `step_shots` reads `interface_step()` in place of `world_step()`: `test_ac14_a_shot_does_not_move_while_stopped...` fails at lines 169, 171, 183 (the shot landed during the Stop, flew 0.2000 s of world time).
2. Stagger time from `interface_time()`: `test_ac32_five_stopped_seconds_between_do_not_count` fails at line 266.
3. One key for every receiver (`Vector3i.ZERO`): `test_ac32_the_rest_belongs_to_the_receiver_it_staggered` fails at line 282.
4. The last stagger never written: the 1.4 s and the five-Stopped-seconds tests fail (lines 241, 244, 266, 270).
5. `world_running` not passed to `strike_fault`: both refusal tests fail (lines 197 to 202, 214 to 216).

**Runs** (all exit 0): `tests/unit/hits` 174 passed; `tests/integration/hits` 36 passed; `tests/unit` 1273 passed; `tests/integration/app` 90 passed; `tests/support/selfcheck.sh` passed; `tools/ci/spine_check.sh .` passed.

**Lead ruling needed:**
1. **Stopped is driven by `ManualClockSource`, not a real Game flow mode.** As the story's Engine Notes say, the source writes Game flow's Stopped values (world step 0, level STOPPED, `world_running` false). No test pushes a real Stopped mode through `GameFlow`; Hits is not wired into App yet (no `Hits.new` in `src/`), so the end-to-end check belongs to the story that wires Hits into the frame.
2. **"Not Running" is read as `ClockView.world_running()`**, formula 2's Running *and the resume delay passed*. So a strike in the resume-delay frames after a Stop is refused too, although the level in force already reads Running. That matches ADR-0018 Decision 5's wording and stops a strike that lands while shots are still held. Please confirm.
3. **"Reported" is one fault in the log** (`strike refused (world_not_running) from <issuer>: <label>`), with no answer to the issuer, the same as every other refusal (story 002). If the issuer should hear a refusal, that is an ADR-0010 Decision 11 change.
4. **Stagger key:** `Vector3i(kind, slot, creature)` made in `Hits._stagger_key`. `MoverRegistry` has the same private key; a shared `BearerId.key()` would serve both (architecture section 13.5 owns `BearerId`).
5. **Entries are not pruned.** `last_staggered` holds one float per receiver ever staggered until `HitsStore.clear()`. That is bounded by the creatures of one visit if leaving an area clears the store. Story 033 (leaving spends shots) should clear it too, or the rest of a creature number would carry into the next place. The invariant reuses numbers only across visits.
6. **`HitsRig` starts one frame in** (frame index 1, world time 0). This is a test-support change every Hits test now relies on.

## Lead rulings (2026-12-14)

1. **Stopped driven by `ManualClockSource`:** accepted. The end-to-end check belongs to the story that wires Hits into App.
2. **"Not Running" is `world_running()`**, resume delay included. While the world does not move, nothing in it strikes; a strike in a resume-delay frame is refused like one while Stopped. Confirmed.
3. **"Reported"** is one logged fault and no answer, as every other refusal. No ADR-0010 change.
4. **The stagger key** `Vector3i(kind, slot, creature)` duplicates `MoverRegistry`'s private key. A shared `BearerId.key()` is owed as a small refactor before a third copy appears; not in this story.
5. **`last_staggered` is cleared by story 033** (leaving an area) through `HitsStore.clear()`, so no creature number's rest carries into the next place. Written here for 033.
6. **`HitsRig` starts one Running frame in.** Accepted as the rig's rule; a test of a fresh, not-yet-Running world makes its own clocks.
