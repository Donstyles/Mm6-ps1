# Story 002: `PartyFormulas`: the final value in whole steps (formula 1), edge (2), the two limit bases (3, 4), the health band (5) and the applied amount (6), each a pure static function pinned by its table

> **Epic**: Heroes and party
> **Status**: Complete (2026-12-14)
> **Layer**: Core (`src/party/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2 (formula 1 gives `party_walk_speed`'s final value); the rest serves Milestone 3
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

ADR-0018 Decision 1 puts each GDD formula in `src/party/party_formulas.gd` as a `static func` over plain values, tested by a table with the GDD's examples and boundaries, with no module, no tree and no fake. Formula 1 is worked in whole numbers: a stat of step 0.01 is held as hundredths, `(base + flat_total)` in steps is multiplied by `max(0, 100 + pct_total)` and divided by 100 with a half rounded up, so a true half step is never lost to float error.

**GDD**: `design/gdd/heroes-and-party.md`, Formulas 1 to 6 (examples and "At the boundaries" of each); AC-06 (the edge table), AC-13 (bands), AC-16 (the arithmetic half: 19, 1, 1, 19, 46).
**Requirement**: `TR-party-004` (edge), `TR-party-007` (bands, formula 5), `TR-party-010` (formula 1's arithmetic)
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts (Decision 1, the Formulas layer; Key Interfaces `PartyFormulas`; Validation 1)
**ADR Decision Summary**: One static function per formula, arguments plain values, result a value; knobs are arguments, never constants. `final_in_steps(base_steps, flat_steps, pct_total) -> int`, `edge(attribute_final, baseline, step) -> int`, `health_band(health, max_health, grave_pct, hurt_pct) -> PartyStats.Band`, `applied(pool, amount, pool_limit) -> int`.
**ADR Version**: ADR-0018 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic level); the formulas use only integer arithmetic
**Engine Notes**: `health_band` returns `PartyStats.Band`, an enum of a global `@abstract` class (story 003 makes the base; if this story lands first, it makes `party_stats.gd` with the enums only and story 003 fills the rest). Integer division in GDScript truncates toward zero: the "half rounded up" of formula 1 must be written for negative products too (a product below 0 is held at 0 before the division, so only the non-negative case remains).

**Control Manifest Rules (Core, Play module contracts)**:
- Required: rule code is a `static func` in `<slug>_formulas.gd` taking plain values. (ADR-0018 D1, G1)
- Forbidden: a rule never holds a module, `ClockView`, `Deferrer` or `Log`, and never makes an engine call. (ADR-0018 D1, G1)
- Forbidden: a `static func` is pure arithmetic only; a gameplay value is never a `const`. (ADR-0005 D1)

---

## Acceptance Criteria

- [x] **GIVEN** `final_in_steps`, **THEN** formula 1's table holds: base 18, flat +3, percent -10 gives 19 (1,890 / 100 = 18.9); 500 hundredths with +30% gives 650; whole base 35 with +30% gives 46 (45.5, a half step, rounds up); base 37 with -50% gives 19 (18.5 rounds up); percent -100 gives 0 steps and percent -250 gives 0 steps (held at a multiplier of 0); base 5 with flat -9 gives 0 steps; base 0 with +50% gives 0 and base 0 with flat +10 gives 10; and the caller's clamp to `stat_min`/`stat_max` turns 0 into 1 for an attribute. (Formula 1; AC-16 arithmetic)
- [x] **GIVEN** `edge` with baseline 10 and step 4, **WHEN** the final values are 1, 2, 5, 6, 9, 10, 13, 14, 17, 18, 19, 21, 50, 53, 98 and 99, **THEN** the edges are -3, -2, -2, -1, -1, 0, 0, 1, 1, 2, 2, 2, 10, 10, 22 and 22 (rounding is floor, not toward zero). (Formula 2; AC-06)
- [x] **GIVEN** `max_health_base` and `max_mana_base`, **THEN** Warden at Grit 16 gives 108, Grit 1 gives 48, Grit 99 gives 440; the six starting spreads give 108, 92, 63, 64, 60, 36; a Scrivener at Wits 18 gives 66, Wits 1 gives 15, Wits 99 gives 309; the six give mana 0, 0, 0, 19, 44, 66; a calling with no casting attribute gives 0 whatever its numbers. (Formulas 3, 4; AC-07, AC-08 base halves)
- [x] **GIVEN** `health_band` with `grave_pct` 25 and `hurt_pct` 50, **THEN** limit 108 gives Whole at 55, Hurt at 54 and 28, Grave at 27, Down at 0; limit 1 and health 1 gives Whole; limit 2 or 3 and health 1 gives Hurt (no Grave band exists). (Formula 5; AC-13)
- [x] **GIVEN** `applied`, **THEN** pool 30 of 108 with +100 gives 78; pool 30 with -45 gives -30; a full pool with +5 gives 0; a pool of 0 with -10 gives 0; a pool limit of 0 gives 0 for any amount. (Formula 6; AC-09, AC-11 arithmetic)

---

## Implementation Notes

*Derived from ADR-0018 Decision 1 and Key Interfaces:*

- Signatures as Key Interfaces gives them; add `max_health_base(base_health: int, grit_final: int, per_grit: int) -> int` and `max_mana_base(base_mana: int, casting_final: int, per_point: int, casts: bool) -> int` (formulas 3 and 4 are H&P's two `calling` bases, ADR-0018 Decision 3).
- Steps: a whole stat's step count is the value; a hundredths stat's step count is `value * 100` converted by the whole-number rule once at the edge (`roundi`), never inside the formula. Story 006 does the conversion at the book's edge; this story's functions take and return `int` steps.
- `went_down` is not a formula: the owner works it from the pool before and after (story 011).
- Every function documented with its GDD formula number and an example (coding standards: doc comments on public APIs).

---

## Out of Scope

- Which modifiers count (stack keys, story 007); the clamp to a stat's limits is the owner's, using the row (story 004).
- Pools and announcements (stories 011, 012).

---

## Files

- `src/party/party_formulas.gd` (`PartyFormulas`)
- `tests/unit/party/party_formulas_test.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). One table test per formula with the GDD's examples and every boundary named above. Edge cases: `pct_total` at the rule-13 extremes (-12,800 and 64,000) with `base + flat` at 127,872 stays an `int` with no overflow; `attr_step` 1 and 6 for edge; `grave_pct` 10 and 40 against `hurt_pct` 40 and 75 for the band.

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/party/party_formulas_test.gd`, must exist and pass under `bash tests/run.sh`.
**Status**: [x] `tests/unit/party/party_formulas_test.gd`, 16 tests, passing (`bash tests/run.sh party_formulas`, exit 0). Seen failing before `party_formulas.gd` existed (parse error, exit 3); four deliberate breaks each failed named tests, then restored (floor edge to truncation; no half-up; Grave `<` for `<=`; product not held at 0).

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/heroes-and-party/story-004-the-stat-catalogue.md`, `story-006-modifiers-added-replaced-and-refused.md`, `story-011-pools-change-and-spend.md`, `story-012-standing-down-and-bands.md`

---

## Completion Notes (2026-12-14, gameplay-programmer)

- `src/party/party_formulas.gd` (`PartyFormulas`): `final_in_steps`, `edge`, `max_health_base`, `max_mana_base`, `health_band` (returns story 003's `PartyStats.Band`), `applied`; integer arithmetic only. `edge` floors by `posmod`; `final_in_steps` holds a negative product at 0 before `(product + 50) / 100`.
- No deviation from the GDD or ADR-0018's signatures.
