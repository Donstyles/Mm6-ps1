# Story 009: Boot stage 1 builds the log, the exit adapter, the clocks, the Deferrer and the chance streams

> **Epic**: Boot, state and the composition root
> **Status**: Ready
> **Layer**: Foundation (Platform; `src/app/` is exempt from the layer rule)
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Stage 1 makes the things every later stage hands on: the log, App's `AppExit` adapter (how a window close reaches Game flow), the read-only `ClockView` and its one `ClockWriter`, the `Deferrer`, and `ChanceStreams`. It also turns off the engine's own quit on a close request, so that closing always goes through the frame (ADR-0004 Decision 8). The physics behaviour check, also stage 1, is story 017, because a failing check stops Boot on the start-up failure screen (story 015).

**GDD**: `design/gdd/game-flow.md` (rule 19: a request to close the window is never refused and never waits on a mode)
**Requirement**: `TR-boot-???`
*No registry entry matches (Platform module). The criterion is ADR-0005 Decision 9's stage 1 line with ADR-0004 Decision 8. TR-flow-012 (closing never refused) is served here and owned by the frame-loop-and-modes epic.*

**ADR Governing Implementation**: ADR-0005: State management and dependency injection; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0005 Decision 9, stage 1: `log_sink` (`ConsoleLogSink`), `logger`; `app_exit` (App's adapter); `get_tree().auto_accept_quit = false`; `clock_view`, then `clock_writer(view)`; `deferrer`; `chance` (`ChanceStreams`); the physics behaviour check. ADR-0004 Decision 8: App's `_notification` sets `AppExit`'s flag on `NOTIFICATION_WM_CLOSE_REQUEST` and nothing else; `exit_after_frame()` only records the wish. ADR-0005 Decision 3 rule 4: the adapter holds `Callable`s of App's methods, never App in a `var`.
**ADR Version**: ADR-0005 2026-12-12; ADR-0004 2026-12-12
**ADR status check**: ADR-0005 Accepted (its ADR-0003 dependency covers the save only, untouched here); ADR-0004 Accepted, depends on nothing. Ready (noted in EPIC.md).

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: ADR-0004 P6: the close request and focus arrive between `_process` calls; `auto_accept_quit` is a `SceneTree` property (LOW risk in architecture § 4.1's App row). Probe P4: a stored method `Callable` keeps nothing alive; a `var` back to the owner is a cycle.

**Control Manifest Rules (Foundation)**:
- Required: `auto_accept_quit = false`; `_notification` only sets the AppExit flag. (ADR-0004 D8)
- Required: an adapter holds Callables, never its owner. (ADR-0005 D3)
- Required: every module that has `teardown()` is appended to `Services.built` as it is built. (ADR-0005 D9)
- Forbidden: `ClockWriter.new(` outside `src/app/`. (ADR-0005 G1)
- Forbidden: `call_deferred` or `set_deferred` outside `src/core/frame/` and `src/app/`. (ADR-0004 D7)
- Guardrail: start-up 3 s target, 10 s ceiling. (ADR-0013 D6)

---

## Acceptance Criteria

*From ADR-0005 Decision 9 (stage 1) and ADR-0004 Decision 8:*

- [ ] **GIVEN** `App` added to the tree with nothing pre-filled, **WHEN** Boot stage 1 has run, **THEN** `log_sink`, `logger`, `app_exit`, `clock_view`, `clock_writer` (made over that `clock_view`), `deferrer` and `chance` are set, `get_tree().auto_accept_quit` is false, every one of them that has `teardown()` is in `built` in the order built, and a `NOTIFICATION_WM_CLOSE_REQUEST` sent to App makes `app_exit.close_requested()` true without quitting the tree.

---

## Implementation Notes

*Derived from ADR-0005 Decisions 3, 9 and ADR-0004 Decision 8:*

- App's `AppExit` adapter (an inner class of App is allowed: adapters never travel in a signal, ADR-0005 D3 rule 5): `close_requested()` reads the flag App's `_notification` sets; `exit_after_frame()` records the wish. It is made once at stage 1, kept, and returned by `App.app_exit()`. It holds `Callable`s of App's methods only, checks `is_valid()`, and logs a fault if App is gone.
- `AppExit`, `ClockView`, `ClockWriter` and their fakes are ADR-0004's and built by the frame-loop-and-modes epic; `Deferrer` is ADR-0006's and built by the events-and-wiring epic. This story only builds them at stage 1 and appends them to `built`.
- `app_exit` is pre-fillable: a test may pass a `RecordingAppExit`; stage 1 builds App's adapter only if the field is null (story 008's rule).
- `ChanceStreams.new(logger)` (story 004). Nothing draws from a play stream before the new-game task reseeds it (architecture § 5.1); with the Title row, no play draw happens in Milestone 1.
- **Gap, decide before /dev-story**: ADR-0005 builds the `Deferrer` at stage 1, but `Deferrer._init(deferred_calls_max, logger)` takes `deferred_calls_max` from data (ADR-0006 Decision 8, "data, 1,000"), and data is read at stage 2. No record says which value stage 1 passes. Ask the events-and-wiring epic's owner (or `/architecture-decision` on ADR-0005 or ADR-0006) for the ruling; do not pick a literal here, since a gameplay value is never a `const` (ADR-0005 D1).

---

## Out of Scope

- Story 017: the physics behaviour check, the last part of stage 1.
- Story 012: `close_if_asked`, which reads the recorded wish in the last frame and tears down.
- Game flow reading `close_requested()` in F0 (step 1a): the frame-loop-and-modes epic.

---

## Files

- `src/app/app.gd` (`_notification`, the `AppExit` adapter, `app_exit()`)
- `src/app/boot_stages.gd` (stage 1)
- `src/app/services.gd` (fields `app_exit`, `clock_view`, `clock_writer`, `deferrer`, `chance`)
- `tests/integration/app/app_boot_stage_one_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/app/app_boot_stage_one_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/boot-and-composition-root/story-004-chance-streams-cache-and-reseed.md`, `production/epics/boot-and-composition-root/story-008-app-main-scene-keeps-prefilled-fields.md`; across epics, the stories of `production/epics/frame-loop-and-modes/EPIC.md` that build `ClockView`, `ClockWriter` and `AppExit`, and of `production/epics/events-and-wiring/EPIC.md` that build `Deferrer` (neither epic has stories yet)
- Unlocks: `production/epics/boot-and-composition-root/story-010-boot-stages-2-to-6-in-order.md`, `production/epics/boot-and-composition-root/story-017-physics-behaviour-check.md`
