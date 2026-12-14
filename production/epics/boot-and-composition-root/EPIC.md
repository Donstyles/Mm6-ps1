# Epic: Boot, state and the composition root

> **Layer**: Foundation (Platform; `src/app/` is the composition root, exempt from the layer rule (architecture § 3.1))
> **GDD**: design/gdd/game-flow.md
> **Architecture Module**: `src/app/` (`app.tscn`, `app.gd`, `boot_stages.gd`, `services.gd`, the `AppExit` adapter, `close_if_asked`, the start-up failure screen), `src/core/log/`, `src/core/chance/`, `tests/support/` fakes and factories
> **Milestone**: 1 (Technical setup): the game starts to a title through the real Boot, and a build comes out
> **Status**: Ready (parts Blocked: ADR-0003, ADR-0014)
> **Unblocked 2026-12-13**: ADR-0002 Accepted (its parts lifted; ADR-0003 and ADR-0014 are still Proposed)
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: 23 stories (see Stories below)

## Overview

This epic makes the game start. `App` is the only node of `app.tscn`, the main scene; its `_ready()` runs the Boot stages into one typed `Services` record, building each service once and handing it on. Nothing in the game is an autoload or found by name (ADR-0005 Decision 1). A `RefCounted` takes its dependencies in `_init`, a Node in `setup()` before `add_child`; two modules that need each other are joined once by `bind_*`. `Log` is injected and a fault logged in a test fails it; chance comes from named streams seeded from one master seed by a stable hash. Every module with links has `teardown()`, run by App in reverse order after the last frame when the window is closed.

ADR-0005 chose this over autoloads because the parse check fails on autoload identifiers, because every module must run in a unit test with fakes, and because a whole-game test must be able to pre-fill the narrow fields of the `Services` record. ADR-0007 Decision 8 adds the stop at start: a refused required data file stops Boot after stage 3, and App shows its own failure screen with Try again and Quit (TR-flow-020).

For Milestone 1, Boot runs the stages that need no Proposed record: stage 1 (log, `AppExit`, clocks, chance streams, the physics behaviour check), 2 (data, then the `Deferrer`, moved from stage 1 on 2026-12-13 because its cap is data), 3 (text), 4 (Settings), 5 (Game flow), 6 (Input), the Sound and kit parts of stage 10, 11 (wiring), 12 (`FrameLoop.setup`) and 13 (`GameFlow.start`), ending on the Title mode. The play stages (8, 9) fill in as their epics land. The stages resting on ADR-0003 and ADR-0014 are left out, by name, until those records are accepted. The parts resting on ADR-0002 (stage 9's `WorldDisplay`, `WorldViewport` and `instance_slots`, stage 10 (b) the render bridge, Combat presentation's `view_kick` and `picture_view` at (d), and the party view node at (e)) were unblocked on 2026-12-13, when ADR-0002 was accepted; stories for them can now be written.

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
| TR-boot-001 to TR-boot-016 | This Platform module's own requirements, registered 2026-12-13, one per story (see each story) | ADR-0004, ADR-0005, ADR-0006, ADR-0007, ADR-0010, ADR-0013, ADR-0015 ✅ |

**Requirements covered by Accepted ADRs**: 17 / 17

### Untraced Requirements

None.

### Requirements served (stories live in the owning epic)

These cite ADR-0005, which this module implements; each is listed once, in its own system's epic, and its story there depends on this epic's.

TR-flow-008, TR-hud-002, TR-hud-007, TR-hud-021, TR-movement-004, TR-movement-015, TR-movement-016, TR-behaviour-001, TR-behaviour-003, TR-behaviour-006, TR-behaviour-017, TR-roster-002, TR-roster-010, TR-roster-014, TR-party-001, TR-party-005, TR-party-013, TR-party-015, TR-actions-010, TR-actions-018, TR-hits-009, TR-hits-010, TR-hits-011, TR-hits-015, TR-hits-018, TR-hits-022, TR-conditions-003, TR-conditions-006, TR-conditions-010, TR-conditions-015, TR-feedback-022, TR-sound-010

## Blocked Parts

Marked as `docs/architecture/control-manifest.md` (Manifest Version 2026-12-13) marks them. No story is written for these parts until the record is accepted.

- Save store, `FieldWriter`, the collect step, and the master seed kept through a save: **Blocked until ADR-0003 is accepted** (ADR-0005 D6, D7, D9 stage 7). Boot stage 7's `WorldState` and `SaveFile`, and stage 10 (a)'s Save and load, rest on the same record. **Unblocked 2026-12-14: ADR-0003 Accepted** (control manifest 2026-12-14.2). Story 006b adds the bases `CollectStep`, `SaveWriter` and `PlaceTasks` with their fakes; stage 7's `WorldState` is world-state story 011; stage 10 (a)'s Save and load is save-and-load story 001; `SaveFile` waits for system 27's GDD.
- Boot stage 10 (d) Figures and its `mover_feet`, (e) the world's figures node: **Blocked until ADR-0014 is accepted** (ADR-0005 D9).
- Boot stage 10 (b) the render bridge, Combat presentation's `view_kick` and `picture_view` at (d), and the party view node at (e): **Unblocked 2026-12-13: ADR-0002 Accepted** (ADR-0005 D9; manifest 2026-12-13.2, Blocked Until Accepted). Stories for them can now be written.

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | [Log records each level in order and counts faults](story-001-log-records-levels-and-counts-faults.md) | Logic | In Review | ADR-0005 |
| 002 | [StableHash gives the published FNV-1a 64 values](story-002-stable-hash-gives-published-values.md) | Logic | In Review | ADR-0005 |
| 003 | [SeededChance draws stay in range and master seeds are built from two words](story-003-seeded-chance-draws-stay-in-range.md) | Logic | In Review | ADR-0005 |
| 004 | [ChanceStreams cache by name, reseed in place and refuse bad seeds](story-004-chance-streams-cache-and-reseed.md) | Logic | In Review | ADR-0005 |
| 005 | [A stream's draws are not disturbed by another stream's draws](story-005-streams-do-not-disturb-each-other.md) | Logic | In Review | ADR-0005 |
| 006 | [Every narrow base is abstract, stateless and takes no _init parameters](story-006-narrow-bases-are-abstract-and-stateless.md) | Logic | In Review | ADR-0005 |
| 006b | [The save and place bases `CollectStep`, `SaveWriter` and `PlaceTasks` are abstract and stateless, with their fakes](story-006b-store-and-place-bases-and-fakes.md) | Logic | Complete | ADR-0005, ADR-0003 |
| 007 | [The ban check finds every planted line and passes a clean tree](story-007-ban-check-finds-planted-lines.md) | Integration | In Review | ADR-0005 |
| 008 | [App is the only node of the main scene and keeps a pre-filled field](story-008-app-main-scene-keeps-prefilled-fields.md) | Integration | In Review | ADR-0005 |
| 009 | [Boot stage 1 builds the log, the exit adapter, the clocks and the chance streams](story-009-boot-stage-1-builds-the-core.md) | Integration | In Review | ADR-0005, ADR-0004 |
| 010 | [Boot stages 2 to 6 build data, the Deferrer, text, settings, Game flow and input in order](story-010-boot-stages-2-to-6-in-order.md) | Integration | Complete | ADR-0005, ADR-0007, ADR-0015, ADR-0004, ADR-0009 |
| 011 | [Boot ends with the wiring, the frame loop and the launch, and Boot is left for Title](story-011-boot-ends-on-title.md) | Integration | Complete | ADR-0005, ADR-0004, ADR-0006 |
| 012 | [Closing tears down every module in reverse in the last frame, then quits](story-012-closing-tears-down-in-the-last-frame.md) | Integration | In Review | ADR-0005, ADR-0004 |
| 013 | [A closed game leaves nothing behind](story-013-clean-end-after-teardown.md) | Integration | In Review | ADR-0005 |
| 014 | [Stage 10 builds Sound, the kit and the options handout, and the windowed game shows the title](story-014-stage-10-sound-and-kit-show-the-title.md) | UI | In Progress | ADR-0005, ADR-0011, ADR-0012, ADR-0015 |
| 015 | [A refused required data file stops Boot on the start-up failure screen](story-015-start-up-failure-screen.md) | UI | Complete | ADR-0007, ADR-0005, ADR-0004 |
| 016 | [Try again on the failure screen reruns Boot cleanly, and Quit closes the game](story-016-failure-screen-try-again-and-quit.md) | Integration | Complete | ADR-0007, ADR-0005 |
| 016b | [The window's close button quits from the start-up failure screen, and a physics difference has its own words](story-016b-failure-screen-close-and-physics-text.md) | Integration | Ready | ADR-0007, ADR-0005 |
| 017 | [The physics behaviour check passes on the pinned engine, frees every RID, and stops Boot on a difference](story-017-physics-behaviour-check.md) | Integration | Complete | ADR-0010, ADR-0005, ADR-0007 |
| 018 | [The whole-game Boot test reaches Title headless with every Milestone 1 service built](story-018-whole-game-boot-test.md) | Integration | Done | ADR-0005, ADR-0004 |
| 019 | [An exported Linux build starts to the title](story-019-export-build-starts-to-title.md) | Integration | Ready | ADR-0007, ADR-0013 |
| 020 | [App builds the world display at stage 9 and the render bridge at stage 10 (b), hands the bridge the party view keeper as `PartyViewSource`, and runs its `present` last in `f6_present`](story-020-app-builds-world-display-and-render-bridge.md) | Integration | Complete | ADR-0005, ADR-0004, ADR-0002, ADR-0017, ADR-0011 |
| 021 | [The whole-game Boot test checks Save and load's writers: every module that registered a collected kind has its writer in Save and load's array, in the fixed order, and nothing else is there](story-021-whole-game-boot-checks-the-save-writers-in-order.md) | Integration | Ready | ADR-0005, ADR-0003 |

Build order is the numbering. Choices made under the owner's standing leave ("You decide. Strong foundation.") by `/create-stories` on 2026-12-13:

- **Granularity.** `story_granularity: fine` (one criterion a story), so the suggested eight-story split became nineteen. Each criterion is an ADR Validation item or a Definition of Done line, since `design/gdd/game-flow.md` states criteria only for Game flow itself.
- **Partial dependencies read as the records state them.** ADR-0005 (and ADR-0010, ADR-0011, ADR-0013, ADR-0015) name a Proposed record in Depends On only for one part ("the part resting on it stays blocked until it is accepted"). Stories that build none of that part are Ready; each says so in its ADR status check. `adr-status.sh` lists those dependencies without the scope, so `/story-readiness` may flag them: the record's own wording is the answer.
- **No Blocked stories are written.** The Blocked Parts above get none until their records are accepted, as this epic and the control manifest say.
- **Added to scope.** `tools/ci/spine_check.sh` and its CI step (story 007): ADR-0005's Migration Plan puts it in the first stories and no other epic owns it. The physics behaviour check (story 017) is App's per architecture § 4.1.
- **Requirement IDs.** TR-flow-020 (stories 015, 016); story 012 serves TR-flow-012; the other sixteen carry TR-boot-001 to TR-boot-016, registered 2026-12-13 by the technical director. A criterion for rule 18's start-up case is owed in `design/gdd/game-flow.md` (the game-designer's, with the owner's approval).
- **QL-STORY-READY: NOT ASSESSED.** The qa-lead agent could not be reached from the session that wrote the stories; each story's QA Test Cases point to `/qa-plan`.
- **Open questions inside stories, ruled 2026-12-13 by the technical director** (dated lines in the ADRs' review records; each story carries its ruling): the `Deferrer` is built at the end of stage 2 from its data cap (009, 010); Boot tests run with a throwaway `user://` from `tests/run.sh`, no new pre-fillable fields (010); a real `quit()` is observed in a child engine process (012, 013); Milestone stand-ins in `src/app/stand_ins/` and `Callable()` handout slots, listed in `BootStages.NOT_YET_BUILT`, never in a `Services` field (014); Validation 13 in a staged form whose null lists only shrink (018); the export templates are installed (019).

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/game-flow.md that this epic's milestone reaches is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
- The game launches headless and windowed to the Title mode through the real Boot, with a retained screenshot in `production/qa/evidence/`
- A WeakRef test proves a clean end after `teardown()` (ADR-0005 D10)
- An export build for at least one desktop platform starts to the title
