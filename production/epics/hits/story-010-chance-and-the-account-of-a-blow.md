# Story 010: Each hit keeps an account of every part by name, the last 32 are readable, and a fixed start gives the same fight

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** the blow of AC-25's first case, **THEN** its account holds the label, the striker, the receiver, the quality roll, each part of the lean by name, 17 of 14 to 22, might 4, the multiplier 1, armour 2 with the leak not applied, ward 0, harm 19, taken 19, the jolt against the footing, and the push. **WHEN** 33 hits have been resolved, **THEN** 32 accounts are kept and the first is gone.
- [ ] **GIVEN** the same starting number for the source of chance and the same strikes in the same order, **WHEN** the sequence is run twice, **THEN** every hit is identical.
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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hits/story-007-every-hit-worked-out-then-applied.md`
- Unlocks: `production/epics/hits/story-018-the-same-fight-at-three-step-rates.md`, `production/epics/hits/story-019-harm-reaches-heroes-through-change-health.md`
