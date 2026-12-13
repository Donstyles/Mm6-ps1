# Story 022: Over thousands of blows on one hero, each Standing hero takes an even share, from in front or behind, and none falls on the Down

> **Epic**: Hits, damage and defence
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rules 4 and 14 with Heroes and party: the party is one body holding four receivers; a `one` blow goes to a Standing hero at even odds, whichever side it comes from (no formation). Down heroes are never chosen; with all four Down the party is not touched and the strike goes on to its other receivers.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rules 4, 14; formula 2; AC-18, AC-20)
**Requirement**: `TR-hits-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts; ADR-0005: State and dependency injection
**ADR Decision Summary**: ADR-0018 Decision 5: `pick_hero` over Standing slots, one draw whenever any can be chosen. ADR-0005 Decision 7: the seeded `hits` stream.
**ADR Version**: ADR-0018 2026-12-13; ADR-0005 2026-12-12
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none; the spread bounds are wide enough for a fixed seed.

**Control Manifest Rules (Feature, Hits)**:
- Required: chance draws run in order: hero pick, quality, harm. (ADR-0018 D5)

---

## Acceptance Criteria

*From Hits AC-18 (rule 14) and AC-20 (rule 14, formula 2):*

- [ ] **GIVEN** a stand-in creature 1 m from the party and the source of chance started at a fixed number, **WHEN** it lands 4,000 blows of harm 0 to 0 (so nobody is ever put Down) that fall on `one` from in front of the party and 4,000 from directly behind, **THEN** in each set every hero takes between 22% and 28% of the blows.
- [ ] **GIVEN** Aldith Down and the source of chance started at a fixed number, **WHEN** 3,000 blows of harm 0 to 0 (so nobody else is put Down) fall on `one`, **THEN** none falls on Aldith and each of the other three takes between 29% and 38%. **GIVEN** three heroes Down, **THEN** every blow falls on the fourth. **GIVEN** all four Down, **THEN** the party is not touched and the strike goes on to its other receivers.

---

## Implementation Notes

- A blow of harm 0 to 0 lands and counts toward the share, but calls no "change health" (as AC-27 in story 023 has it), so nobody is put Down. Count the shares from the answers' hit lists, not from health calls.

---

## Out of Scope

- Story 006: cover and the draw count.

---

## Files

- `tests/integration/hits/hits_party_spread_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/hits/hits_party_spread_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: `tests/integration/hits/hits_party_spread_test.gd` (5 tests)

---

## Dependencies

- Depends on: `production/epics/hits/story-006-which-hero-takes-a-blow.md`, `production/epics/hits/story-019-harm-reaches-heroes-through-change-health.md`
- Other epics: heroes-and-party (no stories yet).
- Unlocks: none

## Completion Notes (2026-12-13, Complete)

- No code changed. Rule 14's even pick over Standing slots (`HitsRules.pick_hero`, story 006) and the Down filter in `Hits._work_out_party` already held. The test passed on its first run, so it was proved by breaking the code on purpose and watching it fail, then restoring `hits.gd` and `hits_rules.gd` from copies (compared byte for byte afterwards).
- The shares seen with seed 22022: in front and behind alike, Aldith 25.05%, Corm 25.23%, Wenna 24.88%, Tobin 24.85% of 4,000; with Aldith Down, Corm 33.20%, Wenna 32.77%, Tobin 34.03% of 3,000. Front and behind give the same counts because the draws are the same and direction plays no part, which is the rule.
- Bounds and why they cannot flake: the GDD's bounds are asserted as written (22% to 28% of 4,000; 29% to 38% of 3,000). The seed is fixed, so every run draws the same numbers and gives the same counts. The bounds are also wide for any seed: one standard deviation of a share is 0.68 points at 4,000 and odds 1/4 (bounds 4.4 deviations each side) and 0.86 points at 3,000 and odds 1/3 (5.0 below, 5.4 above). The file runs its 17,000 strikes in about 1.6 s, engine start included.
- Seen failing (deliberate breaks, each caught, each restored):
  - **Down heroes chosen** (`_work_out_party` keeps every hero not untouchable): `line 106: Aldith Down: none falls on slot 0, Down expected 0, got 733`, `line 103: Aldith Down: slot 1 took 0.2570 expected at least 0.29`, `line 147: every blow on Wenna expected 3000, got 744`, `line 168: the party is not touched expected 1, got 2`, `line 170: no hero can be chosen: cover is not asked expected 0, got 1`.
  - **A biased pick** (`pick_hero` over `0..size` clamped, so the last slot comes twice as often): `line 104: in front: slot 3 took 0.3922 expected at most 0.28`, `line 103: in front: slot 1 took 0.1955 expected at least 0.22`, the same behind, and `line 104: Aldith Down: slot 3 took 0.4987 expected at most 0.38`.
  - **A formation** (a reach from behind falls only on slots 0 and 1): `line 104: behind: slot 0 took 0.4993 expected at most 0.28`, `line 103: behind: slot 2 took 0.0000 expected at least 0.22`; the front test still passed, which is why both sides are tested.
  - **A pick drawn when none can be chosen** (`pick_hero` draws before returning -1): `line 171: only the stand-in's quality roll: no pick is drawn (rule 14) expected 1, got 2`.
  - **`falls_on` ignored** (always `all`): `line 99: in front: every blow fell on one hero expected 0, got 4000`, and the same behind and with Aldith Down.
- The test: a real `SeededChance` refilled with a fixed seed, a real `MoverRegistry`, `FakeWorldQuery` on open ground. A stand-in 1 m north of the party (facing it) or 1 m south (facing it) lands reaches of harm 0 to 0 on `one`, each in its own frame; shares are counted from each answer's hit list. Harm 0 makes no "take harm" call, which is asserted. With all four Down, the world's direct strike naming the party and a stand-in (over `FixedChance`) touches the stand-in only, asks no cover and draws only the stand-in's quality roll.
- Lead ruling needed:
  1. **Real Heroes and party is not built.** Down is `RecordingReceivers` health 0 (ADR-0018 Decision 4: `can_be_harmed` false), as in story 021.
  2. **"Goes on to its other receivers" is shown with a direct strike** naming the party and a stand-in. A reach or burst whose nearest receiver is a party with no Standing hero still counts the party toward `most_receivers` (`_may_touch` answers true for the party's body), so with `most_receivers` 1 a creature behind it is not taken. Rule 14 says "the party is not touched at all", which may mean the party should not take a place in rule 13's count. If so, `_may_touch` should leave out a party with no Standing hero (outside the last-Down shot's frame); that is a code change for a later story and a GDD one-liner for rule 13.
  3. **Three Down** uses the same 3,000 blows as Aldith Down; the AC gives no count for it.
- Fix (2026-12-14), owed by lead ruling 2: `Hits._may_touch` now answers true for the party's body only while a hero is Standing (`_any_hero_standing`, which `_shot_may_harm` shares), so a reach or burst passes over a party with nobody Standing and may take the creature behind it in rule 13's count. Rule 8's last-Down shot keeps its exception in `_shot_may_harm` (`_any_hero_standing() or _last_down_now() >= 0`); a reach or burst never touches for 0, so `_may_touch` has no such case. Two tests added to `tests/integration/hits/hits_party_spread_test.gd` (now 7): the world's reach and the world's burst, `most_receivers` 1, all four heroes Down, the party in front, a stand-in 1 m behind it. Seen failing before the fix: `line 221: reach: the creature behind was touched`, `line 222: reach: one hit expected 1, got 0`, and the same two lines for the burst. Story 015's last-Down shot still passes (`hits_shots_in_place_test.gd`, `hits_direct_strike_test.gd`); breaking its exception (`_shot_may_harm` without `_last_down_now()`) is caught there: `line 276: the shot stopped at the party in that frame expected 1, got 0` and `line 216:` the same. The GDD one-liner for rule 13 ("a party with no Standing hero takes no place") is still owed to the designer.

## Lead rulings (2026-12-14)

1. **Down through `RecordingReceivers`:** as story 021's ruling 1.
2. **A party with no Standing hero takes no place in rule 13's count.** Rule 14 says "If no hero is Standing the party is not touched at all", so a reach or burst passes over it and may take the creature behind. The one exception is rule 8's last-Down shot, in the frame its last hero went Down. Today `_may_touch` answers true for that party; the fix is owed and is handed to the next Hits builder, with a test that fails first (`most_receivers` 1, a party with nobody Standing in front, a creature behind it: the creature is taken).
3. **Three Down over 3,000 blows:** accepted; the AC names no count for that case.
