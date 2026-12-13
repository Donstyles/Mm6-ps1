# Epic: Boot, state and the composition root

> **Layer**: Foundation (Platform; `src/app/` is the composition root, exempt from the layer rule (architecture § 3.1))
> **GDD**: design/gdd/game-flow.md
> **Architecture Module**: `src/app/` (`app.tscn`, `app.gd`, `boot_stages.gd`, `services.gd`, the `AppExit` adapter, `close_if_asked`, the start-up failure screen), `src/core/log/`, `src/core/chance/`, `tests/support/` fakes and factories
> **Milestone**: 1 (Technical setup): the game starts to a title through the real Boot, and a build comes out
> **Status**: Ready (parts Blocked: ADR-0002, ADR-0003, ADR-0014)
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: Not yet created: run `/create-stories boot-and-composition-root`

## Overview

This epic makes the game start. `App` is the only node of `app.tscn`, the main scene; its `_ready()` runs the Boot stages into one typed `Services` record, building each service once and handing it on. Nothing in the game is an autoload or found by name (ADR-0005 Decision 1). A `RefCounted` takes its dependencies in `_init`, a Node in `setup()` before `add_child`; two modules that need each other are joined once by `bind_*`. `Log` is injected and a fault logged in a test fails it; chance comes from named streams seeded from one master seed by a stable hash. Every module with links has `teardown()`, run by App in reverse order after the last frame when the window is closed.

ADR-0005 chose this over autoloads because the parse check fails on autoload identifiers, because every module must run in a unit test with fakes, and because a whole-game test must be able to pre-fill the narrow fields of the `Services` record. ADR-0007 Decision 8 adds the stop at start: a refused required data file stops Boot after stage 3, and App shows its own failure screen with Try again and Quit (TR-flow-020).

For Milestone 1, Boot runs the stages that need no Proposed record: stage 1 (log, `AppExit`, clocks, `Deferrer`, chance streams, the physics behaviour check), 2 (data), 3 (text), 4 (Settings), 5 (Game flow), 6 (Input), the Sound and kit parts of stage 10, 11 (wiring), 12 (`FrameLoop.setup`) and 13 (`GameFlow.start`), ending on the Title mode. The play stages (8, 9) fill in as their epics land. The stages resting on ADR-0002, ADR-0003 and ADR-0014 are left out, by name, until those records are accepted.

Risks: Knowledge risk is HIGH (`@abstract` is 4.5). The Boot order is the dependency order of the whole game; this epic owns it, so it is the place a wrong order shows first. It also carries the Milestone 1 exit items that are not a module of their own: the export preset and the first build that starts to the title.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0005: State and dependency injection | No autoloads or lookup; App builds every service in Boot stages into one `Services` record; narrow `@abstract` bases; capabilities are handed out; named chance streams; `teardown()` after the last frame | HIGH |
| ADR-0004: Frame order, modes and clocks | One `FrameLoop._process` runs the same phases every frame; Game flow alone writes the world, stage and interface clocks in F1; a mode change accepted in frame N applies in F0 of N+1; Loading runs tasks a bounded slice a frame | HIGH |
| ADR-0007: Data, configuration and text | Every knob is JSON under `assets/data/<slug>/`, read once at Boot by `DataCatalog` against schemas in code; typed sealed records; words from our own text tables behind `Text` | LOW |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-flow-020 | Data unreadable at start: no mode entered; a start-up failure screen offers try again or quit | ADR-0004, ADR-0007, ADR-0011 ✅ |

**Requirements covered by Accepted ADRs**: 1 / 1

### Untraced Requirements

None.

### Requirements served (stories live in the owning epic)

These cite ADR-0005, which this module implements; each is listed once, in its own system's epic, and its story there depends on this epic's.

TR-flow-008, TR-hud-002, TR-hud-007, TR-hud-021, TR-movement-004, TR-movement-015, TR-movement-016, TR-behaviour-001, TR-behaviour-003, TR-behaviour-006, TR-behaviour-017, TR-roster-002, TR-roster-010, TR-roster-014, TR-party-001, TR-party-005, TR-party-013, TR-party-015, TR-actions-010, TR-actions-018, TR-hits-009, TR-hits-010, TR-hits-011, TR-hits-015, TR-hits-018, TR-hits-022, TR-conditions-003, TR-conditions-006, TR-conditions-010, TR-conditions-015, TR-feedback-022, TR-sound-010

## Blocked Parts

Marked as `docs/architecture/control-manifest.md` (Manifest Version 2026-12-13) marks them. No story is written for these parts until the record is accepted.

- Save store, `FieldWriter`, the collect step, and the master seed kept through a save: **Blocked until ADR-0003 is accepted** (ADR-0005 D6, D7, D9 stage 7). Boot stage 7's `WorldState` and `SaveFile`, and stage 10 (a)'s Save and load, rest on the same record.
- Boot stage 10 (b) the render bridge, (d) Figures and Combat presentation's render-bridge inputs (`view_kick`, `picture_view`, `mover_feet`), (e) the world's party-view node and figures: **Blocked until ADR-0002 and ADR-0014 are accepted** (ADR-0005 D9).

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/game-flow.md that this epic's milestone reaches is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
- The game launches headless and windowed to the Title mode through the real Boot, with a retained screenshot in `production/qa/evidence/`
- A WeakRef test proves a clean end after `teardown()` (ADR-0005 D10)
- An export build for at least one desktop platform starts to the title
