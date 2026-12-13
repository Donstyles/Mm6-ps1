# Story 013: A closed game leaves nothing behind

> **Epic**: Boot, state and the composition root
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (Platform; `src/app/` is exempt from the layer rule)
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

A test must leave nothing behind and be able to prove it (ADR-0005 Requirements). A leak in a long-lived service is invisible in play and shows up only as "ObjectDB instances were leaked" at exit, or as one test's state leaking into the next. The epic's Definition of Done asks for a `WeakRef` test proving a clean end after `teardown()`. This story writes it for the whole Milestone 1 Boot: every object App built is gone once teardown has run and the references are dropped.

**GDD**: `design/gdd/game-flow.md` (no criterion for object lifetime)
**Requirement**: `TR-boot-012`
*Registered 2026-12-13 (Platform module, no GDD system of its own); text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0005 Decision 10 ("a clean end is proved") with Validation 11 applied to App, and the epic's Definition of Done.*

**ADR Governing Implementation**: ADR-0005: State management and dependency injection
**ADR Decision Summary**: Decision 10: every module that connects a signal, stores a `Callable`, holds a `bind_*` partner, keeps a queue or makes engine objects outside the tree has `teardown()`, safe twice, which undoes them. A clean end is proved by `WeakRef`s to everything built, all empty after `teardown` and dropping references (P4); the orphan node count as before (`Performance.OBJECT_ORPHAN_NODE_COUNT` or `Node.get_orphan_node_ids()`); `AudioServer.bus_count` as before. Play code connects named methods only, since `bind` of an object and lambdas using members make cycles.
**ADR Version**: 2026-12-12
**ADR status check**: Accepted; the ADR-0003 part (the store) is not built in Milestone 1. Ready (noted in EPIC.md).

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Probe P4: no cycle from a plain method connection or a stored method `Callable`; a leak until `teardown` from `method.bind(self)`, a lambda using members, or a `var` back; after `teardown` all freed (`WeakRef`). `Node.get_orphan_node_ids()` is in the 4.7.2 reference (post-cutoff; P4). Leaks print "ObjectDB instances were leaked" at exit; `tests/run.sh` exits 3 on a leak (manifest Test Rules).

**Control Manifest Rules (Foundation)**:
- Required: call `teardown()` in `after_each`; a WeakRef test checks a clean end. (Test Rules; ADR-0005 D10)
- Required: `teardown()` is safe to call twice and emits nothing. (ADR-0005 D10)
- Forbidden: lambdas in play code connections. (ADR-0005 D10; ADR-0006 D3)
- Guardrail: none.

---

## Acceptance Criteria

*From ADR-0005 Decision 10 and Validation 11, applied to the Milestone 1 Boot:*

- [ ] **GIVEN** the game booted through every Milestone 1 stage with a `WeakRef` taken to every object field of `Services` and to every entry of `built`, and the orphan node count and `AudioServer.bus_count` read before Boot, **WHEN** a closing frame has run `teardown()` and every reference to App and `Services` is dropped, **THEN** every `WeakRef` is empty, the orphan node count and `AudioServer.bus_count` equal their values before Boot, and the run prints no "ObjectDB instances were leaked".

---

## Implementation Notes

*Derived from ADR-0005 Decision 10 and Guideline 12:*

- Take the `WeakRef`s by walking `Services.get_property_list()` for object fields, plus `built`, so a field added by a later story is covered without editing the test.
- This uses story 012's closing path, which runs in a child engine process (ruled 2026-12-13). The check runs in that process: the probe scene takes the `WeakRef`s and counts before Boot, and in its own `_exit_tree` (after App's) frees App, drops `Services`, and prints one marker line per `WeakRef` and count; the parent test asserts the markers and that the child printed no "ObjectDB instances were leaked".
- A module whose own stories missed a `teardown()` duty shows up here: fix it in that module's epic, never by excusing it in this test (CI/CD Rules: never disable a failing test).
- `AudioServer.bus_count` matters once Sound's `VoiceBusPool` is built (story 014): the pool removes its buses by name prefix in `teardown` (architecture § 4.3).

---

## Out of Scope

- Each module's own clean-end unit test (Guideline 12): its own epic.
- Hits and Conditions' bound cycle (Validation 12): the hits and conditions epics.
- The `WorldState` store and Save and load: Blocked until ADR-0003 is accepted.

---

## Files

- `tests/integration/app/app_clean_end_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/app/app_clean_end_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] `app_clean_end_test.gd` passes under `bash tests/run.sh`.

### Build notes (2026-12-13)

- The test passed on first run (the modules were already clean), so it was broken on purpose: a static array in `Wiring` keeping `game_flow` alive made it fail with "line 19: PROBE weak log_sink alive=true" (and every other field), then the change was restored.
- The `WeakRef`s are taken by walking `Services.get_property_list()` and `built` in the probe; counts of orphan nodes and `AudioServer.bus_count` are printed before and after.

---

## Dependencies

- Depends on: `production/epics/boot-and-composition-root/story-012-closing-tears-down-in-the-last-frame.md`
- Unlocks: `production/epics/boot-and-composition-root/story-016-failure-screen-try-again-and-quit.md`, `production/epics/boot-and-composition-root/story-018-whole-game-boot-test.md`
