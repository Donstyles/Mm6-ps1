# Story 004: The Deferrer checks each phase it enters and refuses a defer in f6_present and f7_between

> **Epic**: Events, the Deferrer and the wiring
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (Platform `core/frame`)
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

`FrameLoop` tells the Deferrer which phase begins. Presentation in `f6_present` must see a world with no answer still waiting, and nothing deferred in F6 or F7 could run before the next frame's F0, after the picture; so the queue must be empty at F6 and a defer there is a bug. This story finishes `deferrer.gd`; with it, Boot story 010 can build the Deferrer and frame-loop story 001 can drive it.

**GDD**: `docs/architecture/architecture.md` (§ 7.3 rule 7; Platform module)
**Requirement**: `TR-events-004`
*Registered 2026-12-13 by this run; text in `docs/architecture/tr-registry.yaml`.*

**ADR Governing Implementation**: ADR-0006: Event architecture; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0006 Decision 8 rule 7: `enter_phase` takes a name in `FrameLoop.PHASES` or `&"boot"` (before frame 1); any other is one fault; a non-empty queue at `f6_present` is one fault; `defer` in `f6_present` or `f7_between` is refused with one fault, nothing queued. ADR-0004 Decision 1: FrameLoop calls `enter_phase(phase)` before each phase.
**ADR Version**: ADR-0006 2026-12-12; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: None beyond StringName comparison.

**Control Manifest Rules (Foundation)**:
- Forbidden: never defer in f6_present or f7_between. (ADR-0006 D8)
- Required: f6_present steps call only `ModeRequests.slow`, `SoundRequests` and `VibrationRequests.vibrate` across modules. (ADR-0004 G8)
- Forbidden: `.enter_phase(` outside `src/core/frame/`. (ADR-0006 D8)

---

## Acceptance Criteria

*From ADR-0006 Validation 1 (Decision 8 rule 7) and ADR-0004 Validation 12 (the `defer` in `f6_present` case):*

- [x] **GIVEN** a `Deferrer` that starts in phase `&"boot"`, **WHEN** `enter_phase(&"f6_presnt")` is called, then `enter_phase(&"f6_present")` with one call pending, then `defer` of a named method in `f6_present` and again after `enter_phase(&"f7_between")`, **THEN** exactly four faults are logged (the unknown name, the non-empty queue, and each refused defer), the two refused calls are not queued, and `enter_phase(&"f0_modes")` then `defer` queues normally with no fault.

---

## Implementation Notes

*Derived from ADR-0006 Decision 8 and Key Interfaces:*

- `func enter_phase(phase: StringName) -> void`: accept `&"boot"` or a member of `FrameLoop.PHASES`; store it as `_phase`. An unknown name keeps the last phase and logs one fault.
- `FrameLoop.PHASES` is a `const` on `FrameLoop` (frame-loop story 001). If this story is built first, add `frame_loop.gd` with only the `PHASES` const and class header, and story 001 fills it in; do not copy the list into `deferrer.gd`.
- The Deferrer starts in `&"boot"`, so the defers made by Boot-time code (none today) and tests before frame 1 are allowed.

---

## Out of Scope

- FrameLoop calling `enter_phase`: `production/epics/frame-loop-and-modes/story-001-frame-loop-runs-every-phase-in-order.md`.
- The CI grep for `.enter_phase(` outside `src/core/frame/`: story 011.

---

## Files

- `src/core/frame/deferrer.gd`
- `src/core/frame/frame_loop.gd` (the `PHASES` const only, if not there yet)
- `tests/unit/deferrer/deferrer_phase_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/deferrer/deferrer_phase_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/events-and-wiring/story-003-deferrer-overflow-drops-and-reports.md`
- Unlocks: `production/epics/frame-loop-and-modes/story-001-frame-loop-runs-every-phase-in-order.md`, `production/epics/boot-and-composition-root/story-010-boot-stages-2-to-6-in-order.md` (its Deferrer part)

---

## Implementation Notes (as built, 2026-12-13)

- `enter_phase` and the `f6_present`/`f7_between` refusal added; the Deferrer starts in `&"boot"`. `src/core/frame/frame_loop.gd` now exists in full (frame-loop story 001 built after). An unknown phase keeps the last phase.
