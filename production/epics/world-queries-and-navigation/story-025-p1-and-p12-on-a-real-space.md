# Story 025: On a real space, P1's stairs, ramps and walls and P12's seamed wall end where expected at step lengths 1/240 to 0.2 s, and give identical logs twice

> **Epic**: World queries, bodies and navigation
> **Status**: Ready
> **Layer**: Core (`src/core/world_query/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

The walker of stories 016 to 024 on `PhysicsWorldQuery` over a `ScratchSpace` (Jolt, trimesh floors and walls, back faces on), repeating probes P1 and P12 (`prototypes/adr-probes/adr-0010/`) as tests. This is where the real engine's ghost contacts and rest info meet the walker.

**GDD**: `docs/architecture/architecture.md` (§ 6.6). Platform module, no system GDD; rules 9, 10, 12 and 24 of the movement GDD.
**Requirement**: none of this module's own. Serves `TR-movement-002`, `TR-movement-005`, `TR-movement-007`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0010 Validation 2: P1 and P12 at step lengths 1/240 to 0.2 s: no fall or block where none is expected; ends within 1 mm (walls, stairs) or 0.1 m (ramps, slides); run twice, identical logs; P12 prints its end spread across step lengths, and the retry is not taken when a second wall lies within 2 mm behind. P1: 0.4 m stairs at 7 and 9 m/s no fall or block, ends within 0.1 mm; 40 degree ramp walked; 45 a wall (one piece short at most); 50 Sliding; wall at 30 degrees and inner corner slide, ends within 0.2 mm; 17 m/s at a 0.05 m wall in 0.2 s no tunnel. P12: seams every 0.5 m, slid along at 30 degrees from 10 starts at 6 step lengths: 0 of 60 runs end more than 0.5 m short. Amendment 3: rest info can name the floor under the feet or a part still overlapped, ahead of what stopped the sweep; the walker stories test both. ADR-0004: `dt` per frame up to `max_world_step` (range to 0.20 s).
**ADR Version**: ADR-0010 2026-12-13 (amendments to the sixth, 2026-12-14); ADR-0004 2026-12-12 (amended 2026-12-13)
**ADR status check**: Accepted, both. Test geometry only. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Jolt named in `project.godot` (amendment 3), physics on the main thread, edge removal on, ray face index on. Free bodies, then shapes, then the space (`ScratchSpace.free_all`), or the engine crashes (amendment 3).

**Control Manifest Rules (Core, World queries)**:
- Required: the party's body moves by `CylinderWalker` in pieces (3 slides, 4 rounds). (ADR-0010 D3)
- Forbidden: never keep a `PhysicsDirectSpaceState3D` across frames. (ADR-0010 Guidelines)

---

## Acceptance Criteria

*From ADR-0010 Validation 2 and P1, P12. Step lengths in every case: 1/240, 1/120, 1/60, 1/30, 0.1, 0.2 s. Party knobs as story 016.*

- [ ] **GIVEN** 0.4 m stairs walked up and down at 7 and 9 m/s, **THEN** at every step length 0 undone pieces and 0 `LEFT_GROUND` going up, and the end places agree within 0.001 m; **GIVEN** a 40 degree ramp, **THEN** walked to the top; 45 degrees: stopped at most 0.1 m short of its foot; 50 degrees from its top edge: `SLIDING`, ends agreeing within 0.1 m.
- [ ] **GIVEN** a wall at 30 degrees to the move and an inner corner, **THEN** the body slides and the end places agree within 0.0002 m across step lengths; **GIVEN** a 0.05 m thick wall met at 17 m/s in a 0.2 s step, **THEN** the body ends on the near side (no tunnel).
- [ ] **GIVEN** a wall of coplanar quads with a seam every 0.5 m, slid along at 30 degrees from 10 start places, **THEN** 0 of the 60 runs end more than 0.5 m short of the unseamed end; the test prints the end spread per start and the number of retries taken; **GIVEN** a second wall 0.0015 m behind the body at a seam, **THEN** no retry is taken there.
- [ ] **GIVEN** a stop at a wall with the floor within `rest_margin` (0.02 m) of the lifted bottom (a lift cut to 0.01 m by a roof), and a stop with a part still overlapped by the rest margin, **THEN** in both the slide follows the wall (the body moves on along it) and no piece is undone wrongly (amendment 3).
- [ ] **GIVEN** each scene above, **WHEN** run twice in one process, **THEN** the logs (feet to 0.000001 m, `where`, events, per step) are identical byte for byte; the test also prints the walker's `queries_last_step` beside an engine-side tally per step (story 024's open point, for the record only).

---

## Implementation Notes

- Scenes are built once in a shared factory (`tests/support/factories/walker_scenes.gd`) used by stories 025 to 028; port the shapes from `prototypes/adr-probes/adr-0010/` P1 and P12, not their code.
- The engine-side tally is a counting wrapper of `PhysicsWorldQuery` in the test folder (each call's engine queries as ADR-0010 Decision 2's table), not a change to the query.
- A failing seam case is a walker defect: fix it in `cylinder_walker.gd` and note it; ADR-0010 Risks' fallback (weld seams in the bake) is not taken here.

---

## Out of Scope

- Story 026: P3 seams between chunks, P4 falls and gaps. Story 027: parts. Story 028: deep water. Movement AC-26 (recorded input at 30, 60, 144 fps): party movement story 014.

---

## Files

- `tests/integration/world_query/world_query_walker_p1_test.gd` (new)
- `tests/integration/world_query/world_query_walker_p12_seams_test.gd` (new)
- `tests/support/factories/walker_scenes.gd` (new)
- `src/core/world_query/cylinder_walker.gd` (fixes only, if a case fails)

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, no agent spawned, 2026-12-14). Edge cases the criteria cover: the shortest and longest step lengths, both stair directions, the rest-info cases of amendment 3, a blocked retry. Determinism: the bodies are added to the space in a fixed order (ADR-0010 Constraints).

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: both integration tests, must exist and pass under `bash tests/run.sh`; the printed P12 spread kept in the completion notes.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-024-walker-queries-are-bounded.md`, `production/epics/world-queries-and-navigation/story-011-physics-ground-and-the-gap-rule.md` (Complete)
- Unlocks: `production/epics/world-queries-and-navigation/story-026-p3-seams-and-p4-falls-on-a-real-space.md`
