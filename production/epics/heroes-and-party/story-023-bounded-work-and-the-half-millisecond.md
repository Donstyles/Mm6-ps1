# Story 023: Bounded work: one changed modifier on each of 36 bearers works out exactly 36 finals and at most 36 `stat_changed`, and the frame's time in Heroes and party is recorded against the 0.5 ms proposal

> **Epic**: Heroes and party
> **Status**: Ready
> **Layer**: Core (`src/party/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

AC-27: four heroes with 40 modifiers each and 32 creature bearers with 8 each; one modifier on every bearer changes in one frame, each on a stat no other stat reads; exactly 36 finals are worked out, no other stat, and `stat_changed` is announced at most 36 times; the time half is advisory until the reference machine is named. ADR-0013 Decision 4 row 3: Heroes and party 0.5 ms, a proposal until the benchmark runs; counts block now; `FrameTimer` is the one machine clock (Alternative 4: not the editor's profiler).

**GDD**: `design/gdd/heroes-and-party.md`, rules 12, 16; AC-27.
**Requirement**: `TR-party-016`, `TR-party-011` (recompute once)
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0013: Performance budgets and the reference machine (Decision 4 row 3; Decision 7 `FrameTimer`); ADR-0018 (Performance Implications)
**ADR Decision Summary**: Counts are checked now and block; the time is recorded with `FrameTimer` and is advisory until the reference machine's benchmark exists.
**ADR Version**: ADR-0013 2026-12-13; ADR-0018 2026-12-13
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `FrameTimer` is built (`src/core/frame/frame_timer.gd`); follow Hits story 035/037's timed busy-frame harness (`tests/harness/hits_busy_frame.gd`, `QuietPartyStats`).

**Control Manifest Rules (Global, Performance Budgets)**:
- Guardrail: Heroes and party: 0.5 ms. (ADR-0013 D4 row 3)
- Required: `FrameTimer` is the one machine clock. (ADR-0013 D7)

---

## Acceptance Criteria

- [ ] **GIVEN** a Live first party with 40 modifiers on each hero and 32 creature bearers (story 015) with 8 each, every changed modifier on a stat no other stat reads, **WHEN** one modifier on every bearer changes in one frame (36 `apply` calls), **THEN** exactly 36 final values are worked out (a recompute counter in the store), no other stat is worked out, and `stat_changed` is announced at most 36 times. (AC-27, counts: blocking)
- [ ] **GIVEN** the same frame timed with `FrameTimer` over the calls into H&P, **THEN** the time is recorded in the test's output and in `production/qa/evidence/party-busy-frame.md` with the machine named; it is compared with 0.5 ms and the result written as ADVISORY (no pass or fail until ADR-0013's reference machine benchmark runs). (AC-27, time: advisory)
- [ ] **GIVEN** the same frame, **THEN** H&P makes no new `ModifierEntry` beyond the one each ADD needs and no `Array` per call in the recompute (an allocation count the harness reads, as Hits story 037 did).

---

## Implementation Notes

- The recompute counter is a test seam on the store (`recompute_count`), as `CreatureActivity.recompute_count` is.
- "A stat no other stat reads": a tier-2 test stat per bearer kind, registered at the test's start-up.

---

## Out of Scope

- The reference machine and its benchmark (measuring-and-budgets epic).

---

## Files

- `tests/integration/party/party_busy_frame_test.gd`, `tests/harness/party_busy_frame.gd`
- `production/qa/evidence/party-busy-frame.md` (the recorded figure)

---

## QA Test Cases

QL-STORY-READY: GAPS accepted (QA lens applied by the producer, 2026-12-14): the time half rests on ADR-0013's reference machine, not yet benchmarked; it is recorded, not judged. The counts are deterministic and block.

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/party/party_busy_frame_test.gd` passing (counts), and the timed figure recorded in `production/qa/evidence/party-busy-frame.md`.
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/heroes-and-party/story-008-a-list-applied-whole-or-not-at-all.md`, `story-015-creature-bearers.md`
- Unlocks: None
