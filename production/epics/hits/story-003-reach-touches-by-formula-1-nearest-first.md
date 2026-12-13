# Story 003: Formula 1 says whether a reach touches, and rule 13 takes the nearest receivers first

> **Epic**: Hits, damage and defence
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rule 7 and formula 1: a reach touches a receiver whose upright cylinder is within range (the gap between bodies) and within the half-angle of the striker's facing, both edges inclusive. Rule 13: when a reach touches more receivers than it may harm, the ones nearest the facing by angle are taken, then by smaller gap. There is no chance in either.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rules 7, 13; formula 1; AC-05, AC-10)
**Requirement**: `TR-hits-003`, `TR-hits-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation; ADR-0018: The play modules' contracts
**ADR Decision Summary**: ADR-0010 Decision 8: reach is formula 1 on registry cylinders, our own arithmetic, never an engine shape. ADR-0018 Decision 5: `HitsRules.reach_touches` (formula 1); `order_reach(ids, angles, gaps, most, out)` keeps the first `most` by angle then gap, ties by bearer order, no chance.
**ADR Version**: ADR-0010 2026-12-13; ADR-0018 2026-12-13
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Pure static functions over plain values; no engine call. `PackedFloat32Array` parallel arrays as in Key Interfaces.

**Control Manifest Rules (Core, play module contracts)**:
- Required: rule code is a `static func` in `hits_rules.gd` taking plain values. (ADR-0018 D1, G1)

---

## Acceptance Criteria

*From Hits AC-05 (rule 7, formula 1) and AC-10 (rule 13):*

- [x] **GIVEN** a stand-in creature 1.9 m from the party's middle, **WHEN** a hero strikes with the creature 30° to the right, **THEN** it is touched; at 50° it is not; at 45.4° it is; at 45.8° it is not (the edge is at 45.61°). **GIVEN** the creature dead ahead, **THEN** at 2.12 m it is touched and at 2.18 m it is not (the edge is at 2.15 m). **GIVEN** formula 1 handed a gap exactly equal to the range and an off-angle exactly equal to the half-angle, **THEN** it touches.
- [x] **GIVEN** three stand-in creatures in reach at 5° right, 20° right and 12° left, **WHEN** a hero strikes with most receivers 1, **THEN** the one at 5° is hit; with most receivers 2, the ones at 5° and 12°. **GIVEN** two at the same angle, **THEN** the one with the smaller gap is hit.

---

## Implementation Notes

- The off-angle is measured to the near edge of the receiver's cylinder, which is why the edge at 1.9 m is 45.61°, wider than 35°; formula 1 in the GDD (lines on "Whether a reach touches") gives the exact terms. Use the GDD's default stand-in (radius 0.35 m) and the party's `body_radius` from Party movement's data.
- The height band (rule 7's `band_low`, `band_high`) is a term of formula 1 but is proven in the world by story 013 (AC-06).
- Distances to within 0.02 m, angles to within 0.1° (GDD Acceptance Criteria preamble).

---

## Out of Scope

- Story 013: height and sight in a test place. Story 014: `burst_touches` and `order_burst`.

---

## Files

- `src/gameplay/hits/hits_rules.gd`
- `tests/unit/hits/hits_reach_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/hits/hits_reach_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created, 11 tests passing (`bash tests/run.sh tests/unit/hits`, exit 0)

---

## Dependencies

- Depends on: `production/epics/hits/story-002-a-strike-outside-its-limits-is-refused.md`
- Unlocks: `production/epics/hits/story-007-every-hit-worked-out-then-applied.md`, `production/epics/hits/story-013-reach-in-the-world-height-sight-untouchable.md`

## Completion Notes (2026-12-13, In Progress)

- Seen failing first: `SCRIPT ERROR: Parse Error: Static function "reach_gap()" not found in base "HitsRules".` Once built, all passed at once, so the code was broken on purpose (edges made exclusive; the gap tie-break removed): `line 42: expected true` and `line 82: expected Array[int]([1]), got Array[int]([0])`; restored, 11 of 11 pass.
- Built in `hits_rules.gd`, pure, no engine call and no world: `reach_gap`, `reach_off_angle` (0 inside the receiver's body), `bands_overlap` (edges included), `reach_touches` (formula 1, both edges included; band and sight handed in as plain values) and `nearest_first` (rule 13: first key, then second key, then earlier position; no chance).
- Proven: formula 1's worked example (gap 1.15 m, off-angle 19.4 degrees); AC-05 in full (30 yes, 50 no, 45.4 yes, 45.8 no at 1.9 m; 2.12 m yes, 2.18 m no dead ahead; gap equal to range with off-angle equal to half-angle touches); AC-10 in full on positions (most 1 takes 5 degrees; most 2 takes 5 and 12 left; same angle takes the smaller gap); full ties by order; a burst by distance alone. No `WorldQuery` or `MoverRegistry` was needed.
- Not done, needs a lead: (1) ADR-0018's `order_reach(ids: Array[BearerId], angles, gaps, most, out: Array[BearerId])` and `order_burst` need `BearerId` (see story 002). Each is a wrapper that maps `nearest_first`'s positions to ids; the caller lists candidates in bearer order. `nearest_first` is a public rule that the ADR does not name, so its addition needs confirming. (2) Rule 13's "angle from the middle of the striker's facing": is it the bearing to the receiver's middle or formula 1's off-angle? The two differ for receivers of different radius at one bearing, and AC-10 does not tell them apart. `nearest_first` takes whichever the caller hands it; story 007 must pick one (a question for game-designer).
- Files: `src/gameplay/hits/hits_rules.gd` (changed); `tests/unit/hits/hits_reach_test.gd` and its `.uid` (new).

### Lead rulings (2026-12-13, after the build)

1. **`BearerId` lives in `src/core/ids/bearer_id.gd`** (architecture section 13.5 owns it; core types sit in `src/core/<part>/`). The next hits builder makes it, test first, and threads it through `Strike`, `HitResult`, `HitAccount` and `StrikeSink`; then this story closes.
2. `strike_fault`'s two extra parameters (`world_running`, `striker_down_earlier`) with defaults: accepted.
3. A fault names the issuer adapter's global class name, or "the world" when there is none: accepted (no ADR change).
4. `nearest_first` is a public helper under ADR-0018's `order_reach` and `order_burst`: accepted.
5. Rule 13's "angle from the middle of the striker's facing" is formula 1's off-angle, the same angle reach uses. Story 007 builds it so; a GDD one-liner for the owner records it.
6. `PUSH_MAX` 8 m/s stays a constant matching Movement's `push_speed_max` until Movement's data exists; then Hits reads that one value (carried to the movement epic).
7. `src/app/wiring_catalogue.gd`: `Strike` removed from `UNBUILT_TYPES` by the lead.

## Completion Notes (2026-12-13, Complete: `order_reach` and `order_burst` on `BearerId`)

- `HitsRules.order_reach(ids, angles, gaps, most, out)` and `order_burst(ids, distances, most, out)` built with ADR-0018's signatures over `nearest_first`; AC-10 proven again on bearers in `tests/unit/hits/hits_bearer_test.gd` (5 degrees then 12 left; smaller gap at one angle; ties by bearer order; a burst by distance). Seen failing and the deliberate break are in story 002's notes (`line 75: the smaller gap`). Rule 13's angle is formula 1's off-angle (lead ruling 5); the caller hands it in.
