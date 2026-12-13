# Story 009: A blow staggers by formula 6 when its jolt meets the footing, never one that put its receiver down

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** a strike with jolt 50, **WHEN** it lands solid on Aldith (footing 45), **THEN** she is staggered; glancing, she is not. **GIVEN** jolt 10 on Tobin (footing 15), **THEN** solid does not stagger him and telling does. **GIVEN** jolt 0 on a receiver with footing 0, **THEN** it is not staggered. **GIVEN** jolt 100, telling, on a receiver with footing 151, **THEN** it is not staggered.
- [ ] **GIVEN** a stand-in creature with 5 health and `footing` 0, **WHEN** a solid blow of harm 10 to 10 with jolt 100 lands on it, **THEN** the hit says it went down and not staggered, and no "staggered" is announced.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hits/story-007-every-hit-worked-out-then-applied.md`
- Unlocks: `production/epics/hits/story-016-an-immune-receiver-is-hit-for-nothing.md`, `production/epics/hits/story-017-a-stopped-world-holds-shots-and-stagger-rest.md`, `production/epics/hits/story-023-pushes-reach-the-party.md`
