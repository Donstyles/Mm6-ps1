# Story 034: In the busiest frame Hits asks at most 512 sight rays and 64 shot path tests, and adds no node

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

The cost criterion that blocks now: counts, not time. 16 receivers (the party as one), 32 instant strikes and 64 shots in one frame; one sight ray per strike and receiver that passed distance, angle and height; one path test per shot; no node added to the tree.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rule 11; AC-47)
**Requirement**: `TR-hits-021`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0013: Performance budgets and the reference machine; ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: ADR-0013 D4 and D10: counts block now; blocking suites assert work done, never time taken. ADR-0010 Decision 10: one `ray` plus one `bodies_along` per shot per step; `FakeWorldQuery` counts calls by kind.
**ADR Version**: ADR-0013 2026-12-13; ADR-0010 2026-12-13
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: count nodes with `get_tree().get_node_count()` before and after the frame.

**Control Manifest Rules (Test Rules)**:
- Blocking suites assert work done, never time taken. (ADR-0013 D10)

---

## Acceptance Criteria

*From Hits AC-47 (cost):*

- [ ] **GIVEN** 16 receivers (the party counted as one), 32 instant strikes issued in one frame and 64 shots in flight, with the engine's ray and path queries counted by the test, **WHEN** that frame runs, **THEN** this system asks for no more than 512 sight rays (one for each strike and receiver that passed the distance, angle and height tests) and no more than 64 shot path tests (one for each shot in that step), and adds no node to the scene tree in that frame.

---

## Implementation Notes

- A counting `WorldQuery` wrapper over the real one, or `FakeWorldQuery` with the receivers placed so every pair passes; state which in the completion notes.

---

## Out of Scope

- Story 035: the time of that frame.

---

## Files

- `tests/integration/hits/hits_busy_frame_counts_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/hits/hits_busy_frame_counts_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hits/story-014-sides-and-bursts.md`, `production/epics/hits/story-015-shots-fly-and-meet-what-is-in-their-path.md`
- Unlocks: `production/epics/hits/story-035-hits-cost-advisory.md`
