# Story 002: The Deferrer drains first in, first out, and refuses a drain inside a drain

> **Epic**: Events, the Deferrer and the wiring
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (Platform `core/frame`)
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

`drain()` is the point at which answers run. Answers from one emission run in listener order, answers from successive emissions in the order deferred, and an answer that defers another joins the same drain (ADR-0006 Decision 7). This is what settles Heroes and party rule 19 and Conditions rule 21, so its order must be exact.

**GDD**: `docs/architecture/architecture.md` (§ 7.3; Platform module, no system GDD)
**Requirement**: `TR-events-002`
*Registered 2026-12-13 by this run; text in `docs/architecture/tr-registry.yaml`.*

**ADR Governing Implementation**: ADR-0006: Event architecture
**ADR Decision Summary**: Decision 8 rules 4 and 6: one loop by index over the growing queue, then clear; `drain()` during a drain is one fault and returns; a call whose target was freed is skipped and logged as a fault (targets are modules App holds, so in play it is a bug). Rule 3: only `FrameLoop` drains; tests may drain a `Deferrer` they built.
**ADR Version**: 2026-12-12
**ADR status check**: ADR-0006 Accepted; its dependencies Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: A freed target shows as `Callable.is_valid()` false (P4); re-run P4 on upgrade.

**Control Manifest Rules (Foundation)**:
- Required: only FrameLoop drains the Deferrer. (ADR-0006 D8)
- Required: answers run at the phase-end drain. (ADR-0006 D7)
- Forbidden: `.drain(` or `.enter_phase(` outside `src/core/frame/`. (ADR-0006 D8)
- Guardrail: an empty drain about 0.21 µs; eleven a frame about 2.3 µs (ADR-0006 Performance Implications, measured).

---

## Acceptance Criteria

*From ADR-0006 Validation 1 (Decision 8 rules 4 and 6):*

- [x] **GIVEN** a `Deferrer` holding calls A, B (bound with 7) and C, where A defers D while it runs, B's answer calls `drain()`, and C's target has been freed, **WHEN** `drain()` is called, **THEN** the calls run in the order A, B(7), D, C is skipped, the inner `drain()` returns at once with one fault, C's skip is one fault naming its method, and `pending()` is 0 afterwards.

---

## Implementation Notes

*Derived from ADR-0006 Decision 8:*

- `func drain() -> void`: set `_draining`; `var i := 0; while i < _queue.size(): ...; i += 1`; then `_queue.clear()`; unset `_draining`. Never iterate a copy: calls queued during the drain must join it.
- Check `is_valid()` before each call; skip with a fault naming the method (the target is gone, so name what is known).
- A drain inside a drain: one fault, return; the outer drain goes on.
- The cap check sits in this loop but is story 003's criterion; write the loop so that story adds one comparison.

---

## Out of Scope

- Story 003: `deferred_calls_max` and `overflowed`. Story 004: `enter_phase`.
- Where FrameLoop drains: `production/epics/frame-loop-and-modes/story-001-frame-loop-runs-every-phase-in-order.md`.

---

## Files

- `src/core/frame/deferrer.gd`
- `tests/unit/deferrer/deferrer_drain_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/deferrer/deferrer_drain_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/events-and-wiring/story-001-deferrer-queues-only-named-methods.md`
- Unlocks: `production/epics/events-and-wiring/story-003-deferrer-overflow-drops-and-reports.md`

---

## Implementation Notes (as built, 2026-12-13)

- `drain()` added: loop by index over the growing queue, `_draining` flag, `is_valid()` check before each call. The freed target in the test is an `Object` subclass freed by hand. The skip fault names only the method (the target is gone).
