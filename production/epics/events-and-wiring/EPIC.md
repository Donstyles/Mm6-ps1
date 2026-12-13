# Epic: Events, the Deferrer and the wiring

> **Layer**: Foundation (Platform `core/frame` (`Deferrer`) and App's wiring)
> **GDD**: docs/architecture/architecture.md (§ 7, How Systems Talk. Platform module, no system GDD)
> **Architecture Module**: `src/core/frame/deferrer.gd`, `src/app/wiring.gd`, the announcement catalogue and the static wire check
> **Milestone**: 1 (Technical setup); its wiring list grows with each later epic
> **Status**: Ready (parts Blocked: ADR-0014)
> **Unblocked 2026-12-13**: ADR-0002 Accepted (wiring 19 lifted; ADR-0014 is still Proposed)
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: 13 stories (see Stories below)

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
| TR-events-001 to TR-events-013 | This Platform module's own requirements (the Deferrer's rules, the catalogue, the wire checks, the CI greps, overflow and the re-ask bound), registered 2026-12-13 by `/create-stories` from ADR-0006, one per story (see each story) | ADR-0006, ADR-0004, ADR-0005 ✅ |

**Requirements covered by Accepted ADRs**: 13 / 13

### Untraced Requirements

None.

### Requirements served (stories live in the owning epic)

These cite ADR-0006, which this module implements; each is listed once, in its own system's epic, and its story there depends on this epic's.

TR-flow-012, TR-flow-014, TR-flow-021, TR-hud-003, TR-hud-009, TR-hud-012, TR-movement-015, TR-movement-019, TR-behaviour-005, TR-behaviour-012, TR-behaviour-015, TR-behaviour-016, TR-roster-003, TR-roster-004, TR-roster-005, TR-roster-010, TR-roster-011, TR-roster-013, TR-party-006, TR-party-007, TR-party-014, TR-actions-009, TR-actions-011, TR-actions-016, TR-hits-010, TR-hits-011, TR-hits-012, TR-hits-016, TR-hits-020, TR-conditions-003, TR-conditions-006, TR-conditions-009, TR-conditions-011, TR-conditions-012, TR-conditions-019, TR-feedback-001, TR-feedback-002, TR-feedback-013, TR-feedback-017, TR-sound-022

## Blocked Parts

Marked as `docs/architecture/control-manifest.md` (Manifest Version 2026-12-13) marks them. No story is written for these parts until the record is accepted.

- Wiring 16 (Figures: `area_left`): **Blocked until ADR-0014 is accepted** (ADR-0006 D4).
- Wiring 19 (render bridge: `place_loaded`): **Unblocked 2026-12-13: ADR-0002 Accepted** (ADR-0006 D4; manifest 2026-12-13.2, Blocked Until Accepted). It is wired when the render bridge exists (period-rendering epic); until then it stays in `NOT_YET_WIRED` as an unbuilt listener.

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | [The Deferrer queues only named methods and refuses lambdas](story-001-deferrer-queues-only-named-methods.md) | Logic | In Review | ADR-0006 |
| 002 | [The Deferrer drains first in, first out, and refuses a drain inside a drain](story-002-deferrer-drains-in-order.md) | Logic | In Review | ADR-0006 |
| 003 | [A drain past the cap drops the rest, logs one fault and emits overflowed](story-003-deferrer-overflow-drops-and-reports.md) | Logic | In Review | ADR-0006, ADR-0004 |
| 004 | [The Deferrer checks each phase it enters and refuses a defer in f6_present and f7_between](story-004-deferrer-phase-checks.md) | Logic | In Review | ADR-0006, ADR-0004 |
| 005 | [The announcement catalogue is a typed table that matches ADR-0006's Appendix row for row](story-005-wiring-catalogue-matches-the-appendix.md) | Integration | In Review | ADR-0006 |
| 006 | [The defer graph is acyclic but for the one exempt self-edge on asker_told](story-006-defer-graph-is-acyclic.md) | Logic | In Review | ADR-0006 |
| 007 | [The wiring module records its calls, and the static wire check fails every planted fault](story-007-static-wire-check-finds-planted-faults.md) | Integration | In Review | ADR-0006 |
| 008 | [After Boot the wires match the catalogue one to one, in the wiring order, and listeners run in that order](story-008-wires-match-the-catalogue-in-order.md) | Integration | In Review | ADR-0006 |
| 009 | [Every holder's Deferrer is FrameLoop's one Deferrer, and no presentation module holds one](story-009-holders-share-the-one-deferrer.md) | Integration | Complete | ADR-0006, ADR-0005 |
| 010 | [After every module's teardown no connection remains](story-010-teardown-leaves-no-connection.md) | Integration | Complete | ADR-0006, ADR-0005 |
| 011 | [The event ban check finds stray drains, flags, emits, connects and impure handlers](story-011-event-ban-check-finds-planted-lines.md) | Integration | Complete | ADR-0006 |
| 012 | [An overflowing drain reaches Game flow through App's wire, and play ends at the next F0](story-012-overflow-ends-play-through-the-wire.md) | Integration | Complete | ADR-0006, ADR-0004 |
| 013 | [A re-ask chain through asker_told ends in one frame, bounded by request priority](story-013-re-ask-chain-ends-by-priority.md) | Integration | Complete | ADR-0006, ADR-0004 |

Build order is the numbering inside this epic; the order across epics (this epic's 001 to 004 first of all, since Boot story 010 builds the Deferrer and FrameLoop drains it) is written out in `production/epics/frame-loop-and-modes/EPIC.md`, Stories. Choices made 2026-12-13 by `/create-stories` under the owner's standing leave ("You decide. Strong foundation."):

- **Granularity.** `story_granularity: fine`: one criterion a story, each an ADR-0006 Validation item or Migration Plan step.
- **Staged wire check.** The catalogue carries every Appendix row; pairs whose owner or listener does not exist yet sit in `WiringCatalogue.NOT_YET_WIRED`, which only shrinks (the same staged form as Boot's `NOT_YET_BUILT`). Wiring 16 stays there, marked Blocked by ADR-0014. Wiring 19 was marked Blocked by ADR-0002 until its acceptance on 2026-12-13; it stays in `NOT_YET_WIRED` until the render bridge is built, and `WiringCatalogue.BLOCKED` in `src/app/wiring_catalogue.gd` still names ADR-0002 (Proposed) for it until a code story changes that.
- **Owners' validations stay with the owners.** ADR-0006 Validations 2 to 6 per owner, 7, 10 to 14 belong to each owner's or listener's epic; Validation 15 is in place since commit `b633b1a`.
- **Asks of the technical director, ruled 2026-12-13.** `GameFlow._on_overflowed(_last_method: StringName, _dropped: int)` takes the signal's two arguments (story 012; ADR-0004 Key Interfaces changed to match). ADR-0006's Appendix becomes a pointer to `wiring_catalogue.gd` at story 005's close, made by the technical director in the same change that removes the test's Appendix parse (story 005's second criterion). Both are dated in ADR-0006's review record; stories 001 to 004 are unchanged.
- **QL-STORY-READY: NOT ASSESSED.** The qa-lead agent could not be reached from the session that wrote the stories; each story's QA Test Cases point to `/qa-plan`.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every validation item of the governing records that this module owns is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
- The static wire check passes against ADR-0006's catalogue for every wire that exists
