# Story 027: A return is charged with the frame's landings after its shots, and "strike resolved" carries the right place and reason

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** a shot that meets the party in frame F and a return to safe ground with the cause `fell_out` in the same frame, **THEN** the shot resolves first and the return's harm, with the reason `return`, is charged with the frame's landings, before Heroes and party's count at the end of F.
- [ ] **GIVEN** a shot whose path meets a stand-in creature's body at a known point, **THEN** that hit in "strike resolved" carries that point as its place, and the announcement carries the reason `shot`. **GIVEN** an 8 m landing, **THEN** "strike resolved" carries the reason `fall`, and each hero's place is the party body's middle. **GIVEN** a return to safe ground with the cause `fell_out`, **THEN** "strike resolved" carries the reason `return`, not `fall`, and each hero's place is the party body's middle (rule 23; ruling R48).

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hits/story-015-shots-fly-and-meet-what-is-in-their-path.md`, `production/epics/hits/story-026-a-return-is-charged-by-formula-8-and-merged.md`
- Other epics: party-movement-and-view and heroes-and-party (no stories yet).
- Unlocks: none
