# Story 026: On a real space, P3's chunk seams give no blocked piece or fall, and P4's landings and gaps match formula 5 and the gap rule

> **Epic**: World queries, bodies and navigation
> **Status**: Ready
> **Layer**: Core (`src/core/world_query/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Probes P3 and P4 as tests on `PhysicsWorldQuery` over a `ScratchSpace`: walking across the seams where four chunk bodies meet, and falling and crossing gaps with exact figures.

**GDD**: `docs/architecture/architecture.md` (§ 6.6). Platform module, no system GDD; movement rules 9 and 11, formula 5.
**Requirement**: none of this module's own. Serves `TR-movement-005`, `TR-movement-006`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: Validation 3: P3 seams (four chunk bodies; across, along and diagonally through their corner): 0 blocked pieces, 0 falls. Validation 4: P4 landing height within 0.001 m and speed within 0.01 m/s of formula 5 (5 m: 5.0000 m and 14.832 m/s; 20 m: 20.0000 m and 29.665 m/s); ends within 0.054 m from 1/240 to 1/30 s and 0.18 m with 0.1 and 0.2 s; gaps of 0.3 m (ground), 0.5 and 1.0 m (crossed at 5 m/s).
**ADR Version**: ADR-0010 2026-12-13 (amendments to the sixth, 2026-12-14)
**ADR status check**: Accepted. Test geometry only. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: as story 025 (Jolt named, main thread, edge removal on; free bodies before the space).

**Control Manifest Rules (Core, World queries)**:
- Required: layers 1 cell chunks, 2 parts, 3 body-only walls. (ADR-0010 D1)

---

## Acceptance Criteria

*From ADR-0010 Validations 3 and 4. Step lengths 1/240, 1/120, 1/60, 1/30, 0.1, 0.2 s.*

- [ ] **GIVEN** four floor chunks (four separate trimesh bodies on layer 1) meeting at a corner, **WHEN** the party walks across one seam, along another and diagonally through the corner at 5 and 9 m/s, **THEN** at every step length `pieces_undone_last_step` is 0 every step and no `LEFT_GROUND` is appended.
- [ ] **GIVEN** a 5 m ledge walked off at 5 m/s onto a floor, **THEN** at every step length one `LANDED` with `height` 5.0 within 0.001 and `speed` 14.832 within 0.01; **GIVEN** 20 m, **THEN** 20.0 within 0.001 and 29.665 within 0.01; the landing places agree within 0.054 m across 1/240 to 1/30 s, and within 0.18 m including 0.1 and 0.2 s.
- [ ] **GIVEN** gaps between two slabs at the same height walked across at 5 m/s, **THEN** 0.3 m is walked over `ON_GROUND` (no `LEFT_GROUND`); 0.5 and 1.0 m are crossed (the far side reached) with one `LEFT_GROUND` and one `LANDED` each.
- [ ] **GIVEN** each scene, run twice, **THEN** identical logs.

---

## Implementation Notes

- Scenes from `tests/support/factories/walker_scenes.gd` (story 025). The 0.5 and 1.0 m gaps are crossed with the lip carry of story 020; a 1.0 m gap crossed at 5 m/s from a level slab lands on the far slab's edge or beyond.

---

## Out of Scope

- Story 027: parts. Story 028: deep water. Baked chunks from a real place: story 033.

---

## Files

- `tests/integration/world_query/world_query_walker_p3_p4_test.gd` (new)
- `tests/support/factories/walker_scenes.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, no agent spawned, 2026-12-14). Edge cases the criteria cover: the diagonal through a four-body corner; both fall heights; three gap widths around the rule's bounds.

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/world_query/world_query_walker_p3_p4_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-025-p1-and-p12-on-a-real-space.md`
- Unlocks: `production/epics/world-queries-and-navigation/story-027-p2-parts-and-doors-on-creatures.md`
