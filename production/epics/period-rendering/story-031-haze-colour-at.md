# Story 031: `haze_colour_at()` gives the haze colour of the floor under a point by the bake's own fade formula, within 2 in 255 of the baked value beside a door

> **Epic**: Period rendering and the render bridge
> **Status**: Complete
> **Layer**: Foundation (`src/render/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

The haze colour belongs to the surface's room, not to the eye's place (ADR-0002 Decision 7). World meshes carry it per vertex from the bake; movers, figures, travelling parts and cards carry it as an instance uniform from `haze_colour_at(point)`, which runs the same fade formula from the same code as the bake, so a mover crossing a cave mouth changes over the same 4 m as the ground. BLOCKED: ADR-0001 is Proposed: rooms, openings and the shared formula code (`HazeFade.colour_at()`) are its record's; accept it with `/architecture-decision accept ADR-0001` once decided.

**GDD**: none (system 4 Period rendering has no GDD); `docs/architecture/adr-0002-rendering-path.md` stands in.
**Requirement**: none of this module's own. Serves `design/gdd/creature-roster-and-threat-reading.md`'s `read_range` (a creature sinks into the same air as its ground).
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0002: The rendering path; ADR-0001: How places are made (Proposed)
**ADR Decision Summary**: Decision 7, the fade's formula: for a point p in room X, each opening o of X to a lighter room Y (centre c, unit normal n into X, axes u and v, half-sizes a and b): `d = dot(p - c, n)` (w_o = 0 if d < 0), `x = max(0, |dot(p - c, u)| - a)`, `y = max(0, |dot(p - c, v)| - b)`, `w_o = (1 - clamp(d / hb, 0, 1)) x (1 - clamp(x / hs, 0, 1)) x (1 - clamp(y / hs, 0, 1))`, `colour(p) = X + sum_o w_o (Y_o - X) / max(1, sum_o w_o)`, hb = `haze_blend`, hs = `haze_blend_side`; a point in the lighter room takes its room's colour; equal colours give no fade. Key Interfaces: `haze_colour_at(point: Vector3) -> Color`, in the game's render code, over the same room boxes, opening rectangles and `haze_blend` the bake used; it and the bake share one piece of code (ADR-0001's `HazeFade.colour_at()`); set on a mover when it changes by more than one step in 255. Validation 21 (d): a headless unit test in `tests/unit/render/`: the bake's interpolated value on its cut triangles matches `haze_colour_at()` within 2 in 255 on a floor beside a door at x = 0.5, 1.5 and 3 m and at one wall corner (x = y = 1 m); at one point where two openings' reaches overlap, beyond the bend, within 4 in 255.
**ADR Version**: ADR-0002 2026-12-12; ADR-0001 2026-12-12 (Proposed)
**ADR status check**: BLOCKED: ADR-0001 is Proposed: accept it with `/architecture-decision accept ADR-0001` once decided. ADR-0002 is Accepted.

**Engine**: Godot 4.7.2 | **Risk**: LOW (plain arithmetic)
**Engine Notes**: none.

**Control Manifest Rules (Foundation, Rendering (ADR-0002))**:
- Required: the haze colour comes from the surface's room: per vertex on world meshes, `haze_colour_at()` as an instance uniform on movers, figures, travelling parts and cards. (ADR-0002 D7, D9)
- Forbidden: never switch a haze colour when the eye moves. (ADR-0002 Guidelines)
- Blocked: per-vertex haze colour and rooms, until ADR-0001 is accepted.

---

## Acceptance Criteria

*From ADR-0002 Validation 21 (d):*

- [ ] **GIVEN** a dark room with a 2 m door to a lit room, `haze_blend` 4 and `haze_blend_side` 1.0, and the bake's cut triangles for its floor, **WHEN** `haze_colour_at()` is asked at the door's floor at x = 0.5, 1.5 and 3 m and at the wall corner x = y = 1 m, **THEN** each is within 2 in 255 of the bake's interpolated value there; at one point where two openings' reaches overlap, beyond the bend where the sum of w passes 1, within 4 in 255; a point in the lighter room answers its room's colour, and a point behind an opening's plane takes w 0.

---

## Implementation Notes

- One formula code shared with the bake (ADR-0001's `HazeFade`), called from `src/render/`; no second copy. Where that code lives is ADR-0001's to say once accepted.
- The test is headless and needs no picture (the record says so).

---

## Out of Scope

- The bake's cuts and `haze_fade_edge` (ADR-0001). Validation 21 (a), a figure across a cave mouth (needs figures, ADR-0014; EPIC.md Blocked Parts).

---

## Files

- `src/render/` (the caller of the shared formula; file named when ADR-0001 places `HazeFade`)
- `tests/unit/render/render_haze_colour_at_test.gd`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/render/render_haze_colour_at_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] `tests/unit/render/render_haze_colour_at_test.gd`, 11 tests passing.

---

## Dependencies

- Depends on: ADR-0001 accepted; `production/epics/period-rendering/story-003-render-knobs-checked-at-load.md`
- Unlocks: haze colours on figures (ADR-0014) and cards (Combat presentation).


## Completion Notes (2026-12-14)

- Built: `RenderBridge.haze_colour_at(point)`: `HazeFade.colour_at` with `room_at(point)`, the manifest's rooms, openings and place colour, and `haze_blend` and `haze_blend_side` from the knobs. Black (alpha 1) before a place is loaded. `HazeFade` is the place pipeline's (`src/world/haze_fade.gd`, kept there by lead ruling, built by another builder in this run); one copy only.
- The bake's cut triangles do not exist yet, so "the bake's value" in the test is `HazeFade` at the corners of triangles on the 0.25 m `haze_fade_edge` grid, filled straight: door floor at x = 0.5, 1.5 and 3 m and the wall corner within 2 in 255, the overlap point (sum of w 1.31) within 4 in 255. Worked figures from the record's formula, independent of `HazeFade`, check 0.75, 0.25 and the normalised sum. Re-run against the real bake when place-pipeline story 010 lands.
- Seen failing first: `Identifier "HazeFade" not declared`. Deliberate break: dropping the `max(1, sum w)` divisor in `HazeFade` failed the overlap test (0.198 off); restored.

## Lead rulings (2026-12-14)

1. Place-pipeline story 010 has landed: `HazeFade` is `src/world/haze_fade.gd`, and the bake writes `BakeMesh.corner_haze`. Place-pipeline story 011 adds a test that compares `haze_colour_at` with the real bake's corner haze, within 2 in 255, beside a door.
