# Epic: Title screen

> **Layer**: Presentation (system 35's module; only the Title mode and its screen are in scope)
> **GDD**: design/gdd/game-flow.md (system 35 Title and system menus has no GDD (Not Started); the Title mode is defined by game-flow.md's mode table and transitions, the screen by interface-foundation.md's screen rules)
> **Architecture Module**: `src/ui/screens/title/`
> **Milestone**: 1 (Technical setup): "The game starts to a title"
> **Status**: Ready
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: 5 stories (4 Ready, 1 Blocked), written 2026-12-13

## Overview

This epic is the smallest piece that satisfies Milestone 1's first exit condition. Game flow's mode table defines Title: a base mode, Stopped with no world, the Menu input context, entered from Boot, Loading, Pause and Defeat, owned by system 35, "provisional until system 35 is designed" (game-flow.md). Boot leaves for Title when a Title mode exists; Title leaves for Loading when the player starts or loads a game; a failed Loading task returns to Title with a message.

In scope: the Title mode's row and owner, and one screen built from the kit (ADR-0011 Decision 6: a screen is a scene bound to one mode), with the entries the GDDs already name. An entry with nothing behind it yet (starting a game before Milestone 2's place exists, loading before Save and load) is shown unavailable, which Interface foundation's rules allow (unavailable keeps its place and focus). Quit works.

Out of scope: options, load and save slots, and the pause screen's other entries. Those are system 35's, written when its GDD is (roadmap rule 3: design is written just before it is built). The look of the title follows the art bible once it is signed off.

Risks: no GDD of its own, so the scope above is the whole of it; anything more waits for system 35's document. Knowledge risk HIGH through ADR-0011.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0011: The interface layer | One `CanvasLayer` at native resolution; the kit scales its own units; every piece a `KitPiece` taking no engine input; one focus; screens bound to one mode; `describe()` for tests and the screen reader | HIGH |
| ADR-0004: Frame order, modes and clocks | One `FrameLoop._process` runs the same phases every frame; Game flow alone writes the world, stage and interface clocks in F1; a mode change accepted in frame N applies in F0 of N+1; Loading runs tasks a bounded slice a frame | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| none | No registered requirement belongs to this module alone; see Requirements served below | not applicable |

**Requirements covered by Accepted ADRs**: 0 / 0

### Untraced Requirements

None.

## Blocked Parts

The manifest marks nothing in this module Blocked. Story 005 (Quit from the title) is Blocked on a missing route, not an ADR: ADR-0004 puts `quit_game()` on Game flow only and refuses a title choice of a mode Game flow does not own. Recommended ruling for the technical director: the App hands the title's owner a narrow adapter holding `quit_game` as a Callable.

## Stories

Build order to boot story 014's title: 001 (the Title row; then boot story 011), then 002 and 003 once interface-kit 001 to 011 and sound 001 to 007 are done, then boot story 014, then 004 (the look). Story 005 waits on a ruling (see Blocked Parts).

| # | Story | Type | Status | Milestone | ADR |
|---|-------|------|--------|-----------|-----|
| 001 | [The shipped mode table holds a Title row, so the real game leaves Boot for Title](story-001-title-mode-row.md) | Config/Data | Ready | 1 | ADR-0004, ADR-0007 |
| 002 | [The title screen is built once by its owner at stage 10 and drawn whenever Title is on top](story-002-title-screen-built-once-and-bound-to-title.md) | Integration | Ready | 1 | ADR-0011, ADR-0005, ADR-0004 |
| 003 | [The title's "new game" and "load" entries are Unavailable with a reason, and keep their place and focus](story-003-title-entries-unavailable-with-reasons.md) | Integration | Ready | 1 | ADR-0011, ADR-0007 |
| 004 | [The title looks like a thing lying on a table, as the art bible describes, at every supported shape](story-004-title-look-follows-the-art-bible.md) | UI | Ready | 1 | ADR-0011 |
| 005 | [Quit on the title ends the game through Game flow's closing](story-005-quit-from-the-title.md) | Integration | Blocked: BLOCKED: no accepted route from a system 35 screen to `GameFlow.quit_game()`. ADR-0004 Decision 9 accepts `ModeChoices.choose` only for modes Game flow owns, and `quit_game()` is on `GameFlow`, not on `ModeRequests` or `ModeChoices`. Needs a technical-director ruling recorded in ADR-0004's review record before implementing. | 1 | ADR-0004, ADR-0005, ADR-0011 |

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/game-flow.md that this epic's milestone reaches is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
- A retained screenshot of the title in `production/qa/evidence/`
