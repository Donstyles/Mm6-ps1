# Story 019: The air step falls exactly, `landed(height, speed)` is exact, `cannot_stand` ground is no landing, and feet below the fall-out height report `FELL_OUT`

> **Epic**: World queries, bodies and navigation
> **Status**: Complete
> **Layer**: Core (`src/core/world_query/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Rule 11 and formula 5. In the air a step integrates the fall exactly, moves the body by one `sweep` with up to 3 slides, and on floor contact with ground on the middle line lands: `LANDED` with the exact height and speed. A `cannot_stand` floor is no landing (`CANNOT_STAND`, no fall harm). Feet below `WorldQuery.fall_out_height()` report `FELL_OUT`. Hits hears the landing in `w4_bodies` and charges it in `w4_landings` (ADR-0004). Party movement stories 006, 008 and 011 wait on this story.

**GDD**: `docs/architecture/architecture.md` (§ 6.6). Platform module, no system GDD; the rules are `design/gdd/party-movement-and-camera.md` rules 11 and 17, formula 5.
**Requirement**: none of this module's own. Serves `TR-movement-006`, `TR-movement-008` (a fall onto deep water is no landing), `TR-movement-012` (`fell_out`, `cannot_stand`), `TR-behaviour-014`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0010 Decision 4: with `v0` the fall speed at the step's start, `t1 = clamp((fall_speed_max - v0) / fall_accel, 0, dt)`, drop `v0 t1 + fall_accel t1^2 / 2 + fall_speed_max (dt - t1)`, speed after `min(v0 + fall_accel dt, fall_speed_max)`. The motion is one `sweep` with up to 3 slides. Floor contact with ground on the middle line (`ground_at` 0.05 m down, gap rule on) is the landing: `height` = highest feet since leaving the ground less the landing feet; `speed` = `min(sqrt(v0^2 + 2 fall_accel d), fall_speed_max)`, `d` the drop in this step to the touch. On `cannot_stand` ground: no landing, the body returned with `cannot_stand`. Decision 9: feet below `fall_out_height()` report `FELL_OUT`; creatures fall with no steering. ADR-0004 Decision 2: `dt` is the frame's `world_step`, at most `max_world_step` (0.10 s, range to 0.20 s); Hits charges landings in `w4_landings`.
**ADR Version**: ADR-0010 2026-12-13 (amendments to the sixth, 2026-12-14); ADR-0004 2026-12-12 (amended 2026-12-13)
**ADR status check**: Accepted, both. Unit tests on `FakeWorldQuery`. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none here (no engine API).

**Control Manifest Rules (Core, World queries)**:
- Required: the party's body moves by `CylinderWalker` in pieces (3 slides, 4 rounds). (ADR-0010 D3)
- Required: query results go into caller-owned `out` records; no allocation in the query hot path. (ADR-0010 D2)

---

## Acceptance Criteria

*From ADR-0010 Decision 4, Decision 9 and P4's figures. `fall_accel` 22, `fall_speed_max` 30 (movement GDD).*

- [x] **GIVEN** a body `IN_AIR` with nothing below it, **WHEN** one step runs with `v0` 0 and `dt` 0.1, **THEN** the feet drop 0.11 m within 0.000001 and `fall_speed` is 2.2; **WITH** `v0` 29, **THEN** the drop is 2.977273 within 0.000001 and `fall_speed` 30; **WITH** `v0` 30, **THEN** 3.0 and 30.
- [x] **GIVEN** a body leaving a 5 m ledge (`highest_feet` 5, `v0` 0) over a floor at y 0, **WHEN** it falls at step lengths 1/240, 1/60, 1/30, 0.1 and 0.2 s, **THEN** at each exactly one `LANDED` is appended with `height` 5.0 within 0.001 and `speed` 14.832 within 0.01, and `where` is `ON_GROUND`; **GIVEN** 20 m, **THEN** 20.0 within 0.001 and 29.665 within 0.01.
- [x] **GIVEN** the same 5 m fall onto a floor of kind `deep_water` (`cannot_stand`), **THEN** no `LANDED` is appended, exactly one `CANNOT_STAND` is, and the feet rest at the contact.
- [x] **GIVEN** `FakeWorldQuery.fall_out` -10 and no floor, **WHEN** a body falls from y 0, **THEN** `FELL_OUT` is appended once, in the step whose feet first go below -10, and that step makes no further move or round; **AND GIVEN** `fall_out` -INF (no place held), **THEN** no `FELL_OUT` ever.
- [x] **GIVEN** `BodyKnobs.steer_in_air` false (a creature) leaving the ground at 3 m/s, **WHEN** steps are handed a different flat velocity in the air, **THEN** the flat motion stays the 3 m/s it left with; **GIVEN** the party (`steer_in_air` true), **THEN** the flat motion is the handed velocity (Movement applies `air_control`).

---

## Implementation Notes

- The drop and the speed follow the formulas exactly (Decision 14: the exact fall is fixed in code). `highest_feet` is kept from when the body left the ground; `d` is the drop from this step's start to the touch, from the sweep's safe fraction.
- **Producer decision (2026-12-14), technical director may revise**: the flat velocity a body left the ground with is kept in `WalkerState.carried` for a creature (`steer_in_air` false), and used in the air in place of the handed velocity; for the party the handed velocity is used, because Movement already eases it at `air_control` (party movement story 006). `carried` for a mover's velocity is story 022's and adds to either.
- A wall in the air simply slides here (up to 3 slides); the step-up try, the foot on a lip and a creature's top are story 020's.
- `FELL_OUT` and `CANNOT_STAND` end the step; Movement returns the party (party movement story 011), Creature behaviour kills a creature (rule 37).

---

## Out of Scope

- Story 020: lip carry, step-up try, creature's top, the 4-round cap. Story 022: landing on a moving part (its downward speed taken off). Story 026: P4 on a real space. Hits' charge in `w4_landings`: the hits epic.

---

## Files

- `src/core/world_query/cylinder_walker.gd`
- `tests/unit/world_query/world_query_walker_fall_test.gd` (new)

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, no agent spawned, 2026-12-14). Edge cases the criteria cover: reaching `fall_speed_max` inside a step (`v0` 29); already at it; a landing in the first and in a later step; no place held. Edge case the builder adds: a landing exactly at the step's end (safe fraction 1 then ground 0.05 m down) is still one `LANDED`.

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/world_query/world_query_walker_fall_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: `bash tests/run.sh world_query_walker_fall` gives 11 passed; `world_query_walker` (016 to 019) 40 passed; the whole `world_query` folder 222 passed (2026-12-14).

- **Seen failing**: against story 018's walker (the air step a seam that only recorded its time) the new suite gave 0 passed, 11 failed.
- **Deliberate breaks** (each restored, then 11 passed): A the drop without the half (`accel t1^2`): 4 failed. B no cap inside the step (`t1 = dt`): 2 failed (the `v0` 29 and 30 cases). C FELL_OUT on every step below the height: the once test failed. D a `cannot_stand` landing allowed: the deep water test failed. E a creature steering in the air: the creature test failed. F the landing speed taken as the step's start speed: the 5 m and 20 m landing tests failed.
- **Story 018's test changed**: `test_a_wide_gap_walked_onto_from_its_edge_leaves_the_ground_once` read the state the air seam left; with the air step real, the 0.02 s handed over now moves the body on 0.1 m and gives it 0.44 m/s of fall, and the test asserts that.

**Built** (`src/core/world_query/cylinder_walker.gd`): `_air_step` (the exact fall, one sweep from the feet plus `skin` with up to 3 casts, a floor contact (normal y above 0.05) asking `ground_at` from 0.01 m above to 0.05 m below the contact with the gap rule, a wall turning the rest along its flat normal), `_land` (LANDED with `height` = `highest_feet` less the landing feet and `speed` = `min(sqrt(v0^2 + 2 accel d), max)`, Sliding on steep ground, `last_ground` set; `cannot_stand`: CANNOT_STAND and no LANDED), FELL_OUT, and `carried` set to the leaving velocity for a creature. Seams for story 020: `_on_lip` (keeps the flat part of the rest until the lip carry), the wall's step-up try, creature tops, and the round's time left after a landing (dropped until rounds).

- Lead ruling needed: after CANNOT_STAND the body is left `ON_GROUND` with its feet at the contact on the `cannot_stand` ground and `state.ground` that hit, for Movement (or Creature behaviour) to return or kill it. Left `IN_AIR` it would report CANNOT_STAND again every step; `ON_GROUND` there its walk is undone piece by piece (a wall) until returned. The ADR-0010 probe returned the body to `last_ground` itself.
- Lead ruling needed: FELL_OUT is appended when the step started with the feet at or above `fall_out_height()` and ended below it, so a body left falling below the height reports it once. The walker does not stop stepping it; its owner returns or removes it.
- Lead ruling needed: a floor contact in the air is one whose normal's y is above 0.05 (the P1 probe's figure, `FLOOR_NORMAL_Y`); any other contact is a wall. ADR-0010 Decision 4 names floor and wall contacts without a number.

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-018-each-pieces-ground-and-sliding.md`
- Unlocks: `production/epics/world-queries-and-navigation/story-020-lip-carry-step-up-and-creature-tops.md`; party movement stories 006, 008, 011

## Lead rulings (2026-12-14, after build)

7. After CANNOT_STAND the body is left ON_GROUND at the contact; the owner returns it. Accepted.
8. FELL_OUT is reported once, on the step that crosses `fall_out_height()`; the owner removes the body. Accepted.
9. An air contact is a floor when `normal.y > 0.05`, else a wall. Accepted; ADR-0010 Decision 4 gets this number at its next revision.
