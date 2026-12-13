# Story 027: A return is charged with the frame's landings after its shots, and "strike resolved" carries the right place and reason

> **Epic**: Hits, damage and defence
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-14

## Context

Rules 23, 26 and 27 with Party movement and camera: in frame F, shots resolve in `w4_shots` and landings and returns are charged in `w4_landings`, all before Heroes and party's count at the end of F. "Strike resolved" carries each hit's place (where a shot met a body; the party body's middle for a fall or a return) and the reason (`shot`, `fall`, `return`; rulings R24, R48).

**GDD**: `design/gdd/hits-damage-and-defence.md` (rules 23, 26, 27; AC-58, AC-53)
**Requirement**: `TR-hits-013`, `TR-hits-016`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks; ADR-0006: Event architecture; ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: ADR-0004 D2: `w4_shots` then `w4_landings`, then `f5_end_frame` (Heroes and party's `end_frame`). ADR-0010 Decision 8: `nearest_point(id, to)` gives a hit's place. ADR-0006: `strike_resolved(account: BlowAccount)`.
**ADR Version**: ADR-0004 2026-12-12; ADR-0006 2026-12-12; ADR-0010 2026-12-13
**ADR status check**: Accepted, all. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none.

**Control Manifest Rules (Feature, Hits)**:
- Required: steps: `step_shots` in w4_shots, `charge_landings` in w4_landings. (ADR-0004 D2)

---

## Acceptance Criteria

*From Hits AC-58 (rule 27, with Party movement and camera) and AC-53 (rule 26; ruling R24):*

- [x] **GIVEN** a shot that meets the party in frame F and a return to safe ground with the cause `fell_out` in the same frame, **THEN** the shot resolves first and the return's harm, with the reason `return`, is charged with the frame's landings, before Heroes and party's count at the end of F.
- [x] **GIVEN** a shot whose path meets a stand-in creature's body at a known point, **THEN** that hit in "strike resolved" carries that point as its place, and the announcement carries the reason `shot`. **GIVEN** an 8 m landing, **THEN** "strike resolved" carries the reason `fall`, and each hero's place is the party body's middle. **GIVEN** a return to safe ground with the cause `fell_out`, **THEN** "strike resolved" carries the reason `return`, not `fall`, and each hero's place is the party body's middle (rule 23; ruling R48).

---

## Implementation Notes

- Observe order with a recording handler wired as App wires it (`src/app/wiring_catalogue.gd` rows for `strike_resolved`).

---

## Out of Scope

- Story 032: Conditions' tick in the same frame.

---

## Files

- `src/gameplay/hits/hits.gd`
- `tests/integration/hits/hits_frame_order_falls_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/hits/hits_frame_order_falls_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/hits/story-015-shots-fly-and-meet-what-is-in-their-path.md`, `production/epics/hits/story-026-a-return-is-charged-by-formula-8-and-merged.md`
- Other epics: party-movement-and-view and heroes-and-party (no stories yet).
- Unlocks: none

## Completion Notes (2026-12-14)

Built in `src/gameplay/hits/hits.gd`:
- Rule 26's place on every hit (ruling R24), `HitResult.place`, through `_place_of`: a shot's is the point of the body nearest where its padded path met it (`MoverRegistry.nearest_point`, ADR-0010 Decision 8); a reach's the point nearest the striker's feet raised to the body's middle; a burst's the point nearest its centre; a direct strike's the body's middle. A hero's body is the party's (rule 4).
- `charge_landings` now announces each landing or return that charged anyone as its own `strike_resolved` (`_charge_ground`, `_ground_hit`, `_emit_resolved`): shape DIRECT, kind `bodily` (`FALL_KIND`), reason `fall` or `return` (ruling R48), striker null, one hit per hero charged (quality SOLID, harm worked and taken, went down) with its place at the party body's middle. Each hit's `HitAccount` is kept (rule 25) and a hero put Down is added to the frame's went-down list. It runs in `w4_landings`, after the frame's shots in `w4_shots` and before `f5_end_frame`.

Test: `tests/integration/hits/hits_frame_order_falls_test.gd`, 11 tests. AC-58 runs one frame of a real `FrameLoop` with steps in `w2_creatures` (the shot loosed), `w4_bodies` (the return heard), `w4_shots`, `w4_landings` and a stand-in end-of-frame count in `f5_end_frame`. Also AC-53's three cases, accounts kept, a safe drop and a fully merged return announcing nothing, story 026 ruling 1's boundary (a return exactly `fall_merge_time` after a landing merges: 11 then 6), and the reach, burst and direct places.

Seen failing before the code (gates run 2026-12-14):
- `line 145: the shot resolves, then the return is charged, then the frame ends expected PackedStringArray("strike_resolved shot", "strike_resolved return", "end_frame"), got PackedStringArray("strike_resolved shot", "end_frame")` and `line 153: two strikes resolved expected 2, got 1` (AC-58).
- `line 103: the shot on the creature: creature 1's place is (0.0, 1.0, -4.65), got (0.0, 0.0, 0.0)` (AC-53, shot).
- `line 180: one strike resolved for the landing expected 1, got 0` (AC-53, fall); `line 198: one strike resolved for the return expected 1, got 0` (AC-53, return).
- `line 210: four accounts kept expected 4, got 0`; `line 228: only the landing is told expected 1, got 0`.
- `line 103:` direct, reach and burst places all `got (0.0, 0.0, 0.0)`.
- The merge boundary test passed at once (the behaviour was story 026's); it was proved by break 1 below.

Deliberate breaks, each caught, then restored (byte-compared with the kept copy):
1. Merge `<=` made `<`: `line 243: 11 and then only the 6 the return exceeds it by expected Array[int]([11, 6]), got Array[int]([11, 17])`.
2. No announcement for a landing or return: `line 180`, `line 198`, `line 228` as above.
3. Reason always `fall`: `line 199: the reason return, not fall expected &"return", got &"fall"`, and `line 145` and `line 151` in AC-58.
4. A return charged when heard in `w4_bodies` rather than in `w4_landings`: `line 145: ... got PackedStringArray("strike_resolved return", "strike_resolved shot", "end_frame")`, `line 149: the shot's harm is first expected &"shot", got &"return"` (and story 026's `hits_return_test.gd` line 163).
5. A shot's place left at the shot's centre: `line 103: ... is (0.0, 1.0, -4.65), got (0.0, 1.0, -4.55)`, and the party case `(0.0, 1.0, -0.4), got (0.0, 1.0, -0.5)`.
6. A fall's place at the party's feet: `line 103: the landing: hero 0's place is (2.0, 0.9, 3.0), got (2.0, 0.0, 3.0)`.
7. Accounts not kept for a fall: `line 210: four accounts kept expected 4, got 0`.

Gates: `tests/unit/hits` 184 passed; `tests/integration/hits` 100 passed; `tests/unit` 1328 passed; `tests/integration` 523 passed; `selfcheck.sh` passed; `spine_check.sh` exit 0. No screenshot: Hits is not wired into App yet, so nothing here is player-observable until the story that wires it.

- Lead ruling needed:
  1. **What a landing or return tells (story 025 ruling 4, story 026 ruling 6):** one `strike_resolved` per landing or return that charged anyone; its hits are only the heroes charged more than 0, quality SOLID, label empty, striker null. One that charges nobody (a drop of `safe_fall` or less, `stuck`, a return wholly merged into a dearer landing, or every hero held at 1) announces nothing, as a direct strike that touched nobody. Each hit's account is kept (rule 25), and a hero put Down by it joins the frame's went-down list (harmless: no shot follows in that frame). If a no-cost event should still be told, or the label should name the fall, that is a small change.
  2. **Rule 26's place is built for every shape,** not only AC-53's three: a receiver with no body in the registry has its place at the origin. A shot's place is the body's surface point nearest the shot's centre at contact (the shot's centre is `shot_radius` outside it).
  3. **`BlowAccount.source_point`** (rule 22's "where the blow came from") is still never set. Rule 26 lists it in "strike resolved"; a later story should fill it (reach: the striker's feet, burst: the centre; a shot's "direction it flew in from" is a direction, not a point, so the field may need a second one).
  4. **Heroes and party's end-of-frame count** is a stand-in step in `f5_end_frame`; Heroes and party's first `end_frame` story re-runs AC-58 against the real count.
  5. **Hits is not wired into App.** No App change is needed by this story. The story that wires Hits needs, in its `wire_hits` and frame-step setup: `loop.add_step(&"w4_shots", hits.step_shots)`, `loop.add_step(&"w4_landings", hits.charge_landings)`, `party_body.landed.connect(hits._on_landed)`, `party_body.returned.connect(hits._on_returned)` (the catalogue's existing rows; no signal signature changes).

## Lead rulings (2026-12-14)

1. **What a landing or return announces:** one `strike_resolved` per event that charged anyone, its hits only the heroes charged more than 0, an empty label and a null striker. An event that charges nobody announces nothing. Its accounts are kept, and Down heroes join the went-down list. Accepted.
2. **Place for every shape:** accepted. A receiver with no body in the registry is placed at the origin; that is a wiring fault elsewhere, and the place is never used to aim anything. A shot's place is the body's surface point.
3. **`BlowAccount.source_point` stays unset.** Owed to story 019 (the hero's harm and what is told), which decides whether a shot's source is a point or a direction and splits the field if needed.
4. **The end-of-frame count is a stand-in;** Heroes and party's first `end_frame` story re-runs AC-58 against the real count.
5. **App wiring for Hits** (the lines in the builder's report: `w4_shots`, `w4_landings`, `landed`, `returned`) lands with the story that wires Hits into App. Recorded here for that story.
