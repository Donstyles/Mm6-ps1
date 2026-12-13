# Story 010: After every module's teardown no connection remains

> **Epic**: Events, the Deferrer and the wiring
> **Status**: Complete
> **Layer**: Foundation (Platform; `src/app/` and every listening module)
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

A connection does not keep a listener alive (P1i), but one left behind after teardown is a leak the clean-end check (Boot story 013) would see as leaked instances. Each listening module disconnects what App connected to it in its own `teardown()`; this story checks it across the whole wiring and gives the Deferrer its own `teardown()`.

**GDD**: `docs/architecture/architecture.md` (§ 7.2; Platform module)
**Requirement**: `TR-events-011`
*Registered 2026-12-13 by this run; text in `docs/architecture/tr-registry.yaml`.*

**ADR Governing Implementation**: ADR-0006: Event architecture; ADR-0005: State management and dependency injection
**ADR Decision Summary**: ADR-0006 Decision 3: each listening module's `teardown()` disconnects every connection made to it (`for c in get_incoming_connections(): (c["signal"] as Signal).disconnect(c["callable"])`, P6) and clears its queues and stored callables; safe to call twice. ADR-0005 Decision 10: App calls `teardown()` in reverse Boot order; tests call it in `after_each`.
**ADR Version**: ADR-0006 2026-12-12; ADR-0005 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `Object.get_incoming_connections()` per P6; re-run on upgrade.

**Control Manifest Rules (Foundation)**:
- Required: `teardown()` disconnects the module's incoming connections. (ADR-0006 D3)
- Required: `teardown()` is safe to call twice and emits nothing. (ADR-0005 D10)

---

## Acceptance Criteria

*From ADR-0006 Validation 9(f):*

- [ ] **GIVEN** App booted to frame 1 with every wire that exists, **WHEN** `teardown()` is called on every module in `Services.built` in reverse order, and then again, **THEN** for every signal the catalogue names, `get_connections()` is empty, no fault is logged, nothing is emitted during teardown, and the Deferrer's `pending()` is 0.

---

## Implementation Notes

*Derived from ADR-0006 Decision 3 and Key Interfaces:*

- `Deferrer.teardown()`: clears the queue; it is appended to `built` at stage 2 (Boot story 010 already appends it if it has `teardown()`).
- Each listener epic writes its module's `teardown()` as Key Interfaces shows; this story's test is the cross-check.

---

## Out of Scope

- App's teardown order and `quit()`: Boot stories 012 and 013.

---

## Files

- `src/core/frame/deferrer.gd` (`teardown`)
- `tests/integration/app/app_wiring_test.gd` (the teardown case)

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/app/app_wiring_test.gd` (teardown case), must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/events-and-wiring/story-009-holders-share-the-one-deferrer.md`, `production/epics/boot-and-composition-root/story-012-closing-tears-down-in-the-last-frame.md`
- Unlocks: `production/epics/boot-and-composition-root/story-013-clean-end-after-teardown.md`

## Completion Notes

Seen failing: "Nonexistent function teardown in base Deferrer" and Input connections left. Built Deferrer.teardown() and Input incoming-connection disconnect. OPEN: Kit.teardown() (src/ui/kit, other builder) leaves 4 connections (mode_changed, top_changed, asker_told); the test counts them and prints INFO until Kit disconnects; then drop the Kit exemption in the test. Also changed app_boot_stage_one_test.gd: Deferrer is now in built after chance.

### Update (2026-12-13, interface kit story 015's builder)

Complete: the open clause is closed. `Kit.teardown()` disconnects every incoming connection to its three recorders (`_on_mode_changed`, `_on_top_changed`, `_on_asker_told`); the engine's own connections to the Control (root window `size_changed`, `visibility_changed`) are left alone, since disconnecting them makes the engine print ERROR lines later. The Kit exemption and the INFO line are gone from `tests/integration/app/app_wiring_test.gd::test_after_teardown_of_every_built_module_no_catalogue_signal_has_a_connection`.
- Seen failing first (exemption removed, before the kit change): `line 424: ModeRequests.mode_changed still connected expected Array[String]([]), got Array[String](["Kit:<Control#...>._on_mode_changed"])` (and `top_changed` twice, `asker_told`), 24 passed, 1 failed. Bite proved after: with the disconnect disabled on purpose the same test fails again; restored.
