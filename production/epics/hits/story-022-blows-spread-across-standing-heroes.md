# Story 022: Over thousands of blows on one hero, each Standing hero takes an even share, from in front or behind, and none falls on the Down

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rules 4 and 14 with Heroes and party: the party is one body holding four receivers; a `one` blow goes to a Standing hero at even odds, whichever side it comes from (no formation). Down heroes are never chosen; with all four Down the party is not touched and the strike goes on to its other receivers.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rules 4, 14; formula 2; AC-18, AC-20)
**Requirement**: `TR-hits-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts; ADR-0005: State and dependency injection
**ADR Decision Summary**: ADR-0018 Decision 5: `pick_hero` over Standing slots, one draw whenever any can be chosen. ADR-0005 Decision 7: the seeded `hits` stream.
**ADR Version**: ADR-0018 2026-12-13; ADR-0005 2026-12-12
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none; the spread bounds are wide enough for a fixed seed.

**Control Manifest Rules (Feature, Hits)**:
- Required: chance draws run in order: hero pick, quality, harm. (ADR-0018 D5)

---

## Acceptance Criteria

*From Hits AC-18 (rule 14) and AC-20 (rule 14, formula 2):*

- [ ] **GIVEN** a stand-in creature 1 m from the party and the source of chance started at a fixed number, **WHEN** it lands 4,000 blows of harm 0 to 0 (so nobody is ever put Down) that fall on `one` from in front of the party and 4,000 from directly behind, **THEN** in each set every hero takes between 22% and 28% of the blows.
- [ ] **GIVEN** Aldith Down and the source of chance started at a fixed number, **WHEN** 3,000 blows of harm 0 to 0 (so nobody else is put Down) fall on `one`, **THEN** none falls on Aldith and each of the other three takes between 29% and 38%. **GIVEN** three heroes Down, **THEN** every blow falls on the fourth. **GIVEN** all four Down, **THEN** the party is not touched and the strike goes on to its other receivers.

---

## Implementation Notes

- A blow of harm 0 to 0 lands and counts toward the share, but calls no "change health" (as AC-27 in story 023 has it), so nobody is put Down. Count the shares from the answers' hit lists, not from health calls.

---

## Out of Scope

- Story 006: cover and the draw count.

---

## Files

- `tests/integration/hits/hits_party_spread_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/hits/hits_party_spread_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hits/story-006-which-hero-takes-a-blow.md`, `production/epics/hits/story-019-harm-reaches-heroes-through-change-health.md`
- Other epics: heroes-and-party (no stories yet).
- Unlocks: none
