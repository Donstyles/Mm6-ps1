# Story 025: On a real space, P1's stairs, ramps and walls and P12's seamed wall end where expected at step lengths 1/240 to 0.2 s, and give identical logs twice

> **Epic**: World queries, bodies and navigation
> **Status**: Complete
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

- [x] **GIVEN** 0.4 m stairs walked up and down at 7 and 9 m/s, **THEN** at every step length 0 undone pieces and 0 `LEFT_GROUND` going up, and the end places agree within 0.001 m; **GIVEN** a 40 degree ramp, **THEN** walked to the top; 45 degrees: stopped at most 0.1 m short of its foot; 50 degrees from its top edge: `SLIDING`, ends agreeing within 0.1 m.
- [x] **GIVEN** a wall at 30 degrees to the move and an inner corner, **THEN** the body slides and the end places agree within 0.0002 m across step lengths; **GIVEN** a 0.05 m thick wall met at 17 m/s in a 0.2 s step, **THEN** the body ends on the near side (no tunnel).
- [x] **GIVEN** a wall of coplanar quads with a seam every 0.5 m, slid along at 30 degrees from 10 start places, **THEN** 0 of the 60 runs end more than 0.5 m short of the unseamed end; the test prints the end spread per start and the number of retries taken; **GIVEN** a second wall 0.0015 m behind the body at a seam, **THEN** no retry is taken there.
- [x] **GIVEN** a stop at a wall with the floor within `rest_margin` (0.02 m) of the lifted bottom (a lift cut to 0.01 m by a roof), and a stop with a part still overlapped by the rest margin, **THEN** in both the slide follows the wall (the body moves on along it) and no piece is undone wrongly (amendment 3).
- [x] **GIVEN** each scene above, **WHEN** run twice in one process, **THEN** the logs (feet to 0.000001 m, `where`, events, per step) are identical byte for byte; the test also prints the walker's `queries_last_step` beside an engine-side tally per step (story 024's open point, for the record only).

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

**Status**: [x] Created and passing: `tests/integration/world_query/world_query_walker_p1_test.gd` (10 tests), `tests/integration/world_query/world_query_walker_p12_seams_test.gd` (3 tests), scenes in `tests/support/factories/walker_scenes.gd` (`WalkerScenes`); `bash tests/run.sh world_query` 301 passed, 0 failed, 31 suites. ADR-0010 Decision 3's per-frame bound is read as 718 + 2 per pushing part (revised from 419, stories 024 and 024b); this story asserts no bound, and the most engine queries seen in one step here was 64 (the roof scene at 0.2 s).

---

## Lead rulings (2026-12-14, after build)

1. A rest info naming a part the body overlaps turns the slide along that part's face: a walker defect. Story 026b: the walker ignores a contact whose normal does not oppose the motion (`normal.dot(motion) >= 0`), which cannot have stopped the sweep, and turns along the last opposing contact.
2. The motion-only up cast (EPIC lead ruling 2; ADR-0010 Key Interfaces `WorldQuery.up_cast_fraction`) is built in story 026b, so the engine's count matches the walker's under a roof.

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-024-walker-queries-are-bounded.md`, `production/epics/world-queries-and-navigation/story-011-physics-ground-and-the-gap-rule.md` (Complete)
- Unlocks: `production/epics/world-queries-and-navigation/story-026-p3-seams-and-p4-falls-on-a-real-space.md`

## Completion notes (2026-12-14)

Files: `tests/support/factories/walker_scenes.gd` (new, `WalkerScenes`, with `.uid`; placed there by the lead's ruling of 2026-12-14), the two suites above (new, with `.uid`), `src/core/world_query/cylinder_walker.gd` (`seam_retries_last_step`, read-only, with its unit assertions in `tests/unit/world_query/world_query_walker_slide_test.gd`; committed in 0f85d2e). No walker fix was needed.

- Scenes: P1's stairs, ramps, slide, wall, corner and thin wall and P12's seamed wall, ported from `prototypes/adr-probes/adr-0010/main.gd` and `wallseams.gd` as shapes; P12 adds a control wall of one quad (the "unseamed end" each run is measured against, same start and step length) and an optional second wall behind; amendment 3 adds a roof cutting the lift to 0.01 m and a part box (`crate`) overlapping the body by 0.01 m. `WalkerScenes.Runner` steps the party's walker over `PhysicsWorldQuery` and logs each step (feet to 0.000001 m, `where`, events with their figures); `close` frees the space.
- Engine-side tally: `PhysicsWorldQuery.engine_queries()` (it already counts each engine call), read beside `queries_last_step` per step; no wrapper was needed. Printed per scene and step length as max, sum and the steps where the engine counted more. The engine count is above the walker's only under the roof (the up cast's rest info the walker does not count, lead ruling 2): in 239 of 240 steps at 1/120 s by 1, in every step at 0.2 s by up to 10 (64 against 56).
- Measured end spreads across the six step lengths: stairs 7 m/s 0.000101 m, 9 m/s 0.000095 m; ramp 40 0.000013 m; ramp 45 0.080 m; slide 50 0.059 m; wall at 30 degrees 0.000098 m; corner 0.000104 m. The thin wall at 17 m/s ends at the near face at every step length.
- P12 (kept as the story asks): 60 runs, 0 ending over 0.5 m short of the unseamed end, worst short 0.089304 m, 94 retries taken. Per start (z, spread across step lengths, worst short, retries): 0.00 0.049665 0.043941 9; 0.05 0.065443 0.059389 4; 0.10 0.052910 0.089304 6; 0.15 0.018339 0.026058 11; 0.20 0.084179 0.084665 10; 0.25 0.027510 0.023932 11; 0.30 0.014871 0.029676 13; 0.35 0.010841 0.009047 10; 0.40 0.046976 0.056652 7; 0.45 0.043310 0.031773 13. Behind: the first step at the wall taking a retry (1/240 s, feet (4.599926, 0, 1.623798)) takes 1 alone and 0 with a wall 0.0015 m behind.
- Amendment 3, floor in the margin: with the lift cut to 0.01 m, the rest info at a wall stop names the roof's underside (normal down), not the floor (both are within the margin; the roof is nearer). The slide follows the wall in full at every step length, no piece undone.
- Amendment 3, part overlapped: the rest info names the crate (normal +z) ahead of the wall. No piece is undone and every step moves on along the wall (the criterion), but while the crate is overlapped the turn along its normal takes the along-wall motion away and each piece makes only the retry's 2 mm back-off, so the body ends 0.050 m (1/240 s) to 0.240 m (0.2 s) short of a clear wall's slide over 1 s. Recorded, not worked around (EPIC lead ruling 3); see the ruling line below.
- Passed first time: every P1 test but the part-overlapped one, whose first draft asserted the full slide distance (stricter than the criterion) and failed by the figures above; and the P12 main and twice-run tests. The P12 behind test's first draft looked for a retry only at 1/60 s from the first start and found none (set-up failure); it now searches the starts and step lengths in order.
- Deliberate breaks, each restored: the up cast's lift made 0 failed `test_stairs_at_7_and_9_m_s_go_up_and_down_with_no_undone_piece_or_fall_going_up`, `test_a_40_degree_ramp_is_walked_to_its_top` and `test_a_45_degree_ramp_stops_the_body_at_most_0_1_m_short_of_its_foot`; the wall turn made zero failed `test_a_wall_at_30_degrees_is_slid_along_and_the_ends_agree_within_0_2_mm`, `test_an_inner_corner_stops_the_body_in_it_and_the_ends_agree_within_0_2_mm` and both rest-info tests; the seam retry never taken failed `test_a_seamed_wall_slid_along_from_10_starts_at_6_step_lengths_never_ends_over_0_5_m_short` (46 of 60 over 0.5 m short, worst 16.16 m, as the probe's no-retry run) and the behind test; the retry taken with the back-off blocked failed `test_a_second_wall_0_0015_m_behind_the_body_at_a_seam_takes_no_retry` (1 retry with the wall behind).
- Not proven by a break: the twice-run tests (`test_every_p1_scene_run_twice_gives_identical_logs`, `test_every_seamed_wall_run_made_twice_gives_identical_logs`); no deterministic way to make the walker differ between two runs was found inside this story's files.

Lead ruling needed: a rest info naming a part the body still overlaps (amendment 3) turns the slide along that part's face, so a body brushing a part beside a wall loses most of its along-wall motion until it is clear (up to 0.24 m in a 1 s slide at 0.2 s steps; no piece undone). Accept, or have the walker ignore a contact whose normal does not face against the motion (`normal.dot(rest) >= 0`, which cannot have stopped the sweep) and turn along the last opposing contact instead.
Lead ruling needed: EPIC lead ruling 2's motion-only up cast is not built; under a roof the engine counts one rest info a piece more than the walker (up to 10 a step here, up to 20 at `pieces_max`), so an engine-count bound would read 718 + 20. Build the motion-only cast, or count the up cast as a sweep (2 when it hits).
