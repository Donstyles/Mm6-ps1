# Story 024b: The walker's worst case is capped

> **Epic**: World queries and navigation
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Manifest Version**: 2026-12-14

## Context

Story 024 counted the walker's queries and found its worst case above ADR-0010 Decision 3's 419 (its lead ruling 1). Three paths reach past it: the roof-edge unlifted re-sweep (story 018 ruling 7), a step-up try at every wall cast in an air round, and `pieces_max` applied per walk round instead of per step.

## Acceptance Criteria

- [ ] An air round makes at most one step-up try, however many wall casts it meets; the try is the first wall cast's.
- [ ] `pieces_max` counts every piece of one `step`, across all its walk rounds; a step that reaches it stops walking as story 018 already stops at the cap.
- [ ] A test builds each costly path on the fake (roof-edge re-sweep on every piece, a wall at every air cast, walk, air, walk, air) and asserts `queries_last_step` stays at or under the new counted worst, written as a constant derived in the test from the per-unit counts.
- [ ] Every existing world_query and movement test still passes.
- [ ] ADR-0010 Decision 3's figure and its air-round line are revised to the capped count (lead edit; the builder writes the derivation in this story's Test Evidence).

## Files

- `src/core/world_query/cylinder_walker.gd`
- `tests/unit/world_query/world_query_walker_counts_test.gd`

## Dependencies

- Story 024 (Complete): the counters.
