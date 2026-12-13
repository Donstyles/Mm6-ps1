# Story 008: After Boot the wires match the catalogue one to one, in the wiring order, and listeners run in that order

> **Epic**: Events, the Deferrer and the wiring
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (Platform; `src/app/`)
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Listener order is connection order, stably, on 4.7.2 (P1a), but the engine's reference does not promise it, so the test pins it. The wiring order (Decision 4) is the order in which answers deferred from one emission run; it is what makes Heroes and party rule 19 testable. This story adds rule 4 of the wire check to `app_wiring_test.gd` in the staged form: rows in `WiringCatalogue.NOT_YET_WIRED` are skipped, and that list only shrinks.

**GDD**: `docs/architecture/architecture.md` (§ 7.3; Platform module)
**Requirement**: `TR-events-009`
*Registered 2026-12-13 by this run; text in `docs/architecture/tr-registry.yaml`.*

**ADR Governing Implementation**: ADR-0006: Event architecture
**ADR Decision Summary**: Decision 4: Godot calls listeners in connection order; the wiring order is App's order of `wire_<module>` calls (1 Game flow, 2 Input, ... 14 the kit, 15 HUD, 17 Combat presentation, 18 Sound); inside one wire method, the owner's signal declaration order. Decision 10 rule 4: catalogue rows and wires match one to one in the wiring order; a debug build wires every row; a release build wires no `debug` row; a signal's rows are merged across builds before the order is compared.
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Wiring 16 (Figures) and 19 (render bridge) rest on ADR-0014 (Proposed) and ADR-0002 (Accepted 2026-12-13): never wired, listed in `NOT_YET_WIRED` with their record; row 19 waits now on the render bridge being built, not on its record. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `Signal.get_connections()` order is the engine's internal order (P1a); re-run P1 on upgrade (ADR-0006 Risks: the fallback is owner-called ordered lists).

**Control Manifest Rules (Foundation)**:
- Required: only `src/app/wiring.gd` connects, at Boot stage 11, in the D4 wiring order. (ADR-0006 D3, D4)
- Forbidden: connecting after Boot. (ADR-0006 D3)

---

## Acceptance Criteria

*From ADR-0006 Validation 9(a), (b) and (c, rule 4):*

- [ ] **GIVEN** App booted through stage 11 in a debug run, **WHEN** `app_wiring_test.gd` runs, **THEN** (a) three recording listeners connected in a known order to one test signal run in that order; (b) for every signal the catalogue names, `get_connections()` lists its listeners in the catalogue's order; (c) every catalogue row not in `NOT_YET_WIRED` is wired exactly once and no wire exists without a row; and a fixture `Wiring` that wires two Milestone 1 listeners in swapped order, or wires a `debug` row while the test asserts a release build, fails naming the row.

---

## Implementation Notes

*Derived from ADR-0006 Decisions 4 and 10:*

- The release-build case is tested by calling the check with `is_release = true` on a fixture, since the test run is a debug build; the real release case is checked by the export story (Boot story 019) only if it runs tests, which it does not today: note it.
- Milestone 1's wires (Game flow, Input, Settings, the options handout, the data report and settings notices, the kit, Sound) land with their epics; each removes its pairs from `NOT_YET_WIRED`.
- The test prints the remaining `NOT_YET_WIRED` count so its shrinking is visible.

---

## Out of Scope

- Story 009: every holder shares FrameLoop's Deferrer. Story 010: teardown leaves no connection.

---

## Files

- `tests/integration/app/app_wiring_test.gd`
- `tests/support/wire_check.gd`
- `src/app/wiring_catalogue.gd` (`NOT_YET_WIRED`)

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/app/app_wiring_test.gd` (the order and catalogue cases), must exist and pass under `bash tests/run.sh`.

**Status**: [x] `tests/integration/app/app_wiring_test.gd` passes under `bash tests/run.sh`.

### Build notes (2026-12-13)

- Seen failing first (2026-12-13), before any wire code: `app_wiring_test.gd::test_every_wire_the_catalogue_names_for_a_wired_listener_is_a_wire_method` line 215 "InputActions.system_menu_pressed -> wire_game_flow is not a method of Wiring"; `::test_the_booted_game_wires_match_the_catalogue_one_to_one_in_order` line 234 "InputActions.system_menu_pressed -> Game flow: not wired"; `::test_game_flow_hears_the_system_menu_press_through_the_wire` line 243 "expected 1, got 0". The fixture cases (swapped pair, debug row in a release build, row never wired, wire with no row) failed first against a `check_catalogue` stub that returned nothing ("expected 1, got 0").
- Built: `WireCheck.check_catalogue` (rule 4), `WiringCatalogue.WIRING_ORDER`, `Wiring.wire_game_flow(game_flow, input)` (only `system_menu_pressed` has a handler), `BootStages.stage_11`, `GameFlow.teardown()`. `NOT_YET_WIRED` lost `[system_menu_pressed, Game flow]` (134 remain; the test prints the count).
- Names settled: `wire_` plus the listener in snake_case; `wire_the_roster` is now `wire_roster`, `wire_the_parts_owner` is `wire_parts_owner`; `every asking module but the kit` is no one method (each asking module's own wire connects `_on_asker_told`).
- The real release build is not checked here (no test runs in an export; Boot story 019 does not run tests): the release case is tested with `is_release = true` on fixtures.

---

## Dependencies

- Depends on: `production/epics/events-and-wiring/story-007-static-wire-check-finds-planted-faults.md`, `production/epics/boot-and-composition-root/story-011-boot-ends-on-title.md` (stage 11 runs the wiring)
- Unlocks: `production/epics/events-and-wiring/story-009-holders-share-the-one-deferrer.md`, `production/epics/events-and-wiring/story-012-overflow-ends-play-through-the-wire.md`
