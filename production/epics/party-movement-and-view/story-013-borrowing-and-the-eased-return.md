# Story 013: One staged-mode owner borrows the view through a lease; the view returns to the eyes over `view_return_time`, eased, when given back or forced back; the hand wins at once

> **Epic**: Party movement and the party view
> **Status**: Ready
> **Layer**: Core (`src/gameplay/movement/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

ADR-0017 Decisions 3, 4, 7 and 8: `ViewLending` (capability, made once by the keeper), `ViewLease` (holds Callables of the keeper only), `borrow` settles first then judges (refused with one `warn` and the holder's name, or `&""` when the level is not Staged), `_on_mode_changed` records each `ModeChange` (ends a lease whose `mode_id` equals `mode_left` or is in `closed`), `step_view(clocks)` last in `f4_stage` settles, advances the return on the stage clock (`w = 3s^2 - 2s^3`, yaw by the short way), and computes the shown pose. `placed()` ends a return at once; `reset()` returns At the eyes.

**GDD**: `design/gdd/party-movement-and-camera.md`, rule 20, 21 (lent view line); AC-22, AC-23 (lent part), AC-34.
**Requirement**: `TR-movement-014`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0017 (Decisions 3, 4, 7, 8); ADR-0004 (mode changes in F0, the stage clock); ADR-0006 (handlers record only)
**ADR Decision Summary**: One borrower at a time; the return is the view's own rule, tied to the mode leaving the stack; on the stage clock, so a pause holds it and a slowed moment does not slow it; `step_view` emits and defers nothing.
**ADR Version**: ADR-0017 2026-12-13; ADR-0004 2026-12-12; ADR-0006 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: pure RefCounteds; Callables of the keeper only (ADR-0005 D3 rule 4).

**Control Manifest Rules (Core, The party view)**:
- Required: a borrower takes the view through a `ViewLending` lease; the return runs on the stage clock with ease 3s^2-2s^3; `step_view` is last in `f4_stage` and emits and defers nothing. (ADR-0017 D3, D4, D8)

---

## Acceptance Criteria

- [ ] **GIVEN** a staged mode whose owner moves the view 5 m away and turns it 90 deg, **WHEN** the mode ends without a give-back, **THEN** the shown pose is at the eyes with its old facing 0.3 s later on the stage clock; the share of the way at 0.15 s is one half, and 0.0 and 1.0 at the start and end. (AC-22)
- [ ] **GIVEN** a lease held, **WHEN** a second system asks to borrow, **THEN** it is refused (null, one `warn`, the holder's name); **GIVEN** the level Running, **THEN** a borrow is refused with `&""`; **GIVEN** an ended lease, **THEN** `set_pose` is ignored with one fault; a pause over the staged mode (`ENTERED`) does not end it. (AC-22)
- [ ] **GIVEN** the view lent or returning, **THEN** `at_eyes()` is false and the eye pose (the view line) is the party's eyes, facing and tilt, wherever the shown pose is; **GIVEN** the view returning, **WHEN** `look` arrives (`looked` true), **THEN** the facing changes by exactly that amount in the same frame and the shown yaw and pitch are the eye pose's from then on. (AC-23, AC-34)
- [ ] **GIVEN** a return under way, **WHEN** `placed()` is called, **THEN** the shown pose is the eye pose at once; **GIVEN** `reset()`, **THEN** no lease and At the eyes. (ADR-0017 D3, D4)

---

## Implementation Notes

- AC-22's "the body does not move while the view is away" holds because every borrowing mode is Staged and the body is Held (story 005's hold); assert it in story 015's loop test, not here.

---

## Files

- `src/gameplay/movement/party_view_keeper.gd`, `view_lending.gd`, `view_lease.gd`
- `tests/unit/movement/movement_view_lease_test.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Clocks from `ManualClockSource`. Edge cases: yaw across 0 and 2 pi takes the short way; a borrow during a return starts from the shown pose; a REPLACED staged mode can borrow in the same frame.

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/movement/movement_view_lease_test.gd`, must pass under `bash tests/run.sh`.
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/party-movement-and-view/story-012-eye-pose-bob-dip-and-smoothing.md`
- Unlocks: story 015 (App hands `lending()` to staged-mode owners and connects `_on_mode_changed`).
