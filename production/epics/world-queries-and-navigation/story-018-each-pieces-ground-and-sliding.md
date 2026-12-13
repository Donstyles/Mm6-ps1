# Story 018: Each piece's ground decides: walkable sets the feet, `cannot_stand` and a steep rise are walls, steep and not above slides, none leaves the ground; gaps follow the gap rule; Sliding moves down the fall line

> **Epic**: World queries, bodies and navigation
> **Status**: Complete
> **Layer**: Core (`src/core/world_query/`)
> **Type**: Logic
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Rules 9 and 10 per piece. After the lifted sweep, `ground_at` on the middle line decides what the piece did: walkable ground sets the feet; ground of a `cannot_stand` kind, or steep ground more than 0.01 m above the feet, is a wall (the piece undone, the walk ends); steep ground not above sets the body down Sliding; no ground leaves it In the air for the rest of the step. Gaps under the middle use the gap rule, so `FakeWorldQuery.ground_at` gains Decision 5's pairs as story 011 built them on the real query (owed by story 011's lead rulings before this story). Party movement stories 006 and 008 wait on this story.

**GDD**: `docs/architecture/architecture.md` (§ 6.6). Platform module, no system GDD; the rules are `design/gdd/party-movement-and-camera.md` rules 9, 10 and 13.
**Requirement**: none of this module's own. Serves `TR-movement-005`, `TR-movement-008` (deep water a wall to a walk), `TR-behaviour-014`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: Decision 3 step 2c: `ground_at` on the middle line from the lifted bottom to the old feet less `step_height` less 0.01 m, `gap_radius` the radius. Walkable: feet set on it. `cannot_stand` kind: a wall, piece undone, walk ends. Steep and more than 0.01 m above the feet: a wall, likewise. Steep and not above: set down, Sliding. None: In the air from this piece; the step's remaining time goes to the air step. Sliding (rule 10): the walk with the motion replaced by the fall line at `slide_speed` x `normal.y`, plus the across-slope part of the move at `air_control`. Decision 5: when the middle misses, a pair along then a pair across at plus and minus `gap_radius`; both rays of a pair hit is ground (the higher hit, `by_gap`); a gap under 0.28 m (r 0.4) is always ground, one of 0.4 m or wider walked onto from its edge never is (P4: 0.3 m ground, 0.5 m not). Decision 7: the walker never steps onto `cannot_stand` ground.
**ADR Version**: ADR-0010 2026-12-13 (amendments to the sixth, 2026-12-14)
**ADR status check**: Accepted. Unit tests on `FakeWorldQuery`. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none here (no engine API).

**Control Manifest Rules (Core, World queries)**:
- Required: the party's body moves by `CylinderWalker` in pieces (3 slides, 4 rounds). (ADR-0010 D3)
- Required: `WorldQuery` is the one way to ask the world; NOT_LOADED counts as a wall. (ADR-0010 D2)

---

## Acceptance Criteria

*From ADR-0010 Decisions 3, 5, 7 and Validation 10 (gap widths, a piece undone at a steep rise, `cannot_stand` as a wall). Party knobs as story 016; `slide_speed` 4, `air_control` 0.3; ground kinds from a `StandInGroundKinds` with `deep_water` marked `cannot_stand`.*

- [x] **GIVEN** a stair of 0.4 m risers and 0.3 m treads, **WHEN** the party walks up it at 7 m/s in 0.1 s steps, **THEN** the feet are on each tread's top within 0.0001 m at each step's end, no piece is undone and no `LEFT_GROUND` is appended; **AND GIVEN** a 0.45 m riser, **THEN** the walk ends at it (undone-piece count 1) with the feet on the lower floor.
- [x] **GIVEN** a 40 degree ramp from the floor, **THEN** it is walked to its top `ON_GROUND`; **GIVEN** a 45 degree ramp met from below, **THEN** the walk ends at most one piece (0.1 m) short of its foot with the feet on the floor; **GIVEN** the party stepping off the top edge onto a 50 degree slope, **THEN** `where` becomes `SLIDING` and over the next 0.5 s the flat speed down the fall line is 4 x cos 50 = 2.571 m/s within 0.01, plus 0.3 of the across-slope part of the handed velocity.
- [x] **GIVEN** level floor whose ground kind ahead is `deep_water` at the same height, **WHEN** the party walks onto it, **THEN** the piece that would set the feet on it is undone, the walk ends, the feet stay on the last stone, and no event is appended (a wall, not a fall).
- [x] **GIVEN** two slabs at y 0 with a straight gap, the party walking across at 5 m/s, **THEN** a 0.25 m gap is crossed `ON_GROUND` with `state.ground.by_gap` true on the pieces over it; **GIVEN** a 0.5 m gap walked onto from its edge, **THEN** the piece whose middle line passes the edge appends `LEFT_GROUND` once, `where` is `IN_AIR`, and the unused part of the step is handed to the air step (story 019's; here a recorded hand-over with the remaining time, which the test reads).
- [x] **GIVEN** `FakeWorldQuery.ground_at` with `gap_radius` 0.4 and a missed middle ray, **THEN** it follows Decision 5 as `PhysicsWorldQuery` does (story 011's lead rulings): the along pair first, then the across pair, each stopping at its first miss, the higher hit, `by_gap` true, 1 to 5 rays counted in a new `ground_rays` tally.

---

## Implementation Notes

- "Above the feet" compares the ground hit's height with the piece's starting feet y: more than 0.01 m above and steep is a wall.
- `last_ground` is set to the feet after each piece that ends `ON_GROUND` on ground that is not a part (stories 020 and 022 read it).
- No ground: the walker appends `LEFT_GROUND`, sets `IN_AIR`, `fall_speed` 0, `highest_feet` the feet's y, and calls the air step with the rest of `dt` (the time share of the motion not walked). Until story 019 the air step is a private method that records the time it was given and does nothing else.
- `FakeWorldQuery.ground_at` stops ignoring `gap_radius` and `along`; `along` with no flat part reads as -Z (story 011's ruling 3). Its existing unit tests stay green.

---

## Out of Scope

- Story 019: the air step and landings. Story 020: the lip carry (the foot on a lip after leaving the ground here). Story 022: ground that is a part (`ON_MOVER`). Story 028: deep water on a real space with edge walls.

---

## Files

- `src/core/world_query/cylinder_walker.gd`
- `tests/support/fakes/fake_world_query.gd` (the gap rule)
- `tests/unit/world_query/world_query_fake_test.gd` (the gap rule's checks)
- `tests/unit/world_query/world_query_walker_ground_test.gd` (new)

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, no agent spawned, 2026-12-14). Edge cases the criteria cover: the riser at exactly `step_height` and just over it; 40, 45 and 50 degrees; a `cannot_stand` floor level with the feet; gaps either side of 0.28 to 0.4 m. Edge case the builder adds: steep ground exactly 0.01 m above the feet is not a wall (the rule is "more than").

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/world_query/world_query_walker_ground_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: `bash tests/run.sh world_query_walker_ground` gives 11 passed; `world_query_fake` 15 passed (gap rule and bounded planes added); `world_query_walker` (016 to 018) 29 passed; the whole `world_query` folder 211 passed (2026-12-14).

- **Seen failing**: the new suite did not load before the fake took bounds and the walker its sixth `_init` argument ("Too many arguments for add_plane()"). The fake's gap-rule checks were written with the walker suite and run after the fake's rule; break C below is the gap rule's seen-failing through the walker.
- **Deliberate breaks** (each restored, then 11 passed): A `cannot_stand` ignored: the deep water test failed. B "more than 0.01 m" read as "at least": the exactly-0.01 test failed. C the walker asking with `gap_radius` 0: the 0.25 m gap test failed. D no `set_last_ground` write-back: the write-back test failed. E Sliding without the `normal.y` factor: the 50 degree slide test failed.

**Built** (`src/core/world_query/cylinder_walker.gd`): `_init`'s sixth argument `kinds: Array` (the sealed `GroundKind` rows); `_ground_piece` with every case of Decision 3 step 2c; `_slide_velocity` (rule 10); `_left_ground` and the `_air_step` seam (records `air_time_last_step`, read-only); `last_ground` set on ground that is not a part; `MoverRegistry.set_body` and `set_last_ground` at the end of `step` (EPIC lead ruling 2). `FakeWorldQuery`: Decision 5's gap rule with a `ground_rays` tally, `along` with no flat part read as -Z, and `add_plane(..., bounds)` so a ramp can end. `WalkerBodies.kinds()` and an optional registry for `WalkerBodies.walker`. `BodyKnobs`' doc example updated to the new `_init`.

- Lead ruling needed: EPIC lead ruling 3 names `GroundKinds` (tests: `StandInGroundKinds`) as `_init`'s new argument, but that view (ADR-0008) answers only a body's kind name, which `GroundHit.ground_kind` already carries; the `cannot_stand` flag lives on the `GroundKind` rows of `world_ground_kinds.json`. Built: `kinds: Array`, the catalog's `GroundKind` records (`catalog.records(&"world_ground_kinds")`), the `cannot_stand` ids kept once in a dictionary. Revise if a narrower view is wanted.
- Lead ruling needed: criterion 1's "0.3 m treads" cannot be climbed by a flat cylinder 0.8 m across (standing on one tread it reaches two risers up, 0.8 m over its feet, above the 0.4 m lift); ADR-0010's P1 probe used 0.6 m treads (`prototypes/adr-probes/adr-0010/main.gd`, `stairs5`). The test uses P1's stair: five 0.4 m risers on 0.6 m treads.
- Lead ruling needed: the ground ray now starts at the lifted bottom at the piece's end (the feet plus `skin` plus the lift, plus any rise up a slope), as Decision 3 step 2c says and the P1 probe does, and the lifted sweep and the stuck overlap stand at the feet plus `skin` plus the lift (the up cast's own safe place). Story 016's criterion 2 said "the feet's y plus that piece's lift"; its test is changed to add `skin` (1 mm). Without it an exact 0.4 m riser is met edge on by the lifted base.
- Lead ruling needed: the walkable test is `normal.y >= cos(max_slope) - 0.000001`: normals are float32 (`Vector3`) and a slope of exactly 40 degrees otherwise reads as steep (seen: the 40 degree ramp test set the body Sliding at step 3).
- Lead ruling needed: a body Sliding on a slope steeper than atan(`step_height` / `radius`), 45 degrees for the party, overlaps the slope at its uphill edge even when lifted (on 50 degrees the edge is 0.477 m up against a 0.401 m lift), so the stuck test reports `STUCK` every step while Sliding there (by arithmetic, not asserted). Proposed: no stuck test while Sliding, or the stuck overlap leaves out the ground stood on.
- Lead ruling needed: on leaving the ground the feet are put at the piece's end at the old feet's height (the P1 probe's choice), and the air time handed on is `dt` less the pieces walked, the leaving piece included.

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-017-lifted-sweep-slides-and-seam-retry.md`
- Unlocks: `production/epics/world-queries-and-navigation/story-019-air-step-falls-exactly.md`; party movement stories 006 and 008 (with 019, 020, 028)

## Lead rulings (2026-12-14, after build)

1. `_init` takes `kinds: Array` of sealed `GroundKind` rows. Accepted. The walker needs the `cannot_stand` flag, which only the rows carry. Ruling 3's `GroundKinds` view is withdrawn for the walker.
2. The stair test uses P1's stair (0.4 m risers on 0.6 m treads). Accepted. The criterion's 0.3 m treads are corrected to 0.6 m.
3. The ground ray starts at the lifted bottom (feet plus `skin` plus lift, plus slope rise). Accepted, with story 016's 1 mm test change.
4. Walkable is `normal.y >= cos(max_slope) - 0.000001`. Accepted as the float32 tolerance.
5. No stuck test while Sliding. A sliding body is moved by the slope, and the stuck overlap there is arithmetic, not a trap. If a slide stops dead for a whole step, that is STUCK as before.
6. On leaving the ground the feet stay at the old height at the piece's end; the air step gets `dt` less the walked pieces. Accepted.
7. (2026-12-14, from party movement story 005, lead ruling 1.) A roof with a real front face under `height + step_height` (2.2 m) stopped the party at its edge: the full-lift sweep met the face. Changed in `CylinderWalker._walk`: when the lifted sweep is blocked and its last contact point is above the unlifted body's top (feet plus `skin` plus `height`), the piece is also swept unlifted, from the feet plus `skin`, and that sweep is kept when it is not blocked (a blocked lifted sweep moves nothing, so a tie keeps the lifted one, undone). Tests: `world_query_walker_ground_test.gd`, roofs with a front face at 1.85 m and 2.0 m walked under and 1.75 m still a stop. Seen failing on the old walker (feet x 1.599 at both roofs); break (always keep the lifted sweep) seen failing; `bash tests/run.sh world_query_walker`: 50 passed. A blocked piece under a roof edge may now cost one more lifted sweep (up to 1 + 3 + 1 + 3 casts); story 024's query bound should count it.
