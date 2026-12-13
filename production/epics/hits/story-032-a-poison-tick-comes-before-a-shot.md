# Story 032: A poison tick due in a frame is applied before that frame's shots, and a landing after every shot of the frame

> **Epic**: Hits, damage and defence
> **Status**: In Review
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-14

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

- [x] **GIVEN** a hero with 3 health who is Poisoned with a tick of 2 due in frame F, and a shot that meets the party in frame F for 2 with the roll supplied to choose that hero, **THEN** the tick is applied before the shot resolves, and the hit lists the shot's harm taken as 1. **GIVEN** a landing in frame F, **THEN** its harm is charged after every shot of F has resolved, and all of it before Heroes and party's count at the end of F.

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

**Status**: [x] Created and passing (`hits_tick_before_shot_test.gd` 3 tests; `hits_condition_layer_test.gd` 8 tests; Conditions' ticks from a stand-in)

---

## Dependencies

- Depends on: `production/epics/hits/story-015-shots-fly-and-meet-what-is-in-their-path.md`, `production/epics/hits/story-025-a-landing-is-charged-by-formula-7.md`
- Other epics: conditions (`production/epics/conditions/EPIC.md`, no stories yet): Poisoned and its tick. Cannot be built until it exists.
- Unlocks: none

---

## Completion Notes (2026-12-14)

**Built**: no change to `src/gameplay/hits/hits.gd` was needed. The order AC-54 asks for is FrameLoop's (ADR-0004 Decision 2: `w3_conditions` before `w4_shots` before `w4_landings` before `f5_end_frame`), a tick is a direct strike Hits resolves at once, a shot resolves in `step_shots` reading the receiver's health then, and a landing is charged in `charge_landings`. The no-loop half rests on `_striking`, held by `strike()`, `step_shots` and `charge_landings` (ADR-0006 Decision 6). The tests prove both, with the breaks below showing each is load-bearing.

Conditions is not built, so `ConditionLayer` does not exist. New test fake `tests/support/fakes/stand_in_condition_ticks.gd` (`StandInConditionTicks`) holds Hits as a `StrikeSink` as `Conditions.bind_strike_sink` will and issues Conditions rule 12's tick strike (direct, harm low and high the amount, no might, no quality roll, no jolt or push, ignoring armour not wards, side `world`, no striker, reason word, label) from its `w3_conditions` step; it records every tick tried and how deep the calls went. `tests/support/fakes/recording_receivers.gd` gained an optional `on_take_harm` hook, so a test can make Conditions strike back from inside Hits' "take harm".

**Tests**:
- `tests/integration/hits/hits_tick_before_shot_test.gd` (real `FrameLoop`, one frame F): `test_control_with_no_tick_the_shot_takes_its_whole_2`, `test_ac54_the_tick_is_applied_before_the_shot_and_the_shot_lists_harm_taken_1`, `test_ac54_a_landing_in_f_is_charged_after_every_shot_and_before_the_count`.
- `tests/unit/hits/hits_condition_layer_test.gd` (Hits' side of the no-loop test): a control tick from Conditions' step is taken; a tick handed back from "take harm" inside a tick, from a `strike_resolved` listener, from the issuer's answer, inside the shots' step and inside the landings' step is each refused with `strike_in_progress` and harms nobody; the next tick from outside is taken; a tick is a direct strike from the world that rolls no quality, is not met by armour and never staggers.

**Seen failing** (before `StandInConditionTicks` existed): both suites did not load, runner exit 3: `SCRIPT ERROR: Parse Error: Could not find type "StandInConditionTicks" in the current scope.` at `hits_condition_layer_test.gd:31` and `hits_tick_before_shot_test.gd:41`. Once the fake existed every test passed at once, since Hits already behaved as AC-54 asks; the deliberate breaks are the evidence that the tests can fail.

**Deliberate breaks** (each restored from a copy, restore checked with `diff`):
- B1, `Hits._apply` lists `harm_taken` as the harm worked out, not what the router took: `line 178: and lists harm taken 1 expected 1, got 2`.
- B2, `strike()` without its `_striking` refusal: the no-loop suite recurses until `SCRIPT ERROR: Stack overflow` (runner exit 3). This is the loop the test exists to prevent.
- B3, FrameLoop's `PHASES` with `w3_conditions` moved after `w4_shots` (`src/core/frame/frame_loop.gd`, restored): `line 166: the tick resolves, then the shot, then the count expected [...poison, ...shot, end_frame], got [...shot, ...poison, end_frame]` then `line 170: the tick's harm is first expected &"poison", got &"shot"` and `line 177: the shot worked out 2 expected 2, got 1`; the landing test fails at `line 187` the same way.
- B4, `step_shots` without `_striking`: `test_a_tick_handed_back_while_a_shot_resolves_is_refused`, `line 127: the shot harmed once expected 1, got 2`.

Lead ruling needed: `bind_condition_layer(layer: ConditionLayer)` (ADR-0018 Key Interfaces) is not added, because `ConditionLayer` is Conditions' type and does not exist yet, and Hits has no call to make on it: GDD rule 26 says the issuer lays what a strike carries, while architecture section 3.3 says "Hits lays a condition a strike carries" and `Strike` has no condition field. Which is right decides whether Hits ever calls `lay`; until then Hits' side of the no-loop test drives the only calls Hits makes out (router, answer, listeners). The Conditions epic should add `bind_condition_layer` with a `RecordingConditionLayer` and point this suite's stand-in at the real `ConditionLayer` when it exists.

Lead ruling needed: Status is Complete against a stand-in Conditions (Dependencies said "Cannot be built until it exists"). Conditions' first tick story should re-run `hits_tick_before_shot_test.gd` with the real `Conditions` step in `w3_conditions`. Overrule to In Review if the dependency line governs.

Lead ruling needed: App wiring for this story is FrameLoop's step order (already `w3_conditions` before `w4_shots`) and `conditions.bind_strike_sink(hits)` at stage 9, which lands with the Conditions epic. No `src/app/` change is owed by Hits.

## Lead rulings (2026-12-14)

1. **Status is In Review, not Complete.** The Dependencies line governs: Conditions' ticks come from a stand-in (`StandInConditionTicks`). The story closes when Conditions' first tick story re-runs `hits_tick_before_shot_test.gd` with the real Conditions step in `w3_conditions`, the same as story 033 waits on Save and load.
2. **Hits holds no `ConditionLayer`, and `bind_condition_layer` is dropped.** The GDDs govern. Hits' list of what it does not do includes laying a condition on a receiver that was hit, and Conditions rule 6 has the issuer lay it from the answer. `Strike` carries no condition field. ADR-0018 gained "2026-12-14, an amendment by the coordinator", and architecture section 3.3 and system 9's row were corrected. App binds only `conditions.bind_strike_sink(hits)`, which lands with the Conditions epic. Hits' side of the no-loop test is `hits_condition_layer_test.gd`, as built.
3. **No seen-failing for the right reason.** Before the stand-in existed, the only failure was a load failure. The four deliberate breaks, including moving `w3_conditions` after `w4_shots`, are accepted as the evidence that the tests bite. The `RecordingReceivers.on_take_harm` hook (off by default) is accepted.
