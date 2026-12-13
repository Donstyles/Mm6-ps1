# Story 016: `CylinderWalker` walks flat ground in pieces of at most `ground_probe_step`, each lifted by an up cast, and the stuck test is a lifted overlap

> **Epic**: World queries, bodies and navigation
> **Status**: Complete
> **Layer**: Core (`src/core/world_query/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (built; written by the producer)

## Context

The first walker story: the records (`CylinderWalker`, `WalkerState`, `BodyKnobs`, `WalkEvent`) and the On ground walk on level ground. A step's flat motion is cut into pieces of at most `ground_probe_step`; each piece casts straight up for its lift, sweeps the lifted body along the piece, and asks for ground on the middle line. The stuck test is an overlap of the body lifted by the step's up-cast lift. Slides (017), the ground cases (018), the air step (019 onward) and parts (022) come later; this story leaves clean seams for them. Party movement story 005 waits on this story and 017.

**GDD**: `docs/architecture/architecture.md` (§ 6.6). Platform module, no system GDD; the rules are `design/gdd/party-movement-and-camera.md` rules 9 and 17.
**Requirement**: none of this module's own. Serves `TR-movement-005`, `TR-movement-012` (the stuck test), `TR-behaviour-014`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: Decision 3: `n = clamp(ceil(length / ground_probe_step), 1, pieces_max)` pieces of at most `ground_probe_step`. Each piece: (a) a `sweep` straight up by `step_height` from the feet plus `skin`, whose safe fraction gives the lift (less under a roof); (b) the lifted sweep along the piece; (c) `ground_at` on the middle line from the lifted bottom to the old feet less `step_height` less 0.01 m, `gap_radius` the radius; walkable ground sets the feet. Stuck test: `overlap` of the body lifted by this step's up-cast lift, at the step's start; the unlifted cylinder overlaps stair noses, which the lift clears. Key Interfaces: `CylinderWalker._init(world, registry, blocks, knobs, body)`, `step(state, flat_velocity, dt, mask, out_events)`, `Where { ON_GROUND, ON_MOVER, IN_AIR, SLIDING }`, `BodyKnobs`, `WalkerState`, `WalkEvent`. Lead ruling 2 (EPIC): the up cast may use `sweep` and ignore its rest info.
**ADR Version**: ADR-0010 2026-12-13 (amendments to the sixth, 2026-12-14)
**ADR status check**: Accepted. Unit tests on `FakeWorldQuery`. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none in this story: the walker names no engine API (ADR-0010 Constraints: gameplay and the walker reach the world only through `WorldQuery` and the registry), so it runs without a tree.

**Control Manifest Rules (Core, World queries)**:
- Required: the party's body moves by `CylinderWalker` in pieces (3 slides, 4 rounds). (ADR-0010 D3)
- Required: only an overlap test asks about overlap. (ADR-0010 Guidelines)
- Required: query results go into caller-owned `out` records; no allocation in the query hot path. (ADR-0010 D2)
- Forbidden: `CharacterBody3D`, `move_and_slide`, `_physics_process`. (ADR-0010 Alternatives)

---

## Acceptance Criteria

*From ADR-0010 Decision 3 (pieces, up cast, stuck test) and Validation 10. Party knobs in every test: radius 0.4, height 1.8, `step_height` 0.4, `max_slope_deg` 40, `ground_probe_step` 0.1, `pieces_max` 20 (movement GDD Tuning Knobs); `skin` 0.001 from the shipped collision knobs.*

- [x] **GIVEN** a `FakeWorldQuery` floor plane at y 0 and nothing else, a `WalkerState` On ground with feet (0, 0, 0), **WHEN** `step` is called with flat velocity (9, 0, 0), `dt` 0.1 and `MASK_BODY`, **THEN** the feet end at (0.9, 0, 0) within 0.0001 m, `where` is `ON_GROUND`, `state.ground.found` is true, no event is appended, and the fake counted 9 up sweeps, 9 lifted sweeps, 9 `ground_at` calls and 1 overlap; **AND WHEN** called with (5, 0, 0) and `dt` 1/60, **THEN** 1 piece (1 up sweep, 1 lifted sweep, 1 `ground_at`, 1 overlap) and the feet at x 0.08333 within 0.0001 m.
- [x] **GIVEN** the same floor, **WHEN** a step's flat motion is 0 (still), **THEN** it still makes exactly 1 piece of length 0 (n is at least 1): the feet do not move and ground is asked once; **AND GIVEN** every `ground_at` the walker makes, **THEN** its `top` is the feet's y plus that piece's lift, its `bottom` is the piece's starting feet y less 0.41, and its `gap_radius` is the body's radius 0.4.
- [x] **GIVEN** a roof plane at y 2.0 over the floor (a 2.0 m passage, rule 25), **WHEN** the party walks 1.0 m under it, **THEN** every up cast's lift is below 0.2 m and above 0.19 m, the walk is not stopped, and the feet end 1.0 m on; **AND GIVEN** no roof, **THEN** every lift is 0.4 m within 0.0001 m.
- [x] **GIVEN** a box 0.05 m high whose top edge overlaps the unlifted cylinder's base by 0.1 m (a stair nose, P1), **WHEN** a step starts there, **THEN** no `STUCK` event; **GIVEN** a box overlapping the cylinder between 1.0 and 1.2 m above the feet, **THEN** exactly one `STUCK` event is appended for that step; **GIVEN** a roof at 1.85 m (a lift of 0.05 m less `skin`), **THEN** no `STUCK` event.

---

## Implementation Notes

- New files hold one class each, as Key Interfaces names them: `CylinderWalker` (with `Where`), `BodyKnobs`, `WalkerState`, `WalkEvent`. Every field typed; `WalkerState.ground` is a `GroundHit` the walker fills with `copy_from` (no new record per step).
- `BodyKnobs` is a plain record; the party's values come from Movement's knobs (party movement story 001), a creature's from creature data. Tests build it with the figures above.
- The piece count uses the formula exactly: `clampi(ceili(length / ground_probe_step), 1, pieces_max)`. A creature's cap is story 021's; here `pieces_max` is taken as given.
- The up cast is `sweep(feet + Vector3.UP * skin, Vector3.UP * step_height, ...)`; lift = safe fraction x `step_height` (1.0 on no hit). Its rest info is ignored (lead ruling 2).
- In this story the lifted sweep stops at its safe fraction with no slide; slides, the seam retry and the undo are story 017's. Ground that is not walkable and the no-ground case are story 018's; until then the builder may leave a clearly marked seam (a private method per case), never a partial rule.
- The stuck test reuses the first piece's up cast (same position, step start): no extra query. **Producer decision (2026-12-14), technical director may revise**: the walker reports `STUCK` and still walks the step; Movement owns the `stuck_return_time` timer (party movement story 011). A cast from inside passes (Guideline 3), so the walk is not trusted to free the body; Movement returns it.
- `FOOTFALL` events are Movement's (it counts `step_length`, party movement story 007); the walker keeps `state.ground` current each piece so Movement can read the kind.

---

## Out of Scope

- Story 017: slides, seam retry, no progress. Story 018: steep ground, `cannot_stand`, gaps, Sliding, leaving the ground. Story 019 onward: the air step. Story 021: carry-over. Story 022: parts and the push overlap (the second fixed query). Story 024: the query bound. Movement's use: party movement story 005.

---

## Files

- `src/core/world_query/cylinder_walker.gd` (new)
- `src/core/world_query/walker_state.gd` (new)
- `src/core/world_query/body_knobs.gd` (new)
- `src/core/world_query/walk_event.gd` (new)
- `tests/unit/world_query/world_query_walker_flat_test.gd` (new)

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, no agent spawned, 2026-12-14). Edge cases the criteria cover: a zero-length step (still one piece); a roof lowering the lift; a stair nose under the unlifted base (not stuck). Edge case the builder adds: a motion whose length is an exact multiple of `ground_probe_step` (0.9 m) gives 9 pieces, not 10.

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/world_query/world_query_walker_flat_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: `bash tests/run.sh world_query_walker_flat` gives 10 passed, 0 failed (2026-12-14).

- **Seen failing**: before `CylinderWalker`, `WalkerState` and `WalkEvent` existed the suite did not load ("Could not find type WalkEvent"; 0 tests run).
- **Deliberate break 1**: the piece count's float slack removed (`ceili(length / ground_probe_step)`): `test_a_0_9_m_move_is_nine_pieces_each_up_cast_swept_and_grounded` and `test_the_stuck_overlap_reuses_the_first_up_cast` failed (0.9 / 0.1 counted 10 pieces). Restored: 10 passed.
- **Deliberate break 2**: the stuck test run on every piece (`if true:` for `if index == 0:`): 3 tests failed (`..._stuck_once_a_step`, `..._reuses_the_first_up_cast`, the nine-piece count). Restored: 10 passed.

**Built**: `src/core/world_query/cylinder_walker.gd` (`CylinderWalker`, `Where`), `walker_state.gd` (`WalkerState`), `walk_event.gd` (`WalkEvent`). `BodyKnobs` is the one record at `src/core/world_query/body_knobs.gd` (made by the movement builder, moved there by the lead); no second knobs record and no field added. Test set-up shared in `tests/support/factories/walker_bodies.gd` (`WalkerBodies`: the party's figures, the shipped collision knobs, a walker over a fake and a real `MoverRegistry`). `FakeWorldQuery` logs every sweep (start, motion, answered fraction) and every `ground_at` (`at`, top, bottom, gap radius), with `up_sweeps()` and `clear_log()`.

**Amended by story 018**: the ground ray's top is the lifted bottom (the feet plus `skin` plus the lift), and `_init` takes a sixth argument, the `GroundKind` rows; this story's test was changed to add `skin` to the expected top. See story 018's Lead ruling needed lines.

**Seams left for later stories** (each a private method, never a partial rule): `_no_ground` and `_steep_ground` undo the piece and end the walk, as at a wall, until story 018; Sliding walks the handed motion until 018 replaces it; ON_MOVER and IN_AIR do nothing until stories 022 and 019; motion cut by `pieces_max` is dropped until story 021.

- Lead ruling needed: the piece count is `clampi(ceili(length / ground_probe_step - 0.000001), 1, pieces_max)`: the 1e-6 slack (`PIECE_COUNT_SLACK`) makes a decimal exact multiple (0.9 m in 0.1 m pieces, 9.000000000000002 in binary) 9 pieces, not 10, as the QA edge case asks; a piece can then be at most 1e-6 x `ground_probe_step` longer than the knob.
- Lead ruling needed: the walker does not yet write the body back to the registry (`MoverRegistry.set_body`, `set_last_ground`); no story of 016 to 024 names who does each step. Default proposed: the walker writes both at the end of `step` (story 022 or 024 to own it).
- Lead ruling needed: story 018's `cannot_stand` test needs the ground kind's flags, but `CylinderWalker._init` (Key Interfaces) takes no `GroundKinds`. Proposed for 018: an extra `_init` argument `kinds: GroundKinds`, or `GroundHit` carrying a `cannot_stand` flag filled by the query.

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-003-clip-move-stops-a-body-at-another.md` (Complete), `production/epics/world-queries-and-navigation/story-008-world-query-base-records-and-fake.md` (Complete)
- Unlocks: `production/epics/world-queries-and-navigation/story-017-lifted-sweep-slides-and-seam-retry.md`; party movement story 005 (with 017)
