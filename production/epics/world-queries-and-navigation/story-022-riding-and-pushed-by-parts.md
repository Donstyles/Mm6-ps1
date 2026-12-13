# Story 022: The party rides a part (feet and facing), is pushed by parts in `part_id` order, a blocked carry or push is reported, and a body on a part moves with `MASK_WORLD`

> **Epic**: World queries, bodies and navigation
> **Status**: Complete
> **Layer**: Core (`src/core/world_query/`)
> **Type**: Logic
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Rule 16, Decision 6 step 2: the walker's share of parts. A body standing on a part (`ON_MOVER`) is carried by the part's motion this frame and turned by its yaw; parts that moved into the body push it, in `part_id` order; a carry or push that cannot be made leaves the body where it was, ends the step, and is told through `BlockReporter.report_blocked`. A body on a part moves with `MASK_WORLD`, so a part never meets deep water's edge wall. Party movement story 010 waits on this story.

**GDD**: `docs/architecture/architecture.md` (§ 6.6). Platform module, no system GDD; the rule is `design/gdd/party-movement-and-camera.md` rule 16.
**Requirement**: none of this module's own. Serves `TR-movement-011`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: Decision 6 step 2: riding: the feet go to `now * before.inverse() * feet` and the facing turns by the part's turn about up (radians in [0, 2π), 0 along -Z, positive left; the yaw added and wrapped), by a `sweep` excluding that part. Pushing: an `overlap` of the unlifted body lists parts that moved into it, taken in `part_id` order; each pushes the body by its flat displacement at the body's middle plus 2 mm, swept excluding it. The narrower reading of rule 16: a part moving up or down onto the body is blocked; a sideways push is tried only along the part's flat displacement. A blocked carry leaves the body where it was and ends the step. Every block is told through `BlockReporter.report_blocked(part_id)`. Decision 7: a body on a part is carried, pushed and walks with `MASK_WORLD`. Decision 4: landing on a mover, its own downward speed is taken off the landing speed. Decision 3: per move 2 fixed queries (stuck overlap, push overlap), 3 on a mover (plus the carry sweep), plus 2 per pushing part.
**ADR Version**: ADR-0010 2026-12-13 (amendments to the sixth, 2026-12-14)
**ADR status check**: Accepted. Unit tests on `FakeWorldQuery` with a real `MoverRegistry` and `PartMover`. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none here (no engine API). P2 on a real space is story 027.

**Control Manifest Rules (Core, World queries)**:
- Required: a part's body is moved only by its owner, through `PartMover.move_part`. (ADR-0010 D6)
- Required: masks: `MASK_BODY` for every body move, `MASK_WORLD` for a body on a part. (ADR-0010 D1, D7)
- Required: Movement steps in w4_bodies after the parts' owner. (ADR-0004 D2; ADR-0010 D6)

---

## Acceptance Criteria

*From ADR-0010 Decisions 3, 4, 6, 7 and P2's figures. The test keeps the fake's part box and the registry's part transform in step (one helper moves both).*

- [x] **GIVEN** the party `ON_MOVER` on a lift part rising at 6 m/s, **WHEN** 60 steps of 1/60 s run, **THEN** at every step's end the feet are on the lift's top within 0.0001 m; **GIVEN** a platform sliding 6 m and turning 90 degrees over 1 s, **THEN** the feet are carried within 0.0001 m of `now * before.inverse() * feet` each step and `facing` has turned by π/2 within 0.0001, wrapped into [0, 2π).
- [x] **GIVEN** a lift rising into a roof plane with the party on it, **WHEN** the carry's sweep is blocked, **THEN** the feet stay where they were, the step makes no walk, `report_blocked(&"lift")` is called once that step, and the `PartMover`'s `take_blocked(&"lift")` answers true once.
- [x] **GIVEN** two parts, `&"b_block"` and `&"a_door"`, both moving into the standing party in one frame, **THEN** the pushes are taken `&"a_door"` first, each along its own flat displacement plus 0.002 m; **GIVEN** a part moving down onto the party's head, **THEN** it is reported blocked without a push sweep (the narrower reading); **GIVEN** a push into a wall, **THEN** the body stays, the part is reported, and no step ends with the body overlapping (an `overlap` asked after the step is false).
- [x] **GIVEN** a layer 3 body-only wall in the fake on the path of a carrying part, **THEN** the party `ON_MOVER` is carried through its line (`MASK_WORLD`); **GIVEN** the party `ON_GROUND`, **THEN** the same wall stops it (`MASK_BODY`).
- [x] **GIVEN** the party falling onto a lift that moves down at 2 m/s, **THEN** `LANDED`'s `speed` is the formula 5 speed less 2.0 within 0.01; **GIVEN** the party stepping off a part moving at 3 m/s, **THEN** `carried` holds that 3 m/s and the flat motion in the air includes it.
- [x] **GIVEN** a standing party on open floor with no part moved, **THEN** the step makes 2 overlaps (stuck, push) plus 3 queries a piece; **GIVEN** the party `ON_MOVER` on a moved part, **THEN** one more sweep (the carry); **GIVEN** a pushing part, **THEN** 2 more (its sweep and its rest info).

---

## Implementation Notes

- Riding reads `MoverRegistry.part_motion(part_under, out)`; only `out.moved` true carries. `part_under` is set when the piece's ground is kind `PART` (`where` `ON_MOVER`), cleared otherwise.
- Pushing reads `moved_parts` and the overlap's `out_parts` (sorted by `part_id` as `String`, ADR-0010 amendment 3), keeping those in both.
- "Up or down onto the body": the part's displacement at the body's middle has a y part toward the body larger than its flat part (the builder states the exact test in a doc comment and the completion notes).
- The push overlap is the second fixed query of a move: story 016's test's overlap count rises from 1 to 2 here, and that test is updated in this story.
- The block reporter is the one the walker was built with (`_init`'s `blocks`). Settling the part (`take_blocked`, `frame_start_xform`) is the owner's, not the walker's; the test plays the owner.

---

## Out of Scope

- Story 023: creatures pushed by parts. Story 027: P2 on a real space. Movement's fault for a part faster than `platform_speed_max`: party movement story 010. The parts' owner (system 14): its own epic.

---

## Files

- `src/core/world_query/cylinder_walker.gd`
- `tests/unit/world_query/world_query_walker_parts_test.gd` (new)

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, no agent spawned, 2026-12-14). Edge cases the criteria cover: a turning platform's yaw wrap past 2π; two pushing parts; a vertical push; a body-only wall under a carry. Edge case the builder adds: a part that moved last frame but not this one does not carry (`PartMotion.moved` false).

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/world_query/world_query_walker_parts_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: `bash tests/run.sh world_query_walker_parts` gives 11 passed, 0 failed; `world_query_walker` (016 to 022) 76 passed; the whole `world_query` folder 259 passed; `movement` 145 passed (2026-12-14).

- **Seen failing**: before the walker change, 1 passed (the builder's edge case: a part that moved last frame but not this one does not carry, already true of a walker that ignored parts), 10 failed (no carry, no push, no report; ON_MOVER walked nothing).
- **Deliberate break 1**: pushes taken in reverse `part_id` order: `test_two_parts_push_in_part_id_order_each_along_its_flat_displacement_plus_2_mm` failed. Restored.
- **Deliberate break 2**: the narrower reading removed (only a part with no flat displacement blocked): `test_a_part_moving_down_onto_the_head_is_reported_without_a_push_sweep` failed (a 0.022 m push swept and made, nothing reported). First tried with a press moving straight down, which passed (no flat part is blocked anyway); the press now also moves 0.02 m sideways. Restored.
- **Deliberate break 3**: no `MASK_WORLD` on a mover: `test_a_body_only_wall_is_passed_on_a_part_and_stops_a_body_on_the_ground` failed. Restored.
- **Deliberate break 4**: the mover's downward speed not taken off `LANDED.speed`: `test_landing_on_a_lift_moving_down_takes_its_speed_off_the_landing_speed` failed. Restored.
- **Deliberate break 5**: the facing not wrapped: `test_a_sliding_turning_platform_carries_the_feet_and_turns_the_facing_wrapped` failed. Restored: 11 passed.

**Built** (`src/core/world_query/cylinder_walker.gd`): `_parts_step` runs before the rounds. Riding: `ON_MOVER` with `part_under` set and `PartMotion.moved` true goes to `now * before.affine_inverse() * feet` by one sweep from the feet plus `skin` excluding the part; the facing adds the part's yaw (the turned -Z's heading) and is wrapped with `fposmod(..., TAU)`. Pushing: one overlap of the unlifted body, every step (the second fixed query); each overlapping part that is in `moved_parts` and is not `part_under`, in the overlap's `part_id` order, pushes by its flat displacement at the body's middle plus `PUSH_CLEARANCE` (0.002 m, a code constant: Decision 6's 2 mm), swept from the feet plus `skin` excluding it. The narrower reading's exact test: with `d` the part's displacement at the body's middle this frame, `absf(d.y) > Vector2(d.x, d.z).length()` (or no flat part at all) is "up or down onto the body", reported with no sweep; a part that overlaps the body after such a move came toward it. A carry or push sweep that meets anything is not made: `BlockReporter.report_blocked(part_id)` (the `_init` reporter) and a `BLOCKED_PART` event with the part's id. A body `ON_MOVER` at the step's start uses `MASK_WORLD` in place of the handed mask for the whole step. `where` is `ON_MOVER` and `part_under` the part's id when a piece's or a landing's walkable ground is kind `PART`; cleared otherwise (Sliding, leaving the ground, other ground). `LANDED.speed` on a part loses the part's downward speed at the feet (`_part_down_speed`, from its motion over the step's `dt`, floored at 0). On leaving the ground, `carried` is the ridden part's flat velocity this step (the party), or the handed velocity plus it (a creature). `FakeWorldQuery.move_part(part_id, box)` added (the test moves the registry's transform and the fake's box together). Story 016's test: its overlap counts rise from 1 to 2 (4 asserts in `world_query_walker_flat_test.gd`).

- Lead ruling needed: any block (a carry, a push into something, or a part moving up or down onto the body) ends the step before the walk; Decision 6 says so only of a blocked carry. Walking on while a part still overlaps the body would sweep from inside the part (a cast that starts inside passes) and could carry the body through it.
- Lead ruling needed: the part ridden (`part_under`) is never also a pusher in the same step: its motion is the carry. Otherwise float error on its top (the feet at the top within 1e-7) would make the rider's own lift push it.
- Lead ruling needed: a body `ON_MOVER` at the step's start keeps `MASK_WORLD` for the whole step, even after it walks off the part onto the ground within that step; a body that walks onto a part within a step keeps the handed mask until the next step.
- Lead ruling needed: the criterion's "2 more (its sweep and its rest info)" for a pushing part is one `sweep` on `FakeWorldQuery` (the fake has no separate rest info); the test counts that one sweep.
- Lead ruling needed: criterion 1's "60 steps of 1/60 s" for the turning platform also asserts the yaw wrap with a start facing of 5.5 rad (the QA edge case); the platform's fake box does not turn (the fake's boxes are axis-aligned), so the test keeps the body well inside a 30 m square.

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-006-block-reports-and-the-ground-view.md` (Complete), `production/epics/world-queries-and-navigation/story-021-cut-motion-carried-into-next-step.md`
- Unlocks: `production/epics/world-queries-and-navigation/story-023-parts-push-creatures-out.md`; party movement story 010

## Lead rulings (2026-12-14, after build)

1. Any block (carry, push, or a part moving onto the body from above or below) ends the step before the walk. Accepted; ADR-0010 Decision 6 gets the wider wording at its next revision.
2. The part ridden is never a pusher in the same step. Accepted.
3. `MASK_WORLD` holds for the whole step of a body ON_MOVER at the step's start; a body walking onto a part keeps its mask until the next step. Accepted.
4. A pushing part's "2 more" queries are one `sweep` on the fake. Accepted; story 024 counts against the real space.
5. Turning parts are tested for real in story 027 (the fake's boxes do not turn).
