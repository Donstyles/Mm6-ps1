# Story 010: Blocked and Watching fire nothing, and nothing pressed there fires afterwards

> **Epic**: Input and bindings
> **Status**: Complete
> **Layer**: Foundation (`src/input/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

During Loading (Blocked) and while the player only watches (Watching), presses are discarded, never queued: a press during a load must not fire an attack when the area appears. In Watching only the system menu still opens.

**GDD**: `design/gdd/input-and-bindings.md` (States and Transitions; AC-24, AC-45)
**Requirement**: `TR-input-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: Blocked discards presses; none is replayed after; Watching fires only `open_system_menu` from its reserved inputs (ADR-0009 Decision 6; Validation 17).
**ADR Version**: ADR-0009 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: None.

**Control Manifest Rules (Input, ADR-0009)**:
- Required: contexts and overlays follow D6. (ADR-0009 D6)

---

## Acceptance Criteria

*From ADR-0009 Validation 17 and Input AC-24, AC-45:*

- [ ] **GIVEN** the context Blocked, **WHEN** any bound input is pressed (and held), and Blocked then ends into Exploring, **THEN** no action fires during Blocked and none fires because of that press afterwards; and **GIVEN** Watching, **WHEN** the inputs bound to `attack`, `move` and `use` are pressed and Watching ends, **THEN** none fires then or after, while Esc or the controller's Menu button fires `open_system_menu` once.

---

## Implementation Notes

- Held inputs pressed during Blocked are Waiting when it ends (rule 17's mechanism from story 009).

---

## Out of Scope

- Story 034: Defeat's Watching and Menu phases with real Game flow.

---

## Files

- `src/input/input_system.gd`
- `tests/unit/input/input_blocked_and_watching_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/input/input_blocked_and_watching_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] `tests/unit/input/input_blocked_and_watching_test.gd`, 6 tests pass.

---

## Dependencies

- Depends on: `production/epics/input/story-009-contexts-and-rule-17-cancel.md`
- Unlocks: None

---

## Completion Notes

- Seen failing: `line 111: expected [], got ["use:1"]` (a held press from Blocked released into Exploring gave a release) with the `_on_top_changed` SCRIPT ERROR.
- Uses story 009's mechanism: nothing is bound in Blocked, so presses are noted and become Waiting. Watching uses a test def of `open_system_menu` with contexts exploring and watching (the factory default has Exploring only; the shipped row has both). Esc and pad Start each fire it once.
- Shipped-row check of Watching is data story 003's.

### Lead rulings (2026-12-13)

- **Factory row:** `InputDefs.defaults()` gets `open_system_menu` in Exploring and Watching, to match the shipped row. Owed as a small test-first follow-up; the Watching test's own def can then go.
- **Wiring:** `ModeRequests.top_changed` to `InputSystem._on_top_changed`, with a `wiring_catalogue.gd` row, is owed to App with the next story that edits `src/app/wiring.gd`.
- **CANCELLED keeps the original device and pad:** stands.
- **`navigate` is not a hold** in `ScriptedInputActions`: stands.
- **Reused ActionEvent records:** stands; tests read names at once (the helper in the 008 test).
- **Lambdas capturing `self` in tests leak:** connect methods. Recorded for builder briefs.
- Story 009 stays In Progress until stories 012, 013, 016 and 023 close its three open clauses.

### Owed fix done (2026-12-13)

- `InputDefs.defaults()` now has `open_system_menu` in Exploring and Watching with `key:Escape` and `pad:start` reserved (`InputDefs.def` gained a `reserved_pad` argument). The Watching test's own def is gone; it uses the defaults.
- Seen failing: `line 138: expected ["open_system_menu:0"], got []` (the pad Start test: the factory row had no reserved pad input). The Watching context part was edited in the same step as the first run, so its own failure was not seen alone.
- Still owed to App: the `top_changed` wiring (see rulings above); not touched.
