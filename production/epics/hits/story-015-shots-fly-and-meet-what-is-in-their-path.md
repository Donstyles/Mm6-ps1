# Story 015: A shot lands on the world clock at its contact distance, passes creatures it may not harm, and is spent on a wall or at its range

> **Epic**: Hits, damage and defence
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rule 8 in a test place: a shot moves at its speed on the world clock and resolves where its padded path first meets a receiver it may harm; it passes through a creature of its own side and a dead one; a wall spends it with a whiff at that place; with nothing in the way it is spent at its range. The time to land holds at Game flow's step limit.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rule 8; AC-11, AC-12)
**Requirement**: `TR-hits-004`, `TR-hits-020`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0010 Decision 10: one `ray` and one `bodies_along` per shot per step, the first by fraction; shots run after `w4_bodies`. Decision 11: a shot's answer comes in `w4_shots`, one frame after the hit. ADR-0004: `max_world_step` is Game flow's step limit.
**ADR Version**: ADR-0010 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: ADR-0010 P7: a ray starting on a surface hits at its start; one inside a closed part box hits its exit face.

**Control Manifest Rules (Feature, Hits)**:
- Required: steps: `step_shots` in w4_shots. (ADR-0004 D2)

---

## Acceptance Criteria

*From Hits AC-11 and AC-12 (rule 8):*

- [x] **GIVEN** a stand-in creature 10 m ahead, middle to middle, **WHEN** a hero looses a shot of speed 20 m/s, radius 0.1 m, drop 0 and range 30 m from the party's middle, 0.9 m above its feet, straight at the creature's middle, **THEN** it resolves on the creature 0.4775 s later on the world clock (contact at 10 - 0.35 - 0.1 = 9.55 m along its path). The same holds when every step of the world clock is at Game flow's step limit.
- [x] **GIVEN** creature A 10 m from the party with creature B standing between them and a dead creature lying beyond B, **WHEN** A looses a shot at the party, **THEN** it resolves on the party. **GIVEN** a wall 5 m along a shot's path, **THEN** it is spent there and a whiff is announced with that place. **GIVEN** a shot of range 30 m with nothing in its path, **THEN** it is spent at 30 m.

---

## Implementation Notes

- Landing time is taken within the step by the contact fraction, so it does not depend on step size (times to within one step of the world clock).
- The last-Down shot (ADR-0018 Decision 4, `HitsRules.last_down`) is part of rule 14 and is unit-tested here alongside.

---

## Out of Scope

- Story 027: the place carried by "strike resolved". Story 017: Stopped.

---

## Files

- `src/gameplay/hits/hits.gd`, `src/gameplay/hits/hits_rules.gd`
- `tests/integration/hits/hits_shots_in_place_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/hits/hits_shots_in_place_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: `tests/integration/hits/hits_shots_in_place_test.gd` (8 tests), with `tests/unit/hits/hits_last_down_test.gd` (6 tests)

---

## Dependencies

- Depends on: `production/epics/hits/story-012-shots-in-flight-keep-their-strike.md`, `production/epics/hits/story-013-reach-in-the-world-height-sight-untouchable.md`
- Unlocks: `production/epics/hits/story-018-the-same-fight-at-three-step-rates.md`, `production/epics/hits/story-027-where-falls-are-charged-and-what-is-told.md`, `production/epics/hits/story-032-a-poison-tick-comes-before-a-shot.md`, `production/epics/hits/story-034-one-busy-frame-is-bounded.md`

## Completion Notes (2026-12-13, Complete)

- Seen failing first (all three test files written before any code):
  - `tests/unit/hits/hits_last_down_test.gd:13`, `:18`, `:23`: `SCRIPT ERROR: Parse Error: Static function "last_down()" not found in base "HitsRules".`; `:27`, `:35`, `:39`, `:40`: the same for `shot_contact_time()`.
  - `tests/integration/hits/hits_shots_in_place_test.gd:87`: `SCRIPT ERROR: Invalid call. Nonexistent function 'whiff_place' in base 'RefCounted (Hits)'.` (the wall and range cases), and `line 273: the shot stopped at the party in that frame expected 1, got 0` (the last-Down shot).
  - AC-11's two timing cases and AC-12's "passes its own side and the dead" case passed at their first run: story 012 built the sweep and story 014 the sides. The breaks below, and story 012's own, prove them.
- Broken on purpose after green, each caught, then restored:
  - the whiff's place taken at the step's end, not by the contact fraction: `line 214: spent 5 m along expected 5.0 within 0.001, got 6.0`, `line 215: at the wall's face`. The wall case first ran at 1/60 s, where 5 m falls exactly on a step's end and this break was missed. It now runs at the step limit, where the wall falls mid-step.
  - `last_down` answering the first slot seen: unit `line 18`, `line 23: expected 3, got 0`; integration `line 279: ... expected "hero 3", got "hero 0"`.
  - the went-down list not tied to its frame: `line 296: no hero Standing and none went Down this frame: it flies on expected 0, got 1`.
  - no last-Down stop at the party: `line 274`.
  - the contact fraction not held to 0 to 1: unit `line 39: never past the step expected 1.1 ..., got 1.15`, `line 40`.
  - Not caught by a test: the slot-order sort of one strike's downed heroes in `_note_downs` (a direct strike naming heroes out of slot order). A strike on `all` already applies in slot order.
- Built:
  - `hits_rules.gd` (pure): `shot_contact_time(age, step_time, fraction)` (rule 8: a contact's time within its step by the fraction, held to 0 to 1) and `last_down(went_down_this_frame)` (rule 14; ADR-0018 Decision 4: the last slot in the order seen, -1 for none, no draw).
  - `hits_store.gd`: `heroes_down` (hero slots whose `HarmTaken.went_down` Hits saw, in order, each strike's in slot order) and `heroes_down_frame`, emptied by `clear()`.
  - `hits.gd`: `whiff_place()` (rule 26's "and where"). A shot spent on the world takes its place at `shot_contact_time` along its path, one spent at its range the range's end; a reach whiff gives the striker's feet, a burst its centre. `_note_downs` keeps the heroes each strike put Down. A shot meeting the party with no hero Standing stops there only when a hero went Down this frame, and touches `HitsRules.last_down`'s hero for nothing (quality NONE, harm 0, no draw, no "take harm", no stagger); from the next frame it flies on.
  - `tests/integration/hits/hits_shots_in_place_test.gd` (8 tests: AC-11 at 1/60 s and at Game flow's `max_world_step`, read from `FlowFactory.tuning()`; AC-12's three cases plus a hero's shot passing a dead creature of a side it harms; the last-Down shot and the next frame) and `tests/unit/hits/hits_last_down_test.gd` (6 tests).
- No new knob and no new `src/` class. Nothing in `src/app/` or `src/core/world_query/` changed.
- Lead ruling needed:
  1. **A whiff's place.** ADR-0006's `whiffed(blow: Strike)` row (and the signature check in `src/app/wiring_catalogue.gd`) carries no place, but rule 26 and AC-12 say a spent shot's whiff is announced "and where". Built as `Hits.whiff_place()`, read by a `whiffed` listener during that burst, on `Hits` only (not the `StrikeSink` base). A later ADR edit may prefer `whiffed(blow, place)`; the catalogue row and Combat presentation would then change together.
  2. **"Lands 0.4775 s later on the world clock"** is tested as: the issuer is answered in the step whose span holds 0.4775 s, at 1/60 s and at the step limit (the Implementation Notes' "to within one step"). The contact time itself is `shot_contact_time`; it fixes the whiff's place now and can fix `HitResult.place` in story 027.
  3. **The last-Down shot's hit** reads rule 27's "touched, takes nothing": quality NONE, harm 0, `hero_odds` 1, no draw. Only heroes are kept in the went-down list here; rule 27 for a creature that died earlier in the frame (AC-56) is story 029's, which can widen the list to `BearerId`s as ADR-0018 Decision 4 says.
  4. AC-12's dead creature lies between B and the party; a creature's shot would pass it by side alone, so a second case (a hero's shot past a dead hostile creature) proves the "dead" part.

## Lead rulings (2026-12-14)

1. **Where a whiff happened:** `Hits.whiff_place()`, read during the whiff announcement, is accepted. ADR-0006's `whiffed(blow: Strike)` keeps its signature and the wiring catalogue is unchanged. A listener that needs the place reads it from `Hits` inside its handler; outside the announcement it is not promised.
2. **The 0.4775 s landing:** "answered in the step whose span holds 0.4775 s", at both step sizes, is what "to within one step" means.
3. **The last-Down shot:** accepted as rule 27's "touched, takes nothing" (no quality, harm 0, no draw, no stagger). The went-down list holds heroes only until story 029 widens it to all bearers per ADR-0018 Decision 4.
4. **AC-12's dead creature:** the extra hero-shot case is the proof of "dead"; accepted.
5. **Slot order of one strike's downed heroes** has no test yet. Story 021 (direct strikes naming heroes) adds one that names them out of slot order.
