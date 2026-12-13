# Story 008: `WorldQuery` is whole: its five questions, masks and records, and a `FakeWorldQuery` that answers from scripted shapes and counts each kind of call

> **Epic**: World queries, bodies and navigation
> **Status**: Complete
> **Layer**: Foundation (`src/core/world_query/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Sound story 005 made `WorldQuery` with only `ray` and a short `RayHit`; `FakeWorldQuery` answers one scripted yes or no. Every later story of this epic, and the walker's unit tests, need the whole base: `ray`, `sweep`, `overlap`, `ground_at`, `cell_state`, `fall_out_height`, the three masks and the full records (ADR-0010 Decision 2, Key Interfaces), and a fake that answers from scripted planes, boxes and parts in plain arithmetic and counts calls by kind.

**GDD**: `docs/architecture/architecture.md` (§ 6.6, § 13.3). Platform module, no system GDD.
**Requirement**: none of this module's own. Serves `TR-hits-007`, `TR-sound-008` (the base they ask through).
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation; ADR-0005: State and dependency injection
**ADR Decision Summary**: ADR-0010 Decision 1: `MASK_PARTS` 2, `MASK_WORLD` 3, `MASK_BODY` 7. Decision 2 and Key Interfaces: `@abstract class_name WorldQuery extends RefCounted`, no state, no `_init` parameters; `HitKind { STATIC, PART, NOT_LOADED }`, `CellState { NOT_LOADED, LOADING, QUERYABLE }`; records `RayHit`, `SweepHit`, `GroundHit` caller-owned and reused, every field typed. `FakeWorldQuery` (`tests/support/fakes/`) answers from scripted planes, boxes and parts and counts calls by kind. ADR-0005: every base a module holds has a fake.
**ADR Version**: ADR-0010 2026-12-13; ADR-0005 2026-12-12
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `@abstract` class and methods (4.5); an override of an `@abstract` method keeps its typed return (4.7). `ADR-0008`'s `CellStates` names `WorldQuery.CellState`, so the enum stays on this base.

**Control Manifest Rules (Core, World queries)**:
- Required: `WorldQuery` is the one way to ask the world; NOT_LOADED counts as a wall. (ADR-0010 D2)
- Required: only an overlap test asks about overlap. (ADR-0010 Guidelines)
- Guardrail: results into caller-owned `out` records. (ADR-0010 D2)

---

## Acceptance Criteria

- [x] **GIVEN** a `FakeWorldQuery` scripted with a floor plane at y 0 and a 1 m box at (2, 0, 0), **WHEN** a ray is cast down onto the floor, a cylinder r 0.4 h 1.8 is swept along +x, an overlap is asked inside the box and `ground_at` is asked over the floor, **THEN** each answers by plain arithmetic (the ray at fraction 0.5 with normal up; the sweep's safe fraction stopping the cylinder short of the box; overlap true; ground at height 0), and the fake's counts read 1 ray, 1 sweep, 1 overlap, 1 ground.
- [ ] **GIVEN** the existing Sound tests that use `FakeWorldQuery` and `NoWorldQuery`, **WHEN** the suite runs after the base gains its methods, **THEN** they pass unchanged.

---

## Implementation Notes

- Extend `src/core/world_query/world_query.gd` and `ray_hit.gd`; add `sweep_hit.gd`, `ground_hit.gd` (with `copy_from`), and the `MASK_PARTS`, `MASK_BODY` constants. Keep the existing doc comments' references to Sound story 005.
- `NoWorldQuery` (`src/app/stand_ins/`) must implement the new abstract methods to stay loadable: every query reports no hit, `cell_state` QUERYABLE, `fall_out_height` -INF. It is deleted by story 014.
- Extend `tests/support/fakes/fake_world_query.gd` without breaking its present `hit`, `kind`, `rays` fields (Sound's tests set them). Scripted parts carry a `part_id` and ground kind; the fake's arithmetic is upright-cylinder against plane and axis-aligned box only.
- The start rule and gap rule are the real query's (stories 009, 011); the fake scripts results directly where a walker test needs them.

---

## Out of Scope

- Story 009 onward: `PhysicsWorldQuery`.

---

## Files

- `src/core/world_query/world_query.gd`, `ray_hit.gd`, `sweep_hit.gd`, `ground_hit.gd`
- `src/app/stand_ins/no_world_query.gd`
- `tests/support/fakes/fake_world_query.gd`
- `tests/unit/world_query/world_query_fake_test.gd`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/world_query/world_query_fake_test.gd`, must exist and pass under `bash tests/run.sh`, with the whole existing suite still passing.

**Status**: [x] Created, `world_query_fake_test.gd` 11 of 11 passing; `world_query_stand_in_test.gd` (1 test) fails until the `NoWorldQuery` change below lands

---

## Dependencies

- Depends on: none in this epic (it can be built beside story 002).
- Other epics: Sound story 005 made the present base (done).
- Unlocks: stories 009 to 012 and 016 to 024 of this epic; `production/epics/hits/story-013-reach-in-the-world-height-sight-untouchable.md` (with story 014)

## Completion Notes (2026-12-13, In Progress)

- Seen failing first: `SCRIPT ERROR: Parse Error: Cannot find member "MASK_PARTS" in base "WorldQuery".` and `Could not find type "SweepHit"`. While building, a typed-loop fault in the fake gave real failures (`line 46: the safe fraction stops short of the contact (1.000000)`, `line 49: expected Vector3(-1, 0, 0), got Vector3(0, 0, 0)`); fixed. Then broken on purpose (corner columns removed, part sort removed): `line 67: expected true` (round corner), `line 115: expected [&"lift_a", &"lift_b"], got [&"lift_b", &"lift_a"]`. Restored: 11 of 11 pass.
- Built: `WorldQuery` with `CellState`, `MASK_PARTS` 2, `MASK_BODY` 7 and `sweep`, `overlap`, `ground_at`, `cell_state`, `fall_out_height`; `RayHit` gains `part_id`, `body`, `face_index`, `ground_kind`, `started_inside`; new `SweepHit`, `GroundHit` (with `copy_from`). `FakeWorldQuery` keeps `hit`, `kind`, `rays` (Sound's script wins when `hit` is set) and answers otherwise from `add_plane`, `add_box` (layer 1 or 3) and `add_part` (layer 2, `part_id`, ground kind) by upright-cylinder arithmetic with rounded box corners; counts `rays`, `sweeps`, `overlaps`, `grounds`, `cell_asks`, `fall_out_asks`; scripts `cell`, `fall_out`, `ground_script`; `skin` 0.001 for the safe fraction.
- **Why In Progress**: `src/app/stand_ins/no_world_query.gd` is outside this builder's bounds, so it was not edited. ADR-0010 makes the five new methods `@abstract`; with that, `NoWorldQuery` does not parse and App, Sound and every booting test break. Interim: the five new base methods carry a body that `push_error`s ("... is abstract") and answers no hit. Lead change, in order: (1) replace `src/app/stand_ins/no_world_query.gd` with the draft builder supplied (every query no hit, `cell_state` QUERYABLE, `fall_out_height` -INF); (2) in `src/core/world_query/world_query.gd` mark those five `@abstract`, drop their bodies and the "Interim" doc lines. Then `tests/unit/world_query/world_query_stand_in_test.gd` passes and the story closes.
- AC 2: Sound's FakeWorldQuery tests pass unchanged (tests/unit/sound 118 of 119; the one failure is the shipped-data "no schema claims it" line from story 001's pending App line).

### Lead note (2026-12-13)

The stand-in change in `src/app/stand_ins/no_world_query.gd` was outside the builder's files and its write was refused; it waits on the owner's yes. Until then the five new `WorldQuery` methods keep their interim bodies, and `tests/unit/world_query/world_query_stand_in_test.gd` is held back (not committed) so the suite stays green.

### Owner's yes and close (2026-12-13)

The owner said "Yes" to updating `src/app/stand_ins/no_world_query.gd`. The lead put the builder's draft in place (every query no hit, every cell QUERYABLE, `fall_out_height` -INF), gave the five new `WorldQuery` methods `@abstract` back as ADR-0010 says, removed their interim bodies and doc lines, and committed `tests/unit/world_query/world_query_stand_in_test.gd`, which now passes. Status: Complete.
