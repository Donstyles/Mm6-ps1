# Story 010: Each hit keeps an account of every part by name, the last 32 are readable, and a fixed start gives the same fight

> **Epic**: Hits, damage and defence
> **Status**: In Progress
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rule 25: one source of chance, injectable; every hit leaves an account naming each part (label, striker, receiver, quality roll and lean parts, harm roll and range, might, multiplier, armour and the leak, ward, harm, taken, jolt against footing, push); the last `account_keep` are kept. Rule 12: there is no roll to hit; a strike that touches lands.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rules 12, 25; AC-39, AC-40, AC-09)
**Requirement**: `TR-hits-015`, `TR-hits-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts; ADR-0005: State and dependency injection
**ADR Decision Summary**: ADR-0018 Decision 5: `StrikeSink.accounts(out)` appends the last `account_keep` `HitAccount`s, oldest first; kept records are never written again, so a caller may keep them (Decision 2). ADR-0018 Decision 9: Hits empties its accounts in its own `party_ready` answer. ADR-0005 Decision 7: the named `hits` stream, seeded and injectable.
**ADR Version**: ADR-0018 2026-12-13; ADR-0005 2026-12-12
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none beyond typed arrays.

**Control Manifest Rules (Core, play module contracts)**:
- Forbidden: a handed-over or announced record is never reused. (ADR-0018 D2)

---

## Acceptance Criteria

*From Hits AC-39, AC-40 (rule 25) and AC-09 (rule 12):*

- [x] **GIVEN** the blow of AC-25's first case, **THEN** its account holds the label, the striker, the receiver, the quality roll, each part of the lean by name, 17 of 14 to 22, might 4, the multiplier 1, armour 2 with the leak not applied, ward 0, harm 19, taken 19, the jolt against the footing, and the push. **WHEN** 33 hits have been resolved, **THEN** 32 accounts are kept and the first is gone.
- [x] **GIVEN** the same starting number for the source of chance and the same strikes in the same order, **WHEN** the sequence is run twice, **THEN** every hit is identical.
- [ ] **GIVEN** a stand-in creature in reach, **WHEN** 1,000 strikes are resolved with rolls drawn from the source of chance started at a fixed number, **THEN** 1,000 land. **GIVEN** the creature 0.05 m beyond reach, **THEN** none of 1,000 lands.

---

## Implementation Notes

- A ring of `account_keep` in `hits_store.gd`; a new `HitAccount` per hit.
- AC-09's reach is formula 1 on a registry cylinder with `FakeWorldQuery` answering every sight ray clear; the test uses `SeededChance` (`src/core/chance/seeded_chance.gd`) at a fixed seed.

---

## Out of Scope

- Story 018: the same fight at three step rates. Reading the account on screen is Combat presentation's and Hero menus'.

---

## Files

- `src/gameplay/hits/hits_store.gd`, `src/gameplay/hits/hit_account.gd`, `src/gameplay/hits/hits.gd`
- `tests/unit/hits/hits_account_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/hits/hits_account_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Partly: `tests/unit/hits/hits_account_test.gd` exists and passes, 11 of 11 (AC-39, AC-40); AC-09 is not yet in it (blocked, see Completion Notes)

---

## Dependencies

- Depends on: `production/epics/hits/story-007-every-hit-worked-out-then-applied.md`
- Unlocks: `production/epics/hits/story-018-the-same-fight-at-three-step-rates.md`, `production/epics/hits/story-019-harm-reaches-heroes-through-change-health.md`

---

## Completion Notes (2026-12-13, In Progress: AC-09 blocked)

- Seen failing first (test written before any code): `line 97: one hit, one account expected 1, got 0`, `line 156: expected [0, 1, 2, 3], got []`, `line 176: account_keep 32 expected 32, got 0`, `line 188: ADR-0018 Decision 5: appends expected 2, got 1`, `line 199: expected 8, got 0`, `line 143: kept before it is announced expected [1], got [0]`, and `SCRIPT ERROR: Invalid call. Nonexistent function '_on_party_ready' in base 'RefCounted (Hits)'.` (line 208).
- Broken on purpose after green, each caught, then restored (11 of 11): the ring read from position 0 gave `line 180: oldest first: kept 0 is hit 1` (and on); keeping after the announcement gave `line 143`; a fixed 32 in place of `account_keep` gave `line 199: expected 8, got 11`; emptying at once in `_on_party_ready` gave `line 209: a D handler only defers (ADR-0006) expected 1, got 0`; harm drawn from the engine's global generator gave `line 111: 17 expected 17, got 15` and `line 279: every hit identical ...`.
- Built: `HitsStore.kept` (`Array[HitAccount]`, a ring of `account_keep`, `kept_oldest`), emptied by `clear()`. `Hits.accounts(out)` appends the kept accounts oldest first and never clears `out` (ADR-0018 Decision 5). Each finished `HitAccount` (made new per hit, story 007) is kept after every hit of the strike is applied and before `strike_resolved`, so a listener reads it; the kept record is the one announced. `Hits._on_party_ready()` defers `_empty_accounts` (ADR-0006 catalogue row `party_ready`, Hits D; ADR-0018 Decision 9); App does not build or wire Hits yet. `HitsRig` takes an optional `ChanceSource` and exposes its `deferrer`. No new class, no new knob (`account_keep` is in `hits_tuning.json`).
- Proven: AC-39 whole (every part by name of AC-25's first blow, the lean's four parts set apart, 17 of 14 to 22, might 4, multiplier 1, armour 2 with no leak, ward 0, harm 19, taken 19, jolt 30 against footing 20, push 0; 33 hits keep 32, the first gone, oldest first; the knob read). AC-40 with the real `SeededChance` at a fixed seed: two runs of 24 strikes (`one` and `all` on the party, quality-rolled ranges on two creatures, one put down) give identical lines for every hit; another seed gives another fight.
- **AC-09 is blocked: `MoverRegistry` has no read of a body.** Formula 1 needs each body's middle and radius (and rule 7 its feet and height); the registry answers only `nearest_point` and id lists, and its `_Body` is private. `src/core/world_query/` is outside this builder's bounds, so nothing there was changed and the reach shape is still refused (`shape_not_built`). The lines needed, in `src/core/world_query/mover_registry.gd` after `nearest_point` (with ADR-0010's Key Interfaces listing them):

  ```gdscript
  ## True when `id` has a body.
  func has_body(id: BearerId) -> bool:
  	return _bodies.has(_key(id))


  ## The feet (the middle of the bottom) of the body of `id` as last given to `set_body`;
  ## `Vector3.ZERO` when it has none (Hits formula 1: the flat distance between middles).
  func feet_of(id: BearerId) -> Vector3:
  	var body: _Body = _bodies.get(_key(id))
  	return body.feet if body != null else Vector3.ZERO


  ## The radius of the body of `id`; 0 when it has none (Hits formula 1).
  func radius_of(id: BearerId) -> float:
  	var body: _Body = _bodies.get(_key(id))
  	return body.radius if body != null else 0.0


  ## The height of the body of `id`; 0 when it has none (Hits rule 7's band).
  func height_of(id: BearerId) -> float:
  	var body: _Body = _bodies.get(_key(id))
  	return body.height if body != null else 0.0
  ```

  With them, this story builds the reach gather in `Hits` (`bodies_near` around the feet, the striker's own body left out, formula 1 through `reach_gap`, `reach_off_angle`, `bands_overlap`, one `WorldQuery.ray` at `MASK_WORLD` per candidate for sight, `order_reach`, facing 0 along -Z turning left as ADR-0010's `WalkerState.facing`) and AC-09's test (1,000 seeded strikes in reach land; 0.05 m beyond, none). The same read gives story 027 its body middle (story 007's lead ruling).
- Lead ruling needed: (1) the registry read above (who adds it, and whether as three reads or one caller-owned record). (2) `push_speed` is 0 until pushes are built (story 023); AC-39's blow has push 0, so AC-39 holds now. (3) Accounts are kept in the order applied, which is the order of the announced list.

## Lead rulings (2026-12-13)

The registry read AC-09 needs is added by the lead to `MoverRegistry` (with an ADR-0010 note) once the world-queries builder now working in that folder is done; then this story is resumed to finish the reach gather and AC-09.
