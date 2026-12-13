# Story 001: The Deferrer queues only named methods and refuses lambdas

> **Epic**: Events, the Deferrer and the wiring
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (Platform `core/frame`)
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

The `Deferrer` is how an answer to an announcement waits for the end of its phase. It is the first thing this epic builds, because Boot story 010 makes it at the end of stage 2 and `FrameLoop` (frame-loop-and-modes story 001) drains it. This story creates `src/core/frame/deferrer.gd` with `_init`, `defer` and `pending`; the drain, the cap and the phase checks are stories 002 to 004, in the same file.

**GDD**: `docs/architecture/architecture.md` (§ 7.3; Platform module, no system GDD)
**Requirement**: `TR-events-001`
*Registered 2026-12-13 by this run (Platform module); text in `docs/architecture/tr-registry.yaml`.*

**ADR Governing Implementation**: ADR-0006: Event architecture
**ADR Decision Summary**: Decision 8 rule 2: `defer` always queues and runs nothing now; it is refused, with one fault and nothing queued, for `is_null()`, an empty `get_method()`, or a method name beginning with `<` (a lambda, bound or not; P4, P8). A named method's `bind()` is allowed. The fault names the target's script path or class and the method.
**ADR Version**: 2026-12-12
**ADR status check**: ADR-0006 Accepted; depends on ADR-0004 and ADR-0005, both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: ADR-0006 Engine Compatibility: a lambda's `get_method()` begins with `<` on 4.7.2 (P4, P8); re-run P4 on every engine upgrade. `@abstract` is not used here.

**Control Manifest Rules (Foundation)**:
- Required: deferred calls are named methods; `deferred_calls_max` (1000) is data. (ADR-0006 D8)
- Required: a RefCounted takes its dependencies through typed `_init` parameters stored in `_` vars; the logging parameter is named `logger`. (ADR-0005 D2)
- Forbidden: lambdas as handlers or answers. (ADR-0005 D10; ADR-0006 D3)
- Guardrail: FrameLoop, drains and the timer 0.1 ms a frame. (ADR-0013 D4 row 13)

---

## Acceptance Criteria

*From ADR-0006 Validation 1 (Decision 8 rule 2):*

- [x] **GIVEN** a `Deferrer(1000, logger)` over a `RecordingLogSink`, **WHEN** `defer` is called with a named method, a named method with `bind(3)`, a lambda, a bound lambda, `Callable()` and a Callable with an empty method name, **THEN** `pending()` is 2, nothing has run, exactly four faults are logged (each naming the target and the method), and no call is queued for the four refused.

---

## Implementation Notes

*Derived from ADR-0006 Decision 8 and Key Interfaces:*

- Signature as Key Interfaces: `class_name Deferrer extends RefCounted`; `signal overflowed(last_method: StringName, dropped: int)` declared now (emitted in story 003); `func _init(deferred_calls_max: int, logger: Log) -> void`; `func defer(answer: Callable) -> void`; `func pending() -> int`.
- One reused queue (`Array[Callable]`), never a new array per frame (ADR-0006 Performance Implications).
- The lambda test is `String(answer.get_method()).begins_with("<")`; a bound Callable reports its inner method, so a bound lambda is caught the same way (P4).
- `deferred_calls_max` is handed in by App from the core knobs record (`core_knobs.json`, data-and-text epic); this class holds no default. Boot story 010 builds it.
- No build flag anywhere in the class (Decision 8 rule 5 is one path in every build).
- Names `defer`, `drain`, `enter_phase`, `pending`, `overflowed` shadow nothing on `RefCounted` (checked in the ADR).

---

## Out of Scope

- Story 002: `drain()`. Story 003: the cap and `overflowed`. Story 004: `enter_phase` and the refusal of a defer in `f6_present` and `f7_between`.
- Building it in Boot: `production/epics/boot-and-composition-root/story-010-boot-stages-2-to-6-in-order.md`.

---

## Files

- `src/core/frame/deferrer.gd`
- `tests/unit/deferrer/deferrer_defer_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/deferrer/deferrer_defer_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/boot-and-composition-root/story-001-log-records-levels-and-counts-faults.md` (done)
- Unlocks: `production/epics/events-and-wiring/story-002-deferrer-drains-in-order.md`

---

## Implementation Notes (as built, 2026-12-13)

- `src/core/frame/deferrer.gd` created with `_init`, `defer`, `pending`, and the `overflowed` signal. The engine refuses to build a Callable with an empty method name (`Callable(obj, &"")` prints an error and returns a null Callable), so the criterion's sixth Callable cannot exist: the test refuses three (lambda, bound lambda, `Callable()`), not four; `defer` still tests for an empty name. A lambda's `get_object()` is the script holding it, so a fault names that script's path.
