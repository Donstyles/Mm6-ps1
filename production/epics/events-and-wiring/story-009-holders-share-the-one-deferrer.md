# Story 009: Every holder's Deferrer is FrameLoop's one Deferrer, and no presentation module holds one

> **Epic**: Events, the Deferrer and the wiring
> **Status**: Complete
> **Layer**: Foundation (Platform; `src/app/`)
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

A second Deferrer would be drained by nobody, so its answers would never run; a presentation module with one could change play from what it only shows. Both are Boot mistakes, caught after Boot by identity.

**GDD**: `docs/architecture/architecture.md` (§ 7.3 rule 1; Platform module)
**Requirement**: `TR-events-010`
*Registered 2026-12-13 by this run; text in `docs/architecture/tr-registry.yaml`.*

**ADR Governing Implementation**: ADR-0006: Event architecture; ADR-0005: State management and dependency injection
**ADR Decision Summary**: ADR-0006 Decision 8 rule 1: one Deferrer; each holder's `_deferrer` is `FrameLoop.deferrer()`. Holders: Game flow, Heroes and party, Movement, Hero actions, Hits, Conditions, Creature behaviour, the roster, World structure, Save and load, `src/app/settings_notice.gd`, `src/app/data_report_notice.gd`. Presentation never (Decision 5). ADR-0005: the Deferrer is injected into each holder and kept in a field `_deferrer`.
**ADR Version**: ADR-0006 2026-12-12; ADR-0005 2026-12-12
**ADR status check**: both Accepted. ADR-0005's ADR-0003 dependency covers the save only. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Reads a private field by `get(&"_deferrer")` in the test only.

**Control Manifest Rules (Foundation)**:
- Forbidden: presentation holding a Deferrer. (ADR-0006 D5; ADR-0011 D6)
- Required: the Deferrer is kept in a field named `_deferrer`. (ADR-0006 D3, "Assumed of ADR-0005")

---

## Acceptance Criteria

*From ADR-0006 Validation 9(d):*

- [ ] **GIVEN** App booted to frame 1 in a test, **WHEN** the test walks `Services.built` and every other `Services` field, **THEN** every module in the holder list that exists has a `_deferrer` that `is_same` as `frame_loop.deferrer()`, and no module in the presentation list (the kit's presentation half, HUD, Combat presentation, Sound's listening side, the render bridge, Figures) that exists has a `_deferrer` field at all.

---

## Implementation Notes

*Derived from ADR-0006 Decision 8 rule 1:*

- Keep both lists as constants in the test, each entry naming the `Services` field; a field not yet built is skipped and counted, like `NOT_YET_WIRED`.
- In Milestone 1 the holders that exist are Game flow and the two App notices; the kit and Sound are the presentation checked.

---

## Out of Scope

- Story 010: teardown. Owners' purity (Validation 6) is each listener's own story.

---

## Files

- `tests/integration/app/app_wiring_test.gd` (the holders case)

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/app/app_wiring_test.gd` (holders case), must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/events-and-wiring/story-008-wires-match-the-catalogue-in-order.md`
- Unlocks: `production/epics/events-and-wiring/story-010-teardown-leaves-no-connection.md`

## Completion Notes

Test: app_wiring_test.gd (holders cases). Seen failing by mutation: inverting the identity test gave "presenter (presentation) has a _deferrer expected 2, got 1". Holders found: Game flow, options handout; SettingsNotice and the data report notice are not in Services (skipped). Presentation checked: kit, sound, title_owner.
