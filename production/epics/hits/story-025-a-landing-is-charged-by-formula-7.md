# Story 025: A landing is charged by formula 7 in the landings step, ignoring armour and wards, and only once for the whole height

> **Epic**: Hits, damage and defence
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-14

## Context

Rule 23 and formula 7 with Party movement and camera: a landing announced with a height costs each hero a share of their health limit, rounded up, nothing at or below `safe_fall`, doubling every `fall_double_m`, never more than `fall_pct_max`; armour and wards do not meet it (reason `fall`). Ruling R71: a drop onto a creature's top and off again is one landing for the whole height.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rule 23; formula 7; AC-34, AC-59)
**Requirement**: `TR-hits-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks; ADR-0010: Collision, bodies and navigation; ADR-0018: The play modules' contracts
**ADR Decision Summary**: ADR-0010: Hits hears `landed` in `w4_bodies` and charges in `w4_landings`. ADR-0004 D2: `charge_landings` is the step in `w4_landings`. ADR-0018 Decision 5: `HitsRules.fall_cost` (formula 7).
**ADR Version**: ADR-0004 2026-12-12; ADR-0010 2026-12-13; ADR-0018 2026-12-13
**ADR status check**: Accepted, all. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none beyond the step order.

**Control Manifest Rules (Feature, Hits)**:
- Required: steps: `charge_landings` in w4_landings. (ADR-0004 D2)
- Forbidden: never a command while `_striking`. (ADR-0006 D6)

---

## Acceptance Criteria

*From Hits AC-34 (rule 23, formula 7, with Party movement and camera) and AC-59 (rule 23; ruling R71):*

- [x] **GIVEN** a landing announced with 8 m fallen, **THEN** Aldith loses 22, Corm 19, Wenna 13 and Tobin 8, each with the reason "fall". **GIVEN** 3.0 m, **THEN** nobody is called. **GIVEN** 3.1 m, **THEN** they lose 6, 5, 4 and 2. **GIVEN** 5.5 m, **THEN** 11, 10, 7 and 4. **GIVEN** 13 m, **THEN** 87, 74, 51 and 29, and all four are still Standing. **GIVEN** 15.5 m, **THEN** all four are Down and the party is down. **GIVEN** 200 m, **THEN** the same, and no fault is reported. **GIVEN** Aldith with `ward_bodily` 50 and `armour` 20 and a fall of 8 m, **THEN** she still loses 22. **GIVEN** `fall_pct_max` set to 90 and a fall of 200 m, **THEN** Aldith loses 98 and is still Standing.
- [x] **GIVEN** the party dropped from 10.5 m above flat ground onto the top of a creature 3.2 m tall, **WHEN** it slides off and reaches the ground, **THEN** one landing is charged, for 10.5 m: Aldith loses 44, Corm 37, Wenna 26 and Tobin 15 (40%). Nothing is charged at the creature's top.

---

## Implementation Notes

- `fall_cost` unit cases in `tests/unit/hits/hits_fall_cost_test.gd` (formula 7's `ceil(round(x, 3))`); the criteria run with the real party movement's landing.
- AC-59's single landing is Movement's to announce (its ruling R71 behaviour); Hits' part is charging what it is told once.

---

## Out of Scope

- Story 026: returns and the merge. Story 030: a creature's fall.

---

## Files

- `src/gameplay/hits/hits.gd`, `src/gameplay/hits/hits_rules.gd`
- `tests/unit/hits/hits_fall_cost_test.gd`, `tests/integration/hits/hits_landing_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/hits/hits_landing_test.gd` and `tests/unit/hits/hits_fall_cost_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/hits/story-019-harm-reaches-heroes-through-change-health.md`
- Other epics: party-movement-and-view (no stories yet): the `landed` announcement with a height. Heroes and party (no stories yet).
- Unlocks: `production/epics/hits/story-026-a-return-is-charged-by-formula-8-and-merged.md`

---

## Completion Notes

- Built: `HitsRules.fall_pct`, `fall_cost`, `share_up` (formula 7, `ceil(round(x, 3))` by `snappedf(x, 0.001)`, share held at `fall_pct_max` before it is multiplied, never above the limit or `HitsTuning.HARM_CAP`). `Hits._on_landed(height, speed)` (R, `w4_bodies`) records the landing in `HitsStore`; `Hits.charge_landings(clocks)` (the `w4_landings` step, ADR-0004 D2) charges each heard landing once, in order, to each Standing hero on their own `max_health` (`PartyStats.stat_value(hero, &"max_health")`), with the reason `fall`, through `HarmReceivers.take_harm`; formula 5 is not used, so no armour, ward or roll meets it. `_striking` is held during the step (ADR-0006 D6). No new knob: `safe_fall`, `fall_pct_start`, `fall_double_m`, `fall_pct_max` were already in the Hits schema and data file, so the schema docs did not change.
- Seams (no fake in another epic's src): `tests/support/fakes/scripted_party_body.gd` (`ScriptedPartyBody`, the `PartyBodyView` rows `landed` and `returned`, wired as App's `wire_hits` would); `HitsRig.full_first_party()` (limits 108, 92, 63, 36 as `max_health`, full health) and `HitsRig.next_frame_after(seconds)`; `FakePartyStats.health_of(slot)` reading the rig's `RecordingReceivers`.
- Tests: `tests/unit/hits/hits_fall_cost_test.gd` (7), `tests/integration/hits/hits_landing_test.gd` (10).
- Seen failing first (stubs returning 0 and an empty step): `hits_fall_cost_test.gd line 31: 5.5 m expected [11, 10, 7, 4], got [0, 0, 0, 0]`, `line 32` to `line 35` the same for 8, 10.5, 13 and 15.5 m, `line 42: 3.1 m`, `line 46/47: 200 m`, `line 52: Aldith at 90%: ceil(97.2) expected 98, got 0`, `line 56: formula 7's creature example expected 999, got 0`, `line 62: noise is not pushed up expected 7, got 0`, `line 70`, `line 74`; `hits_landing_test.gd line 78: 8 m expected [22, 19, 13, 8], got [0, 0, 0, 0]`, `line 79: reason fall`, `line 89/92/95` (3.1, 5.5, 13 m), `line 102/104` (15.5 m, Down), `line 109/111` (200 m), `line 120: Aldith still loses 22 expected 22, got 0`, `line 126: Aldith loses 98`, `line 136/137` (10.5 m once), `line 145/148`, `line 154/155` (Wenna Down). Passing on empty code, and proved by break C: `line 84: 3.0 m: nobody is called`.
- Deliberate breaks, each caught and restored (`hits.gd`, `hits_rules.gd` compared byte for byte with their copies):
  - A, no thousandth rounding: `hits_fall_cost_test.gd line 62: noise is not pushed up expected 7, got 8`.
  - B, no `fall_pct_max` hold: `line 46/47: 200 m ... got [0, 0, 0, 0]`, `line 52`, `line 56`; `hits_landing_test.gd line 109`.
  - C, `safe_fall` itself costs: `hits_fall_cost_test.gd line 30`, `line 41: exactly safe_fall ... got [6, 5, 4, 2]`, `line 72`; `hits_landing_test.gd line 84: 3.0 m: nobody is called expected 0, got 4`.
  - D, heard landings not forgotten: `hits_landing_test.gd line 148: not charged again expected 4, got 8`.
  - H, Down heroes charged: `hits_landing_test.gd line 154: Wenna is Down expected [22, 19, 0, 8], got [22, 19, 13, 8]`.
  - K, reason `blow` for a fall: `hits_landing_test.gd line 79: reason fall ... got [&"blow", ...]`.
- Gates (2026-12-14): `bash tests/run.sh tests/unit/hits` 184 passed, exit 0; `tests/integration/hits` 82 passed, exit 0; `tests/unit` 1328 passed, exit 0; `tests/support/selfcheck.sh` exit 0. `tests/integration` 495 passed, 10 failed, exit 1, and `tools/ci/spine_check.sh .` exit 1: every failure is the spine's `[vertex_lighting]` ban tripping on `src/render/shaders/env_ground_light.gdshaderinc` line 9 (a comment naming `vertex_lighting`), an untracked file of the render agent's work in progress (`render_ban_check_test.gd` 6, `spine_check*_test.gd` 4). No Hits file is named. `src/render/` is outside this builder's brief, so it was not touched; the render builder owns the fix.
- Lead ruling needed:
  1. **Movement is not built.** AC-34 and AC-59 run on `ScriptedPartyBody`; AC-59's slide off a creature's top and its single `landed(10.5)` are Movement's (ruling R71). Hits' part, one landing charged once for the height it is told, is proved. Movement's landing story should re-run `hits_landing_test.gd`'s AC-59 case against the real body and wire `landed` and `returned` to Hits in `wire_hits`.
  2. **"The party is down"** (AC-34, 15.5 m and 200 m) is Heroes and party's `party_down`; here it is every hero's `RecordingReceivers` health 0 (as story 021's ruling 1). Heroes and party's first receiver story re-proves it.
  3. **Harm goes through `HarmReceivers.take_harm`**, not `PartyPools.change_health`: story 019 (change health) is not built. When it is, the fall's call moves with every other hero harm.
  4. **Nothing is announced yet:** no `strike_resolved`, no kept `HitAccount`, and a hero put Down by a fall is not added to the frame's went-down list (every shot of the frame stepped before `w4_landings`, so rule 14's last-Down shot cannot follow it in that frame). What is told and where is story 027's.
  5. **Heights above 200 m** are charged as 200 m (held at `fall_pct_max`) with no fault; a negative or NaN height costs nothing.

## Lead rulings (2026-12-14)

1. **AC-59's slide off a creature's top is Movement's.** Movement's landing story re-runs the AC-59 case and wires `landed` and `returned` in `wire_hits`.
2. **"The party is down"** is every hero's health at 0 through the fakes, as story 021's ruling 1.
3. **Harm goes through `HarmReceivers.take_harm`** until story 019 builds `change_health`; story 019 moves it.
4. **Nothing is announced yet** (no `strike_resolved`, no kept account, no went-down entry): story 027's.
5. **A height above 200 m costs as 200 m with no fault;** a negative or NaN height costs nothing. Movement never reports such a height; the rules stay total. Accepted.
