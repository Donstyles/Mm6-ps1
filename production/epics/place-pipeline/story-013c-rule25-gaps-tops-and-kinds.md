# Story 013c: The rule-25 report also names gap candidates, ridden tops too small to stand on, and walkable faces with no ground kind

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Story 013 built the rule-25 report for passages, risers and slopes (its Lead ruling 5 is the method). ADR-0001's other rule-25 items are left (story 013, Lead ruling 8). The report only reports: nothing here fails the bake.

## Acceptance Criteria

- [ ] **GIVEN** two walkable floors at the same height with a gap between them narrower than the walker's gap width and no floor beneath within the fall-out height, **THEN** the report names one gap candidate with its two edges and its width.
- [ ] **GIVEN** a carrying part whose top holds no 1.6 m disc of walkable ground, **THEN** the report names the part's id and the largest disc it holds.
- [ ] **GIVEN** a walkable collision face with no ground kind, **THEN** the report names the builder call that made it.
- [ ] **GIVEN** the fixture court, **THEN** the report's lines are the same on two bakes and in a fixed order.

## Files

- `tools/place/bake/rule25_report.gd`, `tests/integration/places/place_nav_test.gd`

## Test Evidence

**Status**: [ ] Not yet created

## Dependencies

- Story 013 (Complete), story 014 (parts) for the ridden-top criterion.
