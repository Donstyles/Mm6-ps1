# Story 007: `PartyBodyView` announces footfall, left ground, landed, returned, placed and pressed through in one burst a move, in the order they happened

> **Epic**: Party movement and the party view
> **Status**: Ready
> **Layer**: Core (`src/gameplay/movement/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Rule 22 and formula 7's footfall cadence. The walker appends `WalkEvent`s in move order; Movement turns them, with its own footfall count (one footfall each `step_length` of ground walked: 0.30 s at 5.0 m/s) and its own events (returned, placed, pressed through), into the six `PartyBodyView` signals, emitted once its state is final, as one burst (ADR-0006; ADR-0010 D3 step 5). Signals carry plain values; no record is reused after it is announced.

**GDD**: `design/gdd/party-movement-and-camera.md`, rule 22; Formula 7 (footfalls); AC-24; AC-21 (footfall every 0.30 s; footfalls still announced with `view_bob` off).
**Requirement**: `TR-movement-019`, `TR-movement-015`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0006: Event architecture (typed past-tense signals on the narrowest base, one burst, `is_announcing()`); ADR-0010 (Decision 3 step 5; `WalkEvent`)
**ADR Decision Summary**: `PartyBodyView: footfall(ground_kind: StringName), left_ground(), landed(height: float, speed: float), returned(cause: StringName), placed(), pressed_through(creature: BearerId)`, emitted in `w4_bodies`, one burst per body move after the state is final.
**ADR Version**: ADR-0006 2026-12-12; ADR-0010 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (project-wide)
**Engine Notes**: typed signals; no `await`.

**Control Manifest Rules (Foundation, Events)**:
- Required: typed past-tense signals on the narrowest base; only App connects. (ADR-0006)
- Forbidden: emitting before the state is final. (ADR-0010 G4)

---

## Acceptance Criteria

- [ ] **GIVEN** the party starting from standing and walking 3.0 m over stone, off a 1 m ledge onto earth, into a stand-in creature and through it, **THEN** a recording listener hears, in order: two footfalls on stone, left the ground, landed (1.0 m), footfalls on earth, pressed through (that creature). (AC-24)
- [ ] **GIVEN** the party walking at 5.0 m/s on flat ground, **THEN** a footfall is announced every 0.30 s (within one step), with `view_bob` on and off alike; **GIVEN** the party standing, **THEN** none. (AC-21, footfall part)
- [ ] **GIVEN** any move, **THEN** every signal of it is emitted inside one burst (`is_announcing()` true in each handler, false after), after `PartyBodyView`'s queries already answer the final state, and a move with no events emits nothing.

---

## Implementation Notes

- The ground kind is `GroundHit.ground_kind` (world-queries story 013). Footfalls on a wade kind are announced like any other.
- `pressed_through` is emitted by story 009's logic; `returned` and `placed` by story 011's. This story owns the burst and the order; it is tested with the walker's events and a scripted `returned`.

---

## Files

- `src/gameplay/movement/movement.gd`, `party_body_view.gd`; `src/gameplay/movement/movement_formulas.gd` (footfall count)
- `tests/integration/movement/movement_announcements_test.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Edge cases: a footfall due on the same step as leaving the ground (the footfall first, as it happened first along the move); a step at 144 steps a second with no footfall.

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/movement/movement_announcements_test.gd`, must pass under `bash tests/run.sh`.
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/party-movement-and-view/story-006-steps-slopes-falls-and-gaps.md`
- Other epics: world-queries-and-navigation story 013 (ground kinds, Complete).
- Unlocks: stories 009, 011, 015 (wiring to Hits and Creature behaviour).
