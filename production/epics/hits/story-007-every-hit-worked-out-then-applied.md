# Story 007: Hits works out every hit of a strike first, then applies each through `HarmReceivers` in order, and answers the issuer

> **Epic**: Hits, damage and defence
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Logic
> **Estimate**: L
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rule 20: this system works out every hit of a strike first, then applies them in order through the receiver's "take harm"; no other system subtracts health (rule 1). The answer shows the harm worked out and the harm taken, and whether the receiver went down. Rule 14: a blow on `all` lands on the four heroes in slot order. This is the module's first running shape: `Hits` as a `StrikeSink`, its one store, the receiver router, and the reply through `StrikeIssuer`.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rules 1, 2, 14, 20, 26; AC-30, AC-19)
**Requirement**: `TR-hits-011`, `TR-hits-001`, `TR-hits-020`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts; ADR-0006: Event architecture; ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: ADR-0018 Decision 4: `HarmReceivers` (`side_of`, `can_be_harmed`, `is_untouchable`, `is_immune_to_harm`, `fortune_edge`, `take_harm(bearer, amount, reason, out: HarmTaken)`); the router `Receivers` sends by bearer kind, PARTY is one fault. Decision 5: `strike()` refuses `strike_in_progress` (a `_striking` flag from entry to return, reply included) and `strike_reused`, then `strike_fault`; records `HitResult`, `BlowAccount`, `HitAccount`. ADR-0010 Decision 11: `StrikeIssuer.answered(answer)` once per strike, inside `strike()` for reach, burst or direct; the adapter only records. ADR-0006: `strike_resolved(account)` and `whiffed(blow)` are typed past-tense signals on `StrikeSink`, once per strike, already in `src/app/wiring_catalogue.gd`.
**ADR Version**: ADR-0018 2026-12-13; ADR-0006 2026-12-12; ADR-0010 2026-12-13
**ADR status check**: Accepted, all. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `@abstract` bases (4.5) with typed arrays and `Dictionary[StringName, HarmKind]` (4.4) through them (ADR-0018 P1); every override returns explicitly (4.7).

**Control Manifest Rules (Feature, Hits)**:
- Required: harm reaches a bearer only through the `HarmReceivers` router App builds at stage 9. (ADR-0018 D4)
- Required: a `Strike` is handed over and Hits owns it from the call; a reused Strike is a `strike_reused` fault. (ADR-0018 D2, D5)
- Forbidden: never a command while `_striking`. (ADR-0006 D6)

---

## Acceptance Criteria

*From Hits AC-30 (rule 20) and AC-19 (rule 14, formula 2):*

- [x] **GIVEN** a stand-in creature with 5 health, **WHEN** a blow worked out at 19 lands, **THEN** the answer shows harm worked out 19, harm taken 5, and that it went down.
- [x] **GIVEN** a blow that does not roll quality, of harm 10 to 10, **WHEN** it falls on `one` and the test supplies the choice, **THEN** the hero supplied is hit and no other. **WHEN** it falls on `all`, **THEN** Aldith loses 6, Corm 7, Wenna 8 and Tobin 10, called in that order.

---

## Implementation Notes

- `src/gameplay/hits/hits.gd` (`Hits extends StrikeSink`, constructor as ADR-0018 Key Interfaces), `hits_store.gd`, `harm_receivers.gd`, `receivers.gd`, `harm_taken.gd`, `hit_result.gd`, `blow_account.gd`, `hit_account.gd`, `strike_answer.gd`.
- A direct strike is the simplest path to drive both criteria with no world (rule 10); the shape is the issuer's choice and this story needs no reach.
- `RecordingHarmReceivers` in `tests/support/fakes/` records every call in order and answers from a scripted health per bearer (one recording fake for both kinds, ADR-0018 Decision 4). AC-19's armour (4, 3, 2, 0) comes from `FakePartyStats` set to the first party's final values (rule 24).
- Draw order per hit: hero pick, quality, harm.

---

## Out of Scope

- Story 019: the real hero receiver and `change_health`. Story 010: the kept accounts. Story 009: stagger.

---

## Files

- `src/gameplay/hits/hits.gd`, `hits_store.gd`, `harm_receivers.gd`, `receivers.gd`, `harm_taken.gd`, `hit_result.gd`, `blow_account.gd`, `hit_account.gd`, `strike_answer.gd`
- `tests/support/fakes/recording_harm_receivers.gd`, `tests/support/fakes/recording_strike_issuer.gd`
- `tests/unit/hits/hits_apply_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/hits/hits_apply_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: `tests/unit/hits/hits_apply_test.gd`, 16 of 16

---

## Dependencies

- Depends on: `production/epics/hits/story-003-reach-touches-by-formula-1-nearest-first.md`, `production/epics/hits/story-005-harm-by-formula-5.md`, `production/epics/hits/story-006-which-hero-takes-a-blow.md`
- Other epics: `Hits._init` takes a `MoverRegistry` (ADR-0010). It belongs to the world-queries-and-navigation epic (`production/epics/world-queries-and-navigation/EPIC.md`), which has no stories yet: this story cannot be built until `MoverRegistry` exists. `FakeWorldQuery` is present.
- Unlocks: every later story in this epic

---

## Completion Notes (2026-12-13, Complete)

- Seen failing first (test, fakes and `HitsRig` written before any code): `SCRIPT ERROR: Parse Error: Cannot find member "STAT_MIGHT" in base "Hits".`, `Could not find type "BlowAccount" in the current scope.`, `Cannot find member "FAULT_STRIKE_IN_PROGRESS" in base "Hits".`, `Could not parse global class "RecordingReceivers"` (no `HarmReceivers` yet).
- Broken on purpose after green, each caught, then restored: each hit applied as soon as worked out gave `line 154: the fourth hero's hit was worked out before the first was applied`; applying in reverse gave `line 125: ... got ("hero 3 10 blow", "hero 2 8 blow", ...)`; no `_striking` guard gave `line 218: one fault expected 1, got 0` and `line 232`; harm taken not read back gave `line 94: harm taken expected 5, got 0`; no reuse check gave `line 243: one fault expected 1, got 0`; answering before announcing gave `line 191: ... got ("answered announcing=false", "resolved announcing=true")`. Restored: 16 of 16.
- Built: `Hits` with ADR-0018's whole constructor (kinds, tuning, stats, receivers, world, registry, chance, clocks, deferrer, logger); `strike()` refuses `strike_in_progress` (`_striking` from entry to return, the reply included), `strike_reused` (`HitsStore.handed`, a `Dictionary[int, bool]` by instance id, emptied when `frame_index` moves on), then `strike_fault`; works out every hit (draws per hit: hero pick, quality, harm), applies each in order through `HarmReceivers.take_harm` with the strike's reason (no call for a hit of harm 0: a shove), announces `strike_resolved(BlowAccount)` once in a burst, then answers `StrikeIssuer.answered` once with a new `StrikeAnswer` sharing the same `HitResult`s (two lists). New: `harm_receivers.gd`, `receivers.gd` (routes HERO and CREATURE; PARTY or null is one fault and the neutral answer, `out` cleared), `harm_taken.gd`, `blow_account.gd`, `hits_store.gd`; `StrikeSink.strike_resolved`. The lean parts, `hero_odds` (formula 2; 1.0 on `all`), `was_open` and `harm_taken` are written into each `HitAccount`.
- Shapes: only the direct shape (rule 10) resolves. A reach, burst or shot is refused with one fault, `shape_not_built`, until stories 010/013, 014 and 012/015 build them (`hits_strike_fault_test`'s "acceptable strike logs no fault" now uses a direct strike). A direct strike leaves out a named receiver that is untouchable or cannot be harmed (story 021 proves it with the real party; touched-for-0 is story 029's).
- Fakes: `RecordingReceivers` (`tests/support/fakes/recording_receivers.gd`), the name ADR-0018 Guideline 11 gives, not the story's `RecordingHarmReceivers`. `FakePartyStats` gained `set_stat`/`stat_value`; `RecordingStrikeIssuer` gained an optional `on_answered` hook (to strike from inside the answer). `tests/support/factories/hits_rig.gd` builds Hits over the doubles with a real `MoverRegistry` (logger passed, ADR-0010 amendment) and `release()`s signal connections after a test (a listener holding the rig otherwise leaks).
- Pulled forward so `bind_actors` has ADR-0018's signature (story 008 needs it, and `one` on the party needs the cover): `push_sink.gd` (`PushSink`, story 016 named this path) and `tests/support/fakes/recording_push_sink.gd`. Nothing is pushed yet (stories 023, 028).
- **App line for the lead** (src/app is outside this builder's bounds): remove `&"BlowAccount"` from `UNBUILT_TYPES` in `src/app/wiring_catalogue.gd` line 40 (becomes `[&"LoadResult"]`). Until then `tests/integration/app/app_wiring_catalogue_test.gd line 46: listed unbuilt type is still unbuilt: BlowAccount` fails, as expected. App does not build Hits yet; no other App line is needed by this story.
- Lead ruling needed: (1) **`PartyStats` does not exist** (heroes-and-party has no stories). `Hits._init`'s `stats` is typed `RefCounted` and read only through one private `_stat()` (`call(&"stat_value", ...)`); when the base lands, retype it `PartyStats`, call it directly, and make `FakePartyStats extends PartyStats`. (2) A direct strike that touched nobody is answered `touched = false` and announces nothing (rule 26 gives "whiff" only to a reach, burst or shot). (3) Sides (rule 3) are not checked for a direct strike yet; story 014 owns sides. (4) `HitResult.place` and `BlowAccount.source_point` are left at zero: `MoverRegistry` has no read of a body's middle (only `nearest_point`); story 027 owns places and may need one added there. (5) The world-running check is not read from `ClockView` yet (story 017); `strike_fault` keeps its defaults. (6) `_needs_actors`: cover for `one` on the party, open for a creature's quality roll, the push sinks for any strike with push above 0.

## Lead rulings (2026-12-13)

Every "Lead ruling needed" above is accepted as built. `stats` stays typed `RefCounted` until Heroes and party builds the `PartyStats` base, then is retyped and `FakePartyStats` extends it. A body's middle for `HitResult.place` and `BlowAccount.source_point` is added to `MoverRegistry` by the story that first needs it (027). Sides (014), world-running (017), reach, burst and shot shapes stay with their own stories.
