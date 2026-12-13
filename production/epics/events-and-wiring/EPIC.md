# Epic: Events, the Deferrer and the wiring

> **Layer**: Foundation (Platform `core/frame` (`Deferrer`) and App's wiring)
> **GDD**: docs/architecture/architecture.md (§ 7, How Systems Talk. Platform module, no system GDD)
> **Architecture Module**: `src/core/frame/deferrer.gd`, `src/app/wiring.gd`, the announcement catalogue and the static wire check
> **Milestone**: 1 (Technical setup); its wiring list grows with each later epic
> **Status**: Ready (parts Blocked: ADR-0002, ADR-0014)
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: Not yet created: run `/create-stories events-and-wiring`

## Overview

This epic builds how systems talk. Every announcement is a typed, past-tense signal declared on the narrowest base its listeners are typed on; there is no event bus (ADR-0006 Decision 1). Only App connects, at Boot, with no flags, in one fixed wiring order, which is the order listeners run in (Decisions 3 and 4). A handler records into its own module's state or defers a named method to the one `Deferrer`; it never commands, asks, emits or awaits, and presentation only records (Decision 5). `FrameLoop` drains the Deferrer after every phase but the last two (Decision 8, ADR-0004).

The record chose this so that the order in which answers run is fixed and testable, which settles Heroes and party rule 19 and Conditions rule 21 (Decision 7), and so that a static wire check can compare the wiring against the catalogue in the record's appendix (Decision 10).

In Milestone 1 the Deferrer, the wiring module and its test exist with the wires the title needs (Game flow, Input, the kit, Sound). Each later epic adds its own rows to the wiring in catalogue order; this epic owns the mechanism and the check, not every wire.

Risks: Knowledge risk is HIGH. Small in code, large in consequence: a wrong wiring order changes what every answer sees. The wire check is the guard and is built first.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0006: Event architecture | Typed past-tense signals on the narrowest base, no bus; only App connects, in one wiring order; a handler records or defers to the one `Deferrer`, drained after each phase | HIGH |
| ADR-0004: Frame order, modes and clocks | One `FrameLoop._process` runs the same phases every frame; Game flow alone writes the world, stage and interface clocks in F1; a mode change accepted in frame N applies in F0 of N+1; Loading runs tasks a bounded slice a frame | HIGH |
| ADR-0005: State and dependency injection | No autoloads or lookup; App builds every service in Boot stages into one `Services` record; narrow `@abstract` bases; capabilities are handed out; named chance streams; `teardown()` after the last frame | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| none | No registered requirement belongs to this module alone; see Requirements served below | not applicable |

**Requirements covered by Accepted ADRs**: 0 / 0

### Untraced Requirements

None.

### Requirements served (stories live in the owning epic)

These cite ADR-0006, which this module implements; each is listed once, in its own system's epic, and its story there depends on this epic's.

TR-flow-012, TR-flow-014, TR-flow-021, TR-hud-003, TR-hud-009, TR-hud-012, TR-movement-015, TR-movement-019, TR-behaviour-005, TR-behaviour-012, TR-behaviour-015, TR-behaviour-016, TR-roster-003, TR-roster-004, TR-roster-005, TR-roster-010, TR-roster-011, TR-roster-013, TR-party-006, TR-party-007, TR-party-014, TR-actions-009, TR-actions-011, TR-actions-016, TR-hits-010, TR-hits-011, TR-hits-012, TR-hits-016, TR-hits-020, TR-conditions-003, TR-conditions-006, TR-conditions-009, TR-conditions-011, TR-conditions-012, TR-conditions-019, TR-feedback-001, TR-feedback-002, TR-feedback-013, TR-feedback-017, TR-sound-022

## Blocked Parts

Marked as `docs/architecture/control-manifest.md` (Manifest Version 2026-12-13) marks them. No story is written for these parts until the record is accepted.

- Wiring 16 (Figures: `area_left`) and 19 (render bridge: `place_loaded`): **Blocked until ADR-0014 and ADR-0002 are accepted** (ADR-0006 D4).

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every validation item of the governing records that this module owns is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
- The static wire check passes against ADR-0006's catalogue for every wire that exists
