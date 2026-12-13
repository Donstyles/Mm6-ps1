# Story 007: The wiring module records its calls, and the static wire check fails every planted fault

> **Epic**: Events, the Deferrer and the wiring
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (Platform; `src/app/`)
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

The engine checks a handler's arity and types only when a signal is emitted (P1g, P2). The static wire check runs before any emit: it reflects over each `wire_<module>` call's arguments and each connection made, and fails a wrong flag, a signal not on the narrow base, a wrong arity, or a type that does not fit. This story creates `src/app/wiring.gd` (empty of real wires but for any that exist) with its test seam, and `app_wiring_test.gd` with checks 1 to 3, seeded by the P7 probe kept under `prototypes/adr-probes/adr-0006/`. Boot story 011 calls `Wiring.wire_<module>()` at stage 11.

**GDD**: `docs/architecture/architecture.md` (§ 7.2; Platform module)
**Requirement**: `TR-events-008`
*Registered 2026-12-13 by this run; text in `docs/architecture/tr-registry.yaml`.*

**ADR Governing Implementation**: ADR-0006: Event architecture
**ADR Decision Summary**: Decision 10 rules 1 to 3: each `wire_<module>` stores its arguments in `Wiring.wired_with(method) -> Array`; for each, the test reads the parameters from `get_script_method_list()` (each typed on a global class), the parameter class's `get_script_signal_list()`, and every connection whose callable targets another argument of the call; each connection must have flags 0, a signal declared on the parameter's class, a handler that is a method of the listener's script, as many parameters as the signal has arguments, and assignable types (same `type`; objects both global, walking global bases; typed arrays same global element; enums the same `"Owner.Enum"`); an object reported as a native class fails. Decision 3: `signal.connect(handler)`, no flags; handlers `_on_<signal>`.
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: P7 (4.7.2): an inner class reports as its native base; an enum `int` reports `class_name` `"Owner.Enum"` (P9). `ProjectSettings.get_global_class_list()` gives the `base` chain. Re-run P7 on every engine upgrade.

**Control Manifest Rules (Foundation)**:
- Required: only `src/app/wiring.gd` connects, as `signal.connect(handler)` with no flags, at Boot stage 11. (ADR-0006 D3, D4)
- Required: a handler is a named method `_on_<signal>`. (ADR-0006 D3)
- Forbidden: an inner class, untyped `Object`, bare `RefCounted`, `Dictionary` or untyped `Array` as a signal argument. (ADR-0006 D2)
- Forbidden: any `CONNECT_` flag. (ADR-0006 D3)

---

## Acceptance Criteria

*From ADR-0006 Decision 10 rules 1 to 3:*

- [x] **GIVEN** `Wiring` with `wired_with` and a test fixture module set (under `tests/fixtures/wiring/`, outside `src/`) holding one correct wire and one planted fault of each kind (a `CONNECT_ONE_SHOT` flag, a handler on a signal not declared on the parameter's base, a handler with one parameter too few, a handler typed on an unrelated class, an inner-class argument, a different enum), **WHEN** the static check runs over the fixture wires, **THEN** the correct wire passes and each planted fault is reported once, naming the wire method, signal and handler; and run over every `wire_<module>` the real `Wiring` has so far, called by the test with the modules' real classes or their fakes, it reports nothing.

---

## Implementation Notes

*Derived from ADR-0006 Decision 10 and Key Interfaces:*

- `src/app/wiring.gd`: `class_name Wiring extends RefCounted`; one `wire_<module>(...)` per listening module, each first recording its arguments for `wired_with`; `func wired_with(method: StringName) -> Array`.
- App holds one `Wiring` in `Services` (field `wiring`), built at stage 11 (Boot story 011 calls it).
- Put the check's logic in `tests/support/wire_check.gd` so story 008 and the fixtures share it; the fixtures' scripts carry `class_name`s only under `tests/fixtures/wiring/` with a `.gdignore`-free folder the runner loads (the classes must be global for the check to test them; choose a fixture naming prefix `WireFix` to keep them apart).
- `tests/run.sh` already exits 3 on `Error calling from signal` (commit `b633b1a`); keep that as the second net (Validation 15).

---

## Out of Scope

- Story 008: rule 4 (wires against catalogue rows, the order, build markers). The real wires: each listener's epic adds its `wire_<module>` and rows.

---

## Files

- `src/app/wiring.gd`
- `src/app/services.gd` (field `wiring`)
- `tests/support/wire_check.gd`
- `tests/fixtures/wiring/` (fixture owners, bases and listeners)
- `tests/integration/app/app_wiring_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/app/app_wiring_test.gd` (the static check cases), must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/events-and-wiring/story-005-wiring-catalogue-matches-the-appendix.md`, `production/epics/boot-and-composition-root/story-010-boot-stages-2-to-6-in-order.md`
- Unlocks: `production/epics/events-and-wiring/story-008-wires-match-the-catalogue-in-order.md`, `production/epics/boot-and-composition-root/story-011-boot-ends-on-title.md` (stage 11)

---

## Implementation Notes (as built, 2026-12-13)

- `src/app/wiring.gd` (`Wiring`: `wired_with`, protected `_record`; no real `wire_<module>` yet) and field `Services.wiring` (null; Boot story 011 builds it at stage 11; not wired into BootStages here).
- `tests/support/wire_check.gd` (`WireCheck.check(wiring, method)`, `wire_methods(script)`): flags, signal not on the parameter's class, handler not on the script, arity, type, global-class and enum checks, an untyped or native-class parameter. Seeded by P7; adds the enum case (P9).
- Fixtures: `tests/fixtures/wiring/` (`WireFix*` classes; four correct wires and six planted faults: one-shot flag, signal not on the base, one parameter too few, unrelated class, inner-class argument, different enum). The real-Wiring case iterates zero wire methods today; `test_every_real_wire_method_has_arguments_here` makes a new wire method fail until the test has arguments for it.
- Test-first: the suite did not load before the classes existed. The flags check was disabled once and two tests failed. The other checks were not individually mutated.
