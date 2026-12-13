# Story 006: Game flow's records and narrow bases are declared as ADR-0004's Appendix gives them

> **Epic**: Frame loop, clocks and modes
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (system 6 Game flow, `src/flow/`)
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 1 makes modes and phases data rows of seven fields, so that adding a mode is data plus an owner. Every module that asks for modes, listens to them or runs a Loading task holds one of these types, and ADR-0006's wire check (events story 007) rejects any signal argument that is not a global class. So the records and bases come first, before any behaviour, with their fakes and a factory of test rows.

**GDD**: `design/gdd/game-flow.md` (rules 1, 2, 2a, 11, 12; States and Transitions)
**Requirement**: `TR-flow-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks; ADR-0005: State management and dependency injection; ADR-0006: Event architecture
**ADR Decision Summary**: ADR-0004 Key Interfaces and Appendix: records `ModeRow` (with `Kind`), `ModeChange` (with `Kind`), `TopState`, `RequestAnswer` (with `Answer`), `FlowTuning`; token `ModeAsker(label)`; narrow `@abstract` bases `LoadingTask` (with `Status`), `ModeRequests` (signals `mode_changed`, `level_changed`, `top_changed`, `asker_told`, `closing_began`) and `ModeChoices`. ADR-0005 Decision 3: a base is a narrow `@abstract` class with no state and no `_init` parameters. ADR-0006 Decision 2: every signal argument is a built-in, a global enum or a global `class_name`.
**ADR Version**: ADR-0004 2026-12-12; ADR-0005 2026-12-12; ADR-0006 2026-12-12
**ADR status check**: all Accepted. ADR-0005 names ADR-0003 (Proposed) for its save parts only; none is built here. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `@abstract` classes and methods (4.5); signals on an `@abstract` base heard through a base-typed variable (ADR-0006 P1f). Inner-class signal arguments are reported as their native base (P7), so every record is its own file with a `class_name`.

**Control Manifest Rules (Foundation)**:
- Required: a base is a narrow `@abstract` class: no state, no `_init` parameters, declares its signals and all its methods. (ADR-0005 D3)
- Required: a signal is declared on its owner's narrowest base, named past tense; arguments are global types. (ADR-0006 D2)
- Required: `ModeAsker` tokens are compared with `is_same`. (ADR-0004 D9)
- Forbidden: an inner class, untyped `Object`, `Dictionary` or untyped `Array` as a signal argument. (ADR-0006 D2)
- Forbidden: a public name that shadows `Object`, `RefCounted` or `Node` members. (ADR-0004 Key Interfaces note)

---

## Acceptance Criteria

*From ADR-0004 Key Interfaces and Appendix, checked by Boot story 006's narrow-bases test:*

- [x] **GIVEN** `src/flow/` with the five records, `ModeAsker` and the three bases, **WHEN** `app_narrow_bases_test.gd` runs with `LoadingTask`, `ModeRequests` and `ModeChoices` added to its list and a new `flow_records_test.gd` builds each record from `tests/support/factories/flow_factory.gd`, **THEN** each base is abstract, holds no state and takes no `_init` parameters, `ModeRequests` declares exactly the five signals with the Appendix's typed arguments, every record field has the Appendix's name, type and default, and two `ModeAsker`s made with the same label are not `is_same`.

---

## Implementation Notes

*Derived from ADR-0004 Key Interfaces and Appendix:*

- One file per class under `src/flow/`: `mode_row.gd`, `mode_change.gd`, `top_state.gd`, `request_answer.gd`, `flow_tuning.gd`, `mode_asker.gd`, `loading_task.gd`, `mode_requests.gd`, `mode_choices.gd`. Field lists exactly as the Appendix; method lists exactly as Key Interfaces.
- `ModeAsker` is a concrete token (not a base): `_init(label: StringName)`, `label()`; nothing compares labels except logs.
- Fakes (`tests/support/fakes/`): `RecordingLoadingTask` (records `begin`, `run_slice`, `abandon` in a shared log; returns a scripted `Status` list), `RecordingModeRequests` (records requests; emits the base's signals on demand), for later stories' tests and other epics' listeners (ADR-0006 Validation 6).
- `tests/support/factories/flow_factory.gd`: rows for Boot, Loading, Exploring, Pause, Notice, the stand-in Defeat (rule 11's table), a test Title row, and test overlays (Conversation, Service, Staged, Crossing) on request; a `FlowTuning` with the GDD's values (0.10, 1.0, 0, 6, 30, 1.5). Factories, never inline magic numbers (coding standards).
- Records are made per change, never per frame (Decision 9); nothing here allocates on a hot path.

---

## Out of Scope

- `GameFlow` itself: story 007 on. Reading rows from data: story 009.

---

## Files

- `src/flow/mode_row.gd`, `src/flow/mode_change.gd`, `src/flow/top_state.gd`, `src/flow/request_answer.gd`, `src/flow/flow_tuning.gd`, `src/flow/mode_asker.gd`, `src/flow/loading_task.gd`, `src/flow/mode_requests.gd`, `src/flow/mode_choices.gd`
- `tests/support/fakes/recording_loading_task.gd`, `tests/support/fakes/recording_mode_requests.gd`
- `tests/support/factories/flow_factory.gd`
- `tests/unit/flow/flow_records_test.gd`; `tests/unit/app/app_narrow_bases_test.gd` (three bases added)

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/flow/flow_records_test.gd` and the widened `tests/unit/app/app_narrow_bases_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/boot-and-composition-root/story-006-narrow-bases-are-abstract-and-stateless.md` (done)
- Unlocks: `production/epics/frame-loop-and-modes/story-007-game-flow-applies-requests-next-frame.md`; across epics, `production/epics/events-and-wiring/story-005-wiring-catalogue-matches-the-appendix.md` (the global classes its rows name)

---

## Implementation Notes (as built, 2026-12-13)

- Nine files under `src/flow/`, one class each. `ModeRow` and `FlowTuning` are sealed records (setters refuse a write, `from_row` seals) so the catalog can build them (ADR-0007 D7); `ModeChange`, `TopState` and `RequestAnswer` are plain per-change records. `ModeRow.from_row` turns the `kind` and `level` words into enums and fills missing plates with false.
- Fakes: `RecordingLoadingTask`, `RecordingModeRequests`, plus an unlisted `RecordingModeChoices` (the narrow-bases test needs a witness for the third base). `FlowFactory` builds rule 11's rows, test overlays (conversation, service, staged, crossing) and the tuning.
- Signal argument types are checked as the engine reports them (`ClockView.Level` for the level argument).
- Test-first: the suite was seen failing (it did not load) before the classes existed; one expectation of mine (the enum's class name string) was corrected after the first pass.
