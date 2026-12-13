# Story 006: A blow on one hero goes to a covering hero first, and one number is drawn whenever any hero can be chosen

> **Epic**: Hits, damage and defence
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rule 14 and formula 2: a blow that falls on `one` goes to a covering Standing hero if any, else to any Standing hero, each as likely. Ruling R99 point 14: one number is drawn for the choice whenever at least one hero can be chosen, one candidate included, and none when none can, so the stream's position never depends on how many heroes stand. A blow on `all` ignores cover.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rule 14; formula 2; AC-21, AC-60)
**Requirement**: `TR-hits-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts; ADR-0005: State and dependency injection
**ADR Decision Summary**: ADR-0018 Decision 5: `HitsRules.pick_hero(standing, covering, chance) -> int`, cover first, one `next_int(0, n - 1)` over the `n` candidates whenever `n` is at least 1, also when `n` is 1; `-1` and no draw when none; pinned by `hits_pick_hero_test.gd`. Decision 6: `CoverSource.covering(out)` gives the covering slots in slot order; Hits keeps only the Standing ones. ADR-0005 Decision 7: the `hits` stream.
**ADR Version**: ADR-0018 2026-12-13; ADR-0005 2026-12-12
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `Array[int]` typed parameters through a static function (ADR-0018 P1).

**Control Manifest Rules (Feature, Hits)**:
- Required: `pick_hero` draws even when one candidate. (ADR-0018 D5)

---

## Acceptance Criteria

*From Hits AC-21 (rule 14) and AC-60 (rule 14, formula 2; ruling R99):*

- [x] **GIVEN** Aldith marked as covering, **WHEN** 100 blows fall on `one` from any side, **THEN** all fall on Aldith. **WHEN** she is Down, **THEN** the blows fall on the other three. **GIVEN** Aldith and Corm both covering, **THEN** every blow falls on one of those two. **WHEN** a blow falls on `all`, **THEN** cover changes nothing.
- [x] **GIVEN** the source of chance started at a fixed number and only Corm Standing, **WHEN** a blow that falls on `one` lands on the party, **THEN** Corm takes it **AND** the source has moved on by exactly one number for the choice, before any roll for quality or harm. **GIVEN** no hero Standing, **WHEN** the same blow lands, **THEN** the party is not touched **AND** the source has not moved on.

---

## Implementation Notes

- The test file name is fixed by ADR-0018 Decision 5: `tests/unit/hits/hits_pick_hero_test.gd`.
- A `FakeCoverSource` in `tests/support/fakes/` (ADR-0018 G11: every base a play module holds has a fake). The `all` case is a selection rule in the resolver; at this story it is proven on the rule that returns the slots a blow falls on.
- `last_down` (the last-Down shot) is story 015's.

---

## Out of Scope

- Story 022: the spread over thousands of blows in a running fight. Story 007: the harm order on `all`.

---

## Files

- `src/gameplay/hits/hits_rules.gd`, `src/gameplay/hits/cover_source.gd`
- `tests/support/fakes/fake_cover_source.gd`
- `tests/unit/hits/hits_pick_hero_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/hits/hits_pick_hero_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created, 13 tests passing (`bash tests/run.sh tests/unit/hits`, exit 0)

---

## Dependencies

- Depends on: `production/epics/hits/story-002-a-strike-outside-its-limits-is-refused.md`; `ChanceSource` (`src/core/chance/`, present)
- Unlocks: `production/epics/hits/story-007-every-hit-worked-out-then-applied.md`, `production/epics/hits/story-022-blows-spread-across-standing-heroes.md`

## Completion Notes (2026-12-13, Complete)

- Seen failing first: `SCRIPT ERROR: Parse Error: Could not find type "CoverSource" in the current scope.`, `Static function "pick_hero()" not found in base "HitsRules".`, `Could not find type "FixedCover" in the current scope.` Once built the first 11 passed, so the code was broken on purpose and restored: no draw for one candidate gave `line 46: one number a blow expected 100, got 0`, `line 128: expected 1, got 0`, `line 109: exactly one number for the choice, also with one candidate expected 1, got 0`, `line 114: quality took the second number expected 50, got 0`; a Down hero's cover counted gave `line 136: the source has not moved on expected 0, got 1` and `line 165: a Down hero's cover counts for nothing expected 0.5, got 0.0`. Restored, 11 of 11 pass.
- Built: `src/gameplay/hits/cover_source.gd` (`@abstract class_name CoverSource`, `covering(out: Array[int])`, ADR-0018 Key Interfaces). In `hits_rules.gd`, pure: `pick_hero(standing, covering, chance) -> int` (the ADR's signature: covering slots that are Standing first, else every Standing slot; one `next_int(0, n - 1)` whenever `n` is at least 1, also when 1; -1 and no draw when none; allocates nothing); `hero_chance(slot, standing, covering) -> float` (formula 2, for the account's `hero_odds`); `heroes_struck(falls_on, standing, covering, chance, out)` (rule 14's selection: `ONE` through `pick_hero`, `ALL` every Standing slot in order, cover ignored, no draw; the rule the story names for the `all` case).
- Proven: AC-21 in full (100 blows on covering Aldith; Aldith Down, the other three; Aldith and Corm covering; `all` ignores cover). AC-60 at the rule: only Corm Standing, Corm takes it and exactly one number is asked for, before quality's and harm's (the second and third numbers land in `quality_roll` and `harm_rolled`); none Standing, -1, the party untouched, nothing drawn.
- Deviation: the fake is `FixedCover` in `tests/support/fakes/fixed_cover.gd`, the name ADR-0005 Decision 3's table and ADR-0018 Guideline 11 give, not the story's `FakeCoverSource` / `fake_cover_source.gd`. It counts `asks`.
- Files new: `src/gameplay/hits/cover_source.gd`, `tests/support/fakes/fixed_cover.gd`, `tests/unit/hits/hits_pick_hero_test.gd` (each + `.uid`). Changed: `src/gameplay/hits/hits_rules.gd`.
- **AC-60 on the real stream (found at the build, fixed by the lead):** with the real stream the source does not move on for one candidate. `SeededChance.next_int(lo, hi)` is `RandomNumberGenerator.randi_range(lo, hi)` (ADR-0005 Decision 7, P6), and on 4.7.2 `randi_range(0, 0)` returns without moving the state (probed: `seed = 7`, `state` the same before and after). So `pick_hero`'s `next_int(0, 0)` draws nothing in the game and the stream's position does depend on how many heroes stand, which is what ruling R99 point 14 forbids. `FixedChance` counts the call, so the tests cannot see it. The fix is in `src/core/chance/seeded_chance.gd` (outside this story; ADR-0005 pins `randi_range`): for example, when `lo == hi` call `_rng.randi()` once and return `lo`, with a test in `tests/unit/chance/`. The same holds for a fixed-harm strike's `next_int(low, low)` in formula 5. The lead made that fix (commit `fix: next_int(lo, lo) still takes one draw from its stream`; ADR-0005 third amendment 2026-12-13). Two seeded-stream tests were then added: one Standing hero against two from the same seed leaves the stream at the same place (and none Standing leaves it untouched), and a formula-5 strike of 10 to 10 moves it as far as one of 10 to 20. With the fix taken out of the working tree for the run they failed: `line 190: the same place after one candidate as after two expected 22, got 4` and `line 210: low equal to high still moves the stream by one expected 22, got 4`; with it back, 13 of 13 pass. `seeded_chance.gd` was restored unchanged.
- `last_down` is story 015's, as the story says.

### Lead rulings (2026-12-13)

1. AC-60: `SeededChance.next_int(lo, lo)` takes one draw (`randi()` once, returns `lo`); fixed by the lead in `src/core/chance/seeded_chance.gd`, ADR-0005 third amendment 2026-12-13. AC-60 is proven on the real stream here.
2. The fake is `FixedCover` (`tests/support/fakes/fixed_cover.gd`): the ADR's name wins over the story's `FakeCoverSource`.

