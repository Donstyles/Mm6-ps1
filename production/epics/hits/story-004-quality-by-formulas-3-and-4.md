# Story 004: Formulas 3 and 4 make a blow glancing, solid or telling, and a strike that does not roll is solid with no draw

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** `keenness` 100 and `slip` -100, **THEN** the lean is 40, a roll of 55 is solid and 56 is telling. **GIVEN** `keenness` -100 and `slip` 100, **THEN** the lean is -40, a roll of 60 is glancing and 61 is solid. **GIVEN** a striker whose Fortune edge is 3 against a receiver's 0 and nothing else, **THEN** the lean is 6.
- [ ] **GIVEN** a strike that does not roll quality, **WHEN** it lands, **THEN** the blow is solid and no number is drawn for quality.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hits/story-001-hits-data-and-kinds-checked-at-load.md` (`HitsTuning`); `ChanceSource` and `FixedChance` (`src/core/chance/`, present)
- Unlocks: `production/epics/hits/story-005-harm-by-formula-5.md`, `production/epics/hits/story-008-an-open-creature-takes-a-telling-blow.md`
