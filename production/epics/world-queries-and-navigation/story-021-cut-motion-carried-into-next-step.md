# Story 021: Motion cut by `pieces_max` or by a creature's ray cap is carried into the next step, so a lunge ends at the same place at every step length

> **Epic**: World queries, bodies and navigation
> **Status**: Ready
> **Layer**: Core (`src/core/world_query/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

A move is never shortened by a cap, only delayed. The party's walk is cut at `pieces_max` (20) pieces; a creature's push or lunge at `probe_rays_max` (12) ground rays a frame, gap rays counted. The cut-off rest goes into `WalkerState.carry_over` and is added to the next step's motion until done, so a lunge's end never depends on the frame rate (P13). Party movement story 014 waits on this story.

**GDD**: `docs/architecture/architecture.md` (§ 6.6). Platform module, no system GDD; the rules are movement rule 24 and creature-behaviour rules 30, 36 and 37.
**Requirement**: none of this module's own. Serves `TR-movement-002`, `TR-behaviour-013`, `TR-behaviour-014`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation; ADR-0013: Performance budgets and the reference machine
**ADR Decision Summary**: ADR-0010 Decision 3: `pieces_max` (party 20): a move cut by the cap ends at its last piece and the rest of the distance is carried into the next step's motion. Decision 9: at most `probe_rays_max` (12) ground rays a creature a frame, gap rays included; a push or lunge past it is carried (`WalkerState.carry_over`) until the whole distance is done (P13: a 2.5 m lunge ends at the same place at every step; done after 0.3 s in 0.1 s frames, 0.6 s in 0.2 s frames). A creature's path walk past the cap drops the rest (Creature behaviour's, not the walker's). ADR-0013 Decision 8: `probe_rays_max` 12; named worst frame (e): a cut-off rest is carried, never dropped.
**ADR Version**: ADR-0010 2026-12-13 (amendments to the sixth, 2026-12-14); ADR-0013 2026-12-13
**ADR status check**: Accepted, both. Unit tests on `FakeWorldQuery`. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none here (no engine API).

**Control Manifest Rules (Core, World queries; Performance)**:
- Required: probe rays capped at 12; at most 1 path a frame; at most 24 creatures awake. (ADR-0010 D9; ADR-0013 D8)

---

## Acceptance Criteria

*From ADR-0010 Decisions 3 and 9, P13, and Validation 10 (the `pieces_max` carry-over).*

- [ ] **GIVEN** the party on open floor with `pieces_max` 20, **WHEN** one step runs at 17 m/s for `dt` 0.2 (3.4 m, 34 pieces wanted), **THEN** the feet move 2.0 m within 0.0001 and `carry_over` is 1.4 m along the move; **WHEN** the next step runs with flat velocity 0 and `dt` 0.1, **THEN** the feet move the 1.4 m and `carry_over` is zero; **AND GIVEN** the same 3.4 m at 0.1 s steps (17 pieces each), **THEN** `carry_over` stays zero and the end is the same within 0.0001 m.
- [ ] **GIVEN** a creature (`BodyKnobs.pieces_max` 0, read as "capped by `probe_rays_max`") lunging 2.5 m over 0.2 s on a floor and again up 0.4 m stairs, **WHEN** run at step lengths 1/60, 1/30, 0.1 and 0.2 s, **THEN** the end places are equal within 0.0001 m across the four; the walk is capped in 2 frames at 0.1 and 0.2 s; the whole distance is done after 0.3 s in 0.1 s frames and after 0.6 s in 0.2 s frames; no step makes more than 12 ground rays (the fake's `ground_rays` tally, gap rays counted).
- [ ] **GIVEN** a carried rest and a wall met on the next step, **THEN** the rest stops at the wall like any motion and `carry_over` is cleared (a blocked rest is not carried again).

---

## Implementation Notes

- **Producer decision (2026-12-14), technical director may revise**: `BodyKnobs.pieces_max` 0 means a creature whose cap is `CollisionKnobs.probe_rays_max` ground rays a step (gap rays counted); any value above 0 is a piece cap. No new field.
- `carry_over` is added to the step's flat motion before the pieces are cut; whatever is cut goes back into it. It is cleared when the body leaves the ground, is returned, or the rest is blocked.
- The ray count reads what the walker asked: each `ground_at` reports how many rays it cast through the fake's tally in tests; in the walker, the count is the middle ray plus the gap rays Decision 5 allows (1 to 5), taken as 5 when the middle misses unless the answer shows fewer (story 011's pairs stop at their first miss). The builder documents which.

---

## Out of Scope

- A creature's path walk (drops the rest; Creature behaviour). Story 024: the query bound.

---

## Files

- `src/core/world_query/cylinder_walker.gd`
- `tests/unit/world_query/world_query_walker_carry_test.gd` (new)

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, no agent spawned, 2026-12-14). Edge cases the criteria cover: the party cap and the creature cap; stairs under the cap; a carried rest blocked. Edge case the builder adds: a step of exactly 20 pieces carries nothing.

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/world_query/world_query_walker_carry_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-020-lip-carry-step-up-and-creature-tops.md`
- Unlocks: `production/epics/world-queries-and-navigation/story-022-riding-and-pushed-by-parts.md`; party movement story 014 (with 024)
