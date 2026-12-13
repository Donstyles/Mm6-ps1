# Story 009: A creature is solid to the party, then pressed through after `shove_delay`; a barring creature is always a wall; a creature's top is no landing and the party slides off toward where it came from

> **Epic**: Party movement and the party view
> **Status**: Complete (2026-12-14)
> **Layer**: Core (`src/gameplay/movement/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Rule 14. Movement keeps, per creature it is walking into, how long it has pushed; past `shove_delay` that creature goes into `clip_move`'s `ignore` list and the walk takes `shove_factor` (formula 3) while they overlap, announcing `pressed_through` once per creature per press. A barring creature (the roster's mark, read through a narrow view) is never ignored. The slide off a creature's top is the walker's (ADR-0010 D4, Validation 6, NOT MEASURED); Movement's part is that no landing is announced there and the fall height runs on, and the `stuck` return when there is no room.

**GDD**: `design/gdd/party-movement-and-camera.md`, rule 14; AC-16, AC-32, AC-41, AC-42 (its movement part).
**Requirement**: `TR-movement-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010 (Decision 8, `clip_move` with `ignore`; Decision 4, a creature's top); ADR-0018 (the roster's mark read through a narrow base)
**ADR Decision Summary**: The flat motion is clipped against other bodies before the pieces; bodies in `ignore` are passed through; touching a creature's top keeps the body In the air and carries it toward its last ground; with no room, `stuck` at once.
**ADR Version**: ADR-0010 2026-12-13 (amendments to 2026-12-14); ADR-0018 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: bodies are our own cylinders in `MoverRegistry`, no engine bodies.

**Control Manifest Rules (Core, World queries)**:
- Required: the party and creatures live in `MoverRegistry` as cylinders and never block rays. (ADR-0010 D8)

---

## Acceptance Criteria

- [x] **GIVEN** an ordinary stand-in creature 1.0 m across, **WHEN** the party walks straight at it, **THEN** it is stopped for 0.25 s, then passes through at 1.75 m/s, `pressed_through` is announced once with that creature, and it is at full speed again within `accel_time` of leaving it. (AC-16)
- [x] **GIVEN** six creatures in a closed ring, middles 1.0 m from the party's middle, **THEN** the party is outside within 3 s of walking at it; **GIVEN** a creature marked barring, walked at for 10 s, **THEN** not passed; **GIVEN** the party standing still inside a creature 0.5 m from a ledge, **THEN** within 2 s it no longer overlaps and has not left the ground. (AC-16, AC-32)
- [x] **GIVEN** a walk off a 1 m ledge onto a creature, **THEN** it slides off toward the ledge and is on the floor within 2 s; **GIVEN** a barring creature 3.2 m tall below a bank 5 m above the road and a landing on the far half of its top, **THEN** it ends on the road on the bank's side, one landing at height 5 m, nothing announced at the top; **GIVEN** the bank's foot against the creature, **THEN** `returned(stuck)` and no landing. (AC-16, AC-41)
- [x] **GIVEN** a drop from 10.5 m above flat floor onto a creature 3.2 m tall, **THEN** one landing with height 10.5 (within 0.05), not 7.3. (AC-42, Movement's part; Hits' 40% charge is Hits' test)

---

## Implementation Notes

- The barring mark: read through the roster's narrow view handed at stage 9 (ADR-0018 D13); a test hands a fake that marks chosen bearers. If no such query exists on `RosterView`, log a lead ruling needed and use a `BarringView` base owned by this module, faked in `tests/support/fakes/`.
- The shove timer is per creature and resets when the party stops walking into it.

---

## Files

- `src/gameplay/movement/movement.gd`, `movement_state.gd`
- `tests/integration/movement/movement_creatures_test.gd`

---

## QA Test Cases

QL-STORY-READY: GAPS accepted (QA lens applied by the producer, 2026-12-14): AC-41 and AC-42 rest on ADR-0010 Validation 6, NOT MEASURED; if the walker's slide-off fails them, the defect is world-queries story 020's and this story reports it rather than working round it. Edge cases: two creatures pressed in one step; a creature that moves away during the delay.

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/movement/movement_creatures_test.gd`, must pass under `bash tests/run.sh`.
**Status**: [x] Created and passing: `bash tests/run.sh movement_creatures`: 10 passed, 0 failed (2026-12-14). `bash tests/run.sh movement`: 166 passed, 0 failed. `bash tests/run.sh world_query`: 265 passed, 0 failed.

- Seen failing: first the suite did not load (`barring` not a member of `MovementRig`'s Movement: `BarringView` not declared). With only the `BarringView` base and `_init`'s new argument in place (no behaviour): 4 passed, 6 failed (the creature was walked through at 5 m/s with no stop, nothing pressed through, the barring creature passed (feet z -49.7), standing inside a creature never eased out, the stuck case not returned). The four creature-top tests' walker part (AC-16's last part, AC-41's slide, AC-42) passed already on world queries story 020's walker; the stuck case failed on Movement's missing return.
- Deliberate break 1: the ease-out's ground test always true: `test_standing_still_inside_a_creature_0_5_m_from_a_ledge_is_eased_out_on_the_ground` failed (fell off the ledge, feet y 0.0, one `left_ground`); restored.
- Deliberate break 2: a shove time kept when the party stops walking into the creature: `test_stopping_before_shove_delay_starts_the_count_again` failed (passed to z -1.28, one `pressed_through`); restored.
- Deliberate break 3: the barring mark not read in the count: `test_a_barring_creature_walked_at_for_10_s_is_not_passed` failed (feet z -44.98); restored.
- Deliberate break 4: no return on the walker's STUCK: `test_a_barring_creature_against_the_banks_foot_returns_the_party_stuck_with_no_landing` failed (no `returned`, feet y 3.2, two landings); restored, 10 pass.
- `tools/ci/spine_check.sh` and `tools/ci/render_check.sh`: exit 0, nothing in this story's files; no em dashes. New `class_name`s `BarringView` and `FakeBarringView` (no clash; imported, `.uid` files kept).

### Build notes

Files: `src/gameplay/movement/movement.gd` (`_keep_pressed`, `_gap_to`, `_clip_bodies`, `_count_shoves`, `_ease_out`, `_stands_at`, `_return_stuck`; `_init` takes `barring: BarringView = null` last), `src/gameplay/movement/movement_state.gd` (`pressed`, `shove_ids`, `shove_times`), `src/gameplay/movement/barring_view.gd` (new, `@abstract class_name BarringView`: `bars_the_way(creature) -> bool`); tests: `tests/integration/movement/movement_creatures_test.gd` (10 tests), `tests/support/fakes/fake_barring_view.gd` (new), `tests/support/factories/movement_rig.gd` (`barring`, `add_creature`).

- The step: at its start, pressed creatures the party no longer touches leave the ignore list (the factor ends that step), and any creature not barring that overlaps the party joins it at once; `shove_factor` applies (once) while any is pressed. The walk plus push (plus the ease out when standing) is clipped by `MoverRegistry.clip_move` against other bodies before the walker (ADR-0010 Decision 3 step 4, Decision 8), at most 2 touches (`CLIP_ROUNDS`, so two creatures met together are both touched; the slide after the second is dropped). Each creature touched while `move` is held adds the step to its time; past `shove_delay` it is pressed and `pressed_through` is noted. A creature not walked into in a step starts from nothing. The world's loss read by rule 6's "never sticks" uses the unclipped walk, so a walk into a creature is dropped as a wall's is and eased again from 0 once pressed.
- QA edge cases: two creatures in one step (tested: each announced once, 1.75 m/s, not 0.35 squared); a creature that moves away during the delay is no longer touched, so its count starts again (the same path as `test_stopping_before_shove_delay_starts_the_count_again`).

Lead ruling needed: `RosterView` (ADR-0018 Decision 11) has no barring query. Built `BarringView` (`bars_the_way(creature: BearerId) -> bool`) owned by `src/gameplay/movement/`, handed as `Movement._init`'s last argument (`barring: BarringView = null`, null marking none); App's story 015 hands the roster's adapter, or ADR-0018 adds the query to `RosterView` and this base goes.
Lead ruling needed: `pressed_through` is announced only when a walk into a creature passes `shove_delay`. A creature the party already overlaps (one landing on or appearing on it, or the party standing inside one) is ignored at once with no announcement (no press was made). Say if those should announce too.
Lead ruling needed: "touching" a pressed creature is a flat gap under `CONTACT_SLACK` (0.001 m) and "overlapping" one over it inside; both, `SHOVE_TIME_SLACK` (1e-6 s), `CLIP_ROUNDS` (2) and the ease-out's 8 turns (`EASE_TURNS`, 45 degrees apart) are fixed in code as numerical floors and the search's shape, as `LOST_SPEED_MIN` is.
Lead ruling needed: the ease out (Edge Cases, "standing still while overlapping a creature") runs only On ground or On a mover, out of the creature the party is deepest in, along the first of 8 turns from straight away from it whose exit point has walkable ground the party can stand on within `step_height` under the middle line (one `ground_at`, gap radius 0, per turn tried: up to 8 queries a step, only while standing inside a creature). Not counted in TR-movement-018's per-step figures; story 014 should count them.
Lead ruling needed: on the walker's STUCK (a stopped creature-top carry, or the stuck overlap), Movement stands the body back on `last_ground` On ground with no fall, zeroes the walk and notes `returned(stuck)`, as a stand-in for story 011's return to safe ground, which replaces `_return_stuck`. AC-41's "returned to safe ground on the bank" is met through `last_ground` (the bank's edge).
Lead ruling needed (observation for world queries): with Movement's return removed (break 4), the walker left the body on the creature's top after STUCK and later reported two LANDED events there; Movement never leaves it there, so nothing is owed unless creatures (story 023) hit the same path.

---

## Dependencies

- Depends on: `production/epics/party-movement-and-view/story-007-announcements-in-the-order-they-happened.md`
- Other epics: world-queries-and-navigation story 020 (owed); stories 002 and 003 (`MoverRegistry`, `clip_move`; Complete).
- Unlocks: story 014.

## Lead rulings (2026-12-14, after build)

1. `BarringView` (`bars_the_way`) stays, owned by movement and handed as `Movement._init`'s last argument; App's story 015 hands the roster's adapter. If ADR-0018 later adds the query to `RosterView`, this base goes.
2. `pressed_through` is announced only when a walk into a creature passes `shove_delay`. An overlap the party did not press is ignored silently. Accepted.
3. `CONTACT_SLACK`, `SHOVE_TIME_SLACK`, `CLIP_ROUNDS` and `EASE_TURNS` as fixed numerical floors and search shape. Accepted.
4. The ease-out's up to 8 `ground_at` a step (only while standing inside a creature) are counted in story 014's per-step figures.
5. The STUCK return through `last_ground` is a stand-in; story 011's return to safe ground replaces `_return_stuck`.
6. The walker leaves a body on a creature's top after STUCK; Movement never does. World-queries story 023 checks creatures do not meet the same path.
