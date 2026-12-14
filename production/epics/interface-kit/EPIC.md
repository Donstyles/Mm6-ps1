# Epic: Interface foundation and the kit

> **Layer**: Foundation (system 29 is split: its rules are Foundation, its kit pieces are drawn in Presentation (architecture § 3.1))
> **GDD**: design/gdd/interface-foundation.md
> **Architecture Module**: `src/ui/kit/` (`KitPiece`, `Focus`, `Screens`, `Notices`, units and canvas, the one guarded `LineEdit`)
> **Milestone**: 1 (Technical setup): the kit, one focus, screens, notices and text, enough for the title and the start-up failure screen
> **Status**: Ready
> **Unblocked 2026-12-13**: ADR-0002 Accepted
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: 43 stories, written 2026-12-13; 21 Complete as of 2026-12-13 (rows synced to the story files by the lead)

## Overview

Interface foundation is the kit of parts and rules that the HUD and every screen are built from; ten systems build on it (GDD Overview). ADR-0011 makes the interface one `CanvasLayer` at the window's own resolution over the world picture. Nothing in the engine scales it: the kit multiplies its own unit sizes by `ui_scale` and rounds each edge to a pixel, so lettering is drawn native and borders stay even at every scale. Every piece is a `KitPiece`, a `@tool` `Control` that takes no engine input; the kit owns one focus, hit-tests the pointer itself, and lends the engine its focus only so a screen reader can follow it. Screens are scenes bound to one Game flow mode and shown from the kit's step in `f2_input`; every piece answers `describe()`, which tests and the screen reader both read.

For Milestone 1 the kit must carry the title screen, notices and the start-up failure screen: units and canvas, the sheet and edge frames, pieces and their states, one focus, screens and notices, prompts that name actions, text through `Text`, the kit's cues through Sound, and motion on the interface clock. The HUD's pieces are the HUD epic's.

Risks: Knowledge risk is HIGH: 4.5 recursive Control disable and AccessKit, 4.6 split focus, 4.7 `offset_transform_*` and new stretch defaults. The focus spike (`prototypes/ui-focus-spike/REPORT.md`) backs Decision 4. The world picture half was unblocked on 2026-12-13, when ADR-0002 was accepted.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0011: The interface layer | One `CanvasLayer` at native resolution; the kit scales its own units; every piece a `KitPiece` taking no engine input; one focus; screens bound to one mode; `describe()` for tests and the screen reader | HIGH |
| ADR-0004: Frame order, modes and clocks | One `FrameLoop._process` runs the same phases every frame; Game flow alone writes the world, stage and interface clocks in F1; a mode change accepted in frame N applies in F0 of N+1; Loading runs tasks a bounded slice a frame | HIGH |
| ADR-0009: Input | Our own action layer over raw events: one `_input` buffers, `read_input` first in `f2_input` stamps on the interface clock; contexts from Game flow; bindings are data | HIGH |
| ADR-0007: Data, configuration and text | Every knob is JSON under `assets/data/<slug>/`, read once at Boot by `DataCatalog` against schemas in code; typed sealed records; words from our own text tables behind `Text` | LOW |
| ADR-0012: Sound | One Node behind `SoundRequests`; every rule kept on our clocks; a fixed pool of voice buses with panners; the limiter on Sound's own out bus; tests use a recording `VoiceOutput` | MEDIUM |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-ui-001 | Two layers: the world picture (540 lines) and the interface at native resolution, each fitted its own way | ADR-0011 ✅, ADR-0002 ✅ |
| TR-ui-002 | Interface units; the canvas (`canvas_h` 360 to 480) | ADR-0011 ✅ |
| TR-ui-003 | Sheet frame and edge frame | ADR-0011 ✅ |
| TR-ui-004 | Supported screens | ADR-0011 ✅ |
| TR-ui-005 | Every piece from the kit; piece states; unavailable keeps place and focus; target size; plates, sheets, panels | ADR-0011 ✅ |
| TR-ui-006 | One focus over the engine's split focus; `navigate` and pointer move it; never lost; on the HUD the pointer gets brighter metal, never the hand | ADR-0011 ✅ |
| TR-ui-007 | Acting; nothing by pointer alone | ADR-0011 ✅ |
| TR-ui-008 | Layers, one screen one mode, open/close/swap, display stacking | ADR-0004, ADR-0011 ✅ |
| TR-ui-009 | Notices (safe choice, `notice_queue_max`, any-input, "just made" over a running world, two askers, no answer in the first frame); message line timed by formula 6, dropped on a base change | ADR-0004, ADR-0011 ✅ |
| TR-ui-010 | Prompts name actions; picture families by device; "not bound"; widest width kept; follow the device within `device_swap_time`; prompt row | ADR-0009, ADR-0011 ✅ |
| TR-ui-012 | Three voices; text size; fitting words; Latin letters left to right | ADR-0011 ✅ |
| TR-ui-013 | Fields, drafts, the letter board | ADR-0009, ADR-0011 ✅ |
| TR-ui-014 | The kit's cues asked of Sound, one press one cue, on the frame read | ADR-0011, ADR-0012 ✅ |
| TR-ui-015 | Motion on the interface clock; interface motion option off stops it | ADR-0004, ADR-0011 ✅ |
| TR-ui-016 | Every press answers in the frame it is read | ADR-0011, ADR-0012 ✅ |
| TR-ui-017 | The game's own pointer | ADR-0009, ADR-0011 ✅ |
| TR-ui-018 | Keeping the focused row in view | ADR-0011 ✅ |

**Requirements covered by Accepted ADRs**: 17 / 17 (TR-ui-001's world-picture part rests on ADR-0002, Accepted 2026-12-13)

### Untraced Requirements

None.

## Blocked Parts

No part of this epic is Blocked now (`docs/architecture/control-manifest.md`, Manifest Version 2026-12-13.2, Blocked Until Accepted).

- `WorldDisplay`, the world picture and chip placement through it: **Unblocked 2026-12-13: ADR-0002 Accepted** (ADR-0011 D1; manifest, Blocked Until Accepted). TR-ui-001's world-picture half rests on it; a story for it can now be written. The interface half is built now.

## Stories

Stories 001 to 011 are the minimum kit the title needs at Boot stage 10; build them first. AC-04's world picture (ADR-0002, Accepted 2026-12-13) can now be written; its story is not written yet. AC-42, AC-43 and AC-45 (TR-ui-011's words) are left to the data-and-text epic.

| # | Story | Type | Status | Milestone | ADR |
|---|-------|------|--------|-----------|-----|
| 001 | [`UiFormulas` gives ui_scale, the canvas, the two frames and an anchored piece's place at every supported shape](story-001-ui-formulas-scale-canvas-and-frames.md) | Logic | Complete | 1 (title path) | ADR-0011 |
| 002 | [Formula 5 picks the first text size, and formula 8 gives characters to a line](story-002-text-size-and-line-length-formulas.md) | Logic | Complete | 1 (title path) | ADR-0011 |
| 003 | [The kit's data files are checked at load, and a piece lettered in a pair rule 7 does not hold is refused](story-003-kit-look-rows-are-checked.md) | Logic | Complete | 1 (title path) | ADR-0011, ADR-0007, ADR-0015 |
| 004 | [The shipped kit data loads clean, with stand-in faces and materials marked as stand-ins](story-004-shipped-look-with-stand-in-faces-and-materials.md) | Config/Data | Complete | 1 (title path) | ADR-0011, ADR-0007 |
| 005 | [A `KitPiece` places itself from its unit rect, and neighbouring pieces share pixel edges at every scale](story-005-kit-piece-places-itself-in-units.md) | Logic | Complete | 1 (title path) | ADR-0011 |
| 006 | [The kit stands in its layers with its two steps, and the window never shrinks below 1280x720](story-006-kit-node-layers-and-steps-at-boot.md) | Integration | Complete | 1 (title path) | ADR-0011, ADR-0004, ADR-0005 |
| 007 | [Plates, labels and choices draw each of the five states by shape, seen on the kit sheet](story-007-plates-labels-and-choices-in-five-states.md) | UI | Complete | 1 (title path) | ADR-0011 |
| 008 | [The one focus moves by formula 4, wraps only on a fresh press, and steppers take left and right](story-008-one-focus-moves-by-formula-4.md) | Logic | Complete | 1 (title path) | ADR-0011, ADR-0009 |
| 009 | [A screen definition with a key too small, no focusable piece, or an unknown mode is refused at start-up](story-009-screen-definitions-are-checked.md) | Logic | Complete | 1 (title path) | ADR-0011, ADR-0004 |
| 010 | [A screen is drawn whole the frame its mode applies, with focus and live input, and is gone the frame after `back`](story-010-a-screen-shows-the-frame-after-its-mode.md) | Integration | Complete | 1 (title path) | ADR-0011, ADR-0004, ADR-0006 |
| 011 | [An Unavailable row keeps its place and focus, shows its reason, and `confirm` on it asks only for the refusal cue](story-011-unavailable-keeps-place-focus-and-reason.md) | Integration | Complete | 1 (title path) | ADR-0011, ADR-0012 |
| 012 | [The sheet frame is the right size on screen, with smooth lettering and sharp plate edges](story-012-sheet-frame-on-screen.md) | UI | Complete | 1 | ADR-0011 |
| 013 | [The three voices measure their sizes on screen at each text size, and plain lettering swaps the hand face](story-013-three-voices-measured-on-the-kit-sheet.md) | UI | Complete | 1 | ADR-0011 |
| 014 | [Longer words still fit their pieces, a one-line piece ends in an ellipsis, and a size change keeps the reader's place](story-014-words-fit-their-pieces.md) | UI | Complete | 1 | ADR-0011 |
| 015 | [Each of rule 41's ten moments asks Sound for exactly one interface cue, on the frame it is read](story-015-the-kits-cues-one-press-one-cue.md) | Integration | In Progress | 1 | ADR-0011, ADR-0012 |
| 016 | [A screen's arrival settles by formula 9, and no kit piece flashes more than three times a second](story-016-arrival-settles-by-formula-9.md) | Logic | Complete | 1 | ADR-0011, ADR-0004 |
| 017 | [Interface motion runs on the interface clock, and with motion off a screen is in place on its first frame](story-017-motion-on-the-interface-clock-and-motion-off.md) | UI | Complete | 1 | ADR-0011, ADR-0004 |
| 018 | [The pointer moves focus only past `pointer_wake`, a click acts on release over the same piece, and one act wins a frame](story-018-pointer-hover-and-click-on-release.md) | Integration | Complete | 1 | ADR-0011, ADR-0009 |
| 019 | [The game draws its own pointer, pixel for pixel with the mouse, and hides it when a controller is active](story-019-the-games-own-pointer.md) | Integration | Ready | 1 | ADR-0011, ADR-0009 |
| 020 | [When the focused piece goes, focus moves to the next, else the one before, else a "nothing here" row](story-020-focus-moves-on-when-its-piece-goes.md) | Logic | Complete | 1 | ADR-0011 |
| 021 | [A notice needs a safe choice and at most three, and the queue holds `notice_queue_max` in order](story-021-notices-are-checked-and-queued.md) | Logic | Complete | 1 | ADR-0011, ADR-0004 |
| 022 | [A notice opens on its safe choice, `back` gives the safe answer, and focus returns to where it was](story-022-notices-answered-and-focus-returns.md) | Integration | Ready | 1 | ADR-0011, ADR-0004 |
| 023 | [Game flow's notices are drawn and answered with `choose`, and a kit notice gives way to them without being lost](story-023-game-flow-notices-and-kit-notices-meet.md) | Integration | Ready | 1 | ADR-0011, ADR-0004 |
| 024 | [A notice over a running world shows only when it answers the player's own press of this frame or the last](story-024-a-notice-over-a-running-world-needs-a-press.md) | Integration | Ready | 2 (needs a running world) | ADR-0011, ADR-0004 |
| 025 | [A message shows for formula 6's time, at most `message_lines_max` at once, and a repeat restarts its time](story-025-message-line-times-and-lines.md) | Logic | Complete | 1 | ADR-0011 |
| 026 | [Messages wait under a sheet and come back after it, and a base mode change drops them all](story-026-messages-held-under-a-sheet-dropped-on-a-base-change.md) | Integration | Complete | 1 | ADR-0011, ADR-0004 |
| 027 | [A prompt names an action and shows the active device's button within `device_swap_time`, without moving anything](story-027-prompts-name-actions-and-follow-the-device.md) | Integration | Ready | 1 | ADR-0011, ADR-0009 |
| 028 | [An unbound action shows the "not bound" mark, the prompt row keeps its places, and running text carries button pictures](story-028-not-bound-mark-and-prompt-row.md) | UI | Ready | 1 | ADR-0011 |
| 029 | [Swapping one sheet for another is one change: the world never runs between them](story-029-swap-is-one-change.md) | Integration | Ready | 1 | ADR-0011, ADR-0004 |
| 030 | [With a panel over a panel, the one brass hand is on the upper panel and the lower one rests](story-030-one-hand-on-the-upper-panel.md) | UI | Ready | 1 | ADR-0011 |
| 031 | [A panel leaves the held world untouched at `held_world_dim` 0, and darkens it only for its first frame otherwise](story-031-held-world-dim.md) | Visual/Feel | Ready | 2 (needs a held world on screen) | ADR-0011 |
| 032 | [The focused row is kept in view by formula 7](story-032-rows-scroll-into-view.md) | Logic | Ready | 1 | ADR-0011 |
| 033 | [Tabs cycle pages, the wheel moves `wheel_rows`, and a held `scroll` moves `scroll_rate` rows a second](story-033-tabs-wheel-and-held-scroll.md) | Integration | Ready | 1 | ADR-0011, ADR-0009 |
| 034 | [A resize lays out again in the same frame, keeping focus, page and row, and the kit knows a display below comfort](story-034-resize-keeps-focus-and-below-comfort.md) | Integration | Ready | 1 | ADR-0011 |
| 035 | [Over a running world no piece spans the edge frame, and no target is under 16 units, checked from `describe()`](story-035-nothing-bands-over-a-running-world.md) | Logic | Ready | 1 | ADR-0011 |
| 036 | [The kit's ban checks find each forbidden line planted in `src/ui/`](story-036-kit-ban-checks.md) | Logic | Ready | 1 | ADR-0011 |
| 037 | [A screen reader follows the kit's one focus, and every piece tells it its role, name and state](story-037-the-reader-follows-the-one-focus.md) | Integration | Ready | 1 | ADR-0011 |
| 038 | [A piece dragged in the editor stays where it was put, and the scene saves its place in units](story-038-a-piece-dragged-in-the-editor-keeps-its-place.md) | UI | Ready | 1 | ADR-0011 |
| 039 | [Every press shows its answer within three frames, and a screen opened by a key within six](story-039-every-press-answers-within-three-frames.md) | Integration | Ready | 1 | ADR-0011, ADR-0004 |
| 040 | [The guarded field keeps a valid draft on `confirm`, drops it on `back`, and refuses what cannot be kept](story-040-the-field-keeps-or-drops-a-draft.md) | Integration | Ready | with the first screen that names a hero (no earlier than 2) | ADR-0011, ADR-0009 |
| 041 | [A base mode change drops the screen, its notice and its draft in one frame, and ends typing once](story-041-closing-or-covering-ends-typing.md) | Integration | Ready | with the first screen that names a hero (no earlier than 2) | ADR-0011, ADR-0004 |
| 042 | [With a controller, the letter board types into the draft, and the keyboard takes over without losing it](story-042-the-letter-board.md) | Integration | Ready | with the first screen that names a hero (no earlier than 2) | ADR-0011, ADR-0009 |
| 043 | [Every act on the kit sheet can be done with keys alone and with a controller alone, and a drag starts only past `drag_start`](story-043-nothing-by-pointer-alone.md) | Integration | Ready | 1 (the kit sheet); the menu proof re-runs it with Hero menus | ADR-0011, ADR-0009 |
| 044 | [The launch Loading shows a Loading sheet: the kit's ground over the whole window, one lettered line, and the working mark turning at the sheet frame's lower right](story-044-the-loading-screen.md) | UI | Done | 2 | ADR-0011, ADR-0004, ADR-0005 |
| 045 | [The title's ground fills the window at any aspect, at launch and after a resize, because a shown sheet's root is laid out over the whole canvas on every relayout](story-045-the-title-ground-fills-the-window-at-any-aspect.md) | UI | Done | 1 | ADR-0011 |
| 046 | [The Loading line reads on a vellum slip and shows no hand: a status line drawn as Rest with focus, silent on confirm](story-046-the-loading-line-reads-on-a-vellum-slip-and-shows-no-hand.md) | UI | Ready | 2 | ADR-0011 |

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/interface-foundation.md that this epic's milestone reaches is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
- Every screen touched has a retained screenshot in `production/qa/evidence/`
