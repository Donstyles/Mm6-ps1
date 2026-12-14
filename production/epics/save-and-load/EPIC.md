# Epic: Save and load

> **Layer**: Core
> **GDD**: docs/architecture/adr-0003-what-a-save-can-identify.md (system 27 has no GDD (Not Started); ADR-0003, Accepted 2026-12-14, stands in)
> **Architecture Module**: `src/persistence/save/` (slots, save and load modes, `CollectStep.collect()`, `SaveFile`)
> **Milestone**: 4 (The first loop): "saving"
> **Status**: Slice Ready (story 001, written 2026-12-14); the rest Blocked: waits on system 27's GDD (Milestone 4)
> **Unblocked 2026-12-14**: ADR-0003 Accepted (control manifest 2026-12-14.2)
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-14.3
> **Stories**: 2 (the collect-and-bind slice, Ready; the whole-game field table snapshot check, Ready, pulled forward); the rest not yet created: run `/create-stories save-and-load` once system 27's GDD is approved

## Overview

Save and load will own the slots, the pending save and the collect order: `CollectStep.collect()` runs each `SaveWriter.write_to(store)` in order, and World structure asks it to collect before a place unloads (architecture § 3.3, § 4.3).

**Status: one slice Ready, the rest waiting on system 27's GDD.** ADR-0003 (what a save can identify) was accepted on 2026-12-14. System 27 still has no GDD; the roadmap writes it at Milestone 4. One slice is written ahead of it, because world-structure story 014 cannot be built without it and nothing in it is a player-facing choice of 27's: story 001 builds `SaveAndLoad` as a `CollectStep` whose `collect()` runs each `SaveWriter.write_to(store)` once in the fixed order (ADR-0005 Decision 6), `bind_places`, and App's stage 10 (a) line. Everything else waits for the GDD: slots, the pending save, Saving mode, `SaveFile` and its rotation, the read, the set-aside and reconciliation, migration and the field-table snapshot, the new-game and load tasks, and what the player is told.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0003: What a save can identify | State keyed by written ids; one store from Boot to quit, filled and cleared in place; a collect step makes the store whole before a save and before a place unloads; one JSON file per slot with a version, length and checksum, rotated by checked renames; save code names only Decision 9's members | HIGH |
| ADR-0005: State and dependency injection | No autoloads or lookup; App builds every service in Boot stages into one `Services` record; narrow `@abstract` bases; capabilities are handed out; named chance streams; `teardown()` after the last frame | HIGH |
| ADR-0008: Scene management and area loading | A whole place loads behind Loading; `PlaceRoot` swaps one `Place` node; `LeavePlaceTask` and `LoadPlaceTask`; every RID kept in one ledger and freed by hand | HIGH |

ADR-0003 is Accepted (2026-12-14) and governs this module; its row is added above the others.

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| none | No registered requirement belongs to this module alone; see Requirements served below | not applicable |

**Requirements covered by Accepted ADRs**: 0 / 0

### Untraced Requirements

None.

### Requirements served (stories live in the owning epic)

These cite ADR-0003, which this module implements; each is listed once, in its own system's epic, and its story there depends on this epic's.

TR-movement-016, TR-party-001, TR-party-015, TR-conditions-015

## Blocked Parts

- The whole module: `src/persistence/` was **Blocked until ADR-0003 is accepted**. **Unblocked 2026-12-14: ADR-0003 Accepted** (control manifest 2026-12-14.2, which also lifts the save size and time budget, ADR-0013 D6, and the save-touching parts of the play modules, ADR-0018 D9).
- Everything of system 27 beyond story 001's slice: **waits on system 27's GDD** (Milestone 4). Not a record's block: a design one. No story is written for it until the GDD is approved.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every validation item of the governing records that this module owns is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
- ADR-0003 is Accepted (done, 2026-12-14) and system 27's GDD is approved before any story beyond the slice (story 001) is written

## Stories

| # | Story | Type | Estimate | Status | ADR |
|---|-------|------|----------|--------|-----|
| 001 | [`SaveAndLoad` slice: `collect()` runs each `SaveWriter` once in order, `bind_places` once, App builds it at stage 10 (a)](story-001-collect-step-and-bind-places.md) | Integration | M | Complete | ADR-0005, ADR-0003, ADR-0008 |
| 002 | [The whole game's field table is checked against the committed snapshot in Save and load's own suite, with kinds `chance`, `world` and `hero` and the required fields](story-002-the-whole-game-field-table-snapshot-check.md) | Logic | S | Ready | ADR-0003 |

## Producer decisions (2026-12-14)

Made under the owner's standing instruction ("I approve everything that leads to these goals") and the coordinator's brief to ask no questions; the recommended option is taken and recorded here.

1. **One slice ahead of system 27's GDD.** Only what world-structure story 014 needs: `CollectStep`'s concrete side (`collect()`, run before a place is freed) and `bind_places`, with App's stage 10 (a) line. It makes no choice the GDD owns: `collect()`'s order is ADR-0005 Decision 6's, and when collect runs is ADR-0005's and ADR-0008's.
2. **The slice's `_init` is narrower than ADR-0005's** (no `SaveFile`, `ModeRequests` or `ModeAsker` yet); system 27's first story widens it and changes App's one call (Lead ruling needed in story 001).
3. **`SaveWriter` and its fake are boot story 006b's**, beside `CollectStep`, as ADR-0005 Decision 3 places them.

## Lead rulings (2026-12-14, on the producer's story writing)

Every "Lead ruling needed:" line in these stories is ruled at the default the producer wrote in brackets (32 lines across world-state 001 to 011, boot 006b and save-and-load 001). Where a default asks the technical director to list a call in an ADR (`WorldState.is_removed`, `places_bound`), that listing is owed at the ADR's next revision and does not hold the build. The producer's own decisions (SaveWriter in 006b, an in-memory store only, the limit knobs deferred, ADR-0003 over the GDD where they differ) are accepted.
