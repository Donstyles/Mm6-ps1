# Epic: Title screen

> **Layer**: Presentation (system 35's module; only the Title mode and its screen are in scope)
> **GDD**: design/gdd/game-flow.md (system 35 Title and system menus has no GDD (Not Started); the Title mode is defined by game-flow.md's mode table and transitions, the screen by interface-foundation.md's screen rules)
> **Architecture Module**: `src/ui/screens/title/`
> **Milestone**: 1 (Technical setup): "The game starts to a title"
> **Status**: Ready
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: Not yet created: run `/create-stories title-screen`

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

None. The manifest marks nothing in this module Blocked.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/game-flow.md that this epic's milestone reaches is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
- A retained screenshot of the title in `production/qa/evidence/`
