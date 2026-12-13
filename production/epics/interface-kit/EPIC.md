# Epic: Interface foundation and the kit

> **Layer**: Foundation (system 29 is split: its rules are Foundation, its kit pieces are drawn in Presentation (architecture § 3.1))
> **GDD**: design/gdd/interface-foundation.md
> **Architecture Module**: `src/ui/kit/` (`KitPiece`, `Focus`, `Screens`, `Notices`, units and canvas, the one guarded `LineEdit`)
> **Milestone**: 1 (Technical setup): the kit, one focus, screens, notices and text, enough for the title and the start-up failure screen
> **Status**: Ready (parts Blocked: ADR-0002)
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: Not yet created: run `/create-stories interface-kit`

## Overview

Interface foundation is the kit of parts and rules that the HUD and every screen are built from; ten systems build on it (GDD Overview). ADR-0011 makes the interface one `CanvasLayer` at the window's own resolution over the world picture. Nothing in the engine scales it: the kit multiplies its own unit sizes by `ui_scale` and rounds each edge to a pixel, so lettering is drawn native and borders stay even at every scale. Every piece is a `KitPiece`, a `@tool` `Control` that takes no engine input; the kit owns one focus, hit-tests the pointer itself, and lends the engine its focus only so a screen reader can follow it. Screens are scenes bound to one Game flow mode and shown from the kit's step in `f2_input`; every piece answers `describe()`, which tests and the screen reader both read.

For Milestone 1 the kit must carry the title screen, notices and the start-up failure screen: units and canvas, the sheet and edge frames, pieces and their states, one focus, screens and notices, prompts that name actions, text through `Text`, the kit's cues through Sound, and motion on the interface clock. The HUD's pieces are the HUD epic's.

Risks: Knowledge risk is HIGH: 4.5 recursive Control disable and AccessKit, 4.6 split focus, 4.7 `offset_transform_*` and new stretch defaults. The focus spike (`prototypes/ui-focus-spike/REPORT.md`) backs Decision 4. The world picture half waits on ADR-0002.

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
| TR-ui-001 | Two layers: the world picture (540 lines) and the interface at native resolution, each fitted its own way | ADR-0011 ✅; part rests on ADR-0002 (Proposed): Blocked |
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

**Requirements covered by Accepted ADRs**: 17 / 17 (1 of them with a part resting on a Proposed record, listed under Blocked parts)

### Untraced Requirements

None.

## Blocked Parts

Marked as `docs/architecture/control-manifest.md` (Manifest Version 2026-12-13) marks them. No story is written for these parts until the record is accepted.

- `WorldDisplay`, the world picture and chip placement through it: **Blocked until ADR-0002 is accepted** (ADR-0011 D1). TR-ui-001's world-picture half rests on it; the interface half is built now.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/interface-foundation.md that this epic's milestone reaches is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
- Every screen touched has a retained screenshot in `production/qa/evidence/`
