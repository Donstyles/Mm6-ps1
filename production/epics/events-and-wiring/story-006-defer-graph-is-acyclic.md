# Story 006: The defer graph is acyclic but for the one exempt self-edge on asker_told

> **Epic**: Events, the Deferrer and the wiring
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (Platform; `src/app/`)
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

What bounds a drain is not the cap but the shape of the defer graph: if no answer can lead back to the signal that caused it, every drain ends. The cap only detects a bug. This check runs on the catalogue table, so a new epic that adds a row with a cycle fails before any code emits.

**GDD**: `docs/architecture/architecture.md` (§ 7.3; Platform module)
**Requirement**: `TR-events-007`
*Registered 2026-12-13 by this run; text in `docs/architecture/tr-registry.yaml`.*

**ADR Governing Implementation**: ADR-0006: Event architecture
**ADR Decision Summary**: Decision 8: the defer graph's nodes are signals; an edge runs from a signal to each signal one of its deferring listeners' answers can emit (Appendix, second block). It must be acyclic. One self-edge is exempt by name, `asker_told -> asker_told`, bounded by request priority (ADR-0004 Decision 9, Displaced). The longest chain today is three.
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Pure GDScript over `const` arrays.

**Control Manifest Rules (Foundation)**:
- Required: the defer graph stays acyclic. (ADR-0006 D8)
- Required: tests are deterministic and do no file I/O in unit tests. (Test Rules)

---

## Acceptance Criteria

*From ADR-0006 Validation 9(e):*

- [x] **GIVEN** `WiringCatalogue`'s `ROWS` and `DEFER_GRAPH`, **WHEN** `app_defer_graph_test.gd` builds the signal graph and searches it for cycles, **THEN** the real catalogue has no cycle but `asker_told -> asker_told`, which is skipped by name only, the longest chain is reported (3 today); and a test copy of the tables with one planted edge `mark_lost -> hero_down` and one planted self-edge `top_changed -> top_changed` each fails, naming the signals of the cycle.

---

## Implementation Notes

*Derived from ADR-0006 Decision 8:*

- Put the graph builder in `wiring_catalogue.gd` as `static func` pure arithmetic over its argument tables (allowed: ADR-0005 D1 "a `static func` is pure arithmetic only"), so the test passes the planted copies.
- A D listener's edges come from the defer-graph block, keyed by (listener, heard); an R listener adds none.
- "Signals the answer may emit" entries such as `(none: ...)` give no edge.

---

## Out of Scope

- Story 013: the run-time proof that a re-ask chain through `asker_told` ends (Validation 17).

---

## Files

- `src/app/wiring_catalogue.gd`
- `tests/unit/app/app_defer_graph_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/app/app_defer_graph_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/events-and-wiring/story-005-wiring-catalogue-matches-the-appendix.md`
- Unlocks: `production/epics/events-and-wiring/story-013-re-ask-chain-ends-by-priority.md`

---

## Implementation Notes (as built, 2026-12-13)

- `WiringCatalogue.defer_cycle(graph)` (first cycle found, first signal repeated last, else empty) and `longest_defer_chain(graph)` (signals on the longest path; 3 today), static and pure over their argument so the test passes planted copies. The exempt edge is `asker_told -> asker_told`, skipped by name only. The check takes the defer block alone (the (listener, heard) lines are the D edges); the D-listener membership is story 005's `test_table_every_defer_line_names_a_d_listener_of_the_signal_it_hears`.
- Test-first: the suite failed to load before the functions existed; planted `mark_lost -> hero_down` and `top_changed -> top_changed` are found, the real graph is clean.
