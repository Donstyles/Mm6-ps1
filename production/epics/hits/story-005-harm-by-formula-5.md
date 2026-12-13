# Story 005: Formula 5 works out the harm of one hit, from roll to rounding, at its edges too

> **Epic**: Hits, damage and defence
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rule 17 in six steps: roll the harm, add might if the strike uses it, multiply by quality, take off armour (if the kind is one armour meets) but never below the `armour_leak` share, apply the ward, round once, halves upward. Rule 19: a blow that lands always hurts at least 1 outside immunity. The result is never above `harm_cap`.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rules 17, 18, 19; formula 5; AC-25, AC-26)
**Requirement**: `TR-hits-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts
**ADR Decision Summary**: Decision 5: `HitsRules.harm` is formula 5, one `next_int(low, high)`, one rounding; the draw is the third of a hit's draws (hero pick, quality, harm). Decision 7: `armour_meets` comes from the kind's row.
**ADR Version**: ADR-0018 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none; pure arithmetic. Round halves upward explicitly; do not rely on `roundi` for negative values.

**Control Manifest Rules (Core, play module contracts)**:
- Required: the caller owns `out` records; the callee clears before filling. (ADR-0018 D2, G4)

---

## Acceptance Criteria

*From Hits AC-25 (rule 17, formula 5) and AC-26 (formula 5 at its edges):*

- [x] **GIVEN** a striker with `might` 4, a strike of 14 to 22 that uses might, and a receiver with `armour` 2, **WHEN** the harm roll is 17 and the blow solid, **THEN** the harm is 19. **GIVEN** `might` 0, a strike of 4 to 7, `armour` 6, a roll of 5 and a glancing blow, **THEN** the harm is 1. **GIVEN** a strike of 18 to 26, `armour` 0, a roll of 22 and a telling blow, **THEN** the harm is 33. **GIVEN** an added kind that armour does not meet, a roll of 10, solid, and a ward of -50 against it, **THEN** the harm is 15.
- [x] **GIVEN** a roll of 0, `might` -20, glancing, `armour` 200 and a ward of 90, **THEN** the harm is 1. **GIVEN** a roll of 999, `might` 200, telling, no armour and a ward of -100, **THEN** the harm is 999. **GIVEN** a blow of 8 after quality, **THEN** against `armour` 5 the harm is 3, against 6 it is 2, and against 10 it is 2.

---

## Implementation Notes

- `HitsRules.harm(...)` writes each step into the caller's account record (story 010 reads them: the roll, might, multiplier, armour and whether the leak applied, ward, harm).
- Ward is held within `ward_min` and `ward_max`. Whether the hit is "turned" (`turned_share`, rule 26) is worked out here as a flag; story 019 proves it is told.

---

## Out of Scope

- Story 016: immunity (harm 0, no roll applied). Story 010: the account record's full contents.

---

## Files

- `src/gameplay/hits/hits_rules.gd`
- `tests/unit/hits/hits_harm_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/hits/hits_harm_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created, 17 tests passing (`bash tests/run.sh tests/unit/hits`, exit 0)

---

## Dependencies

- Depends on: `production/epics/hits/story-004-quality-by-formulas-3-and-4.md`
- Unlocks: `production/epics/hits/story-007-every-hit-worked-out-then-applied.md`

## Completion Notes (2026-12-13, Complete)

- Seen failing first: `SCRIPT ERROR: Parse Error: Static function "harm()" not found in base "HitsRules".` (`hits_harm_test.gd:30`) and `Static function "quality_mult()" not found in base "HitsRules".` (lines 124 to 126). Once built all 17 passed, so the code was broken on purpose and restored: rounding twice gave `line 94: expected 9, got 10`; the ward not held gave `line 99: expected 10, got 1` and `line 100: held at ward_max expected 90, got 150`; the leak dropped gave `line 74: expected 2, got 1`; the raw floor of 1 dropped first passed (the final hold to 1 hides it), so the test was strengthened to read it through armour: `line 84: raw is never below 1 expected 0.75 within 0.0001, got -12.75`. Restored, 17 of 17 pass.
- Built in `hits_rules.gd`, pure: `harm(blow: Strike, kind: HarmKind, might: int, quality_value: HitResult.Quality, armour: int, ward: int, tuning: HitsTuning, chance: ChanceSource, account: HitAccount, result: HitResult) -> int` (formula 5: one `next_int(harm_low, harm_high)`, might if `uses_might`, raw never below 1, quality multiplier, armour only when `kind.armour_meets` and not `ignores_armour`, never below `armour_leak`, ward held to `ward_min`..`ward_max` and 0 when `ignores_wards`, one rounding, held to 1..`HARM_CAP`). Also `quality_mult(quality, tuning) -> float` (formula 6 will reuse it), `ward_stat_of(kind_id) -> StringName` (`WARD_STAT_PATTERN` `ward_%s`, rule 18) and `round_half_up(value) -> int` (`floori(value + 0.5)`, not `roundi`).
- Writes into the caller's `HitAccount`: `harm_low`, `harm_high`, `harm_rolled`, `might_added`, `quality_mult`, `armour_taken`, `leak_applied`, `ward_stat`, `ward_pct`, `harm_worked`; into the caller's `HitResult`: `harm_worked` and `turned` (rule 26: armour took `turned_share` or more of the blow after quality; AC-41's 10 against armour 5 and 4 is pinned here, story 019 proves it is told). Each of those fields is cleared before it is filled (ADR-0018 G4). Every number is a `HitsTuning` knob or the `HARM_CAP` constant; no schema change.
- Proven: AC-25 (19, 1, 33, 15) and AC-26 (1, 999, and 8 against armour 5, 6, 10 giving 3, 2, 2) in full, plus halves upward and one rounding, ward held at both edges, ignores armour and ignores wards, the knobs read, each account step, the leak shown, turned, and a strike of high harm 0 (0, nothing drawn, no floor of 1; lead ruling 1).
- Files new: `tests/unit/hits/hits_harm_test.gd` (+ `.uid`). Changed: `src/gameplay/hits/hits_rules.gd`.
- Lead ruling needed: (1) ADR-0018 names `HitsRules.harm` but gives no signature; the one above is proposed. (2) `leak_applied` is true only when the leak is strictly above `struck - armour` (a tie, 8 against armour 6, reads false; the harm is the same). (3) `ward_stat` is `&""` when the strike ignores wards (no stat read). (4) "Turned" is measured against the blow after quality (`struck`), which AC-41's numbers fit. (5) See story 006: with the real `SeededChance`, a strike of fixed harm (low equal to high, such as the default 10 to 10) asks `next_int(10, 10)`, which does not move the stream (Godot's `randi_range` returns early when the bounds are equal).

### Lead rulings (2026-12-13)

1. `leak_applied` is false on a tie (the leak equal to `struck - armour`): accepted.
2. `ward_stat` is `&""` when the strike ignores wards: accepted.
3. "Turned" is measured against the blow after quality: accepted.
4. `next_int(low, low)` on the real stream now takes one draw (the lead's fix, ADR-0005 third amendment); story 006's `hits_pick_hero_test.gd` proves a formula-5 strike of fixed harm moves the stream.

