# Story 006: A blow on one hero goes to a covering hero first, and one number is drawn whenever any hero can be chosen

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** Aldith marked as covering, **WHEN** 100 blows fall on `one` from any side, **THEN** all fall on Aldith. **WHEN** she is Down, **THEN** the blows fall on the other three. **GIVEN** Aldith and Corm both covering, **THEN** every blow falls on one of those two. **WHEN** a blow falls on `all`, **THEN** cover changes nothing.
- [ ] **GIVEN** the source of chance started at a fixed number and only Corm Standing, **WHEN** a blow that falls on `one` lands on the party, **THEN** Corm takes it **AND** the source has moved on by exactly one number for the choice, before any roll for quality or harm. **GIVEN** no hero Standing, **WHEN** the same blow lands, **THEN** the party is not touched **AND** the source has not moved on.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hits/story-002-a-strike-outside-its-limits-is-refused.md`; `ChanceSource` (`src/core/chance/`, present)
- Unlocks: `production/epics/hits/story-007-every-hit-worked-out-then-applied.md`, `production/epics/hits/story-022-blows-spread-across-standing-heroes.md`
