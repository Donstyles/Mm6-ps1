# Story 003: A drain past the cap drops the rest, logs one fault and emits overflowed

> **Epic**: Events, the Deferrer and the wiring
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (Platform `core/frame`)
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

The cap is a bug detector, not a bound: what bounds a drain is that the defer graph is acyclic (story 006). When a drain still hits `deferred_calls_max`, play is no longer sound, so the Deferrer stops, drops the rest, faults and tells Game flow through `overflowed`; Game flow ends play at the next F0 (frame-loop-and-modes story 030, events story 012). There is one path in every build, with no build flag.

**GDD**: `docs/architecture/architecture.md` (§ 7.3 rule 5; Platform module)
**Requirement**: `TR-events-003`
*Registered 2026-12-13 by this run; text in `docs/architecture/tr-registry.yaml`.*

**ADR Governing Implementation**: ADR-0006: Event architecture; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0006 Decision 8 rule 5: more than `deferred_calls_max` (data, 1,000) calls in one drain: the drain stops, drops the rest, logs a fault and emits `overflowed(last_method: StringName, dropped: int)`; the rest of that frame runs on the state as it is. ADR-0004 Decision 4: Game flow only records it; the next F0 treats it as a failed leave task.
**ADR Version**: ADR-0006 2026-12-12; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: The signal is typed on built-ins only (`StringName`, `int`), as Decision 2 requires.

**Control Manifest Rules (Foundation)**:
- Required: `deferred_calls_max` (1000) is data; the defer graph stays acyclic. (ADR-0006 D8)
- Guardrail: deferred calls per frame are capped by `deferred_calls_max`; overflow is reported through `overflowed`. (ADR-0006 D8)
- Forbidden: a build flag that changes the overflow path (ADR-0006 D8 rule 5, "one path in every build").

---

## Acceptance Criteria

*From ADR-0006 Validation 1 (Decision 8 rule 5):*

- [x] **GIVEN** a `Deferrer(3, logger)` and a recording listener on `overflowed`, **WHEN** five calls are queued and `drain()` runs, **THEN** exactly three run, one fault is logged, `overflowed` is emitted once with the method name of the last call run and `dropped` 2, `pending()` is 0, and a following drain of two new calls runs both with no fault; `deferrer.gd` holds no build check (`OS.is_debug_build`, `OS.has_feature`), so the path is the same in every build.

---

## Implementation Notes

*Derived from ADR-0006 Decision 8 rule 5:*

- Count calls run in this drain, including calls queued during it; when the count reaches the cap and more remain, compute `dropped`, clear, fault, then emit `overflowed` (state final before the emit, Decision 6).
- The test's listener is connected in the test, which is allowed (tests are not `src/`).
- The build part of the criterion is met by inspection plus `spine_check`: there is no `OS.is_debug_build()` or feature tag in `deferrer.gd`; say so in the test's doc comment.

---

## Out of Scope

- App's wire of `overflowed` to `GameFlow._on_overflowed()`: story 012.
- Game flow's handling: `production/epics/frame-loop-and-modes/story-030-leave-failure-give-up-and-overflow-end-play.md`.

---

## Files

- `src/core/frame/deferrer.gd`
- `tests/unit/deferrer/deferrer_overflow_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/deferrer/deferrer_overflow_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/events-and-wiring/story-002-deferrer-drains-in-order.md`
- Unlocks: `production/epics/events-and-wiring/story-004-deferrer-phase-checks.md`, `production/epics/events-and-wiring/story-012-overflow-ends-play-through-the-wire.md`

---

## Implementation Notes (as built, 2026-12-13)

- Cap check in the drain loop: when `i >= deferred_calls_max` with calls left, the rest is dropped, one fault logged and `overflowed(last_method, dropped)` emitted after the queue is cleared and `_draining` unset. A skipped (freed) call counts toward the cap and sets `last_method`. A test lambda that captured the deferrer made a reference cycle (leak report); the test disconnects it.
