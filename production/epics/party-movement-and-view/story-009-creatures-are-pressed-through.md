# Story 009: A creature is solid to the party, then pressed through after `shove_delay`; a barring creature is always a wall; a creature's top is no landing and the party slides off toward where it came from

> **Epic**: Party movement and the party view
> **Status**: Ready (starts when world-queries story 020 is Complete)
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

- [ ] **GIVEN** an ordinary stand-in creature 1.0 m across, **WHEN** the party walks straight at it, **THEN** it is stopped for 0.25 s, then passes through at 1.75 m/s, `pressed_through` is announced once with that creature, and it is at full speed again within `accel_time` of leaving it. (AC-16)
- [ ] **GIVEN** six creatures in a closed ring, middles 1.0 m from the party's middle, **THEN** the party is outside within 3 s of walking at it; **GIVEN** a creature marked barring, walked at for 10 s, **THEN** not passed; **GIVEN** the party standing still inside a creature 0.5 m from a ledge, **THEN** within 2 s it no longer overlaps and has not left the ground. (AC-16, AC-32)
- [ ] **GIVEN** a walk off a 1 m ledge onto a creature, **THEN** it slides off toward the ledge and is on the floor within 2 s; **GIVEN** a barring creature 3.2 m tall below a bank 5 m above the road and a landing on the far half of its top, **THEN** it ends on the road on the bank's side, one landing at height 5 m, nothing announced at the top; **GIVEN** the bank's foot against the creature, **THEN** `returned(stuck)` and no landing. (AC-16, AC-41)
- [ ] **GIVEN** a drop from 10.5 m above flat floor onto a creature 3.2 m tall, **THEN** one landing with height 10.5 (within 0.05), not 7.3. (AC-42, Movement's part; Hits' 40% charge is Hits' test)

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
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/party-movement-and-view/story-007-announcements-in-the-order-they-happened.md`
- Other epics: world-queries-and-navigation story 020 (owed); stories 002 and 003 (`MoverRegistry`, `clip_move`; Complete).
- Unlocks: story 014.
