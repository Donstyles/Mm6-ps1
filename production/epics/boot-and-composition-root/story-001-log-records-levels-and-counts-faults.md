# Story 001: Log records each level in order and counts faults

> **Epic**: Boot, state and the composition root
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Every module in the game takes a `Log` as `logger` in its constructor, and every test of every module fails on a logged fault. So `Log`, its sink base and the two test helpers are the first code written: nothing else can be built or tested until they exist (ADR-0005 Migration Plan, "the first story builds `Log`, `LogSink`, `NullLog`, `RecordingLogSink` ...").

**GDD**: `design/gdd/game-flow.md` (the epic's GDD; it states no criterion for the log)
**Requirement**: `TR-boot-001`
*Registered 2026-12-13 (Platform module, no GDD system of its own); text in `docs/architecture/tr-registry.yaml`. The criterion below is ADR-0005 Validation 5.*

**ADR Governing Implementation**: ADR-0005: State management and dependency injection
**ADR Decision Summary**: No autoloads and no lookup; App builds every service once into a typed `Services` record and hands each on. Decision 8: `Log` (`info`, `warn`, `fault`) is built at stage 1 over a `LogSink` and handed in every constructor as `logger`; tests use `RecordingLogSink` and assert faults by count; `NullLog` discards.
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Its Depends On row names ADR-0003 (Proposed) for the save part only ("the part resting on it stays blocked until it is accepted"). This story builds none of that part (control manifest, Blocked Until Accepted), so it is Ready: a choice made under the owner's standing leave and noted in EPIC.md.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `@abstract` (4.5, past the model's knowledge) for `LogSink`; probe P1 in `prototypes/adr-probes/adr-0005/` shows `Base.new()` of an abstract class is a parse error and a subclass missing an override fails when it loads. Never name a class `Logger`: it is a native class in 4.7.2 (manifest, Frame loop Forbidden).

**Control Manifest Rules (Foundation)**:
- Required: `Log` is injected; faults go through `logger`. (ADR-0005 D8)
- Required: the logging parameter is named `logger`; never `log`, `seed`, `name` or `call`. (ADR-0005 D2)
- Required: a base is a narrow `@abstract` class with no state and no `_init` parameters. (ADR-0005 D3)
- Forbidden: the `print` family outside `src/core/log/`; a static `Log.` call. (ADR-0005 D8)
- Forbidden: a public name that shadows `Object`, `RefCounted`, `Node`, `Resource`, `CanvasItem` or `Control`. (ADR-0004 Key Interfaces note)
- Guardrail: none for this module.

---

## Acceptance Criteria

*From ADR-0005 Validation Criteria item 5 (the epic's GDD has no criterion for the log):*

- [x] **GIVEN** a `Log` built over a `RecordingLogSink`, **WHEN** it is sent `info`, `warn` and `fault` calls in a known order, **THEN** the sink holds each entry with its level (`Log.Level` INFO, WARN, FAULT), tag and text in that order, `fault_count()` equals the number of `fault` calls, and a `NullLog` given the same calls records nothing.

---

## Implementation Notes

*Derived from ADR-0005 Decision 8 and Key Interfaces:*

- `src/core/log/log_sink.gd`: `@abstract class_name LogSink extends RefCounted` with `@abstract func write(level: int, tag: StringName, text: String) -> void`. `level` is a `Log.Level` value carried as an `int`.
- `src/core/log/log.gd`: `class_name Log extends RefCounted`, `enum Level { INFO, WARN, FAULT }`, `_init(sink: LogSink)`, `info`, `warn`, `fault(tag, text)` ("a broken rule or a misuse; tests assert the count"), `fault_count() -> int`.
- `src/core/log/null_log.gd`: `class_name NullLog extends Log`; `_init()` calls `super` with a discarding sink.
- `src/core/log/console_log_sink.gd`: `ConsoleLogSink`, the one sink stage 1 builds; the only place the `print` family may be used, since `src/core/log/` is the one folder the ban allows it in.
- `tests/support/fakes/recording_log_sink.gd`: `RecordingLogSink extends LogSink`, keeps entries and a `fault_count()`.
- Store the sink in a `_`-prefixed `var`, set once in `_init`, never reassigned (ADR-0005 D2).
- `push_error` in a sealed record's setter is ADR-0007's and allowed; it is not this module's concern.

---

## Out of Scope

- Story 006: the test that every narrow base (`LogSink` among them) is abstract and stateless.
- Story 007: the ban check that fails a `print` outside `src/core/log/` or a static `Log.` call.
- Story 009: building `ConsoleLogSink` and `Log` at Boot stage 1.
- Making a logged fault fail a test in the runner: the test base's concern (`tests/support/test_case.gd`, the manifest's Test Rules), not this story's.

---

## Files

- `src/core/log/log_sink.gd`
- `src/core/log/log.gd`
- `src/core/log/null_log.gd`
- `src/core/log/console_log_sink.gd`
- `tests/support/fakes/recording_log_sink.gd`
- `tests/unit/log/log_levels_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/log/log_levels_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/boot-and-composition-root/story-003-seeded-chance-draws-stay-in-range.md`, `production/epics/boot-and-composition-root/story-006-narrow-bases-are-abstract-and-stateless.md`, `production/epics/boot-and-composition-root/story-008-app-main-scene-keeps-prefilled-fields.md`

---

## Implementation Notes (as built, 2026-12-13)

- `NullLog` also overrides `fault` to do nothing: ADR-0005 says it "discards everything", and a counting base `Log` would otherwise give `fault_count()` 3 for 3 discarded faults. Its `_init()` still calls `super` with a private discarding sink.
- `ConsoleLogSink` sends a FAULT to `push_error` and the rest to `print`.
- Entries in `RecordingLogSink.entries` are `[level, tag, text]` arrays.
