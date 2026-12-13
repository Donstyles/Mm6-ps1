# Story 004: Formulas 3 and 4 make a blow glancing, solid or telling, and a strike that does not roll is solid with no draw

> **Epic**: Hits, damage and defence
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rule 15 and formulas 3 and 4: the lean is the striker's `keenness` less the receiver's `slip`, plus the Fortune edges and the strike's own lean, held within `lean_limit`; one roll of 1 to 100 shifted by the lean is read against `glance_line` and `telling_line`. Rule 5: a strike that does not roll quality is solid and draws nothing.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rules 5, 15; formulas 3, 4; AC-23, AC-24)
**Requirement**: `TR-hits-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts; ADR-0005: State and dependency injection
**ADR Decision Summary**: ADR-0018 Decision 5: `HitsRules.lean`, `quality` (formulas 3 and 4, one `next_int(1, 100)` unless open or not rolled); draw order per hit is fixed: hero pick, quality, harm. ADR-0005 Decision 7: Hits' own named `hits` play stream, handed in as a `ChanceSource` argument.
**ADR Version**: ADR-0018 2026-12-13; ADR-0005 2026-12-12
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none beyond ADR-0018's typed-signature rules; pure arithmetic.

**Control Manifest Rules (Feature, Hits)**:
- Required: chance draws run in order: hero pick, quality, harm. (ADR-0018 D5)
- Required: only Hits draws chance among the play modules. (ADR-0018 D1)

---

## Acceptance Criteria

*From Hits AC-23 (formula 3) and AC-24 (rule 5):*

- [x] **GIVEN** `keenness` 100 and `slip` -100, **THEN** the lean is 40, a roll of 55 is solid and 56 is telling. **GIVEN** `keenness` -100 and `slip` 100, **THEN** the lean is -40, a roll of 60 is glancing and 61 is solid. **GIVEN** a striker whose Fortune edge is 3 against a receiver's 0 and nothing else, **THEN** the lean is 6.
- [x] **GIVEN** a strike that does not roll quality, **WHEN** it lands, **THEN** the blow is solid and no number is drawn for quality.

---

## Implementation Notes

- `src/gameplay/hits/hits_rules.gd`: `lean(keenness, slip, edge_striker, edge_receiver, strike_lean, tuning) -> int`, `quality(...)` returning the quality and writing the roll into the caller's account record.
- "No number drawn" is proven with `FixedChance` (`tests/support/fakes/fixed_chance.gd`) counting its draws.
- The open case (no draw, telling) is story 008's; this story leaves a parameter for it.

---

## Out of Scope

- Story 008: open receivers. Story 005: what quality does to harm.

---

## Files

- `src/gameplay/hits/hits_rules.gd`
- `tests/unit/hits/hits_quality_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/hits/hits_quality_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created, 9 tests passing (`bash tests/run.sh tests/unit/hits`, exit 0)

---

## Dependencies

- Depends on: `production/epics/hits/story-001-hits-data-and-kinds-checked-at-load.md` (`HitsTuning`); `ChanceSource` and `FixedChance` (`src/core/chance/`, present)
- Unlocks: `production/epics/hits/story-005-harm-by-formula-5.md`, `production/epics/hits/story-008-an-open-creature-takes-a-telling-blow.md`

## Completion Notes (2026-12-13, Complete)

- Seen failing first: `SCRIPT ERROR: Parse Error: Static function "lean()" not found in base "HitsRules".` and `Static function "quality()" not found`. Once built all 9 passed, so the code was broken on purpose (glance edge made exclusive, a draw made before the not-rolled check, `fortune_lean` dropped): `line 17: one number drawn for quality expected 1, got 2`, `line 37: expected 6, got 3`, `line 79: no number drawn for quality expected 0, got 1`, `line 89: expected 0, got 1`, `line 67: expected 1, got 2`; restored, 9 of 9 pass.
- Built in `hits_rules.gd`, pure: `lean(keenness, slip, edge_striker, edge_receiver, strike_lean, tuning) -> int` (formula 3, held to `lean_limit`); `quality(lean_value, rolls_quality, is_open, tuning, chance, account) -> HitResult.Quality` (formula 4: one `next_int(1, 100)`, written to `account.quality_roll`, 0 when none drawn). The roll's 1 to 100 are `QUALITY_ROLL_LOW` and `QUALITY_ROLL_HIGH` constants (the formula's, not knobs); `glance_line`, `telling_line`, `fortune_lean` and `lean_limit` come from `HitsTuning`.
- Proven: AC-23 in full (lean 40: 55 solid, 56 telling; lean -40: 60 glancing, 61 solid; Fortune edge 3 against 0 leans 6); AC-24 (not rolled: solid, no draw, roll 0); formulas 3 and 4's worked examples; the lean held at both edges and read from the knob; the lines read from the knobs.
- The open parameter (story 008's) is built as formula 4 says (telling, no draw) and smoke-tested here; story 008 owns AC-25 and "a hero is never open".
- `quality` writes only `quality_roll`; writing the lean parts (`lean_keenness` and the rest) into the account is the caller's, in story 007 or 010.
- `tests/support/fakes/fixed_chance.gd` gained `ints_drawn` and `floats_drawn`, counting every call. The old private index skips draws when no value is set, so it could not show "no draw".
- Files new: `tests/unit/hits/hits_quality_test.gd` (+ `.uid`). Changed: `src/gameplay/hits/hits_rules.gd`, `tests/support/fakes/fixed_chance.gd`.

### Lead rulings (2026-12-13, after the build)

1. `BearerId.Kind` values PARTY 0, HERO 1, CREATURE 2: accepted.
2. "Cached per bearer" (architecture 13.5) means each owner keeps its bearers' ids; the makers return a new record and `equals()` compares values: accepted (no static cache, ADR-0005).
3. The lean parts of `HitAccount` are written by the caller that works out a hit (story 007, or 010 for the account's text).
4. `FixedChance` counting every draw (`ints_drawn`, `floats_drawn`) is accepted as the test double's way to prove "no draw".
5. `src/app/wiring_catalogue.gd`: `BearerId` removed from `UNBUILT_TYPES` by the lead.
