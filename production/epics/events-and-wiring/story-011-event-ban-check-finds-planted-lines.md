# Story 011: The event ban check finds stray drains, flags, emits, connects and impure handlers

> **Epic**: Events, the Deferrer and the wiring
> **Status**: Complete
> **Layer**: Foundation (Platform; `tools/ci/`)
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

The wire check sees connections; it cannot see a handler that commands, a module that drains, or a connect hidden in a play module. ADR-0006 puts those under text checks in the same script as the other bans, `tools/ci/spine_check.sh` (Boot story 007, widened by frame-loop story 005). No second script is added.

**GDD**: `docs/architecture/architecture.md` (§ 7; Platform module)
**Requirement**: `TR-events-005`
*Registered 2026-12-13 by this run; text in `docs/architecture/tr-registry.yaml`.*

**ADR Governing Implementation**: ADR-0006: Event architecture
**ADR Decision Summary**: Validation "CI checks" and Validation 8: in `src/` only, `.drain(` and `.enter_phase(` outside `src/core/frame/`; `CONNECT_`; `emit_signal(`; `.connect(` outside `src/app/`; and Decision 5's text check over every `func _on_` body, failing on `.emit(`, `await`, `call_deferred`, `set_deferred`, `request(`, `request_loading(`, `leave(`, `swap(`, `next_phase(`, `choose(`, `next_float(`, `next_int(`. Each fails on a planted breach in a fixture outside `src/`.
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: A text check; it cannot see a command called through a helper (ADR-0006 Decision 5; review covers it).

**Control Manifest Rules (Foundation)**:
- Forbidden: `CONNECT_` flags anywhere in `src/`; `emit_signal(`. (ADR-0006 D3, D10)
- Forbidden: inside `func _on_`: a command, a Game flow request, `.emit(`, `await`, `call_deferred`, `set_deferred` or a chance draw. (ADR-0006 D5)
- Forbidden: `.drain(` or `.enter_phase(` outside `src/core/frame/`. (ADR-0006 D8)

---

## Acceptance Criteria

*From ADR-0006 Validation 8 and its CI checks:*

- [ ] **GIVEN** `tools/ci/spine_check.sh` with the event rules added, **WHEN** it runs on a planted fixture tree holding one breach of each rule (a `.drain(` and an `.enter_phase(` in a play module, a `CONNECT_ONE_SHOT`, an `emit_signal(`, a `.connect(` in a play module, and one `_on_` handler for each forbidden call in Decision 5's list), on the clean fixture and on the real `src/`, **THEN** each breach is printed under its own label and the run exits 1, while the clean fixture and the real tree exit 0; and a `_on_` handler that only records or calls `_deferrer.defer(_answer.bind(x))` passes.

---

## Implementation Notes

*Derived from ADR-0006 Decision 5 and the CI checks list:*

- The `_on_` body check needs the body's extent: from `func _on_` to the next line at the same or lower indent that starts `func `, `class ` or `static func `. Write it in `awk` inside the script (no new language).
- `call_deferred` and `set_deferred` outside the two exempt folders are already frame-loop story 005's rule; this story adds them inside `_on_` bodies only, so the two do not overlap.
- Extend `tests/integration/spine/spine_check_test.gd` with `tests/fixtures/spine/events_planted/`.

---

## Out of Scope

- Purity proved by calling handlers on fakes (Validation 6): each listener's own story.

---

## Files

- `tools/ci/spine_check.sh`
- `tests/fixtures/spine/events_planted/`
- `tests/integration/spine/spine_check_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/spine/spine_check_test.gd` (event cases), must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-005-frame-ban-check-finds-planted-lines.md`
- Unlocks: None

## Completion Notes

Seen failing: with the old spine_check.sh the event cases fail ("line 123: [drain or enter_phase outside core/frame]" etc.). Fixture tests/fixtures/spine/events_planted (E01-E17, OK lines unreported). Real src and clean tree exit 0.
