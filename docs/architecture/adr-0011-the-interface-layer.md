# ADR-0011: The interface layer

## Status

Accepted

> Accepted on 2026-12-13 by the owner's own word, set by the coordinating agent (the
> template's rule). Asked whether to mark thirteen records accepted (ADR-0004 to ADR-0013,
> ADR-0015, ADR-0017 and ADR-0018, holding back ADR-0014 while a new way of making creatures
> is tried), the owner answered "Yes". The reviews are in this record's Review record.

## Date

2026-12-13

## Last Verified

2026-12-13, Godot 4.7.2 stable (Linux). Measured by the scale spike (`prototypes/ui-scale-spike/`),
the focus spike (`prototypes/ui-focus-spike/`) and probes P1 to P8 of this record, kept under
`prototypes/adr-probes/adr-0011/`, run under `timeout 120`, headless unless marked Xvfb (OpenGL 3):

| Probe | What it showed |
|---|---|
| P1 `a_setup.gd` | A root's `setup` reaches `@tool` `Control` pieces by `%Unique` and path before `add_child`. A zero `_get_minimum_size()` keeps any size; a `Label` refuses a size below its text. Two `queue_redraw()` give one `_draw` |
| P2 `b_text.gd` | `TextLine` ellipsis; `add_object` inline; `TextParagraph` breaks an over-long word only with `BREAK_ADAPTIVE` |
| P3 `c_draw.gd` (Xvfb) | Grain tiled at half size with mipmaps; `offset_transform_position` moves the drawing, not `position` |
| P4 `--editor` | The headless editor runs `@tool` pieces' editor path at the preview scale (pixels not seen) |
| P5 `e_field.gd` | A `LineEdit` after `edit()` holds focus and types (accents, Backspace, Shift+Home); with Enter, Escape, Tab, Down handled earlier it never submits |
| P6 `f_sig.gd` | An override with other parameters is a parse error, hence `setup_piece` |
| P7 `g_field2.gd` | Decision 9's key list taken: the field kept editing, never submitted, and did Home, Delete, End, Left, Backspace itself; an untaken Tab took focus off it. `delete_text` at the caret and over a selection. After `cancel_ime`, `unedit`, `release_focus`, a key reached nothing. `offset_transform_enabled` defaults to false |
| P8 `h_drag.gd`, `drag.tscn` | Editor drag: pixels to `place_u` (quarter units) and back, no piece moved at 9,900 positions at scale 3 (none at 2, 2.5, 4); `lay_out` derives nothing. Under the headless editor a moved piece's `place_u` changed, `NOTIFICATION_EDITOR_PRE_SAVE` came once, the saved `.tscn` held it |

Engine names checked in the 4.7.2 doctool XML. Not verified: a graphics card, a window manager, OS
display scaling, a reader's speech, Windows UI Automation, the editor's pixels, the game's faces.

## Decision Makers

The coordinating agent and the author of this record (an agent). The owner has delegated design and
technical decisions to the agents and may overrule any of them. Reviews: see Review record.

## Summary

The interface is one `CanvasLayer` at the window's own resolution over ADR-0002's world picture.
Nothing in the engine scales it: the kit multiplies its own unit sizes by `ui_scale` and rounds each
edge to a pixel, so lettering is drawn native and borders stay even at every scale. Every piece is a
`KitPiece`, a `@tool` `Control` subclass that takes no engine input; the kit owns one focus, hit-tests
the pointer itself, and lends the engine its focus only so a screen reader can follow it. Screens are
scenes the owner can open in the editor; each is bound to one mode of ADR-0004 and shown from the
kit's step in `f2_input`. The HUD is a tree of kit pieces that records announcements and draws in
`f6_present`, and every piece answers `describe()`, which the tests and the screen reader both read.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | UI (with text and input at its edges) |
| **Knowledge Risk** | HIGH: 4.5 AccessKit, 4.6 split focus, 4.7 `offset_transform_*` and new stretch defaults |
| **References Consulted** | `VERSION.md`, `breaking-changes.md`, `deprecated-apis.md`, `current-best-practices.md`, `modules/ui.md`, `modules/input.md`; the doctool XML |
| **Post-Cutoff APIs Used** | `FOCUS_ACCESSIBILITY`, `grab_focus(hide_focus)`, `NOTIFICATION_ACCESSIBILITY_UPDATE`, `AccessibilityServer.update_set_*`, `SceneTree.is_accessibility_enabled()` (focus spike); `Control.offset_transform_*` (P3, P7); `LineEdit.cancel_ime` (P7) |
| **Verification Required** | A real reader on Windows and Linux; a graphics card, OS scaling, a small display; a mouse drag in the editor; dead keys, paste, Enter or Escape during a composition |

Avoided: root stretch and `content_scale_factor` (soft text, scale spike); `oversampling_override`;
MSDF fonts; `Container`s and `Theme` for pieces; `Tween`; `gui_disable_input` (stops `_input`);
erasing `ui_*` actions (breaks the `LineEdit`). Pinned in `project.godot` with a comment citing this
record: `display/window/stretch/mode="disabled"`, `gui/common/show_focus_state_on_pointer_event=0`;
accessibility support left at Auto.

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0002 (Proposed: the part resting on it stays blocked until it is accepted), ADR-0004, ADR-0005, ADR-0006, ADR-0007, ADR-0009 (Accepted 2026-12-13) |
| **Enables** | The kit's, the HUD's and Combat presentation's first stories; every screen of systems 19 and 32 to 35; ADR-0015 (stores the kit's options and the HUD's `aim_mark`), ADR-0018 (`HeroPicks`) and ADR-0016 (faces and languages, Decision 9) |
| **Blocks** | Every story that draws on the interface. First: `UiFormulas` and `UiUnits`, `KitPiece`, `Focus`, the combat room's pause panel |
| **Ordering Note** | ADR-0005: `setup`, `setup_<base>`, capabilities, `teardown`. ADR-0007: `Text`, schemas, the failure screen. ADR-0002 Decision 8: the world picture. Cited by name only: ADR-0017's `PartyViewSource` and `PictureView`, ADR-0018's `HeroHandsView` queries, ADR-0015's `OptionsHandout` (which depends on this record) |

## Context

### Problem Statement

Every screen and the HUD are built from one kit (Interface rule 6). It must draw smooth lettering and
painted made things over a 540-line world picture at a scale that is rarely whole; keep one focus for
keys, controller and pointer over an engine that splits them; let a screen reader follow it; and be
tested headless. The owner: "The fixed view port is not modern. We will do the 4 hero portraits with
health bars on the bottom. Map most likely in the top right. Some nice trims and buttons. No full
opaque bands", and of the first mock-up: "i dont like the UI. its not beaitiful and diagetic. doesnt
fit the game world. font too pixelated. not the style i was going for." The look is the art bible's
(Section 7); the kit must carry it, and the owner must see a screen in the editor.

### Current State

No interface code exists. Two spikes answered architecture § 19 rows 11, 12 and 19.

### Constraints

- `ui_scale = min(w / 640, h / 360)`, not rounded (formula 1): 2.0 at 1280x720, 2.133 at 1366x768,
  6.0 at 3840x2160.
- Only Input reads events (ADR-0009 Decision 2); only App connects; handlers record or defer;
  presentation only reads (ADR-0006). One `_process` (ADR-0004). Set up before `add_child` (ADR-0005).

### Requirements

The rows of GDD Requirements Addressed, the HUD's 0.5 ms (rule 41), every press answered in its
frame (rule 44).

## Decision

### Decision 1: the tree, the layers and which mode shows which

```
App
 +- InputReader                          (ADR-0009: first, handles events)
 +- WorldDisplay (CanvasLayer 0)         ADR-0002 Decision 8: the world SubViewport, sized by code,
 |                                       drawn by a TextureRect, linear filter
 +- InterfaceLayer (CanvasLayer 10, scale 1, at window pixels)
 |   +- Kit (KitPiece, the whole window)
 |   |   +- OverWorld (Control)          rule 18 layer 1
 |   |   |   +- Marks                    Combat presentation's harm chips and edge marks
 |   |   |   +- Hud                      Decision 7
 |   |   +- Screens (Control)            layer 2: the open screens, bottom first
 |   |   +- Notices (Control)            layer 3: the one notice showing
 |   +- Pointer (KitPointer, Node2D)     layer 4: drawn last (Decision 5)
 +- FailureLayer (CanvasLayer 100)       ADR-0007 Decision 8: App's start-up failure screen
```

Draw order is tree order: rule 18's four layers are one canvas at one scale.

| Top of Game flow's stack | OverWorld | Screens | Notices |
|---|---|---|---|
| A base mode with no screen (Exploring, Watching) | HUD by its rule 7 | none | none |
| A base mode whose screen is a sheet (Title, Loading) | hidden | that sheet | none |
| A panel over a base mode | HUD rule 7 rows 4, 5 | the panel | none |
| A sheet over anything | hidden | only the top drawn (rule 23) | none |
| Notice | as beneath | as beneath, at Rest | the notice |

The pointer shows whenever Input's pointer is Free. **Departures from architecture § 6.3** (asks):
its stretching `WorldLayer` (the scale spike measured it resizes the world with the interface;
ADR-0002 Decision 8 sizes it by code); its `UiRoot` is the `Kit`; `MessageLine` is a model, not a
node; `Pointer` is a `Node2D` beside the `Kit`; `Marks` and `FailureLayer` are added. FrameLoop and
AudioRoot are left out of the sketch, not moved.

### Decision 2: units, `ui_scale`, rounding and text sizes

The scale spike's way (d): **the kit multiplies its own sizes; the engine scales nothing** (stretch
disabled, `content_scale_factor` 1, no oversampling override, the layer unscaled). Engine ways drew
text native only at whole scales and 1-unit borders 1 or 2 px wide; way (d) was native and even at
all 12 windows, placed every HUD marker exactly and kept the pointer exact, for about 1.2 ms per 75
nodes of relayout. Fallback: stretch `canvas_items`, `expand`, base 640x360 (spike a2). The rules,
in `UiFormulas` (pure) and held by one `UiUnits`:

1. `ui_scale` by formula 1, canvas by formula 2, frames by formula 3. A unit is `ui_scale` pixels;
   the kit's coordinates are window pixels.
2. **An edge** at `u` units from the canvas origin is at pixel `round(u * ui_scale)`; a piece's rect
   comes from its two absolute edges, so shared edges stay shared. **A line t units thick** is
   `max(1, round(t * ui_scale))` pixels, so every line of one kind has one width.
3. **Lettering** in whole pixels: `round(body_units * ui_scale / body_per_em)`, `body_per_em` being
   the face's ascent plus descent at 100 px over 100, measured per face at load. Grey antialiasing,
   hinting and subpixel positioning at the importer's defaults; dynamic outline faces, not MSDF.
4. **Text size** (rule 36): Standard, Large, Largest multiply the reading body by 1, 1.5, 2. Plain
   lettering swaps the hand face at Large. While the player has never set one (`text_size_set`
   false), the size is formula 5's, worked on every resize. The kit's three Player options are
   rows of `assets/data/ui/ui_options.json`, declared
   `extra_rows_file(&"ui_options", 1, true, &"settings_options")` (ADR-0015 Decision 2):
   `ui.text_size` (a word: `standard`, `large`, `largest`; often unset, then formula 5),
   `ui.plain_lettering` and `ui.motion` (flags). Each default lives only in its row (ruling 25).
5. **Art** is painted at 12 px a unit and only drawn smaller: mipmaps,
   `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS` (spike: without them a 1-px pattern aliases).
6. **The window**: App sets `Window.min_size` at stage 1 to the smaller, each way, of `min_window`
   (1280x720) and the screen's usable rect (`DisplayServer.screen_get_usable_rect`). Below
   `min_window` formula 1 goes on under 2.0 (measured to 0.75 by setting sizes, not under a real
   `min_size`), and `UiUnits.below_comfort()` feeds the options screen's line (rule 5).

**Laying out again.** `UiUnits` is made by App and refilled in place (ADR-0005), with a `revision`
that rises on each change. Each frame, first in `Kit.step_interface`, the kit reads
`WindowSize.pixels()` and the options last handed to `set_options`; on a change it refills `UiUnits` and
calls `lay_out()` on OverWorld, Screens and Notices, top down. A piece's `lay_out()` places it from
its unit rect against its anchor frame, resets its `TextLine`s, calls `queue_redraw()` and lays out
its children. `Hud.present` and Combat presentation compare `revision()` in F6 and lay out again if
it moved. App wires `Text.language_changed` to the kit and the HUD, which record a flag and set
words again at their next step. The new layout is drawn in the frame it is found; focus, page and
scroll row are kept; no arrival is replayed.

**No engine `Container` or `Theme`** in kit pieces: a `Container` sorts by minimum sizes in pixels,
and a `Label` refuses a size below its text (P1). The layout pieces `KitColumn`, `KitRow`, `KitGrid`
place children in units; faces, inks and art come from `KitLook`.

### Decision 3: the kit's base piece

**Every piece is a `KitPiece`, a `@tool` script on a `Control`**, each kind of rule 6's table a
subclass (`KitPlate`, `KitLabel`, `KitChoice`, `KitList`, `KitBar`, `KitField` and the rest). A
`Control` is what AccessKit publishes, what the editor lays out and what clips; engine `Button`s
would bring the input, focus and theme § 6.9 forbids. Every piece:

- `focus_mode` `FOCUS_ACCESSIBILITY` if it takes focus (rule 6), else `FOCUS_NONE`;
  `MOUSE_FILTER_IGNORE`; `auto_translate_mode` disabled; no engine signal connected; no
  `_gui_input`; `_get_minimum_size()` zero, so the size the kit sets is the size it gets (P1).
- Its place is **in units**: `@export var place_u: Rect2` against `@export var anchor_to:
  KitPiece.Anchor` (the sheet frame, a corner or edge of the edge frame, or the parent's box). In the
  game `place_u` is the source and `position` and `size` are outputs of `lay_out()`; in the editor,
  the reverse (below).
- It draws in `_draw()` from its look entry: plates and keys as nine-slices with margins in units,
  regions tiled or stretched as the art asks (P3), a shadow as a second nine-slice; lettering as its
  own `TextLine` or `TextParagraph` (P2). `queue_redraw()` only when a drawn value changed (P1: one
  draw a frame), which is HUD rule 41.
- **No band over a running world** (rule 10): no piece shown over a running world spans the edge
  frame. A sheet's ground and a panel's dim of the held world (`held_world_dim`) are allowed; the
  kit draws the dim as one rect over OverWorld, under Screens. Checked on `describe()` (Validation 9).

**What a piece is handed.** A scene's root takes `setup(parts: KitParts, ...ports)` before
`add_child` and calls `setup_piece(parts)` on itself and on each piece of its scene, found by
`%UniqueName` or relative path; a sub-scene's root is set up by calling its own `setup`, never by
walking into it (ADR-0005 Decision 2, `setup_<base>`; P1). A piece needing more than `KitParts` gets
it from its root's `setup`. `KitParts`, built by App at stage 10: `units`, `text`, `look`, `input`
(`InputActions`, queries only, for button pictures), `logger`. Pieces never call `Focus`.

**`KitLook`** is built at stage 10 from the sealed rows `DataCatalog` reads from
`assets/data/ui/ui_look.json` with the kit's schema (ADR-0007; no loader of the kit's own): per kind
and state, the texture, nine-slice margins in units and source pixels, tile or stretch per region,
the shadow, the faces, rule 7's inks, `pointer_size`. The art director fills it.

**The owner in the editor.** A screen is a `.tscn` under `src/ui/screens/` (the HUD
`src/ui/hud/hud.tscn`). Opened in the editor, each piece runs its editor path (P4): with no
`setup_piece`, it builds a preview `KitParts` from the same `ui_look.json` and the English tables at
the root's `@export var preview_scale := 3.0` (1920x1080) and draws with the real faces and art. The
owner sets anchor, look state, text key and order, and **drags or resizes a piece: it stays where it
was put, and the scene saves `place_u` in units.** In the editor path (`Engine.is_editor_hint()`)
`position` and `size` are the source:

- The piece calls `set_notify_local_transform(true)` in `_enter_tree`. On
  `NOTIFICATION_LOCAL_TRANSFORM_CHANGED` and `NOTIFICATION_RESIZED` (drag, handle, inspector), and on
  `NOTIFICATION_EDITOR_PRE_SAVE`, `derive_place()` turns each edge back: (pixel plus the parent's
  pixel origin) / `preview_scale`, minus the anchor frame's origin, rounded to a quarter unit; then
  its children lay out again. `lay_out()` holds a guard flag, so its own writes derive nothing.
- A quarter unit at scale 3 is under half a pixel, so the round trip is exact (P8). The engine also
  saves pixel offsets; the game's `lay_out` overwrites them. In the game none of this runs.

Not measured: a mouse drag in the editor's 2D view (Validation 14). Theme overrides, focus and mouse
settings stay refused (Validation 10).

### Decision 4: one focus

The focus spike's way (b) (54 of 54 checks headless and under X11, about 5 µs a move), with the
reader linked by mirror.

- **`Focus` owns it**: a stack of focus layers, one per open screen and one for the notice; only the
  top takes input. It is the only writer of focus and the only caller of `grab_focus` in game code
  (CI grep; `KitField`'s `edit()` and App's failure screen aside).
- **Keys and controller**: `navigate` fires reach `Focus` in the kit's step. A named neighbour wins;
  then formula 4 (`nav_score`, `nav_side_weight` from data) over the top layer's focusable pieces in
  view or scrollable to; then a list or grid wraps, only on a fire with `repeat` false (rule 12).
  Steppers and sliders take left and right. One step a frame (Input formula 8).
- **Trap**: a layer is the trap; lower layers are not candidates and the hit-test sees only the top.
- **When the focused piece goes**: at the start of each kit step `repair()` checks it; if not in the
  tree or not visible, focus moves to the next piece of its list, grid or plate, else the one
  before, else the layer's first (rule 15). Unavailable keeps focus (rule 8). If no visible piece is
  left, focus stays, no hand is drawn, and one fault is logged.
- **Drawn**: the focused piece draws Focused; `Focus` draws the one brass hand beside it, only while
  that piece is visible in `Kit.present`. A covered layer keeps its focus, drawn at Rest (rule 23).
  While exploring there is no layer and no hand (rule 11).
- **Start and return**: a layer opens on its first piece (rule 14) or the remembered `piece_id`; when
  the layer above closes, focus returns to the piece it had.
- **Silencing the engine**: InputReader marks every event handled (ADR-0009 Decision 2), so no
  `ui_*` action, `_gui_input` or Tab walk acts; the text field's keys aside (Decision 9).
- **The mirror**: `Focus` is handed a `ReaderState` (App's reads
  `get_tree().is_accessibility_enabled()`; tests fake it). While on, `Focus` calls
  `piece.grab_focus(true)` (hidden engine focus) after each move, and in `sync_reader()` at the start
  of each kit step when the flag has just turned on or the engine's focus owner is not our piece
  (as after the field's `release_focus()`). `Focus` is the only one that mirrors. While off, pieces take no engine focus
  (`FOCUS_ACCESSIBILITY`, spike Q4). A reader moving engine focus itself is not followed; the next
  move mirrors over it. No reader action callables are registered, so a reader cannot press a piece
  (accessibility Limitation 4); adding them would be a connection outside App's wiring, for ADR-0006.

### Decision 5: the pointer, hover and clicks

- **Position**: `InputActions.pointer(out)` is in window pixels (ADR-0009 Decision 12), the kit's
  own coordinates; `UiUnits.to_units` gives units for `pointer_wake` and `drag_start`.
- **Drawn**: `KitPointer` is a `Node2D` (spike: exact, where a snapped `Control` was 1 px off) at the
  pointer's pixel, set in the kit's step, nib at its origin, `pointer_size` units high. Shown only
  while `PointerState.mode` is Free (ADR-0009 hides the desktop's pointer:
  `MOUSE_MODE_CONFINED_HIDDEN` in fullscreen and borderless, `MOUSE_MODE_HIDDEN` in a window). Over a
  field being typed in, it draws the text bar (rule 45). No stick moves it (Input rule 10).
- **Hover**: the kit hit-tests the top layer's focusable and clickable pieces by their laid-out
  rects (where they settle, not the arrival's drawing), front to back. Movement summed since the
  layer opened or focus last moved otherwise, past `pointer_wake` units, moves focus to the piece
  under it (rule 13). Movement is each frame's pixel delta over the current `ui_scale`, and the sum
  resets when `UiUnits` is refilled, so a resize under a resting pointer is no movement. Movement
  onto nothing leaves focus; `navigate` in the same frame wins. The hand is the only hover sign.
- **Clicks**: the press focuses and shows Pressed; the act is on release over the same piece (rule
  16), past `drag_start` a drag; one act a frame by stamp (R62). A click in the frame its screen
  closes is dropped (the root left at step 2, before delivery at step 5).
- **Over the world**: exploring with the pointer Free, the hit-test runs over the HUD's clickable
  pieces. Each carries an `act_id` the kit carries out: `pick_1` to `pick_4` call
  `HeroPicks.pick(slot)`; `open:<screen>` that screen's `ScreenHandle`. A corner key under the
  pointer draws its metal brighter (HUD rule 26).
- **Captured**: in Looking the kit runs no hit-test; the engine's own hover is harmless, as every
  piece ignores the mouse.

### Decision 6: screens, modes and the kit's steps

**A screen is a scene built once by its owner and lent to the kit.**

1. **Built** at stage 10 by its owner (App for Game flow's pause panel, Defeat and loading sheet):
   `instantiate()`, the root's `setup(parts, ...ports)`, `Screens.define(def, root, asker) ->
   ScreenHandle` (`def` rule 19's definition, `asker` the owner's `ModeAsker`). No focusable piece:
   refused with one fault.
2. **Open**: `handle.open()`, from a step or an answer, calls `request(mode_id, asker)` and returns
   the answer (rule 20). A displacement arrives by `asker_told`, recorded; the handle reads it.
3. **Shown**: `mode_changed` and `top_changed` are recorded in F0; that frame's `step_interface` adds
   the root under `Screens`, lays it out, opens its focus layer and delivers the frame's actions to
   it (rule 20).
4. **Arrival**: formula 9's `settle`, set in `Kit.present` on the content node with
   `offset_transform_enabled` true and `offset_transform_position` (P3; P7: off by default); hit-tests
   use the laid-out rect; none with motion off.
5. **Closed** (owner's `close()`, `back` at the last level, from outside): in that frame's step the
   root is removed, its focus layer dropped, typing ended (Decision 9), and `_closed(from_outside)`
   called. Kept for the next opening; freed at `teardown`.
6. **Swap** (rule 22): `handle.swap_to(other)` calls `ModeRequests.swap`. **Game flow's modes**
   (pause, Defeat) send `ModeChoices.choose(mode_id, choice)`, handed only to the kit; their pieces
   are `ModeRow.choices`. **Loading** closes the screens above from outside.
7. **A Notice above**: the screen is Covered: drawn, focus at Rest, no input, typing ended.

**Notices** (rule 24), as ADR-0004 Decision 9's "Two askers of Notice": Game flow owns the Notice
**mode** (row, priority 95, level, stack rule); each **instance** is owned by its asker's token. The
kit owns the queue and the one Notice screen, which draws both kinds.

- **The kit's.** `Notices.post(request) -> NoticeTicket` is a command, from a step or a drain
  (ADR-0007's data report notice, ADR-0015's `settings_notice.gd`); from a handler, F6 or F7, one fault. Over a running world it names
  the press it answers (rule 24). The kit queues (`notice_queue_max`) and asks
  `request(&"notice", kit_asker)` for the head; on the player's answer it sets the ticket and calls
  `leave(&"notice", kit_asker)`, never `ModeChoices`. The owner reads its ticket in a later step.
- **Game flow's** (`stall`, `failure`, `quit_only`, `controller_lost`) are entered with its token.
  When the recorded `TopState` has a `notice_kind`, the kit draws that kind's words and one piece per
  entry of `choices`, and sends the pick with `ModeChoices.choose(&"notice", choice)`.
- **When they meet**: a Game flow notice asked while a kit notice is on top or pending displaces it
  in one change; the kit's asker is told `displaced` and the kit keeps that notice, unanswered, at
  its queue's head. A kit notice asked while a Game flow notice is on top or pending is refused in
  its `RequestAnswer` and stays queued. The kit asks again at the first step whose top is not a
  Notice. A ticket drops only by the cap, another refusal, or a close from outside.
- **A notice takes no answer in the frame it is first shown**: in that frame's step the kit passes
  no act to it, whether it is the kit's or Game flow's, so an Enter pressed to keep a name cannot
  answer a notice not yet seen; the first press that can is read in a later frame.
- App's start-up failure screen (ADR-0007 Decision 8) is not a Notice.

**The message line** (rule 25) is a model, `MessageLine`: `post(key, args)` from a step or an answer,
timed by formula 6 in `Kit.present`, dropped on a base change, held under a sheet; the HUD draws it.

**The kit's two steps**, registered by App at stage 12:

| Phase | Step | Does |
|---|---|---|
| `f2_input`, after `read_input` | `Kit.step_interface(clocks)` | 1 units, options, `sync_reader`; 2 recorded mode changes: add, remove, cover; end typing on cover or close; 3 focus repair; 4 pointer; 5 this frame's interface actions to the top layer (one act a frame); 6 cues through `SoundRequests` (rule 41); 7 Input's overlay requests |
| `f6_present`, first | `Kit.present(clocks)` | arrival offsets, Pressed endings, message times, the working mark, reason line, prompt row, button pictures |

The step may call commands (`request`, `leave`, `choose`, owners' ports, Input's overlay requests,
`SoundRequests.play`); its handlers only record; it holds no `Deferrer`. `Kit.present` and
`Hud.present` write only their own presentation state (ADR-0006 Decision 5). **The kit and the HUD
emit no signals of their own**: owners poll `ScreenHandle` and `NoticeTicket`, so ADR-0006's
catalogue holds listener rows for them only.

### Decision 7: the HUD

`Hud` (`extends KitPiece`, root of `src/ui/hud/hud.tscn`) is a tree of kit pieces under OverWorld,
built by App: `instantiate()`, `setup(...)`, `add_child`.

- **Reads** in `present(clocks)` in `f6_present` after `Kit.present`: the owners' read-only views
  (architecture § 13.4), `KitLayers` (`top_form()`, `base_mode()`, `plates_wanted()`, the last
  being `TopState.plates_wanted` for rule 7's staged-mode plates), `clocks.level_in_force()`, and
  `set_options`' last `aim_mark` (the Player option `hud.aim_mark`, a word, `when_aiming` or
  `always`, the one row of `assets/data/hud/hud_options.json`, declared
  `extra_rows_file(&"hud_options", 1, true, &"settings_options")`, ADR-0015 Decision 2; its
  default lives only in that row, ruling 25). The aim mark (HUD rule 32, AC-79) stands only while
  `view.at_eyes()` (its `PartyViewSource`, of which it reads nothing else) and, unless `aim_mark` is
  `always`, while ADR-0018 Decision 10's `HeroHandsView.press_check(act_slot)` and
  `act_aim(slot, act_slot)` say a shot or aimed burst would fly. HUD rules 2 and 3 hold; tube levels go to
  whole pixels through `UiUnits` (HUD formula 2). Which pieces show follows rule 7's table; the HUD
  names no mode.
- **Records** only what a query cannot give later ("HUD R" in ADR-0006's catalogue; HUD rules 12 to
  15, 28, 37), in its own fields; `Text.language_changed` sets a flag. The HUD records
  `WorldStructure.area_left` in `_on_area_left(place_name)` (R, ADR-0006) and drops its pieces of
  the place in its next `present`.
- **Writes nothing**, calls no command, holds no `Deferrer`, is handed no `ModeRequests`. Cues go
  through `SoundRequests` in F6; clickable pieces carry `act_id`s the kit carries out.
- **Tested headless** under `scene_root` with the owners' fakes, ADR-0017's `FixedPartyView`, a
  `ManualClockSource` and a fake `KitLayers`: emit the fakes' signals, call `present`, compare `describe(out)` with the expected
  `PieceState`s (HUD rule 40).

Combat presentation's harm chips and edge marks are kit pieces under `Marks`, made with `KitParts`
and drawn in its own `present`; a chip's place is ADR-0017's `PictureView.picture_point(point)`
(picture pixels, kick included; none drawn while `is_behind(point)`), scaled by
`UiUnits.world_to_window(p, world_size_px)` (the picture fills the window, ADR-0002 Decision 8). No
interface code reads the camera.

### Decision 8: `describe()` and the screen reader

Every `KitPiece` answers `describe(out: Array[PieceState])`: one `PieceState` for itself (`piece_id`,
kind, rule 7 state, words, value or checked, rect in units, shown, focusable, the Unavailable reason),
then its shown children. HUD ids are rule 40's (`hud.plate.1` ...). The reader reads the same record:
on `NOTIFICATION_ACCESSIBILITY_UPDATE` a piece's `access_fill(state)` sends role, name, value or
checked, `FLAG_DISABLED` and the reason as description through `AccessibilityServer` (spike Q5: all
reached AT-SPI); a change calls `queue_accessibility_update()`. Roles: Choice and Key `ROLE_BUTTON`;
Toggle `ROLE_CHECK_BOX`; Stepper and Slider `ROLE_SLIDER`; list row `ROLE_LIST_ITEM` with index and
count; Tabs `ROLE_TAB`; Label and Text block `ROLE_STATIC_TEXT`; Picture `ROLE_IMAGE`; Notice
`ROLE_DIALOG` with `FLAG_MODAL`; the field the engine's own entry. Plates are not published.

The reader learns the focus by Decision 4's mirror (spike: 9 of 9 moves, also into a modal; the
override and `update_set_focus` ways gave 0). Headless there is no accessibility, so tests check
`describe()`, `access_fill()` and the mirror with a fake `ReaderState`; the reader is a real-machine
check. A menu reader is out of scope at the Standard tier (Limitation 4); the pieces keep it possible.

### Decision 9: text

- **Words** come from `Text.line`, `count_line` and `number` by key (ADR-0007 Decision 9), set by the
  owner or by the piece's `@export var text_key`. `{action:<id>}` becomes an inline button picture:
  a `TextLine` object of its width (P2: `add_object`), drawn at the rect the line returns, from the
  active device's family by `bound_inputs` and `printed_key`, or the "not bound" mark.
- **Faces**: the three voices by piece kind (rule 35) are fixed in `KitLook`. Faces must cover rule
  38's letters, checked at Boot with `Font.has_char`.
- **Kept open for other scripts** (TR-ui-012's non-Latin part waits for ADR-0016): `body_per_em` is
  measured per face, fallback faces included; line height is taken from the face in units, never
  fixed; exports keep the Advanced text server (the Fallback one has no BiDi or complex shaping),
  with `internationalization/locale/include_text_server_data` on.
- **Fitting**: a one-line piece is a `TextLine` with `OVERRUN_TRIM_ELLIPSIS`, the full words on the
  reason line while focused (rule 37); a text block a `TextParagraph` with `BREAK_ADAPTIVE` (P2),
  scrolled by formula 7. A piece never draws outside its rect.
- **The one text field: a guarded engine `LineEdit`** (decided 2026-12-13). The only typed text is a
  hero's name, 1 to `hero_name_max` (14) characters. The field brings caret, selection, paste, dead
  keys, a later input method and the reader's entry role. `KitField` draws its plate and holds it:
  - `focus_mode = FOCUS_CLICK`, `mouse_filter = IGNORE`, theme overrides for the hand face and ink,
    `StyleBoxEmpty` for `normal`, `focus`, `read_only`; `caret_blink` at least 1/6 s apart (rule 42;
    the engine's caret timer is allowed, ADR-0004 Decision 7); `max_length`.
  - **Typing starts** on `confirm` or a click on the field (rule 39): `begin_text_entry()`, then
    `edit()` (P5). Focus alone never starts it; if the mirror's `grab_focus` does, `unedit()` at once.
  - **One key list, ADR-0009 Decision 2's.** While Text entry is live, Input **takes** (handled,
    never passed to the field): (1) the keys bound in Text entry to `confirm` or `back` that type no
    character, by default Enter, keypad Enter, Escape, on which it fires those actions; (2) the
    focus-walk keys Tab, Shift+Tab, Up, Down, Page Up, Page Down, on which it fires nothing. Every
    other key event passes to the field unhandled: Backspace, Delete, Ctrl+V, Home, End, Left, Right
    are the field's (P7).
  - **The switch** is made inside `begin_text_entry()` and `end_text_entry()`
    (`InputReader.set_key_passthrough`), called by the kit in its F2 step, so no key goes to both or
    to neither.
  - **Deleting** on a controller: Input delivers `delete` and the kit applies it, with
    `delete_text(get_selection_from_column(), get_selection_to_column())` when `has_selection()`,
    else `delete_text(caret_column - 1, caret_column)` past the first column (P7).
  - **The field never acts on `confirm` or `back` itself; the kit closes it when Input delivers the
    action**: `KitField.end_typing(KEEP)` on `confirm`, `(DROP)` on `back`, then `end_text_entry()`.
    `end_typing` holds the one order: `cancel_ime()`; read `text`; KEEP keeps a valid draft (else as
    DROP), DROP restores the kept words, HOLD leaves the draft as typed; `unedit()`;
    `release_focus()`. It never grabs focus: `Focus` re-mirrors at its next `sync_reader()` or move.
    A click elsewhere is KEEP, then acts (rule 39). Enter or Escape during a composition is a real-machine check (Validation 16).
  - **Covered or closed while typing** (a Notice, a higher mode, Loading, a close from outside): in
    that frame's `step_interface`, at step 2, the kit calls `end_typing(DROP)` when closed (rule 39)
    or `end_typing(HOLD)` when covered (rule 39 does not name it: the draft stays, not yet kept),
    then `end_text_entry()` exactly once. On uncover, typing waits for `confirm` or a click. P7: after this, a key reached
    nothing.
  - The kit reads the draft each step: strips characters the faces cannot draw (refusal cue), trims
    ends on keep, checks empty and length; paste passes the same check. Nothing goes to Input.
  - With a controller active, the letter board opens instead (rule 40; `letter_board_opened()`,
    `_closed()`): an ordinary `KitGrid`, the field showing the draft.

### Decision 10: tests

- **Unit, headless** (`tests/unit/ui/`), with `FixedWindowSize`, `ScriptedInputActions`, a fake
  `ReaderState`, `RecordingModeRequests` and pieces under `scene_root`; the field with `push_input`
  key events (P5, P7 ran headless). Validation 1 to 10, among them the HUD's `lasting_cover_max`
  (HUD formula 9, AC-59) summed from `describe()`'s rects (Validation 9).
- **Integration**: the combat room with App and the real Game flow (Validation 11, 12).
- **Developer overlays** (Combat presentation rule 53) are kit pieces in `src/debug/overlays/`, made
  and wired by App only when `OS.is_debug_build()`, and left out of release exports with the rest
  of `src/debug/` (ADR-0013 Decision 9). The account of a blow (rule 52) is an ordinary kit panel
  off the system menu, its words from `Text` keys (ADR-0007).
- **Pictures, under Xvfb or on a real machine** (`production/qa/evidence/`): the kit sheet, each
  screen and the HUD at 1280x720, 1366x768, 1680x1050, 1920x1080, 2560x1080 and 3840x2160, each text
  size. A person looks at them; nothing automates "looks right" (coding standards).

### Key Interfaces

```gdscript
# src/ui/kit/ui_formulas.gd: pure (Interface formulas 1 to 9, Decision 2's rounding)
class_name UiFormulas extends RefCounted
static func ui_scale(window_px: Vector2i) -> float                  ## formula 1, not rounded
static func edge_px(u: float, ui_scale: float) -> int               ## round(u * ui_scale)
static func line_px(t_units: float, ui_scale: float) -> int         ## max(1, round(t * ui_scale))
static func nav_score(focused: Rect2, candidate: Rect2, dir: ActionEvent.Dir, side_weight: float) -> float
# and floor_met (formula 5), message_time (6), first_row (7), line_chars (8), settle (9)

# src/ui/kit/window_size.gd: App's adapter over the root window; FixedWindowSize in tests
@abstract class_name WindowSize extends RefCounted
@abstract func pixels() -> Vector2i

# src/ui/kit/ui_units.gd: one object, refilled in place by the kit only
class_name UiUnits extends RefCounted
enum TextSize { STANDARD = 0, LARGE = 1, LARGEST = 2 }
func revision() -> int                         ## rises on every refill
func ui_scale() -> float
func edge_frame() -> Rect2                     ## units, formula 3; canvas() and sheet_frame() alike
## A unit rect, absolute from the canvas origin, to window pixels by Decision 2's edge rule.
func rect_px(r_units: Rect2) -> Rect2i
func line_px(t_units: float) -> int
func to_units(px: Vector2) -> Vector2
## The pixel size of a face whose body is body_units, by Decision 2 rule 3.
func font_px(body_units: float, body_per_em: float) -> int
func reading_body() -> float                   ## 10, 15 or 20; text_size(), plain_lettering(), motion_on()
func below_comfort() -> bool                   ## the window is under min_window
## A point of the world picture in window pixels: scaled by the window's size over the picture's.
## The picture always fills the window (Interface foundation rule 3; ADR-0002 Decision 8).
func world_to_window(world_px: Vector2, world_size_px: Vector2) -> Vector2

# src/ui/kit/kit_parts.gd
class_name KitParts extends RefCounted
var units: UiUnits
var text: Text
var look: KitLook
var input: InputActions                        ## queries only
var logger: Log

# src/ui/kit/kit_piece.gd
@tool
class_name KitPiece extends Control
enum Anchor { PARENT = 0, SHEET = 1, EDGE_TOP_LEFT = 2, EDGE_TOP = 3, EDGE_TOP_RIGHT = 4,
    EDGE_LEFT = 5, EDGE_RIGHT = 6, EDGE_BOTTOM_LEFT = 7, EDGE_BOTTOM = 8, EDGE_BOTTOM_RIGHT = 9 }
enum Look { REST = 0, FOCUSED = 1, PRESSED = 2, UNAVAILABLE = 3, UNAVAILABLE_FOCUSED = 4 }
@export var piece_id: StringName
@export var place_u: Rect2
@export var anchor_to: KitPiece.Anchor
@export var text_key: StringName
@export var act_id: StringName                 ## HUD pieces the kit carries out (Decision 5)
## Before add_child; stores parts only. Not `setup`: a root's own setup(...) could not override it (P6).
func setup_piece(parts: KitParts) -> void
## Places itself in pixels from place_u against anchor_to, resets its lettering, then its children.
func lay_out(parent_origin_u: Vector2) -> void
## Editor path only: place_u from position and size at preview_scale, quarter units (Decision 3).
func derive_place() -> void
func takes_focus() -> bool
func set_look(look: KitPiece.Look) -> void
## Unavailable keeps place and focus (rule 8); reason_key shown on the reason line.
func set_unavailable(on: bool, reason_key: StringName = &"") -> void
## Appends itself, then its shown children.
func describe(out: Array[PieceState]) -> void
## What the accessibility update sends; tests call it headless.
func access_fill(state: PieceState) -> void

# src/ui/kit/piece_state.gd (travels in no signal, but global for tests)
class_name PieceState extends RefCounted
var piece_id: StringName; var kind: StringName; var look: KitPiece.Look; var words: String
var value: String; var checked: bool; var rect_u: Rect2; var shown: bool; var focusable: bool
var reason: String

# src/ui/kit/focus.gd: the one focus
class_name Focus extends RefCounted
func _init(reader: ReaderState) -> void
## Start of each kit step: mirrors when the reader flag turned on or the engine focus is not ours.
func sync_reader() -> void
func push_layer(root: KitPiece, first: KitPiece) -> void
func pop_layer(root: KitPiece) -> void
func focused() -> KitPiece                      ## null while exploring
## The only writer. by_pointer only changes the pointer_wake bookkeeping.
func move_to(piece: KitPiece, by_pointer: bool) -> void
func navigate(dir: ActionEvent.Dir, repeat: bool) -> void
## Rule 15, at the start of each kit step.
func repair() -> void

# src/ui/kit/reader_state.gd: App's reads get_tree().is_accessibility_enabled(); FakeReaderState in tests
@abstract class_name ReaderState extends RefCounted
@abstract func is_on() -> bool

# src/ui/kit/kit_look.gd: built at stage 10 from ui_look.json's rows (Decision 3)
class_name KitLook extends RefCounted
func _init(rows: Array[KitLookEntry], logger: Log) -> void  ## DataCatalog's sealed rows
func entry(kind: StringName, look: KitPiece.Look) -> KitLookEntry
func face(voice: StringName) -> Font
func body_per_em(voice: StringName) -> float       ## per face, fallbacks included
func ink(ink_id: StringName) -> Color
func pointer_size() -> float                       ## units

# src/ui/kit/kit_look_entry.gd: one sealed row (the kit's schema: kit_look_schema.gd)
class_name KitLookEntry extends RefCounted
var texture: Texture2D; var margins_u: Vector4; var margins_px: Vector4i; var tile_middle: bool
var tile_edges: bool; var shadow: Texture2D; var shadow_offset_u: Vector2

# src/ui/kit/kit_pointer.gd: layer 4 (Decision 5)
class_name KitPointer extends Node2D
func setup(parts: KitParts) -> void
func place(state: PointerState, over_field: bool) -> void  ## kit step: pixel, shown if Free, text bar

# src/ui/kit/kit_field.gd: the guarded LineEdit (Decision 9)
@tool
class_name KitField extends KitPiece
func begin_typing() -> void                    ## after begin_text_entry(): edit()
enum End { KEEP = 0, DROP = 1, HOLD = 2 }
## The one order (Decision 9): cancel_ime, read text, keep/restore/hold, unedit, release_focus.
## Never grab_focus; the kit then calls end_text_entry().
func end_typing(how: KitField.End) -> void
func draft() -> String
func kept() -> String
func delete_back() -> void                     ## the pad's delete, by delete_text

# Hero actions' port (ADR-0018 Decision 10), as the kit uses it
@abstract class_name HeroPicks extends RefCounted
@abstract func pick(slot: int) -> void

# src/ui/kit/screen_def.gd: rule 19's definition, sealed (ADR-0007 record form)
class_name ScreenDef extends RefCounted
enum Form { SHEET = 0, PANEL = 1 }
var screen_id: StringName; var mode_id: StringName; var form: ScreenDef.Form
var first_piece: StringName; var back_at_last: StringName; var secondary: StringName
var prompt_actions: Array[StringName] = []; var remember_focus: bool

# src/ui/kit/kit_screen.gd: every screen's root
@tool
class_name KitScreen extends KitPiece
## The kit calls these from its f2_input step; the screen's own acts are here.
func _opened() -> void
func _closed(from_outside: bool) -> void
## Returns true when the screen used the act; false lets the kit apply rule 16's default.
func _act(action: StringName, piece: KitPiece, event: ActionEvent) -> bool

# src/ui/kit/screen_handle.gd: the owner's capability for one screen
class_name ScreenHandle extends RefCounted
enum Shown { CLOSED = 0, ASKED = 1, ARRIVING = 2, OPEN = 3, COVERED = 4 }
func open() -> RequestAnswer                   ## a step or an answer; never a handler
func close() -> RequestAnswer
func swap_to(other: ScreenHandle) -> RequestAnswer
func shown() -> ScreenHandle.Shown
func last_event() -> StringName                ## &"displaced", &"closed_from_outside", &""

# src/ui/kit/screens.gd
class_name Screens extends RefCounted
## Boot stage 10. Refused, with one fault and a null handle, if no piece takes focus.
func define(def: ScreenDef, root: KitScreen, asker: ModeAsker) -> ScreenHandle

# src/ui/kit/notice_request.gd
class_name NoticeRequest extends RefCounted
var message_key: StringName; var args: Dictionary; var choices: Array[StringName] = []  ## 1 to 3
var safe_choice: StringName; var any_input: bool
var answers_press: StringName                 ## required over a running world (rule 24)

# src/ui/kit/notice_ticket.gd
class_name NoticeTicket extends RefCounted
func answered() -> bool
func choice() -> StringName
func dropped() -> bool
func why() -> StringName                      ## &"queue_full", &"refused", &"closed_from_outside", ...

# src/ui/kit/notices.gd
class_name Notices extends RefCounted
## A command: from a step or a deferred answer; a handler, F6 or F7 is one fault.
func post(request: NoticeRequest) -> NoticeTicket

# src/ui/kit/message_line.gd
class_name MessageLine extends RefCounted
func post(key: StringName, args: Dictionary = {}) -> void
func showing(out: Array[StringName]) -> void  ## the HUD draws them (its rule 29)

# src/ui/kit/kit_layers.gd: read-only view for the HUD
@abstract class_name KitLayers extends RefCounted
@abstract func top_form() -> int              ## -1 none, else ScreenDef.Form; a notice is PANEL
## TopState.base_mode_id of the last recorded top_changed; &"" before the first (frame 1's F0),
## which no reader sees, as Hud.present first runs in frame 1's F6.
@abstract func base_mode() -> StringName
@abstract func plates_wanted() -> bool          ## TopState.plates_wanted of the same record

# src/ui/kit/kit.gd
class_name Kit extends KitPiece
func setup(parts: KitParts, window: WindowSize, reader: ReaderState, modes: ModeRequests,
    choices: ModeChoices, kit_asker: ModeAsker, input: InputActions, requests: InputRequests,
    sounds: SoundRequests, picks: HeroPicks) -> void
func screens() -> Screens
func notices() -> Notices
func messages() -> MessageLine
func layers() -> KitLayers
## Called by App's OptionsHandout (ADR-0015): hand_all() at the end of Boot stage 10, then on every
## change. Only stores for the next step_interface: no signal, no engine call, no layout.
## text_size_set false: the player never chose; formula 5's size applies.
func set_options(text_size: UiUnits.TextSize, text_size_set: bool, plain_lettering: bool,
    motion_on: bool) -> void
func step_interface(clocks: ClockView) -> void     # step, f2_input, after read_input
func present(clocks: ClockView) -> void            # step, f6_present, first
func _on_mode_changed(change: ModeChange) -> void  # records
func _on_top_changed(top: TopState) -> void        # records
func _on_asker_told(asker: ModeAsker, mode_id: StringName, event: StringName) -> void  # records
func _on_language_changed() -> void                # records
# and _on_context_changed, _on_input_arrived_after_loss, _on_device_changed, _on_capture_ended
# (ADR-0006 catalogue, kit R), each with the signal's arguments, each recording
func teardown() -> void

# src/ui/hud/hud.gd (architecture § 13.4, with KitParts for kit and text; no ModeRequests)
class_name Hud extends KitPiece
func setup(parts: KitParts, layers: KitLayers, messages: MessageLine, stats: PartyStats,
    hands: HeroHandsView, conditions: ConditionsView, roster: RosterView, view: PartyViewSource,
    sounds: SoundRequests, logger: Log) -> void
func present(clocks: ClockView) -> void            # step, f6_present, after Kit.present
## &"when_aiming" or &"always". Called by App's OptionsHandout (ADR-0015) at the end of Boot
## stage 10 and on every change; only stores for the next present: no signal, no engine call.
func set_options(aim_mark: StringName) -> void
func _on_language_changed() -> void                # records
func _on_area_left(place_name: StringName) -> void  # records
# and one recorder per "HUD R" row of ADR-0006's catalogue, named _on_<signal>; not top_changed,
# which only the kit records (the HUD reads KitLayers)
func teardown() -> void

# Test doubles (ADR-0005's table of narrow bases): FixedWindowSize.new(px: Vector2i) with
# set_pixels(px); FakeReaderState with var on: bool; FixedKitLayers with var form: int and
# var base: StringName; RecordingHeroPicks with var picked: Array[int]. ScriptedInputActions is
# ADR-0009's, RecordingModeRequests ADR-0004's and ADR-0005's.
```

`Kit.setup` takes `InputActions` (the same object as `parts.input`) and `InputRequests` (ADR-0009),
never `InputSystem`: on it the kit calls `begin_text_entry()`, `end_text_entry()`,
`letter_board_opened()`, `letter_board_closed()`, `begin_capture(action, device, slot_index)` and
`cancel_capture()`; tests pass ADR-0009's fake. `describe` comes from `KitPiece`. One `class_name` per file;
no type that travels in a signal is an inner class. Every public name was checked against `Object`,
`Node`, `CanvasItem`, `Control` and `RefCounted` members in the 4.7.2 doctool: none shadows one
(`shown`, not `visible`; `piece_id`, not `name`; `place_u`, not `position`).

### Implementation Guidelines

1. Kit code lives in `src/ui/kit/`, screens in `src/ui/screens/`, the HUD in `src/ui/hud/`.
2. A piece sets `position` and `size` only in `lay_out`, from `UiUnits.rect_px` of its absolute unit
   rect minus its parent's pixel origin. Never `scale`, `rotation` or anchors and offsets.
3. Never `grab_focus` outside `Focus` (and `KitField`'s `edit()`), never `.connect(` in `src/ui/`
   (App wires; ADR-0006's exemption for the kit's folder is not needed), never `_gui_input`, never a
   `Container`, `Theme` resource or `Label` in a kit piece. CI greps for each.
4. A handler of the kit or the HUD writes only its own fields. The kit's commands run from
   `step_interface`; `present` reads and draws.
5. One `queue_redraw()` per drawn change, from a setter that compares old and new.
6. Textures: mipmaps on import, `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS` on every kit piece,
   `texture_repeat` on where `KitLook` says tile.
7. Words only through `Text`; a key on a piece is checked by `Text.check_keys` at Boot.
8. **A new screen, in five steps**: make a `.tscn` under `src/ui/screens/` with a `KitScreen`
   root; place its pieces in the editor by dragging or by `place_u` and `anchor_to`; write the
   root's `setup(parts, ...ports)`, which calls `setup_piece(parts)` on its pieces and `setup` on
   any sub-scene root (never walking into one); build it and `define` it at stage 10 in its owner;
   test it with `describe()`. A piece needing more than `KitParts` gets it from its root's `setup`.
9. The first story builds `UiFormulas`, `UiUnits`, `KitPiece` with `KitPlate`, `KitLabel` and
   `KitChoice` and the editor drag of Decision 3, `Focus`, and the combat room's pause panel, with
   its unit tests, one screenshot and the owner's drag (Validation 14).

## Alternatives Considered

### Alternative 1: engine scaling (stretch `canvas_items`, base 640x360)

The engine does formulas 1 and 2; `Container`s and `Theme` work and the editor shows units as pixels.
Rejected: text measurably softer and 1-unit borders uneven at every fractional scale (most laptops,
1680x1050), 1 to 2 px of drift on 21:9, a snapped `Control` pointer. The owner's "font too
pixelated" was about lettering quality. Kept as the fallback.

### Alternative 2: the engine's own focus (spike way a)

Native reader link, fewer lines. Rejected: pointer focus hidden by default, no trap without recursive
settings, focus null on hide or free, pieces need STOP and ALL against § 6.9, and its pointer half
fails headless (16 of 54 checks).

### Alternative 3: pieces as `Node2D`s, or one `_draw` per screen

No `Control` machinery. Rejected: AccessKit publishes `Control`s and the editor lays them out; it
closes the screen reader and the owner's editor view.

### Alternative 4: the kit's own text field (no `LineEdit`)

No exception to "every event handled". Rejected by the coordinator (2026-12-13): caret, selection,
paste, dead keys, a later input method and a reader's entry role would all be rebuilt; P5 showed the
guard holds.

## Consequences

**Positive**: native lettering and even borders at every scale; an exact pointer; focus, pointer
rules and the HUD tested headless; a reader can follow focus, and a menu reader can come later; the
owner sees each screen in the editor with real art and words; the look is data and art.

**Negative**: the kit writes its own layout (three layout pieces) and nine-slice drawing; every piece
lays out again on a resize (about 1.2 ms per 75 nodes, software renderer); in the editor a piece's
place moves in quarter units, and the scene file also carries the engine's pixel offsets.

**Neutral**: the engine's `Theme` and `Container`s stay for App's failure screen and editor tools.

## Risks

| Risk | Shown by | Fallback |
|---|---|---|
| Native text still soft on a real card or under OS display scaling | The scale spike's manual check (Validation 13) | Read `DisplayServer.screen_get_scale` into formula 1; at worst Alternative 1 |
| The mirror drifts from our focus (a `ui_*` reaches the GUI) | Validation 7 under X11; the reader check | The silencing is a rule (InputReader); a CI test pushes Tab and arrows with a reader flag set |
| A real reader does not say "unavailable" | Focus spike manual step 5 | The reason is in the description already |
| A piece with a non-zero minimum size or a STOP filter slips in | Validation 10 | The check fails the screen at load |
| Editor preview differs from the game | The owner's look (Validation 14) | Preview scale and the same data; screenshot harness is the truth |
| The guarded field lets a key through that moves engine focus | P7; Validation 12 | Add the key to both records' one list |
| Relayout cost on a real machine with many screens open | Validation 11 | Lay out only the top layer and OverWorld; others on reveal |

## GDD Requirements Addressed

| Requirement | GDD rule | How (decision) |
|---|---|---|
| TR-ui-001 | interface-foundation 1 | D1: world display layer (ADR-0002 D8) under one native interface layer, neither drawn into the other |
| TR-ui-002 | 2, 3, F1, F2 | D2: `UiFormulas.ui_scale` unrounded, canvas by formula 2 (`canvas_h` 360 to 480), edges rounded each on its own |
| TR-ui-003 | 4, F3 | D2, D3: `UiUnits.sheet_frame` and `edge_frame`; pieces anchor to them by `KitPiece.Anchor` |
| TR-ui-004 | 5 | D2 rule 6: `Window.min_size` the smaller of `min_window` and the usable rect; below `min_window` formula 1 continues and `below_comfort()` |
| TR-ui-005 | 6-10 | D3: every piece a `KitPiece` subclass with rule 7's looks; Unavailable keeps place and focus (D4); target size checked on `describe()` (Validation 9); plates as nine-slices, no band |
| TR-ui-006 | 11-15, F4 | D4: one `Focus` over silenced engine focus; formula 4; pointer by D5; repair by rule 15 |
| TR-ui-007 | 16, 17 | D5, D6: `confirm` on press, click on release, one act a frame; every act reachable by `navigate` and `confirm` |
| TR-ui-008 | 18-23, F9 | D1 layers; D6 screen definitions, open/close/swap through `ScreenHandle` and `ModeRequests`, shown in the frame the mode applies, covered and stacked |
| TR-ui-009 | 24, 25, F6 | D6: Game flow owns the Notice mode, each notice its asker; the kit's queue and one Notice screen draw both kinds; `Notices.post`, safe choice, any-input; `MessageLine` timed by formula 6 |
| TR-ui-010 | 26-30 | D9: prompts from `bound_inputs` and `printed_key`, families by device, "not bound" mark, widest width kept; D6 prompt row in `present` |
| TR-ui-012 | 35-38, F5, F8 | D2 rules 3, 4 (faces in whole pixels, text sizes, floor); D9 fitting by `TextLine`/`TextParagraph`, letters checked at Boot. Non-Latin scripts wait for ADR-0016 |
| TR-ui-013 | 39, 40, F3 | D9: the guarded `LineEdit` with one key list; draft kept or dropped by the kit on Input's actions, typing ended once on cover or close; letter board a `KitGrid` |
| TR-ui-016 | 44 | D6: acts and cues in `f2_input`, drawn in that frame's F6 |
| TR-ui-017 | 45 | D5: a `Node2D` quill at the pointer's pixel, shown only while Free |
| TR-ui-018 | F7 | D9: lists scroll by `UiFormulas.first_row` |
| TR-hud-001 | hud 1 | D7: `Hud` is a tree of kit pieces on OverWorld |
| TR-hud-004 | 4-7, F1, F9 | D7: pieces anchored to the edge frame; rule 7's table from level, `top_form()`, `base_mode()` |
| TR-hud-005 | 8-10, F7 | D3, D7: four plate pieces at fixed unit places, never moved |
| TR-hud-006 | 11 | D3, D7: `KitPicture` swaps whole pictures; mipmapped art (D2 rule 5) |
| TR-hud-008 | 12-15, F2 | D7: tube levels in whole pixels via `UiUnits`; tide mark recorded at the blow; band by the plate's art |
| TR-hud-011 | 23-26 | D7, D9: the yoke's glyphs are prompts following the device; the shield sign a picture piece; pick keys from `bound_inputs`; clicks via D5 |
| TR-hud-013 | 28, 29, F6-F8 | D6, D7: say line recorded from `press_refused`; messages from `MessageLine`, placed by the HUD |
| TR-hud-015 | 33, 34 | D7, D5: the map slot reserved by place; corner keys clickable through the kit's `act_id` |
| TR-hud-019 | 40 | D8: `describe(out)` with rule 40's ids |
| TR-hud-023 | 7; game-flow 11b | D7: the plates in a staged mode from `KitLayers.plates_wanted()` (`TopState.plates_wanted`), no mode named |
| TR-hud-016 | 36, F9 | D10, Validation 9: `lasting_cover_max` from `describe()`'s rects |
| TR-feedback-021 | combat-presentation 52, 53 | D10: overlays debug-only in `src/debug/overlays/`; the account a kit panel with `Text` words |
| TR-feedback-010 | combat-presentation 28, 29, F3, F4 | D7: chips and edge marks as kit pieces under `Marks`, placed by `world_to_window` and the edge frame |
| TR-input-007 | input 10 | D5: pointer in window pixels from `InputActions.pointer`, in interface units by `to_units`; shown or hidden by `PointerState.mode`, so by the active device |

## Performance Implications

| Item | Figure | Status |
|---|---|---|
| Relayout of 75 nodes on a resize or text-size change | 1.1 to 1.3 ms median, 2.6 ms worst | Measured (spike, llvmpipe, shared cores) |
| A focus move, way b | 5.1 µs median; hit-test 2.7 µs | Measured (spike, 17 pieces) |
| HUD per frame | at most 0.5 ms (HUD rule 41) | Not measured; no reference machine |
| A screen's opening frame | at most 33.3 ms on the reference class, a named worst case (ADR-0013 Decisions 6 and 8); the relayout above is 2.6 ms of it at worst | Not measured; the benchmark's S6 records it |
| Draw calls | one `_draw` per changed piece a frame | Measured coalescing (P1) |
| Memory | every screen kept built while the game runs (about a dozen) | Guessed small |

## Migration Plan

None: no code exists. The first story is Implementation Guideline 9.

## Validation Criteria

Unit tests on the project's runner, headless:

1. `UiFormulas` on the GDD's worked examples; at 1366x768 and 2560x1080 adjacent unit rects share
   pixel edges and every 1-unit line has one width.
2. `lay_out` at the scale spike's 12 windows: every HUD marker where formulas 1 to 3 put it.
3. Focus: the spike's 27-step session on kit pieces with `ScriptedInputActions`; formula 4's example
   (A at weight 2, B at weight 1); a wrap only with `repeat` false; the successor of rule 15.
4. Pointer: wake past `pointer_wake`; act on release over the pressed piece; drag-off does nothing;
   `navigate` beats movement; one act a frame by stamp; a resize under a resting pointer moves no
   focus.
5. Screens and notices with `RecordingModeRequests`: shown in the F2 of the frame the mode applies;
   closed from outside drops draft and notice; a notice over a running world without a press is
   refused; the queue cap; `post` from a handler is a fault; a kit notice is left with
   `leave(&"notice", kit_asker)`; a Game flow notice (a `TopState` with `notice_kind`) is drawn and
   answered with `choose`; displaced, the kit notice stays at the head and is asked again once the
   top is free; refused under a Game flow notice, it stays queued; a `confirm` read in the frame a
   Game flow notice first shows does not reach `ModeChoices.choose`, and the same act a frame later
   does.
6. HUD: fakes' signals, `present`, `describe` equal to the expected list; ADR-0006's purity check;
   `Hud.setup` takes no command base; the aim mark is hidden while `at_eyes()` is false (AC-79).
7. Mirror: with a fake `ReaderState` on, after each `move_to` the engine focus owner is that piece,
   and turning it on over an open screen mirrors at the next step; Tab, arrows and Enter through
   InputReader leave it unchanged.
8. `access_fill`: role, name, checked and reason right for every piece kind.
9. On `describe()` of every screen and the HUD at 1280x720: nothing that takes focus or a click under
   16 units; over a running world nothing spans the edge frame; HUD lasting cover under 15%.
10. Every `.tscn` under `src/ui/`: each `KitPiece` has zero minimum size, `MOUSE_FILTER_IGNORE`, an
    allowed focus mode and no connections.

Integration: 11. the combat room under App, resized 1920x1080 to 1680x1050 mid-pause, focus and page
kept, relayout time logged. 12. The field: keys pushed while typing (letters, accents, Backspace,
Delete, Shift selection, Tab, Up, Page Down), then `confirm` and `back`; the field never submits,
the kit keeps or drops; the pad's `delete`; a mode request mid-typing (closed: draft dropped) and a
Notice mid-typing (covered: draft kept as typed, not resumed until `confirm`), each calling
`end_text_entry()` exactly once.

A person on a real machine: 13. the scale spike's manual check, way d against a2, and a display
smaller than 1280x720 or with a task bar (`min_size` from the usable rect). 14. The owner opens
`pause_panel.tscn` and `hud.tscn` in the editor and compares with a 1920x1080 screenshot, and drags
a choice: it stays, and the saved scene holds its new `place_u`. 15. The focus spike's manual check
with Narrator or NVDA and with Orca. 16. Dead keys, paste, and Enter or Escape during an input
method's composition in the hero-name field, on Windows and Linux.

Benchmark, as information: 17. each screen's opening frame takes at most 33.3 ms on the reference
class (ADR-0013 Decision 6), recorded by its S6. Not yet measured.

## Related

- Architecture § 4.5, § 6.3, § 6.5, § 6.9, § 13.4, § 13.5, § 19 rows 11, 12 and 19 (answered here).
- ADR-0002 Decision 8; ADR-0004 Decisions 2, 7, 9; ADR-0005 Decisions 2, 4, 9, 10; ADR-0006 Decisions
  3, 5 and the catalogue; ADR-0007 Decisions 8, 9; ADR-0009 Decisions 2, 6, 12.
- GDDs: `interface-foundation.md`, `hud.md`, `combat-presentation-and-feedback.md` (28, 29),
  `heroes-and-party.md` (`hero_name_max`); `design/ux/interaction-patterns.md`, `design/ux/hud.md`,
  `design/accessibility-requirements.md`; art bible Section 7.
- ADR-0013 Decision 6: budgets set by it (a screen's opening frame); related, not a dependency.

### Asks of other documents

- **ADR-0004**: met (5736357 the Notice rule; 0d426b9 `Kit.step_interface` after `read_input` and
  `Kit.present` first in `f6_present`; 8667468 `TopState.base_mode_id`).
- **ADR-0005**: met (85c7312 `setup_<base>`, `WindowSize`, `KitLayers`; a1bc5bc `ReaderState` and
  `HeroPicks` with their doubles, the kit built before the HUD, each `ModeAsker` handed with `define`).
- **ADR-0006**: met (eef1ab1: kit R on `asker_told`; kit R and HUD R on `Text.language_changed`; the
  `.connect(` exemption removed; the kit and HUD announce nothing). The HUD does not record
  `top_changed` (it reads `KitLayers`); its R on that row can go.
- **ADR-0007**: met: `assets/data/ui/ui_look.json` (ADR-0007); open: `Notices.post` as here (from a drain, never
  a handler).
- **ADR-0009**: `InputRequests` with the six calls above, and its fake. Otherwise none open. Its Decision 2's key list, switch timing and the pad's `delete` are the
  same as Decision 9 here.
- **Architecture document**: § 6.3 as Decision 1 lists; § 6.9's Controls row (`FOCUS_ACCESSIBILITY`
  on pieces that take focus, and the guarded `LineEdit`), two rows more (the field's caret timer;
  `NOTIFICATION_ACCESSIBILITY_UPDATE`, which only sends a piece's own state), and its `Tween` row:
  the kit makes no `Tween`, so no helper exists; § 1's UI row: AccessKit follows the engine focus,
  so the kit mirrors; § 4's row 29: no `Window.content_scale_*`, and open, close and swap are on
  `ScreenHandle`; § 13.4's `Hud` as here (`extends KitPiece`, no `Kit`, no `ModeRequests`).
- **ADR-0015**: met: `Kit.set_options` with `text_size_set`, `Hud.set_options(aim_mark)`, both
  through `OptionsHandout`; text keys `ui.settings.unreadable_options` and
  `ui.settings.unreadable_bindings`; `settings_notice.gd` posts with `Notices.post` from its deferred
  call (a drain), over the first base mode (Title or Loading, so rule 24's press is not needed).
- **ADR-0017**: met: `PartyViewSource.at_eyes()` for the aim mark; `PictureView` for chips.
- **ADR-0018**: met: `HeroPicks.pick(slot)` and the aim mark's queries (Decision 10).

## Review record

Written 2026-12-13. Technical director's review the same day: CONCERNS, 4 blocking (Notice
ownership, the HUD handed `ModeRequests`, typing on cover or close, the editor drag), 11 advisory;
all fixed in d9a2716, with probes P7 and P8. Confirming look: APPROVE; its advisories N1 to N5
folded in.

2026-12-13: amended after the architecture review (items S1 TR-hud-023, S1 TR-hud-016, S4
TR-feedback-021, B1-12, B1-16, B3-10).

2026-12-13: budget taken from ADR-0013: a screen's opening frame at most 33.3 ms on the reference class, a named worst case recorded by S6 (Performance Implications; Validation 17; Related).

2026-12-13, second pass: taken ADR-0015's ask (`Kit.set_options` with `text_size_set`, both
setters through `OptionsHandout`, the two text keys, `settings_notice.gd`'s post), ADR-0017's ask
(`PartyViewSource` in `Hud.setup`, the aim mark only while `at_eyes()`, chips by
`PictureView.picture_point`), ADR-0018 Decision 10's queries marked met.

2026-12-13, integration look by the technical director over the seventeen records (APPROVE, eight
advisory faults, all taken by the coordinator in the reviewer's words): F7 the kit's and the HUD's option files and ids are named in Decisions 2 and 7.

2026-12-13, the review's re-grade: Decision 10 cites ADR-0013 Decision 9 (not 7) for leaving
`src/debug/` out of release exports.

2026-12-13, after acceptance: until Hero actions is built (Milestone 3), App hands `Kit.setup` a `HeroPicks` stand-in from `src/app/stand_ins/` that does nothing (ADR-0005's review record, ruling 2). `Kit` is unchanged and never sees null; ruled by the technical director.

2026-12-13, after acceptance: the Amendment below (A the anchor enum is `KitPiece.AnchorTo`; B `Window.min_size` is set at the end of Boot stage 2, not stage 1; C an empty usable rect is no limit, by `UiFormulas.window_floor`; D story 006's build defaults confirmed), asked by interface-kit story 006; ruled by the technical director. No decision's substance changes.

2026-12-13, after acceptance: `Kit.setup` takes one port the Key Interfaces do not list, `mode_ids` (the `flow_modes` row ids), because `ModeRequests` has no query for its modes and rule 9 / AC-11 needs the list. As built it is `Kit.setup(parts, window, modes, input, sounds, mode_ids)`; the other ports still join by Amendment D.1 below. Interface-kit story 010, Lead ruling 1; recorded by the technical director.

2026-12-13, after acceptance: `Focus`'s constructor is `Focus._init(side_weight, parts)` until the reader interface lands in kit story 037; the Key Interfaces' `_init(reader: ReaderState)` stays the end state. Interface-kit story 008, Lead ruling 1; recorded by the technical director.

2026-12-13, after acceptance: a kit notice posted from a screen's `_opened()` shows in the frame the screen opens only while kit notices do not enter the Notice mode. Once kit stories 021 and 022 make them enter it, as Decision 6 says, such a notice may show one frame later, and that wins over title-screen story 006's same-frame wording. Title-screen story 006, Lead ruling 1; recorded by the technical director.

## Amendment 2026-12-13: the anchor enum's name, the window floor's stage, an empty usable rect

Ruled by the technical director on 2026-12-13, on three findings from building the kit (asked in
`production/epics/interface-kit/story-006-kit-node-layers-and-steps-at-boot.md`). Decisions 1 to 10
stand; this section renames one type, moves one line and fills one gap. Where this section and the
text above differ, this section is the later word.

**A. `KitPiece.Anchor` is named `KitPiece.AnchorTo`.** On 4.7.2 an enum named `Anchor` declared in
a `Control` subclass collides with the engine's `Control.Anchor`; the parser reports "Value of type
KitPiece.Anchor cannot be assigned to a variable of type Control.Anchor". The enum is `AnchorTo`,
with the same ten names and numbers (`PARENT = 0` to `EDGE_BOTTOM_RIGHT = 9`, equal to
`UiFormulas.ANCHOR_*`); the exported field stays `anchor_to`, typed `KitPiece.AnchorTo`. Read every
`KitPiece.Anchor` above (Decision 3, Key Interfaces, the TR-ui-003 row) as `KitPiece.AnchorTo`.
The Key Interfaces' check that no public name shadows an engine member covered members only: from
this date a type, enum or constant declared in a `KitPiece` subclass is also checked against the
enum and constant names of `Control`, `CanvasItem`, `Node` and `Object` in the 4.7.2 doctool.
`KitPiece.Look` parses on 4.7.2 and is kept.

**B. `Window.min_size` is set at the end of Boot stage 2, not at stage 1.** Decision 2 rule 6 put
the line at stage 1, but `min_window` is a Design knob of `assets/data/ui/ui_knobs.json`
(`min_window_w`, `min_window_h`, held as `KitKnobs.min_window`), which the catalogue reads at stage 2,
and the GDD's Tuning Knobs table keeps every Design value in data. Ruled:

- The line runs at the end of stage 2, after `load_all` and only when the report lets Boot go on:
  the placement of the Deferrer's line (ADR-0005 review record, ruling 1, and its amendment of this
  date). It reads `KitKnobs` from the catalogue (`data.knobs(&"ui_knobs")`); a missing record is one
  fault and the window gets no floor.
- It is a `BootStages` method in `src/app/boot_stages.gd`, `stage_2_window(services: Services,
  window: Window, usable: Rect2i) -> void`, which App calls right after `stage_2` returns a report
  that does not stop Boot, handing the root `Window` and
  `DisplayServer.screen_get_usable_rect()`. `stage_2`'s signature and callers are unchanged. The
  size is `UiFormulas.window_floor` (C).
- When Boot stops at stage 2, no floor is set; the failure screen draws at the window's size.
- Stages 1 to 13 run in `App._ready`, before the first frame is drawn, so the floor is in place
  before the player can drag; the move changes no behaviour the player sees.

Not chosen: `min_window` as a fixed design value in code (the GDD keeps it in data with a safe
range, the coding standard forbids a hard-coded tuning value, and the knob and its record exist);
the line at stage 10 with the kit (later than it needs to be, for no gain).

**C. An empty usable rect is no limit.** On 4.7.2 headless (the test runner's display)
`DisplayServer.screen_get_usable_rect()` returns a rect of size 0x0; taken as written, rule 6's
"smaller of" gives a 0x0 floor that holds nothing. A usable rect with no area says nothing about
the screen, so it is not a limit and the floor is `min_window`. The rule is a pure formula:

```gdscript
# src/ui/kit/ui_formulas.gd
## Decision 2 rule 6 (amended 2026-12-13): the window's floor in pixels, the smaller, each way,
## of min_window and the usable rect's size. A rect with no area (headless: 0x0) is no limit.
static func window_floor(min_window: Vector2i, usable: Rect2i) -> Vector2i
```

`usable.has_area()` false gives `min_window`; otherwise each axis takes the smaller of the two
sizes (the rect's position is not used). Nothing is logged: an empty rect is the headless display's
normal answer, not a fault. Unit cases: 0x0 gives 1280x720; 1366x728 gives 1280x720; 1024x728
gives 1024x720; a rect 1920 wide and 0 high gives 1280x720.

**D. Story 006's build defaults, confirmed.** These shape the build, not the decisions:

1. `Kit.setup` grows with its stories. Story 006 builds `setup(parts: KitParts, window:
   WindowSize)`. Each other port of the Key Interfaces' signature (`reader`, `modes`, `choices`,
   `kit_asker`, `input`, `requests`, `sounds`, `picks`) is added by the first story that uses it,
   at its place in that signature's order and with no default value, so a caller that leaves one
   out fails to parse rather than handing null. The signature above is the end state; App's stage
   10 line (Boot story 014) and the tests follow each step. Reason: `ReaderState`, `InputRequests`
   and `HeroPicks` do not exist yet, and a port nothing uses is untested code.
2. `OverWorld`, `Screens` and `Notices` are plain `KitPiece`s (the base script, no kind of rule 6),
   so Decision 1's "(Control)" reads "(KitPiece)". They keep Decision 3's zero minimum size and
   `MOUSE_FILTER_IGNORE`, and Guideline 2 (position and size only in `lay_out`). Each takes no
   focus and draws nothing. Each fills the canvas: `anchor_to` is `PARENT`, and the kit, their only
   writer, sets their `place_u` to `Rect2(Vector2.ZERO, units.canvas())` on each change before it
   lays them out. The `Kit` places itself the same way.
3. Story 006's test is a rig over the real `FrameLoop`, its steps added with `add_step` in Decision
   6's order, with a stand-in `read_input` step in `f2_input` ahead of `Kit.step_interface`,
   because Input's step is not yet registered at stage 12. The stand-in lives in the test or
   `tests/support/`, never in `src/`. The rig sets the floor through `BootStages.stage_2_window`
   (B), not by writing `min_size` itself, so the test runs the shipped line; it puts the root
   window's `min_size` and `size` back in its teardown, because every test shares that window.
