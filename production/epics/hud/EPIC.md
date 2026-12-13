# Epic: HUD

> **Layer**: Presentation
> **GDD**: design/gdd/hud.md
> **Architecture Module**: `src/ui/hud/` (`Hud extends KitPiece`, under the kit's OverWorld)
> **Milestone**: 2 (The walk) for the HUD's frame, plates and say line; 3 (The fight) for actions, marks, the read and the fight's pieces
> **Status**: Ready
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: Not yet created: run `/create-stories hud`

## Overview

The HUD is everything drawn over the world while the party explores and fights: the four heroes' plates at the foot of the picture, the few lines the game says without stopping, the name and word of the creature looked at, and the place the map will hang. It is built only from the kit and keeps no figure of its own: every level, shape and word is read from its owner at the moment it is shown (GDD Overview).

ADR-0011 Decision 7 makes it a tree of kit pieces that records announcements and draws in `f6_present`, after every announcement of the frame, so a change shows in the frame it is announced. It holds owners only through read-only views; it has no `Kit` and no `ModeRequests`. Every piece answers `describe(out)`, which is how its tests ask what was drawn. It reads `PartyViewSource` for the aim mark only while at the eyes (ruling 18).

Milestone 2's frame needs the plates, the say line and the layout over the edge frame; the fight's pieces follow the play modules in Milestone 3.

Risks: Knowledge risk HIGH through the kit. It is drawn over the world picture, unblocked 2026-12-13 when ADR-0002 was accepted but not built yet (period-rendering epic), so its screenshots before that picture exists are over a stand-in.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0011: The interface layer | One `CanvasLayer` at native resolution; the kit scales its own units; every piece a `KitPiece` taking no engine input; one focus; screens bound to one mode; `describe()` for tests and the screen reader | HIGH |
| ADR-0004: Frame order, modes and clocks | One `FrameLoop._process` runs the same phases every frame; Game flow alone writes the world, stage and interface clocks in F1; a mode change accepted in frame N applies in F0 of N+1; Loading runs tasks a bounded slice a frame | HIGH |
| ADR-0006: Event architecture | Typed past-tense signals on the narrowest base, no bus; only App connects, in one wiring order; a handler records or defers to the one `Deferrer`, drained after each phase | HIGH |
| ADR-0005: State and dependency injection | No autoloads or lookup; App builds every service in Boot stages into one `Services` record; narrow `@abstract` bases; capabilities are handed out; named chance streams; `teardown()` after the last frame | HIGH |
| ADR-0012: Sound | One Node behind `SoundRequests`; every rule kept on our clocks; a fixed pool of voice buses with panners; the limiter on Sound's own out bus; tests use a recording `VoiceOutput` | MEDIUM |
| ADR-0013: Performance budgets and the reference machine | A 2019 integrated-graphics laptop class at 60 fps and 540 lines; per-system times are proposals until the benchmark runs, counts block now; `FrameTimer` is the one machine clock | HIGH |
| ADR-0015: Settings and the options file | Options and bindings in two `user://` files, each versioned with migrations; owners' option rows as data; a lenient reader; App's `OptionsHandout` hands typed options to each owner | MEDIUM |
| ADR-0017: The party view | Movement owns the view's values (eye, shown and drawn poses, `ViewLease`); the render bridge alone writes the one `Camera3D`, once a frame in `f6_present` | HIGH |
| ADR-0018: The play modules' contracts | The five play modules see each other only through narrow bases written whole; `HarmReceivers` for heroes and creatures; rules as pure static functions over records, one state store per module, the module class as glue | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-hud-001 | One layer, kit pieces only | ADR-0011 ✅ |
| TR-hud-002 | Keeps no figure of its own; reads owners at draw time; never shows what rule 35 forbids | ADR-0005, ADR-0011 ✅ |
| TR-hud-003 | A change shows in the frame it is announced: the HUD draws after all announcements | ADR-0004, ADR-0006 ✅ |
| TR-hud-004 | Pieces anchored to the edge frame; clear middle; rule 7's table of what shows in which mode | ADR-0011 ✅ |
| TR-hud-005 | Four plates in slot order, never moved | ADR-0011 ✅ |
| TR-hud-006 | Portraits | ADR-0011 ✅ |
| TR-hud-007 | Idle faces; generators seeded by slot | ADR-0005 ✅ |
| TR-hud-008 | Tubes in whole pixels, tide mark, band | ADR-0011 ✅ |
| TR-hud-009 | A blow, a stagger, Down and raised shown from announcements, with short timers on the interface clock | ADR-0004, ADR-0006, ADR-0011 ✅ |
| TR-hud-010 | Action shape; exact fill; stepped clocks; barred | ADR-0004, ADR-0011 ✅ |
| TR-hud-011 | The yoke, glyphs, shield sign, pick keys | ADR-0011 ✅ |
| TR-hud-012 | Condition marks, at most `marks_shown`, appearing in the frame Conditions announces | ADR-0006, ADR-0011 ✅ |
| TR-hud-013 | Say line, messages | ADR-0011 ✅ |
| TR-hud-014 | The read from Roster's announcements; fitting words; the aim mark when a press in the up hero's slot would not be refused now, and never while the view is lent or returning | ADR-0011, ADR-0017, ADR-0018 ✅ |
| TR-hud-015 | Map corner (slot), corner keys | ADR-0011 ✅ |
| TR-hud-016 | A new piece must ask; lasting pieces cover at most `lasting_cover_max` 15% (formula 9) | ADR-0011 ✅ |
| TR-hud-017 | HUD's own timers on the interface clock; dropped when put away | ADR-0004 ✅ |
| TR-hud-018 | Interface sounds through the kit; the up tick at the new slot's pitch, at most one a frame | ADR-0011, ADR-0012 ✅ |
| TR-hud-019 | Names for pieces, so a test can ask what was drawn | ADR-0011 ✅ |
| TR-hud-020 | At most 0.5 ms a frame (proposal) | ADR-0013 ✅ |
| TR-hud-021 | Saved: nothing beyond options | ADR-0005, ADR-0015 ✅ |
| TR-hud-022 | Nothing worked out twice in a frame; an unchanged plate is not drawn again | ADR-0011 ✅ |
| TR-hud-023 | A mode's owner may ask for the four plates in a staged mode (stand-in Defeat's Watching), without the HUD naming the mode | ADR-0004, ADR-0011 ✅ |

**Requirements covered by Accepted ADRs**: 23 / 23

### Untraced Requirements

None.

## Blocked Parts

None. The manifest marks nothing in this module Blocked.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/hud.md that this epic's milestone reaches is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
- Every HUD screen state touched has a retained screenshot in `production/qa/evidence/`
