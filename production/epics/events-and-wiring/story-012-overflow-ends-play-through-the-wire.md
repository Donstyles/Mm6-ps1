# Story 012: An overflowing drain reaches Game flow through App's wire, and play ends at the next F0

> **Epic**: Events, the Deferrer and the wiring
> **Status**: Complete
> **Layer**: Foundation (Platform; `src/app/wiring.gd`)
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Game flow connects nothing itself: App wires `Deferrer.overflowed` to `GameFlow._on_overflowed()` in `wire_game_flow`, the first of the wiring order. This story writes that wire and its catalogue row's removal from `NOT_YET_WIRED`, and proves the whole path with a planted cycle. Game flow's other wires (Input's signals) come with frame-loop stories 034 to 037.

**GDD**: `docs/architecture/architecture.md` (§ 7.3 rule 5); `design/gdd/game-flow.md` (rule 17, "an internal fault handled as a failed leave")
**Requirement**: `TR-events-012`
*Registered 2026-12-13 by this run; text in `docs/architecture/tr-registry.yaml`. Serves TR-flow-012.*

**ADR Governing Implementation**: ADR-0006: Event architecture; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0006 Decision 3: App wires `Deferrer.overflowed` to `GameFlow._on_overflowed()` in `wire_game_flow`. Decision 8 rule 5: the drain stops, drops the rest, faults, emits `overflowed`; the rest of the frame runs as it is. ADR-0004 Decision 4: `_on_overflowed` only records; the next F0 treats it exactly as a failed leave task (Title with a message, or a quit-only notice).
**ADR Version**: ADR-0006 2026-12-12; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: The planted cycle's fault is expected by the test's `RecordingLogSink`; any other fault fails it.

**Control Manifest Rules (Foundation)**:
- Required: only `src/app/wiring.gd` connects, with no flags. (ADR-0006 D3)
- Required: a handler only records or defers. (ADR-0006 D5)

---

## Acceptance Criteria

*From ADR-0006 Validation 18:*

- [ ] **GIVEN** Game flow and a `FrameLoop` wired by `Wiring.wire_game_flow` with a `Deferrer` of cap 10, Exploring on top and no Title row, **WHEN** a planted pair of answers that defer each other runs in a `w1_heroes` drain, **THEN** one fault is logged and `overflowed` emitted once, `_on_overflowed` records only (no mode change in that frame, phases through `f7_between` run), and in the next frame's F0 the quit-only Notice is on top; with a Title row instead, Title is on top in that next frame.

---

## Implementation Notes

*Derived from ADR-0006 Decision 3 and ADR-0004 Decision 4:*

- `wire_game_flow(game_flow: GameFlow, deferrer: Deferrer, ...)`: `deferrer.overflowed.connect(game_flow._on_overflowed)`. The handler is `_on_overflowed(_last_method: StringName, _dropped: int) -> void`: the signal's two arguments, typed as declared, so story 007's arity and type checks pass (ADR-0006 Decision 10 rules 2 and 3). Ruled by the technical director 2026-12-13; ADR-0004's Key Interfaces now give this signature (dated lines in the review records of ADR-0004 and ADR-0006).
- Remove the `overflowed` row's pair from `NOT_YET_WIRED`.

---

## Out of Scope

- Game flow's failed-leave path: `production/epics/frame-loop-and-modes/story-030-leave-failure-give-up-and-overflow-end-play.md`.

---

## Files

- `src/app/wiring.gd` (`wire_game_flow`)
- `src/app/wiring_catalogue.gd` (`NOT_YET_WIRED` shrinks)
- `tests/integration/app/app_overflow_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/app/app_overflow_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/events-and-wiring/story-003-deferrer-overflow-drops-and-reports.md`, `production/epics/events-and-wiring/story-008-wires-match-the-catalogue-in-order.md`, `production/epics/frame-loop-and-modes/story-030-leave-failure-give-up-and-overflow-end-play.md`
- Unlocks: None

## Completion Notes

Seen failing: Parse Error: Too many arguments for wire_game_flow(). Wire built as wire_game_flow(game_flow, input, deferrer = null); mutation (connect removed) failed 3 of 4 tests. Unlike the story text deferrer is the LAST optional parameter so boot_stages.gd keeps compiling. OPEN: boot_stages.gd stage_11 must pass services.deferrer, then remove [overflowed, "Game flow"] from NOT_YET_WIRED in wiring_catalogue.gd. Overflow is on top one frame later than the AC text (lead ruling, story 030).

### Lead rulings (2026-12-13)

1. **`wire_game_flow(game_flow, input, deferrer = null)`:** accepted for now. The lead passes `services.deferrer` at stage 11 once the boot builder releases `boot_stages.gd`, then takes `[&"overflowed", "Game flow"]` out of `NOT_YET_WIRED` and makes the parameter required.
2. **Notice or Title one frame later:** stands, per the frame-loop story 030 ruling.
3. **Edit to `src/input/input_system.gd` for story 010:** accepted; a disconnect loop in its own teardown.
- Story 010's open clause (Kit.teardown leaves 4 connections) goes to the kit: `Kit.teardown()` disconnects its incoming connections, then the test's Kit exemption goes.

- **Update (lead, 2026-12-13):** Boot stage 11 now passes `services.deferrer` to `wire_game_flow`, and `[&"overflowed", "Game flow"]` is out of `NOT_YET_WIRED`. The open clause is closed; tests/integration/app passes (83). The `deferrer` parameter becomes required when the next story touches `wiring.gd`.
