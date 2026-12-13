# Story 011: Safe ground trails one second behind the party on still ground; a return for `fell_out`, `cannot_stand` or `stuck` happens on the step its cause is met; `place_at` stands the party on free ground or refuses

> **Epic**: Party movement and the party view
> **Status**: Ready
> **Layer**: Core (`src/gameplay/movement/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Rules 17 and 18. Safe ground: a ring of the last `safe_ground_time` of On ground positions and facings (preallocated, sized from `safe_ground_time` and the shortest step), reset by any other state or a `cannot_stand` kind. Returns: `fell_out` below `WorldQuery`'s fall-out height (from the place manifest, world-queries story 013), `cannot_stand` (story 008), `stuck` after `stuck_return_time` of the lifted overlap on the world clock, or at once from a creature's top (story 009). `place_at(point, facing)` runs one `ground_at`, searches free ground within `place_search`, refuses a point on a part (ADR-0010 G6) with one report naming the point, ends any push, sets the count to 0 and safe ground to the point, and calls `keeper.placed()`. A placing from a load (restoring saved safe ground) is the saved-fields part, Blocked on ADR-0003, and is not built here.

**GDD**: `design/gdd/party-movement-and-camera.md`, rules 17, 18; AC-19, AC-20.
**Requirement**: `TR-movement-012`, `TR-movement-013` (not its load part), `TR-movement-022`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010 (Decisions 3 (stuck test), 4, 7; Guideline 6); ADR-0008: Scene management and area loading (arrival points, `place_at(arrival)`); ADR-0017 (Decision 4, `placed()` ends a return)
**ADR Decision Summary**: The stuck test is an `overlap` of the body lifted by the step's up-cast lift; `fell_out` is the manifest's lowest point less its margin, -INF with no place; `place_at` runs one `ground_at` and refuses a point on a part.
**ADR Version**: ADR-0010 2026-12-13; ADR-0008 2026-12-13; ADR-0017 2026-12-13
**ADR status check**: Accepted. The load-restore part rests on ADR-0003 (Proposed) and is left out. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none beyond `WorldQuery`.

**Control Manifest Rules (Core, World queries; Places and loading)**:
- Required: `WorldQuery` is the one way to ask the world; NOT_LOADED counts as a wall. (ADR-0010 D2)
- Blocked: Movement's saved fields until ADR-0003 is accepted. (ADR-0010 G5)

---

## Acceptance Criteria

- [ ] **GIVEN** the party has stood at A for 1.5 s, walked 2 m and off a ledge into a pit below the fall-out height, **THEN** it is returned to A with A's facing, `returned(fell_out)` is announced, no landing; on the step the feet first pass the lowest point the body is already at safe ground and the return is announced on that step. (AC-19)
- [ ] **GIVEN** the party walking from standing straight across flat floor for 8 s then into the pit, **THEN** it is returned to the point passed 1.0 s before it left the floor, 5.0 m back from where its middle crossed the edge (within 0.1 m), with that facing; **GIVEN** the party crossing a ledge in 0.5 s on its way to a fall, **THEN** it is not returned to that ledge. (AC-19)
- [ ] **GIVEN** the party held inside a solid block, **THEN** `returned(stuck)` comes 2.0 s later on the world clock, and not while the world is held; **GIVEN** any return, **THEN** its cause is one of `fell_out`, `cannot_stand`, `stuck`. (AC-19)
- [ ] **GIVEN** the party walking with a push on it, **WHEN** placed at a free point with a facing, **THEN** it is there, faces that way, stands still, `placed` is announced, and a fall out a moment later returns it there; **GIVEN** a point inside a pillar with free floor 1 m away, **THEN** placed on that floor; **GIVEN** no free floor within 2 m, or a point on a moving part, **THEN** refused, the party does not move, and one report names the point. (AC-20)

---

## Implementation Notes

- The picture going to far-haze colour on the return frame and clearing over `return_fade` (AC-19's last part) needs a fade the render bridge or HUD draws: Movement exposes the return's frame and `return_fade`; the drawing is out of scope here and noted in EPIC.md producer decision 9.
- No allocation per step: the ring is a `PackedVector3Array` and `PackedFloat32Array` made in `_init`.

---

## Out of Scope

- A placing from a load and every saved field (Blocked, ADR-0003). The fade picture.

---

## Files

- `src/gameplay/movement/movement.gd`, `safe_ground.gd`
- `tests/integration/movement/movement_safe_ground_test.gd`; `tests/unit/movement/movement_safe_ground_ring_test.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Edge cases: safe ground at exactly `safe_ground_time`; a mover ride (count reset); a step length change mid-walk at 30 and 144 steps a second gives the same safe point within 0.1 m.

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: both test files, passing under `bash tests/run.sh`.
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/party-movement-and-view/story-007-announcements-in-the-order-they-happened.md`, `story-008-wading-and-deep-water.md`
- Other epics: world-queries-and-navigation story 013 (fall-out height, Complete), story 019 (`FELL_OUT`, owed).
- Unlocks: stories 014, 015.

## Lead rulings carried in (2026-12-14)

- From world-queries 021: a return Movement makes itself (any of the three returns, and `place_at`) clears the walker body's `carry_over`.
- From story 013: `place_at` calls `keeper.placed()`.
- From story 005: `start_at` is folded into `place_at` here.
