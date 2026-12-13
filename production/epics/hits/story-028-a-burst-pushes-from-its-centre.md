# Story 028: A burst pushes a creature from its centre, and not at all inside `bearing_dead_zone`

> **Epic**: Hits, damage and defence
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-14

## Context

Rule 22 with Creature behaviour: a burst's push points from its centre to the receiver's middle; with the centre within `bearing_dead_zone` (0.2 m) of the middle there is no direction and no push.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rule 22; AC-51)
**Requirement**: `TR-hits-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation; ADR-0018: The play modules' contracts
**ADR Decision Summary**: ADR-0018 Decision 6: `creature_push: PushSink` is Creature behaviour's to carry; what it cannot spend this frame rides into the next. ADR-0010 Decision 11: a push is a directed tell.
**ADR Version**: ADR-0010 2026-12-13; ADR-0018 2026-12-13
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none.

**Control Manifest Rules (Feature, Hits)**:
- Required: `Hits.bind_actors` is called once at stage 9. (ADR-0018 D6)

---

## Acceptance Criteria

*From Hits AC-51 (rule 22, with Creature behaviour):*

- [x] **GIVEN** a burst with push 4 m/s centred 0.1 m from a stand-in creature's middle, **WHEN** it lands solid, **THEN** no push is reported. **GIVEN** it centred 0.3 m from the middle, **THEN** one push of 4 m/s is reported, pointing from the centre to the creature's middle.

---

## Implementation Notes

- "Reported" is the push Creature behaviour's `PushSink` receives.

---

## Out of Scope

- What Creature behaviour does with a push.

---

## Files

- `src/gameplay/hits/hits.gd`
- `tests/integration/hits/hits_burst_push_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/hits/hits_burst_push_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/hits/story-014-sides-and-bursts.md`, `production/epics/hits/story-016-an-immune-receiver-is-hit-for-nothing.md` (`PushSink`)
- Other epics: creature-behaviour (`production/epics/creature-behaviour/EPIC.md`, no stories yet): its `PushSink` adapter. Cannot be built until it exists.
- Unlocks: none

## Completion Notes (2026-12-14)

Built in `src/gameplay/hits/hits.gd` (`_push_direction`): a burst's push points from its centre to the body's middle, laid flat; with that flat distance within `bearing_dead_zone` (read from `HitsTuning`) there is no direction and no push. The party is covered as well as a creature (story 023 ruling 3): a hero hit pushes the party's body once per strike, from the centre to the party body's middle, through `party_push`; a creature's push goes to `creature_push`.

Test: `tests/integration/hits/hits_burst_push_test.gd`, 8 tests: AC-51 at 0.1 m (no push, the blow still harms) and 0.3 m (one push of 4 m/s along (0.6, 0, 0.8), the hit and its account report it); just inside and just outside the knob (0.19 and 0.21 m from the tuning value); a centre 0.1 m off flat and 0.3 m above the middle pushes nothing; the party at 0.1 m (no push, the hero harmed) and at 0.3 m with `falls_on all` (one push, four hits report it).

Seen failing before the code: `line 99: 0.3 m: one push reported expected 1, got 0`, `line 122: the hit reports the push`, `line 126: the account shows the push expected 4.0 within 0.0001, got 0.0`, `line 99: the party: one push reported expected 1, got 0` and `line 159: hero 0's hit reports the push` (each hero), `line 99: just outside: one push reported expected 1, got 0`. The no-push cases passed at once, since a burst pushed nothing before; they were proved by break 1 below. Two of my own test mistakes were fixed on the way (armour 4 on Aldith made the hero's harm 6, not 10; `FixedChance` repeats its last value, so `all` needs a quality and harm roll per hero).

Deliberate breaks, each caught, then restored:
1. No dead zone: `line 156: no push on the party expected 0, got 1`, `line 149: 0.1 m off flat, 0.3 m up: no push expected 0, got 1`, and the AC-51 0.1 m case.
2. Direction reversed (middle to centre): `line 106: 0.3 m: from the centre to the middle (0.6, 0.0, 0.8), got (-0.6, 0.0, -0.8)`, the same for the party and just outside.
3. Dead zone measured in 3D, not flat: `line 149: 0.1 m off flat, 0.3 m up: no push expected 0, got 1`.
4. The party pushed per hero hit: `line 102: the party: one push reported expected 1, got 4` (and story 023's `hits_party_push_test.gd` line 139).

Gates: as story 027 (same run): all exit 0. No screenshot: Hits is not wired into App.

- Lead ruling needed:
  1. **The dead zone is measured flat** (the horizontal distance from the centre to the middle), as the push is flat and the knob's tuning note speaks of "blasts at a receiver's feet": a 3D measure would never put a blast at the feet (0.8 m below a stand-in's middle) inside 0.2 m. AC-51's distances give the same answer either way. A centre straight above or below the middle pushes nothing.
  2. **"Within" is `<=`,** as story 026's ruling 1 for `fall_merge_time`. The exact edge is not tested: `Vector3` holds 32-bit floats, so 0.2 m stored in a vector is a hair over the 64-bit knob. The test pins 0.01 m either side instead.
  3. **Creature behaviour's `PushSink` adapter is not built;** "reported" is the rig's `RecordingPushSink`. Creature behaviour's push story should re-run AC-51 against its adapter and wire `creature_push` at `bind_actors`.

## Lead rulings (2026-12-14)

1. **The dead zone is measured flat.** A blast at a creature's feet must be able to fall inside it. Accepted.
2. **"Within" is `<=`;** the tests check 0.01 m either side because 32-bit vectors put 0.2 a hair over the knob. Accepted.
3. **Creature behaviour's `PushSink` adapter** is that epic's; it re-runs AC-51 against it and wires `creature_push` at `bind_actors`.
