# Story 011: Safe ground trails one second behind the party on still ground; a return for `fell_out`, `cannot_stand` or `stuck` happens on the step its cause is met; `place_at` stands the party on free ground or refuses

> **Epic**: Party movement and the party view
> **Status**: Complete
> **Layer**: Core (`src/gameplay/movement/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (built by gameplay-programmer; was written by the producer)

## Context

Rules 17 and 18. Safe ground: a ring of the last `safe_ground_time` of On ground positions and facings (preallocated, sized from `safe_ground_time` and the shortest step), reset by any other state or a `cannot_stand` kind. Returns: `fell_out` below `WorldQuery`'s fall-out height (from the place manifest, world-queries story 013), `cannot_stand` (story 008), `stuck` after `stuck_return_time` of the lifted overlap on the world clock, or at once from a creature's top (story 009). `place_at(point, facing)` runs one `ground_at`, searches free ground within `place_search`, refuses a point on a part (ADR-0010 G6) with one report naming the point, ends any push, sets the count to 0 and safe ground to the point, and calls `keeper.placed()`. A placing from a load (restoring saved safe ground) is the saved-fields part, Blocked on ADR-0003, and is not built here.

**GDD**: `design/gdd/party-movement-and-camera.md`, rules 17, 18; AC-19, AC-20.
**Requirement**: `TR-movement-012`, `TR-movement-013` (not its load part), `TR-movement-022`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010 (Decisions 3 (stuck test), 4, 7; Guideline 6); ADR-0008: Scene management and area loading (arrival points, `place_at(arrival)`); ADR-0017 (Decision 4, `placed()` ends a return)
**ADR Decision Summary**: The stuck test is an `overlap` of the body lifted by the step's up-cast lift; `fell_out` is the manifest's lowest point less its margin, -INF with no place; `place_at` runs one `ground_at` and refuses a point on a part.
**ADR Version**: ADR-0010 2026-12-13; ADR-0008 2026-12-13; ADR-0017 2026-12-13
**ADR status check**: Accepted. The load-restore part rests on ADR-0003 (Proposed) and is left out. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none beyond `WorldQuery`.

**Control Manifest Rules (Core, World queries; Places and loading)**:
- Required: `WorldQuery` is the one way to ask the world; NOT_LOADED counts as a wall. (ADR-0010 D2)
- Blocked: Movement's saved fields until ADR-0003 is accepted. (ADR-0010 G5)

---

## Acceptance Criteria

- [x] **GIVEN** the party has stood at A for 1.5 s, walked 2 m and off a ledge into a pit below the fall-out height, **THEN** it is returned to A with A's facing, `returned(fell_out)` is announced, no landing; on the step the feet first pass the lowest point the body is already at safe ground and the return is announced on that step. (AC-19)
- [x] **GIVEN** the party walking from standing straight across flat floor for 8 s then into the pit, **THEN** it is returned to the point passed 1.0 s before it left the floor, 5.0 m back from where its middle crossed the edge (within 0.1 m), with that facing; **GIVEN** the party crossing a ledge in 0.5 s on its way to a fall, **THEN** it is not returned to that ledge. (AC-19)
- [x] **GIVEN** the party held inside a solid block, **THEN** `returned(stuck)` comes 2.0 s later on the world clock, and not while the world is held; **GIVEN** any return, **THEN** its cause is one of `fell_out`, `cannot_stand`, `stuck`. (AC-19)
- [x] **GIVEN** the party walking with a push on it, **WHEN** placed at a free point with a facing, **THEN** it is there, faces that way, stands still, `placed` is announced, and a fall out a moment later returns it there; **GIVEN** a point inside a pillar with free floor 1 m away, **THEN** placed on that floor; **GIVEN** no free floor within 2 m, or a point on a moving part, **THEN** refused, the party does not move, and one report names the point. (AC-20)

---

## Implementation Notes

- The picture going to far-haze colour on the return frame and clearing over `return_fade` (AC-19's last part) needs a fade the render bridge or HUD draws: Movement exposes the return's frame and `return_fade`; the drawing is out of scope here and noted in EPIC.md producer decision 9.
- No allocation per step: the ring is a `PackedVector3Array` and `PackedFloat32Array` made in `_init`.

---

## Out of Scope

- A placing from a load and every saved field (Blocked, ADR-0003). The fade picture.

---

## Files

- `src/gameplay/movement/movement.gd`, `safe_ground.gd`
- `tests/integration/movement/movement_safe_ground_test.gd`; `tests/unit/movement/movement_safe_ground_ring_test.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Edge cases: safe ground at exactly `safe_ground_time`; a mover ride (count reset); a step length change mid-walk at 30 and 144 steps a second gives the same safe point within 0.1 m.

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: both test files, passing under `bash tests/run.sh`.
**Status**: [x] Created and passing: `tests/unit/movement/movement_safe_ground_ring_test.gd` (9 tests), `tests/integration/movement/movement_safe_ground_test.gd` (14 tests); `bash tests/run.sh movement` 202 passed, 0 failed, 14 suites.

---

## Lead rulings (2026-12-14, after build)

1. `start_at` stays public as the unchecked stand under `place_at` (test rigs and the eye test stand the party with it); game code places through `place_at` only. Movement story 015's wiring uses `place_at`.
2. Which STUCK is the creature top: owed to world queries as a small change (a `WalkEvent.on_creature_top` flag set where `_on_creature_top` appends its STUCK), taken with the next walker story after 022b; Movement then reads the flag and drops its inference. Until then the inference stands.
3. `SafeGround.SHORTEST_STEP` (1/240 s) is accepted as a numerical floor for sizing the ring, not a tuning value.
4. A return to safe ground ends a view return easing back, as a placing does. Lead edit after the build: `_return_to_safe_ground` calls `keeper.placed()`; test `test_a_return_ends_a_view_return_at_once` (seen failing with the call removed: FAIL that test, 23 of 24).
5. `place_at`'s search, one `ground_at` per point tried (up to 160 points): accepted. A placing or return is rare and not a per-step cost; the cost joins the owed ADR-0010 revision as Guideline 6's reading.
6. The free test is against the world only: accepted. A creature overlapping the placed party is handled by the press-through of story 009.

Lead follow-up (2026-12-14): ruling 2 done. `WalkEvent.on_creature_top` (`src/core/world_query/walk_event.gd`) is set true only on the STUCK `CylinderWalker._on_creature_top` appends; Movement's `_return_cause` reads the flag (a STUCK with `on_creature_top` returns `stuck` at once) and the inference (last event STUCK with the body In the air) is gone. Tests: `world_query_walker_air_contacts_test.gd::test_a_stuck_from_a_stopped_creature_top_carry_is_marked_on_creature_top` and `world_query_walker_flat_test.gd::test_a_stuck_from_being_held_in_a_block_is_not_marked_on_creature_top`, seen failing before the field existed (exit 3, invalid access to `on_creature_top`). Breaks, each restored: the walker setting false failed the first; the stuck test setting true failed the second; Movement reading `not on_creature_top` failed `movement_creatures_test.gd::test_a_barring_creature_against_the_banks_foot_returns_the_party_stuck_with_no_landing` and `movement_safe_ground_test.gd::test_held_inside_a_solid_block_returns_stuck_after_2_s_on_the_world_clock_only`. `bash tests/run.sh movement_safe_ground` 24 passed; `world_query` 288 passed.

## Dependencies

- Depends on: `production/epics/party-movement-and-view/story-007-announcements-in-the-order-they-happened.md`, `story-008-wading-and-deep-water.md`
- Other epics: world-queries-and-navigation story 013 (fall-out height, Complete), story 019 (`FELL_OUT`, owed).
- Unlocks: stories 014, 015.

## Lead rulings carried in (2026-12-14)

- From world-queries 021: a return Movement makes itself (any of the three returns, and `place_at`) clears the walker body's `carry_over`.
- From story 013: `place_at` calls `keeper.placed()`.
- From story 005: `start_at` is folded into `place_at` here.

## Completion notes (2026-12-14)

Files: `src/gameplay/movement/safe_ground.gd` (new, `SafeGround`, with `.uid`), `src/gameplay/movement/movement.gd` (`place_at`, `safe_ground`, `safe_ground_facing`, `last_return_frame`, `return_fade`, the three returns, the free-ground test and search; `_return_stuck` replaced), `src/gameplay/movement/movement_state.gd` (`safe`, `stuck_time`), `tests/support/factories/movement_test_place.gd` (`pit`, `ledge_over_pit`); the two test files above (with `.uid`).

- Safe ground: a ring of feet (`PackedVector3Array`), facings (`PackedFloat32Array`) and times (`PackedFloat64Array`, a third array the story did not name), made in `_init`, sized `ceil(safe_ground_time / SHORTEST_STEP) + 3`. Between two kept points safe ground is interpolated when no riser lies between them, else the nearer is taken, so it is always ground stood on. A step shorter than `SHORTEST_STEP` (1/240 s) overwrites the newest point, so the ring never overflows.
- Returns: `fell_out` on the walker's FELL_OUT; `cannot_stand` on its CANNOT_STAND or a move ending On ground of a `cannot_stand` kind; `stuck` at once on a stopped creature-top carry, or after `stuck_return_time` of the stuck test's STUCK on the world clock (held steps do not count; a world step without it resets). A return stands the body as a placing does (still, no push, `carry_over` cleared, the eye lift level). If safe ground is not free, the nearest free ground within `place_search` is used, else the last placing (GDD Edge Cases, "Safe ground").
- `place_at(point, yaw) -> bool`: one `ground_at` under the point (on a part: refused); free means walkable, not `cannot_stand`, not a part, and the body lifted as the stuck test lifts it overlaps nothing; else rings `0.5 x body_radius` apart out to `place_search`, 16 turns from the facing. It calls `keeper.placed()` and notes `placed`. A refusal logs one fault naming the point to two places.
- Not built: the far-haze fade picture (Movement exposes `last_return_frame()` and `return_fade()`); a placing from a load; deep water's "feet below the surface with the middle over it" while carried by a lift (story 008 / WQ 028).
- Seen failing before the build: the suites did not load (`Could not find type "SafeGround"`, `Nonexistent function 'place_at'`, `'last_return_frame'`), exit 3, 8 integration tests FAIL.
- Deliberate breaks, each restored: `SafeGround.break_stretch` made a no-op failed `test_a_break_sets_the_count_to_0_so_a_ledge_crossed_in_half_a_second_is_not_safe`, `test_a_ledge_crossed_in_half_a_second_on_the_way_to_a_fall_is_not_returned_to` and `test_a_fall_out_a_moment_after_a_placing_returns_to_the_placed_point`; an instant stuck return failed `test_held_inside_a_solid_block_returns_stuck_after_2_s_on_the_world_clock_only`; no part refusal failed `test_a_point_on_a_moving_part_is_refused_with_one_report`; a mover counted as still ground failed `test_a_ride_on_a_mover_sets_the_count_to_0_so_the_mover_is_never_safe_ground`.

Lead ruling needed: `start_at` is kept public as the unchecked stand under `place_at` (it now also sets safe ground and the last placing). `movement_riding_test.gd` starts the party in an empty world, and `movement_eye_test.gd` calls `start_at` mid-walk expecting the eye lift held, so `place_at` cannot replace it there. Keep it, or remove it and change `MovementRig`, `movement_riding_test.gd` and `movement_eye_test.gd` (outside this story's files).
Lead ruling needed: in `src/core/world_query/walk_event.gd` and `cylinder_walker.gd`, mark which STUCK is which: add `var on_creature_top: bool = false` to `WalkEvent`, set to true on the STUCK `_on_creature_top` appends. Until then Movement infers it (a STUCK that is the move's last event with the body In the air is the creature top; the stuck test's STUCK is always followed by LEFT_GROUND when the body leaves the ground).
Lead ruling needed: the ring's `SHORTEST_STEP` (1/240 s, ADR-0010 P1's shortest measured step) is fixed in code because no data figure names the shortest world step. Accept it as a numerical floor, or add a `min_world_step` knob to `flow_tuning.json` and hand it to Movement.
Lead ruling needed: ADR-0010 Guideline 6's "`place_at` runs one `ground_at`" is read as one `ground_at` per point tried. The search to `place_search` tries up to 10 rings x 16 turns, each with a `ground_at`, an up sweep and an overlap, so a refusal or a return to blocked safe ground costs up to 480 queries in one call. Accept this, or bound the search.
Lead ruling needed: a return to safe ground does not call `keeper.placed()` (the story names that only for `place_at`), so a view return already easing back would glide across a return. Should a return end it as a placing does?
Lead ruling needed: the free test is only against the world (`MASK_BODY`); a creature's body in the registry does not make a point not free. Confirm, or add a `MoverRegistry.bodies_near` check.

