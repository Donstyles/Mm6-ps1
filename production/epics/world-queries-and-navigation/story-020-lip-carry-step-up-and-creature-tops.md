# Story 020: A foot on a lip is carried clear before falling, a wall met in the air is a step-up try, a creature's top is no landing (`stuck` with no room), and a step runs at most 4 rounds

> **Epic**: World queries, bodies and navigation
> **Status**: Complete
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

- [x] **GIVEN** a ledge whose top is y 1 for x < 0 and a floor at y 0 beyond, the party walking +x at 1 m/s, **WHEN** its middle line passes x 0, **THEN** `LEFT_GROUND` is appended once; while any part of the cylinder is over the ledge (feet x < 0.4) the feet stay at y 1.0 within 0.0001 and move +x at 4 m/s; the carry ends within 0.1 s of the middle passing the edge; then it falls and `LANDED` reports `height` 1.0 within 0.001 (from where the fall began).
- [x] **GIVEN** a body falling sideways at 3 m/s into a box whose top is 0.3 m above its feet at the touch, with room above, **THEN** the step-up try lands it on the box's top (`LANDED`, `ON_GROUND`); **GIVEN** a box top 0.5 m above the feet (over `step_height`), **THEN** no step up: it slides along the box's face and keeps falling; **GIVEN** the top of kind `deep_water`, **THEN** no step up.
- [x] **GIVEN** a creature body in the `MoverRegistry` (r 0.5, h 1.0, feet at y 0) under a falling party whose `last_ground` is 2 m to the side with open floor between, **THEN** the feet stop at y 1.0, `ON_CREATURE_TOP` is appended, no `LANDED` while on the top, the body stays `IN_AIR` and moves toward `last_ground`, then falls off and lands with its fall height counted from where the fall began; **GIVEN** walls round the creature so the carry is stopped while the creature is still under the middle, **THEN** `STUCK` is appended in that step. (Validation 6)
- [x] **GIVEN** a scripted scene that would turn a step from walk to air and back more than 4 times (a run down a flight of 0.5 m steps at 9 m/s in a 0.2 s step), **THEN** the step makes at most 4 rounds and ends after the fourth with the body in a valid state (not inside any shape: `overlap` false).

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

**Status**: [x] Created and passing: `bash tests/run.sh world_query_walker_air_contacts` gives 7 passed; `world_query_walker` (016 to 020) 47 passed; the whole `world_query` folder 229 passed (2026-12-14).

- **Seen failing**: against story 019's walker the new suite gave 4 passed, 3 failed (the step-up and both creature-top tests). The lip test and the two "no step up" tests passed against 019's seams; break B below is the lip test's seen-failing, break D the `cannot_stand` top's.
- **Deliberate breaks** (each restored, then 7 passed): A `ROUNDS_MAX` 5: the rounds test failed. B the carry at half `slide_speed`: the lip test failed. C no step-up try: the step-up test failed. D a step-up allowed onto `cannot_stand`: the deep water top test failed. E creature tops ignored: both creature tests failed. F no STUCK on a stopped carry: the walls test failed.
- **Older tests changed**: story 018's wide-gap test now expects the lip carry (4 m/s, no fall speed) in the 0.02 s handed on; story 019's creature test measures the kept 3 m/s once the body has fallen clear of the lip.
- **Validation 6 (first measure, on the fake)**: the creature-top carry behaved: the party stopped on the top at y 1.0, was carried toward `last_ground`, fell off and landed with height 3.0; with a wall in the way, STUCK. ADR-0010's fallback was not needed. Story 025 repeats it on a real space; party movement story 009 depends on it.

**Built** (`src/core/world_query/cylinder_walker.gd`): `step` runs up to `ROUNDS_MAX` (4) walk or air rounds, with time left after the fourth dropped (producer decision 10), and a read-only `rounds_last_step`. `_walk` and `_air_step` return the time they leave for another round. Also built: `_on_lip`, `_carry`, `_step_up`, `_creature_top` (registry `bodies_near` and `body_shape`, the moving body's own id left out), `_on_creature_top`, and `_flat_direction`. FELL_OUT, CANNOT_STAND and STUCK end the step.

- Lead ruling needed: a creature's top is met when the cast's bottom reaches it while the two cylinders overlap in plan (flat distance under the sum of the radii); "the creature still under the middle" (STUCK) is the flat distance from the middle to the creature's feet under the creature's radius. ON_CREATURE_TOP is appended when the body arrives on the top, not on each step it rests there.
- Lead ruling needed: a floor contact in the air reached within 2 `skin`s of drop is one the body already rests on (a lip or a creature's top), and reaching it costs no time and no move. Without this a body resting on a lip spends about 10 ms of each step falling its own 1 mm `skin` gap from rest (seen: the lip carry ran at 3.2 m/s, not 4, at 60 fps).
- Lead ruling needed: on a lip, "outward" is the flat direction from `last_ground` to the body (the flat velocity when they coincide). "Foot clear" is the middle being the radius plus `skin` past the lip's contact point along it. The body rests at the contact's height while carried, with no fall speed. A carry that finishes with time left hands that time to the next round, so a lip costs a round.
- Lead ruling needed: `LANDED.height` is clamped at 0, because a step-up landing in the air can end higher than the highest feet.
- Lead ruling needed: criterion 4's scene ("0.5 m steps at 9 m/s in a 0.2 s step") gives only 3 rounds, because a 0.5 m fall from rest takes 0.21 s. The test instead uses a scripted floor whose middle-line ground is missing on every other ask; that turns walk to air without end, and the step stops at exactly 4 rounds inside no shape.
- Not built: the QA edge case of two creatures side by side (the carry passing from one top to the next). Owed to a later story or to story 027.

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-019-air-step-falls-exactly.md`
- Unlocks: `production/epics/world-queries-and-navigation/story-021-cut-motion-carried-into-next-step.md`; party movement stories 006 and 009

## Lead rulings (2026-12-14, after build)

10. A creature top is met when the cast bottom reaches it with the cylinders overlapping in plan; STUCK when the middle is within the creature's radius; ON_CREATURE_TOP on arrival only. Accepted.
11. A floor contact within 2 `skin` of drop is already rested on, at no time cost. Accepted.
12. Lip "outward" runs from `last_ground` to the body; "foot clear" is radius plus `skin` past the contact; a finished carry costs a round. Accepted.
13. `LANDED.height` is clamped at 0. Accepted.
14. The 4-rounds test uses the scripted alternating floor. Accepted; criterion 4's example is wrong, and the test is the measure.
15. Two creatures side by side (carry from top to top) is owed to story 027.
