# Story 010: The party rides a mover exactly and turns with it, keeps its speed stepping off into the air, is pushed aside or reports the mover blocked, and is never left inside anything

> **Epic**: Party movement and the party view
> **Status**: Ready (starts when world-queries story 022 is Complete)
> **Layer**: Core (`src/gameplay/movement/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Rule 16 through ADR-0010 Decision 6 step 2: riding (`now * before.inverse() * feet`, the facing turned by the part's yaw), pushes by parts in `part_id` order along their flat displacement only, a part moving up or down onto the body blocked, every block told through `BlockReporter.report_blocked(part_id)`, and the carried speed kept In the air until the first touch. A mover above `platform_speed_max` logs one fault naming it. Parts are moved by a test owner through `PartMover` before Movement's step.

**GDD**: `design/gdd/party-movement-and-camera.md`, rule 16; AC-18.
**Requirement**: `TR-movement-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010 (Decision 6, Decision 7's `MASK_WORLD` on a mover); ADR-0004 (`w4_bodies` order: parts' owner, Movement, creature push, settle)
**ADR Decision Summary**: Only the parts' owner moves a part, through `PartMover`; Movement decides a body is blocked; the owner decides what the part does; no frame ends with a body inside a part; a blocked part may stop one frame's travel short.
**ADR Version**: ADR-0010 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: parts are server static bodies moved with `body_set_state`, never kinematic (`AnimatableBody3D` is one tick late).

**Control Manifest Rules (Core, World queries)**:
- Required: a part's body is moved only by its owner, through `PartMover.move_part`. (ADR-0010 D6)
- Forbidden: moving a part by changing its layer or as a kinematic body. (ADR-0010 D6)

---

## Acceptance Criteria

- [ ] **GIVEN** the party standing on a lift rising at 2 m/s, a platform sliding at 3 m/s and one turning at 30 deg a second, each for 3 s, **THEN** it is within 0.02 m of its place on each and on the third its facing has turned 90 deg. (AC-18)
- [ ] **GIVEN** a walk off the sliding platform over a drop, **THEN** its speed over the ground as it leaves includes the platform's 3 m/s, until the first touch of ground. (AC-18)
- [ ] **GIVEN** a platform closing on a wall with the party between and free floor beside, **THEN** the party is moved aside and is never inside anything; **GIVEN** no free floor, **THEN** `report_blocked` names the part within one step of touching and the party is never inside anything; **GIVEN** a platform at 8 m/s, **THEN** the party stays on and one fault names that platform. (AC-18)

---

## Files

- `src/gameplay/movement/movement.gd`
- `tests/integration/movement/movement_riding_test.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Each run twice with identical logs (ADR-0010 Validation 5). Edge cases: two parts pushing at once (taken in `part_id` order); a lift rising into a roof with the party on it (blocked).

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/movement/movement_riding_test.gd`, must pass under `bash tests/run.sh`.
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/party-movement-and-view/story-006-steps-slopes-falls-and-gaps.md`
- Other epics: world-queries-and-navigation story 022 (riding and part pushes; owed); stories 005 and 006 (`PartMover`, `BlockReporter`; Complete).
- Unlocks: story 014.
