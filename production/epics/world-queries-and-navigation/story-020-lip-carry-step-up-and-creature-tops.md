# Story 020: A foot on a lip is carried clear before falling, a wall met in the air is a step-up try, a creature's top is no landing (`stuck` with no room), and a step runs at most 4 rounds

> **Epic**: World queries, bodies and navigation
> **Status**: Ready
> **Layer**: Core (`src/core/world_query/`)
> **Type**: Logic
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

The air step's three contact cases besides a plain landing, and the bound on rounds. A flat cylinder dropped at once past an edge sinks into the ledge, so once its middle is past the edge it is carried outward at `slide_speed` until its foot is clear, then falls (the coordinator's design change, TR-movement-021). A wall met in the air is first tried as a step up. A creature's top is not ground: the body stays In the air and is carried toward where it last stood; with no room it is returned `stuck` (ruling R71; NOT MEASURED, Validation 6). Party movement stories 006 and 009 wait on this story.

**GDD**: `docs/architecture/architecture.md` (§ 6.6). Platform module, no system GDD; the rules are `design/gdd/party-movement-and-camera.md` rules 9, 11 and 14, and Edge Cases "Gaps".
**Requirement**: none of this module's own. Serves `TR-movement-021`, `TR-movement-009` (a creature's top is not ground), `TR-movement-006`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: Decision 4: floor contact with nothing under the middle (a foot on a lip): the body has left the ground; it is carried outward, away from where it last stood, at `slide_speed`, until its foot is clear of the lip (at most `body_radius`, so within 0.1 s), then falls; its height counts from where the fall began. Wall contact: first a step-up try (the far side within `step_height` above the feet, with room, not `cannot_stand`); walkable ground there is a landing; otherwise slide along the wall. A creature's top (rule 14): the feet stop on it, the body stays In the air and is carried toward where it last stood on ground; if that motion is stopped while the creature is still under the middle, the body is returned with `stuck` (R71). Decision 3: a step runs at most 4 walk or air rounds (fixed in code, Decision 14). Risks: fallback "return with `stuck` on any creature-top contact" if Validation 6 fails.
**ADR Version**: ADR-0010 2026-12-13 (amendments to the sixth, 2026-12-14)
**ADR status check**: Accepted. Unit tests on `FakeWorldQuery` and a real `MoverRegistry`. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none here (no engine API). The creature-top slide is NOT MEASURED in the probes; this story is its first measurement (Validation 6, on the fake).

**Control Manifest Rules (Core, World queries)**:
- Required: the party's body moves by `CylinderWalker` in pieces (3 slides, 4 rounds). (ADR-0010 D3)
- Required: the party and creatures live in `MoverRegistry` as cylinders and never block rays. (ADR-0010 D8)

---

## Acceptance Criteria

*From ADR-0010 Decisions 3 and 4, and Validation 6 (on the fake; story 025 repeats the lip on a real space). Party knobs as story 016, `slide_speed` 4.*

- [ ] **GIVEN** a ledge whose top is y 1 for x < 0 and a floor at y 0 beyond, the party walking +x at 1 m/s, **WHEN** its middle line passes x 0, **THEN** `LEFT_GROUND` is appended once; while any part of the cylinder is over the ledge (feet x < 0.4) the feet stay at y 1.0 within 0.0001 and move +x at 4 m/s; the carry ends within 0.1 s of the middle passing the edge; then it falls and `LANDED` reports `height` 1.0 within 0.001 (from where the fall began).
- [ ] **GIVEN** a body falling sideways at 3 m/s into a box whose top is 0.3 m above its feet at the touch, with room above, **THEN** the step-up try lands it on the box's top (`LANDED`, `ON_GROUND`); **GIVEN** a box top 0.5 m above the feet (over `step_height`), **THEN** no step up: it slides along the box's face and keeps falling; **GIVEN** the top of kind `deep_water`, **THEN** no step up.
- [ ] **GIVEN** a creature body in the `MoverRegistry` (r 0.5, h 1.0, feet at y 0) under a falling party whose `last_ground` is 2 m to the side with open floor between, **THEN** the feet stop at y 1.0, `ON_CREATURE_TOP` is appended, no `LANDED` while on the top, the body stays `IN_AIR` and moves toward `last_ground`, then falls off and lands with its fall height counted from where the fall began; **GIVEN** walls round the creature so the carry is stopped while the creature is still under the middle, **THEN** `STUCK` is appended in that step. (Validation 6)
- [ ] **GIVEN** a scripted scene that would turn a step from walk to air and back more than 4 times (a run down a flight of 0.5 m steps at 9 m/s in a 0.2 s step), **THEN** the step makes at most 4 rounds and ends after the fourth with the body in a valid state (not inside any shape: `overlap` false).

---

## Implementation Notes

- The lip case is a floor contact in the air whose `ground_at` (0.05 m down, gap rule on) misses on the middle line. "Outward" is the flat direction from `last_ground` to the feet; "foot clear" is the flat distance past the contact edge reaching the radius.
- A creature's top is read from the registry (`bodies_near` round the middle, then `body_shape`), never from the engine: bodies are not in it (Decision 8). The moving body's own id is left out.
- The step-up try is a `sweep` up by at most `step_height`, then forward, then `ground_at`; walkable ground found there is a landing.
- **Producer decision (2026-12-14), technical director may revise**: time left after the fourth round is dropped, not carried; only story 021's cuts (`pieces_max` and the ray cap) carry motion into the next step.
- If the creature-top slide misbehaves on the fake, use ADR-0010's fallback (return with `stuck` on any creature-top contact) and say so in the completion notes; party movement story 009 depends on the outcome.

---

## Out of Scope

- Story 021: carry-over. Story 022: parts. Story 025: the lip and stairs on a real space. Pressing through creatures (`shove_delay`): party movement story 009.

---

## Files

- `src/core/world_query/cylinder_walker.gd`
- `tests/unit/world_query/world_query_walker_air_contacts_test.gd` (new)

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, no agent spawned, 2026-12-14). Gap accepted: the creature-top behaviour has no probe figure (NOT MEASURED); this story's test is its first measure. Edge cases the criteria cover: a riser at, under and over `step_height` in the air; a `cannot_stand` top; no room on a creature. Edge case the builder adds: two creatures side by side under the middle (the carry passes from one top to the next and still ends `STUCK` or off).

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/world_query/world_query_walker_air_contacts_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-019-air-step-falls-exactly.md`
- Unlocks: `production/epics/world-queries-and-navigation/story-021-cut-motion-carried-into-next-step.md`; party movement stories 006 and 009
