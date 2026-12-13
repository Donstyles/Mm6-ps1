# Story 029: A frame's strikes resolve in issue order, a striker killed earlier in the frame still strikes, and a receiver killed earlier is touched for 0

> **Epic**: Hits, damage and defence
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-14

## Context

Rules 2 and 27 with Creature behaviour and the roster: a frame's strikes resolve in issue order against that frame's bodies; two that put each other down both land; a striker that died in an earlier frame is refused, one killed earlier in the same frame still strikes. A receiver that went down earlier in the frame is still touched, for 0, so a strike is not a whiff (ruling R72); from the next frame it is not touched.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rules 2, 27; AC-42, AC-56)
**Requirement**: `TR-hits-017`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0018 Decision 4: Hits keeps the bearers whose `HarmTaken.went_down` it saw this frame, in order, with the `frame_index`; one that cannot be harmed and is in that list is touched for 0, one that is not is not touched; no receiver keeps a per-frame flag. Decision 5: `strike_fault` refuses a striker that went down in an earlier frame.
**ADR Version**: ADR-0018 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `frame_index` from `ClockView`.

**Control Manifest Rules (Feature, Hits)**:
- Required: harm reaches a bearer only through the `HarmReceivers` router. (ADR-0018 D4)

---

## Acceptance Criteria

*From Hits AC-42 (rule 27) and AC-56 (rules 2 and 27, with Creature behaviour; ruling R72):*

- [x] **GIVEN** a hero and a stand-in creature that each issue, in the same frame, a strike that will put the other down, **THEN** both go down. **GIVEN** a creature that died in the frame before, **WHEN** it issues a strike, **THEN** it is refused. **GIVEN** a stand-in creature killed by a hero's release earlier in a frame, **WHEN** it issues a strike later in that same frame, **THEN** the strike is accepted and resolves.
- [x] **GIVEN** a stand-in creature with 10 health and two reach strikes that do not roll quality, each of harm 20 to 20, both touching it and both issued in frame F, **WHEN** they resolve in order, **THEN** the first kills it, and the second touches it and takes nothing: its answer lists that creature as a hit with harm taken 0, "take harm" is not called for it, it is neither staggered nor pushed, the answer is not "touched nothing", and no whiff is announced. **GIVEN** the same reach issued in frame F + 1, **THEN** it touches nothing and a whiff is announced.

---

## Implementation Notes

- The roster's real creature receiver (alive, dies, `creature_died`) and Creature behaviour issuing in W2 after Hero actions' W1 release.

---

## Out of Scope

- Story 015: the last-Down shot on the party.

---

## Files

- `src/gameplay/hits/hits.gd`, `src/gameplay/hits/hits_store.gd`
- `tests/integration/hits/hits_same_frame_order_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/hits/hits_same_frame_order_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: `tests/integration/hits/hits_same_frame_order_test.gd` (7 tests)

---

## Dependencies

- Depends on: `production/epics/hits/story-013-reach-in-the-world-height-sight-untouchable.md`, `production/epics/hits/story-019-harm-reaches-heroes-through-change-health.md`
- Other epics: creature-roster (`production/epics/creature-roster/EPIC.md`, no stories yet): `creature_receivers()`; creature-behaviour (no stories yet): a creature that issues strikes; hero-actions (`production/epics/hero-actions/EPIC.md`, no stories yet): a hero's release. Cannot be built until they exist.
- Unlocks: `production/epics/hits/story-030-a-creatures-fall-is-a-direct-strike.md`, `production/epics/hits/story-036-five-qualities-of-blow-are-told-apart.md`

---

## Completion Notes

**Completed**: 2026-12-14

- Built in `src/gameplay/hits/hits.gd` and `hits_store.gd`: the went-down list is widened from hero slots to every bearer (`HitsStore.went_down: Array[BearerId]`, `went_down_frame`; was `heroes_down`, `heroes_down_frame`), per ADR-0018 Decision 4 and story 015's ruling 3. Within one strike its heroes stay in slot order, so rule 14's last-Down shot reads the same slot (`_last_down_now` passes the list's hero slots to `HitsRules.last_down`).
- `_touchable(bearer)`: a hero or creature is touched if it is not untouchable and either can be harmed now or is in this frame's went-down list. Used by `_may_touch` (reach, burst), `_gather_direct` and `_shot_may_harm`, so the rule holds for every shape. A receiver in the list that cannot be harmed is worked out `for_nothing` (quality NONE, harm 0, no "take harm", no stagger, no push, still a hit, so not a whiff; it keeps its place under `most_receivers`). The list is read before `can_be_harmed` is asked, so receivers not in it cost no extra call.
- `_striker_down_earlier(blow)` feeds `HitsRules.strike_fault`'s existing `striker_down_earlier` argument (ADR-0018 Decision 5): a hero or creature striker that cannot be harmed and is not in this frame's list is refused with `striker_down`, one fault, no answer. It is asked only while the world is Running. A world strike (no striker) is never refused for it.
- Test: `tests/integration/hits/hits_same_frame_order_test.gd` (7 tests). It uses a real `FrameLoop`: hero releases in `w1_heroes`, stand-in creature strikes in `w2_creatures`, shots in `w4_shots`. Cases: AC-42's mutual put-down, a creature killed in W1 still lands its W2 reach on the party, a creature dead since the frame before is refused, the same for a Down hero, AC-56's two reaches in F, AC-56's reach in F + 1, and a shot that meets a creature killed earlier in the same frame (it stops there and touches it for 0).
- Test support: `HitsRig.stand_striker(blow)` (with `STRIKER_HEALTH`) gives a striker with no health set a living health and returns the blow. Five older unit suites struck with strikers that `RecordingReceivers` reported as dead (unset health is 0). Those suites now wrap every `rig.hits.strike(x)` in `rig.stand_striker(x)`: `hits_account_test.gd` (13 sites), `hits_apply_test.gd` (19), `hits_burst_test.gd` (7), `hits_open_test.gd` (4) and `hits_stagger_test.gd` (11). With the striker check in place and before this change, 32 unit tests failed, for example `hits_stagger_test.gd line 149: no fault: ["strike refused (striker_down) ..."]`. No assertion was changed.
- Seen failing before the code (4 of 7). `test_ac42_a_creature_that_died_in_the_frame_before_is_refused`: `line 200: a refused strike is not answered expected 0, got 1`, `line 201: nobody is harmed expected 1, got 2`, `line 203: one fault expected 1, got 0`. `test_ac42_a_hero_down_since_the_frame_before_is_refused_too`: `line 217 ... expected 0, got 1`, `line 218: the creature is not harmed expected 10, got 0`, `line 220: one fault expected 1, got 0`. `test_ac56_..._touched_for_0_by_the_next_reach`: `line 239: the second is not "touched nothing"`, `line 240: the second lists the creature as a hit expected 1, got 0`, `line 249: no whiff is announced expected 0, got 1`, `line 252: both strikes resolved expected 2, got 1`. `test_ac56_a_shot_meeting_...`: `line 285: the shot met something in this frame's W4 expected 1, got 0`.
- The other 3 already passed before the code (the mutual put-down, the W2 reach after a W1 kill and the F + 1 whiff), because no striker was refused and a dead creature was never touched. Breaks B3 and B5 below prove the first two, and B6 proves the third.
- Deliberate breaks, each caught, then restored. `hits.gd` was compared byte for byte with its copy.
  - B1, `_touchable` ignores the list: lines 239, 240, 249, 252 and 285.
  - B2, never `for_nothing`: `line 234: "take harm" is called once ... expected 1, got 2`, plus lines 244 to 247 and 250, 251 and 291.
  - B3, the striker check ignores the list: `line 183: its strike in W2 is accepted and answered expected 1, got 0`, `line 158: the hero went down expected 0, got 5`, and lines 161, 164 and 188.
  - B4, the striker is never refused: lines 200, 201, 203, 217, 218 and 220.
  - B5, the list keeps heroes only: the B1 lines and the B3 lines.
  - B6, the list is never reset by frame: lines 200 to 203, 217 to 220, and `line 264: in F + 1 it touches nothing`, lines 265 and 266.
- Gates, each exit 0: `tests/unit/hits` 184/184, `tests/integration/hits` 110/110, `tests/unit` 1328/1328, `tests/integration` 539/539, `selfcheck.sh` ok, `spine_check.sh .` ok.
- Lead ruling needed:
  1. **Real Creature behaviour, roster and Hero actions are not built.** The test drives a real `FrameLoop`, with strikes issued from `w1_heroes` and `w2_creatures`, and with `RecordingReceivers` as the roster's receiver (a creature is dead at health 0). The creature-behaviour and roster epics should re-run this file against the real `creature_receivers()` and the real W2 issuer.
  2. **The party's heroes are not touched for 0 through rule 14.** A blow on the party picks only Standing heroes, so a hero who went Down earlier in the frame is not added as a 0 hit. Rule 14's last-Down shot is still the party's one exception. A direct strike that names that hero, or a shot or reach that meets a creature, is touched for 0 per ADR-0018 Decision 4. Please confirm that rule 14's "the party is not touched at all" overrides rule 27 for the party's body.
  3. **The striker check costs one `can_be_harmed` call per strike that has a striker.** The call is asked only while the world is Running. The older suites needed living strikers (`HitsRig.stand_striker`). Hero actions' and Creature behaviour's adapters should never issue for a striker that is dead or Down; if they do, it is refused with `striker_down`.
  4. **A shot's striker is not checked when the shot lands**, only when it is handed to `strike()` (ADR-0010 Decision 11: a shot resolves whether its striker stands or not).

## Lead rulings (2026-12-14)

1. **Real receivers and issuers** (Creature behaviour, the roster, Hero actions) re-run `hits_same_frame_order_test.gd` when they are built.
2. **Confirmed: rule 14 governs the party's body.** "If no hero is Standing the party is not touched at all"; rule 27's "touched, takes nothing" applies to the party only for a direct strike naming the hero and for rule 8's last-Down shot (GDD rule 14, last paragraph).
3. **The striker check** costs one `can_be_harmed` call per strike with a striker. Accepted; real issuers never issue for a dead or Down striker, and the fault catches one that does.
4. **A shot's striker is checked when the shot is handed in,** not when it lands: a shot flies on if its striker goes down (story 012). Accepted.
