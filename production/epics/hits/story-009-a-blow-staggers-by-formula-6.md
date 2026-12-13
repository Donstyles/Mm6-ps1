# Story 009: A blow staggers by formula 6 when its jolt meets the footing, never one that put its receiver down

> **Epic**: Hits, damage and defence
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rule 21 and formula 6: a strike's jolt, scaled by quality, is set against the receiver's `footing`; meeting it staggers. A jolt of 0 never staggers. Ruling R97 point 9: no stagger for a receiver that went down or died from that blow, and no "staggered" is announced for it. `stagger_rest` (story 017) is a parameter here.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rule 21; formula 6; AC-31, AC-50)
**Requirement**: `TR-hits-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts; ADR-0006: Event architecture
**ADR Decision Summary**: ADR-0018 Decision 5: `HitsRules.staggers` (formula 6, `stagger_rest`). ADR-0006: `staggered(receiver: BearerId)` on `StrikeSink`, wired to Hero actions and Creature behaviour (D) and HUD and Combat presentation (R) in `src/app/wiring_catalogue.gd`.
**ADR Version**: ADR-0018 2026-12-13; ADR-0006 2026-12-12
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none beyond typed signals (ADR-0006).

**Control Manifest Rules (Foundation, events)**:
- Required: typed past-tense signals on the narrowest base; only App connects. (ADR-0006)

---

## Acceptance Criteria

*From Hits AC-31 (rule 21, formula 6) and AC-50 (rule 21, formula 6):*

- [x] **GIVEN** a strike with jolt 50, **WHEN** it lands solid on Aldith (footing 45), **THEN** she is staggered; glancing, she is not. **GIVEN** jolt 10 on Tobin (footing 15), **THEN** solid does not stagger him and telling does. **GIVEN** jolt 0 on a receiver with footing 0, **THEN** it is not staggered. **GIVEN** jolt 100, telling, on a receiver with footing 151, **THEN** it is not staggered.
- [x] **GIVEN** a stand-in creature with 5 health and `footing` 0, **WHEN** a solid blow of harm 10 to 10 with jolt 100 lands on it, **THEN** the hit says it went down and not staggered, and no "staggered" is announced.

---

## Implementation Notes

- `HitsRules.staggers(jolt, quality_mult, footing, last_stagger_time, now, tuning) -> bool`; the rest check takes plain times so this story can pass "never staggered before".
- The stagger flag is on `HitResult`; `staggered` is emitted after `strike_resolved`, per the GDD's rule 26 order.

---

## Out of Scope

- Story 017: `stagger_rest` on the world clock. Story 031: the rest after a wasted stagger. Story 023: pushes.

---

## Files

- `src/gameplay/hits/hits_rules.gd`, `src/gameplay/hits/hits.gd`
- `tests/unit/hits/hits_stagger_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/hits/hits_stagger_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: `tests/unit/hits/hits_stagger_test.gd`, 16 of 16

---

## Dependencies

- Depends on: `production/epics/hits/story-007-every-hit-worked-out-then-applied.md`
- Unlocks: `production/epics/hits/story-016-an-immune-receiver-is-hit-for-nothing.md`, `production/epics/hits/story-017-a-stopped-world-holds-shots-and-stagger-rest.md`, `production/epics/hits/story-023-pushes-reach-the-party.md`

---

## Completion Notes (2026-12-13, Complete)

- Seen failing first (test written before any code): `SCRIPT ERROR: Parse Error: Cannot find member "NEVER_STAGGERED" in base "HitsRules".`, `Static function "staggers()" not found in base "HitsRules".`, `Static function "jolt_now()" not found in base "HitsRules".`, `Cannot find member "STAT_FOOTING" in base "Hits".`
- Broken on purpose after green, each caught, then restored (16 of 16): went-down ignored gave `line 211: no staggered announced expected 0, got 1`, `line 217`, `line 219`; strictly above the footing gave `line 180: telling: 15 >= 15 expected 1, got 0`, `line 103`, `line 113`, `line 119`; a jolt of 0 allowed gave `line 107: solid`, `line 108: telling`; truncating the jolt gave `line 117: 12.5 rounds to 13 expected 13, got 12` and `line 126: 50 x 0.75 = 37.5, 38`; the rest ending strictly after `stagger_rest` gave `line 133`; `staggered` emitted after `strike_resolved` gave `line 266` (order) and `line 270: a listener sees that hit's harm and not the next hit's expected [1, 2, 3, 4], got [4, 4, 4, 4]`.
- Built, in `hits_rules.gd` (pure): `jolt_now(jolt, quality_mult) -> int` (one `round_half_up`), `staggers(jolt, quality_mult, footing, last_stagger_time, now, tuning) -> bool` (the story's signature: jolt above 0, `jolt_now >= footing`, not resting: `now - last_stagger_time >= stagger_rest`), `NEVER_STAGGERED` (`-INF`, never resting). In `hits.gd`: `STAT_FOOTING` (`&"footing"`, rule 24's stat read through `_stat`); the work-out writes `HitAccount.jolt_worked` and `footing`; `_apply` sets `HitResult.staggered` and `HitAccount.staggered` after the harm call, never for a hit that went down (ruling R97 point 9), and emits `staggered(receiver)` in its own burst (`is_announcing()` true) right after that hit's harm. A blow of no harm still staggers (rule 21; AC-27 is story 023's). A `strike` from a `staggered` listener is refused (`strike_in_progress`).
- No new knob: `stagger_rest`, `glance_mult`, `telling_mult` are in `hits_tuning.json` already. No new class.
- Proven: AC-31 at the rule (all four cases plus halves upward, the knob read, the rest's edges) and through the module (Aldith solid and glancing, Tobin solid and telling, the account's jolt against footing); AC-50 through the module.
- Lead ruling needed: (1) **Order of `staggered`.** The story's note says `staggered` is emitted after `strike_resolved`; ADR-0006 Decision 11 ("Hits, one strike": each hit's harm call, then Hits' burst `staggered(receiver)`, then after every hit `strike_resolved`) and its test 4 ("a hit's `staggered` listener querying the roster sees that hit's harm and not the next hit's") say per hit, before `strike_resolved`. GDD rule 26 says only "after the harm". Built to the ADR; `test_staggered_follows_its_own_hits_harm_and_comes_before_strike_resolved` pins it. (2) Went down and immune are formula 6 terms held by the caller (`Hits`), not `staggers()` arguments, to keep the story's signature; immune is story 016's. (3) Until story 017 keeps each receiver's last stagger on the world clock, `Hits` passes `NEVER_STAGGERED`, so the module does not yet hold a receiver for `stagger_rest` (the rule does, and is tested).

## Lead rulings (2026-12-13)

1. `staggered` is announced right after its own hit's harm, before `strike_resolved`: ADR-0006 Decision 11 wins over the story's wording. 2, 3 and 5 accepted as built (stagger rest in play waits on story 017, immune on 016, push speed on 023).
