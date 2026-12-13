# Story 017: A piece's lifted sweep slides at most 3 times, a ghost contact at a seam is retried once from 2 mm back, and a piece with no progress is undone

> **Epic**: World queries, bodies and navigation
> **Status**: Complete
> **Layer**: Core (`src/core/world_query/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (built; written by the producer)

## Context

Rule 12 (walls slide, never stick, no tunnelling) inside one piece. The lifted sweep that story 016 stops at its safe fraction now slides: up to 3 times along what it met, turning along a walkable slope or along a wall. A piece that makes less than `progress_min` flat progress is tried once more from 2 mm back off the last contact (a ghost contact at a coplanar seam, P12), and undone if it still makes none. Party movement story 005 waits on this story and 016.

**GDD**: `docs/architecture/architecture.md` (§ 6.6). Platform module, no system GDD; the rule is `design/gdd/party-movement-and-camera.md` rule 12.
**Requirement**: none of this module's own. Serves `TR-movement-007`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: Decision 3 step 2b: lifted sweep along the piece with at most 3 slides; a contact walkable by its normal (`normal.y >= cos(max_slope)`) turns the rest along the slope keeping its flat length; any other turns it along the wall. A piece whose lifted sweep (slides included) leaves the body less than `progress_min` (0.1 mm) flat from the piece's start is tried once more: a cast of `ray_recast_offset` (2 mm) back off the last contact along its flat normal, taken only when that cast is clear its whole length, then the same lifted sweep with up to 3 slides from there. Still less than `progress_min` from the piece's start: the piece is undone and the walk ends. One retry a piece; a retry is never retried. Decision 14: 3 slides, the undo and the one retry are fixed in code.
**ADR Version**: ADR-0010 2026-12-13 (amendments to the sixth, 2026-12-14)
**ADR status check**: Accepted. Unit tests on `FakeWorldQuery`. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none here (no engine API). The real seam (P12) and the rest info's nearest-thing behaviour (ADR-0010 amendment 3) are proved on a real space in story 025.

**Control Manifest Rules (Core, World queries)**:
- Required: the party's body moves by `CylinderWalker` in pieces (3 slides, 4 rounds). (ADR-0010 D3)
- Required: query results go into caller-owned `out` records; no allocation in the query hot path. (ADR-0010 D2)

---

## Acceptance Criteria

*From ADR-0010 Decision 3 step 2b, Decision 14 and Validation 10 (the unit share of P1 and P12). Party knobs as story 016; `progress_min` 0.0001 and `ray_recast_offset` 0.002 from the shipped knobs.*

- [x] **GIVEN** a `FakeWorldQuery` floor at y 0 and a wall plane x = 2 facing -x, the feet at (1.2, 0, 0), **WHEN** the party steps with flat velocity 5 m/s at 30 degrees into the wall (x component 2.5, z component -4.33) for `dt` 0.2, **THEN** the feet end with x = 1.6 within 0.002 m (the radius off the wall, plus at most `skin`), z less than -0.86 (the along-wall part kept, never stuck), no piece undone, and no lifted sweep made more than 3 slides; **AND GIVEN** an inner corner (a second wall z = -1 facing +z), the feet at (1, 0, 0), **WHEN** the party steps at 10 m/s at the same angle for `dt` 0.2 (20 pieces), **THEN** the feet end at (1.6, 0, -0.6) within 0.002 m, never past either wall, and the step's undone-piece count is 1 (the piece that met the corner).
- [x] **GIVEN** a 30 degree walkable plane ahead (normal y 0.866 >= cos 40 = 0.766), **WHEN** a lifted sweep meets it, **THEN** the rest of the piece is turned along the slope keeping its flat length (flat distance covered in the piece equals the piece's length within 0.0001 m); **AND GIVEN** a wall met head on (motion exactly along its normal), **THEN** the piece is undone (feet where it started), the walk ends for the step, and `pieces_undone_last_step` is 1.
- [x] **GIVEN** a scripted ghost contact (the fake answers a sweep starting within 1 mm of a seam point with fraction 0 and a normal tilted 30 degrees off the wall's), **WHEN** a piece slides along that wall at 30 degrees, **THEN** the back-off cast of 0.002 m along the contact's flat normal is made, the retried lifted sweep moves on, and the feet end more than 0.09 m along the wall in a 0.1 m piece; the retry happens once in that piece and never on the retry itself.
- [x] **GIVEN** the same ghost contact with a second wall 0.0015 m behind the body (inside the 2 mm back-off), **WHEN** the piece runs, **THEN** the back-off cast is not clear its whole length, no retry is made, and the piece is undone (Validation 2's "retry not taken when a second wall lies within 2 mm behind", unit share).

---

## Implementation Notes

- The slide loop is fixed at 3 (`const SLIDES_MAX: int = 3`, Decision 14); it is not data.
- Walkable test: `normal.y >= cos(deg_to_rad(max_slope_deg))`, the value kept once per walker.
- "Along the slope keeping its flat length": the rest is projected onto the contact plane and rescaled so its flat (x, z) length equals the rest's flat length. "Along the wall": the rest projected onto the wall's plane, with its y part dropped for a body on ground (the ground step, story 018, decides height).
- The back-off cast is a `sweep` of the lifted body by `flat_normal * ray_recast_offset`; "clear its whole length" means no hit (fraction 1).
- Add a read-only counter `pieces_undone_last_step: int`, reset at each `step`. Stories 025 to 027 count blocked pieces with it (Validation 3: 0 blocked pieces). It is a test and perf reading, not an event.
- `FakeWorldQuery` gains a scripted ghost contact (`add_seam(point: Vector3, normal: Vector3)`: a sweep starting within 0.001 m of `point` answers fraction 0 with `normal`), with its own unit check in `world_query_fake_test.gd`.

---

## Out of Scope

- Story 018: what the ground under each piece decides. Story 024: the count bound. Story 025: P1 and P12 on a real space, rest info that names the floor or a part ahead of the wall (ADR-0010 amendment 3).

---

## Files

- `src/core/world_query/cylinder_walker.gd`
- `tests/support/fakes/fake_world_query.gd` (scripted seam)
- `tests/unit/world_query/world_query_fake_test.gd` (the seam's check)
- `tests/unit/world_query/world_query_walker_slide_test.gd` (new)

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, no agent spawned, 2026-12-14). Edge cases the criteria cover: an inner corner (two contacts in one piece), a head-on wall (no progress), a seam retry, a blocked retry. Edge case the builder adds: a piece that needs all 3 slides (three faces of a box corner met in turn) still ends outside every face.

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/world_query/world_query_walker_slide_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: `bash tests/run.sh world_query_walker_slide` gives 8 passed, 0 failed; `world_query_fake` 12 passed (the seam's check added); `world_query_walker` (016 and 017 together) 18 passed (2026-12-14).

- **Seen failing**: against story 016's walker (lifted sweep stopped at its safe fraction, no slide, no retry) the new suite gave 0 passed, 8 failed. The fake's seam check was written after the fake's `add_seam` and passed first time; break E below is its seen-failing.
- **Deliberate break A**: the back-off cast's clear check ignored (`if true:`): `test_a_second_wall_inside_the_back_off_blocks_the_retry_and_the_piece_is_undone` failed. Restored.
- **Deliberate break B**: `SLIDES_MAX` 2: `test_a_piece_needing_all_three_casts_ends_outside_every_face` failed. Restored.
- **Deliberate break C**: progress as the plain flat distance from the piece's start: `test_a_wall_met_head_on_undoes_the_piece_and_ends_the_walk` and `test_a_retry_that_meets_a_ghost_again_is_never_retried` failed (the 2 mm back-off counted as progress). Restored.
- **Deliberate break D**: the wall turn keeping nothing: 3 tests failed (30 degree wall, inner corner, three casts). Restored.
- **Deliberate break E**: the fake's ghost also stopping a cast that leaves along its normal: the fake's seam check failed. Restored. After all five: 18 and 12 passed.

**Built**: in `src/core/world_query/cylinder_walker.gd`: `SLIDES_MAX` 3, `_slide_sweep`, `_turn` (walkable: along the slope keeping the flat length; else along the wall by its flat normal, y dropped), the seam retry (`ray_recast_offset` back along the last contact's flat normal, taken only when that sweep has no hit), the undo, and the read-only `pieces_undone_last_step`. `FakeWorldQuery.add_seam(point, normal)`.

- Lead ruling needed: "at most 3 slides" is built as at most 3 casts a lifted sweep (the first cast and up to 2 turns, the rest after the third contact dropped), because Decision 3's query count is 3 casts a lifted sweep (worst 19 a piece). If 3 turns (4 casts) is meant, the count becomes 21 a piece and story 024's bound moves.
- Lead ruling needed: "less than `progress_min` flat from the piece's start" is measured along the piece's flat direction (a dot product), not as a plain distance: with a plain distance the 2 mm back-off that the retry only partly wins back counts as progress, and a head-on wall is never undone (break C).
- Lead ruling needed: the wall turn removes the part along the contact's flat normal and drops y, rather than projecting on a leaning wall's own plane and then dropping y (which leaves a part into a leaning wall). The two agree on an upright wall.
- Lead ruling needed: criterion 3's "slides along that wall at 30 degrees" is read as a motion along the wall with the ghost's normal tilted 30 degrees off the wall's: at 30 degrees into the wall a 0.1 m piece makes only 0.0866 m along it, under the 0.09 m the criterion asks.
- Lead ruling needed: the fake's ghost contact answers a sweep starting within 1 mm of its point unless the sweep leaves along its normal (cosine above 0.001); otherwise the back-off cast itself would meet the ghost and no retry could ever be taken.
- Lead ruling needed: criterion 2's slope case cannot happen at the whole 0.4 m lift (a body standing clear of a 30 degree plane cannot meet it within a 0.1 m piece: rule 9's check), so the test lowers the lift to 0.02 m with a roof box over the start.

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-016-walker-walks-flat-ground-in-pieces.md`
- Unlocks: `production/epics/world-queries-and-navigation/story-018-each-pieces-ground-and-sliding.md`; party movement story 005 (with 016)
