# Story 013: A re-ask chain through asker_told ends in one frame, bounded by request priority

> **Epic**: Events, the Deferrer and the wiring
> **Status**: Complete
> **Layer**: Foundation (Platform; Game flow and the Deferrer together)
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

`asker_told -> asker_told` is the one self-edge the acyclic check (story 006) skips by name. It is safe only because a `displaced` needs a strictly higher pending priority, so a re-ask chain is at most as long as the number of priority levels. This story proves that at run time with two askers and a real drain.

**GDD**: `docs/architecture/architecture.md` (§ 7.3); `design/gdd/game-flow.md` (rules 8, 9)
**Requirement**: `TR-events-013`
*Registered 2026-12-13 by this run; text in `docs/architecture/tr-registry.yaml`.*

**ADR Governing Implementation**: ADR-0006: Event architecture; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0006 Decision 8: the self-edge exemption, bounded by ADR-0004 Decision 9's Displaced rule: a request accepted this frame is displaced only by a higher-priority request accepted later in the same frame; its asker is told `displaced` once; a request not above the one pending is refused in its `RequestAnswer`, never told as an event.
**ADR Version**: ADR-0006 2026-12-12; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: None beyond the Deferrer's.

**Control Manifest Rules (Foundation)**:
- Required: a handler defers a named method that asks; it never asks itself. (ADR-0004 G8; ADR-0006 D5)
- Required: `ModeAsker` tokens compared with `is_same`. (ADR-0004 D9)

---

## Acceptance Criteria

*From ADR-0006 Validation 17:*

- [ ] **GIVEN** Game flow in a `FrameLoop` with a real `Deferrer` and two test askers, low (priority 30) and high (priority 90), each listening to `asker_told` and deferring a re-ask of its own mode when told `displaced`, **WHEN** low then high ask in one `w1_heroes` step, **THEN** the drain ends under the cap with no fault, low is told `displaced` exactly once, low's re-ask is refused in its `RequestAnswer` ("lower priority") and no further `asker_told` is emitted, and high's mode is on top next frame.

---

## Implementation Notes

*Derived from ADR-0006 Decision 8:*

- The test's askers are fixture listeners connected by the test (allowed outside `src/`), filtering `asker_told` by `is_same` on their own token.

---

## Out of Scope

- Game flow's priority rules themselves: `production/epics/frame-loop-and-modes/story-023-priority-displaced-and-held-defeat.md`.

---

## Files

- `tests/integration/app/app_re_ask_bound_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/app/app_re_ask_bound_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/events-and-wiring/story-006-defer-graph-is-acyclic.md`, `production/epics/frame-loop-and-modes/story-023-priority-displaced-and-held-defeat.md`
- Unlocks: None

## Completion Notes

Passed at once (built by frame-loop 023). Mutation: _settle refusal disabled gave "expected [p30:p30:displaced], got [... 11 entries]" and a fault. Restored.
